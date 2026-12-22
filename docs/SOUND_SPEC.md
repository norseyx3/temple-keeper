# Sound and music guide

Everything you hear in Temple Keeper starts as a generated stand-in (beeps, noise and a quiet
lyre loop). Any file you make replaces its stand-in. No code changes are needed.

**Hear it all:** title screen > **Sound Test**. Every sound and music mood has a Play button and
says "yours" or "stand-in".

## Where files go

| What | Folder | Name |
|---|---|---|
| Sound effects | `art/sounds/` | `<name>.ogg` (or `.wav`, `.mp3`) |
| Variants | `art/sounds/` | `<name>_2.ogg`, `<name>_3.ogg` ... one is picked at random each time |
| Music | `art/music/` | `<mood>.ogg` |
| More tracks for a mood | `art/music/` | `<mood>_2.ogg` ... they take turns |

Restart the game after adding files. Opening the project in the Godot editor imports them, but
the game also reads un-imported files straight from the folder.

## Format tips

- **Sound effects:** `.wav` or `.ogg`, mono, 44.1 kHz, short (most under 1 s; jingles 2-4 s).
  Trim the silence at the start so they feel instant. Peak around -3 dB; the game sets the mix.
- Make 2-4 variants of sounds that repeat a lot (`dig`, `hit`, `claim`, `gold`, `pickup`, `drop`).
- Sounds in the world get quieter with distance and get a tiny random pitch change, so keep them dry
  (no long reverb tails).
- **Music:** `.ogg`, stereo, 44.1 kHz, quality 5-6. Loops should end where they began so the
  repeat is seamless. 1-3 minutes per track is plenty. `victory` and `defeat` play once (10-30 s).
- Free tools: Audacity (record, trim, export), LMMS or BandLab (music), sfxr/jsfxr (retro effects).

## Music moods

The game switches mood on its own and crossfades over about 2.5 seconds. Calmer moods wait
8 seconds before taking over, so a short lull doesn't cut the battle music.

| Mood | When |
|---|---|
| `title` | title screen and menus |
| `calm` | building your temple, nothing threatening |
| `tense` | a raid comes within 30 s, or rivals are on your floor |
| `battle` | a rival is fighting on your floor, or your Throne was just hit |
| `victory` | level won (once) |
| `defeat` | level lost (once) |

Ideas: lyre, aulos (a reed pipe, like an oboe), frame drums, low choir for battle. D Dorian is
what the stand-in uses, if you want something that sits with it.

## Sound effects

| Name | When it plays |
|---|---|
| `dig` | pickaxe on rock, one swing |
| `rock_break` | a dug block falls apart |
| `gold` | gold or offerings picked up |
| `claim` | a floor tile turns yours |
| `hit` | a melee blow lands |
| `lightning` | Zeus's lightning bolt power |
| `thunderclap` | big thunder (Smite, Lightning Leap) |
| `summon` | Summon Acolyte |
| `favor` | favor gained or a blessing cast |
| `chime` | good news: new follower, level up |
| `alarm` | bad news: raid, Throne attacked |
| `death` | a unit dies |
| `pickup` | the hand picks a unit up |
| `drop` | the hand drops a unit |
| `victory` | level won (short jingle) |
| `defeat` | level lost (short jingle) |
| `lock` | a prisoner locked up |
| `song` | a Siren sings |
| `roar` | the Tidewyrm roars |
| `fire` | Greek Fire bursts |
| `forge` | hammer on anvil in the Forge |
| `click` | UI button press |
| `build` | a room tile placed |
| `sell` | a room tile sold |
| `convert` | a captive converted to your side |
| `level_up` | a unit gains a level |
| `spawn` | a follower rises from the Pilgrim Gate |
| `trap` | a trap goes off |
| `heal` | a unit healed (olive, Oracle) |
| `petrify` | a Gorgon turns someone to stone |
| `raid_horn` | a raid begins (horn) |

Units will get their own sounds (footsteps, attack, hurt, die per creature) once the 3D models land; names will be added here then.
