# Glossary, rules reference, and in-game text

Write the glossary, the rules reference, and all in-game text in the game's language. The examples here are in English. The same rules hold in any language.

## Glossary

The glossary gives each thing exactly one name everywhere. Suggested format:

| Term | Identifier | Definition | Notes |
|---|---|---|---|
| Block | `block` | Absorbs that much damage. Resets to 0 at the start of your turn | Icon: shield |
| Cost | `cost` | Energy paid to play a card | |
| Exhaust | `exhaust` | After being played, the card is removed for the rest of the combat instead of going to the discard pile | Keyword, bold on the card |

For a game in another language, the Term column holds the term in that language and the identifier stays in English.

Upkeep:

- Before implementing a rule, confirm that every concept it uses is in the glossary. Name a missing one as described under "Finding the standard term".
- Identifiers map one-to-one to terms. If the glossary says `block`, the code does not also use `shield`, `armor`, or `def` for the same thing.
- When the user renames a term, change it everywhere (UI text, content data, identifiers, documents), then update the glossary.
- The glossary holds rule concepts only. Ordinary UI words (Start, Back, Settings) are not entries.

## Finding the standard term

Players arrive knowing the vocabulary of the genre. A game that uses that vocabulary needs less teaching, and a term used accurately and consistently is one thing the player never has to work out.

For each concept, take the first source that applies:

1. The user's wording.
2. The project glossary.
3. The standard term in the genre, in the game's language. `standard-terms.md` is a starting list. It covers a small part of what exists, so a concept missing from it may still have a standard term.
4. Research. When you are not sure a standard term exists, or which of several candidates is the most common, search the web before proposing a name. Look at what well-known games in the genre call it, what their official localizations use in the game's language, and what players use on wikis and forums. Choose the term most widely used for that concept in that genre and language.
5. A new name, only for a mechanic unique to this game and only when research finds no established term. Propose it in plain words and let the user decide.

Then:

- Tell the user in one line which term you chose and what it is based on. Record it in the project glossary once the user confirms.
- If you cannot search, say so, propose your best candidate, and mark it as unverified.
- Do not translate a term word for word from another language. Find what players of that language actually call it.
- Do not research what the user has already named.

## Rules reference

The rules reference records the game's rules for the people building the game. What players need to know is taught later through tutorials and onboarding. It is not copied onto the UI.

| # | Rule | Status |
|---|---|---|
| 1 | Draw 5 cards at the start of each turn. Discard your hand at the end of the turn | Settled |
| 2 | Block resets to 0 at the start of your turn | Settled |
| 3 | When a card must be drawn and the draw pile is empty, shuffle the discard pile into the draw pile | Settled |
| 4 | Hand size limit | Open. Proposal: 10, and cards drawn beyond the limit go to the discard pile |

- One rule per row, in a sentence or a few, written with glossary terms.
- When implementation reaches a case the rules do not cover, record it as open with your proposal and ask the user. Do not decide it yourself and write it into code.
- When code and the rules reference disagree, the user's statement decides. Then make both match.

## Invented words and abbreviations

The usual form is several words compressed into a short phrase nobody has seen before. It is most frequent in Chinese text.

The test: would a player who has seen neither the code nor this conversation understand the word? Is it in the glossary? If both answers are no, replace it with plain words. If it names a new mechanic that really needs a name, follow "Finding the standard term".

| Seen in the UI | Problem | Use instead |
|---|---|---|
| EOT Phase | "End of turn" compressed into an abbreviation players have not seen | End of turn |
| AtkAmp +3 | Same | Attack +3 |
| RP: 3 | Undefined letter abbreviation | Action points 3, or an icon with a number |
| Momentum, Synergy, Resolve stacks | A concept the rules do not contain, presented as a stat | Remove it. If it is a real new mechanic, ask the user to name it |
| Battle Overview, Tactical Panel | Decorative panel titles | Usually no title. The content identifies itself |
| Entity, Trigger, Buff instance, phase=2 | Code vocabulary leaking into the UI | The player's wording, for example "Your turn" |
| Damage Resolution Overflow Conversion | Nouns stacked into one phrase | State the rule as a full sentence in the rules reference. Show only the result on screen |

Acceptable abbreviations: ones players already know (HP, MP, Lv., AoE), genre conventions on dense card faces (ATK, DEF), and ones recorded in the glossary.

## Filler

Filler is the assistant's voice inside the game: courtesy, explanation, encouragement, a sentence where a word would do. System text is short and neutral. Text with personality belongs to characters in the game world, and the user sets its tone.

| Seen in the UI | Use instead |
|---|---|
| Congratulations! You have successfully defeated all enemies and won this battle! | Victory |
| Please select a card you would like to play | Nothing. Highlight the playable cards |
| Tip: hover over a card to view its details! | Nothing |
| Click here to end the current turn | End Turn |
| Preparing your next turn... | Nothing. Play a transition animation |
| Unfortunately, you do not have enough energy to play this card | Not enough energy. Or only dim the card and shake it |
| Smart Suggest, One-Click Optimize | Nothing, unless the user designed that feature |

Also avoid emoji as decoration, stacked exclamation marks, chatty interjections, and reader-guiding phrases such as "Let's" and "Next,".

## Effect text

Effect text on cards, skills, and items is content and belongs on screen.

- Use fixed phrasing and glossary terms. The same effect reads the same on every piece of content: "Deal 6 damage." "Gain 5 Block." "Draw 1 card."
- Take the numbers from data instead of typing them, so the text cannot drift from the actual effect when values change.
- Write a keyword (Exhaust, Retain) as the word alone. Its meaning appears on hover or long-press, taken from the glossary definition.
- One sentence per effect. No flavor, no reasons.

## Messages to the user

The same rules apply when you report, ask a question, or describe a change:

- Use glossary terms. If the user says Block, do not say "shield value".
- Do not refer to things by labels you made up while working ("Plan B", "the new resolver", "phase-two logic"). The user never saw those names. Say what the thing is.
- When you mention something in code, say what it corresponds to in the game, not only its identifier.
- Keep it short. The user wants to know what changed and how to see it, not a log of the process.
