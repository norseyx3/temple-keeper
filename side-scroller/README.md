# Bloom Below (working title)

A side scroller in the spirit of Hollow Knight, about queer figures from myth.
You are Hyacinth, Apollo's beloved, awake in the underworld with the discus that
killed you. The river Lethe is rising and taking everyone's true stories with it.

A separate game from Temple Keeper that shares its world. Godot 4.8, GDScript.
Never merge this branch into the RTS branches.

## Play
Move: arrows or WASD. Jump: Space or Z. Strike: X, J or left click. Dash: C, K or Shift.
Heal (hold) or throw (tap): V, L, F or right click. Use: Up. Map: M. Satchel: I. Pause: Esc.
Gamepads work too: A jump, X strike, RT dash, B heal or throw, Back map, Y satchel.

## Where things are
- `scripts/motion.gd`, `scripts/grid.gd`: how Hyacinth moves (no engine physics)
- `scripts/foe.gd`, `scripts/boss_*.gd`: foes and bosses
- `scripts/story.gd`: every line people say, keepsakes, tablets and their ancient sources
- `scripts/regions.gd`: colours and scenery for each region
- `docs/ART_GUIDE.md`, `scripts/art.gd`: replacing the drawings with PNGs; `tools/templates.sh` makes the templates
- `tools/build_rooms.py`: the map; writes `rooms/*.json`
- `tools/make_sounds.py`: makes every sound and tune
- `tools/test.sh`: all checks. `tools/solve.sh` proves every room can be crossed
- `tools/shots.sh`: pictures. `tools/release.sh`: version, builds, copies

A sound can be replaced by putting a file with the same name in `sounds/`.
