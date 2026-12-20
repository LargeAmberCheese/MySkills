# Working in this repository

This repository holds agent skills that the user maintains over time. `skills/<name>/` is the source. Copies installed in other projects and agents are synced from here with `sync.ps1`. `README.md` covers installation and syncing.

## Language

Write everything in this repository in English, never in Chinese. This covers each skill's `SKILL.md`, everything under `references/`, the frontmatter `description`, `README.md`, and comments in scripts and config files.

- Use standard, clean, concise English. Wording is accurate and consistent: one name per concept, the same name every time.
- Use the established term of the field (HUD, tooltip, playtest, data-driven, 9-slice, pixels per unit). Do not invent terms or abbreviations, and do not write filler. A skill must meet the standard it sets.
- When you are not sure which term is the most common, search the web before choosing. If research finds no established term, describe the thing in plain words and define it once where it is first used.
- No Chinese text in any file, including examples.
- The user writes in Chinese. Reply to the user in Chinese, and render their reasoning and examples faithfully in English when adding them to a skill.

## The standard terms list

`references/standard-terms.md` in `game-dev-principles` is a list that grows over time. It will never be complete, and the skill tells agents not to treat it as complete.

- Add a term once research or the user has confirmed it, under the genre where players use it.
- Keep the meaning just long enough to tell the term from its neighbors.
- Where well-known games differ, give the alternatives in parentheses.
- Add a genre section when a term does not fit an existing one.

## Editing a skill

- Layer the content. `SKILL.md` holds the principles and reasons needed every time the skill is used; keep it near 200 lines. Details, examples, and comparison tables go in the matching file under `references/`.
- For each new point, state three things: what happens, why it is a problem, and what to do instead. Stay close to the user's own reasoning and examples.
- Try to fit a new topic into an existing file first. If it is truly separate, add a reference file and a row in the References table of `SKILL.md`.
- Explain the reason, and go easy on "must" and "never". An agent that understands the reason can handle cases the skill does not list.
- When the user's feedback is a complaint about one session, find the general problem behind it and write a principle that holds across games and engines. Do not patch for that one example.
- The `description` decides when an agent uses the skill. Update it when the scope changes. Keep it on one line, with no colon followed by a space.

## After editing

- Run `.\sync.ps1` to update every registered location.
- Do not commit to git unless the user asks.

## sync.ps1

- Keep it ASCII only. Windows PowerShell 5.1 misreads UTF-8 scripts that have no BOM.
- The folders each agent reads are listed in `$AgentDirs` at the top of the script. When a convention changes, update that table and the one in `README.md`.
