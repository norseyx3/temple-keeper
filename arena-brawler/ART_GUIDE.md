# Hubris art guide

Every piece you can replace in the arena brawler, with exact file names and sizes. It works the same way as the hero shooter's guide, and uses the same Blockbench settings.

**Short version:** put a file with the right name in the `art` folder beside the game, then start the game. You don't need Godot. Floors and walls are painted surfaces and can stay. What needs you most is the champions.

## How to swap something

1. Unzip the game. Beside `Hubris.exe` there is a folder called `art`, with a folder inside for each kind of piece.
2. Save your file there under the exact name from this guide, for example `art/models/wukong.glb`.
3. Start the game and click **Your art** on the title screen. It lists every file in use, and says what is wrong with any that can't be used.
4. While you work, leave the game open on that page and press **Load again** after each save.

If a file is missing or unusable, the game uses its own version, so nothing breaks. When you update to a new version, copy your `art` folder across. Only you see your art until you send Claude the files to build in.

**Hubris-art-pack.zip** has the current version of everything except the props and thrown things, which are made by code: a Blockbench file and the finished model for each champion, all icons, portraits, surfaces, frames, sounds and music. Open one, paint over it, save it into your `art` folder.

The Blockbench files are the simple box figures. The rounded ones in the game (`.glb`) are grown from them by a script, which also adds the eyes. If you repaint or reshape a box figure, send it to Claude to be rounded the same way, or export it as it is and the game shows it with its boxes.

## What to draw first

1. **The champions.** Their shapes are Claude's, and since v0.9.0 each has its own look here, drawn to be told apart from above, so they are no longer the same files as in the hero shooter. Painting over them in Blockbench is the quickest route, because the groups and animations are already there.
2. **The ambrosia orb, columns and cups.** They are on every arena and are plain blocks today.
3. **Logo and title background.**
4. **Ability icons.** Clean outlines, written in `scripts/signs.gd`. The game draws a coloured tile behind each one (colour: what it does; shape: how you use it), so an icon only needs a clear pale figure.

## Champions (3D models)

`art/models/<name>.glb`

| File | Champion | Height (units) | Eyes at | Colour in menus | Holds |
|---|---|---|---|---|---|
| `raijin.glb` | Raijin, fighter | 13.0 | 10.9 | Storm blue | Drumstick |
| `xochipilli.glb` | Xochipilli, fighter | 13.0 | 9.6 | Coral | Heart staff |
| `wukong.glb` | Sun Wukong, fighter | 13.0 | 9.7 | Gold | Banded staff |
| `hades.glb` | Hades, tank | 18.6 | 15.3 | Violet | Bident |
| `poseidon.glb` | Poseidon, tank | 17.2 | 15.3 | Sea blue | Trident |
| `achilles.glb` | Achilles, tank | 11.7 | 9.6 | Red | Spear |
| `patroclus.glb` | Patroclus, fighter | 11.3 | 9.6 | Blue | Javelin |
| `polyphemus.glb` | Polyphemus, tank | 16.9 | 14.8 | Sand | Club |
| `camazotz.glb` | Camazotz, fighter | 11.1 | 9.6 | Blood red | Obsidian blade |
| `hou_yi.glb` | Hou Yi, tank | 11.8 | 9.6 | Orange red | Red bow, in the left hand |
| `ne_zha.glb` | Ne Zha, fighter | 11.5 | 9.7 | Rose | Fire-tipped spear |
| `set.glb` | Set, fighter | 12.2 | 10.5 | Desert red | Was-sceptre |
| `horus.glb` | Horus, tank | 12.2 | 10.1 | Gold | Spear |
| `loki.glb` | Loki, fighter | 11.4 | 9.6 | Poison green | Two knives |
| `thor.glb` | Thor, fighter | 12.9 | 11.1 | Storm blue | Mjolnir |
| `heimdall.glb` | Heimdall, tank | 12.0 | 9.8 | White gold | Long sword |
| `eitri.glb` | Eitri, tank | 11.8 | 9.7 | Forge orange | Maker's hammer |
| `uriel.glb` | Uriel, fighter | 12.4 | 9.9 | Pale flame | Flaming sword |
| `itztlacoliuhqui.glb` | Itztlacoliuhqui, fighter | 12.6 | 10.0 | Black and frost | Hooked black blade and a straw broom |
| `asag.glb` | Asag, tank | 13.2 | 9.6 | Grey rock, fever green | Boulder fists |
| `geb.glb` | Geb, tank | 15.8 | 9.8 | Field green and barley | Mattock, and a goose on his head |
| `fafnir.glb` | Fafnir, tank | 14.4 | 10.0 | Forest green and gold | Claws, and a helm |
| `xiuhtecuhtli.glb` | Xiuhtecuhtli, tank | 15.2 | 9.8 | Turquoise and fire red | Burning drill |
| `dullahan.glb` | Dullahan, fighter | 13.8 | 10.6 | Black, plum and grave green | Spine whip and his own head |
| `itzpapalotl.glb` | Itzpapalotl, fighter | 14.1 | 10.0 | Obsidian, bone and jaguar gold | Claws and knife-edged wings |
| `lilith.glb` | Lilith, fighter | 13.6 | 10.0 | Blood red, black hair, owl brown | Talons |
| `ek_chuah.glb` | Ek Chuah, fighter | 14.9 | 10.0 | Soot black, cacao and jade | Spear and a scorpion's tail |
| `hyacinthus.glb` | Hyacinthus, ranged | 12.0 | 9.6 | Hyacinth blue | Discus |
| `thoth.glb` | Thoth, ranged | 12.0 | 10.6 | Sky blue | Reed pen |
| `zeus.glb` | Zeus, ranged | 18.1 | 15.3 | Pale blue | Thunderbolt |
| `atalanta.glb` | Atalanta, ranged | 11.4 | 9.5 | Lime | Bow |
| `medusa.glb` | Medusa, ranged | 12.1 | 10.4 | Snake green | Snake wand |
| `hun_batz.glb` | Hun Batz, ranged | 11.2 | 9.4 | Ginger and soot | Chisel |
| `chang_e.glb` | Chang'e, ranged | 11.4 | 9.6 | Moon white | Crescent |
| `hephaestus.glb` | Hephaestus, ranged | 12.8 | 11.1 | Forge orange | Hammer |
| `ra.glb` | Ra, ranged | 12.2 | 10.1 | Sun gold | Ankh staff |
| `freya.glb` | Freya, ranged | 11.4 | 9.6 | Peach | Seidr wand |
| `mephisto.glb` | Mephisto, ranged | 12.6 | 9.8 | Devil red | Walking sword |
| `skadi.glb` | Skadi, ranged | 12.6 | 9.8 | Mountain blue | Bow and skis |
| `ishtar.glb` | Ishtar, ranged | 14.2 | 9.9 | Lapis, red and gold | Eight-pointed star on a staff |
| `tiamat.glb` | Tiamat, ranged | 16.8 | 11.4 | Deep sea blue | Claws and salt water |
| `barbatos.glb` | Barbatos, ranged | 16.8 | 10.0 | Hunting green and brass | Long gun |
| `zurvan.glb` | Zurvan, ranged | 17.4 | 10.0 | Half ivory, half night violet, gold | A small ring of time |
| `persephone.glb` | Persephone, support | 11.7 | 9.5 | Pink | Flower staff |
| `ah_puch.glb` | Ah Puch, support | 13.6 | 10.0 | Bone green | Bell staff |
| `tuer_shen.glb` | Tu'er Shen, support | 13.0 | 9.6 | Red | Needle |
| `pythia.glb` | Pythia, support | 12.5 | 9.6 | Ivory, laurel green and bronze | Staff |
| `siren.glb` | Thelxi, support | 11.3 | 9.4 | Sea green | Lyre |
| `khepri.glb` | Khepri, support | 12.6 | 9.6 | Dawn orange | Sun staff |
| `arachne.glb` | Arachne, support | 12.0 | 9.7 | Violet | Spindle |
| `charon.glb` | Charon, support | 12.0 | 9.9 | River green | Oar |
| `quetzalcoatl.glb` | Quetzalcoatl, support | 11.6 | 9.6 | Quetzal green | Wind staff |
| `hecate.glb` | Hecate, support | 12.2 | 9.8 | Witch purple | Two torches |
| `khione.glb` | Khione, support | 12.0 | 9.7 | Ice blue | Snowflake staff |
| `baba_yaga.glb` | Baba Yaga, support | 12.8 | 10.2 | Red and moss | Pestle and a skull lantern |
| `sequana.glb` | Sequana, support | 12.0 | 9.8 | River teal | Paddle and a pouring jug |
| `morana.glb` | Morana, support | 14.2 | 9.8 | Straw, white linen, red ribbon | Sickle |
| `calliope.glb` | Calliope, support | 13.4 | 10.0 | Saffron, blue and gold | Stylus and wax tablet |
| `caer_ibormeith.glb` | Caer, support | 15.4 | 10.0 | Swan white and lake blue | Silver chain |
| `geshtinanna.glb` | Geshtinanna, support | 13.6 | 10.0 | Wine, clay and vine green | Reed and a clay tablet |
| `arthur.glb` | Arthur, tank | 12.4 | 9.7 | Blue, gold and steel, crimson cap | Excalibur |
| `galahad.glb` | Galahad, tank | 12.0 | 9.7 | White and silver, one red cross | Sword and shield |
| `lancelot.glb` | Lancelot, fighter | 12.0 | 9.7 | Lake blue and steel | Striped tournament lance |
| `mordred.glb` | Mordred, fighter | 12.4 | 9.7 | Black iron and blood red | Clarent, a jagged black sword |
| `gawain.glb` | Gawain, fighter | 12.0 | 9.7 | Forest green, gold and red hair | The Green Knight's axe |
| `bastet.glb` | Bastet, fighter | 11.4 | 9.5 | Black cat, turquoise and gold | Curved knife |
| `merlin.glb` | Merlin, ranged | 15.0 | 9.7 | Midnight blue with gold stars, white beard | Staff |
| `morgan.glb` | Morgan le Fay, ranged | 12.6 | 9.7 | Raven black and fairy green | A raven, magic in her hands |
| `guinevere.glb` | Guinevere, support | 12.2 | 9.6 | Crimson, white and gold | Banner of Camelot |
| `lakapati.glb` | Lakapati, support | 12.4 | 9.6 | Blue torso, woven sash, rice gold and green | Sheaf of rice |
| `cu_chulainn.glb` | Cú Chulainn, fighter | 12.6 | 9.7 | Crimson, white and gold, hair brown, red and gold | Red spear and small round shield |
| `dionysus.glb` | Dionysus, fighter | 12.4 | 9.6 | Grape purple and ivy green, leopard skin | Thyrsus, a staff with a pine cone |
| `caeneus.glb` | Caeneus, tank | 12.6 | 9.7 | Bronze and sea blue, skin like polished bronze | Long spear, broken blades at the feet |
| `tiresias.glb` | Tiresias, support | 12.6 | 9.7 | Sage green and lilac, a white blindfold | Staff with two snakes |
| `hermaphroditus.glb` | Hermaphroditus, ranged | 12.0 | 9.6 | Spring blue and rose, water lilies | Water in both hands |
| `antinous.glb` | Antinous, ranged | 12.0 | 9.6 | White linen, rose red lotus wreath, dark curls | Hunting spear, lotus flowers |
| `ganymede.glb` | Ganymede, support | 11.8 | 9.6 | Red Phrygian cap, white and gold | Golden cup and jug, eagle feathers |
| `zephyrus.glb` | Zephyrus, ranged | 12.2 | 9.6 | Mint and white, flowers in the hair | Two pairs of light wings |
| `gilgamesh.glb` | Gilgamesh, fighter | 12.6 | 9.7 | Lapis blue and gold, long curled beard | Great axe and dagger |
| `enkidu.glb` | Enkidu, tank | 12.6 | 9.6 | Clay skin, a mane of hair, fur | Bare hands |
| `asushunamir.glb` | Asushunamir, support | 12.2 | 9.6 | Rose, turquoise and gold, sparkling eyelids | Hand mirror and frame drum |
| `riastrad.glb` | Cú Chulainn, fighter | 14.6 | 9.9 | Red skin, crimson rags, thorns of hair tipped gold | Claws, a light on his forehead |

