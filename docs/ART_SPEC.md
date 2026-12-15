# Tile and wall art spec

Drop PNG files into `art/tiles/` with the exact names below. The game picks them up automatically; any file that is missing falls back to a flat placeholder colour. Open the project in the Godot editor once after adding files so Godot imports them, then press Play.

## The basics

| Setting | Value |
| --- | --- |
| Grid | 1 tile = 1 Godot unit (1 x 1) |
| Wall height | 1.5 tiles (change `WALL_HEIGHT` in `scripts/config.gd`) |
| Floor and block-top textures | 32 x 32 px |
| Wall side textures | 32 x 48 px (same 1 : 1.5 shape as the wall face) |
| Format | PNG, no transparency |
| Filtering | Nearest (crisp pixels), set by the game |
| Tiling | Every texture must repeat seamlessly left-right; floors and tops also top-bottom |

## Files

| File | Size | What it is | Notes |
| --- | --- | --- | --- |
| `rock_top.png` | 32x32 | Top of diggable rock, seen from above | Paint it dark. It is most of the screen, and dark tops make the dug-out temple pop. |
| `rock_side.png` | 32x48 | Wall face of diggable rock | Top row of pixels = top of the wall. Rough, cracked, earthy. |
| `bedrock_top.png` | 32x32 | Top of undiggable rock | Must read as "can't dig" at a glance: darker, smoother or crystalline. |
| `bedrock_side.png` | 32x48 | Wall face of bedrock | |
| `fortified_top.png` | 32x32 | Top of a wall your Acolytes have fortified | Dressed stone blocks; should look built, not natural. |
| `fortified_side.png` | 32x48 | Wall face of a fortified wall | Masonry, maybe a bronze band or Greek key pattern. |
| `gold_top.png` | 32x32 | Top of a gold vein | Rock with obvious gold flecks. |
| `gold_side.png` | 32x48 | Wall face of a gold vein | Gold should be visible from the side too. |
| `orichalcum_top.png` | 32x32 | Top of an orichalcum seam | Reddish-orange metal, glinting; must read differently from gold. |
| `orichalcum_side.png` | 32x48 | Wall face of an orichalcum seam | Same metal seen from the side. |
| `dirt.png` | 32x32 | Floor that's been dug but not claimed | Rough, brown, a bit messy. |
| `claimed.png` | 32x32 | Floor your Acolytes have claimed | White marble tiles with a thin bronze or blue border. This is "your territory". |
| `throne_floor.png` | 32x32 | The 3x3 floor under the Throne | Richer marble, storm-blue inlay, perhaps a lightning motif. |
| `water.png` | 32x32 | Underground lake surface | Dark blue-green; it sits slightly below floor level. |
| `gate_floor.png` | 32x32 | Floor under the Pilgrim Gate | Worn marble steps. |
| `rival_floor.png` | 32x32 | Poseidon's temple floor | Sea-green tiles, shells, wave pattern. |
| `rival_throne_floor.png` | 32x32 | Floor under Poseidon's Throne | Deep blue mosaic. |
| `room_treasury.png` | 32x32 | Treasury floor | Gold-trimmed flagstones. Gold piles are drawn on top by the game. |
| `room_dormitory.png` | 32x32 | Dormitory floor | Woven rugs or reed mats; beds are drawn on top. |
| `room_grove.png` | 32x32 | Olive Grove floor | Grass and soil; olive trees are drawn on top. |
| `room_shrine.png` | 32x32 | Shrine floor | Blue-and-white mosaic, lightning or eagle motif. |
| `room_barracks.png` | 32x32 | Barracks floor | Packed sand training ground with a bronze edge. |
| `room_range.png` | 32x32 | Archery Range floor | Trampled grass or sand with white lane lines. |
| `room_statue.png` | 32x32 | Statue of Zeus floor | Polished marble around the statue's plinth (the statue is drawn by the game). |
| `trap_spikes.png` | 32x32 | Spike Trap floor | Floor flagstone with a bronze grate (spikes are drawn by the game). |
| `trap_gaze.png` | 32x32 | Gorgon's Gaze floor | Floor flagstone with a carved snake ring (the stone head is drawn by the game). |
| `unknown.png` + `unknown_side.png` | 32x32 / 32x48 | Unexplored rock | Very dark, featureless stone. Should look darker than ordinary rock. |
| `room_door.png` | 32x32 | Floor under a Bronze Door | Bronze threshold plate. The door frame is drawn on top. |
| `room_prison.png` | 32x32 | Penitentiary floor | Dark worn stone with a drain grate; bars are drawn on top. |

## Style guide

- **Retro pixel art.** Aim for around 16 to 32 colours across all tiles so they feel like one set.
- **Don't paint lighting.** No baked shadows or highlights from one side; the game lights the tiles with torches and the cursor light. A little soft texture shading inside a stone is fine.
- **Zeus's temple:** white and cream marble, bronze trim, storm blue accents. **The mountain:** warm greys and browns.
- **Read from far away.** The camera usually shows tiles at about 40 to 70 px on screen, so big shapes beat fine detail.

## Tools

[LibreSprite](https://libresprite.github.io/) and [Piskel](https://www.piskelapp.com/) are free; [Aseprite](https://www.aseprite.org/) is the paid favourite. Set the canvas to the size in the table and turn on tiled preview mode to check seams.

## Sounds

The game makes simple placeholder sounds from sine waves and noise. To replace one, put a `.wav` or `.ogg` with the same name in `art/sounds/`. Short (under 1 second), mono is fine.

`dig`, `rock_break`, `gold`, `claim`, `hit`, `lightning`, `thunderclap`, `summon`, `favor`, `chime` (level up, new follower, convert), `alarm` (raids, Throne attacked), `death`, `pickup`, `drop`, `lock` (prisoner locked up), `victory`, `defeat`.

## Coming later

Random variants (`rock_side_2.png`, `rock_side_3.png`) to break up repetition, rival-faith claimed floor, room furniture models (beds, trees, altars) and doors. These names aren't wired up yet.
