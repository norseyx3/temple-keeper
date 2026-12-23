# Hubris art guide

Every piece you can replace in the arena brawler, with exact file names and sizes. It works the same way as the hero shooter's guide, and uses the same Blockbench settings.

**Short version:** put a file with the right name in the `art` folder beside the game, then start the game. You don't need Godot. The floors and walls are your Temple Keeper tiles and can stay. What needs you most is the champions.

## How to swap something

1. Unzip the game. Beside `Hubris.exe` there is a folder called `art`, with a folder inside for each kind of piece.
2. Save your file there under the exact name from this guide, for example `art/models/wukong.glb`.
3. Start the game and click **Your art** on the title screen. It lists every file in use, and says what is wrong with any that can't be used.
4. While you work, leave the game open on that page and press **Load again** after each save.

If a file is missing or unusable, the game uses its own version, so nothing breaks. When you update to a new version, copy your `art` folder across. Only you see your art until you send Claude the files to build in.

**Hubris-art-pack.zip** has the current version of everything except the props and thrown things, which are made by code: a Blockbench file for each champion, all icons, portraits, tiles, frames, sounds and music. Open one, paint over it, save it into your `art` folder.

## What to draw first

1. **The champions.** Their shapes are Claude's, and many are the same models as in the hero shooter, so painting one does both games. Painting over them in Blockbench is the quickest route, because the groups and animations are already there.
2. **The ambrosia orb, columns and cups.** They are on every arena and are plain blocks today.
3. **Logo and title background.**
4. **Ability icons.** Readable but very simple now.

## Champions (3D models)

`art/models/<name>.glb`

| File | Champion | Height (units) | Eyes at | Colour in menus | Holds |
|---|---|---|---|---|---|
| `raijin.glb` | Raijin, melee | 13.0 | 10.9 | Storm blue | Drumstick |
| `xochipilli.glb` | Xochipilli, melee | 13.0 | 9.6 | Coral | Heart staff |
| `wukong.glb` | Sun Wukong, melee | 13.0 | 9.7 | Gold | Banded staff |
| `hades.glb` | Hades, melee | 18.6 | 15.3 | Violet | Bident |
| `poseidon.glb` | Poseidon, melee | 17.2 | 15.3 | Sea blue | Trident |
| `achilles.glb` | Achilles, melee | 11.7 | 9.6 | Red | Spear |
| `polyphemus.glb` | Polyphemus, melee | 16.9 | 14.8 | Sand | Club |
| `camazotz.glb` | Camazotz, melee | 11.1 | 9.6 | Blood red | Obsidian blade |
| `hyacinthus.glb` | Hyacinthus, ranged | 12.0 | 9.6 | Hyacinth blue | Discus |
| `thoth.glb` | Thoth, ranged | 12.0 | 10.6 | Sky blue | Reed pen |
| `zeus.glb` | Zeus, ranged | 18.1 | 15.3 | Pale blue | Thunderbolt |
| `atalanta.glb` | Atalanta, ranged | 11.4 | 9.5 | Lime | Bow |
| `medusa.glb` | Medusa, ranged | 12.1 | 10.4 | Snake green | Snake wand |
| `hun_batz.glb` | Hun Batz, ranged | 11.2 | 9.4 | Jade | Chisel |
| `persephone.glb` | Persephone, support | 11.7 | 9.5 | Pink | Flower staff |
| `ah_puch.glb` | Ah Puch, support | 13.6 | 10.0 | Bone green | Bell staff |
| `tuer_shen.glb` | Tu'er Shen, support | 13.0 | 9.6 | Red | Needle |
| `pythia.glb` | Pythia, support | 12.5 | 9.6 | Laurel violet | Staff |
| `siren.glb` | Thelxi, support | 11.3 | 9.4 | Sea green | Lyre |

**Height** is from the floor to the top of the head in Blockbench units. Keep to it within about half a unit, because the game scales the model by it. Ears, feathers and weapons can go higher. The eye height decides where the portrait is taken.

