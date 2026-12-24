# Shared textures

Painted surfaces shared by the hero shooter (Agon) and the arena brawler (Hubris). Temple Keeper keeps its pixel art and has its own folder here once there is a set for it.

- `surfaces/` : `NAME.png` (colour), `NAME_n.png` (bumps, OpenGL), `NAME_orm.png` (shade, roughness, metal). 1024 x 1024 covers 4 x 4 metres and repeats both ways. `band_*` is 1024 x 256 and repeats across only.
- `godot/` : `Surface.mat("marble_wall", tint, {options})`, `Surface.water(deep, light)`, and their shaders. They work from world position, so shapes need no UVs.
- `tools/install.sh GAME_FOLDER surfaces [names]` : copies them into a game with the right import settings. With no names it copies all of them.
- `tools/all.sh OUT` : paints everything again. `tools/sheet.py OUT sheet.jpg` : an overview with average brightness, saturation and seams.
- `patches/` : how each game's own code was changed in the test.

Everything here is painted by code Claude wrote (`tools/`), with no outside pictures, so there is no licence to follow. It counts as AI-made for Steam's form until it is painted over.
