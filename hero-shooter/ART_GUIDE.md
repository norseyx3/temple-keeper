# Agon art guide

Every piece you can replace in the hero shooter, with exact file names and sizes. Since version 0.23 this game has its own look: rounded, smooth and hand-painted, no longer pixel art. Any 3D program that saves `.glb` works (Blender, Blockbench).

**Short version:** put a file with the right name in the `art` folder beside the game, then start the game. You don't need Godot. What needs you most is the sixteen core fighters.

## How to swap something

1. Unzip the game. Beside `Agon.exe` there is a folder called `art`, with a folder inside for each kind of piece.
2. Save your file there under the exact name from this guide, for example `art/models/hades.glb`.
3. Start the game. The title screen shows **Your art: 3 in use** in the bottom right corner. Click it to see every file, and what is wrong with any that can't be used.
4. While you work, leave the game open on that screen and press **Load again** after each save.

If a file is missing or unusable, the game uses its own version, so nothing breaks. When you update to a new version, copy your `art` folder across. Only you see your art until you send Claude the files to build in.

**Agon-art-pack.zip** has the current version of everything: the 3D file for each fighter and prop, all icons, surfaces, portraits, frames, sounds and music. Open one, paint over it, save it into your `art` folder.

## What to draw first

1. **Your five:** `hades`, `hyacinthus`, `hun_batz`, `persephone`, `ah_puch`. Their shapes are Claude's. Opening them in Blender and sculpting over them is the quickest route, because the bones and animations are already there.
2. **The right arm and weapon of each fighter.** In first person, that is the part of your own fighter you see all match.
3. **The other eleven of the sixteen:** Achilles, Hou Yi, Horus, Atalanta, Zeus, Hephaestus, Loki, Chang'e, Charon, Xochipilli and Khepri. All 32 fighters now have a sculpted, painted model by Claude; the other sixteen only show when "show everyone" is on in Options, so they come last.
4. **Altar and cup.** They are on every map. (The training range has no altar.)
5. **Logo.** The name is plain letters today. Behind the menus there is now a 3D terrace, so a `title_bg.png` is only needed if you would rather have a painting.
6. **Ability icons.** They also show who fell to what.

## Fighters (3D models)

`art/models/<name>.glb`

| File | Fighter | Height (units) | Eyes at | Colour in menus | Holds |
|---|---|---|---|---|---|
| `hades.glb` | Hades, tank | 21.5 | 16.7 | Violet | Bident |
| `poseidon.glb` | Poseidon, tank | 20.3 | 16.6 | Sea teal | Trident |
| `achilles.glb` | Achilles, tank | 16.3 | 11.7 | Red | Spear, and a shield on the left arm |
| `polyphemus.glb` | Polyphemus, tank | 19.0 | 15.2 | Sand | Club |
| `hyacinthus.glb` | Hyacinthus, damage | 14.3 | 12.0 | Hyacinth blue | Discus |
| `hun_batz.glb` | Hun Batz, damage | 16.8 | 10.2 | Jade | Chisel |
| `zeus.glb` | Zeus, damage | 18.6 | 16.5 | Sky blue | Thunderbolt |
| `atalanta.glb` | Atalanta, damage | 15.1 | 11.9 | Olive green | Bow |
| `medusa.glb` | Medusa, damage | 16.0 | 12.3 | Snake green | Nothing: her snakes spit |
| `camazotz.glb` | Camazotz, damage | 16.6 | 11.3 | Blood red | Flint knife |
| `persephone.glb` | Persephone, healer | 13.3 | 11.7 | Pink | Flower staff |
| `ah_puch.glb` | Ah Puch, healer | 19.2 | 12.9 | Bone green | Bell staff |
| `pythia.glb` | Pythia, healer | 13.9 | 11.5 | Mint | Staff |
| `siren.glb` | Thelxi, healer | 14.7 | 11.3 | Sea green | Lyre |
| `hou_yi.glb` | Hou Yi, tank | 16.0 | 11.2 | Vermilion | Great bow |
| `horus.glb` | Horus, tank | 18.1 | 12.4 | Gold | Spear, and a winged disc on the left arm |
| `patroclus.glb` | Patroclus, damage | 14.2 | 11.6 | Light blue | Javelin, and a shield on the left arm |
| `hephaestus.glb` | Hephaestus, damage | 13.8 | 11.6 | Forge orange | Hammer |
| `chang_e.glb` | Chang'e, damage | 16.1 | 12.0 | Moon blue | Crescent blade |
| `ne_zha.glb` | Ne Zha, damage | 13.7 | 10.5 | Coral red | Fire-tipped spear |
| `set.glb` | Set, damage | 17.2 | 13.0 | Desert red | Was-sceptre |
| `ra.glb` | Ra, damage | 19.9 | 12.5 | Sun yellow | Ankh staff |
| `freya.glb` | Freya, damage | 15.7 | 12.1 | Amber | Wand |
| `loki.glb` | Loki, damage | 17.6 | 12.5 | Sly green | A knife in each hand |
| `thor.glb` | Thor, damage | 16.0 | 12.3 | Lightning blue | Mjolnir |
| `khepri.glb` | Khepri, healer | 17.4 | 12.7 | Scarab green | Dawn staff |
| `arachne.glb` | Arachne, healer | 13.1 | 10.5 | Violet | Spindle |
| `xochipilli.glb` | Xochipilli, healer | 18.1 | 11.7 | Flower pink | Heart staff |
| `charon.glb` | Charon, healer | 13.6 | 11.1 | Ghost teal | Oar |
| `heimdall.glb` | Heimdall, tank | 13.9 | 11.6 | Pale gold | Greatsword |
| `sun_wukong.glb` | Sun Wukong, damage | 18.0 | 11.4 | Orange | Gold-tipped staff |
| `quetzalcoatl.glb` | Quetzalcoatl, healer | 18.1 | 11.9 | Jade | Wind staff |

