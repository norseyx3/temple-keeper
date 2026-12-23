# Votive

A mythology card collecting bot for Discord. Draw, trade and collect gods, heroes and monsters, then duel with them.

This lives on its own branch and has nothing to do with the Temple Keeper game code.

- **To run it on Windows**, see `SETUP.txt`.
- **To run it from source**: Python 3.12 or newer, `pip install -r requirements.txt`, then `python bot.py`.
- **To test it** (no Discord account needed): `pip install pytest pytest-asyncio pytest-xdist`, then `python -m pytest -n 4`.

## Where things are

| Path | What it is |
|---|---|
| `data/cards/*.csv` | The cards, one file per mythology |
| `votive/game.py` | Rules and save file: draws, packs, trades, stars, sets |
| `votive/contest.py` | Duels and trials |
| `votive/render.py` | Puts picture, frame and words together |
| `votive/collecting.py`, `votive/dueling.py` | Discord commands |
| `assets/art`, `assets/ui` | Finished pictures and frames |
| `tools/build_art.js`, `tools/build_frames.js` | Redraw them (needs Node and Playwright) |
| `tools/package.py` | Builds the zips |
| `my-files/` | Made on first start: token, save, backups, own art. Never committed |

## Credits

See `CREDITS.md`.