### What must be in the file

- A group called `arm_right`, and a group called `weapon` inside it.
- Four animations the game can't do without: `loop_idle`, `loop_walk`, `attack`, `die`.
- Also wanted, though the game won't refuse a file without them: groups `arm_left`, `leg_right`, `leg_left`, `body` and `head`, and the animations `habit` (standing around), `loop_jump` (leaping), `cast` (most abilities) and `melee` (close moves).
- One texture. The current ones are easiest to start from.
- The champion faces **north** in Blockbench, feet at height 0, standing on the centre.

### Tips

- **You see them from above.** Hair, headdress, shoulders, back and the top of the weapon matter most. Faces show mainly in portraits.
- **One big shape and one main colour each.** With six on screen, players tell them apart by outline and colour.
- **The attack animation** is squeezed to fit each ability's speed, so only the shape of the swing matters.
- **The game adds** the friend and foe outline, hit flashes, leaning and blending between animations. Don't paint an outline.
- Export with **File > Export > glTF**, format binary `.glb`, scale 16, armature off, the same as the Acolyte.

## Props (3D models)

All optional, in `art/models/`. **16 units = 1 metre.** If a prop has animations, the one with `idle` in its name plays over and over.

| File | What it is | Fits in (wide x tall x long, units) | Stands on |
|---|---|---|---|
| `orb.glb` | The ambrosia orb both sides fight over | 22 x 24 x 22, centre at height 16 | Feet at 0 |
| `column.glb` | Columns in the arenas | 28 x 35 x 28 | Feet at 0 |
| `cup.glb` | The small healing cups | 8 x 12 x 8 | Feet at 0 |
| `wall.glb` | One square of wall, in place of the tiles. Every arena uses it. | 32 x 20 x 32. Taller hides the champions behind it. | Feet at 0 |
| `decoy.glb` | The stone likeness Wukong leaves. Without a file it is his own model in grey. | 16 x 33 x 16 | Feet at 0 |
| `bulb.glb` | Hyacinthus' Buried Bulb | 6 x 10 x 6 | Feet at 0 |
| `seed.glb` | Persephone's Pomegranate Seed | 5 x 8 x 5 | Feet at 0 |
| `nest.glb` | Medusa's Snake Nest | 10 x 8 x 10 | Feet at 0 |

## Thrown things (3D models)

They point **north** (the way they fly) with their centre at 0. Make them bright and simple: players dodge by shape and colour.