**Height** is from the floor to the top of the head or headdress in Blockbench units. The game stretches the model so this height matches the fighter's size in play, so keep to it within about half a unit. The eye height decides where headshots land and where the portrait is taken. Weapons can go higher.

### What must be in the file

- Groups called `arm_right` and `arm_left`. The first-person view shows the right arm, and also the left arm for Achilles, Atalanta, Medusa, Camazotz, Thelxi, Hou Yi, Patroclus, Horus, Loki and Arachne.
- A group called `weapon` inside the arm that holds it: the left arm for Atalanta, Thelxi and Hou Yi, the right arm for everyone else. Medusa has none.
- For Camazotz and Horus, groups `wing_right` and `wing_left` inside `body`: their animations fold, spread and beat them. Khepri's wing cases and Freya's cloak use the same names. Chang'e and Ne Zha have a `ribbon` group, Arachne an `abdomen`, Charon a `boat`, Set a `tail`.
- Groups called `leg_right` and `leg_left`. While attacking, the game leaves any group starting with `leg` alone, so a fighter can run and shoot.
- Three animations the game can't do without: `loop_idle`, `loop_walk`, `attack`. It makes the fall itself when a fighter goes down, from the groups above plus `head` and `body`; `die` is only checked for.
- Four more it uses if they are there: `habit` (what the fighter does when standing around), `loop_jump` (held in the air), `cast` (using an ability) and `melee`. Without them it borrows the nearest one. `loop_work` is in the files but not used in this game.
- Colours either as one texture (any size, shown smooth) or as vertex colours. All of Claude's fighters and props carry one painted picture (`_paint`, colour) and one relief picture (`_relief`, a normal map) inside the .glb; open them in Blender to paint over them. Either way, start the material's name with `smooth_` and end it with `skin`, `cloth`, `hair`, `leather`, `metal`, `stone`, `wood`, `gloss` or `glow`; that decides how it shines.
- `shin_right` and `shin_left` inside the legs, if you want knees. The game bends them by itself.
- Keep a fighter under about 90,000 triangles. The game makes simpler versions for far away.
- The fighter faces **north** in Blockbench, feet at height 0, standing on the centre.

`body` and `head` groups are good to keep too, but the game doesn't check for them.

### Tips

- **Attack** is squeezed or stretched to fit the weapon's speed, so only the shape of the swing matters. Current ones last 0.5 to 0.9 seconds. **Melee** lands 0.14 seconds after it starts.
- **The game smooths between animations by itself,** and adds the leaning, looking up and down, landing and the direction of the legs. You only need the poses.
- **Paint the back of the right hand and the weapon with care.** They are large on screen. Tiny details on the back of the legs are hardly ever seen.
- **Outlines and hit flashes** are added by the game: red for foes (or another colour chosen in Options), thin blue for friends, and flashes when hurt, stunned or turned to stone. Don't paint an outline.
- **Players must know a fighter from 30 metres.** One big shape on the head does most of that: Hades' horns, Hun Batz' feathers, Medusa's snakes.
- Export with **File > Export > glTF**, format binary `.glb`, scale 16, armature off, the same as the Acolyte.

