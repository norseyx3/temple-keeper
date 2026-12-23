# Unionize Olympus art guide

Draw a PNG, give it the exact name below, and put it in the folder shown, over the old one. The game uses it with no code changes. Open the project once in the Godot editor after adding files so Godot imports them.

**Where the game stands (2026-12-23):** work is paused before the first playable version. The drawing code for the hall and characters is written but hasn't been run yet, so sizes on screen may still shift a little. The file names and picture sizes below are the ones the code uses.

`art_sheet.png`, next to this guide, shows every stand-in with its name.

## The basics

| Setting | Value |
| --- | --- |
| Characters | 32 x 32 px, transparent background |
| Zeus | 48 x 48 px, transparent background |
| Icons | 16 x 16 px, transparent background |
| Floors | 32 x 32 px, no transparency, repeats on all sides |
| Format | PNG |
| Scaling | Nearest (crisp pixels), done by the game |

Bigger characters work too (48 x 48 or 64 x 64), because the game scales them to fit. Keep them square or they will be stretched, and use one size for all so the pixels match.

## Already good: tiles from Temple Keeper

Your floors stay as they are, and nothing here needs drawing. They are copies in `art/tiles/`, so changing a tile in Temple Keeper doesn't change it here.

- **The hall:** `gate_marble` (the floor, which Claude generated from your wall colours), `zeus_floor`, `zeus_throne`, `zeus_wall_side` and `_2` to `_4`.
- **Places to visit in the morning (screen not built yet):** `room_forge`, `room_grove`, `gate_floor`, `room_shrine`, `room_dormitory`, `room_treasury`, `room_prison`, `room_barracks`, `room_statue`.
- **Spare, not used yet:** `dirt`, `room_range`, `zeus_wall_top`.

## Needed: your followers (`art/units/`)

Every one is a Claude-made stand-in. The four kinds should be recognisable from their outline alone, because fights get crowded.

- **Satyrs:** horns, goat legs, bare chest.
- **Nymphs:** long hair, long dress, leaves or flowers in the hair.
- **Cyclopes:** one big eye, wide shoulders, filling almost the whole picture.
- **Shades:** blue-grey skin, pale eyes, fading out towards the feet.

| File | Who | Kind and trade | What to show |
| --- | --- | --- | --- |
| `ampelos.png` | Ampelos | Satyr, Groundskeeper | Vine leaves in the hair, a bunch of grapes, a leafy staff |
| `skirtos.png` | Skirtos | Satyr, Porter | Carrying a big wooden crate |
| `marsyas.png` | Marsyas | Satyr, Choir | Playing a double pipe |
| `melia.png` | Melia | Nymph, Groundskeeper | Ash tree nymph with a leafy staff, green dress |
| `echo.png` | Echo | Nymph, Choir | Dark hair, violet dress, sound rings from the mouth |
| `ida.png` | Ida | Nymph, Smith | Leather apron and a hammer |
| `arges.png` | Arges | Cyclops, Porter | Holding a block of stone |
| `steropes.png` | Steropes | Cyclops, Smith | Sledgehammer, scorched apron with sparks |
| `brontes.png` | Brontes | Cyclops, Choir | Big red thunder drum and two sticks |
| `salmoneus.png` | Salmoneus | Shade, Smith | Bronze crown and a bronze gong with a lightning mark |
| `ascalaphus.png` | Ascalaphus | Shade, Groundskeeper | A rake and a pomegranate |
| `sisyphus.png` | Sisyphus | Shade, Porter | Old, white beard, pushing the boulder |

## Needed: Zeus and his enforcers (`art/units/`)

| File | Who | What to show |
| --- | --- | --- |
| `zeus.png` (48x48) | Zeus, the final fight | White beard, laurel, white robe, thunderbolt raised in the hand on the right |
| `guard.png` | Temple Guard | Bronze helmet, spear, blue shield with a bolt |
| `overseer.png` | Overseer | Whip and a ledger |
| `eagle.png` | Eagle | Wings spread, seen from the front |
| `gale.png` | Storm Wind | A small whirlwind with a face |
| `automaton.png` | Strikebreaker | Boxy bronze machine with glowing blue eyes; drawn a little larger than the others |
| `kratos.png` | Kratos | Steel armour, huge hammer; drawn a little larger |
| `bia.png` | Bia | Dark red dress, a chain in each hand |

## Needed: icons (`art/icons/`)

The screens that show these aren't built yet, but the files and names are set.

| File | What it stands for | Stand-in |
| --- | --- | --- |
| `satyr.png` | Satyrs | Horned face |
| `nymph.png` | Nymphs | Leafy sprig |
| `cyclops.png` | Cyclopes | One eye |
| `shade.png` | Shades | Ghost |
| `porter.png` | Porters | Crate |
| `smith.png` | Smiths | Hammer |
| `grounds.png` | Groundskeepers | Rake and leaf |
| `choir.png` | The Choir | Music notes |
| `trust.png` | Trust, what you spend to recruit | Handshake |
| `solidarity.png` | Solidarity, your health for the run | Raised fist |
| `wrath.png` | Wrath, how angry Zeus is | Thunderbolt |

## How characters are drawn in the game

- **Feet at the bottom.** Let the feet touch the bottom one or two rows, and centre the body left to right. The game adds the shadow under them, so don't draw one.
- **Facing.** Draw everyone from the front. The game mirrors Zeus's enforcers left to right, so something you draw on the left shows on the right. Followers and Zeus are not mirrored.
- **One picture each.** The game makes them bob, hop, lunge and flash red, so no animation frames are needed.
- **Outline.** The stand-ins have a 1 px near-black outline (`#1c161e`), which keeps them readable on the marble. If you use one, use it on everyone.
- **Leave room at the top.** Health bars sit just above the head, and rank stars at the feet.
- **Size on screen.** A character is about 80 px tall in a 1600 x 900 window and Zeus is 190 px, so big shapes beat fine detail.

## Colours

The look is Greek pottery crossed with a union poster. These are the interface colours, so characters that share some of them will look at home.

| Colour | Hex | Used for |
| --- | --- | --- |
| Ink | `#1b1512` | Backgrounds |
| Terracotta | `#d9824a` | Borders, your half of the hall |
| Cream | `#f3e9d2` | Text |
| Union red | `#c8402f` | The one important button |
| Gold | `#e6bf55` | Ranks, highlights |

## What to draw first

1. The five followers you meet most: `ampelos`, `skirtos`, `melia`, `salmoneus`, then `echo`.
2. `guard` and `zeus`: the guard is in most fights, and Zeus is the finale.
3. The other followers, then the other enforcers.
4. The icons.

## Good to know

- **Don't re-run the drawing tools over your art.** `tools/make_sprites.py` and `tools/make_icons.py` redraw every stand-in and would overwrite your files. `make_sprites.py echo` redraws only Echo.
- **Not replaceable by a picture yet:** panels, buttons, the hex tiles, and fight effects like bolts and shields are drawn by code.
- **Steam:** all the characters and icons here were made by Claude's code. Ones you replace with your own drawings no longer need to be listed as AI-made.
