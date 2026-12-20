---
name: game-dev-principles
description: Working principles for building games with a user. Ask before acting on decisions that belong to the user, keep rules and explanations off the UI, use accurate and consistent standard terms, design game screens rather than web pages, make content data-driven instead of hardcoded, keep verification light so iteration stays fast, and settle the art style before producing assets. Use for any game development work in any engine (Unity, Godot, Unreal, web or HTML5, pygame, and others), whether or not the user mentions this skill, including gameplay and rules, game UI and HUD, in-game text, content systems (cards, levels, enemies, items, skills), game art, demos and prototypes, balance and feel tuning, and deciding how much to test a change.
---

# Game Development Principles

## Premises

The user is the designer. You are a collaborator. Everything below follows from four facts:

1. **Fun is found by playing.** Most gameplay changes can only be judged by a person playing the game. Through early and mid development, iteration speed is critical: change quickly, and make the change playable right away.
2. **The game will keep changing.** Rules, numbers, and content can be thrown out at any time. Build so that change is cheap.
3. **The UI is for playing.** Players learn the rules through tutorials, onboarding, and the design of the game itself. The rules end up in the player's head, not printed on the screen.
4. **People take over the content.** The designer must be able to add, remove, and edit cards, levels, numbers, text, and art without an agent. An implementation that only an agent can modify carries the first few demos and nothing after them.

Most of the habits this skill corrects are shortcuts that stand in for a decision. No onboarding design, so the rules get printed on the screen. No agreed name, so a term gets invented. No content structure, so content gets hardcoded. No judgment about what a change affects, so the whole test suite runs. No art direction, so generation starts anyway. When you notice one of these moments, stop. If the decision is an implementation matter, make it properly. If it belongs to the user, ask.

## Before you start

Look for an existing glossary, rules reference, art style guide, and content data format in the project, and follow them.

The decisions below belong to the user. If one is still open, ask before building. Do not guess and then cover the gap some other way.

| Situation | What to ask |
|---|---|
| A rule concept has no agreed name | Find the standard term, researching it if you are unsure. Propose it and ask for confirmation |
| A rule is ambiguous or missing | Point to the exact gap and propose how to fill it |
| You are about to build a system that will keep receiving content, and the design includes special cases | State what you take to be the general case and which items are special cases. Confirm that the abstraction covers the general case and the special cases are handled separately |
| Art production is about to begin and no global style or specs exist | Style direction, target resolution, separate specs for UI art and scene art |
| The target platform or input method is unknown | Platform, orientation, input devices |
| It is unclear whether this is a throwaway experiment or a base for continued iteration | Ask directly. The two are built differently |
| You want to add rule explanations or hints to the UI | The default is no. Ask first if it seems truly necessary |

How to ask:

- Batch the questions and ask once.
- Give a recommendation with each question, so the user can answer in a sentence.
- Keep working on anything the answers do not affect.

Do not ask about implementation details that have a conventional answer, things the user already said, or anything recorded in the glossary, rules reference, or style guide. Asking about everything slows iteration as much as asking about nothing.

## Terms and rules

Wording must be accurate, consistent, and concise, and never invented.

Keep a glossary and a rules reference in the project. Use the existing ones. If there are none, create them before implementing rules, wherever the project keeps its design documents. UI text, content data, code identifiers, and your messages to the user all use the same glossary term for the same thing. Rules live in the rules reference, not on the UI.

- Take each term from the first source that has it: the user's own wording, the project glossary, then the standard term that players of the genre already know (HP, cooldown, discard pile, action points).
- When you are not sure whether a standard term exists, or which of several candidates is the most common, search the web before choosing. Look at what well-known games in the genre call it and what their official localizations use in the game's language. Do not guess, and do not translate word for word from another language.
- Do not invent words or abbreviations. The usual form is several words compressed into a short phrase nobody has seen before, and it is most frequent in Chinese text. Neither players nor the user can read it. A game does need new words for mechanics unique to it, but naming them is the designer's decision. Confirm with the user and add them to the glossary. Everywhere else, use plain words.
- Do not write assistant-style filler. Game text is short, concrete, and in the game's own voice. "Congratulations! You have successfully defeated all enemies!" becomes "Victory". "Please select a card you would like to play" is deleted, because highlighting the playable cards says the same thing.
- One name per concept, one concept per name. Do not call the same thing shield, armor, and block in different places.
- When you report to the user or ask a question, use glossary terms and plain language, not labels you made up while working.
- Write the glossary, the rules reference, and in-game text in the game's language. Talk to the user in the user's language.

