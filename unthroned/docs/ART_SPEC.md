# Unthroned art guide

Everything you can replace in the roguelite, with exact file names and sizes. It follows the Temple Keeper guide, so the same tools, palette and Blockbench settings work here.

**Short version:** the floors and walls are your Temple Keeper tiles and can stay. What still needs you is the characters, the relic and weapon pictures, and the menus.

## What works today

| Kind | Replace it by | Works now? |
|---|---|---|
| Floors, walls, columns | Saving over the PNG in `art/` with the same name | Yes |
| Sounds | Adding a file to `sounds/` with the right name | Yes |
| Fonts | Already your two (Cinzel Decorative and Inter Tight) in the next version | Yes |
| Characters and bosses (`.glb`) | `art/models/<name>.glb` | **Not yet.** The names below are reserved. |
| Weapons, props, icons, frames, title art | The folders below | **Not yet.** The names below are reserved. |

You can draw the "not yet" pieces now: the names and sizes won't change. When the first one is ready, tell Claude and the game gets its loader, the way the Acolyte did.

After adding or changing a file, open the project in Godot once so it imports, then press Play. Don't delete a tile without putting a new one in its place: unlike Temple Keeper, a missing tile here has no placeholder.

*Next version* below means it is in the half-finished v0.2, not in the prototype you have.

## What to draw first

1. **Zeus.** He is on screen the whole game.
2. **Tide Raider and Harpooner**, the two most common foes. If you make them for Temple Keeper, the same models do both games.
3. **The Minotaur**, the first boss.
4. **The 12 relic icons.** Their cards have no picture at all.
5. **The title background.**

## Characters (3D models)

Right now these are plain shapes built in code. Files go in `art/models/`.

**Size:** 16 Blockbench units = 1 tile. The heights are what the game uses today, so a model at that height fits its hit area. A model made for Temple Keeper is smaller, and that's fine: Claude can scale it when it goes in, so don't make it twice.

| Status | File | Who | Height (units) | Must be readable |
|---|---|---|---|---|
| Needed | `zeus.glb` | The player | 24 | Crown, white beard, blue cloak. No weapon in his hand (see Weapons). |
| Needed | `tide_raider.glb` | Tide Raider | 17 | Fin crest, short spear |
| Needed | `harpooner.glb` | Harpooner | 16 | Three harpoons on the back |
| Needed | `wall_breaker.glb` | Wall Breaker | 21 | Big, heavy hammer |
| Needed | `siren.glb` | Siren | 16 | Long hair, shell horn |
| Needed | `minotaur.glb` | Boss 1 | 32 | Horns, double axe |
| Next version | `hippocamp_rider.glb` | Rider, charges in a line | 18 | Lance, sea horse mount |
| Next version | `tide_priest.glb` | Priest, shields others | 16 | Tall hat, glowing staff |
| Next version | `urchin.glb` | Urchin, runs up and bursts | 10 | A ball of spikes |
| Next version | `shell_guard.glb` | Guard, blocks from the front | 18 | A large round shell shield |
| Next version | `tidewyrm.glb` | Boss 2 | 35 | Sea serpent, back fin, rises out of the floor |
| Next version | `poseidon.glb` | Boss 3 | 32 | Trident, sea-blue cloak, gold crown |
| Needed | `hoplite.glb` | Ally from the Barracks | 16 | Round bronze shield, red crest |
| Needed | `archer.glb` | Ally from the Range | 16 | Bow, flat hat |
| Needed | `convert.glb` | Ally from the Penitentiary | 16 | A raider with a gold crest |
| Next version | `hound.glb` | Cerberus pup | 10 | Three heads |

**Champions** (next version) are any foe made 25% bigger with a gold crown on top. No extra model needed.

**Colours:** Zeus's side wears cream, bronze and storm blue. Poseidon's side wears sea green, teal and coral. In a crowded fight this is how a player tells friend from foe, so keep the two sets apart.

### Setup

The same as the "3D models" section of Temple Keeper's guide:

- Blockbench, **Generic Model**, exported as binary glTF (`.glb`).
- Feet on Y = 0, in the middle, facing **north** (toward -Z).
- 32 texture pixels per tile (1 unit = 2 texture pixels). One texture per model.
- About 6 to 30 cubes. No smoothing, no painted lighting.

### Animations

| Name | Length | What |
|---|---|---|
| `idle` | 1 to 2 s | Breathing |
| `walk` | 0.4 to 0.6 s | Two steps. This game is quick, so shorter than in Temple Keeper. |
| `attack` | 0.3 to 0.5 s | The blow itself. The red warning on the floor shows the wind-up. |
| `die` | 0.3 s | Optional. Bodies vanish fast to keep the floor clear. |

Zeus can also have `dash` (0.16 s, a lunging pose), `throw` (0.2 s) and `attack_heavy` (0.45 s, the third blow). The bosses can have `charge` (Minotaur), `dive` (Tidewyrm) and `cast` (Poseidon). Without them, `attack` is used.

## Weapons (3D models)

The first is in the prototype, the rest are in the next version. Files go in `art/models/`. Model them upright with the grip at 0,0,0.

| File | Weapon | Length (units) |
|---|---|---|
| `weapon_sceptre.glb` | Sceptre of Zeus: gold rod, lightning tip | 32 |
| `weapon_spear.glb` | Spear of Athena: long and narrow | 40 |
| `weapon_hammer.glb` | Hammer of Hephaestus: huge head | 26 |
| `weapon_bow.glb` | Bow of Artemis: gold | 21 |

## Props (3D models)

All optional. Files go in `art/models/`.

| File | What | Size (units) |
|---|---|---|
| `pillar.glb` | Pillar the Minotaur can knock down | 18 wide, 33 tall |
| `door.glb` | The way out, a small temple front | 50 wide, 40 tall. Leave the middle open: the game fills it with coloured light. |
| `brazier.glb` | Fire bowl in the back corners (next version) | 8 wide, 11 tall |
| `spring.glb` | Healing pool (next version) | 70 wide, 4 tall |
| `spikes.glb` | Spikes that burst from the floor (next version) | 32 wide, 12 tall |
| `olive.glb` | Healing drop (next version) | 5 wide, 5 tall. Temple Keeper's olive works. |

## Floors and walls

These come from Temple Keeper. **Nothing here needs drawing.** If you change one in Temple Keeper, tell Claude to copy it over: this game has its own copies.

Files go in `art/`. Floors and tops are 32x32, wall sides are 32x48.

| File | Where you see it |
|---|---|
| `zeus_floor`, `zeus_wall_top`, `zeus_wall_side` | A chamber once it's yours, and the last temple (next version) |
| `poseidon_floor`, `poseidon_wall_top`, `poseidon_wall_side` | Enemy chambers (all of them in the prototype, the Drowned Hall in the next version) |
| `rock_top`, `rock_side`, `dirt` and their `_2` versions | The Labyrinth, the first temple (next version) |
| `gate_column` | Pillars and door columns |
| `room_barracks_fill` | Barracks |
| `room_range_fill` | Archery Range (next version) |
| `room_prison_fill` | Penitentiary (next version) |
| `room_forge` | Forge (next version) |
| `room_shrine` | Shrine, and the Baths tinted blue |
| `room_statue_fill` | Statue of Zeus, and the Oracle's Cave tinted purple (next version) |
| `gate_floor` (96x96, shrunk onto each tile) | Gorgon's Gallery, tinted green |
| `room_grove_fill` | Olive Grove |
| `room_dormitory` | Dormitory |
| `room_treasury` | Treasury |
| `room_sentry` | Watchtower (next version) |
| `gate_marble` | Theatre, tinted pink (next version) |

In the prototype, the rooms marked "next version" use other tiles recoloured.

**For a floor of their own,** these rooms borrow a tinted one today. All are optional, 32x32, and Claude points the room at the new file:

| File | Room | Idea |
|---|---|---|
| `room_gorgon.png` | Gorgon's Gallery | Grey-green stone, a carved snake ring |
| `room_theatre.png` | Theatre | Worn stage boards or a mask mosaic |
| `room_baths.png` | Baths | Small wet tiles, pale blue |
| `room_stables.png` | Stables | Straw over packed earth |
| `room_oracle.png` | Oracle's Cave | Dark rock with violet cracks |

The game darkens enemy floors to about half brightness so the red warnings stand out. Draw floors at normal brightness, and avoid strong red or orange in them.

## Icons

PNG, transparent background, 1-pixel dark outline. Files go in `art/ui/icons/`.

**Relics, 32x32** (shown large on the choice cards; all next version):

| File | Relic | File | Relic |
|---|---|---|---|
| `relic_medusa` | Medusa's Eye | `relic_hydra` | Hydra's Tooth |
| `relic_sandals` | Winged Sandals | `relic_thread` | Ariadne's Thread |
| `relic_aegis` | The Aegis | `relic_icarus` | Icarus's Wing |
| `relic_pandora` | Pandora's Jar | `relic_collar` | Collar of Cerberus |
| `relic_lion` | Nemean Pelt | `relic_midas` | Hand of Midas |
| `relic_horn` | Horn of Plenty | `relic_eagle` | Eagle Feather |

**Small icons, 16x16:**

- On screen in every fight: `bolt` (a thunderbolt you can throw), `wrath`
- Money between runs: `ambrosia` (next version)
- Doors (next version): `door_temple`, `door_relic`, `door_ambrosia`, `door_spring`, `door_boss`

The rooms don't need icons: their cards show the floor tile.

## Menus and title

Files go in `art/ui/`. The frames are the same as Temple Keeper's (24x24 or 24x16, with the outer 6 pixels kept as drawn), so **one set can do both games**.

| File | What | Size |
|---|---|---|
| `panel.png` | Behind menus | 24x24 |
| `card.png`, `card_hover.png` | The room and relic cards | 24x24 |
| `button.png`, `button_hover.png`, `button_pressed.png`, `button_disabled.png` | Buttons | 24x16 |
| `bar.png`, `bar_fill.png` | Health, Wrath and boss bars. Draw the fill in greys: the game colours it. | 16x8 |
| `title_bg.png` | Title background. Keep the middle calm, the text sits there. | 1600x900, or 400x225 pixel art |
| `logo.png` | The game's name, transparent background. "Unthroned" is still a working title, so leave this for last. | About 800x200 |
| `icon.png` | Window and Steam icon | 256x256 |

## Effects

Lightning, sword sweeps, rings and the red floor warnings are drawn by code, and they change size with every attack, so there are no files for them. Tell Claude if you'd like a different colour or shape.

## Sounds

Add `<name>.wav`, `.ogg` or `.mp3` to `sounds/`. For variety, add `<name>_2`, `<name>_3` and so on: one is picked at random. Anything missing keeps the stand-in sound.

- **Fighting:** `hit`, `trap` (Zeus is hurt), `lightning` (throwing a thunderbolt), `thunderclap` (Wrath), `death`, `rock_break` (heavy slams, a pillar falling)
- **Foes:** `song` (Siren), `roar` (bosses)
- **Rewards:** `chime` (chamber cleared), `favor` (room consecrated), `victory`, `defeat`, `click`
- **Next version:** `dash`, `swing`, `bow`, `splash` (waves), `heal`, `gold` (ambrosia)

## Style

The rules are the same as in Temple Keeper: retro pixel art, 16 to 32 colours shared across the set (load `temple.gpl`), and no painted light or shadow. One thing differs: **the camera is fixed and looks steeply down**, so heads, shoulders and weapons matter most. Check each model from above, not from the side.

## For Steam's AI disclosure

These files were made or partly made by Claude, not drawn by you: `gate_column`, `gate_marble`, `dirt_2`, `rock_top_2`, `rock_side_2` and every tile ending in `_fill` (your room floors with the border painted out). Your other tiles carry the same small touch-ups as in Temple Keeper. The character shapes and stand-in sounds are also made by Claude's code. Anything you redraw comes off this list.
