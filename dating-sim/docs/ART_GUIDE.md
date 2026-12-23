# Votive Hearts art guide

Every picture in the game is a stand-in, so you can replace any of them, one at a time, in any order. Send the PNGs in the chat with the names below and Claude puts them in and makes a new version. (In the Godot project they go in the folders shown; open the project once so it imports them.)

None of the art comes from Temple Keeper, so there are no shared floors here.

## The basics

| Setting | Value |
|---|---|
| Format | PNG |
| Names | Exactly as below: lower case, underscores, no spaces |
| Screen | 1600 x 900 |
| Smaller drawings | Fine, if the shape is the same. A 400 x 500 portrait is stretched to fit |
| Pixel art | Works, but the game smooths pictures when it stretches them. If you go pixel art, say so and Claude will switch to crisp pixels |

| What | Folder | Size | How many | See-through background |
|---|---|---|---|---|
| Portraits | `art/portraits/` | 800 x 1000 | 34 people, up to 7 moods each | Yes |
| Places | `art/places/` | 1600 x 900 | 12 | No |
| Presents | `art/gifts/` | 192 x 192 | 12 | Yes |
| Game icon | `art/ui/icon.png` | 256 x 256 | 1 | Either |

## What to draw first

1. **`asterion_smile` and `ligeia_smile`**: they're on the title screen.
2. **`gate` and `doros`**: the first place, and the first person who talks to you.
3. **One full person you love.** Seeing one in the game will tell you if the size and style feel right before you do thirty more.
4. The rest of the places. There are only 12, and they fill the whole screen.
5. Everyone else, `neutral` first.

## Portraits

Name: `<who>_<mood>.png`, for example `manto_laugh.png`.

![Moods](art_guide/moods.png)

- The moods are `neutral`, `smile`, `laugh`, `sad`, `angry`, `shy`, `surprised`.
- **You don't need all seven.** Any mood you skip shows your `neutral` instead. Tell Claude which person is finished, so the old stand-in moods are taken out. `neutral`, `smile` and `sad` go a long way.
- Only the face needs to change between moods. Keep the body in the same spot, or it will jump.
- Profiles should face **left**. The game flips people who stand on the left side, so avoid writing on clothes.
- Leave the background see-through.

![Where things go](art_guide/portrait_layout.png)

- Keep the face inside the red box. Horns, hats and wings can go outside it.
- The bottom part (below about 685) is behind the text box while they talk, but it shows when they stand in a room, so draw clothes right down to the bottom edge.
- `portrait_template.png` has these lines on a see-through picture. Put it on a layer of its own, and hide it before you save.

### Who to draw

![Everyone](art_guide/everyone.png)

The looks are only what the stand-ins have. Change anything you like. The story does mention a few of these, such as Sthenno's blindfold, Talos's nail and seabird, and Phix's inky paws.

| File name starts with | Who | Now looks like | Pronouns |
|---|---|---|---|
| `aithe` | Aithe, flame of the great brazier | Woman made of fire, flame hair, in a dark dress | she/her |
| `arges` | Arges, smith of the thunderbolts | Cyclops smith, one eye, beard, leather apron | they/them |
| `aspis` | Aspis, the bronze Shield | Round bronze shield behind a close-cropped bronze woman, star on her chest | she/her |
| `asterion` | Asterion, the Minotaur | Bull-headed man, white star on his forehead, flower behind one ear | he/him |
| `charon` | Charon, the ferryman | Old ferryman in a hood, coins on a string, tiny three-legged dog | he/him |
| `echo` | Echo, the voice on the roof | Pale green nymph with fading copies of herself | she/her |
| `elaia` | Elaia, spirit of the oldest olive | Old woman with an olive-leaf crown, bark behind her | she/her |
| `enoptra` | Enoptra, the bronze Mirror | Silvery face in a round bronze mirror, crack at the temple | she/her |
| `herma` | Hermaphroditos, god of the spring | Long wet hair, water lilies, soft beard | they/them |
| `hermes` | Hermes, god of roads | Winged traveller's hat, yellow scarf | he/they |
| `kaineus` | Kaineus, the man no blade can cut | Bearded hero, crested helmet pushed back, fir sprig | he/him |
| `keramis` | Keramis, the mended amphora | Black-figure amphora man, gold-mended cracks | he/him |
| `keraunos` | Keraunos, the Thunderbolt | Lightning-bolt hair, wild and gold | any pronouns, quickly |
| `kline` | Kline, the Bed | Soft, quilted, a red blanket round them | they/them |
| `ligeia` | Ligeia, the Siren | Teal-haired siren in a feather cloak | she/her |
| `manto` | Manto, the Oracle | Oracle in a white veil, laurel, dark skin | she/her |
| `maron` | Maron, the Satyr | Curly-bearded satyr with small horns, very loud tunic | he/him |
| `masks` | Gela and Threna, Comedy and Tragedy | Both masks together (shown in the Frieze) | she/her, both of them |
| `mene` | Mene, the Moon | Moon-pale, blue hair, crescent on the brow | she/they |
| `mitos` | Mitos, the Red Thread | Red thread for hair, wound in red | it/its |
| `naus` | Naus, the old warship | Weathered old warship: rope, sail, painted eyes on her shoulders | she/her |
| `nikias` | Nikias, the ghost in the green bed | See-through freckled young man in a green blanket | he/him |
| `phix` | Phix, the Sphinx | Sphinx: gold lion body, wings, dark plaits, ink on her paws | she/they |
| `podarge` | Podarge, the Harpy | Harpy with spiky purple hair, brown wings, stolen buttons | she/her |
| `pyle` | Pyle, spirit of the Gate | Marble person with a temple roof for a crown | they/them |
| `sthenno` | Sthenno, the Gorgon | Green gorgon, snakes, linen blindfold, small tusks | she/her |
| `stoa` | Stoa, the third Column | Marble man whose hair is a column top, dove on his head | he/him |
| `talos` | Talos, the bronze man | Bronze giant, glowing seam in the neck, seabird nesting on one shoulder | he/it |
| `thronos` | Thronos, the Throne | Kingly man with a throne's back behind his head | he/him |