| File | Thrown by | Size (wide x tall x long, units) |
|---|---|---|
| `shot_arrow.glb` | Atalanta, Hunting Bow and Split Arrow | 3 x 2 x 16 |
| `shot_bat.glb` | Camazotz, Little Cousins | 7 x 3 x 5 |
| `shot_bolt.glb` | Raijin, Thrown Thunder; Zeus, Thunderbolt and The Master Bolt | 2 x 2 x 7 |
| `shot_butterfly.glb` | Xochipilli, Butterflies | 5 x 1 x 6 |
| `shot_cake.glb` | Tu'er Shen, Mooncake | 7 x 4 x 7 |
| `shot_chain.glb` | Hades, Chains of Tartarus | 4 x 4 x 4 |
| `shot_chisel.glb` | Camazotz, Sacrificial Flints; Hun Batz, Obsidian Chisels and Fast Handwriting | 1 x 1 x 8 |
| `shot_discus.glb` | Hyacinthus, Discus | 10 x 2 x 10 |
| `shot_drum.glb` | Raijin, The Great Drum | 25 x 24 x 10 |
| `shot_eagle.glb` | Zeus, Eagle of Zeus | 15 x 4 x 13 |
| `shot_glyph.glb` | Thoth, Binding Word | 3 x 2 x 6 |
| `shot_hound.glb` | Hades, Loose Cerberus | 24 x 19 x 42 |
| `shot_ink.glb` | Thoth, Ink Bolt | 4 x 4 x 4 |
| `shot_lullaby.glb` | Thelxi, Lullaby | 6 x 13 x 3 |
| `shot_monkey.glb` | Sun Wukong, A Handful of Hairs; Hun Batz, The Troupe | 6 x 5 x 10 |
| `shot_needle.glb` | Tu'er Shen, Needle and Thread | 1 x 1 x 11 |
| `shot_note.glb` | Thelxi, Lyre | 3 x 7 x 2 |
| `shot_orb.glb` | Pythia, Omen | 4 x 4 x 4 |
| `shot_owl.glb` | Ah Puch, Owl Messenger and Parliament of Owls | 15 x 5 x 8 |
| `shot_petal.glb` | Xochipilli, Petal Fan | 4 x 1 x 11 |
| `shot_rot.glb` | Ah Puch, Rot | 4 x 4 x 4 |
| `shot_spear.glb` | Achilles, Pelian Spear and A Hail of Spears; Atalanta, Boar-Piercer | 3 x 1 x 38 |
| `shot_sun.glb` | Hyacinthus, Apollo's Throw and Sunlit Discus | 10 x 2 x 10 |
| `shot_thorn.glb` | Persephone, Thorns | 1 x 1 x 7 |
| `shot_thread.glb` | Tu'er Shen, Red Thread and Thousand Li Thread | 2 x 2 x 5 |
| `shot_venom.glb` | Medusa, Venom Fangs and Snake Nest | 2 x 2 x 5 |
| `shot_water.glb` | Poseidon, Undertow | 3 x 3 x 13 |
| `shot_wave.glb` | Poseidon, The Great Wave; Thelxi, Shipwreck | 18 x 13 x 6 |

## Ability icons

`art/icons/<champion>_<ability>.png`, for example `wukong_m2.png`. **21x21** pixels (or 42x42), transparent background. White or very pale works best, because the game greys the icon while the ability recharges. Colour works too.

