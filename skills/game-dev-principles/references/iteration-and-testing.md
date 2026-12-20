# Iteration and verification

## Principle

The user's playtest judges whether the gameplay is good. Your verification answers two questions: does the game still run, and did the change take effect? Verification should not take longer than the change.

## Verification by type of change

| Change | Verification |
|---|---|
| A number, a line of text, a single content entry | The data loads without error |
| UI layout, colors, animation, feel parameters | Launch and look at the changed spot, or take one screenshot |
| A new entry of an existing kind (a card, an enemy) | Make it appear once in the game |
| The logic of one rule | Trigger the rule once and check the result. If related tests exist, run only those |
| A new system | Walk through the main flow once |
| Underlying structure (data format, combat resolution, save system, scene transitions) | Run the full existing test suite, then go through the main features that depend on it |
| A milestone or an external release | Full regression. Agree the scope with the user |

When unsure which row applies, use the lighter one and report what was not verified.

## What not to do

- Run the full test suite after a small change.
- Write a batch of smoke tests that click through every screen and feature.
- Add a test for every change.
- Screenshot, self-review, and screenshot again, round after round.
- Write assertions on numbers and gameplay that are still being tuned ("this card deals 6 damage"). The next balance change breaks them, and that failure means nothing.
- Restructure the game for the sake of testing, or add an interface that only tests use.

All of these are fine when the user asks for them.

## When a test is worth writing

For logic that meets all of these:

- It has a definite, correct answer: a damage formula, effect resolution order, pathfinding, saving and loading back, reproducible results from a fixed seed.
- The rule has stabilized and will not change soon.
- Many features depend on it, and its failures are hard to spot in a playtest.

Two other cases: when the same bug appears a second time, add a test for it; and when the user asks.

Such tests are few, run quickly, and cover rule logic only, not UI or presentation.

## What to report

When you deliver a change, report in two or three sentences:

1. What changed.
2. How to see it in the game: where to go and what to do.
3. What was not verified and needs the user's attention.

Example:

> Thrust now deals 7 damage instead of 9 and still draws 1 card. Start a run and it is in the starting deck. I confirmed that the data loads but did not test it in combat.

## Making playtests faster

The bottleneck is often that the user must play for five minutes to reach the thing under test. When you see this, propose a shortcut and let the user decide:

- An entry point that starts directly in a given level, battle, or state.
- Debug commands: grant resources, skip the turn, spawn a given enemy or card.
- Hot reload of data, so a data edit needs no restart.
- A fixed random seed, so a situation can be reproduced.

Add these as the need arises, not all at the start.

## Make failures visible

Light verification depends on problems being visible the moment they occur:

- Report errors directly, naming the content entry and the step. Do not skip silently or substitute a default.
- In development builds, show errors on screen or prominently in the console.
- Validate data at load time (see "Validate at the data boundary" in `content-systems.md`). Do not repeat those checks elsewhere.
