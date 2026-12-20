# Content systems, abstraction, and handover

## What becomes data

The test: will things of this kind keep being added and changed?

Yes: cards, items, equipment, enemies, skills, status effects, levels, waves, dialogue, quests, loot tables, upgrades, achievements. Signs: the design document contains a list, the user has said more will be added, or three or four of the kind already exist.

No: things that exist once in the whole game, such as the main menu flow, a scripted boss sequence, or the opening cinematic. Write these as plain code.

## Structure

Three parts that interact only through explicit interfaces:

- Definitions: data that says what exists. A card's name, cost, and list of effects.
- Systems: logic that interprets definitions. How a card is played, how an effect resolves.
- Presentation: how things look and move. The card face, the play animation.

Hardcoded. Every new card means editing logic:

```js
function playCard(card, target) {
  if (card.id === "slash") {
    target.hp -= 6;
  } else if (card.id === "guard") {
    player.block += 5;
  } else if (card.id === "thrust") {
    target.hp -= 9;
    drawCards(1);
  }
  // one more branch for every new card
}
```

Data-driven. A new card is one new data entry:

```json
[
  { "id": "slash",  "name": "Slash",  "cost": 1, "effects": [{ "type": "damage", "amount": 6 }] },
  { "id": "guard",  "name": "Guard",  "cost": 1, "effects": [{ "type": "block", "amount": 5 }] },
  { "id": "thrust", "name": "Thrust", "cost": 1, "effects": [{ "type": "damage", "amount": 9 }, { "type": "draw", "amount": 1 }] }
]
```

```js
const effectHandlers = {
  damage: (effect, ctx) => ctx.target.takeDamage(effect.amount),
  block:  (effect, ctx) => ctx.player.gainBlock(effect.amount),
  draw:   (effect, ctx) => ctx.player.draw(effect.amount),
};

function playCard(card, ctx) {
  for (const effect of card.effects) effectHandlers[effect.type](effect, ctx);
}
```

The system knows effect types. It does not know any individual card.

## Special cases

Suppose the design has a card "Echo: resolve the previous card played again." It cannot be composed from the existing effect types. Of three ways to handle it, only the last is acceptable:

1. Add `if (card.id === "echo")` to `playCard`. The general flow now knows about specific content, and such branches multiply.
2. Rebuild the whole effect system as a general script interpreter. Every piece of content now carries complexity that one special case needed.
3. Give the special case an explicit extension point. The data says `{ "type": "custom", "handler": "repeat_last_card" }`, and the logic is registered by name in one place reserved for special cases. The general flow knows only that an effect type called `custom` is looked up in a registry. It does not know this card.

When a third special case of the same kind appears, consider extracting what they share into a new general effect type.

If the system is not built yet, confirm the boundary of the abstraction with the user first. An example of how to ask:

> My plan for the card system: nearly all cards are described by an effect list (damage, block, draw, apply status, resolved in order), so adding a card means adding data only. "Echo" and "Sacrifice", which you mentioned, cannot be composed from those effects. I will write them as special cases with their own logic, without changing how other cards are structured. Is that the right split? Also, do you expect many more cards that refer to other cards, like Echo? If so, I will make "refer to another card" a general capability.

## How far to abstract

- Build only the effect types, triggers, and conditions that existing and clearly planned content uses. Five cards do not need a scripting engine.
- Extend when new content cannot be expressed. Extending should cost one new handler, not a structural change.
- If the scale and variety of content are unclear, ask the user roughly how many entries and what kinds to expect. The answer sets how many effect types and triggers to prepare.

## Numbers and text

- Balance values (damage, cost, drop rate, move speed, cooldown) are gathered in data or config. Logic contains no hardcoded numbers.
- Feel parameters (animation duration, screen shake magnitude, easing curves) are gathered the same way, because they are tuned repeatedly.
- Player-facing text lives in data or a string table, not inside logic. Numbers in effect descriptions are generated from data.

## Handover

The designer must be able to make everyday content changes without an agent. Check against this table:

| Task | How it should work |
|---|---|
| Change a value | Open a data file or the engine's inspector and edit one field |
| Add an entry of an existing kind | Duplicate an entry and edit its fields. No code |
| Adjust a level | Move things in the scene editor or level tool |
| Replace an image | Overwrite the file of the same name, or reassign it in the inspector |
| Change a line of text | Edit one row of the string table |

Choosing formats:

- Prefer engine-native assets that the designer can edit in the editor: Unity ScriptableObject, Godot Resource (`.tres`), Unreal DataAsset and DataTable.
- Use CSV or a spreadsheet for tabular content (stat tables, loot tables, string tables), which suits bulk editing.
- Use JSON, YAML, or TOML for the rest, with full words as field names.
- Build levels in the engine's scene and tilemap editors, or in a standard tool such as Tiled or LDtk.
- Make identifiers readable (`fire_slime`, not `e_017`).

Avoid:

- Content in large arrays or long if/switch chains in code.
- Positions and sizes tuned by editing numbers in code.
- Art as embedded encoded strings, or as shapes that change only by editing draw code, unless procedural drawing is the chosen art style.
- Content produced by a generator script whose input people cannot edit directly.
- The whole game in one file.

Leave a few lines of how-to notes for each content type, in the data folder or the design document: file location, field meanings, steps to add an entry, how to see it in the game.

## Validate at the data boundary

People make mistakes when editing data: a misspelled effect type, a missing field, a reference to an identifier that does not exist. Check for these where data is loaded, and report the file, the entry, the field, and what was expected. For example:

```
cards.json, entry 14 "thrust": effect type "darw" does not exist. Available types: damage, block, draw
```

This is the most valuable place in the project for a check, because it directly serves the people who take over the content. Once data is inside the game, treat it as correct and do not check it again at every layer.

## Minimal defensive code

| Do not write | Why |
|---|---|
| Null checks and parameter validation between internal calls | The caller is your own code. A wrong argument should fail immediately, and the fix belongs in the caller |
| Fallback defaults (card not found, so substitute an empty card) | Hides the error. In a playtest it appears as strange behavior nobody can explain |
| try/catch around a large block that swallows errors | Same |
| Compatibility with old saves and old data formats during prototyping | The format is still changing. Editing the data is cheaper than maintaining a compatibility layer |
| Just-in-case switches, options, and abstraction layers | Flexibility with no actual need is only more code, and it is harder to change |

Stability comes from structure: clear module boundaries, each rule implemented in one place, data separated from logic. In such code the reach of a change is visible.

Some parts do need rigor: player saves in a released build, payments, accounts, cheat prevention in online play, platform compliance requirements. There, work to the standard of serious software and confirm the required level with the user.