## Props and thrown things (3D models)

All are optional, and go in `art/models/`. Each has a smooth model by Claude, except most thrown things of the other sixteen fighters, which are simple shapes made by code. Every `.glb` in the art pack's `models` folder can be replaced, also the ones not listed here, such as `skull`, `torch`, `lantern`, `ash` (the world tree), `jaguar` (the gate to Xibalba) and the far scenery (`far_temple`, `pine`, `pavilion`). **16 units = 1 metre.** Animations are optional: if there are any, the one with `idle` in its name plays over and over.

| File | What it is | Fits in (wide x tall x long, units) | Stands on |
|---|---|---|---|
| `altar.glb` | The altar teams fight over. The game adds the fire on top, at height 20 | 21 x 20 x 21 | Feet at 0 |
| `column.glb` | Columns on every map (also replaces the obelisks and the red moon pillars) | 26 x 89 x 26, shaft about 18 wide | Feet at 0 |
| `cup.glb` | The healing cup that floats over its stand | 19 x 13 x 13 | Centre at 0 |
| `statue_zeus.glb`, `statue_hades.glb` | Statues on The Broken Court. Asphodel also uses Hades | About 55 tall for Zeus, 80 for Hades | Feet at 0, on the plinth |
| `statue_persephone.glb` | Asphodel | About 50 tall | Same |
| `statue_ah_puch.glb`, `statue_hun_batz.glb` | The Xibalba maps | About 50 tall | Same |
| `statue_horus.glb`, `statue_set.glb` | The Hall of Two Truths | About 73 and 68 tall | Same |
| `statue_chang_e.glb`, `statue_hou_yi.glb` | The Moon Palace | About 63 and 55 tall | Same |
| `hound_body.glb`, `hound_head.glb`, `hound_leg.glb` | Cerberus, Hades' ultimate: one body, the head used three times, the leg four times | 35 x 40 x 68, 20 x 27 x 40, 10 x 27 x 14 | Heads and legs turn round 0 |
| `owl.glb`, `owl_wing.glb` | Ah Puch's owl. The wing is mirrored for the other side | 6 x 10 x 15, 11 x 1 x 6 | Centre at 0; the wing starts at 0 |
| `fist_<fighter>.glb`, for example `fist_thor.glb` | The hand you see on your own screen, closed round the weapon | About 1 x 1 x 1.4 | Middle of the grip at 0, wrist towards +Z, thumb up |
| `nest_body.glb`, `nest_snake.glb` | Medusa's snake nest, and the snakes that rear up in it | 16 x 6 x 16, 4 x 15 x 8 | Feet at 0 |
| `sentry_legs.glb`, `sentry_head.glb` | Hephaestus' bronze sentry. The head turns to aim | 17 x 14 x 15, 12 x 11 x 18 | Feet at 0 |
| `scarab.glb`, `scarab_wing.glb` | Khepri's scarab, wings as for the owl | 8 x 5 x 12, 7 x 1 x 4 | Centre at 0; the wing starts at 0 |
| `left_petal.glb` | What Chang'e's crescents leave behind | 8 x 7 x 7 | Feet at 0 |
| `left_seed.glb` | The pomegranate Persephone can return to | 8 x 10 x 8 | Feet at 0 |
| `shade.glb` | The dead who circle Hades while his ward stands | 14 x 26 x 17 | Feet at 0 |
| `handmaid.glb` | Hephaestus' golden handmaids | 12 x 24 x 9 | Feet at 0 |
| `briar.glb`, `shard.glb` | Persephone's roots, and the stones that burst from the ground | 11 x 20 x 6, 9 x 15 x 8 | Centre at 0 |

Without its own file, a statue is the fighter's model in grey stone, so a new `hades.glb` changes his statue too.

Thrown things point **north** (the way they fly) with their centre at 0:

