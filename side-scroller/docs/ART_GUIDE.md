# Bloom Below art guide

Every picture in this game can be replaced with your own PNG. Up to v0.10.0 the game drew everything with code, so there were no files to swap. From v0.11.0 it looks in a folder called `art` for a file with the right name. If the file is there, it is used. If not, you see the drawing the game already had. You can do one picture at a time.

None of the floors here come from Temple Keeper. They are drawn by this game, so they are on the list like everything else.

## Trying a picture in the game

1. Unzip the game. Beside `BloomBelow.exe` there is a folder called `art`.
2. Unzip `art_templates.zip` somewhere else. It holds the game's own 338 drawings as PNGs, with the right names, sizes and folders.
3. Copy one you want to change into the same place in `art`. For example `art/people/sappho.png`.
4. Paint over it and save.
5. Start the game. If it is already running, press **F5** and it reads the folder again.

F5 also writes `art/_check.txt`. It lists every file and says `ok`, `STRETCHED` (wrong shape) or `NOT USED` (no picture has that name). Look there first if something doesn't show up.

When you're happy with a picture, send it to Claude in the project and it goes into the game for everyone.

## The rules

| Rule | |
| --- | --- |
| Format | PNG with a transparent background. Sky pictures and `ground` tiles fill the whole picture |
| Names | Lower case, underscores, exactly as in the lists below |
| Size | The lists give the size **in the game**, which is 1280 x 720. The templates are twice that, so they stay sharp on a big screen. Any size works if the shape is the same: half, same, double or four times |
| Pixel art | Files up to 160 px tall are enlarged without blur. Draw at the size in the list for small pixels, or at half of it for chunky ones. Use the same scale everywhere |
| Facing | Everyone faces **right**. The game flips them |
| Feet | People, foes that walk, bosses and things on the floor stand **8 px above the bottom edge**, in the middle (16 px in the templates). Flying foes and thrown things sit in the exact middle |
| Animation | Put the frames side by side in one file, all the same size. The game counts them from the width. They play at 10 frames a second. One frame is fine |
| Glow | Don't paint the soft light around benches, keepsakes and people. The game adds it |
| Getting hurt | Don't draw a white flash. The game does it |

The size of a picture does not change how hard anything is. What can be hit stays the same, so keep the body about where it is in the template.

## What to draw first

In order of how much of the screen it changes:

1. **Hyacinth** (13 poses, always on screen). `idle` alone works for every pose.
2. **Ground for one region**: `ground`, `top`, `side`, `under`, `plank`. Five small tiles.
3. **Backdrops for the same region**: `sky`, `far`, `mid`, `near`.
4. **Portraits**, which are the biggest view of anyone's face.
5. **The people** themselves.
6. Bosses, then foes, then the rest.

## Hyacinth: `art/hyacinth/`, 128 x 128

| File | When | Frames in the template |
| --- | --- | --- |
| `idle` | Standing | 1 |
| `run` | Running. One strip is two steps, and it keeps time with his feet | 8 |
| `jump`, `fall` | Going up, coming down | 1 |
| `dash` | Dashing | 1 |
| `cling` | Holding on to a wall, which is on his right | 1 |
| `slam` | Dropping like a pine trunk | 1 |
| `attack`, `attack_up`, `attack_down` | Swinging the discus. Played once, very fast, so 3 or 4 frames is plenty | 3 |
| `heal` | Holding still to grow a petal back | 1 |
| `hurt` | Just been hit | 1 |
| `rest` | Sitting on a bench | 1 |

Missing poses borrow another one, and in the end `idle`. Draw the discus in his hand. If you want him empty-handed while it is flying, add `idle_empty`, `run_empty` and so on. Once he has a picture, the loose cloak and the hair are part of it.

## People: `art/people/`, 160 x 160

`<name>.png`, and `<name>_talk.png` if you want them to move while they speak.

`achilles` `anactoria` `apollo` `asushunamir` `atthis` `caeneus` `callisto` `coyote` `enkidu` `gilgamesh` `hermaphroditus` `ianthe` `inspector` `iphis` `kalais` `kalamos` `karpos` `macuil` `narcissus` `orpheus` `patroclus` `sappho` `thamyris` `tiresias` `tuershen` `xochipilli` `zephyrus`

