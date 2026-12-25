# Map Builder

Make your own temples, test them, and swap them with friends. Open it from the title screen with **Map Builder**. Maps you make show up under **Custom maps** on the title screen.

## Painting

| Do this | To |
| --- | --- |
| Left-click or drag | Paint with the chosen tool |
| Right-click or drag | Paint rock (or remove a placed thing) |
| Shift + drag | Fill a rectangle |
| Middle-drag, or Space + drag | Move the view |
| Mouse wheel | Zoom |
| Ctrl+Z / Ctrl+Y | Undo / redo |
| Ctrl+S | Save |

**Brush** paints 1x1, 3x3, 5x5 or 9x9 at once. **Mirror** paints the other half of the map too (left-right, top-bottom, both, or rotated for two players), so fair maps are quick to make.

## What you can paint

Rock, bedrock (can't be dug), gold, orichalcum (never runs out), dug floor, water, claimed floor and fortified walls. The outer two tiles of every map are always bedrock.

## What you can place

Each of these is built around the tile you click. The yellow box shows how much room it takes.

| Thing | Letter | Notes |
| --- | --- | --- |
| Zeus's Throne | `Z` | Your start: a 7x7 claimed temple. Exactly one. |
| Poseidon's Throne | `P` | The Tidecallers' 7x7 temple inside a rock wall. Exactly one. Paint dug floor on its wall to give it an open entrance. |
| Pilgrim Gate | `G` | Where new followers arrive once you dig to it and claim it. Exactly one. |
| Relic chamber | `r` | Up to four (one per relic). |
| Lost Hoplites / Lost Archers | `h` / `a` | A sleeping band that joins you when you reach it. |
| Ancient Shrine / Barracks | `s` / `k` | A buried 3x3 room that becomes yours when claimed. |
| Minotaur lair | `m` | A Minotaur guards it. |

Placing a Throne or the Gate again moves it. **Remove placed** deletes anything you click on.

## Map settings

- **Temple level** sets how tough the Tidecallers are and how soon they raid, like levels 1 to 9 of the normal game.
- **Starting Faith** is how much Faith you begin with.
- **Size** can be anything from 32 to 96 tiles each way. Resize keeps the top-left corner.

**Random temple** makes a normal generated temple that you can then change. Two classic temples come with the game under **Open...**.

## Testing

Press **Test play**. The problems box above the map must say "Ready to play." first. When you're done, open the pause menu and choose **Title screen**: it takes you back to the Map Builder with your map still open. Custom maps don't count toward the fastest-win records.

## Sharing with friends

Maps are small text files ending in `.tkmap`. There are two ways to share them:

1. **As a file:** press **Maps folder** to open the folder they're saved in, and send the file. Your friend puts it in their own maps folder, and it appears under **Custom maps**.
2. **As text:** press **Copy as text** and paste the map straight into a chat message. Your friend copies it and presses **Paste text** in their Map Builder.

The text is easy to read. Each letter is one tile: `#` rock, `X` bedrock, `$` gold, `O` orichalcum, `.` dug floor, `~` water, `_` claimed floor, `F` fortified wall, plus the letters in the table above. You can even fix a map in a plain text editor.

## Tips for fun maps

- Give the first gold a short dig from the Throne, so the opening isn't slow.
- Put relics and lost bands where reaching them is a choice: closer to danger is more exciting.
- Water and bedrock make chokepoints. Raiders dig through rock, so a bedrock wall forces them round.
- Playtest on more than one difficulty. A map that's fun on Normal can be a slog on Wrathful.

## Biome and mode (v0.4.180 and v0.4.181)

- **Rules (v0.4.275):** play the map with one of the Challenges' rules: Hold the Line (survive 12 minutes of raids every 75 s), Empty Coffers, Thunder Run (15-minute limit), Glass Throne or Rising Tide. Saved as `rules: siege` (also `pauper`, `blitz`, `glass`, `tide`). Leave it on Normal for ordinary maps. Good for making challenge maps for friends.
- **Biome:** where the map is: Temple caverns, Desert, Snow, Lava, Under the sea or Outdoors. Saved as `biome: snow`.
- **Mode:** what the map is for. `campaign` (solo, 2 starts), `1v1` (2 starts), `ffa` (3 or 4 starts) or `2v2` (4 starts; teams are starts 1+3 against 2+4). Saved as `mode: 2v2`.
- **Starts:** Zeus's Throne is start 1 and Poseidon's Throne is start 2. Place **Start 3** and **Start 4** for bigger maps. The "Rotate" and "Mirror both" options help make them fair.
- Multiplayer isn't playable yet. Until it is, a PvP map plays solo as you against Poseidon, and starts 3 and 4 are empty temple sites you can claim. Design PvP maps now and they'll be ready when it lands.
