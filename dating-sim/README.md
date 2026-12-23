# Votive Hearts (working title)

A dating sim in the Temple Keeper world. You are the newest Acolyte in a fading temple. Hermes gives you a
flask of nectar: one drop on the eyelids, and you can hear the spirit in anything that has ever been loved,
leaned on or prayed at. Date the gods. Date the monsters. Date the furniture. Light eight lamps, and the temple stands.

- Every person has five scenes and three endings: love, friendship, or spurned.
- Five drops of nectar a day; sleep in the Dormitory for more.
- Godot 4.8. Its own project: it shares a world with Temple Keeper, but no code.

| Folder | What's in it |
|---|---|
| `story/` | Every word of the game, in plain text. See `docs/WRITING.md` |
| `art/portraits`, `art/places` | Pictures. Replace any PNG with your own of the same name |
| `audio/` | Music (named after places) and sounds. Replace any file |
| `tools/` | What draws the stand-in art and music, and `release.sh`, `hourly.sh` |
| `tests/check.gd` | Checks every story file and plays every route: `godot --headless --script res://tests/check.gd` |
