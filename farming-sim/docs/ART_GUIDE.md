# First Fruits art guide (farming sim)

"First Fruits" is a working title. This lists every picture the game uses so far, so you can replace them. Draw them in any order: anything you haven't replaced keeps its current picture.

- [art_sheet.png](art_sheet.png): every picture with its file name
- [in_game.png](in_game.png): how they look in the game
- `current_art.zip`: the current PNGs at the right sizes, ready to paint over

**Where the game stands:** paused, unfinished. The title screen (with its small farm) runs. The farm itself doesn't start yet, so new art can only be seen on the title screen for now.

## The basics

| Setting | Value |
| --- | --- |
| Grid | 1 tile = 1 Godot unit, the same as Temple Keeper |
| Ground and building textures | 32x32 px, no transparency |
| Crops | 160x32 px: five 32x32 frames side by side, transparent background |
| Icons | 32x32 px, transparent background |
| Format | PNG, crisp pixels, no anti-aliasing |
| Names | Exactly as listed: lower case, underscores, no spaces |

**Handing art in:** post the PNGs in the farming sim thread and Claude puts them in. If you do it yourself, save over the file of the same name in `farming-sim/art/`, then open the project in Godot once so it imports them.

## Already fine: from Temple Keeper

These are copies of your Temple Keeper set. Nothing to draw.

| File in `art/tiles/` | Used for |
| --- | --- |
| `dirt.png` | River banks |
| `room_statue.png` | Marble floor around the altars |
| `rock_top.png`, `rock_side.png` | Cliffs, loose rocks, the well |
| `water.png` | River. The game softens it, tints it blue and makes it drift |
| `gate_marble.png`, `gate_column.png` | House, altars, Hermes's pillar, the Gate |
| `art/models/acolyte.glb` | You play as the Acolyte |

## What to draw first

In rough order of how much screen each covers:

1. The grasses, starting with `grass_spring`
2. `soil` and `soil_wet`
3. The first crops you meet: `barley`, `hyacinth`, `narcissus`, `anemone`
4. `path`, `roof` and the tree leaves
5. Tool icons, then the other crops and icons

## Ground (`art/tiles/`, 32x32)

Every tile must repeat seamlessly in both directions.

| File | What it is | Notes |
| --- | --- | --- |
| `grass_spring.png` | Farm ground in spring | Most of the screen. Keep it calm, with no big single feature, or the repeat shows. Also used on top of the cliffs, slightly darker. |
| `grass_summer.png` | Summer | Drier, yellower |
| `grass_autumn.png` | Autumn | Ochre, fallen leaves |
| `grass_winter.png` | Winter | Snow |
| `under_ground.png` | Ground of the deep fields (the Underworld) | Dark violet. Crops there are pale, so keep it dark. |
| `path.png` | Dirt paths | Tinted purple by the game in the Underworld |
| `soil.png` | Tilled soil, dry | Furrows run left to right, 8 px apart |
| `soil_wet.png` | The same soil after watering | Must read as wet at a glance: same drawing, clearly darker and cooler |

## Buildings and trees (`art/tiles/`, 32x32)

These wrap around simple 3D shapes, so draw a seamless texture, not an object.

| File | Used for |
| --- | --- |
| `roof.png` | Clay roof tiles: house and well |
| `planks.png` | Door, Hermes's chest, well posts. Also tinted by the game |
| `bark.png` | Tree trunks |
| `leaves_oak.png` | Oaks in spring and summer |
| `leaves_autumn.png` | Oaks in autumn |
| `leaves_winter.png` | Oaks and olives in winter |
| `leaves_olive.png` | Olive trees |
| `leaves_cypress.png` | Cypresses, all year |
| `leaves_under.png` | Poplars in the Underworld |

## Crops (`art/crops/`, 160x32)

Five frames, left to right: **seed, sprout, young, grown, ripe**.

