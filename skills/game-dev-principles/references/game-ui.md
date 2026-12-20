# Game UI

## What goes on screen

Assign every piece of information to one of three tiers. When unsure, use the later tier.

| Tier | Visible | Holds | Examples |
|---|---|---|---|
| Persistent | Always | The few items needed for moment-to-moment decisions | HP, current energy, hand, enemy intent icons |
| Contextual | On selection, on hover, when an event happens | Detail about the current object or event | Movement range of the selected unit, damage numbers, effect details on hover |
| On demand | When the player opens it | Complete lists and reference material | Deck list, map, settings, codex |

For each persistent item, ask whether the player looks at it in most turns or at most moments. If not, move it to a later tier.

## Where text goes instead

| What you want to put on screen | Where it goes |
|---|---|
| A rule explanation ("You may play any number of cards each turn until you run out of energy") | The rules reference. What players need is left to tutorials and onboarding |
| A control hint ("Click a card to select it") | Highlighting on interactive objects, cursor changes, press feedback. If truly needed, a prompt shown the first time only |
| How a number was derived ("12 = 10 base + 2 from equipment") | Hover or long-press detail |
| What a keyword means | A tooltip on the keyword, with text taken from the glossary |
| Current phase or internal state ("Phase: Player Turn (can act)") | Screen state: the hand lights up on the player's turn and dims on the enemy's |
| What you built and how | Your reply to the user |
| Frame rate, internal values, logs | A debug overlay, off by default, toggled with a key |
| Panel titles and subtitles | Usually nothing. Content that identifies itself needs no title |

Do not add rule explanations to a demo for the user. The rules usually came from the user. The user wants to evaluate the gameplay, and explanatory text gets in the way.

When you think players will not understand something, record it as an onboarding design problem and tell the user. How players are taught is part of the design and is the user's call.

## Web habits and their game equivalents

| Web habit | In a game |
|---|---|
| Content flows top to bottom and scrolls | A fixed composition within one screen. More content means tiers or pages |
| Everything sits in bordered, shadowed cards | Information attaches to objects (a health bar over a unit, the cost on a card) with no extra container |
| A sidebar lists every stat | Only key items persist. The rest appears on hover or in a panel |
| Data in tables | Icons, bars, pips, spatial arrangement |
| Heading, subheading, explanatory paragraph | No paragraphs. Drop headings where possible |
| Every action is a text button: select, then confirm | Direct manipulation: drag, click, swipe. Shortcuts for frequent actions |
| A changed value is replaced instantly | An animated transition that shows what happened |
| Fluid layout that adapts to content | Designed for a reference resolution and aspect ratio, scaled as a whole, with elements anchored to screen edges and corners |
| All panels visible at once | Only what is relevant now |

These habits carry over most easily when the game is built with web technology (HTML, CSS, Canvas). The technology can be web. The screen is still a game screen: a fixed-ratio stage scaled as a whole, UI anchored to the stage, and a page that does not scroll.

## Showing state with graphics

- Quantity: a bar (HP), pips (energy, ammo), stacked icons (stacks). Show the number as well only when the exact value affects decisions.
- Category and faction: color and shape. A color means the same thing everywhere.
- Whether something can be used: bright or dim, an outline, a slight float.
- What is about to happen: an icon with a number (enemy intent), a highlighted area, a trajectory preview.
- Change: floating numbers, an eased bar, a flash, a shake.

## Feedback and motion

A UI feels alive when every action and every state change gets a response:

- Input responds: something changes on hover, on press, and when the action takes effect.
- State changes take time. On damage, the health bar drains and flashes instead of the number just changing. A card travels from the hand to the board instead of vanishing in one place and appearing in another.
- Important events are stronger. A critical hit, a kill, or a level-up gets more feedback than a routine event.
- Motion is short and never blocks input. For frequent actions it lasts fractions of a second and can be interrupted by the next action.

Durations and magnitudes are part of feel. They are tuned through the user's playtests, so keep them where they are easy to change.

## Controls

- Settle the platform and input method (mouse and keyboard, touch, gamepad) before sizing controls and choosing interactions. Ask if unknown.
- The most frequent action takes the fewest steps. Count the inputs for a typical action and cut what you can.
- Manipulate objects directly. Dragging a card to a target or clicking a tile to move is better than selecting, choosing a command from a menu, and confirming.
- Show a confirmation dialog only when the consequence is serious and cannot be undone.
- No scrollbars on core gameplay screens.

## Layout

- Fix a reference resolution and aspect ratio. Design all UI against it and scale it as a whole.
- Anchor UI to screen edges and corners. Leave the center to the game.
- On touch screens, respect safe areas and account for where fingers cover the screen.
- Font sizes, spacing, frame styles, and colors follow the art style guide and stay consistent.

## Self-check

- With all text hidden, can the situation still be read?
- How many persistent text blocks are there, not counting effect text and numbers? Can each be removed, replaced with a graphic, or moved to hover?
- In a screenshot, does it look like a game or an admin dashboard?
- How many inputs does the most common action take?
