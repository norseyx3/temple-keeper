# Hubris (working title)

A top-down arena brawler in the spirit of Battlerite, with gods and heroes from many mythologies. Two sides of one, two or three champions, short rounds, and every attack is aimed by hand. First side to three rounds wins. This version is you and bots; it has no online play yet.

**To play:** unzip and run `Hubris.exe` (Windows) or `Hubris.x86_64` (Linux). From source: open `project.godot` in Godot 4.8 and press F5.

| Input | Action |
| --- | --- |
| WASD, mouse | Walk, aim |
| Left button | Main attack |
| Right button | Second ability |
| Space | Leap, dash or slip away |
| Q | Defence |
| E | Trick |
| R, 1, 2 | Stronger abilities, a quarter of your energy each |
| F | Ultimate, all of your energy |
| C | Take back a cast |
| Tab | Scoreboard |
| F1 | Show your champion's abilities |
| Esc / F11 | Pause / fullscreen |

Every key can be changed in Options. A controller works too: sticks to walk and aim, triggers to attack, A, LB, RB, X, Y and the pad for abilities.

**Champions:** Raijin, Xochipilli and Sun Wukong (melee), Hyacinthus and Thoth (ranged), Persephone, Ah Puch and Tu'er Shen (support).

**Rules worth knowing:** Healing only reaches the grey part of a health bar, so damage adds up over a round. The golden orb in the middle mends and gives energy to the side that strikes it last. After 75 seconds the arena closes in. Before each round you pick one of three boons for the rest of the match (this can be switched off).

## Changing things
- `scripts/heroes.gd`: every champion's numbers, words and boons. `scripts/kits.gd`: what the kinds of ability do.
- `scripts/map_data.gd`: arenas drawn as text. `scripts/sim.gd`: the rules. `scripts/brain.gd`: the bots.
- Your own art and sound: put files in the `art` folder beside the game. `ART_GUIDE.md` lists every name and size.
- Tests: `tools/hands_test.sh` clicks and plays through every screen, `tools/balance.sh 8 3 2` plays 32 bot matches and prints a table, `godot --headless --script res://tests/checks.gd` tries every ability.