| File | Thrown by | Size (wide x tall x long, units) |
|---|---|---|
| `shot_bolt.glb` | Zeus | 2 x 5 x 21 |
| `shot_soul.glb`, `shot_chain.glb` | Hades: his main attack, Chains of Tartarus | 5 x 5 x 10, 5 x 8 x 24 |
| `shot_water.glb`, `shot_wave.glb` | Poseidon: his main attack, Undertow | 3 x 3 x 13, 18 x 13 x 9 |
| `shot_spear.glb` | Achilles' spear | 4 x 2 x 47 |
| `shot_rock.glb` | Polyphemus | 15 x 15 x 15 |
| `shot_arrow.glb`, `shot_apple.glb` | Atalanta | 3 x 3 x 21, 7 x 7 x 6 |
| `shot_venom.glb` | Medusa | 2 x 2 x 6 |
| `shot_flint.glb` | Camazotz | 1 x 3 x 8 |
| `shot_discus.glb`, `shot_sun.glb` | Hyacinthus: normal, and during his ultimate (it spins) | 10 x 2 x 10, 15 x 2 x 15 |
| `shot_chisel.glb`, `shot_ink.glb`, `shot_monkey.glb` | Hun Batz: chisel, Ink Pot, his monkeys | 2 x 2 x 10, 5 x 5 x 10, 10 x 7 x 13 |
| `shot_thorn.glb` | Persephone | 2 x 2 x 9 |
| `shot_rot.glb` | Ah Puch | 5 x 5 x 13 |
| `shot_orb.glb` | Pythia | 5 x 5 x 10 |
| `shot_note.glb`, `shot_lullaby.glb` | Thelxi | 5 x 8 x 2, 11 x 16 x 4 |
| `shot_moon.glb` | Chang'e | 11 x 2 x 8 |
| `shot_sunarrow.glb` | Hou Yi | 5 x 6 x 27 |
| `shot_javelin.glb` | Patroclus | 2 x 1 x 32 |
| `shot_slag.glb`, `shot_ember.glb` | Hephaestus, and his sentry | 7 x 7 x 8, 2 x 2 x 6 |
| `shot_flame.glb`, `shot_hoop.glb`, `shot_sash.glb` | Ne Zha: flames, Universe Ring, Red Sash | 7 x 7 x 10, 20 x 2 x 20, 8 x 3 x 30 |
| `shot_sand.glb` | Set | 2 x 2 x 6 |
| `shot_dart.glb`, `shot_spark.glb`, `shot_cat.glb` | Freya: darts, Brisingamen, her cats | 3 x 1 x 10, 4 x 4 x 10, 6 x 12 x 26 |
| `shot_knife.glb` | Loki | 2 x 4 x 16 |
| `shot_hammer.glb` | Thor | 6 x 15 x 11 |
| `shot_quill.glb` | Horus | 3 x 1 x 14 |
| `shot_dawn.glb`, `shot_sunball.glb` | Khepri: orbs, and the sun he rolls | 7 x 7 x 8, 36 x 36 x 28 |
| `shot_silk.glb` | Arachne | 1 x 1 x 28 |
| `shot_blossom.glb`, `shot_spore.glb` | Xochipilli: blossoms, Sacred Mushroom | 9 x 9 x 3, 8 x 8 x 11 |
| `shot_plume.glb`, `shot_serpent.glb` | Quetzalcoatl: feathers, The Serpent Flies | 3 x 1 x 13, 30 x 26 x 160 |
| `shot_coin.glb` | Charon | 1 x 5 x 5 |

Make these bright and simple. They cross the screen in under a second, and players dodge by their colour.

## Ability icons

`art/icons/<name>.png`. **128x128** pixels, transparent background. They show at about 42 pixels wide in a match. White or very pale works best, because the game puts the fighter's colour behind and greys the icon while the ability recharges. Colour works too.