`dummy.glb` is the practice dummy. **Attack animations:** the main attack goes through a chain of 1 to 4 movements. Add clips called `attack_1` to `attack_4` to your model to use your own; without them the game poses the arms itself.
Clips called `skill_m2`, `skill_space`, `skill_q`, `skill_e`, `skill_r`, `skill_ex1`, `skill_ex2` and `skill_f` replace the built-in gesture of that ability. Let the blow or the throw happen 45% of the way through.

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
| `column.glb` | Columns in the arenas. A little taller than any champion. | 28 x 53 x 28 | Feet at 0 |
| `cup.glb` | The small healing cups | 8 x 12 x 8 | Feet at 0 |
| `altar.glb` | What floats above a side altar while it burns | 14 x 20 x 4 | Middle at 0 |
| `wall.glb` | One square of wall, in place of the tiles. Every arena uses it. | 32 x 48 x 32. One texture, so it can open up where it would hide someone you can see. | Feet at 0 |
| `decoy.glb` | The stone likeness Wukong leaves. Without a file it is his own model in grey. | 16 x 33 x 16 | Feet at 0 |
| `bulb.glb` | Hyacinthus' Buried Bulb | 6 x 10 x 6 | Feet at 0 |
| `seed.glb` | Persephone's Pomegranate Seed | 5 x 8 x 5 | Feet at 0 |
| `nest.glb` | The snakes of Medusa's Snake Nest and Loki's Jormungand's Little Brother | 16 x 20 x 16 | Feet at 0 |
| `turret.glb` | Hephaestus' automatons. A part named `Head` turns to face foes. | 16 x 22 x 22 | Feet at 0 |
| `web.glb` | Arachne's Web, flat on the ground | 42 x 2 x 42 | Feet at 0 |
| `blade.glb` | Chang'e's moon blades while they lie on the ground | 18 x 2 x 10 | Centre at 0 |

## Thrown things (3D models)

They point **north** (the way they fly) with their centre at 0. Make them bright and simple: players dodge by shape and colour.

