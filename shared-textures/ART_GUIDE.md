# Shared texture guide

How to replace any of the painted pictures in the hero shooter and the arena brawler. Temple Keeper's guide is its own `ART_SPEC.md`.

## The look

- **Smooth, not pixels.** Soft brushes are fine here.
- **Big shapes, few marks.** Put detail at the edges of a stone and leave its middle calm.
- **Cool shadows, warm lights.** Shadows lean blue-violet, lights lean cream. A thin light edge on top of each stone, darker below.
- **Quieter than the fighters.** Middle brightness and little colour. Pure red, blue and green belong to foes, friends and you.

## Sizes

| Files | Size | Covers | Must repeat |
|---|---|---|---|
| Surfaces, such as `marble_wall.png` | 1024x1024 | 4 x 4 metres | Both ways |
| `ground_*.png` | 1024x1024 | 8 x 8 metres | Both ways |
| `band_*.png` | 1024x256 | 4 metres long, scaled to fit | Left to right |
| `emblem_*.png` | 1024x1024, see-through outside the circle | About 10 metres across | No |
| `fx_flame.png`, `fx_smoke.png` | 1024x1024, 4 x 4 frames in reading order | | Last frame leads to the first (flame) |
| Other `fx_*.png` | 256x256 (clouds 512x256, bolt 256x1024) | | No |

512x512 works too; it is only softer up close.

## The extra two files

Each surface has `NAME_n.png` (bumps) and `NAME_orm.png` (shade, shine and metal). You only need to paint `NAME.png`. If your new picture has different shapes from the old one, tell Claude, and the other two can be made again from yours. Otherwise the old bumps show through.

## Colour is added later for these

`band_*`, `paint_*` and `fx_*` are grey on purpose, because the game colours them. In effects, white becomes the hot centre, light grey the colour itself, dark grey the deeper edge.

## What to paint first

1. `flagstone`, `marble_floor`, `marble_wall`: most of what you see in the hero shooter.
2. `ground_marble`, `ground_temple`, `ground_meadow`, `ground_gravel`: the brawler's four arenas.
3. The four emblems: they give each arena its face.

`docs/sheet.jpg` shows every surface, and `docs/effects.jpg` the effects. All of them are stand-ins until you paint them.