| Champion | `m1` | `m2` | `space` | `q` | `e` | `r` | `ex1` | `ex2` | `f` |
|---|---|---|---|---|---|---|---|---|---|
| Raijin (`raijin_`) | Drumbeat | Thrown Thunder | Ride the Storm | Charged Skin | Downbeat | Rolling Thunder | The Great Drum | Eye of the Storm | Eight Drums |
| Xochipilli (`xochipilli_`) | Heart Staff | Petal Fan | Pirouette | Encore | Heady Bloom | Song of the Feast | Butterflies | Grand Entrance | The Flower War |
| Sun Wukong (`wukong_`) | Golden-Banded Staff | Longer! | Cloud Somersault | Born of Stone | Seventy-Two Changes | Whirling Staff | Pillar of the Sea | 108,000 Li | A Handful of Hairs |
| Hades (`hades_`) | Bident | Chains of Tartarus | Helm of Darkness | Wall of Shades | Grasping Dead | Tithe of Souls | Tartarus Opens | Borrowed Darkness | Loose Cerberus |
| Poseidon (`poseidon_`) | Trident | Undertow | Breaker | Tidal Wall | Riptide | Whirlpool | The Great Wave | High Tide | Earthshaker |
| Achilles (`achilles_`) | Spear Thrust | Pelian Spear | Swift-Footed | Bronze Shield | Shield Bash | Rage of Achilles | A Hail of Spears | Over the Wall | Dipped in the Styx |
| Polyphemus (`polyphemus_`) | Tree-Trunk Club | Boulder | Stomp | Eat a Sheep | Ram's Charge | Cave-In | Rockslide | The Whole Flock | Nobody's Fury |
| Camazotz (`camazotz_`) | Claws | Sacrificial Flints | Take Wing | Hang in the Dark | Echo Shriek | Blood Drink | Little Cousins | Death from Above | House of Bats |
| Hyacinthus (`hyacinthus_`) | Discus | Apollo's Throw | West Wind | Jealous Gust | Buried Bulb | Bed of Hyacinths | Sunlit Discus | Tailwind | Solar Noon |
| Thoth (`thoth_`) | Ink Bolt | Hieroglyph | Turn the Page | Moon Disc | Binding Word | Spilled Ink | A Full Sentence | Five Stolen Days | It Is Written |
| Zeus (`zeus_`) | Thunderbolt | Chain Lightning | Storm Step | Thunderclap | Eagle of Zeus | Thundercloud | The Master Bolt | Guise of the Swan | Wrath of Olympus |
| Atalanta (`atalanta_`) | Hunting Bow | Split Arrow | Fleet of Foot | Wrestler's Throw | Golden Apple | The Footrace | Boar-Piercer | Bear's Daughter | The Great Hunt |
| Medusa (`medusa_`) | Venom Fangs | Stony Gaze | Slither | Don't Look | Snake Nest | Spilled Venom | Hard Stare | Shed Skin | Petrify |
| Hun Batz (`hun_batz_`) | Obsidian Chisels | Howl | Vine Swing | Mocking Dance | Ink Pot | Fast Handwriting | Heard for Miles | Through the Canopy | The Troupe |
| Persephone (`persephone_`) | Thorns | In Bloom | Pomegranate Seed | Veil of Petals | Grasping Roots | Ring of Flowers | Full Bloom | Winter's Grip | Return of Spring |
| Ah Puch (`ah_puch_`) | Rot | Owl Messenger | Dance of Bones | Bell Toll | Harvest | Grave Pit | Parliament of Owls | Death Knell | House of Xibalba |
| Tu'er Shen (`tuer_shen_`) | Needle and Thread | Mooncake | Moon Hop | Two Hearts | Red Thread | Pound the Elixir | Thousand Li Thread | Meet Me Halfway | Fated |
| Pythia (`pythia_`) | Omen | Good Omen | Foresight | Ward | Bad Omen | Delphic Vapours | Already Foretold | Coils of Python | Prophecy |
| Thelxi (`siren_`) | Lyre | Soothing Verse | Riptide | Harmony | Lullaby | Crescendo | Shipwreck | Sea Mist | Siren Song |

![The current icons](docs/art_icons.png)

## Portraits

`art/portraits/<champion>.png`, with the same names as the models. Square, **40x40** (or 80x80 or 160x160), transparent background.

**You may not need these.** The game photographs each model by itself, so a new model gets a new portrait.

![The current portraits](docs/art_portraits.png)

## Floors and walls

`art/tiles/<name>.png`. These are your Temple Keeper tiles, and **nothing here is needed**. Floors and tops are 32x32, walls 32x48, no transparency, and they must repeat without a seam. Larger sizes with the same shape work too. One tile covers 2 metres. Changing one here doesn't touch Temple Keeper.

| Arena | Main floor | Special floor | Walls (side, top) |
|---|---|---|---|
| Steps of Olympus | `gate_marble`, `room_statue_fill` at the rim | `zeus_floor` in the middle, `room_dormitory` where you start | `zeus_wall_side`, `zeus_wall_top` |
| Ball Court of Xibalba | `room_prison_fill`, `rock_top_3` | `room_treasury`, `room_barracks_fill` | `orichalcum_side`, `orichalcum_top` |
| Asphodel Ford | `room_grove_fill`, `dirt`, `dirt_2` | `room_shrine`, `room_grove` | `rock_side`, `rock_top` |
| Around them | `dirt`, `bedrock_top`, `dirt_3` | `poseidon_floor` under water | `rock_side`, `bedrock_side`, `rock_side_2` |

Columns are made from `gate_marble`, and the stands from `room_statue_fill` or `rock_top_3`.

![The current tiles](docs/art_tiles.png)

## Menus

`art/ui/`

