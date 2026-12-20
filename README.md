# MySkills

这个仓库存放长期维护的 agent skill。`skills/` 下每个文件夹是一个 skill 的源文件，装到其他项目和其他 agent 里的都是从这里同步过去的副本。

| skill | 用途 |
|---|---|
| [game-dev-principles](skills/game-dev-principles/SKILL.md) | 与用户协作开发游戏时的工作准则 |

## 目录

```
MySkills/
├─ skills/
│  └─ game-dev-principles/
│     ├─ SKILL.md           核心准则，agent 每次做游戏都会读
│     └─ references/        分主题的细则，用到时才读
├─ sync.ps1                 安装和同步
├─ targets.local.json       本机登记的安装位置（自动生成，不进版本库）
├─ AGENTS.md、CLAUDE.md     agent 在这个仓库里修改 skill 时遵守的约定
├─ LICENSE                  MIT 许可证
└─ README.md
```

## 安装

以下命令都在这个仓库的目录下运行。

装到本机的用户级目录，所有项目都能用到：

```powershell
.\sync.ps1 add -Global
```

只装到某一个项目：

```powershell
.\sync.ps1 add D:\Games\MyGame
```

默认同时装到 `.claude\skills` 和 `.agents\skills`，这两个位置覆盖了目前主流的 agent。要装到别的位置，用 `-Agent` 指定：

```powershell
.\sync.ps1 add D:\Games\MyGame -Agent cursor,gemini
```

| `-Agent` 的值 | 目录 | 会读这个目录的 agent |
|---|---|---|
| `claude`（默认） | `.claude\skills` | Claude Code；Cursor、GitHub Copilot 也兼容读取 |
| `agents`（默认） | `.agents\skills` | Codex、Gemini CLI、Cursor、GitHub Copilot |
| `codex` | `.codex\skills` | 旧版 Codex |
| `cursor` | `.cursor\skills` | Cursor |
| `gemini` | `.gemini\skills` | Gemini CLI |
| `copilot` | `.github\skills`，用户级是 `.copilot\skills` | GitHub Copilot |
| 其他任意值 | 当作相对路径直接使用，例如 `-Agent .myagent\skills` | |

