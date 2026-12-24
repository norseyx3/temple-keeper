# Tile and wall art spec

Drop PNG files into `art/tiles/` with the exact names below. The game picks them up automatically; any file that is missing falls back to a flat placeholder colour. Open the project in the Godot editor once after adding files so Godot imports them, then press Play.

## Naming: one set per god

Walls belong to a side. A side with no wall art of its own (spare PvP sides for now) gets Zeus's walls recoloured in its colour (see scripts/factions.gd).

Anything that belongs to one god starts with that god's name, so more gods can be added later without renaming: `zeus_floor.png`, `zeus_throne.png`, `zeus_wall_top.png`, `zeus_wall_side.png`, `poseidon_floor.png`, `poseidon_throne.png`. A new god gets the same files with its own name (for example `hades_floor.png`). Shared things like rock, gold, water and the rooms have no god in the name.

(The old names `claimed.png`, `fortified_top.png` and so on still work, but use the new ones.)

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

**Done** means ian has drawn it (variants count as extras). **Needed** means the game still shows a flat placeholder colour. 15 are done and 20 still need drawing. **Placeholder** means Claude drew a stand-in (listed in art/PLACEHOLDERS.md); replace it whenever you like.

| Status | File | Size | What it is | Notes |
| --- | --- | --- | --- | --- |
| Done | `rock_top.png` | 32x32 | Top of diggable rock, seen from above | Paint it dark. It is most of the screen, and dark tops make the dug-out temple pop. |
| Done | `rock_side.png` | 32x48 | Wall face of diggable rock | Top row of pixels = top of the wall. Rough, cracked, earthy. |
| Done | `bedrock_top.png` | 32x32 | Top of undiggable rock | Must read as "can't dig" at a glance: darker, smoother or crystalline. |
| Done | `bedrock_side.png` | 32x48 | Wall face of bedrock | |
| Done | `zeus_wall_top.png` | 32x32 | Top of a wall your Acolytes have fortified | Dressed stone blocks; should look built, not natural. |
| Done | `zeus_wall_side.png` | 32x48 | Wall face of a fortified wall | Masonry, maybe a bronze band or Greek key pattern. |
| Done | `poseidon_wall_top.png`, `poseidon_wall_side.png` | 32x32, 32x48 | Poseidon's fortified walls (his temple is walled in them) | Zeus's wall top with the gold turned to blues; the rock fill comes from rock_top.png like Zeus's. |
| Done | `gold_top.png` | 32x32 | Top of a gold vein | Rock with obvious gold flecks. |
| Done | `gold_side.png` | 32x48 | Wall face of a gold vein | Gold should be visible from the side too. |
| Done | `orichalcum_top.png` | 32x32 | Top of an orichalcum seam | Blue-green, glinting (ian's look); must read differently from gold and from ivy. |
| Done | `orichalcum_side.png` | 32x48 | Wall face of an orichalcum seam | Same metal seen from the side. |
| Done | `dirt.png` | 32x32 | Floor that's been dug but not claimed | Rough, brown, a bit messy. |
| Done | `zeus_floor.png` | 32x32 | Floor your Acolytes have claimed | White marble tiles with a thin bronze or blue border. This is "your territory". |
| Done | `zeus_throne.png` | 96x96 (or 32x32) | The 3x3 floor under the Throne | One 96x96 picture is cut across the nine tiles; a 32x32 tile repeats on each. |
| Done | `water.png` | 32x32 | Underground lake surface | Dark blue-green; it sits slightly below floor level. |
| Done | `gate_floor.png` | 32x32 or 96x96 | Floor under the Pilgrim Gate | A 96x96 picture is cut across the 3x3 Gate (like the Throne). The middle tile is the glowing bottom of the arrival pit. Light parts read as raised, dark parts as sunken. |
| Done (generated) | `gate_marble.png`, `gate_column.png`, `prop_grit.png` | 32x32 | Gate stonework, fluted columns, grit for plain props | Made by tools/make_marble.py from zeus_wall_side colours. Redraw any of them to replace. |
| Done | `poseidon_floor.png` | 32x32 | Poseidon's temple floor | Teal slabs, navy grout, gold trident. |
| Done | `poseidon_throne.png` | 96x96 | Floor under Poseidon's Throne | Cut across the 3x3 like Zeus's; a winged horse in the middle. |
| Done | `room_treasury.png` | 32x32 | Treasury floor | Hya's checked marble; grit added. |
| Done | `room_dormitory.png` | 32x32 | Dormitory floor | A rug: the key band on the top edge (rows 0-6) is run around the room's outline by the game, with corner squares, and a round medallion on every tile whose 8 neighbours are rug. Weave added by tools/rug_weave.py. |
| Done | `room_grove.png` | 32x32 | Olive Grove floor | Hya's dirt with a tree pit and a grass border. The grass only runs round the room's outline (`room_grove_fill.png`, made by Claude, is used inside). |
| Done | `room_shrine.png` | 32x32 | Shrine floor | Hya's blue and gold mosaic; light grain added. |
| Done | `room_barracks.png` | 32x32 | Barracks floor | Hya's packed sand with a 3 px bronze frame. The frame only runs round the room's outline (`room_barracks_fill.png` is used inside). |
| Needed | `room_range.png` | 32x32 | Archery Range floor | Trampled grass or sand with white lane lines. |
| Needed | `room_statue.png` | 32x32 | Statue of Zeus floor | Polished marble around the statue's plinth (the statue is drawn by the game). |
| Placeholder | `trap_spikes.png` | 32x32 | Spike Trap floor | Floor flagstone with a bronze grate (spikes are drawn by the game). |
| Placeholder | `trap_gaze.png` | 32x32 | Gorgon's Gaze floor | Floor flagstone with a carved snake ring (the stone head is drawn by the game). |
| Optional | `unknown_top.png` + `unknown_side.png` | 32x32 / 32x48 | Unexplored rock | Not needed: the game darkens unexplored rock itself. Only draw these for a different look. |
| Needed | `room_door.png` | 32x32 | Floor under a Bronze Door | Bronze threshold plate. The door frame is drawn on top. |
| Needed | `room_prison.png` | 32x32 | Penitentiary floor | Dark worn stone with a drain grate; bars are drawn on top. |
| Needed | `room_forge.png` | 32x32 | Forge floor | Scorched flagstones, soot, a few ember cracks. The anvil and hearth are drawn on top. |
| Needed | `room_sentry.png` | 32x32 | Sentry Post floor | Plain stone with a bronze ring where the sentry stands. |
| Done | `bridge.png` | 32x32 | Bridge planks over water | Wooden planks running left-right with dark gaps; the game adds the seams between tiles. |
| Placeholder | `trap_fire.png` | 32x32 | Greek Fire trap floor | Flagstone with a bronze nozzle grate and scorch marks. |
| Placeholder | `trap_boulder.png` | 32x32 | Rolling Boulder trap floor | Flagstone with a groove or ramp lip; the boulder is drawn by the game. |

## What to draw next

Done so far (thank you!): gate floor, all five starting rooms, Poseidon's floor and throne, every researched room (Penitentiary, Range, Door, Sentry, Forge, Bridge, Statue), the logo, and the Acolyte model.

Still to draw, in rough order of how much screen they cover:

1. Traps (researched at the Forge): `trap_spikes`, `trap_fire`, `trap_gaze`, `trap_boulder` (32x32 floors, like the rooms).
2. UI: `panel`, `button` (+ hover/pressed), then icons `gold`, `faith` and the rooms. See "UI elements".
3. Title screen: `title_bg.png` behind your logo, and `icon.png` for the window and Steam.
4. Paint the Zeus base models (Hoplite, Oracle, Archer and the rest) when they're ready.

## Style guide

- **Retro pixel art.** Aim for around 16 to 32 colours across all tiles so they feel like one set.
- **Don't paint lighting.** No baked shadows or highlights from one side; the game lights the tiles with torches and the cursor light. A little soft texture shading inside a stone is fine.
- **Zeus's temple:** white and cream marble, bronze trim, storm blue accents. **The mountain:** warm greys and browns.
- **Read from far away.** The camera usually shows tiles at about 40 to 70 px on screen, so big shapes beat fine detail.

## Making tiles in LibreSprite

LibreSprite is free and works well for this. [Piskel](https://www.piskelapp.com/) and [Aseprite](https://www.aseprite.org/) work the same way if you ever switch.

**One-time setup**

1. Open LibreSprite and go to **Edit > Preferences > Grid & Background**. Set the grid to 8 x 8 so you can see quarters of a tile.
2. Make a palette: open any tile, pick your 16 to 32 colours, then **Palette > Save Palette** (the menu on the palette strip) as `temple.gpl`. Load it for every new tile so the set matches.

**Making one tile**

1. **File > New** (Ctrl+N). Width and height from the Files table: **32 x 32** for tops and floors, **32 x 48** for wall sides. Colour mode **RGBA**, background **Transparent** (it doesn't matter for floors since you fill every pixel).
2. Zoom in (scroll wheel or the number keys) and draw with the **Pencil** (B). Leave anti-aliasing off; every pixel should be a single solid colour.
3. Check the seams: **View > Tiled Mode > Tile in both axes**. The tile repeats around itself, so any edge that doesn't line up shows straight away. Turn it off the same way.
4. **File > Save As**, set the file type to **PNG**, and save straight into the game's `temple-keeper/art/tiles/` folder with the exact name from the Files table, for example `zeus_floor.png`. Lower case, underscores, no spaces.
5. Also keep a `.ase` copy (Save As again with `.ase`) somewhere outside the game folder if you want layers later. The game only reads the PNGs.

**Seeing it in the game**

Open the project in Godot once after adding or changing PNGs so it imports them (it does this automatically when the editor opens), then run the game. Any name the game doesn't recognise is simply ignored, and a missing file falls back to the built-in placeholder, so you can do tiles one at a time.

**Tips**

- Start with `rock_top.png`, `rock_side.png` and `zeus_floor.png`. They cover most of the screen.
- Fortified walls now fill in the corner where two fortified walls meet, so `zeus_wall_top.png` and `zeus_wall_side.png` show up as solid runs. Make sure their edges tile cleanly in every direction.
- Keep wall sides darker at the very bottom row only if you like a grounded look; avoid a light direction otherwise.

## Tools (all free)

| For | Start with | Also good | Notes |
|---|---|---|---|
| Tiles and textures | LibreSprite (what you use) | Pixelorama | 32x32, load `temple.gpl` for the palette. |
| UI pieces and icons | LibreSprite | Pixelorama | See "UI elements" below: frames are 9-slice with a 6-pixel border, icons 16x16. |
| 3D models | **Blockbench** (blockbench.net) | Blender (powerful, much harder), MagicaVoxel (voxel models) | Blockbench matches the pixel style and exports `.glb`. See "3D models" below. |
| Sound effects | **ChipTone** (sfbgames.itch.io/chiptone, runs in the browser) | jsfxr (browser), Audacity (record and edit) | Record real sounds (stone scrapes, cloth, your voice) on your phone, then trim them in Audacity. |
| Music | **GarageBand** (free on iPhone, iPad and Mac) or **BandLab** (browser and phone) | Bosca Ceoil Blue (simplest), LMMS (full free studio, Windows) with the free Surge XT synth | Export `.ogg` or `.wav`; see docs/SOUND_SPEC.md for names and lengths. |
| Voice-over | Your phone's voice memo app + Audacity | | Quiet room, phone 20 cm from your mouth; trim and normalise in Audacity. |

**Steam and licences:** anything you make yourself is fine. Sounds from free libraries are only safe if they're CC0 (public domain), for example Freesound.org with the "Creative Commons 0" filter. Keep a note of any you use.

## UI elements

The menus, side panel, tabs, bars and tooltips can all use your art (v0.4.191). Put PNGs in `art/ui/`. Anything you haven't drawn keeps the current look, so you can do one piece at a time and see it in the game straight away.

**Starter templates** are in `docs/ui_templates/` at the right sizes (a plain bronze frame). Copy one into `art/ui/`, open it in LibreSprite and paint over it.

### Frames (9-slice)

These stretch to any size. The outer **6 pixels on each side stay as drawn**: corners never stretch, the edges stretch along their length, and the middle fills the rest (see `docs/ui_templates/slicing_guide.png`). Keep detail like rivets and corner ornaments inside those 6 pixels, and keep the middle plain or a soft repeating texture. On a small piece the border is at most a third of the shorter side, so the 24x16 buttons and tabs keep 5 pixels and the 16x8 bars keep 2. Draw them bigger (for example 36x24) if you want the full 6.

| File | What it is | Template size |
|---|---|---|
| `panel.png` | Side panel, pause menu, popups and the tab page | 24x24 |
| `button.png` | Every button. If you only draw this one, it's used for all states | 24x16 |
| `button_hover.png` | Mouse over a button | 24x16 |
| `button_pressed.png` | Held down, or a selected tool | 24x16 |
| `button_disabled.png` | Can't be used yet (locked or too expensive) | 24x16 |
| `tab.png`, `tab_off.png`, `tab_hover.png` | The Rooms / Powers / Followers tabs: chosen, not chosen, mouse over | 24x16 |
| `bar.png`, `bar_fill.png` | Progress bars: the empty back and the fill | 16x8 |
| `tooltip.png` | Tooltip background | 24x24 |
| `frame.png` | Frame around the minimap (only the 6-pixel border shows; the middle is covered by the map) | 24x24 |
| `check_on.png`, `check_off.png` | Tick boxes in Options, ticked and empty (not 9-slice) | 16x16 |

Sizes can be bigger (for example 48x32 for a fancier button). Just keep the 6-pixel border rule. Text is drawn on top in light cream, so keep middles fairly dark.

### Icons

Put them in `art/ui/icons/`. **16x16** is the size to start with. Up to 24x24 works too. Use a transparent background and a 1-pixel dark outline so they read on any button. They appear in front of the button's text.

- Resources: `gold`, `faith` (templates included). These sit beside the Offerings and Faith numbers and show at whole-number sizes: a 16x16 icon shows at 16, a 24x24 at 24 (best).
- Tools: `dig`, `sell`
- Pop-up cards: `hero` (shown when a follower becomes a Hero), and one per relic: `relic_fleece`, `relic_laurel`, `relic_amphora`, `relic_sandals` (24x24 or 32x32 looks best)
- Rooms and traps: `room_treasury`, `room_dormitory`, `room_grove`, `room_shrine`, `room_barracks`, `room_prison`, `room_door`, `room_range`, `room_forge`, `room_sentry`, `bridge`, `room_statue`, `trap_spikes`, `trap_fire`, `trap_boulder`, `trap_gaze`
- Powers: `lightning_bolt`, `summon_acolyte`
- Blessings: `blessing_walls`, `blessing_groves`, `blessing_bronze`, `blessing_pilgrims`, `blessing_hearth`, `blessing_anvil`, `blessing_aegis`, `blessing_thunder`

- Achievements (optional, shown on the title screen's Achievements list, 32x32 looks best): `achievement_first_win`, `achievement_tutorial`, `achievement_level_6`, `achievement_level_12`, `achievement_wrathful`, `achievement_swift`, `achievement_unbowed`, `achievement_spotless`, `achievement_crowd`, `achievement_veteran`, `achievement_convert`, `achievement_enslave`, `achievement_petrify`, `achievement_wyrm`, `achievement_rich`, `achievement_storm`, `achievement_biomes`, `achievement_custom`, `achievement_strike`, `achievement_far_flung`, `achievement_challenger`, `achievement_all_challenges`, `achievement_wishes`, `achievement_friends`, `achievement_sacrifice`. For Steam you'd later export these at 64x64 too.

A good first set is `gold`, `faith` and the five starting rooms (`room_treasury`, `room_dormitory`, `room_grove`, `room_shrine`, `room_barracks`), since those are always on screen.

### Title screen

- `art/ui/logo.png`: the game's logo, shown instead of the words "TEMPLE KEEPER". It's scaled up by whole pixels to about 440 pixels wide, so a 110x30 or 220x60 logo stays crisp.
- `art/ui/icon.png`: the game window's icon (the little picture in the taskbar). 32x32 or 64x64, transparent background. A bold shape (a lightning bolt, the temple front) reads best that small.
- `art/ui/title_bg.png`: a picture behind the title menu. It fills the screen and gets cropped at the edges. 480x270 (16:9) scales up cleanly to 1920x1080. Keep the middle calm, since the menu sits there.

### Font

Put a `font.ttf` or `font.otf` in `art/ui/` and every piece of text uses it. Free pixel fonts with game-friendly licences: search "pixel font" on fonts.google.com (for example **Pixelify Sans** or **Silkscreen**, both OFL) or itch.io (check that the licence allows commercial use). Pixel fonts usually look best at sizes that are multiples of their design size.

## Biomes

Levels can be Temple caverns, Desert, Snow, Lava, Under the sea, Outdoors, Mediterranean, Jungle, Beach, Volcano, Forest or Plains (v0.4.180, more in v0.4.187). The game recolours the natural tiles (rock, dirt, bedrock, water) for each biome, so nothing is needed. To draw your own version, put a PNG with the same name in `art/tiles/<biome>/`, for example `art/tiles/snow/rock_top.png` or `art/tiles/lava/water.png`. Folder names: `desert`, `snow`, `lava`, `underwater`, `outdoor`, `mediterranean`, `jungle`, `beach`, `volcano`, `forest`, `plains`. Floors, walls and rooms keep their art in every biome.

## Surface features

Groves, peaks, dunes, ice spikes, coral and more stand on the uncut rock in clusters that fit the biome, and vanish as you dig (v0.4.189). They're simple shapes for now. To replace one, export `art/models/decor_<name>.glb`. Names: `stalagmite`, `big_stalagmite`, `crystal`, `dune`, `spire`, `pine`, `ice_spike`, `obsidian`, `vent`, `coral`, `kelp`, `tree`, `bush`, `boulder`, `olive`, `cypress`, `palm`, `grass`, `fern`, `mountain` (on bedrock). Keep them inside one tile and under about 16 Blockbench units tall, except mountains.

## Sounds and music

See **docs/SOUND_SPEC.md**: every sound name, the music moods, where files go and format tips.
The title screen's **Sound Test** plays everything and shows which ones are yours.

## Joined wall tops

`zeus_wall_top.png` is drawn once, as a wall running left to right: the top 5 rows are the edge band (row 0 is the outer edge), the middle holds the spine and the medallion. The game cuts every joined piece from it, so keep:
- the band in rows 0 to 4 (the bottom 5 rows are not used; the band is mirrored there),
- the spine colour at pixel (0, 15),
- the medallion within columns 13 to 18, rows 12 to 19, in colours lighter than the stone.

## Variants

Any tile can have extra looks: save them next to the base file with `_2`, `_3`, and so on up to `_9`, e.g. `rock_top_2.png`, `rock_side_3.png`, `zeus_wall_side_4.png`, `zeus_floor_2.png`. Numbers must run without gaps. Each tile on the map always picks the same look.

- By default every look is equally common (the ivy walls work this way).
- To make variants rare, raise the base look's share in `scripts/config.gd`, `TILE_BASE_WEIGHT`. Rock is set to 15, so each rock variant shows up on about 1 tile in 18.
- For a block, a variant can change just the top or just the side; the other one falls back to the base PNG.

The rock oddities (`rock_top_2` and `_3`, `rock_side_2` to `_4`) and the ivy walls (`zeus_wall_side_2` to `_5`) were drawn by Claude on top of ian's tiles as a starting point. Redraw them freely.

## 3D models

Units, furniture and props are still plain shapes built in code. Models are the next big art step after the tiles.

**The loader is ready (v0.4.179).** Export `art/models/<name>.glb` and restart the game: every unit of that kind shows your model instead of the shapes. Health bars, the mood orb, carried gold and Zeus's selection ring stay. Animations named `idle`, `walk`, `work`, `attack`, `die` play on their own (Blockbench names like `animation.acolyte.walk` work too). **In the game now (v0.4.316):** `zeus`, `poseidon`, `siren` and `cyclops` (Polyphemus) use the models made for the arena brawler, copied in as stand-ins. Replace them with your own any time. Unit file names: `acolyte`, `zeus`, `hoplite`, `oracle`, `archer`, `supplicant`, `cyclops`, `centaur`, `tide_raider`, `tide_priest`, `poseidon`, `harpooner`, `tide_digger`, `wall_breaker`, `hippocamp_rider`, `tidewyrm`, `minotaur`, `siren`. **Room furniture loads too (v0.4.185):** one model per room tile, centred on the tile: `bed`, `olive_tree`, `altar` (Shrine), `training_dummy` (Barracks), `cage` (Penitentiary), `bronze_door`, `anvil` (Forge), `archery_target` (Range), `sentry_post`, `statue_of_zeus`, `trap_spikes`, `trap_fire`, `trap_boulder`, `trap_gorgon`. Furniture models don't animate. **Pickups load too (v0.4.229):** `olive` (golden olives use it bigger and glowing), `spoils` (what slain raiders drop) and `gold_pile` (the gold in the Treasury, stretched taller as it fills; model it about 0.5 tall at full). Sounds per unit: see docs/SOUND_SPEC.md.

### Tool: Blockbench (free)

- Download it from blockbench.net. Pick **File > New > Generic Model**.
- It is made for low-poly models with pixel-art textures, so the models will match the tiles. You paint the texture right on the model, like in LibreSprite.
- It can animate, and it exports straight to a file Godot reads: **File > Export > Export glTF Model**, binary (`.glb`).
- Good starter tutorials: search "Blockbench beginner tutorial" and "Blockbench animation tutorial" on YouTube.

### Size and scale

- **1 tile = 1 metre = 16 Blockbench units** (a Blockbench "block" is 16 pixels). Keep the default grid.
- **Texture pixels:** 32 per tile, the same as the floors. In Blockbench that means 1 unit = 2 texture pixels (for example a 64x64 texture for a person). Don't mix sizes.
- **Heights:**

| Model | Height (units) | Notes |
|---|---|---|
| Acolyte, Archer, Oracle, Supplicant | 11 to 12 | A bit smaller than a tile, so 3 can work one tile. |
| Hoplite, raiders | 12 to 13 | Shield and spear can poke out. |
| Zeus, Poseidon | 18 to 20 | About 1.5 times a follower. |
| Cyclops, Minotaur, Centaur | 16 to 18 | The Centaur is about a tile long. |
| Beds, trees, altars, anvils | Fit inside 1 tile | Stay a little inside the tile edges so neighbours don't touch. |

- **Origin (pivot):** at the feet, in the middle. The model stands on Y = 0.
- **Facing:** the front faces **north** in Blockbench (toward -Z). The game turns it from there.
- **Keep it chunky:** about 6 to 30 cubes for a person. Cubes only, no smoothing. Fine details go in the texture, not the shape.

### Texture and style

- One texture per model, PNG, painted with the same palette as the tiles (load `temple.gpl`).
- Don't paint lighting, same as the tiles. The game lights the models.
- Followers wear **Zeus colours** (cream, bronze, storm blue). Rivals wear **Poseidon colours** (sea green, teal, coral). Give each kind one clear colour or shape you can read from far away: the Hoplite's round shield, the Oracle's purple robe, the Archer's bow.

### Animations (for units)

Name them exactly like this in Blockbench's Animate tab so the game can find them. The game loops `idle`, `walk` and `work` by itself (v0.4.220), so loop settings in Blockbench don't matter. The names `loop_idle`, `loop_walk` and `loop_work` work too. A part a clip doesn't move goes back to its rest pose, so legs don't stay stuck mid-stride after walking.

| Name | Length | What |
|---|---|---|
| `idle` | 1 to 2 s, loop | Breathing, a small sway. |
| `walk` | 0.6 to 0.8 s, loop | Two steps. |
| `work` | 0.5 to 1 s, loop | Digging for Acolytes, praying for Oracles, drilling for Hoplites. |
| `attack` | 0.4 to 0.6 s | One swing or shot. |
| `die` | about 1 s | Fall over. The game removes the body after. |
| `claim` | 1 to 2 s, loop | Acolytes only (optional): kneeling and blessing a floor tile to claim it. |
| `steal` | 0.6 to 1 s, loop | Acolytes only (optional): wresting a tile of Poseidon's floor back, more frantic than claiming. |
| `fortify` | 0.8 to 1.2 s, loop | Acolytes only (optional): pressing and patting a rock wall to fortify it (also used for shoring up walls under attack). |

Until the Acolyte has its own `claim`, `steal` and `fortify` clips, the game plays `idle` with a pose on top: a slow bow and sway for claiming, a faster, deeper one for stealing, and a rhythmic lean into the wall for fortifying (v0.4.345). Dropping a clip in replaces the pose.

A model with no animations still works: the game falls back to its current waddle and lean. Missing clips fall back the same way, one by one.

### Files

- Keep the Blockbench project (`.bbmodel`) somewhere safe. Export `.glb` into `temple-keeper/art/models/`, named like the tiles: lower case with underscores. Examples: `acolyte.glb`, `hoplite.glb`, `zeus.glb`, `tide_raider.glb`, `bed.glb`, `olive_tree.glb`.
- God-specific models get the god's name, the same as tiles.

### Big pieces (v0.4.254)

These replace the code-built shapes when the file exists. Centre the model on the piece; 1 Blockbench block of 16 pixels = 1 tile. The floor under them keeps its tile art.

| File | What | Footprint |
|---|---|---|
| `zeus_throne.glb` | Zeus's Throne seat. Stand it at the back (north) of the 3x3, so the middle of the Throne floor shows | 3x3 tiles |
| `poseidon_throne.glb` | Poseidon's Throne | 3x3 tiles |
| `pilgrim_gate.glb` | The Pilgrim Gate's temple front (steps, columns, roof). The glowing pit in the middle stays, so leave the centre open | 3x3 tiles |

When a Throne breaks, its model tips over.

### Which models first

1. **Acolyte.** It's on screen the whole game and is the simplest person, so it's the one to learn the tool on and to test the loader with.
2. **Hoplite**, then **Zeus**.
3. **Tide Raider**, so the first raids look right.
4. The furniture of the five starting rooms: bed, olive tree, altar, training dummy, gold pile.
5. Everything else as you like.

## Effects (v0.4.277)

| File | What | Size |
|---|---|---|
| `art/effects/lightning.png` | Zeus's lightning bolt (his power, storms, Lightning Leap). A tall, thin picture on a transparent background; the game stands it 9 tiles high, always facing the camera, and fades it out. Bright, with no painted glow needed (the game adds the light) | 32x256 is a good start |
| `art/effects/stone.png` | The stone of a Tidecaller turned to a statue by the Gorgon's Gaze. A seamless stone texture, wrapped all over the statue | 32x32 |

## Anything else

Everything on screen can now take your art: tiles, rooms, UI, unit, furniture and big-piece models, and the effects above. If you spot something still built from code shapes that you want to draw, tell Claude and the game gets a slot for it first.