| File | Thrown by | Size (wide x tall x long, units) |
|---|---|---|
| `shot_adder.glb` | Loki, Jormungand's Little Brother | 5 x 3 x 21 |
| `shot_arrow.glb` | Hou Yi, Bow Limb; Atalanta, Hunting Bow and Split Arrow | 4 x 4 x 20 |
| `shot_avalanche.glb` | Khione, Avalanche | 33 x 25 x 45 |
| `shot_ball.glb` | Barbatos, Hunting Gun and Both Barrels | 3 x 3 x 20 |
| `shot_bat.glb` | Camazotz, Little Cousins | 25 x 6 x 9 |
| `shot_blindfold.glb` | Itztlacoliuhqui, See As I See | 34 x 3 x 17 |
| `shot_boar.glb` | Eitri, Gullinbursti | 22 x 39 x 58 |
| `shot_bolt.glb` | Zeus, Thunderbolt and The Master Bolt | 4 x 3 x 16 |
| `shot_brand.glb` | Hecate, Twin Torches and Three-Formed | 7 x 7 x 17 |
| `shot_breeze.glb` | Zephyrus, Breeze | 13 x 4 x 16 |
| `shot_brightdisc.glb` | Asushunamir, Bright Face | 20 x 4 x 24 |
| `shot_brine.glb` | Tiamat, Salt Water | 11 x 12 x 22 |
| `shot_brokenspear.glb` | Caeneus, Broken Point | 5 x 3 x 26 |
| `shot_bull.glb` | Ishtar, The Bull of Heaven | 54 x 60 x 95 |
| `shot_bullleg.glb` | Enkidu, The Bull's Leg | 11 x 9 x 32 |
| `shot_bulltail.glb` | Enkidu, By the Tail | 15 x 4 x 23 |
| `shot_butterfly.glb` | Xochipilli, Butterflies | 16 x 4 x 10 |
| `shot_cacao.glb` | Ek Chuah, Beans, Counted | 4 x 4 x 6 |
| `shot_cake.glb` | Tu'er Shen, Mooncake | 9 x 4 x 9 |
| `shot_cat.glb` | Freya, Cat Chariot | 7 x 19 x 22 |
| `shot_chain.glb` | Hades, Chains of Tartarus | 18 x 15 x 20 |
| `shot_chisel.glb` | Hun Batz, Obsidian Chisels and Fast Handwriting | 1 x 1 x 10 |
| `shot_coffin.glb` | Set, Coffin, Made to Measure | 12 x 8 x 30 |
| `shot_coin.glb` | Charon, Obol | 6 x 2 x 6 |
| `shot_courtrose.glb` | Guinevere, Rose of the Court | 9 x 5 x 18 |
| `shot_cursebowl.glb` | Asushunamir, The Queen's Curse | 13 x 14 x 21 |
| `shot_dawnball.glb` | Khepri, Morning Light | 17 x 8 x 16 |
| `shot_deed.glb` | Mephisto, Sign Here and Small Print | 13 x 2 x 18 |
| `shot_discus.glb` | Hyacinthus, Discus | 10 x 3 x 10 |
| `shot_doe.glb` | Itzpapalotl, Follow the Deer | 24 x 34 x 35 |
| `shot_dolphin.glb` | Dionysus, Overboard | 14 x 14 x 31 |
| `shot_dovepair.glb` | Hermaphroditus, Mother's Doves | 23 x 4 x 20 |
| `shot_dreamer.glb` | Caer, Seen in a Dream | 19 x 8 x 23 |
| `shot_drum.glb` | Raijin, The Great Drum | 26 x 26 x 13 |
| `shot_duck.glb` | Sequana, Ducklings and Flotilla | 15 x 10 x 20 |
| `shot_dumpling.glb` | Baba Yaga, Eat Something | 12 x 7 x 6 |
| `shot_dust.glb` | Zurvan, Old Age | 15 x 9 x 24 |
| `shot_eagle.glb` | Zeus, Eagle of Zeus | 43 x 8 x 28 |
| `shot_egg.glb` | Geb, The Egg the Sun Came From | 8 x 8 x 9 |
| `shot_ember.glb` | Hephaestus, Hot Rivets and Bronze Automaton and Bigger Automaton | 5 x 5 x 11 |
| `shot_falcon.glb` | Horus, Hundred Falcons | 24 x 5 x 22 |
| `shot_feather.glb` | Freya, Falcon Feather and Rain of Feathers | 4 x 1 x 14 |
| `shot_firearrow.glb` | Hou Yi, Sunshot | 7 x 7 x 31 |
| `shot_fishnet.glb` | Lakapati, Casting Net | 25 x 7 x 24 |
| `shot_flintknife.glb` | Camazotz, Sacrificial Flints | 5 x 3 x 21 |
| `shot_flood.glb` | Uriel, A Word to Noah | 29 x 22 x 17 |
| `shot_gaebolg.glb` | Cú Chulainn, The Gáe Bolg | 15 x 8 x 51 |
| `shot_ghosthound.glb` | Hecate, Hounds at Heel and The Whole Pack | 9 x 38 x 56 |
| `shot_glassknife.glb` | Itzpapalotl, Loose Knives | 4 x 2 x 18 |
| `shot_glyph.glb` | Thoth, Binding Word | 14 x 3 x 14 |
| `shot_goldring.glb` | Fafnir, Give It Back | 17 x 4 x 17 |
| `shot_goose.glb` | Geb, The Great Cackler | 40 x 29 x 35 |
| `shot_graillight.glb` | Galahad, Grail Light | 12 x 7 x 21 |
| `shot_greenaxe.glb` | Gawain, Thrown Axe | 21 x 4 x 29 |
| `shot_hammer.glb` | Thor, Thrown Hammer | 15 x 9 x 25 |
| `shot_harpoon.glb` | Skadi, Harpoon Arrow | 9 x 2 x 46 |
| `shot_heavenbull.glb` | Enkidu, Bull of Heaven | 38 x 35 x 107 |
| `shot_heavyarrow.glb` | Atalanta, Boar-Piercer | 11 x 11 x 41 |
| `shot_hound.glb` | Hades, Loose Cerberus | 40 x 46 x 62 |
| `shot_huntlion.glb` | Antinous, The Emperor's Lion | 17 x 21 x 56 |
| `shot_huntspear.glb` | Antinous, Hunting Spear | 10 x 2 x 45 |
| `shot_icearrow.glb` | Skadi, Mountain Bow and Winter Quarry | 5 x 5 x 24 |
| `shot_imp.glb` | Lilith, A Hundred Children a Day | 22 x 16 x 14 |
| `shot_ink.glb` | Thoth, Ink Bolt | 7 x 5 x 18 |
| `shot_javelin.glb` | Patroclus, Javelin and Volley of Two | 8 x 3 x 53 |
| `shot_king.glb` | Sun Wukong, A Handful of Hairs | 12 x 24 x 11 |
| `shot_knife.glb` | Loki, Thrown Knives | 3 x 1 x 10 |
| `shot_lance.glb` | Lancelot, Broken Lance and Three Lances Shattered | 7 x 7 x 37 |
| `shot_lilyarm.glb` | Hermaphroditus, Don't Let Go | 14 x 5 x 26 |
| `shot_lion.glb` | Ishtar, Her Lion | 20 x 32 x 54 |
| `shot_lullaby.glb` | Thelxi, Lullaby | 12 x 18 x 5 |
| `shot_magpie.glb` | Calliope, Magpies | 37 x 11 x 37 |
| `shot_mantle.glb` | Morgan le Fay, The Burning Mantle | 26 x 6 x 28 |
| `shot_mau.glb` | Bastet, Festival at Bubastis | 5 x 9 x 29 |
| `shot_moment.glb` | Zurvan, Moment | 14 x 2 x 14 |
| `shot_moon.glb` | Chang'e, Moon Blade and Two Crescents and Call Them Home and Osmanthus Storm and Thousand-Mile Moon | 13 x 3 x 10 |
| `shot_morningstar.glb` | Quetzalcoatl, Lord of the Dawn | 27 x 6 x 46 |
| `shot_mushussu.glb` | Tiamat, Eleven Monsters | 11 x 42 x 55 |
| `shot_name.glb` | Dullahan, He Says Your Name | 16 x 2 x 27 |
| `shot_necklace.glb` | Freya, Brisingamen | 16 x 4 x 21 |
| `shot_nectar.glb` | Ganymede, Nectar | 8 x 6 x 20 |
| `shot_needle.glb` | Tu'er Shen, Needle and Thread | 4 x 1 x 28 |
| `shot_nightowl.glb` | Lilith, Screech Owl | 37 x 15 x 29 |
| `shot_nightwind.glb` | Lilith, Night Wind | 24 x 13 x 18 |
| `shot_note.glb` | Thelxi, Lyre | 7 x 10 x 3 |
| `shot_oath.glb` | Mordred, Broken Oath | 17 x 4 x 25 |
| `shot_omenbird.glb` | Tiresias, Reading the Birds | 26 x 3 x 18 |
| `shot_orb.glb` | Pythia, Omen | 10 x 9 x 15 |
| `shot_owl.glb` | Ah Puch, Owl Messenger and Parliament of Owls | 20 x 7 x 12 |
| `shot_palm.glb` | Uriel, Open Hand | 19 x 5 x 36 |
| `shot_petal.glb` | Xochipilli, Petal Fan | 5 x 3 x 10 |
| `shot_pinetrunk.glb` | Caeneus, Pine Trunk | 40 x 7 x 22 |
| `shot_plume.glb` | Quetzalcoatl, Green Plumes | 6 x 2 x 19 |
| `shot_pointer.glb` | Barbatos, Loose the Dogs | 10 x 19 x 38 |
| `shot_poodle.glb` | Mephisto, The Heart of the Poodle | 16 x 33 x 40 |
| `shot_quill.glb` | Mephisto, Sharp Quill | 6 x 1 x 21 |
| `shot_rabbit.glb` | Chang'e, Jade Rabbit | 7 x 16 x 14 |
| `shot_raven.glb` | Morgan le Fay, Raven and Unkindness | 27 x 4 x 21 |
| `shot_ray.glb` | Ra, Sunray | 3 x 3 x 21 |
| `shot_redlotus.glb` | Antinous, Red Lotus | 16 x 16 x 20 |
| `shot_redwyrm.glb` | Merlin, The Red and the White | 66 x 15 x 82 |
| `shot_ricegrain.glb` | Lakapati, First Grain | 3 x 2 x 12 |
| `shot_rider_night.glb` | Baba Yaga, The Black Rider | 14 x 48 x 51 |
| `shot_rider_sun.glb` | Baba Yaga, Day, Sun and Night | 14 x 48 x 51 |
| `shot_ring.glb` | Eitri, Draupnir | 16 x 3 x 16 |
| `shot_ropes.glb` | Morana, Straw Rope | 7 x 3 x 27 |
| `shot_rot.glb` | Ah Puch, Rot | 8 x 6 x 15 |
| `shot_sash.glb` | Ne Zha, Red Sash | 11 x 5 x 38 |
| `shot_scarab.glb` | Khepri, Swarm | 17 x 9 x 20 |
| `shot_scroll.glb` | Calliope, Sing, Goddess | 14 x 3 x 16 |
| `shot_scythes.glb` | Cú Chulainn, Scythed Chariot and The Breach of Murthemne | 53 x 22 x 61 |
| `shot_seawall.glb` | Tiamat, Before the Sky Had a Name | 31 x 22 x 16 |
| `shot_serpent.glb` | Quetzalcoatl, The Serpent Flies | 29 x 16 x 100 |
| `shot_ships.glb` | Calliope, Catalogue of Ships | 53 x 22 x 41 |
| `shot_sickle.glb` | Morana, Sickle | 15 x 2 x 21 |
| `shot_silver.glb` | Caer, Silver Chain | 6 x 2 x 14 |
| `shot_skull.glb` | Baba Yaga, Skull Lantern | 11 x 11 x 22 |
| `shot_sliotar.glb` | Cú Chulainn, Hurl and Through the Hound | 10 x 8 x 23 |
| `shot_snowball.glb` | Khione, Snowball | 8 x 8 x 8 |
| `shot_songwave.glb` | Thelxi, Shipwreck | 27 x 19 x 15 |
| `shot_spear.glb` | Achilles, Pelian Spear and A Hail of Spears | 4 x 3 x 47 |
| `shot_spider.glb` | Arachne, Daughters | 21 x 12 x 19 |
| `shot_star8.glb` | Ishtar, Morning Star and Eight Points | 16 x 5 x 16 |
| `shot_sting.glb` | Tiamat, Scorpion Man | 3 x 2 x 17 |
| `shot_stoneling.glb` | Asag, Sons of the Mountain | 27 x 26 x 15 |
| `shot_sun.glb` | Hyacinthus, Apollo's Throw and Sunlit Discus | 15 x 4 x 15 |
| `shot_sunarrow.glb` | Itztlacoliuhqui, The Arrow, Returned | 7 x 5 x 34 |
| `shot_sunball.glb` | Khepri, Roll the Sun | 32 x 22 x 32 |
| `shot_swanpair.glb` | Caer, Linked Two by Two | 73 x 8 x 37 |
| `shot_swordlight.glb` | Arthur, Light of Thirty Torches and Excalibur Drawn | 32 x 7 x 19 |
| `shot_syllable.glb` | Calliope, Dactyl | 7 x 2 x 12 |
| `shot_tablet.glb` | Geshtinanna, Your Name Is on the List | 14 x 5 x 18 |
| `shot_thorn.glb` | Persephone, Thorns | 2 x 2 x 8 |
| `shot_thread.glb` | Tu'er Shen, Red Thread and Thousand Li Thread | 7 x 3 x 40 |
| `shot_tomoe.glb` | Raijin, Thrown Thunder | 25 x 3 x 23 |
| `shot_troupe.glb` | Hun Batz, The Troupe | 14 x 25 x 15 |
| `shot_turneddisc.glb` | Zephyrus, Turn the Discus | 21 x 4 x 29 |
| `shot_twindrop.glb` | Hermaphroditus, Salmacis' Spring | 7 x 7 x 12 |
| `shot_twins.glb` | Zurvan, The Twins | 19 x 7 x 18 |
| `shot_twinsnake.glb` | Tiresias, Two Snakes | 9 x 4 x 29 |
| `shot_universering.glb` | Ne Zha, Universe Ring | 17 x 3 x 30 |
| `shot_valkyrie.glb` | Freya, Ride of the Valkyries | 28 x 10 x 54 |
| `shot_venom.glb` | Medusa, Venom Fangs and Snake Nest | 3 x 3 x 7 |
| `shot_viper.glb` | Tiamat, Venom for Blood | 9 x 6 x 44 |
| `shot_water.glb` | Poseidon, Undertow | 5 x 5 x 20 |
| `shot_waterlamp.glb` | Antinous, Lamps on the Water | 12 x 10 x 12 |
| `shot_wave.glb` | Poseidon, The Great Wave | 27 x 14 x 14 |
| `shot_web.glb` | Arachne, Spun Bolt | 13 x 3 x 24 |
| `shot_wedge.glb` | Geshtinanna, Wedge | 7 x 3 x 15 |
| `shot_windcoil.glb` | Zephyrus, Lean on It | 25 x 12 x 17 |
| `shot_windhorse.glb` | Zephyrus, Father of Horses | 18 x 26 x 64 |
| `shot_wingedsun.glb` | Horus, Winged Sun | 38 x 3 x 19 |
| `shot_wisp.glb` | Merlin, Will-o'-the-Wisp | 11 x 6 x 19 |
| `shot_wolf.glb` | Loki, The Wolf Gets Out | 17 x 47 x 72 |
| `shot_xiuhcoatl.glb` | Xiuhtecuhtli, Turquoise Serpent | 14 x 16 x 55 |
| `shot_zeuseagle.glb` | Ganymede, Zeus's Eagle | 44 x 6 x 30 |