- `apollo` is drawn the right way up. The game turns him over, because you see him in the water.
- `orpheus` is his head and his lyre on a rock.
- `coyote` includes his drum.
- `inspector`, `macuil` and `zephyrus` are how they look after the fight, when you can talk to them.

## Portraits: `art/portraits/`, 192 x 192

The face in the talk box. The same names as the people, plus `hyacinth`. The round frame is 124 px across in the middle. Hair, crowns and ears can stick out over it.

## Ground: `art/tiles/`

One tile is 48 x 48. The name is the region, then the part: `lesbos_ground.png`. Leave the region out (`ground.png`) and it is used everywhere that has no file of its own.

| Region | Where |
| --- | --- |
| `asphodel` | The Asphodel Meadows |
| `pines` | The Lapith Pines |
| `moon` | The Rabbit's Court |
| `lesbos` | Lesbos, the Singing Isle |
| `flower` | Tamoanchan, House of Flowers |
| `leuke` | Leuke, the White Isle |
| `lethe` | The river Lethe |
| `kur` | Kurnugi, the Land of No Return |
| `thread` | The Thin Place, the last room |

| Part | Size | What it is |
| --- | --- | --- |
| `ground` | 48 x 48 | The inside of the ground. Repeats in every direction. Keep it dark, it fills a lot of the screen |
| `top` | 48 x 72 | The surface you walk on. **The walking line is 24 px down.** Grass and flowers go above it, earth below. Repeats sideways |
| `side` | 48 x 48 | A left-facing wall. The wall starts 24 px from the left, and lumps can stick out to its left. The game flips it for the other side. Repeats up and down |
| `under` | 48 x 72 | A ceiling. The ground ends 48 px down, and roots can hang below. Repeats sideways |
| `plank` | 48 x 48 | A thin ledge you can jump through. You stand on its top edge |
| `thorn` | 48 x 48 | Thorns pointing up. The game turns them for walls and ceilings |
| `crack` | 48 x 48 | Cracks drawn over a floor that can be broken |
| `weak` | 48 x 48 | Fainter cracks over a hidden way through |

More than one version: add `_2`, `_3` and so on (`moon_ground_2.png`), and the game mixes them. If you draw `top`, the game stops growing its own grass and flowers there, so put yours in the picture. The templates for these don't join up perfectly at the edges. Check yours with View > Tiled Mode in LibreSprite.

## Backdrops: `art/backdrops/`

| File | Size | What it is |
| --- | --- | --- |
| `<region>_sky` | 1280 x 720 | Behind everything. Doesn't move |
| `<region>_far`, `_mid`, `_near` | 1280 x 900 | Three layers of scenery, transparent above. Near ones move faster. Ground level is about 600 px down. Fill everything below it. The left and right edges must join |

Pale and low in contrast works best, so people and foes stand out in front.

## Foes: `art/foes/`, 192 x 144

`<foe>.png` is enough. Add `<foe>_<state>.png` for the moments listed. The ones in **bold** warn the player, so make them look clearly different.

| Foe | What it is | Extra states |
| --- | --- | --- |
| `mourner` | Hooded shade that walks | |
| `ker` | Winged death spirit (flies) | **`ready`**, `swoop`, `rest` |
| `bulb` | Plant that spits seeds | **`spit`** |
| `crawler` | Beetle on walls and ceilings. The game turns it | |
| `hoplite` | Shield and spear | `hunt`, **`ready`**, `lunge`, `open` (shield down) |
| `lantern` | Paper lantern (flies) | |
| `hopper` | Hopping corpse with a paper charm | `air`, `land` |
| `runner` | Court runner with a staff | `hunt`, **`ready`**, `smash` |
| `inkling`, `droplet` | Ink blob, and the small ones it splits into | `air`, `rest` |
| `page` | Loose page (flies) | |
| `quill` | Pen that drops on you (flies) | **`ready`**, `drop`, `stuck` |
| `hummer` | Hummingbird (flies) | **`line`**, **`ready`**, `dart`, `rest` |
| `monarch` | Butterfly (flies) | |
| `cempa` | Marigold. Closed, it can't be hurt | **`open`** |
| `gull` | Sea bird (flies) | **`ready`**, `dive`, `back` |
| `whirl` | Knot of wind | **`ready`**, `rush` |
| `thrower` | Marble discus thrower | **`ready`**, `thrown` |
| `nameless` | Shade that swims through the floor | `sink`, `under`, `rise`, **`grab`** |
| `wisp` | A lost letter (flies) | |
| `plumed` | Feathered dead of Kurnugi | **`crouch`**, `rise`, **`hang`**, `drop`, `eat` |

