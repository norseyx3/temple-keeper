# Hubris on Roblox

The arena brawler from the `arena-brawler` branches, rebuilt for Roblox: 16 champions, 3v3, bots in every empty place.

- `src/shared`: the rules (`Sim`, `Kits`, `Body`, `Map`), the bots (`Brain`), the numbers (`Data`, made by `tools/export.gd`), the champions' shapes and movements (`Models`, made by `tools/clips.gd`, `tools/shapes.py`, `tools/models.py`), portraits and ability signs (`Pictures`, `Faces`, made by `tools/pictures.gd` and `tools/pictures.py`), the grand skins' gear and paint (`Skins`, made by `tools/gear.py`; `tools/pieces.py` lists the pieces of a champion that a skin can repaint or take off), what is for sale and the season (`Shop`), the packets (`Net`).
- `src/server`: matches, saving, purchases. The server decides everything; it never draws.
- `src/client`: draws the arena, moves your own champion ahead of the server, menus.

Build: `rojo build default.project.json -o build/Hubris.rbxl`

Checks (all run without Roblox, with [lune](https://github.com/lune-org/lune)):
- `tests/parity.sh ARENA_BRAWLER_FOLDER` every ability does the same as in the Godot game
- `lune run tests/boons.luau`, `lune run tests/net.luau`, `lune run tests/balance.luau 60 1`
- `lune run tests/shop.luau` saving and paying; `lune run tests/crowd.luau 400 1` eight unruly people on one server
- `ROOM=1` before `tests/play.luau` or `tests/crowd.luau` makes it a private server owned by player 1
- `LOST=0.2 LAG=0.15 lune run tests/play.luau` plays on a bad connection
- `lune run tests/play.luau hades 40 [FOLDER] [touch|plain]` server and client together in a pretend Roblox, through menus and a match; with a folder, `tests/shots.sh FOLDER GODOT_PROJECT` turns it into pictures

To set up in the Creator Dashboard: "Enable Mesh / Image APIs" (else champions are plain blocks, portraits are names and signs are emoji), developer products and the pass for `src/shared/Shop.luau` (one product per price tier, one for the season in `Shop.SEASON.product`; a number of 0 shows "soon").

A season stays open until `Shop.SEASON.id` changes; then everybody starts the new one at step 0 and keeps what they earned.

Private servers: turn them on and set their price in the Creator Dashboard. There, matches wait in a room until the host (the server's owner, or whoever has been there longest) starts them; the host chooses whether bots fill empty places. A match with empty places earns nothing.