## Ability icons

`art/icons/<champion>_<ability>.png`, for example `wukong_m2.png`. **132x132** pixels, square, transparent background (smaller works too, but gets soft). White or very pale works best, because the game greys the icon while the ability recharges. Colour works too.

| Champion | `m1` | `m2` | `space` | `q` | `e` | `r` | `ex1` | `ex2` | `f` |
|---|---|---|---|---|---|---|---|---|---|
| Raijin (`raijin_`) | Drumbeat | Charged Skin | Ride the Storm | Thrown Thunder | Downbeat | Rolling Thunder | The Great Drum | Eye of the Storm | Eight Drums |
| Xochipilli (`xochipilli_`) | Heart Staff | Encore | Pirouette | Petal Fan | Heady Bloom | Song of the Feast | Butterflies | Grand Entrance | The Flower War |
| Sun Wukong (`wukong_`) | Golden-Banded Staff | Born of Stone | Cloud Somersault | Longer! | Seventy-Two Changes | Whirling Staff | Pillar of the Sea | 108,000 Li | A Handful of Hairs |
| Hades (`hades_`) | Bident | Chains of Tartarus | Break the Ground | Wall of Shades | Grasping Dead | Tithe of Souls | Tartarus Opens | Raise Hell | Loose Cerberus |
| Poseidon (`poseidon_`) | Trident | Tidal Wall | Breaker | Undertow | Riptide | Whirlpool | The Great Wave | High Tide | Earthshaker |
| Achilles (`achilles_`) | Spear Thrust | Bronze Shield | Swift-Footed | Pelian Spear | Shield Bash | Rage of Achilles | A Hail of Spears | Over the Wall | Dipped in the Styx |
| Patroclus (`patroclus_`) | Borrowed Spear | His Shield | Break the Line | Javelin | Shield Rim | Tend the Wounded | Volley of Two | Sixteenth Book | In His Armour |
| Polyphemus (`polyphemus_`) | Tree-Trunk Club | Eat a Sheep | Stomp | Boulder | Ram's Charge | Cave-In | Rockslide | The Whole Flock | Nobody's Fury |
| Camazotz (`camazotz_`) | Claws | Hang in the Dark | Take Wing | Sacrificial Flints | Echo Shriek | Blood Drink | Little Cousins | Death from Above | House of Bats |
| Hou Yi (`hou_yi_`) | Bow Limb | Cross the Sky | Grand Leap | Sunshot | Tenth Sun | Nine Suns Down | Archer's Mercy | The Quickness | The Day of Ten Suns |
| Ne Zha (`ne_zha_`) | Fire-Tipped Spear | Lotus Body | Wind Fire Wheels | Universe Ring | Red Sash | Three Heads, Six Arms | Golden Brick | Full Tilt | Nine Dragons' Fire |
| Set (`set_`) | Was-Sceptre | No Remorse | Red Wind | Khamsin | Coffin, Made to Measure | Sandstorm | Storm over the Dunes | Ambush at the Feast | Fourteen Pieces |
| Horus (`horus_`) | Royal Spear | Under My Wings | Falcon Dive | Winged Sun | Falcon Grip | Eye of Horus | Hundred Falcons | Two Lands | Sun and Moon |
| Loki (`loki_`) | Two Knives | Fair Copy | Not Here | Thrown Knives | Cut Her Hair | Hidden in Plain Sight | Jormungand's Little Brother | Somewhere Else | The Wolf Gets Out |
| Thor (`thor_`) | Mjolnir | Belt of Strength | Goat Chariot | Thrown Hammer | Hammer Down | Call Lightning | Hrungnir's Whetstone | Bifrost | The Whole Storm |
| Heimdall (`heimdall_`) | Man-Head | Watchman's Ward | Gold-Top | Horn Blast | Hears the Grass Grow | Rainbow Bridge | Louder | Sealskin | Gjallarhorn |
| Eitri (`eitri_`) | The Maker's Hammer | Unfinished Armour | Head First | Brokkr's Bellows | Slag Pillar | Draupnir | White Heat | Masterwork | Gullinbursti |
| Uriel (`uriel_`) | Flaming Sword | Cherub's Guard | Down from Heaven | Open Hand | Key to the Abyss | The Courses of the Lights | A Word to Noah | Prince of Thunder | It Turned Every Way |
| Itztlacoliuhqui (`itztlacoliuhqui_`) | Curved Obsidian | Turned to Stone | Cold Snap | Straw Broom | See As I See | Plant-Killer | The Arrow, Returned | Clean Sweep | Everything Lies Fallow |
| Asag (`asag_`) | Boulder Fists | Hide of Stone | Landslide | Head Fever | Sons of the Mountain | The Rivers Boil | Close Ranks | Rockfall | The Army of Stones |
| Geb (`geb_`) | Field Mattock | Barley on His Back | Go to Ground | The Great Cackler | He Laughs | In the Ribs | The Egg the Sun Came From | High Country | Nut Above, Geb Below |
| Fafnir (`fafnir_`) | Claw, Claw, Bite | Helm of Terror | Uncoil | Venom Breath | Mine | Give It Back | Tail | Only the Belly | A River of Venom |
| Xiuhtecuhtli (`xiuhtecuhtli_`) | Fire Drill | Turquoise Mask | Walk on Coals | Turquoise Serpent | Three Hearthstones | First Into the Fire | Four Roads and the Middle | Share the Fire | The Binding of the Years |
| Dullahan (`dullahan_`) | Spine Whip | No Gate Holds | Black Horse | Hold Up the Head | Basin of Blood | He Says Your Name | The Silent Coach | Does Not Stop | The Dead Ride With Him |
| Itzpapalotl (`itzpapalotl_`) | Jaguar Claws | The Cloak Nobody Sees | Flutter | Loose Knives | Follow the Deer | Rain of Glass | Moth, Flame | Tamoanchan | Wings Open, Wings Close |
| Lilith (`lilith_`) | Talons | I Will Not | Said the Name and Flew | Screech Owl | Night Wind | Three Angels | A Hundred Children a Day | The Same Clay | Night Has No Door |
| Ek Chuah (`ek_chuah_`) | Road Spear | Drinking Chocolate | Knows a Short Cut | Final Offer | Beans, Counted | Set Down the Pack | Three Stones and Copal | Market Day | The Price Goes Up |
| Hyacinthus (`hyacinthus_`) | Discus | Apollo's Throw | West Wind | Jealous Gust | Buried Bulb | Bed of Hyacinths | Sunlit Discus | Tailwind | Solar Noon |
| Thoth (`thoth_`) | Ink Bolt | Moon Disc | Turn the Page | Hieroglyph | Binding Word | Spilled Ink | A Full Sentence | Five Stolen Days | It Is Written |
| Zeus (`zeus_`) | Thunderbolt | Chain Lightning | Storm Step | Thunderclap | Eagle of Zeus | Thundercloud | The Master Bolt | Guise of the Swan | Wrath of Olympus |
| Atalanta (`atalanta_`) | Hunting Bow | Wrestler's Throw | Fleet of Foot | Split Arrow | Golden Apple | The Footrace | Boar-Piercer | Bear's Daughter | The Great Hunt |
| Medusa (`medusa_`) | Venom Fangs | Don't Look | Slither | Stony Gaze | Snake Nest | Spilled Venom | Hard Stare | Shed Skin | Petrify |
| Hun Batz (`hun_batz_`) | Obsidian Chisels | Mocking Dance | Vine Swing | Howl | Ink Pot | Fast Handwriting | Heard for Miles | Through the Canopy | The Troupe |
| Chang'e (`chang_e_`) | Moon Blade | Moonlit Veil | Weightless | Two Crescents | Call Them Home | Pool of Moonlight | Osmanthus Storm | Jade Rabbit | Thousand-Mile Moon |
| Hephaestus (`hephaestus_`) | Hot Rivets | Golden Handmaid | Steam Vent | Slag | Bronze Automaton | Forge Floor | Bigger Automaton | The Net | Etna |
| Ra (`ra_`) | Sunray | Eye of Ra | Solar Barque | Too Bright | Heatstroke | Hour of Noon | Second Look | Ankh | The Twelve Hours |
| Freya (`freya_`) | Falcon Feather | She Said No | Falcon Cloak | Brisingamen | Cat Chariot | Seidr | Rain of Feathers | Tears of Gold | Ride of the Valkyries |
| Mephisto (`mephisto_`) | Sharp Quill | The Borrowed Cloak | The Way He Came In | Sign Here | Auerbach's Cellar | The Heart of the Poodle | Small Print | A Fair Exchange | Walpurgis Night |
| Skadi (`skadi_`) | Mountain Bow | Harpoon Arrow | Telemark | Judged by the Feet | The Snake She Hung | My Father's Eyes | Winter Quarry | Downhill | Thrymheim |
| Ishtar (`ishtar_`) | Morning Star | Her Lion | Through the Gate | Come, Be My Lover | I Will Smash the Door | Dress of Stars | Eight Points | Leave a Jewel at the Gate | The Bull of Heaven |
| Tiamat (`tiamat_`) | Salt Water | Venom for Blood | Dive | The Noise You Make | Scorpion Man | Furious Serpent | Before the Sky Had a Name | Tablet of Destinies | Eleven Monsters |
| Barbatos (`barbatos_`) | Hunting Gun | Loose the Dogs | Into Cover | What the Birds Say | Spring Trap | Start the Stag | Both Barrels | Friends Again | Four Kings, Four Trumpets |
| Zurvan (`zurvan_`) | Moment | Stop | That Did Not Happen | The Twins | A Long Afternoon | Old Age | It Already Happened | Take Your Time | Twelve Thousand Years |
| Persephone (`persephone_`) | Thorns | In Bloom | Pomegranate Seed | Veil of Petals | Grasping Roots | Ring of Flowers | Full Bloom | Winter's Grip | Return of Spring |
| Ah Puch (`ah_puch_`) | Rot | Owl Messenger | Dance of Bones | Bell Toll | Harvest | Grave Pit | Parliament of Owls | Death Knell | House of Xibalba |
| Tu'er Shen (`tuer_shen_`) | Needle and Thread | Mooncake | Moon Hop | Two Hearts | Red Thread | Pound the Elixir | Thousand Li Thread | Meet Me Halfway | Fated |
| Pythia (`pythia_`) | Omen | Good Omen | Foresight | Ward | Bad Omen | Delphic Vapours | Already Foretold | Coils of Python | Prophecy |
| Thelxi (`siren_`) | Lyre | Soothing Verse | On the Tide | Harmony | Lullaby | Crescendo | Shipwreck | Sea Mist | Siren Song |
| Khepri (`khepri_`) | Morning Light | New Day | Wing Cases | Hard Shell | Roll the Sun | Daybreak | Swarm | Born Again Every Morning | Sunrise |
| Arachne (`arachne_`) | Spun Bolt | Mend and Make Do | Silk Line | Cocoon | Web | The Loom | Daughters | Pull the Thread | The Tapestry |
| Charon (`charon_`) | Obol | Paid in Full | All Aboard | Lantern Light | Oar | The Styx Rises | Next Stop | Grey Fog | Last Crossing |
| Quetzalcoatl (`quetzalcoatl_`) | Green Plumes | Blood on Old Bones | Coil of Air | Lifted by the Wind | Breath of Ehecatl | Pillar of Wind | Lord of the Dawn | The First Maize | The Serpent Flies |
| Hecate (`hecate_`) | Twin Torches | Light the Way | Another Road | Keeper of Keys | Hounds at Heel | Where Three Roads Meet | Supper at the Crossroads | The Whole Pack | Three-Formed |
| Khione (`khione_`) | Snowball | Soft Snow | Father's Breath | Blanket | Thin Ice | Snowdrift | Avalanche | On Ice | First Snow |
| Baba Yaga (`baba_yaga_`) | Skull Lantern | Eat Something | Mortar and Pestle | The Comb | The Black Rider | The Towel | Day, Sun and Night | Ball of Thread | Turn Your Back to the Forest |
| Sequana (`sequana_`) | Ducklings | Spring Water | The Duck Boat | Ex-Voto | Upper Seine | Head of the River | Flotilla | Take the Waters | The Seine in Flood |
| Morana (`morana_`) | Sickle | Green Shoot | Burn the Doll | Wreath | Straw Rope | After Winter, Spring | Into the River | Old Wood, New Leaf | She Comes Back |
| Calliope (`calliope_`) | Dactyl | Sing, Goddess | Meanwhile, on Ithaca | Catalogue of Ships | Magpies | A Hero's Epithet | Rosy-Fingered Dawn | Half Each | The Epic |
| Caer (`caer_ibormeith_`) | Silver Chain | Swan Song | The Other Year | Down | The Lake at Samhain | Linked Two by Two | A Swan Can Break Your Arm | Seen in a Dream | Three Days and Three Nights |
| Geshtinanna (`geshtinanna_`) | Wedge | Young Wine | In His Place | Read the Dream | Trellis | Your Name Is on the List | The Fold | The Good Jar | Struck From the Tablet |
| Arthur (`arthur_`) | Excalibur | The Better Half | Ride Out | Light of Thirty Torches | The Sword in the Stone | The Round Table | Excalibur Drawn | With Me | Once and Future |
| Galahad (`galahad_`) | Sword from the River | The Red Cross Shield | White Horse | Grail Light | The Siege Perilous | The Grail | No Sword May Touch Him | The Ship of Solomon | Carried to Heaven |
| Lancelot (`lancelot_`) | Tournament Lance | Never Unhorsed | Joust | Broken Lance | Knight of the Cart | In Disguise | Three Lances Shattered | Out of the Lake | The Whole Field Unhorsed |
| Mordred (`mordred_`) | Clarent | Up the Spear | Usurper | Treason | Broken Oath | Seize the Crown | The Second Betrayal | No Heir but Me | Camlann |
| Gawain (`gawain_`) | The Green Axe | The Blow You Owe | Gringolet | Thrown Axe | The Green Chapel | The Green Girdle | The Beheading Game | Strong Till Noon | Three Strokes |
| Bastet (`bastet_`) | Claws Out | Lands on Her Feet | Pounce | Slayer of Apep | Sistrum | Eyes in the Dark | Under the Persea Tree | Curiosity | Festival at Bubastis |
| Merlin (`merlin_`) | Will-o'-the-Wisp | The Giants' Dance | Shape of a Hawk | The Falling Star | Hawthorn Prison | Shape of a Stag | The Bearded Star | Cloak of Mist | The Red and the White |
| Morgan le Fay (`morgan_`) | Raven | The Stolen Scabbard | Into the Mist | The Burning Mantle | Glamour | Unkindness | A Gift for the King | The Barge to Avalon | The Valley of No Return |
| Guinevere (`guinevere_`) | Rose of the Court | The Queen's Favour | A-Maying | Out of My Hall | Champion of the Queen | Banner of Camelot | The Feast of Pentecost | Trial by Combat | Camelot |
| Lakapati (`lakapati_`) | First Grain | Feed This Child | Monsoon | Casting Net | Knee-Deep | Harvest Home | Man and Woman Together | Rain on the Fields | Ten Thousand Terraces |
| Cú Chulainn (`cu_chulainn_`) | Spear Feats | The Rim Feat | Salmon Leap | Hurl | Hold the Ford | The Grey of Macha | Through the Hound | Leap over the Bridge | Ríastrad |
| Dionysus (`dionysus_`) | Thyrsus | The Ropes Fall Off | Leopard | Strong Wine | Ivy | Euoi! | Overboard | The Mountain Women | Bacchanal |
| Caeneus (`caeneus_`) | Lapith Spear | The Blade Breaks | Into the Herd | Broken Point | Wedding Brawl | Unhurt | Pine Trunk | The Sea's Gift | Hammered into the Earth |
| Tiresias (`tiresias_`) | Reading the Birds | I Saw This | The Path He Knows | Two Snakes | Seven Years | Don't Ask Me | Strike the Snakes | Blood for the Dead | The Blind Man Sees |
| Hermaphroditus (`hermaphroditus_`) | Salmacis' Spring | Under the Surface | Father's Sandals | Don't Let Go | The Pool of Salmacis | Mother's Doves | Embrace | Fountain at Halicarnassus | One Body |
| Antinous (`antinous_`) | Red Lotus | The River Keeps Him | Swim | Hunting Spear | The New Star | Lamps on the Water | The Emperor's Lion | God by Decree | Antinoöpolis |
| Ganymede (`ganymede_`) | Nectar | Full Cup | Eagle's Grip | Zeus's Eagle | Spilled Nectar | A Round for Everyone | Carried Off | Ambrosia | The Water Carrier |
| Zephyrus (`zephyrus_`) | Breeze | Turn of the Wind | Lifted | Lean on It | First of Spring | Father of Horses | Turn the Discus | Carry Them Off | Every Flower at Once |
| Gilgamesh (`gilgamesh_`) | Axe and Dagger | Two Thirds a God | Over the Pass | Cut the Cedar | Humbaba's Face | Seven Nights Awake | Bull's Horn | The Plant from the Sea | The Walls of Uruk |
| Enkidu (`enkidu_`) | Bare Hands | Clay Skin | With the Gazelles | By the Tail | Wrestle in the Doorway | The Bull's Leg | Fill In the Pits | The Whole Herd | Bull of Heaven |
| Asushunamir (`asushunamir_`) | Bright Face | Water of Life | Past the Porter | Song and Drum | She Forgot Herself | The Great Oath | The Queen's Curse | Sixty Times Sprinkled | Seven Gates |
| Cú Chulainn (`riastrad_`) | Rend | Skin Turned Inside Out | Monstrous Leap | Scythed Chariot | Shout of a Hundred Warriors | Three Vats of Water | The Breach of Murthemne | The Hero's Light | The Gáe Bolg |

