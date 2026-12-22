# Unthroned (working title)

A short playable prototype of an action roguelite: you are Zeus, fighting through Poseidon's temple and turning each chamber you clear into a room of your own. It is its own Godot project and shares only copied art and sounds with Temple Keeper.

**To play:** unzip, open `project.godot` in Godot 4.8, press F5. The first open takes a moment while Godot imports the art.

| Input | Action |
| --- | --- |
| WASD or arrows | Move |
| Mouse | Aim |
| Left button (hold) | Strike; every third blow is heavy |
| Right button | Throw a thunderbolt |
| Space or Shift | Dash; nothing can hurt you mid-dash |
| Q | Wrath, when the blue bar is full |
| 1 to 4, or click | Choose a room |
| Esc / M / F11 | Pause / sound / fullscreen |

Numbers to tweak are in `scripts/tune.gd`; rooms and links are in `scripts/rites.gd`.

Tests: `godot --headless --fixed-fps 60 --script res://tests/checks.gd` (rules) and `tests/bot.gd -- 10 0.5 0.35` (plays 10 whole runs: dodge chance, reaction seconds).