| Fighter | Left mouse | Right mouse | Shift | E | Q |
|---|---|---|---|---|---|
| Hades | `hades_fire` Bident | `hades_alt` Chains of Tartarus | `hades_shift` Helm of Darkness | `hades_e` Wall of Shades | `hades_q` Loose Cerberus |
| Poseidon | `poseidon_fire` Trident Spray | `poseidon_alt` Undertow | `poseidon_shift` Breaker | `poseidon_e` Tidal Wall | `poseidon_q` Earthshaker |
| Achilles | `achilles_fire` Spear Thrust | `achilles_alt` Bronze Shield | `achilles_shift` Swift-Footed | `achilles_e` Pelian Spear | `achilles_q` Dipped in the Styx |
| Polyphemus | `polyphemus_fire` Tree-Trunk Club | `polyphemus_alt` Boulder | `polyphemus_shift` Stomp | `polyphemus_e` Eat a Sheep | `polyphemus_q` Nobody's Fury |
| Hou Yi | `hou_yi_fire` Red Bow | `hou_yi_alt` Shelter from the Sun | `hou_yi_shift` To Her Side | `hou_yi_e` Shoot Down a Sun | `hou_yi_q` Nine Suns Fall |
| Horus | `horus_fire` Sun Feathers | `horus_alt` Winged Disc | `horus_shift` Falcon Dive | `horus_e` Eye of Horus | `horus_q` King of the Sky |
| Heimdall | `heimdall_fire` Man-Head | `heimdall_alt` Watchman's Ward | `heimdall_shift` Bifrost | `heimdall_e` Horn Blast | `heimdall_q` Gjallarhorn |
| Hyacinthus | `hyacinthus_fire` Discus | `hyacinthus_alt` Apollo's Throw | `hyacinthus_shift` West Wind | `hyacinthus_e` Buried Bulb | `hyacinthus_q` Favour of the Sun |
| Hun Batz | `hun_batz_fire` Obsidian Chisels | `hun_batz_alt` Howl | `hun_batz_shift` Vine Swing | `hun_batz_e` Ink Pot | `hun_batz_q` The Troupe |
| Zeus | `zeus_fire` Thunderbolt | `zeus_alt` Chain Lightning | `zeus_shift` Storm Step | `zeus_e` Thundercloud | `zeus_q` Wrath of Olympus |
| Atalanta | `atalanta_fire` Hunting Bow | `atalanta_alt` Split Arrow | `atalanta_shift` Fleet of Foot | `atalanta_e` Golden Apple | `atalanta_q` The Great Hunt |
| Medusa | `medusa_fire` Venom Fangs | `medusa_alt` Stony Gaze | `medusa_shift` Slither | `medusa_e` Snake Nest | `medusa_q` Petrify |
| Camazotz | `camazotz_fire` Sacrificial Flints | `camazotz_alt` Blood Drink | `camazotz_shift` Take Wing | `camazotz_e` Echo Shriek | `camazotz_q` House of Bats |
| Patroclus | `patroclus_fire` Javelins | `patroclus_alt` Shield Shove | `patroclus_shift` Chariot Charge | `patroclus_e` Healer's Hands | `patroclus_q` In Achilles' Armour |
| Hephaestus | `hephaestus_fire` Molten Slag | `hephaestus_alt` Hammer Blow | `hephaestus_shift` Golden Handmaids | `hephaestus_e` Bronze Sentry | `hephaestus_q` Forge of Lemnos |
| Chang'e | `chang_e_fire` Moon Crescents | `chang_e_alt` Petals Return | `chang_e_shift` Weightless | `chang_e_e` Elixir | `chang_e_q` Alone on the Moon |
| Ne Zha | `ne_zha_fire` Fire-Tipped Spear | `ne_zha_alt` Universe Ring | `ne_zha_shift` Wind-Fire Wheels | `ne_zha_e` Red Sash | `ne_zha_q` Three Heads, Six Arms |
| Set | `set_fire` Sandblast | `set_alt` Red Step | `set_shift` Become the Storm | `set_e` Khamsin | `set_q` Chaos |
| Ra | `ra_fire` Noon Ray | `ra_alt` Solar Flare | `ra_shift` Day Barque | `ra_e` Pillar of Noon | `ra_q` The Eye Opens |
| Freya | `freya_fire` Seidr Darts | `freya_alt` Brisingamen | `freya_shift` Falcon Cloak | `freya_e` Her Two Cats | `freya_q` Chooser of the Slain |
| Loki | `loki_fire` Twin Knives | `loki_alt` Double | `loki_shift` Not Here | `loki_e` Trade Places | `loki_q` Too Many Lokis |
| Thor | `thor_fire` Mjolnir | `thor_alt` Hurl the Hammer | `thor_shift` Hammer Flight | `thor_e` Thunderclap | `thor_q` Storm Unbound |
| Sun Wukong | `sun_wukong_fire` As-You-Will Staff | `sun_wukong_alt` Pillar of the Sea | `sun_wukong_shift` Somersault Cloud | `sun_wukong_e` Whirling Staff | `sun_wukong_q` Havoc in Heaven |
| Persephone | `persephone_fire` Thorns | `persephone_alt` In Bloom | `persephone_shift` Pomegranate Seeds | `persephone_e` Grasping Roots | `persephone_q` Return of Spring |
| Ah Puch | `ah_puch_fire` Rot | `ah_puch_alt` Owl Messenger | `ah_puch_shift` Dance of Bones | `ah_puch_e` Harvest | `ah_puch_q` House of Xibalba |
| Pythia | `pythia_fire` Omen | `pythia_alt` Ward | `pythia_shift` Foresight | `pythia_e` Delphic Vapours | `pythia_q` Prophecy |
| Thelxi | `siren_fire` Lyre | `siren_alt` Soothing Verse | `siren_shift` Riptide | `siren_e` Lullaby | `siren_q` Siren Song |
| Khepri | `khepri_fire` Dawn Orbs | `khepri_alt` Scarab | `khepri_shift` Wing Cases | `khepri_e` Roll the Sun | `khepri_q` First Sunrise |
| Arachne | `arachne_fire` Silk Needles | `arachne_alt` Mending Thread | `arachne_shift` Silk Swing | `arachne_e` Web | `arachne_q` The Tapestry |
| Xochipilli | `xochipilli_fire` Blossoms | `xochipilli_alt` Flower Song | `xochipilli_shift` Dance | `xochipilli_e` Sacred Mushroom | `xochipilli_q` Festival |
| Charon | `charon_fire` Obols | `charon_alt` Ferry | `charon_shift` River Current | `charon_e` River Mist | `charon_q` The Last Crossing |
| Quetzalcoatl | `quetzalcoatl_fire` Green Plumes | `quetzalcoatl_alt` Lifted by the Wind | `quetzalcoatl_shift` Coil of Air | `quetzalcoatl_e` Breath of Ehecatl | `quetzalcoatl_q` The Serpent Flies |