- Plants stand upright and turn to face the camera. The **bottom row of pixels touches the soil**, so root the plant there, centred in its frame.
- The game stretches plants about 25% taller, because the tilted camera squashes them. Draw them at normal proportions.
- Pixels are either solid or see-through. Half-transparent pixels won't work.
- A 1-pixel dark outline helps them stand out from soil and grass.
- **Ripe must be obvious from far away**: that is when a new colour should appear.
- Keep each frame inside its own 32 pixels. Anything over the line shows up in the next frame.
- Withered crops are the same frames, tinted brown by the game.

| File | Crop | Season | Look |
| --- | --- | --- | --- |
| `barley.png` | Barley | Spring to autumn | Green, then gold |
| `hyacinth.png` | Hyacinth | Spring | Fat violet-blue spikes. Apollo's flower |
| `narcissus.png` | Narcissus | Spring | White petals, orange centre |
| `anemone.png` | Anemone | Spring, summer | Blood red, dark centre |
| `moly.png` | Moly | Spring to autumn | Milk-white flower, black root in the myth |
| `grapes.png` | Grapes | Summer, autumn | Vine on a wooden trellis; purple bunches |
| `heliotrope.png` | Heliotrope | Summer | One big golden sun flower |
| `gourd.png` | Hydra Gourd | Summer | Gourd heads on long snaky necks, with eyes |
| `cabbage.png` | Lycurgus Cabbage | Autumn | Big pale green head |
| `saffron.png` | Saffron Crocus | Autumn | Low purple flowers, orange threads |
| `pomegranate.png` | Pomegranate | Autumn | Dark bush, red fruit |
| `teeth.png` | Dragon's Teeth | Spring to autumn | White teeth, then a bronze soldier rising with a spear |
| `asphodel.png` | Asphodel | Underworld | Pale, ghostly white spikes |
| `mint.png` | Mint | Underworld | Bright cool green, lilac tips |
| `poppy.png` | Lethe Poppy | Underworld | Violet petals, dark centre |
| `nightshade.png` | Nightshade | Underworld | Blue-grey bush, near-black berries |
| `mandrake.png` | Mandrake | Underworld | Leaves, then a small root face when ripe |

Weeds are a single 32x32 picture with the same rules: `weed.png` (farm) and `weed_under.png` (Underworld).

## Icons (`art/icons/`, 32x32)

They show in the bag, hotbar and shop at about 30 to 50 px, so a bold shape and a 1-pixel dark outline matter more than detail. In the bag, the stack count covers the bottom right corner and quality stars the bottom left.

- **Tools:** `hoe`, `jug`, `sickle`, `axe`, `pick`
- **Goods:** `wood`, `stone`, `fibre`, `ash` (altar ash), `olive`, `bread`
- **Harvested crops:** one for each crop, with the crop's file name, such as `barley.png`. A single flower or fruit reads better than the whole plant.
- **Seed bags:** the same names with `seed_` in front, such as `seed_barley.png`. All 17 share one bag with a small crop on it, so drawing one empty bag first saves work. Send the empty bag and Claude can put the crops on it.

## 3D models (optional)

Blockbench, exported as `.glb` into `art/models/`, by the same rules as Temple Keeper's guide.

| File | What it is |
| --- | --- |
| `sown.glb` | Sown Man, the bronze helper grown from Dragon's Teeth. Built from plain boxes until there's a model. Use the Acolyte's size and its animation names: `loop_idle`, `loop_walk`, `attack` |

The house, altars, Gate, well, trees and the tool in the Acolyte's hand are built by code. They can't be swapped for models yet; only their textures can.

## No art slot yet

Panels, buttons, the logo, the title picture and god portraits have no files to replace yet. The title is plain text in Cinzel Decorative, and the title background is the live farm.

## Style

- Same as Temple Keeper: retro pixel art, a small shared palette, no painted light or shadow from one side.
- The farm is warm and bright, the opposite of the dark mountain. The Underworld is cool and violet.
- Flowers should be the most saturated thing on screen; keep ground and buildings quieter.

## Who made what (for Steam's AI disclosure)

Except for the Temple Keeper set above, every picture listed here is a placeholder drawn by Claude's code (`tools/make_art.py`). Replacing one takes it off the AI list. Never run that script with `--force` once your art is in: it would overwrite your files. Without it, existing pictures are left alone.