`nameless` keeps the drawn puddle for `sink`, `under` and `rise` until you draw those.

## Bosses: `art/bosses/`, 480 x 320

`<boss>.png` is enough here too. `stagger` (stunned, hit them now) and `fall` (beaten) exist for all of them.

| Boss | Other states |
| --- | --- |
| `monychus`, the centaur | `roar`, `walk`, **`paw`** (about to charge), `gallop`, `daze` (hit the wall), **`raise`** (trunk overhead), `smash`, `hurl` (throws logs), **`crouch`**, `leap` |
| `inspector` | **`slash`**, `seals`, `edicts`, `scroll` (the long scroll itself is drawn by the game) |
| `scholiast`, four pens | `strike`, `blots`, `pens`, **`aim`**, `dash`, `rest` |
| `macuil`, the dancer | `bow`, `steps`, `sweep`, `stomp`, `petals`, `beans` |
| `zephyrus` | `cast`, `gust`, `twist`, **`aim`**, `swoop` |
| `lethe` | `surge`, `geyser`, `mist`, `rain`, `flood`, `rest` |
| `namtar` | `ring`, `spiral`, `wall`, **`aim`**, `dash`, `rest` |

Some templates for different states look the same, because the arm or weapon moves by itself in the drawn version. Monychus's `raise` is the main one: the trunk should be up over his head.

## Things in the rooms: `art/props/`, 128 x 128 unless it says otherwise

| File | What it is |
| --- | --- |
| `bench` (160 x 128) | Where you rest and save |
| `tablet` | Stone to read |
| `urn` | Breaks for coins |
| `drum` | Throws you up when struck |
| `petal`, `notch`, `fragment` | Torn petal, loop of red thread, scrap of Sappho. They float by themselves |
| `bloom` | The hyacinth that holds what you dropped |
| `power_dash`, `power_throw` | The two powers found on a stand |
| `arch` (192 x 192) | The seven gates. One picture for all seven |
| `pile` (320 x 192) | The pines heaped on Caeneus |

## Keepsakes: `art/keepsakes/`, 48 x 48

Round, with the frame included. They are shown up to three times this size, so draw these at four times (192 x 192) unless it's pixel art.

`reed` `fruit` `myrtle` `shell` `bow` `javelin` `root` `violet` `peach` `sleeve` `jar` `votive` `mirror` `anklet` `skin` (waterskin) `stars` `plant` `plectrum` `feather`

## Thrown things: `art/shots/`

| File | Size | What it is |
| --- | --- | --- |
| `discus` | 64 x 64 | His discus in flight, 30 px across. The game spins it. Zephyrus throws the same one |
| `petal`, `plume`, `edict` | 64 x 64 | Point them right. The game turns them |
| `ink`, `seed`, `ember`, `cone`, `stone`, `blight`, `mist` | 64 x 64 | Keep them bright and easy to see |
| `log` | 96 x 96 | Spins |
| `seal` | 128 x 128 | The Inspector's stone stamp. Its foot is on the floor line |
| `pen` | 64 x 128 | Falls point down |
| `twister` | 160 x 176 | Small whirlwind |
| `surge` | 224 x 160 | Wave of river water, going right |

## Screens: `art/ui/`

| File | Size | What it is |
| --- | --- | --- |
| `logo` | 800 x 200 | The title, in place of the words |
| `title_bg` | 1280 x 720 | Behind the title. No template, because the game shows the first room there |
| `panel` | 48 x 48 | Every box. The outer 12 px on each side are the border and the corners don't stretch. Keep the middle dark, the text is pale |
| `petal`, `petal_empty` | 48 x 48 | Health |
| `obol` | 32 x 32 | The coin beside your money |

## Not replaceable yet

Sword-arc and dash effects, sparks, the water, the glowing floor strips in the dance, the map, and the fonts. Ask if you want any of these.

## Steam

All the art in the game today was made with AI, as code. If this goes on Steam, that has to be disclosed, the same as for Temple Keeper. A template you paint over also started as AI art, so draw from scratch where that matters to you.