| File | What it is | Size |
|---|---|---|
| `logo.png` | Shown in place of the word "Hubris". That name is only Claude's working title. | Any shape; it is fitted into 420x130. 105x32 at 4 times its size fits well. |
| `title_bg.png` | Behind the title, in place of the fight between bots. Keep the left third calm, because the buttons sit there. | 480x270 |
| `panel.png` | Panels and popups | 24x24 |
| `button.png` | Every button. If you draw only this one, it is used for all states. | 24x16 |
| `button_hover.png`, `button_pressed.png`, `button_disabled.png` | Mouse over; held down or chosen; not available | 24x16 |

Panels and buttons stretch: the outer **6 pixels stay as drawn**, and the middle fills the rest. Text is light cream, so keep the middles dark.

**Not replaceable yet:** the health bars, the cursor, the crowd, the circles on the ground and particle effects. Tell Claude if you want to draw one of these and it gets a slot.

## Sounds

`art/sounds/<name>.ogg` or `.wav`. Mono, short, and no silence at the start. All are made by code today, and the pack has each one so you can hear what you are replacing. Some are shared between champions.

- **Heard most, so best to replace first:** `tick` (you hit), `hit`, `heal`, `kill`, `death`, `swing`, `click`
- **The match:** `horn`, `altar_good` and `altar_bad` (who took the orb), `win`, `lose`
- **Raijin:** `beat`, `zap`, `jump`, `thunder`, `ward`, `beat_big`
- **Xochipilli:** `swing`, `thorn`, `wind`, `chime`, `bloom`, `song`, `ult`
- **Sun Wukong:** `swing`, `swing_big`, `jump`, `land`, `stone`, `blink`, `quake`
- **Hades:** `swing`, `chain`, `blink`, `soul`, `roots`, `cerberus`
- **Poseidon:** `swing`, `splash`, `wave`, `quake`
- **Achilles:** `swing`, `swing_big`, `charge`, `clang`, `horn`, `jump`, `land`, `ult`
- **Polyphemus:** `swing_big`, `quake`, `jump`, `sheep`, `charge`, `cerberus`
- **Camazotz:** `swing`, `chisel`, `wind`, `blink`, `howl`, `ult`
- **Hyacinthus:** `discus`, `wind`, `bloom`, `ult`
- **Thoth:** `chisel`, `gaze`, `blink`, `ward`, `splash`, `ult`
- **Zeus:** `bolt`, `zap`, `thunder`, `owl`, `wind`
- **Atalanta:** `arrow`, `jump`, `hit_big`, `chime`, `wind`, `horn`
- **Medusa:** `venom`, `gaze`, `slither`, `ult`
- **Hun Batz:** `chisel`, `howl`, `vine`, `chime`, `splash`
- **Persephone:** `thorn`, `bloom`, `blink`, `ward`, `roots`, `spring`, `stone`, `ult`
- **Ah Puch:** `rot`, `owl`, `bells`, `soul`, `roots`, `ult`
- **Tu'er Shen:** `chisel`, `pluck`, `jump`, `land`, `chime`, `vine`, `beat_big`, `blink`, `ult`
- **Pythia:** `chime`, `heal`, `blink`, `ward`, `gaze`, `slither`, `ult`
- **Thelxi:** `pluck`, `song`, `splash`, `chime`, `wave`, `wind`, `ult`

## Music

`art/music/<name>.ogg`. Loops forever, so the end must run into the start. Stereo. `title.ogg` plays in menus; `olympus.ogg`, `xibalba.ogg` and `asphodel.ogg` in the arena of that name; `overtime.ogg` when the arena closes in, so make that one fast.

## Style

- **Retro pixel art, sharp shapes:** flat sides, hard corners, single angled cuts. The same rule as your Temple Keeper models.
- **Don't paint light or shadow from one side.** The game lights everything.
- **Champions should be brighter than the floor.**
- **Blue and red mean friend and foe** on outlines and circles.

For Steam: anything you replace here stops counting as AI-made. Tell Claude which pieces are yours and `AI_DISCLOSURE.md` gets updated.
