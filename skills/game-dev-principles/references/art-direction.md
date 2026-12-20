# Art

## Settle the global style first

Before final assets are produced, the project needs an art style guide of one page or less. If there is none, settle it with the user first. It covers:

| Item | What to decide | Example |
|---|---|---|
| Style direction | One sentence and two or three reference images | Low-resolution pixel art, references in `docs/art/ref/` |
| Palette | Primary, secondary, and accent colors, plus a signature color per faction or category | Fixed 16-color palette |
| Outline and shading | Outline or none, its weight and color, flat or gradient shading, light direction | 1-pixel dark outline, light from the upper left, two shading levels |
| Camera angle | Side view, top-down, or isometric, the same everywhere | Top-down, three-quarter view |
| Proportions and detail | Character head-to-body ratio, density of detail | Two heads tall, 32×32 canvas |
| UI treatment | How the UI relates to the scene art in style | Same palette, flat fills, no texture |

Process:

1. Confirm the style direction with the user. If the user has reference images, they take precedence.
2. Produce a small sample set: one character, one piece of environment, one UI element. View them together and check that they fit.
3. Once the user approves, fix the style description as a block of text and include it unchanged in every later generation.
4. Produce in volume.

Skipping the first three steps yields images that each look fine and together do not look like one game. All of them get redone.

## UI art and scene art are separate

Scene art is everything drawn in the game scene: characters, environments, props, effects. UI art is everything drawn on the UI layer. They differ in what sets their size, how sharp they must be, and what they are for. Specify, generate, and store them separately.

| | Scene art | UI art |
|---|---|---|
| Includes | Characters, enemies, terrain, props, backgrounds, effects | Icons, buttons, panels, frames, bars, cursors, fonts |
| Size is set by | The camera and world units: pixels per unit, tile size, how large a character appears on screen | The target resolution and scaling mode: how large icons and buttons must be at the reference resolution to be read and hit |
| Scales with | The camera | The screen, not the camera |
| Design goal | Atmosphere, readable silhouettes, consistency with other scene art | Recognized at a glance, clear at small sizes, does not compete with the scene |
| Production requirements | One pixel density, transparent background, consistent pivot, equal frame size within an animation | Panels and frames that 9-slice, icons at a fixed set of sizes, no text baked into images |

What they share is the palette and the visual motifs (the same corner radius, the same ornament). That is what makes the UI and the scene look like one game.

Common mistakes:

- Generating icons and scene assets from the same prompt at the same size.
- Shrinking a prop sprite and using it as an icon. The detail turns to mush at small sizes.
- Mixing pixel densities in pixel art: one character pixel covers 4 screen pixels while the UI is drawn 1:1 in high resolution. If this is intended, record it in the style guide.
- Placing UI in world space, so it grows and shrinks with camera zoom.

## Technical specs

Decide these before production and record them in the style guide:

- Reference resolution and aspect ratio.
- Scene art: pixels per unit, tile size, canvas sizes for characters and major props.
- UI art: the set of icon sizes, the minimum button size, font sizes.
- Pixel art: whether scaling is integer-only, whether texture filtering is off.
- File format, transparent backgrounds, pivot position.
- Animation: frame size, frame count, frame rate, sprite sheet layout.
- Folders and names: UI art and scene art in separate folders, and file names that are readable identifiers matching the identifiers in content data.

## Producing with generation tools

- Include the fixed style description in every generation and change only the subject.
- Record the prompt, model, parameters, and reference images next to the asset (a text file of the same name, or a manifest in the folder) and reuse them when adding assets later.
- Compare each new batch side by side with existing assets: style, camera angle, light direction, outline, palette. Redo what does not match. Do not make do.
- Keep text out of generated images. The game renders text with fonts.
- Check that the background is actually transparent, that edges are free of fringing, and that dimensions meet the spec.
- Generated images usually need cropping, scaling, and alignment before use. Do this uniformly and to spec.

## Placeholder art

Use placeholders while the style is undecided or final assets are not ready:

- Uniform and simple: flat-colored boxes, simple shapes, single-color icons.
- Obviously temporary, so nothing is mistaken for a final asset.
- Final dimensions, pivots, names, and paths, so replacing the file is the only step later. No code or data changes.
- Do not assemble half-finished pieces in different styles to make a demo look better. An inconsistent screen distorts the user's judgment of the gameplay, and all of it gets redone.