Two more, shared by everyone: `melee` and `fall` (down a pit). These pictures also tell who fell to what, in the corner and on the screen after a fall.

![The current icons](docs/art_icons.png)

## Portraits

`art/portraits/<fighter>.png`, with the same names as the fighter models. Square, **40x40** (or 80x80 or 160x160), transparent background.

**You may not need these.** The game photographs each fighter's model by itself, so a new model gets a new portrait. Draw one only if you want a hand-drawn face. They show from 32 to 72 pixels wide, so go for a big head and shoulders.

## Floors and walls

`art/surfaces/<name>.png`. Painted by code Claude wrote, shared with your other games. They must repeat without a seam. Keep the size of the current one or go larger.

| File | Where |
|---|---|
| `marble_wall` | Greek walls |
| `marble_plain` | Raised ground, ramps, stonework, columns |
| `marble_floor` | Altar ground, middle floors |
| `flagstone` | The main floor on most maps |
| `sandstone_wall`, `sandstone_floor`, `sandstone_plain` | The Hall of Two Truths |
| `dark_wall`, `dark_floor` | The Xibalba maps, Yggdrasil's walls |
| `violet_wall`, `violet_floor` | Asphodel, The Five Rivers |
| `frost_wall`, `frost_floor` | The Moon Palace, icy parts |
| `earth`, `grass`, `rock`, `planks`, `gold`, `bronze` | Smaller areas |
| `lacquer_red` | The Moon Palace's pillars |
| `band_greek`, `band_maya`, `band_lotus`, `band_norse`, `band_cloud` | The strip along the top of the walls |

Each has two helpers, `<name>_n.png` (bumps) and `<name>_orm.png` (shade, roughness, metal). If you repaint only the colour picture, the old helpers still work as long as the stones stay in the same places.

**Rather have your Temple Keeper tiles back?** Put any of them in `art/tiles/` under its old name (`room_prison_fill.png`, `zeus_wall_side.png` and so on; they are 32x32, walls 32x48) and it is laid sharp and square as before, only on the parts that used it.

**The game keeps floors quiet** so fighters are always the brightest thing on screen. To see them as painted, switch off **Quiet floors and walls** in Options.

## Menus

`art/ui/`

| File | What it is | Size |
|---|---|---|
| `logo.png` | Shown in place of the word "Agon". That name is only Claude's working title. | 175x47 fills the space exactly at 4 times its size. Any shape fits. |
| `title_bg.png` | Behind every menu, in place of the 3D terrace. Keep the middle calm, because buttons sit there. | 480x270 |
| `panel.png` | Panels and popups | 24x24 |
| `button.png` | Every button. If you draw only this one, it is used for all states. | 24x16 |
| `button_hover.png`, `button_pressed.png`, `button_disabled.png` | Mouse over; held down or chosen; not available | 24x16 |

