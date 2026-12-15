# Temple Keeper

A mythology god game in the underground-management genre. Play as a deity (starting with Zeus), carve a temple out of a mountain, attract followers, and defend your faith against a rival god.

- Engine: Godot 4.8 ([download](https://godotengine.org/download)); open `project.godot` and press Play (F5)
- Design doc: https://claude.ai/artifact/FY4DVdqQCr1v3afpWeCwVh
- Art: see [docs/ART_SPEC.md](docs/ART_SPEC.md)
- Tweak numbers (dig speed, gold per vein, camera): `scripts/config.gd`

## Controls

| Input | Action |
| --- | --- |
| Left-drag over rock | Paint dig marks under the cursor (start on a marked tile to unmark) |
| Shift (any time during a drag) | Switch to marking a rectangle |
| Left-click an Acolyte | Pick it up (click more to hold several) |
| Right-click your floor while holding | Drop the last one picked up |
| Left-click Zeus | Select him (he can't be picked up) |
| Right-click floor | Move Zeus there |
| Right-drag, WASD, arrows, screen edge | Pan |
| Hold Q / E | Rotate |
| Mouse wheel | Zoom |

## Milestones
1. **Dig and claim** (done): grid map, camera, digging, Acolytes, gold to the Throne, Zeus moves
2. Build and attract: rooms, Faith and Offerings, followers with needs
3. Fight and win: Zeus's powers and respawn, rival raids, win and lose

## Tests

```
godot --headless --import
godot --headless --fixed-fps 60 --script res://tests/run_tests.gd
```