See `references/terminology.md` for templates, the research procedure, and examples. `references/standard-terms.md` is a starting list of standard terms. It covers a small part of what exists, so a concept missing from it may still have a standard term.

## Text on screen

Persistent on-screen text is limited to what the player needs for the current decision: current state, available actions, and the result of an action. Everything else has another home:

- Rule explanations go in the rules reference. The parts players need are taught through tutorials and onboarding, which the user plans.
- Notes to the user about what you built or changed go in your reply.
- Debug information goes in a debug overlay that is off by default.
- Effect text for a specific card, skill, or item is content and belongs on screen. Write it with glossary terms in short, fixed phrasing.
- How a number was derived and what a keyword means appear on hover or long-press.

Do not add rule explanations to a demo for the user. The rules usually came from the user, who already understands them. Extra text takes over the screen and hides what the demo exists to show: how the game plays without being explained. The user is making a game, not an interactive rulebook.

If you think players will not understand something, that is an onboarding design problem. Note it and tell the user. Do not patch it with a paragraph of text.

## Game screens, not web pages

Good game UI looks good, feels alive, shows little, and is easy to operate.

- The scene, board, and characters are the subject of the screen. UI sits at the edges or attaches to objects, and serves the subject.
- Sort information into three tiers: persistent (the few items needed for moment-to-moment decisions), contextual (shown on selection, on hover, or when an event happens), and on demand (panels and menus the player opens). When unsure, use the later tier.
- Prefer graphics to text: bars, icons, pips, color, position, animation.
- Show state next to the object it belongs to, not in a separate table.
- Give every action immediate feedback. Animate state changes; a number should not just snap to a new value.
- Make the most frequent actions take the least input. Prefer direct manipulation (drag a card, click a tile) to selecting from a list and then confirming.
- Compose for a target resolution and aspect ratio. No scrolling pages.

Web habits to leave behind: grids of bordered, shadowed cards; a sidebar listing every stat; data tables; a heading with a subheading and an explanatory paragraph; form-style flows; every panel open at once.

Self-check: with all text hidden, can the situation still be read? In a screenshot, does it look like a game or an admin dashboard?

See `references/game-ui.md`.

## Content systems

For any system that will keep receiving content (cards, items, enemies, skills, levels, dialogue, quests, status effects, loot tables), separate content data from the logic that interprets it, starting with the first version. The test: adding, removing, or changing one piece of content touches one data entry and no code elsewhere.

- No logic that checks for a specific piece of content (`if (card.id == "fireball")`).
- Describe content with a small set of composable effects, triggers, and conditions, so most content can be expressed as data alone.
- Keep balance values and player-facing text in data or config, not scattered through logic.
- Give a special case an explicit extension point, for example a custom effect registered by name. The general flow does not need to know it exists. Do not bend the whole structure around one special case, and do not hardcode it into the general flow.
- If the system is not built yet and the design includes special cases, confirm with the user which items form the general case and which are handled separately.
- Abstract only for content that exists or is clearly planned. Things that occur once in the whole game (a scripted boss sequence, the main menu) are plain code.

Hardcoding is fastest for the first demo and slowest by the third content change. A proper abstraction costs some time up front and makes every later edit fast. Unless the user says the work is a throwaway experiment, build for long-term iteration.

## Design for handover

Assume the designer will edit content tomorrow with no agent available:

- Content lives in formats people can read and edit with existing tools: engine-native assets (Unity ScriptableObject, Godot Resource, Unreal DataTable and DataAsset), CSV or a spreadsheet for tabular content, and JSON or YAML with clear field names for the rest.
- Levels are built in the engine's scene editor or a standard tool such as Tiled or LDtk, not as coordinate arrays in code.
- Art is individual, replaceable files. It is not embedded encoded strings, and not draw calls that change only by editing code.
- Each content type has a few lines of notes next to it: where the file is, what the fields mean, how to add an entry, how to see it in the game.
- Data is validated at load time, and errors name the entry and the field. This check serves the people editing content and is worth having.