Panels and buttons stretch: the outer **6 pixels stay as drawn**, and the middle fills the rest. Every pixel shows as 2 on screen. Text is light cream, so keep the middles dark. The templates in the art pack are the right size.

**Not replaceable yet:** the health bar, crosshair and score strip in a match, the sky, and particle effects (fire, lightning, petals). Tell Claude if you want to draw one of these and it gets a slot.

**Fonts** are the two you chose, Cinzel Decorative and Inter Tight.

## Sounds

`art/sounds/<name>.ogg` or `.wav`. Mono, short, and no silence at the start. All 55 are made by code today. The pack has each one, so you can hear what you are replacing.

- **Heard most, so best to replace first:** `tick` (your shot hit), `crit` (headshot), `kill`, `heal`, `reload`, `death`, `ult`, `jump`, `land`, `click`
- **The match:** `horn` (altar lights, overtime), `altar_good`, `altar_bad`, `win`, `lose`
- **Hades:** `soul`, `chain`, `blink`, `cerberus`. **Poseidon:** `splash`, `wave`, `quake`. **Achilles:** `swing`, `hit`, `clang`, `charge`, `swing_big`. **Polyphemus:** `swing_big`, `hit_big`, `quake`, `sheep`, `grunt`
- **Hyacinthus:** `discus`, `wind`, `bloom`, `chime`. **Hun Batz:** `chisel`, `howl`, `vine`. **Zeus:** `bolt`, `zap`, `thunder`. **Atalanta:** `draw`, `arrow`, `chime`. **Camazotz:** `chisel`, `howl`, `swing`, `wave`. **Medusa:** `venom`, `gaze`, `slither`, `stone`
- **Persephone:** `thorn`, `roots`, `blink`, `spring`. **Ah Puch:** `rot`, `owl`, `bells`. **Pythia:** `chime`, `ward`, `blink`. **Thelxi:** `pluck`, `song`
- **The fifteen from 23 December** borrow from the others: **Hou Yi:** `arrow`, `ward`, `charge`, `horn`. **Horus:** `arrow`, `wind`, `ward`, `horn`. **Chang'e:** `discus`, `wind`, `chime`, `song`. **Patroclus:** `swing`, `clang`, `charge`, `heal`. **Hephaestus:** `splash`, `swing_big`, `clang`, `ward`, `quake`. **Set:** `wind`, `blink`, `thunder`. **Freya:** `chisel`, `chime`, `wind`, `sheep`, `horn`. **Khepri:** `soul`, `slither`, `swing_big`, `charge`, `spring`. **Arachne:** `thorn`, `vine`, `song`. **Xochipilli:** `bloom`, `song`, `bells`, `spring`. **Charon:** `chime`, `wave`, `ward`. **Ne Zha:** `discus`, `charge`, `swing`, `horn`. **Ra:** `chime`, `wave`, `gaze`. **Loki:** `blink`, `chisel`. **Thor:** `swing_big`, `wind`, `thunder`

Some are shared between fighters.

## Music

`art/music/<name>.ogg`. Loops forever, so the end must run into the start. Stereo.

| File | Plays |
|---|---|
| `title.ogg` | Menus |
| `olympus.ogg` | The Broken Court, The Five Altars, training |
| `xibalba.ogg` | The Ball Court, the Houses of Xibalba |
| `asphodel.ogg` | Asphodel, The Five Rivers |
| `egypt.ogg` | The Hall of Two Truths |
| `moon.ogg` | The Moon Palace |
| `norse.ogg` | Yggdrasil |
| `overtime.ogg` | The last seconds, when both teams are fighting for it. Fast. |

## Style

- **Rounded and painted:** big calm shapes, soft edges, gentle hand-painted gradients. One big idea per fighter, few small separate pieces.
- **Don't paint light or shadow from one side.** The game lights everything.
- **Fighters should be brighter than the floor.** Floors here are muted on purpose so people stand out.
- **Blue and red mean friend and foe** on health bars and outlines, so avoid a fighter that is all one of them.

For Steam: anything you replace here stops counting as AI-made. Tell Claude which pieces are yours and `AI_DISCLOSURE.md` gets updated.
