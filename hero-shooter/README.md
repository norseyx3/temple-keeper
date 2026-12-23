# Agon (working title)

A first-person hero shooter in the Temple Keeper world: gods, heroes and monsters, five against five, one tank, two damage and two support on each side. For now you play against bots.

**To play:** unzip and run `Agon.exe` (Windows) or `Agon.x86_64` (Linux). From source: open `project.godot` in Godot 4.8 and press F5.

| Input | Action |
| --- | --- |
| WASD, mouse | Move, look |
| Space | Jump |
| Left button | Attack |
| Right button, Shift, E | Abilities |
| Q | Ultimate, when the circle is full |
| R | Reload |
| Tab | Scoreboard |
| H | Change hero, at home or while fallen |
| Esc / F11 | Pause / fullscreen |

Every key can be changed in Options.

**King of the Hill:** one altar, hold it to 100%, best of three rounds. **Flashpoint:** five altars, one lit at a time, first side to win three.

## Changing things
- `scripts/heroes.gd`: every hero's numbers and words. `scripts/kits.gd`: what the abilities do.
- `scripts/maps.gd`: arenas drawn as text, one letter per 2 m square.
- `scripts/match.gd`: rules of both modes; `PACE` makes all fights longer or shorter.
- Your own art and sound: `art/tiles/*.png`, `art/models/<hero>.glb`, `art/icons/<hero>_<slot>.png`, `art/sounds/<name>.ogg` (names are in `scripts/sfx.gd`).
- Tests: `godot --headless --fixed-fps 60 --script res://tests/sim.gd -- 2 koth` plays whole bot matches and prints a balance table.
