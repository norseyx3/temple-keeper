# Doorkeeper

A Discord bot that sets up and looks after a playtest server. It has nothing to do with the Temple Keeper game code.

- **To run it on Windows**, see `SETUP.txt`.
- **To run it from source**: Python 3.12 or newer, `pip install -r requirements.txt`, then `python bot.py`.
- **To test it** (no Discord account needed): `pip install pytest pytest-asyncio pytest-xdist`, then `python -m pytest -n 4`.

| Path | What it is |
|---|---|
| `doorkeeper/build.py` | Roles, channels, permissions, filters, the starting games and the welcome text |
| `doorkeeper/door.py` | The button and game menu in #welcome |
| `doorkeeper/guard.py` | What counts as a scam, and the limits. No Discord calls |
| `doorkeeper/bot.py` | Watching messages, holding, removing, moderator buttons |
| `doorkeeper/commands.py` | Slash commands |
| `tests/test_server.py` | Runs the real bot against an imitation of Discord that enforces permissions |
| `tools/release.sh` | Tests, then builds the zips |
| `my-files/` | Made on first start: token and save file. Never committed |