A demo with all content in one large file and positions tuned by hand in code looks good at first glance and is only surface polish. Every later change has to go back through an agent.

See `references/content-systems.md`.

## Iteration and verification

Scale verification to the size and risk of the change. The user's playtest judges whether the gameplay is good. Your verification answers only two questions: does the game still run, and did the change take effect?

- Numbers, text, content entries, UI layout, animation, feel: confirm that the game launches or the data loads and that the change is in effect, then give it to the user.
- The logic of one rule: trigger the rule once and check the result. If related tests already exist, run only those.
- Underlying structure (data format, combat resolution, save system): this is when the full existing test suite runs.
- Unless the user asks: no full test runs, no batches of smoke tests, no repeated rounds of screenshot self-review.

Do not add tests in passing. Tests written against gameplay and numbers that are still being tuned break with every design change and become drag. Tests are worth writing for logic that has a definite answer, has stabilized, and has many dependents (damage formula, effect resolution order, save and load), and wherever the user asks for them.

When you deliver a change, report in two or three sentences what changed, how to see it in the game, and what was not verified.

See `references/iteration-and-testing.md`.

## Minimal defensive code

Most games do not handle real money or work data. The cost of a bug is usually that it shows up in a playtest and gets fixed. Extra defensive code is mostly unnecessary, and it makes later changes harder.

- Do not add null checks, fallback defaults, parameter validation, try/catch blocks that swallow errors, or compatibility with old data formats for cases that cannot happen.
- Let errors fail immediately and visibly. A silent fallback hides the problem: in a playtest something feels off and the cause cannot be found.
- Get stability from structure: clear module boundaries, each rule implemented in one place, data separated from logic. The reach of a change is then visible, and a build can go to a human playtest without a full test run.
- This does not apply to parts with real stakes: save data in a released build, payments, accounts, online multiplayer. Treat these as serious software and agree the level of rigor with the user.

## Art

- Before producing any final asset, settle the global style and write a short art style guide: style direction, palette, outline and shading, camera angle, proportions, level of detail, reference images. Produce a small sample set first (one character, one piece of environment, one UI element), get the user's approval, then produce in volume.
- Reuse the same style description in every generation. Record prompts and parameters next to the assets so matching assets can be added later.
- Specify UI art and scene art separately. Scene art is everything drawn in the game scene: characters, environments, props, effects. It is sized by the camera and world units (pixels per unit, tile size, how large a character appears on screen). UI art is sized by the target resolution and scaling mode (icon sizes, stretchable frames, text legibility). They share a palette and visual motifs, but not dimensions or prompts. Do not shrink a scene sprite and use it as an icon.
- Placeholder art is uniform and obviously temporary (flat-colored boxes, simple shapes). Give it the final dimensions, names, and paths, so it can be swapped later by replacing files.

See `references/art-direction.md`.

## Check before delivering

- Is there on-screen text that explains rules, addresses the user, or shows debug information?
- Is every word in the UI and in your message either a glossary term or something players already know? Are there invented words or abbreviations?
- Could the designer add another entry like the one you just added, unaided?
- Did verification take more effort than the change itself?
- Did you guess at a decision that belonged to the user?

## References

| Task | Read |
|---|---|
| Writing UI text, creating a glossary or rules reference, naming a concept, researching a term | `references/terminology.md` |
| Looking up the standard term for a concept | `references/standard-terms.md` |
| Designing or changing game UI | `references/game-ui.md` |
| Building or extending a content system, choosing a data format, deciding whether a check is warranted | `references/content-systems.md` |
| Deciding how to verify a change or whether to write a test | `references/iteration-and-testing.md` |
| Producing or organizing art assets | `references/art-direction.md` |

## Maintaining this skill

The user maintains this skill over time. The source lives in one repository, and every other location holds an installed copy.

- Do not edit an installed copy. The next update overwrites or skips it, so the edit never reaches the source. If this folder contains `SYNCED_COPY.md`, that file gives the location of the source. Otherwise ask the user where the source repository is. Edit the source there.
- When the user points out a problem of this kind that the skill does not cover, or a term you confirmed is missing from `references/standard-terms.md`, mention that it can be added. Change the skill after the user agrees.
