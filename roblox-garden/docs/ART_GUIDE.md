# Grow for the Gods: art guide

Everything you can replace in the Roblox garden game: what it is, how big, and what to call it. "Grow for the Gods" is only a working title.

## Where this stands

- The game is a paused first draft. It has never been run in Roblox.
- Every look in it is a placeholder that Claude built out of plain Roblox blocks, balls and cylinders. There are no texture, model or picture files in it yet.
- **Your files won't load by themselves yet.** Only sounds have a slot today. The names below are the plan, so you can start drawing now, and Claude adds the loading when work on the game starts again.
- **Temple Keeper's floors can stay as they are.** None are in this game yet, but several fit. See "Floors and textures".

The pictures come from the game's own shapes, drawn outside Roblox. Light and materials will look different in the real thing.

| Picture | Shows |
| --- | --- |
| [island.png](art_guide/island.png) | The whole island: six gardens round the market square |
| [agora.png](art_guide/agora.png) | The market square, altar and six stalls |
| [garden.png](art_guide/garden.png) | One player's garden |
| [crops.png](art_guide/crops.png) | All 16 crops, with ids and colours |
| [beasts.png](art_guide/beasts.png) | All 10 beasts, with ids and colours |

## What to draw first

1. **Bed soil and grass** (`bed.png`, `grass.png`). They cover most of the screen.
2. **The first four crops:** `barley`, `crocus`, `olive`, `hyacinth`. Every new player sees these.
3. **Acolyte.** Your Temple Keeper one can be reused, so this may already be done.
4. **Money icons and the shop pictures** (`coins`, `faith`, `bag`).
5. **The game icon.** It is what people tap on Roblox.
6. Everything else, in any order. Each piece works alone.

## Sizes

Roblox measures in **studs**. A garden bed is about 5 x 5 studs, and a Roblox player is about 5 studs tall.

| Kind | Tool | Size | Format |
| --- | --- | --- | --- |
| Floor texture | LibreSprite | 32 x 32 px, repeats every 5 studs | PNG |
| 3D model | Blockbench | 4 Blockbench units = 1 stud, so a bed is 20 units | `.glb` |
| Model texture | Blockbench | 32 x 32 or 64 x 64 px | inside the `.glb` |
| Icon | LibreSprite | 32 x 32 px | PNG, see-through background |

