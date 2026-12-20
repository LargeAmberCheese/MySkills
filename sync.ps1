<#
.SYNOPSIS
Installs the skills in this repo into other projects and agents, and keeps those copies current.

.EXAMPLE
.\sync.ps1                                   # update every registered target
.\sync.ps1 add D:\Games\MyGame               # install into a project (.claude\skills and .agents\skills)
.\sync.ps1 add -Global                       # install for every project on this machine
.\sync.ps1 add D:\Games\MyGame -Agent cursor,gemini
.\sync.ps1 status                            # list targets and the state of each copy
.\sync.ps1 remove D:\Games\MyGame            # delete the installed copies and forget the target

.NOTES
Keep this file ASCII only. Windows PowerShell 5.1 misreads UTF-8 scripts that have no BOM.
#>
param(
    [Parameter(Position = 0)][ValidateSet('sync', 'add', 'status', 'remove')][string]$Command = 'sync',
    [Parameter(Position = 1)][string]$Target,
    [switch]$Global,
    [string[]]$Agent = @('claude', 'agents'),
    [string[]]$Skill = @(),
    [switch]$Link,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$RepoRoot   = $PSScriptRoot
$SkillsRoot = Join-Path $RepoRoot 'skills'
$Registry   = Join-Path $RepoRoot 'targets.local.json'
$MarkerName = 'SYNCED_COPY.md'
$Utf8       = New-Object System.Text.UTF8Encoding $false

# Where each agent looks for skills, relative to a project folder or to the home folder.
# Any other -Agent value is used as a relative folder as is.
$AgentDirs = @{
    claude  = '.claude\skills'
    agents  = '.agents\skills'
    codex   = '.codex\skills'
    cursor  = '.cursor\skills'
    gemini  = '.gemini\skills'
    copilot = '.github\skills'
}
$GlobalAgentDirs = @{ copilot = '.copilot\skills' }

function Get-SkillNames {
    Get-ChildItem -LiteralPath $SkillsRoot -Directory |
        Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') } |
        ForEach-Object { $_.Name }
}

function Read-Targets {
    $list = New-Object System.Collections.ArrayList
    if (Test-Path -LiteralPath $Registry) {
        $data = [IO.File]::ReadAllText($Registry, $Utf8) | ConvertFrom-Json
        foreach ($t in @($data.targets)) {
            if (-not $t) { continue }
            $hashes = @{}
            if ($t.hashes) { foreach ($p in $t.hashes.PSObject.Properties) { $hashes[$p.Name] = $p.Value } }
            [void]$list.Add(@{
                root = $t.root; dir = $t.dir; mode = $t.mode
                skills = @($t.skills | Where-Object { $_ }); hashes = $hashes
            })
        }
    }
    return , $list
}

function Write-Targets($list) {
    $out = @($list | ForEach-Object {
        [ordered]@{ root = $_.root; dir = $_.dir; mode = $_.mode; skills = @($_.skills); hashes = $_.hashes }
    })
    $json = [ordered]@{ targets = $out } | ConvertTo-Json -Depth 6
    [IO.File]::WriteAllText($Registry, $json, $Utf8)
}

function Resolve-Root {
    if ($Global) { return $HOME }
    if (-not $Target) { throw 'Give a project folder, or -Global.' }
    return $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Target).TrimEnd('\')
}

function Resolve-AgentDir([string]$Name) {
    if ($Global -and $GlobalAgentDirs.ContainsKey($Name)) { return $GlobalAgentDirs[$Name] }
    if ($AgentDirs.ContainsKey($Name)) { return $AgentDirs[$Name] }
    return $Name
}

function Get-TargetSkills($t) {
    $all = @(Get-SkillNames)
    if ($t.skills.Count -eq 0) { return $all }
    return @($all | Where-Object { $t.skills -contains $_ })
}

function Get-Destination($t, [string]$Name) {
    return Join-Path (Join-Path $t.root $t.dir) $Name
}

# One hash for a whole folder. Line endings are ignored, so a git checkout with autocrlf
# does not make a copy look edited. The marker file is not part of the skill.
function Get-DirHash([string]$Dir) {
    if (-not (Test-Path -LiteralPath $Dir -PathType Container)) { return $null }
    $root = (Get-Item -LiteralPath $Dir -Force).FullName.TrimEnd('\')
    $rows = Get-ChildItem -LiteralPath $root -Recurse -File -Force |
        Where-Object { $_.Name -ne $MarkerName } |
        ForEach-Object { [pscustomobject]@{ Rel = $_.FullName.Substring($root.Length); Full = $_.FullName } } |
        Sort-Object Rel
    $text = New-Object System.Text.StringBuilder
    foreach ($row in $rows) {
        $content = [IO.File]::ReadAllText($row.Full).Replace("`r", '')
        [void]$text.Append($row.Rel).Append("`n").Append($content).Append("`n")
    }
    $sha = [Security.Cryptography.SHA256]::Create()
    return [BitConverter]::ToString($sha.ComputeHash($Utf8.GetBytes($text.ToString()))).Replace('-', '')
}

function Test-IsLink([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return $false }
    return [bool]((Get-Item -LiteralPath $Path -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)
}

# Deletes an installed skill folder. A junction is only unlinked, so the source it points to is never touched.
function Remove-SkillDir([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return }
    if (Test-IsLink $Path) { [IO.Directory]::Delete($Path, $false) }
    else { Remove-Item -LiteralPath $Path -Recurse -Force }
}

# missing   nothing installed there
# current   a copy that matches the source
# stale     a copy that matches what was last synced; the source has changed since
# edited    a copy that was changed in place, or an unrelated folder with the same name
# linked    a junction to the source
# otherlink a link to somewhere else
function Get-State($t, [string]$Name) {
    $src = Join-Path $SkillsRoot $Name
    $dst = Get-Destination $t $Name
    if (-not (Test-Path -LiteralPath $dst)) { return 'missing' }
    if (Test-IsLink $dst) {
        $to = @((Get-Item -LiteralPath $dst -Force).Target)[0]
        if ($to -and ($to.TrimEnd('\') -eq $src)) { return 'linked' }
        return 'otherlink'
    }
    $dstHash = Get-DirHash $dst
    if ($dstHash -eq (Get-DirHash $src)) { return 'current' }
    if ($dstHash -eq $t.hashes[$Name]) { return 'stale' }
    return 'edited'
}

function Sync-Skill($t, [string]$Name) {
    $src = Join-Path $SkillsRoot $Name
    $dst = Get-Destination $t $Name
    $state = Get-State $t $Name

    if (($state -in 'edited', 'otherlink') -and -not $Force) {
        $result = "SKIPPED ($state): not what was last synced. Merge the changes back into the source, or rerun with -Force."
    }
    elseif ($t.mode -eq 'link') {
        if ($state -eq 'linked') { $result = 'linked' }
        else {
            Remove-SkillDir $dst
            New-Item -ItemType Directory -Force -Path ([IO.Path]::GetDirectoryName($dst)) | Out-Null
            New-Item -ItemType Junction -Path $dst -Target $src | Out-Null
            $t.hashes.Remove($Name)
            $result = 'linked (new)'
        }
    }
    elseif ($state -eq 'current') {
        $t.hashes[$Name] = Get-DirHash $src
        $result = 'up to date'
    }
    else {
        Remove-SkillDir $dst
        New-Item -ItemType Directory -Force -Path ([IO.Path]::GetDirectoryName($dst)) | Out-Null
        Copy-Item -LiteralPath $src -Destination $dst -Recurse
        $note = "This folder is a synced copy of a skill. Do not edit it here.`n`n" +
            "Source: $src`n" +
            "To change the skill, edit the source, then run: $(Join-Path $RepoRoot 'sync.ps1')`n"
        [IO.File]::WriteAllText((Join-Path $dst $MarkerName), $note, $Utf8)
        $t.hashes[$Name] = Get-DirHash $src
        $result = 'updated'
    }
    Write-Host ('  {0}: {1}' -f $Name, $result)
}

function Sync-Target($t) {
    Write-Host (Join-Path $t.root $t.dir)
    if (-not (Test-Path -LiteralPath $t.root -PathType Container)) {
        Write-Host '  SKIPPED: this folder no longer exists. Use "remove" to forget it.'
        return
    }
    foreach ($name in @(Get-TargetSkills $t)) { Sync-Skill $t $name }
}

$targets = Read-Targets

switch ($Command) {
    'add' {
        $root = Resolve-Root
        if (-not (Test-Path -LiteralPath $root -PathType Container)) { throw "Folder not found: $root" }
        $unknown = @($Skill | Where-Object { @(Get-SkillNames) -notcontains $_ })
        if ($unknown.Count) { throw "No such skill under skills\: $($unknown -join ', ')" }

        $added = @()
        foreach ($a in $Agent) {
            $dir = Resolve-AgentDir $a
            $t = $targets | Where-Object { $_.root -eq $root -and $_.dir -eq $dir } | Select-Object -First 1
            if (-not $t) {
                $t = @{ root = $root; dir = $dir; hashes = @{} }
                [void]$targets.Add($t)
            }
            $t.mode = if ($Link) { 'link' } else { 'copy' }
            $t.skills = @($Skill)
            $added += $t
        }
        foreach ($t in $added) { Sync-Target $t }
        Write-Targets $targets
    }

    'sync' {
        if ($targets.Count -eq 0) {
            Write-Host 'No targets yet. Add one with:  .\sync.ps1 add <project folder>   or   .\sync.ps1 add -Global'
            break
        }
        foreach ($t in $targets) { Sync-Target $t }
        Write-Targets $targets
    }

    'status' {
        if ($targets.Count -eq 0) { Write-Host 'No targets yet.' }
        foreach ($t in $targets) {
            Write-Host ('{0}  [{1}]' -f (Join-Path $t.root $t.dir), $t.mode)
            foreach ($name in @(Get-TargetSkills $t)) {
                Write-Host ('  {0}: {1}' -f $name, (Get-State $t $name))
            }
        }
    }

    'remove' {
        $root = Resolve-Root
        $mine = @($targets | Where-Object { $_.root -eq $root })
        if ($mine.Count -eq 0) { Write-Host "Not registered: $root"; break }
        foreach ($t in $mine) {
            Write-Host (Join-Path $t.root $t.dir)
            foreach ($name in @(Get-TargetSkills $t)) {
                $state = Get-State $t $name
                if (($state -in 'edited', 'otherlink') -and -not $Force) {
                    Write-Host "  ${name}: KEPT ($state). Delete it yourself, or rerun with -Force."
                    continue
                }
                Remove-SkillDir (Get-Destination $t $name)
                Write-Host "  ${name}: removed"
            }
            $targets.Remove($t)
        }
        Write-Targets $targets
    }
}