![The current icons](docs/art_icons.png)

## Portraits

`art/portraits/<champion>.png`, with the same names as the models. Square, **160x160**, transparent background.

**You may not need these.** The game photographs each model by itself, so a new model gets a new portrait.

![The current portraits](docs/art_portraits.png)

## Floors and walls

`art/surfaces/<name>.png`. Painted, 1024x1024, no transparency, and they must repeat without a seam. The game lays them out by position, so nothing needs unwrapping. A ground covers 8 x 8 metres, a wall surface 4 x 4. The Temple Keeper tiles were replaced in v0.32.0 by this set, made by Claude to be shared by your games.

| Arena | Ground | Middle | Start | Walls | Band on the walls | Around it |
|---|---|---|---|---|---|---|
| Steps of Olympus | `ground_marble` | `emblem_olympus` | `marble_floor` | `marble_wall` | `band_greek` | `rock` |
| Ball Court of Xibalba | `ground_temple` | `emblem_xibalba` | `dark_floor` | `dark_wall` | `band_maya` | `earth` |
| Asphodel Ford | `ground_meadow` | `emblem_asphodel` | `flagstone` | `violet_wall` | `band_wave` | `rock` |
| Gardens of Kunlun | `ground_gravel` | `emblem_kunlun` | `planks` | `frost_wall` | `band_cloud` | `rock` |
| Pillars of the Duat | `ground_duat` | `emblem_duat` | `sandstone_floor` | `sandstone_wall` | `band_lotus` | `rock` |
| Roots of Yggdrasil | `ground_snow` | `emblem_yggdrasil` | `flagstone` | `planks` | `band_norse` | `rock` |