- Exact model size isn't critical. Claude scales each one to the height in the tables below, but **proportions** should be right.
- 32 px per 5 studs makes the pixels the same size on beds, floors and paths.
- Roblox can keep pixel art crisp on floors and models with a setting called Pixelated, so draw at the small size and **don't enlarge anything** ([announcement](https://devforum.roblox.com/t/keep-pixel-art-sharp-on-meshes-decals-and-textures/5003488)).
- Roblox refuses any single mesh above 20,000 triangles ([rules](https://create.roblox.com/docs/art/modeling/specifications)). Stay far below that: up to 48 plants grow in each of six gardens, and many people play on phones. Aim for **under 300 triangles for a plant without its fruit, 60 for a fruit and 600 for a beast**. A cube is 12 triangles.

## Style

- Same as Temple Keeper: retro pixel art, flat sides, hard corners, angled cuts. Avoid round, smooth shapes.
- Don't paint light or shadow. Roblox lights everything.
- Use the Temple Keeper palette (`temple.gpl`), plus brighter greens and flower colours. This game is outdoors, in the sun.
- Each crop should be recognisable from above and from far away by one strong shape and one strong colour.

## Floors and textures

Each one is a 32 x 32 PNG that repeats on all sides. The Temple Keeper column says what could be used as it is.

| File | Where | Colour now | Temple Keeper tile that fits |
| --- | --- | --- | --- |
| `bed.png` | Garden beds (one tile per bed) | `#6e4e38` | `dirt.png` |
| `bed_wild.png` | Beds not bought yet | `#68944e` | |
| `grass.png` | Island grass | `#74a454` | |
| `garden_grass.png` | Grass inside the walls | `#608e4a` | |
| `path.png` | Garden aisle and the way to the square | `#d8c8a8` | |
| `agora_floor.png` | Market square floor | `#ece6d8` | `zeus_floor.png` |
| `agora_ring.png` | Ring round the altar | `#c6ac7a` | `room_shrine.png` |
| `stall_floor.png` | Under each stall | `#cec6b6` | `room_statue.png` |
| `marble.png` | Garden walls, columns, gates, altar | `#ece6d8` | `gate_marble.png` |
| `column.png` | Round column shafts | `#ece6d8` | `gate_column.png` |
| `sand.png` | Beach | `#e8d4a4` | |
| `water.png` | Sea | `#3a96b2` | `water.png`, if made lighter |
| `rock.png` | Boulders and Mount Olympus | `#969088` | `rock_top.png`, if made lighter |
| `wood.png` | Stall counters and tree trunks | `#866042` | `bridge.png` |
| `awning.png` | Stall roofs: light and dark grey stripes, so the game can colour each stall | | |

For a second look, add `_2`, `_3` and so on, for example `grass_2.png`.

## Crops

A crop is **two models**:

- `<id>_plant.glb`: the plant without anything to pick. The game grows it from small to full size, so one model covers every stage.
- `<id>_fruit.glb`: the part that gets picked. The game makes the copies, puts them on the plant and also uses this model as the seed and bag picture.

Sizes are in studs, width x height. "Picked once" means the whole crop comes out in one go.

| Id | Crop | Whole plant | Fruit | Fruits | What to keep |
| --- | --- | --- | --- | --- | --- |
| `barley` | Barley | 2.0 x 3.4 | 1.7 x 1.6 | picked once | Five golden ears on thin stalks |
| `crocus` | Crocus | 2.2 x 2.5 | 2.0 x 1.3 | picked once | Three purple cups, orange inside |
| `olive` | Olive | 3.5 x 4.9 | 0.6 x 0.6 | 4 | Grey-green crown, twisted trunk |
| `hyacinth` | Hyacinth | 2.0 x 3.7 | 1.4 x 2.1 | picked once | One dense spike, blue fading to violet |
| `grape` | Grapes | 4.6 x 4.4 | 1.0 x 1.2 | 5 | Bunches hanging from a wooden frame |
| `narcissus` | Narcissus | 2.7 x 2.4 | 2.4 x 1.2 | picked once | Pale petals, orange trumpet, nodding head |
| `fig` | Fig | 4.1 x 5.4 | 0.8 x 1.0 | 5 | Dark purple drops, big leaves |
| `laurel` | Laurel | 3.8 x 4.6 | 3.4 x 3.4 | picked once | Grows as a finished wreath |
| `pomegranate` | Pomegranate | 4.4 x 5.4 | 1.0 x 1.3 | 5 | Red fruit with a little crown |
| `asphodel` | Asphodel | 2.7 x 5.0 | 1.4 x 2.6 | picked once | Ghostly white spike, slight glow |
| `lotus` | Lotus | 4.4 x 1.3 | 1.9 x 0.9 | 4 | Pink flowers on a small round pond |
| `mandrake` | Mandrake | 2.9 x 3.4 | 2.5 x 3.0 | picked once | A root with a grumpy face |
| `moly` | Moly | 3.8 x 2.4 | 1.1 x 0.3 | 5 | Black root, glowing white flowers |
| `dragonteeth` | Dragon's Teeth | 3.5 x 2.6 | 2.3 x 2.1 | picked once | Teeth round a soldier's helmet coming up |
| `goldenapple` | Golden Apple | 5.6 x 6.9 | 1.1 x 1.3 | 6 | The tallest plant, shiny gold fruit |
| `ambrosia` | Ambrosia | 5.0 x 3.4 | 0.9 x 1.1 | 6 | Golden bush, glowing pink fruit |

- **Pivot:** plants stand on it, in the middle at ground level. Hanging fruit (olive, grape, fig, pomegranate, golden apple) hangs from it, so put it at the top. Put it at the bottom for every other fruit.
- **Width:** keep plants under 5.5 studs, or neighbours grow into each other.
- **Mutations:** you don't draw these. The game tints the fruit and adds sparkles. Tints work best on fruit in one main colour that isn't very dark.

| Mutation | Tint | Mutation | Tint |
| --- | --- | --- | --- |
| Gilded | `#ffcc48` | Lovestruck | `#ff84a8` |
| Iris-touched | `#ff80dc` | Tidesung | `#36b0be` |
| Dewkissed | `#82c4f0` | Sunblessed | `#ffb038` |
| Moonlit | `#ced6ff` | Shadebound | `#7854b0` |
| Frostbitten | `#beecff` | Stormcharged | `#78beff` |

## Beasts

One model each, named `beast_<id>.glb`. Front faces **north** in Blockbench, feet on the ground, pivot in the middle between the feet. Sizes are width x height x length in studs.

| Id | Beast | Size | What to keep |
| --- | --- | --- | --- |
| `bee` | Bee of Aristaeus | 2.7 x 1.3 x 1.6 | Flies. Stripes and two flat wings |
| `tortoise` | Tortoise of Hermes | 2.2 x 2.2 x 3.1 | Big shell. Hermes made the first lyre from one |
| `owl` | Owl of Athena | 1.7 x 2.3 x 2.1 | Flies. Huge yellow eyes |
| `dove` | Dove of Aphrodite | 1.7 x 2.3 x 2.1 | Flies. White with pink |
| `hippocamp` | Hippocamp Foal | 1.1 x 4.1 x 3.3 | Horse in front. Should have a fish tail; the draft wrongly gives it back legs |
| `hind` | Ceryneian Hind | 1.1 x 4.1 x 3.3 | Golden antlers |
| `cerberus` | Cerberus Pup | 2.7 x 2.8 x 3.7 | Three heads, red eyes |
| `pegasus` | Pegasus Foal | 1.7 x 4.1 x 3.3 | White, with blue-tipped wings. The draft's antlers are a mistake |
| `ram` | Golden Ram | 2.0 x 2.8 x 3.7 | Gold fleece, curled horns |
| `phoenix` | Phoenix Chick | 1.7 x 2.9 x 2.7 | Flies. Flame crest and tail |

- The game moves and bobs beasts by itself, so they need no animations.
- Eggs: `egg_clay.glb`, `egg_marble.glb`, `egg_star.glb`, about 2 studs tall. Terracotta, white marble, and night blue with stars.

## People

| File | Who | Height | Colours now |
| --- | --- | --- | --- |
| `acolyte.glb` | Garden helpers, and the keeper of Acolytes' Hall | 4.2 studs | Yours from Temple Keeper can be used |
| `keeper_demeter.glb` | Seeds | 6.6 studs | Green robe, wheat gold |
| `keeper_hermes.glb` | Market | 6.6 studs | Gold robe, white |
| `keeper_hephaestus.glb` | Forge | 6.6 studs | Rust robe, orange |
| `keeper_artemis.glb` | Beasts | 6.6 studs | Blue robe, silver |
| `keeper_pilgrim.glb` | Pilgrims' Rest | 6.6 studs | Dusty purple, cream |

Same setup as your Temple Keeper units: front to the north, standing on the pivot. An `idle` clip is welcome but not needed. Players use their own Roblox avatars, so there is no player model to draw.

## The island

The island is ordinary Roblox blocks, so anything can also be swapped by hand in Studio.

| File | What | Size (studs) | How many |
| --- | --- | --- | --- |
| `altar.glb` | Altar with fire bowl. The flame is added by the game | 22 wide, 7.5 tall | 1 |
| `god_pillar.glb` | Small column by the altar. The coloured gem on top is added by the game | 2.5 wide, 5 tall | 6 |
| `stall.glb` | Market stall with counter and striped roof | 16 wide, 11 deep, 12 tall | 6 |
| `gate.glb` | Garden gate, like a small temple front | 17 wide, 16 tall | 6 |
| `shrine.glb` | Plinth and urn at the end of each garden | 5 wide, 4 tall | 6 |
| `fountain.glb` | Watering fountain, tinted bronze, silver or gold | 1.5 wide, 2 tall | |
| `cypress.glb` | Tall thin tree | 3 to 5 wide, 12 to 23 tall | 24 |
| `olive_tree.glb` | Scenery olive | 8 to 11 wide and tall | 12 |
| `rock.glb`, `column_broken.glb`, `column_fallen.glb` | Bits of ruin | 2 to 8 | 36 |
| `flower.glb` | Small wild flower, tinted by the game | 0.7 | 54 |
| `olympus.glb` | The mountain and golden hall on the horizon | huge, seen from far away | 1 |

Leave the gate opening at least 10 studs wide and 10 tall, so players and big avatars fit through.

## Screens and icons

The screens use plain rounded boxes now, with small 3D pictures of the crops. All icons are 32 x 32 PNGs with a see-through background and a 1 px dark outline.

- **Money:** `coins`, `faith`, `bag`
- **Menu buttons:** `seeds`, `garden`, `sell`, `altar`, `beasts`, `pilgrims`, `upgrades`, `codex`, `shop`, `settings`
- **Tools:** `amphora`, `nectar`, `fountain_bronze`, `fountain_silver`, `fountain_gold`, `dig`
- **Gods:** `zeus`, `poseidon`, `demeter`, `apollo`, `hades`, `aphrodite`
- **Weather:** `rain`, `frost`, `night`

**Frames** stretch like in Temple Keeper: 24 x 24 px, with corners and border inside the outer 6 px. Names: `panel`, `card`, `button`, `slot`, `slot_selected`. Draw `button` in light grey, because the game colours it.

| Used for | Colour | Used for | Colour |
| --- | --- | --- | --- |
| Window | `#faf3e2` | Yes, buy | `#5c9a50` |
| Card | `#fffcf3` | Money | `#dea63a` |
| Lines | `#d6c49e` | Menu | `#3e62a2` |
| Text | `#40302c` | Faith | `#806cc8` |
| Can't use | `#b0a89c` | Close, warning | `#c05046` |

**Fonts:** the draft uses Fondamento for titles and Builder Sans for the rest, both built into Roblox. I haven't found Cinzel Decorative or Inter Tight in the font list I checked, so words in those would have to be drawn as pictures, like a logo.

## Robux shop and store page

| Picture | Size | Notes |
| --- | --- | --- |
| Game icon | 512 x 512 px | One bold shape. A crop held up to a lightning bolt, for example |
| Thumbnails | 1920 x 1080 px | Best made from real screenshots later |
| Pass icons | up to 512 x 512 px | Roblox cuts these to a **circle**, so keep the corners empty ([rules](https://create.roblox.com/docs/production/monetization/passes)) |

Roblox shows these smoothly, not crisply. For pixel art, draw small and enlarge by whole steps: a 64 x 64 drawing times 8 is 512 x 512.

- **Passes:** Sandals of Hermes, Two Extra Acolytes, Amalthea's Horn, Patron of the Temple
- **Products:** Pilgrim's Basket, Call Demeter, Chronos Nods Off, and seed packs for Pomegranate, Lotus, Moly and Golden Apple

## Sounds

Sounds already have a slot: `click`, `plant`, `pick`, `coins`, `good`, `bad`, `water`, `thunder` and `music`. The draft uses sounds that come with Roblox and has no music. Roblox takes MP3, OGG, WAV and FLAC, up to 7 minutes each ([limits](https://create.roblox.com/docs/cloud/guides/usage-assets)). The [Temple Keeper sound guide](/mnt/project-files/temple-keeper/SOUND_SPEC.md) covers recording and tools.

## Sending files

Post the PNG, `.bbmodel` or `.glb` files in the project, one or many at a time. Keep your `.bbmodel` originals. Files have to be uploaded to Roblox from your own account before the game can show them, and Claude will walk you through that when the game is running.
