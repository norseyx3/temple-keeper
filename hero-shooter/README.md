# Agon (working title)

A first-person hero shooter in the Temple Keeper world: gods, heroes and monsters, five against five, one tank, two damage and two support on each side. Thirty-three fighters to choose from. Play against bots, or with up to nine friends and bots in the empty places.

**To play:** unzip and run `Agon.exe` (Windows) or `Agon.x86_64` (Linux). From source: open `project.godot` in Godot 4.8 and press F5.

| Input | Action |
| --- | --- |
| WASD, mouse | Move, look |
| Space | Jump. Right after a dash it flings you onward; pressed again just as you land it keeps your speed; beside a wall it kicks off |
| Ctrl | Crouch, or slide at a run |
| Left button | Attack |
| Right button, Shift, E | Abilities |
| Q | Ultimate, when the circle is full |
| V | Quick melee, for everyone |
| R | Reload |
| Tab | Scoreboard |
| H | Change hero, at home or while fallen |
| F1 | Show your hero's abilities |
| Middle button | Ping: show friends a spot or a foe |
| C (hold) | Speak to your side: gather, fall back, going in, thanks and more. Bots listen |
| X | Ask for healing |
| Esc / F11 | Pause / fullscreen |

Every key can be changed in Options. A controller works too: sticks to move and aim, RT and LT to attack, LB, RB and Y for abilities, A to jump, X to reload, pressing the right stick for melee, B to ping, up on the pad to change hero, Start to pause.

**King of the Hill:** one altar, hold it to 100%, best of three rounds. **Flashpoint:** five altars, one lit at a time, first side to win three. **Siege:** one side attacks two altars in order while the other defends, then they change places; whoever gets further wins. It has its own map, The Black Road into Xibalba.

**Play with friends:** one person picks Host a match. Friends on the same network see it in their list; others type the host's address, which works if the host's router sends UDP port 24545 to their computer, or if you share a private network such as Tailscale. Everyone needs the same version. Windows may ask the host to allow Agon through the firewall.

## Changing things
- `scripts/heroes.gd`: every hero's numbers and words. `scripts/kits.gd`: what the abilities do.
- `scripts/maps.gd`: arenas drawn as text, one letter per 2 m square.
- `scripts/match.gd`: rules of both modes; `PACE` makes all fights longer or shorter.
- Friend and foe colours: `scripts/look.gd`. How far tiles are quieted: `calm` in `scripts/arena.gd`.
- Your own art and sound: put files in the `art` folder beside the game. `ART_GUIDE.md` lists every name and size, and the title screen shows which files are in use.
- Tests: `godot --headless --fixed-fps 60 --script res://tests/sim.gd -- 2 koth` plays whole bot matches and prints a balance table.
- `tools/net_test.sh koth 25` plays a host and two guests against each other on one machine; `scripts/net.gd` is the network code.