Wall tops, trim, columns and stands are `marble_plain`, tinted for each arena, and water is `water_lines`. Each surface may bring two more pictures: `<name>_n.png` (bumps, a normal map) and `<name>_orm.png` (shade in red, roughness in green, metal in blue). If you replace only the colour, the old bumps stay.

**Calm arena colours** in Options makes the ground quieter still, so champions stand out.

## Menus

`art/ui/`

| File | What it is | Size |
|---|---|---|
| `logo.png` | Shown in place of the word "Hubris". That name is only Claude's working title. | Any shape; it is fitted into 420x130. 105x32 at 4 times its size fits well. |
| `arena_<name>.png` | The picture of an arena on the page where you choose one. `tools/cards.sh` takes them all again. | 640x360 |
| `title_bg.png` | Behind the title, in place of the fight between bots. Keep the left third calm, because the buttons sit there. | 480x270 |
| `panel.png` | Panels and popups | 24x24 |
| `button.png` | Every button. If you draw only this one, it is used for all states. | 24x16 |
| `button_hover.png`, `button_pressed.png`, `button_disabled.png` | Mouse over; held down or chosen; not available | 24x16 |

Panels and buttons stretch: the outer **6 pixels stay as drawn**, and the middle fills the rest. Text is light cream, so keep the middles dark.

**Not replaceable yet:** the health bars, the cursor, the crowd, the circles on the ground and particle effects. Tell Claude if you want to draw one of these and it gets a slot.

## Sounds

`art/sounds/<name>.ogg` or `.wav`. Mono, short, and no silence at the start. All are made by code today, and the pack has each one so you can hear what you are replacing. The names say whose they are: `swing_<champion>` and `swing_<champion>_end` (the last blow of a chain), `<champion>_<ability>` with the ability names from the icon table, `ult_<champion>` (the theme heard when an ultimate starts).

