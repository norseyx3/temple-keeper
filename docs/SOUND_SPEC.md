# Sound and music guide

Everything you hear in Temple Keeper starts as a generated stand-in (beeps, noise and a quiet
lyre loop). Any file you make replaces its stand-in. No code changes are needed.

**Hear it all:** title screen > **Sound Test**. Every sound and music mood has a Play button and
says "yours" or "stand-in".


**Record right in the game (v0.4.292):** title screen > Sound Test has a red **Rec** button on every sound. Click it, make the sound into your microphone, click **Stop** (6 seconds at most). It's saved at once as `art/sounds/<name>.wav` (or in your user folder in an exported build) and plays from then on: press Play to hear it. Recording silence keeps the old sound. To redo one, record it again; to go back to the stand-in, delete the file.

**Voice lines too (v0.4.293):** below the sounds, the Sound Test lists every spoken line (Poseidon, Zeus, tutorial) with its text. Click **Rec**, read the line, click **Stop** (20 seconds at most). It's saved as `art/voice/<name>.wav`.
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

**Biome music:** `art/music/<biome>_<mood>.ogg` plays in that biome instead of the general track, for example `snow_calm.ogg`, `volcano_battle.ogg`, `underwater_tense.ogg`. Biome names: `temple`, `desert`, `snow`, `lava`, `underwater`, `outdoor`, `mediterranean`, `jungle`, `beach`, `volcano`, `forest`, `plains`. Missing ones fall back to the general track.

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
| `drip` | a water drop somewhere in the cave (quiet, every few seconds; caves, snow and underwater only) |
| `step` | a footstep on stone (very quiet; only units near the middle of the view, a few a second at most) |
| `chant` | an Oracle murmuring at the Shrine (quiet; only near the middle of the view) |
| `rustle` | leaves and a snip as someone tends the Grove (quiet; near the middle of the view) |
| `drill` | wooden practice blows in the Barracks (quiet; near the middle of the view) |
| `thwack` | an arrow hitting a Range target (quiet; near the middle of the view) |

**Background ambience (v0.4.264):** a long, quiet loop (wind in tunnels, distant water) as `art/sounds/ambient.ogg` plays under everything. `ambient_<biome>.ogg` (for example `ambient_lava.ogg`) wins on that biome. Keep it soft: it plays 12 dB under the sound effects. Until you add one, a quiet generated earth hum plays in underground biomes (v0.4.363). Sounds in the world also get a soft cave echo (the "Cave" audio bus).

### Unit sounds (optional)

Give a creature its own voice with `art/sounds/<unit>_<event>.ogg`. Events: `attack` (a swing lands), `hurt` (takes a hit), `die`, `pick` (picked up by the hand: a yelp or a "whoa!"), `land` (dropped back down). Without a file the general `hit` or `death` sound plays (hurt is silent).
Unit names: `acolyte`, `zeus`, `hoplite`, `oracle`, `archer`, `supplicant`, `cyclops`, `centaur`, `tide_raider`, `tide_priest`, `poseidon`, `harpooner`, `tide_digger`, `wall_breaker`, `hippocamp_rider`, `tidewyrm`, `minotaur`, `siren`. Example: `hoplite_attack.ogg`, `hoplite_attack_2.ogg`, `tide_raider_die.ogg`.

## Poseidon's lines

Poseidon says these in the message log at big moments (Options: "Gods speak"). Record one as `art/voice/<name>.ogg` (or .wav/.mp3) and it plays with the text.

| File | Line |
|---|---|
| `poseidon_raid_1` | The tide comes for you, little sky-god. |
| `poseidon_raid_2` | My Tidecallers are thirsty. Let them drink your temple. |
| `poseidon_raid_3` | Count your pilgrims while you still can. |
| `poseidon_raid_4` | Every wall crumbles, given enough waves. |
| `poseidon_raid_repelled_1` | A ripple. Nothing more. |
| `poseidon_raid_repelled_2` | The sea is patient. It always returns. |
| `poseidon_raid_repelled_3` | Enjoy the low tide, Zeus. |
| `poseidon_zeus_down_1` | Down you go, brother. Mind the depths. |
| `poseidon_zeus_down_2` | Thunder fades. The sea remains. |
| `poseidon_poseidon_down_1` | You have only stilled the surface... |
| `poseidon_poseidon_down_2` | I will rise again. The sea always does. |
| `poseidon_throne_hurt_1` | Your seat is cracking, brother. |
| `poseidon_throne_hurt_2` | Hear that? That is your Throne, breaking. |
| `poseidon_last_stand_1` | You dare strike my Throne? Every soul to me! |

Zeus answers back with these:

| File | Line |
|---|---|
| `zeus_return_1` | Olympus does not stay fallen. |
| `zeus_return_2` | Did you miss me, brother? |
| `zeus_level_1` | The storm grows. |
| `zeus_level_2` | Feel that? The sky is listening. |
| `zeus_poseidon_down_1` | Back to the shallows with you. |
| `zeus_poseidon_down_2` | Even the sea bows to thunder. |
| `zeus_win_1` | Let the heavens ring. This temple stands. |
| `zeus_fodder_1` | Plenty more where that came from. |
| `zeus_fodder_2` | Was that one important? No? Good. |
| `zeus_fodder_3` | Mortals. So brief. So replaceable. |
| `zeus_sacrifice_1` | Your service is noted. Briefly. |
| `zeus_sacrifice_2` | Thank you for your contribution. |
| `zeus_sacrifice_3` | Up you go. |

## Tutorial voice-over

The Tutorial (title screen) shows one text box per step. Record a line as `art/voice/tutorial_<id>.ogg` and it plays with its box. Read the text as written, or your own version of it: the box keeps the written text.

| File | Line |
|---|---|
| `tutorial_welcome` | Welcome, Zeus. Your temple lies deep beneath the mountain, and Poseidon's Tidecallers want it gone. Let's make it great first. |
| `tutorial_camera` | Move your view with W A S D, or hold the right mouse button and drag. Q and E turn the view, the wheel zooms. |
| `tutorial_dig` | Your Acolytes dig for you. Hold the left mouse button and drag over rock to mark it, and they will tunnel through. |
| `tutorial_gold` | Gold seams glitter in the rock. Mark one to dig: Acolytes carry the gold home as Offerings, which pay for rooms. |
| `tutorial_treasury` | Gold needs somewhere to go. Press 1 for a Treasury, then paint it on your claimed floor. |
| `tutorial_gate` | Followers come through the Pilgrim Gate. Dig a tunnel to it, and your Acolytes will claim it. |
| `tutorial_rooms` | Pilgrims want a bed and food. Press 2 to paint a Dormitory and 3 for an Olive Grove. |
| `tutorial_barracks` | Press 5 for a Barracks. It draws Hoplites, your soldiers, and trains anyone who works there. |
| `tutorial_followers` | Followers arrive on their own once they like your temple. Keep building while they come. |
| `tutorial_hand` | You are the hand of god. Click a follower to pick them up, and right-click to drop them where you need them. |
| `tutorial_zeus` | Zeus walks the temple himself. Click him, then right-click the floor to send him there, or right-click a foe to attack. |
| `tutorial_powers` | Prayers become Faith, and Faith pays for powers. Press 6 for Lightning, then click a spot to strike it. |
| `tutorial_end` | Poseidon's raiders will come soon. Build defences, slay Poseidon and break his Throne to win. Press F1 any time for the full guide. |