上表核对于 2026 年 12 月。各家的约定会变，以官方文档为准：[Codex](https://developers.openai.com/codex/skills)、[Cursor](https://cursor.com/docs/skills)、[Gemini CLI](https://geminicli.com/docs/cli/skills/)、[GitHub Copilot](https://docs.github.com/en/copilot/concepts/agents/about-agent-skills)。约定变了，改 `sync.ps1` 开头的 `$AgentDirs` 和这张表。

没有 skill 机制的 agent：先把 skill 装进项目，再在它会读的规则文件（比如项目的 `AGENTS.md`）里加一行，让它做游戏相关的工作前先读 `.agents/skills/game-dev-principles/SKILL.md`。

仓库里以后有多个 skill 时，默认全部安装。只装其中几个，用 `-Skill` 指定名字。

如果 PowerShell 提示禁止运行脚本，是本机的执行策略不允许，用 `Get-ExecutionPolicy -List` 查看后自行决定是否放开。

## 更新和同步

改完 `skills/` 下的源文件后运行一次，所有登记过的位置一起更新：

```powershell
.\sync.ps1
```

查看每个位置的状态：

```powershell
.\sync.ps1 status
```

| 状态 | 含义 |
|---|---|
| `current` | 和源文件一致 |
| `stale` | 源文件有更新，运行 `.\sync.ps1` 即可 |
| `edited` | 副本被直接改过（或者那里本来就有一个同名的文件夹）。同步时会跳过，不会覆盖 |
| `missing` | 副本不在了，同步时会重新装上 |
| `linked` | 以链接方式安装，始终是最新的 |
| `otherlink` | 那里有一个指向别处的链接。同步时会跳过 |

出现 `edited` 时，先把副本里的改动合并回源文件，再强制覆盖：

```powershell
.\sync.ps1 -Force
```

不再需要某个位置时：

```powershell
.\sync.ps1 remove D:\Games\MyGame
```

每份副本里有一个 `SYNCED_COPY.md`，写着源文件的位置。在别的项目里让 agent 修改这份 skill 时，它会据此去改源文件，而不是改副本。

### 复制还是链接

默认是复制。加 `-Link` 时，脚本在目标位置建一个指向源文件夹的目录链接：

```powershell
.\sync.ps1 add -Global -Link
```

| | 复制（默认） | 链接 |
|---|---|---|
| 更新 | 改完运行 `.\sync.ps1` | 不用同步，改了源文件立刻生效 |
| 在别的项目里直接改了 skill | 改到的是副本，同步时会被拦下，需要合并回来 | 改到的就是源文件 |
| 目标项目提交到 git、换机器、交给别人 | 副本跟着项目走 | 链接只在本机有效 |

拿不准就用默认的复制。

## 从远程仓库安装（多台设备）

这个仓库在 GitHub 上公开：[LargeAmberCheese/MySkills](https://github.com/LargeAmberCheese/MySkills)。其他设备可以用 [skills](https://github.com/vercel-labs/skills) 这个命令行工具直接安装，不用先克隆仓库。它需要 Node.js 22.20 以上，Windows、macOS、Linux 通用。

装到用户级目录，过程中会让你选要装给哪些 agent：

```powershell
npx skills add LargeAmberCheese/MySkills -g
```

不要交互提示时，用 `-a` 指定 agent，用 `-y` 跳过确认：

```powershell
npx skills add LargeAmberCheese/MySkills -g -a claude-code -y
```

更新已安装的 skill：

```powershell
npx skills update -g
```

查看已安装的 skill：

```powershell
npx skills list -g
```

- 去掉 `-g` 就是装到当前项目目录。
- 它默认把 skill 存在 `~/.agents/skills`，再给各 agent 的目录建符号链接。链接建不出来时加 `--copy` 改为复制。
- 它会发送匿名的使用统计，公开仓库的安装会上报仓库名和 skill 名。设置环境变量 `DISABLE_TELEMETRY=1` 可以关闭。
- agent 的名字和各自的目录见它的[文档](https://github.com/vercel-labs/skills/blob/main/docs/agents.md)。

### 两种方式怎么配合

| 场景 | 用哪个 |
|---|---|
| 其他设备，只使用 skill | `npx skills` |
| 编辑 skill 的这台设备，改完想马上试，还没推送 | `sync.ps1` |

同一台设备上只用一种方式。两者装到同一个目录会互相覆盖。

日常流程：在这台设备上改源文件，用 `.\sync.ps1` 同步到本机试用，没问题后提交并推送，其他设备运行 `npx skills update -g`。

`targets.local.json` 记的是本机路径，已在 `.gitignore` 里排除。

## 修改 skill 的内容

和 agent 做游戏时发现了新的问题，或者有了新的见解：在这个仓库里开一个 agent 会话，把现象和你的看法告诉它，让它补进去。你可以用中文说，skill 本身一律用英文写。写法上的约定在 [AGENTS.md](AGENTS.md) 里，agent 会自动读到。

| 内容 | 放在哪里 |
|---|---|
| 每次做游戏都要知道的原则和原因 | `SKILL.md` |
| 术语表和规则表的做法、怎么查证标准术语、界面文字的例子 | `references/terminology.md` |
| 标准术语清单。只是起点，确认过的术语随时往里加 | `references/standard-terms.md` |
| 游戏界面的做法 | `references/game-ui.md` |
| 内容系统、抽象、人工接管、防御代码 | `references/content-systems.md` |
| 验证和测试 | `references/iteration-and-testing.md` |
| 美术 | `references/art-direction.md` |

改完运行 `.\sync.ps1`。想确认改动确实改变了 agent 的做法，拿一个真实的任务在装了 skill 的项目里试一次。

## 许可

MIT，见 [LICENSE](LICENSE)。