- **Heard most, so best to replace first:** `tick`, `heal`, `kill`, `death`, `click`, and the `m1` and `swing` sounds of your favourite champion
- **Impacts, by weapon:** `hit_spear`, `hit_blunt`, `hit_staff`, `hit_blade`, `hit_knife`, `hit_claw`, `hit_zap`, `hit_fire`, `hit_water`, `hit_arrow`, `hit_bite`, `hit_glass`, `hit_petal`, `hit_bone`, `hit_silk`, `hit_note`, `hit_ring`, `hit_light`, `hit_stone`, `hit_ink`. Heavy blows play the same sound deeper
- **The match:** `count` (3, 2, 1), `fight`, `horn` (the arena closes), `altar_good` and `altar_bad` (who took the orb), `win`, `lose`
- **The stands:** `crowd_bed` (a murmur that must end where it begins), `crowd_cheer`, `crowd_gasp`, `crowd_roar`
- **Menus:** `hover`, `click`, `tick`
- **Raijin:** `raijin_m2`, `thunder`, `raijin_space`, `raijin_space_land`, `raijin_q`, `raijin_e`, `raijin_r`, `raijin_ex1`, `raijin_ex2`, `raijin_ex2_land`, `raijin_f`, `swing_raijin`, `swing_raijin_end`, `ult_raijin`
- **Xochipilli:** `xochipilli_m2`, `xochipilli_space`, `xochipilli_q`, `xochipilli_e`, `xochipilli_r`, `xochipilli_ex1`, `xochipilli_ex2`, `xochipilli_ex2_land`, `swing_xochipilli`, `swing_xochipilli_end`, `ult_xochipilli`
- **Sun Wukong:** `wukong_m2`, `wukong_space`, `wukong_space_land`, `wukong_q`, `wukong_e`, `stone`, `wukong_r`, `wukong_ex1`, `wukong_ex2`, `wukong_ex2_land`, `wukong_f`, `swing_wukong`, `swing_wukong_end`, `ult_wukong`
- **Hades:** `hades_m2`, `hades_space`, `hades_space_land`, `hades_q`, `hades_e`, `hades_r`, `hades_ex1`, `hades_ex2`, `hades_ex2_land`, `hades_f`, `swing_hades`, `swing_hades_end`, `ult_hades`
- **Poseidon:** `poseidon_m2`, `poseidon_space`, `poseidon_q`, `poseidon_e`, `poseidon_r`, `poseidon_ex1`, `poseidon_ex2`, `splash`, `poseidon_f`, `swing_poseidon`, `swing_poseidon_end`, `ult_poseidon`
- **Achilles:** `achilles_m2`, `achilles_space`, `achilles_q`, `achilles_e`, `achilles_r`, `achilles_ex1`, `achilles_ex2`, `achilles_ex2_land`, `swing_achilles`, `swing_achilles_end`, `ult_achilles`
- **Patroclus:** `patroclus_m2`, `patroclus_space`, `patroclus_q`, `patroclus_e`, `patroclus_r`, `patroclus_ex1`, `patroclus_ex2`, `patroclus_ex2_land`, `swing_patroclus`, `swing_patroclus_end`, `ult_patroclus`
- **Polyphemus:** `polyphemus_m2`, `polyphemus_space`, `polyphemus_space_land`, `polyphemus_q`, `polyphemus_e`, `polyphemus_r`, `polyphemus_ex1`, `polyphemus_ex2`, `polyphemus_f`, `swing_polyphemus`, `swing_polyphemus_end`, `ult_polyphemus`
- **Camazotz:** `camazotz_m2`, `blink`, `camazotz_space`, `camazotz_q`, `camazotz_e`, `camazotz_r`, `camazotz_ex1`, `camazotz_ex2`, `camazotz_ex2_land`, `swing_camazotz`, `swing_camazotz_end`, `ult_camazotz`
- **Hou Yi:** `hou_yi_m2`, `hou_yi_m2_land`, `hou_yi_space`, `hou_yi_space_land`, `hou_yi_q`, `hou_yi_e`, `hou_yi_r`, `hou_yi_ex1`, `hou_yi_ex2`, `swing_hou_yi`, `swing_hou_yi_end`, `ult_hou_yi`
- **Ne Zha:** `ne_zha_m2`, `flame`, `ne_zha_space`, `ne_zha_q`, `ne_zha_e`, `ne_zha_r`, `ne_zha_ex1`, `ne_zha_ex2`, `swing_ne_zha`, `swing_ne_zha_end`, `ult_ne_zha`
- **Set:** `set_m2`, `set_space`, `set_q`, `set_e`, `set_r`, `set_ex1`, `set_ex2`, `set_ex2_land`, `set_f`, `swing_set`, `swing_set_end`, `ult_set`
- **Horus:** `horus_m2`, `horus_space`, `horus_space_land`, `horus_q`, `horus_e`, `horus_r`, `horus_ex1`, `horus_ex2`, `horus_ex2_land`, `swing_horus`, `swing_horus_end`, `ult_horus`
- **Loki:** `loki_m2`, `loki_space`, `blink`, `loki_q`, `loki_e`, `loki_r`, `loki_ex1`, `loki_ex2`, `loki_f`, `swing_loki`, `swing_loki_end`, `ult_loki`
- **Thor:** `thor_m2`, `thor_space`, `thor_q`, `thor_e`, `thor_r`, `thor_ex1`, `thor_ex2`, `thor_ex2_land`, `swing_thor`, `swing_thor_end`, `ult_thor`
- **Heimdall:** `heimdall_m2`, `heimdall_space`, `heimdall_q`, `heimdall_e`, `heimdall_r`, `heimdall_ex1`, `heimdall_ex2`, `swing_heimdall`, `swing_heimdall_end`, `ult_heimdall`
- **Eitri:** `eitri_m2`, `eitri_space`, `eitri_space_crash`, `eitri_q`, `eitri_e`, `eitri_r`, `eitri_ex1`, `eitri_ex2`, `swing_eitri`, `swing_eitri_end`, `ult_eitri`
- **Uriel:** `uriel_m2`, `flame`, `uriel_space`, `uriel_space_land`, `uriel_q`, `uriel_e`, `uriel_r`, `uriel_ex1`, `uriel_ex2`, `uriel_ex2_land`, `swing_uriel`, `swing_uriel_end`, `ult_uriel`
- **Itztlacoliuhqui:** `itztlacoliuhqui_m2`, `itztlacoliuhqui_space`, `itztlacoliuhqui_q`, `itztlacoliuhqui_e`, `itztlacoliuhqui_r`, `itztlacoliuhqui_ex1`, `itztlacoliuhqui_ex2`, `swing_itztlacoliuhqui`, `swing_itztlacoliuhqui_end`, `ult_itztlacoliuhqui`
- **Asag:** `asag_m2`, `asag_space`, `asag_q`, `asag_e`, `asag_r`, `asag_ex1`, `asag_ex2`, `swing_asag`, `swing_asag_end`, `ult_asag`
- **Geb:** `geb_m2`, `geb_space`, `geb_space_land`, `geb_q`, `geb_e`, `geb_r`, `geb_ex1`, `geb_ex2`, `swing_geb`, `swing_geb_end`, `ult_geb`
- **Fafnir:** `fafnir_m2`, `fafnir_space`, `fafnir_q`, `fafnir_e`, `fafnir_r`, `fafnir_ex1`, `fafnir_ex2`, `swing_fafnir`, `swing_fafnir_end`, `ult_fafnir`
- **Xiuhtecuhtli:** `xiuhtecuhtli_m2`, `flame`, `xiuhtecuhtli_space`, `xiuhtecuhtli_q`, `xiuhtecuhtli_e`, `xiuhtecuhtli_r`, `xiuhtecuhtli_ex1`, `xiuhtecuhtli_ex2`, `swing_xiuhtecuhtli`, `swing_xiuhtecuhtli_end`, `ult_xiuhtecuhtli`
- **Dullahan:** `dullahan_m2`, `dullahan_space`, `dullahan_q`, `dullahan_e`, `dullahan_r`, `dullahan_ex1`, `dullahan_ex2`, `swing_dullahan`, `swing_dullahan_end`, `ult_dullahan`
- **Itzpapalotl:** `itzpapalotl_m2`, `itzpapalotl_space`, `itzpapalotl_space_land`, `itzpapalotl_q`, `itzpapalotl_e`, `itzpapalotl_r`, `itzpapalotl_ex1`, `itzpapalotl_ex2`, `swing_itzpapalotl`, `swing_itzpapalotl_end`, `ult_itzpapalotl`
- **Lilith:** `lilith_m2`, `lilith_space`, `lilith_space_land`, `lilith_q`, `lilith_e`, `lilith_r`, `lilith_ex1`, `lilith_ex2`, `swing_lilith`, `swing_lilith_end`, `ult_lilith`
- **Ek Chuah:** `ek_chuah_m2`, `ek_chuah_space`, `ek_chuah_q`, `ek_chuah_e`, `ek_chuah_r`, `ek_chuah_ex1`, `ek_chuah_ex2`, `swing_ek_chuah`, `swing_ek_chuah_end`, `ult_ek_chuah`
- **Hyacinthus:** `hyacinthus_m1`, `hyacinthus_m2`, `hyacinthus_space`, `hyacinthus_q`, `hyacinthus_r`, `hyacinthus_ex1`, `hyacinthus_ex2`, `ult_hyacinthus`
- **Thoth:** `thoth_m1`, `thoth_m2`, `thoth_space`, `thoth_q`, `thoth_e`, `thoth_r`, `thoth_ex1`, `thoth_ex2`, `ult_thoth`
- **Zeus:** `zeus_m1`, `zeus_m2`, `zeus_space`, `thunder`, `zeus_q`, `zeus_e`, `zeus_r`, `zeus_ex1`, `zeus_ex2`, `zeus_f`, `ult_zeus`
- **Atalanta:** `atalanta_m1`, `atalanta_m2`, `atalanta_space`, `atalanta_q`, `atalanta_e`, `atalanta_r`, `atalanta_ex1`, `atalanta_ex2`, `atalanta_f`, `ult_atalanta`
- **Medusa:** `medusa_m1`, `medusa_m2`, `medusa_space`, `medusa_q`, `medusa_e`, `medusa_r`, `medusa_ex1`, `medusa_ex2`, `venom`, `ult_medusa`
- **Hun Batz:** `hun_batz_m1`, `hun_batz_m2`, `hun_batz_space`, `hun_batz_q`, `hun_batz_e`, `hun_batz_r`, `hun_batz_ex1`, `hun_batz_ex2`, `hun_batz_f`, `ult_hun_batz`
- **Chang'e:** `chang_e_m1`, `chang_e_m2`, `chang_e_space`, `chang_e_q`, `chang_e_e`, `chang_e_r`, `chang_e_ex1`, `chang_e_ex2`, `chang_e_f`, `ult_chang_e`
- **Hephaestus:** `hephaestus_m1`, `hephaestus_m2`, `hephaestus_space`, `wind`, `hephaestus_q`, `hephaestus_e`, `hephaestus_e_spit`, `hephaestus_r`, `hephaestus_ex1`, `hephaestus_ex1_spit`, `hephaestus_ex2`, `hephaestus_f`, `ult_hephaestus`
- **Ra:** `ra_m1`, `ra_m2`, `ra_space`, `ra_q`, `ra_e`, `ra_r`, `ra_ex1`, `ra_ex2`, `ra_f`, `ult_ra`
- **Freya:** `freya_m1`, `freya_m2`, `freya_space`, `freya_q`, `freya_e`, `freya_r`, `freya_ex1`, `freya_ex2`, `freya_f`, `ult_freya`
- **Mephisto:** `mephisto_m1`, `mephisto_m2`, `mephisto_space`, `mephisto_q`, `mephisto_e`, `mephisto_r`, `mephisto_ex1`, `mephisto_ex2`, `ult_mephisto`
- **Skadi:** `skadi_m1`, `skadi_m2`, `skadi_space`, `skadi_q`, `skadi_e`, `skadi_r`, `skadi_ex1`, `skadi_ex2`, `ult_skadi`
- **Ishtar:** `ishtar_m1`, `ishtar_m2`, `ishtar_space`, `ishtar_q`, `ishtar_e`, `ishtar_r`, `ishtar_ex1`, `ishtar_ex2`, `ult_ishtar`
- **Tiamat:** `tiamat_m1`, `tiamat_m2`, `tiamat_space`, `tiamat_space_land`, `tiamat_q`, `tiamat_e`, `tiamat_e_spit`, `tiamat_r`, `tiamat_ex1`, `tiamat_ex2`, `tiamat_f`, `ult_tiamat`
- **Barbatos:** `barbatos_m1`, `barbatos_m2`, `barbatos_space`, `barbatos_q`, `barbatos_e`, `barbatos_r`, `barbatos_ex1`, `barbatos_ex2`, `ult_barbatos`
- **Zurvan:** `zurvan_m1`, `zurvan_m2`, `zurvan_space`, `zurvan_q`, `zurvan_e`, `zurvan_r`, `zurvan_ex1`, `zurvan_ex2`, `ult_zurvan`
- **Persephone:** `persephone_m1`, `persephone_m2`, `persephone_space`, `persephone_q`, `persephone_e`, `persephone_r`, `persephone_ex1`, `persephone_ex2`, `ult_persephone`
- **Ah Puch:** `ah_puch_m1`, `ah_puch_m2`, `ah_puch_space`, `ah_puch_q`, `ah_puch_e`, `ah_puch_r`, `ah_puch_ex1`, `ah_puch_ex2`, `ult_ah_puch`
- **Tu'er Shen:** `tuer_shen_m1`, `tuer_shen_m2`, `tuer_shen_space`, `tuer_shen_space_land`, `tuer_shen_q`, `tuer_shen_e`, `tuer_shen_r`, `tuer_shen_ex1`, `tuer_shen_ex2`, `ult_tuer_shen`
- **Pythia:** `pythia_m1`, `pythia_m2`, `pythia_space`, `pythia_q`, `pythia_e`, `pythia_r`, `pythia_ex1`, `pythia_ex2`, `ult_pythia`
- **Thelxi:** `siren_m1`, `siren_m2`, `siren_space`, `siren_q`, `siren_e`, `siren_r`, `siren_ex1`, `siren_ex2`, `ult_siren`
- **Khepri:** `khepri_m1`, `khepri_m2`, `khepri_space`, `khepri_q`, `khepri_e`, `khepri_r`, `khepri_ex1`, `khepri_ex2`, `ult_khepri`
- **Arachne:** `arachne_m1`, `arachne_m2`, `arachne_space`, `arachne_q`, `arachne_e`, `arachne_r`, `arachne_ex1`, `arachne_ex2`, `ult_arachne`
- **Charon:** `charon_m1`, `charon_m2`, `charon_space`, `charon_q`, `charon_e`, `charon_r`, `charon_ex1`, `charon_ex2`, `charon_f`, `charon_f_land`, `ult_charon`
- **Quetzalcoatl:** `quetzalcoatl_m1`, `quetzalcoatl_m2`, `quetzalcoatl_space`, `quetzalcoatl_q`, `quetzalcoatl_e`, `quetzalcoatl_r`, `quetzalcoatl_ex1`, `quetzalcoatl_ex2`, `ult_quetzalcoatl`
- **Hecate:** `hecate_m1`, `hecate_m2`, `hecate_space`, `hecate_q`, `hecate_e`, `hecate_r`, `hecate_ex1`, `hecate_ex2`, `hecate_f_spit`, `ult_hecate`
- **Khione:** `khione_m1`, `khione_m2`, `khione_space`, `khione_q`, `khione_e`, `khione_r`, `khione_ex1`, `khione_ex2`, `ult_khione`
- **Baba Yaga:** `baba_yaga_m1`, `baba_yaga_m2`, `baba_yaga_space`, `baba_yaga_space_land`, `baba_yaga_q`, `baba_yaga_e`, `baba_yaga_r`, `baba_yaga_ex1`, `baba_yaga_ex2`, `ult_baba_yaga`
- **Sequana:** `sequana_m1`, `sequana_m2`, `sequana_space`, `sequana_q`, `sequana_e`, `sequana_r`, `sequana_ex1`, `sequana_ex2`, `ult_sequana`
- **Morana:** `morana_m1`, `morana_m2`, `morana_space`, `roots`, `morana_q`, `morana_e`, `morana_r`, `morana_ex1`, `morana_ex2`, `ult_morana`
- **Calliope:** `calliope_m1`, `calliope_m2`, `calliope_space`, `calliope_q`, `calliope_e`, `calliope_r`, `calliope_ex1`, `calliope_ex2`, `ult_calliope`
- **Caer:** `caer_ibormeith_m1`, `caer_ibormeith_m2`, `caer_ibormeith_space`, `caer_ibormeith_q`, `caer_ibormeith_e`, `caer_ibormeith_r`, `caer_ibormeith_ex1`, `caer_ibormeith_ex2`, `ult_caer_ibormeith`
- **Geshtinanna:** `geshtinanna_m1`, `geshtinanna_m2`, `geshtinanna_space`, `geshtinanna_q`, `geshtinanna_e`, `geshtinanna_r`, `geshtinanna_ex1`, `geshtinanna_ex2`, `ult_geshtinanna`
- **Arthur:** `arthur_m2`, `arthur_space`, `arthur_q`, `arthur_e`, `arthur_r`, `arthur_ex1`, `arthur_ex2`, `swing_arthur`, `swing_arthur_end`, `ult_arthur`
- **Galahad:** `galahad_m2`, `galahad_space`, `galahad_space_land`, `galahad_q`, `galahad_e`, `galahad_r`, `galahad_ex1`, `galahad_ex2`, `swing_galahad`, `swing_galahad_end`, `ult_galahad`
- **Lancelot:** `lancelot_m2`, `charge`, `lancelot_space`, `lancelot_q`, `lancelot_e`, `lancelot_r`, `lancelot_ex1`, `lancelot_ex2`, `lancelot_ex2_land`, `lancelot_f`, `swing_lancelot`, `swing_lancelot_end`, `ult_lancelot`
- **Mordred:** `mordred_m2`, `mordred_space`, `mordred_q`, `mordred_e`, `mordred_r`, `mordred_ex1`, `mordred_ex2`, `swing_mordred`, `swing_mordred_end`, `ult_mordred`
- **Gawain:** `gawain_m2`, `gawain_space`, `gawain_space_land`, `gawain_q`, `gawain_e`, `gawain_r`, `gawain_ex1`, `swing_gawain`, `swing_gawain_end`, `ult_gawain`
- **Bastet:** `bastet_m2`, `bastet_space`, `bastet_space_land`, `bastet_q`, `bastet_e`, `bastet_r`, `bastet_ex1`, `bastet_ex2`, `bastet_ex2_land`, `bastet_f`, `swing_bastet`, `swing_bastet_end`, `ult_bastet`
- **Merlin:** `merlin_m1`, `merlin_m2`, `merlin_space`, `merlin_q`, `merlin_e`, `merlin_r`, `merlin_ex1`, `merlin_ex2`, `merlin_f`, `ult_merlin`
- **Morgan le Fay:** `morgan_m1`, `morgan_m2`, `morgan_space`, `morgan_q`, `morgan_e`, `morgan_r`, `morgan_ex1`, `morgan_ex2`, `ult_morgan`
- **Guinevere:** `guinevere_m1`, `guinevere_m2`, `guinevere_space`, `guinevere_q`, `guinevere_e`, `guinevere_r`, `guinevere_ex1`, `guinevere_ex2`, `ult_guinevere`
- **Lakapati:** `lakapati_m1`, `lakapati_m2`, `lakapati_space`, `lakapati_q`, `lakapati_e`, `lakapati_r`, `lakapati_ex1`, `lakapati_ex2`, `ult_lakapati`
- **Cú Chulainn:** `cu_chulainn_m2`, `clang`, `land`, `cu_chulainn_space`, `cu_chulainn_space_land`, `cu_chulainn_q`, `cu_chulainn_e`, `cu_chulainn_r`, `cu_chulainn_ex1`, `cu_chulainn_ex2`, `cu_chulainn_ex2_land`, `swing_cu_chulainn`, `swing_cu_chulainn_end`, `ult_cu_chulainn`
- **Dionysus:** `dionysus_m2`, `roots`, `dionysus_space`, `dionysus_space_land`, `dionysus_q`, `dionysus_e`, `dionysus_r`, `dionysus_ex1`, `dionysus_ex2`, `dionysus_ex2_land`, `swing_dionysus`, `swing_dionysus_end`, `ult_dionysus`
- **Caeneus:** `caeneus_m2`, `caeneus_space`, `caeneus_q`, `caeneus_e`, `caeneus_r`, `caeneus_ex1`, `caeneus_ex2`, `caeneus_f`, `swing_caeneus`, `swing_caeneus_end`, `ult_caeneus`
- **Tiresias:** `tiresias_m1`, `tiresias_m2`, `tiresias_space`, `tiresias_q`, `tiresias_e`, `tiresias_r`, `tiresias_ex1`, `tiresias_ex2`, `ult_tiresias`
- **Hermaphroditus:** `hermaphroditus_m1`, `hermaphroditus_m2`, `hermaphroditus_space`, `hermaphroditus_q`, `hermaphroditus_e`, `hermaphroditus_r`, `hermaphroditus_ex1`, `hermaphroditus_ex2`, `ult_hermaphroditus`
- **Antinous:** `antinous_m1`, `antinous_m2`, `antinous_space`, `antinous_q`, `antinous_e`, `antinous_r`, `antinous_ex1`, `antinous_ex2`, `ult_antinous`
- **Ganymede:** `ganymede_m1`, `ganymede_m2`, `ganymede_space`, `ganymede_space_land`, `ganymede_q`, `ganymede_e`, `ganymede_r`, `ganymede_ex1`, `ganymede_ex2`, `ult_ganymede`
- **Zephyrus:** `zephyrus_m1`, `zephyrus_m2`, `zephyrus_space`, `zephyrus_space_land`, `zephyrus_q`, `zephyrus_e`, `zephyrus_r`, `zephyrus_ex1`, `zephyrus_ex2`, `ult_zephyrus`
- **Gilgamesh:** `gilgamesh_m2`, `gilgamesh_space`, `gilgamesh_space_land`, `gilgamesh_q`, `gilgamesh_e`, `gilgamesh_r`, `gilgamesh_ex1`, `gilgamesh_ex2`, `swing_gilgamesh`, `swing_gilgamesh_end`, `ult_gilgamesh`
- **Enkidu:** `enkidu_m2`, `enkidu_space`, `enkidu_q`, `enkidu_e`, `enkidu_r`, `enkidu_ex1`, `enkidu_ex2`, `swing_enkidu`, `swing_enkidu_end`, `ult_enkidu`
- **Asushunamir:** `asushunamir_m1`, `asushunamir_m2`, `asushunamir_space`, `asushunamir_q`, `asushunamir_e`, `asushunamir_r`, `asushunamir_ex1`, `asushunamir_ex2`, `ult_asushunamir`
- **Cú Chulainn:** `riastrad_m2`, `riastrad_space`, `riastrad_space_land`, `riastrad_q`, `riastrad_e`, `riastrad_r`, `riastrad_ex1`, `riastrad_ex2`, `riastrad_ex2_land`, `swing_riastrad`, `swing_riastrad_end`, `ult_riastrad`

