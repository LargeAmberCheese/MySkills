# MySkills

Agent skills maintained in one place. Each folder under `skills/` is the source of one skill. Copies installed in projects and agents are made from this repository.

| Skill | Purpose |
|---|---|
| [game-dev-principles](skills/game-dev-principles/SKILL.md) | Working principles for building games with a user |

## Install

The installer is the [skills](https://github.com/vercel-labs/skills) CLI. It requires Node.js 22.20 or later, runs on Windows, macOS, and Linux, and does not need a clone of this repository.

Install for your user account. The CLI asks which agents to install for:

```powershell
npx skills add LargeAmberCheese/MySkills -g
```

Install without prompts by naming the agent with `-a` and confirming with `-y`:

```powershell
npx skills add LargeAmberCheese/MySkills -g -a claude-code -y
```

Update installed skills:

```powershell
npx skills update -g
```

List installed skills:

```powershell
npx skills list -g
```

- Without `-g`, the skill is installed into the current project.
- The CLI stores skills in `~/.agents/skills` and creates symbolic links in each agent's folder. If links cannot be created, add `--copy`.
- The CLI sends anonymous usage statistics, including the repository and skill name for public repositories. Set the environment variable `DISABLE_TELEMETRY=1` to turn this off.
- Agent names and their folders are listed in the CLI's [agent documentation](https://github.com/vercel-labs/skills/blob/main/docs/agents.md).

## Repository layout

```
MySkills/
├─ skills/
│  └─ game-dev-principles/
│     ├─ SKILL.md           Core principles, read every time the skill is used
│     └─ references/        Details by topic, read when needed
├─ sync.ps1                 Local install and sync (Windows)
├─ targets.local.json       Targets registered on this machine (generated, not committed)
├─ AGENTS.md, CLAUDE.md     Conventions for agents editing skills in this repository
├─ LICENSE
└─ README.md
```

## Local install with sync.ps1

`sync.ps1` installs skills straight from a local clone, without Node.js and without pushing first. It is meant for the machine where the skills are edited, and it runs on Windows PowerShell 5.1 or later. Run the commands from the repository folder.

Install for every project on this machine:

```powershell
.\sync.ps1 add -Global
```

Install into one project:

```powershell
.\sync.ps1 add D:\Games\MyGame
```

By default the skill goes to `.claude\skills` and `.agents\skills`, which together cover the most common agents. Use `-Agent` for other locations:

```powershell
.\sync.ps1 add D:\Games\MyGame -Agent cursor,gemini
```

| `-Agent` value | Folder | Read by |
|---|---|---|
| `claude` (default) | `.claude\skills` | Claude Code. Cursor and GitHub Copilot also read it |
| `agents` (default) | `.agents\skills` | Codex, Gemini CLI, Cursor, GitHub Copilot |
| `codex` | `.codex\skills` | Older Codex versions |
| `cursor` | `.cursor\skills` | Cursor |
| `gemini` | `.gemini\skills` | Gemini CLI |
| `copilot` | `.github\skills`, or `.copilot\skills` with `-Global` | GitHub Copilot |
| Anything else | Used as a relative path, for example `-Agent .myagent\skills` | |

This table was checked in December 2026. Conventions change, so the official documentation is authoritative: [Codex](https://developers.openai.com/codex/skills), [Cursor](https://cursor.com/docs/skills), [Gemini CLI](https://geminicli.com/docs/cli/skills/), [GitHub Copilot](https://docs.github.com/en/copilot/concepts/agents/about-agent-skills). When a convention changes, update `$AgentDirs` at the top of `sync.ps1` and this table.

- For an agent with no skill support, install the skill into the project, then add a line to the rules file the agent reads (for example the project's `AGENTS.md`) telling it to read `.agents/skills/game-dev-principles/SKILL.md` before game-related work.
- When the repository holds several skills, all are installed by default. Use `-Skill` to name the ones to install.
- If PowerShell refuses to run scripts, the machine's execution policy is blocking them. Check it with `Get-ExecutionPolicy -List` and decide whether to change it.

### Update

Each folder that `sync.ps1` installs into is registered as a target. After editing a source under `skills/`, update every target:

```powershell
.\sync.ps1
```

Show the state of each target:

```powershell
.\sync.ps1 status
```

| State | Meaning |
|---|---|
| `current` | The copy matches the source |
| `stale` | The source has changed. Run `.\sync.ps1` |
| `edited` | The copy was changed in place, or an unrelated folder with the same name was already there. Sync skips it and does not overwrite it |
| `missing` | The copy is gone. Sync installs it again |
| `linked` | Installed as a link. Always current |
| `otherlink` | A link to somewhere else is in the way. Sync skips it |

For an `edited` copy, merge its changes back into the source, then overwrite the copy:

```powershell
.\sync.ps1 -Force
```

Remove a target:

```powershell
.\sync.ps1 remove D:\Games\MyGame
```

Each copy contains a `SYNCED_COPY.md` that gives the location of the source. An agent asked to change the skill from another project uses it to edit the source instead of the copy.

### Copy or link

The default is a copy. With `-Link`, the script creates a directory junction to the source folder instead:

```powershell
.\sync.ps1 add -Global -Link
```

| | Copy (default) | Link |
|---|---|---|
| Updating | Run `.\sync.ps1` after editing | Nothing to run. Edits to the source apply at once |
| The skill is edited from another project | The edit lands in the copy, sync skips it, and it must be merged back | The edit lands in the source |
| The target project is committed to git, moved to another machine, or shared | The copy travels with the project | The link works on this machine only |

When unsure, use the default.

### Using both installers

| Situation | Use |
|---|---|
| Any other device, where the skill is only used | `npx skills` |
| The machine where skills are edited, to try a change before pushing | `sync.ps1` |

Use one installer per machine. Both write to the same folders and would overwrite each other.

The usual flow: edit the source, run `.\sync.ps1` to try it locally, commit and push, then run `npx skills update -g` on the other devices.

## Editing a skill

When a new problem or insight comes up while building a game with an agent, open an agent session in this repository, describe what happened and what you think of it, and have the agent add it. You can write in any language. The skills themselves are in English. The conventions are in [AGENTS.md](AGENTS.md), which agents read automatically.

| Content | Location |
|---|---|
| Principles and reasons needed every time | `SKILL.md` |
| Keeping a glossary and a rules reference, researching a standard term, examples of in-game text | `references/terminology.md` |
| The list of standard terms. A starting point, extended as terms are confirmed | `references/standard-terms.md` |
| Game UI | `references/game-ui.md` |
| Content systems, abstraction, handover, defensive code | `references/content-systems.md` |
| Verification and tests | `references/iteration-and-testing.md` |
| Art | `references/art-direction.md` |

After editing, run `.\sync.ps1`. To confirm that a change alters what an agent does, try a real task in a project where the skill is installed.

## License

MIT. See [LICENSE](LICENSE).