These people talk but can't be dated:

| File name starts with | Who | Now looks like | Pronouns |
|---|---|---|---|
| `doros` | Doros, the other Acolyte | Tired, kind man in a brown hood | he/him |
| `gela` | Gela, the Comic Mask | Laughing gold theatre mask, red curls | she/her |
| `poseidon` | Poseidon, the sea | Sea-green hair and beard, coral crown | he/him |
| `threna` | Threna, the Tragic Mask | Weeping white theatre mask, blue hair | she/her |
| `zeus` | Zeus, lord of the temple | White hair and beard, gold laurel, blue cloak | he/him |

The masks of Comedy and Tragedy use three sets: `gela` and `threna` when they talk, and `masks` for the two together.

## Places

![Places](art_guide/places.png)

**Red boxes are living things painted into the place.** You tap the picture itself to talk to them, so the bed, the ship or the moon has to be inside its box. If you'd like one somewhere else, move it and tell Claude, and the box will be moved to match.

**Blue boxes are where people stand** on top of the picture. Keep that part simple.

- The floor starts at 690 pixels from the top.
- Buttons cover the bottom (from about 734 down), and there are panels along the top. `place_template.png` shows them in blue, and the floor line in red. Nothing important should go there.
- While people talk, everything below about 610 is behind the text box.
- The key pattern along the top is part of each picture, so you can keep it or drop it.

Positions are left, top, then width x height, in pixels at 1600 x 900.

| File | What it shows | Living things in the picture | People standing in front |
|---|---|---|---|
| `cove.png` | Beach, sea, cliff | Naus at 550, 236, size 360 x 264 | Ligeia; Talos |
| `dorm.png` | Bedroom, night window | Enoptra at 1430, 300, size 160 x 180; Kline at 90, 500, size 390 x 190; Nikias at 560, 500, size 390 x 190 | none |
| `forge.png` | Furnace, tools, anvil | Aspis at 220, 450, size 220 x 220 | Arges |
| `gallery.png` | Statues between columns | Stoa at 575, 126, size 90 x 560 | Sthenno |
| `gate.png` | Front of the temple, sunrise | Pyle at 560, 350, size 480 x 330 | Hermes |
| `grove.png` | Olive trees, pool | Elaia at 1280, 230, size 300 x 440 | Hermaphroditos; Maron |
| `hall.png` | Feast hall, garland, tables | Aithe at 710, 440, size 180 x 250; Keraunos at 696, 264, size 208 x 172; Gela and Threna at 180, 300, size 230 x 170 | none |
| `labyrinth.png` | Maze walls, dark doorway, ivy | Mitos at 560, 694, size 250 x 74 | Asterion; Charon |
| `market.png` | Three stalls with striped awnings | Keramis at 128, 460, size 106 x 106 | Podarge |
| `rooftop.png` | Night sky, railing (also behind the title screen) | Mene at 1130, 136, size 180 x 170 | Echo |
| `shrine.png` | Star wheel, tripod, braziers | none | Manto; Phix |
| `throne.png` | Big gold throne on steps | Thronos at 640, 210, size 320 x 400 | Kaineus |

## Presents

![Presents](art_guide/gifts.png)

They're seen small (about 60 to 120 pixels), lying on the floor and on buttons, so use a big simple shape with a dark outline.

| File | What it is |
|---|---|
| `bell.png` | Small bell |
| `button.png` | Button |
| `cheese.png` | Wedge of cheese |
| `feather.png` | Feather |
| `fig.png` | Fig |
| `honeycake.png` | Honey cake |
| `lily.png` | Water lily |
| `oil.png` | Flask of oil |
| `pear.png` | Pear |
| `ribbon.png` | Red ribbon |
| `shell.png` | Shell |
| `stick.png` | A very good stick |

## The look now

It's a Greek vase: thick dark outlines, flat colours, no shading. You don't have to keep it, but if you replace things a few at a time, sharing these colours helps old and new sit together.

| Colour | Code | Used for |
|---|---|---|
| Ink | `#1b100c` | Outlines |
| Glaze | `#241511` | Panels and buttons |
| Clay | `#c26b38` | Borders, pots |
| Cream | `#f3e3c3` | Text, marble, cloth |
| Gold | `#e6b63c` | Titles, metal |
| Wine red | `#b8391f` | Trim |
| Sea teal | `#2f7f88` | Water, cloth |
| Night blue | `#29406e` | Cloaks, sky |
| Olive | `#6d7d38` | Leaves |

## Not pictures yet

Buttons, panels, the nectar drops, the blinking eye on living things, and the pieces inside the six small games are drawn by the game, so there's no file to replace. If you'd like to draw any of them, ask Claude to add a slot for it.

## Sounds

Music and sounds can be replaced the same way, as `.ogg` files in `audio/`:

- Music that loops: `title`, `temple`, and one named after each place (`cove`, `dorm`, `forge`, `gallery`, `gate`, `grove`, `labyrinth`, `market`, `rooftop`, `shrine`, `throne`). The feast hall uses `temple`, or its own if you add `hall`.
- Short sounds: `click`, `step`, `meet`, `sleep`, `love`, `friend`, `spurned`.