## Music

`art/music/<name>.ogg`. Loops forever, so the end must run into the start. Stereo. `title.ogg` plays in menus; `olympus.ogg`, `xibalba.ogg`, `asphodel.ogg`, `kunlun.ogg`, `duat.ogg` and `yggdrasil.ogg` in the arena of that name (the last three are written out in `tools/music.py`); `overtime.ogg` when the arena closes in, so make that one fast.

## Style

- **Rounded and painted, not pixels (since v0.32.0):** soft corners and big shapes. Since v0.53.0 every material has its own paint: folds in cloth, strands in hair, a bright worn edge on metal, muscles and fingers on skin. Never one flat colour with an even shine, which looks like modelling clay. A box model in the old style still works, and keeps its pixels.
- **Don't paint light or shadow from one side.** The game lights everything.
- **Champions should be brighter than the floor.**
- **The see-through bubbles, walls and columns around abilities are drawn by the game** in the side's colour, so there is nothing to paint for them. Things lobbed through the air (boulder, apple, ink pot, slag, net) use the same thrown models as shots.
- **Blue and red mean friend and foe** on outlines, circles, shots and blasts, and green is you. The game adds these itself, so avoid large areas of pure blue, red or green on a champion.

For Steam: anything you replace here stops counting as AI-made. Tell Claude which pieces are yours and `AI_DISCLOSURE.md` gets updated.
