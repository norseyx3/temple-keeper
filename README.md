# Temple Keeper

A mythology god game in the underground-management genre. Play as a deity (starting with Zeus), carve a temple out of a mountain, attract followers, and defend your faith against a rival god.

- Engine: Godot 4.8 ([download](https://godotengine.org/download)); open `project.godot` and press Play (F5)
- **Without Godot:** `play/TempleKeeper-windows.zip` (or `-linux.zip`) in the project files is a ready-to-run build of the latest version for playtesters. Unzip and run `TempleKeeper.exe`. Windows may warn that it's from an unknown publisher (the build isn't signed): click "More info", then "Run anyway". Your own art, sounds and models dropped into `art/` only show in the Godot project, not in these builds, until the next build.
- Design doc: https://claude.ai/artifact/FY4DVdqQCr1v3afpWeCwVh
- Art: see [docs/ART_SPEC.md](docs/ART_SPEC.md)
- Making maps: **Map Builder** on the title screen, see [docs/MAP_BUILDER.md](docs/MAP_BUILDER.md)
- Tweak numbers (dig speed, gold per vein, wages, hunger, camera): `scripts/config.gd`

## LAN play (early test, v0.4.205)

Title screen > **LAN play**. One player presses **Host**, and the others type the host's address (shown after hosting, like 192.168.1.20) and press **Join**. There's a chat. When the host presses **Start**, everyone else watches the host's game live on their own screen: same map, units and numbers. Co-op, where each player builds their own allied temple, is the next step. Everyone needs the same version, and Windows may ask the host to let the game through the firewall (allow it on private networks). Port 24680 (UDP).

Developer check: run `tests/net_host.gd`, then `tests/net_client.gd`, as two headless Godot processes on one machine.

## How followers work

- **Arriving:** first dig a tunnel to the Pilgrim Gate (the little temple poking out of the rock south-east of home) so an Acolyte can claim it. Then every 20 seconds, if you have a free Dormitory bed, a follower walks in through the gate. Hoplites need a Barracks; Oracles need a Shrine of 9+ tiles; Archers need an Archery Range of 6+ tiles; Cyclopes need a Forge of 9+ tiles, where they hammer out Bronze Arms (+25% damage, +20% health) for your other followers, Hoplites first. Centaurs need an Olive Grove of 12+ tiles: fast lancers whose first blow in a fight is a double-damage charge, and who tend the trees so they drop olives faster. Your temple's Renown (rooms, Statues, Heroes, relics) makes newcomers arrive at up to level 3. Hoplites standing within reach of each other lock shields and take 15% less damage per neighbour (up to 30%). Oracles mend the most wounded friend within 3 tiles (Zeus too) every few seconds. Archers and Oracles step back from melee foes that get too close. With none of those rooms but plenty of spare claimed floor, humble **Supplicants** come instead (up to 6, 6 free tiles each, no bed needed): they pray near the Throne for a little Faith and can fight in a pinch.
- **Needs:** Olive Grove trees drop olives on the floor; hungry followers fetch and eat them on their own. You can also pick up an olive and right-click it onto a follower to feed them instantly. Tired followers sleep in their own Dormitory bed. No bed or starving = mood falls.
- **Work:** Hoplites train in the Barracks (training costs 1 Offering every 2 seconds each; with no Offerings they learn nothing); Oracles pray at the Shrine for Faith. The Throne also makes a little Faith.
- **Wages:** every 200 seconds followers walk to the Treasury for their pay (Hoplites 30, Oracles 40 Offerings, +20% per level). Unpaid followers get much unhappier; at zero mood they walk out.
- **Zeus:** followers within 3 tiles of him cheer up. He levels up (to 5) from foes he slays himself. The coloured orb over each head shows mood (green = happy, red = about to leave).
- **Orichalcum:** two orange seams of the gods' metal never run out. Mark one and Acolytes keep mining 40 gold a chunk until you unmark it.
- **Relics:** four small chambers in the rock each hold a glowing relic (Golden Fleece, Laurel of Victory, Amphora of Plenty, Winged Sandals). Dig to one and an Acolyte claiming its tile takes it.
- **Lost pilgrims:** two more buried chambers shelter sleeping pilgrims (two Archers in one, two Hoplites in the other). Once a tunnel from your temple reaches a chamber, they wake and join you for free.
- **Acolytes:** you start with 1,000 Faith. Summoning an Acolyte costs 40 plus 20 for each Acolyte you already have. Their jobs go dig, claim, fortify, then carry captives. Drop one on a job (rock marked to dig, floor to claim, a wall to fortify) and it keeps doing that kind of job until there is none left, then goes back to normal. Acolytes can be dropped on neutral floor or yours, not on Poseidon's. Up to 3 dig a tile side by side. Fortified walls now fill in the corner where two of them meet. A raider needs 90s to break one, and Acolytes rush to shore up a wall under attack.
- **Carrying gold:** an Acolyte can carry up to 600 gold while still digging and claiming; once its work runs out (or it's full) it drops the gold at storage before going back to normal.
- **Acolyte ranks:** Acolytes get better with practice. After 2, 5 and 10 minutes of work they rank up and dig, claim, fortify and shore up walls 12%, 24% and 36% faster. Their belt turns bronze, silver, then gold. Keep your veterans alive!
- **Ransom:** pick up a knocked-out Tidecaller (needs a Penitentiary so raiders get knocked out) and drop it on your Throne: Poseidon pays 180 gold for it (more on later temples) instead of you converting it.
- **Room shape matters:** every room works at 75% to 125%: training, praying, sleep, olives, Statue Faith, Treasury space (375 to 625 a tile) and Penitentiary conversion speed. Half of that comes from shape (how much of its bounding rectangle the room fills) and half from walls (how much of its edge is rock, wall or Bronze Door; one open doorway is free). An open rectangle in a big hall is 100%. Hover a room tile to see its score.
- **Storage:** the Throne holds 1,000 Offerings; each Treasury tile adds 500. Acolytes hold on to gold when storage is full.

## Controls

| Input | Action |
| --- | --- |
| Left-drag over rock | Paint dig marks under the cursor (start on a marked tile to unmark) |
| Shift (any time during a drag) | Switch to marking a rectangle |
| Left-click an Acolyte, follower or olive | Pick it up (click more to hold several) |
| Right-click while holding | Drop the last thing picked up. A follower dropped among Tidecallers stuns those around it for a moment (once every 4s). Acolytes and olives can go on any open floor; other followers only on your floor. An olive dropped on a follower feeds them. |
| Right-click your unit with an empty hand (or middle-click, Ctrl+click) | Divine Prod: it works and fights 40% harder and moves faster for 12s, but takes 4 damage (followers also lose a little mood) |
| Left-click Zeus | Select him (he can't be picked up) |
| Right-click floor | Move Zeus there |
| Shift+right-click floor (Zeus selected) | Lightning Leap: Zeus strikes down there at once, stunning foes nearby (50 Faith, every 45s, any floor you can see) |
| Right-drag, WASD, arrows, screen edge | Pan |
| Hold Q / E | Rotate |
| 1 to 5, 0, - and =, or the buttons | Pick a room (Treasury, Dormitory, Olive Grove, Shrine, Barracks, Penitentiary, Bronze Door, Archery Range), then left-drag on claimed floor to paint it |
| U | Statue of Zeus: cheers up followers within 4 tiles and adds a little Faith |
| K | Forge: brings Cyclopes (9+ tiles), who forge Bronze Arms for your followers |
| L | Sentry Post: followers with nothing to do stand guard here and spot foes from further away. Drop a follower on one to post them there for good (drop them anywhere else to free them) |
| T / Y / I | Spike Trap / Gorgon's Gaze / Greek Fire (sets the spot ablaze for 6s, hurting every Tidecaller in it): paint traps onto claimed floor like rooms |
| [ | Rolling Boulder trap: rolls down the longest open tunnel from it, crushing every Tidecaller in its way |
| ] | Bridge: paint over water next to your floor to cross the underground lake (permanent) |
| X | Sell rooms (half the cost back) |
| 6 to 9, or the Powers tab | Pick a power (Lightning, Summon Acolyte, Divine Favor, Thunderclap), then left-click to cast |
| C | Call to Arms: click a spot and every follower rushes there to fight for 30s (60 Faith) |
| B | Eagle's Sight: click anywhere, even unseen rock, to reveal everything within 5 tiles for good (100 Faith, unlocks at 200 Faith earned) |
| V | Possess: click a follower to take control (free). WASD walk, mouse or Q/E turn, left-click strike, Esc or right-click to leave |
| Right-click with a power, room, trap or Sell picked | Cancel it |
| J | Jump the camera to the latest event (raid, intruders, Throne attacked, door smashed, new follower) |
| N | Jump to the next follower with a need word over their head (Angry, Starving, No bed...) |
| O | Show or hide room labels: each room's efficiency (red to green) and who is using it |
| R | Pick the last room or trap tool again |
| P or Space | Pause, with a menu: resume, save, load, help, options (sound, camera, difficulty: Gentle, Normal or Wrathful), title screen |
| F11 | Fullscreen on/off |
| H / Z | Camera to your Throne / select Zeus and look at him |
| F | Game speed x1 / x2 / x3 |
| G (Zeus selected) | Zeus guards the spot he's standing on: he fights anything within 6 tiles, then walks back |
| F1 | How to play, with your stats so far |
| M | Sound on/off |
| F5 / F9 | Quicksave / quickload (one slot) |
| Esc | Back to digging |
| F2 | Summon an extra Acolyte (testing only) |
| Mouse wheel | Zoom |

## Milestones
1. **Dig and claim** (done): grid map, camera, digging, fortifying, Acolytes, pick up and drop, Zeus moves
2. **Build and attract** (done): rooms, Treasury storage, Faith, Hoplites and Oracles who eat, sleep, train, pray, get paid and leave if unhappy
3. **Fight and win** (done, v0.3.1, **the end of the original plan**): Zeus's health, respawn and powers; Poseidon's raids; combat; victory and defeat
4. **Iteration** (v0.4.0 onward): prisons and conversion, darkness, sounds, goals, saves, doors, room efficiency, the Forge and Cyclopes, Sentry Posts, Heroes, new Tidecallers (Thieves, Breakers, Sirens, Riders, the Tidewyrm), difficulty, best times, Trials of Zeus, ancient ruins, the Minotaur, Centaurs, bridges, spoils of war, captives offered at the Shrine, Poseidon's last stand and much more. See [CHANGELOG.md](CHANGELOG.md)

New to the game? Press **F1** in-game for a one-page guide; the green goal line in the Temple tab tells you what to do next.

## Tests

```
godot --headless --import
godot --headless --fixed-fps 60 --script res://tests/run_tests.gd   # ~150 checks
godot --headless --fixed-fps 60 --script res://tests/bot.gd -- 40 6  # scripted player: minutes, Hoplites before attacking
godot --headless --fixed-fps 60 --script res://tests/soak.gd -- 30   # no player input at all
godot --headless --script res://tests/map_dump.gd                    # the level as text
```

Screenshots (need a display or `xvfb-run`): `godot --rendering-driver opengl3 --script res://tests/screenshot.gd -- out.png [fight|rival|gate|units|torches|help|won]`
