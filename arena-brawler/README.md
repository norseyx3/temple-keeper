# Hubris (working title)

A top-down arena brawler in the spirit of Battlerite, with gods and heroes from many mythologies. Two sides of one, two or three champions, short rounds, and every attack is aimed by hand. First side to three rounds wins. Play against bots, or with up to five friends and bots in the empty places.

**To play:** unzip and run `Hubris.exe` (Windows) or `Hubris.x86_64` (Linux). From source: open `project.godot` in Godot 4.8 and press F5.

| Input | Action |
| --- | --- |
| WASD, mouse | Walk, aim |
| Left button | Main attack |
| Right button | Second ability |
| Space | Leap, dash or slip away |
| Q | Defence |
| E | Trick |
| R, 1, 2 | Stronger abilities, a quarter of your energy each |
| F | Ultimate, all of your energy |
| C | Take back a cast |
| G | Call out: mark a spot, or the foe under your cursor, for your side |
| Mouse wheel | Zoom |
| Tab | Scoreboard, or another champion in the practice range |
| T, Y | In the practice range: refill everything, turn cooldowns off |
| F1 | Show your champion's abilities. Pointing at one of them explains it too |
| Esc / F11 | Pause / fullscreen |

You are green, friends are blue, foes are red with a toothed ring. Options has yellow or magenta foes, and a switch for the calm arena colours.

Every key can be changed in Options. A controller works too: sticks to walk and aim, triggers to attack, A, LB, RB, X, Y and the pad for abilities.

**Champions, 81 of them:** Hades, Poseidon, Achilles, Polyphemus, Hou Yi, Horus, Heimdall, Eitri, Asag, Geb, Fafnir, Xiuhtecuhtli, Arthur, Galahad, Caeneus and Enkidu (tanks), Raijin, Xochipilli, Sun Wukong, Patroclus, Camazotz, Ne Zha, Set, Loki, Thor, Uriel, Itztlacoliuhqui, Dullahan, Itzpapalotl, Lilith, Ek Chuah, Lancelot, Mordred, Gawain, Bastet, Cú Chulainn, Dionysus and Gilgamesh (fighters), Hyacinthus, Thoth, Zeus, Atalanta, Medusa, Hun Batz, Chang'e, Hephaestus, Ra, Freya, Mephisto, Skadi, Ishtar, Tiamat, Barbatos, Zurvan, Merlin, Morgan le Fay, Hermaphroditus, Antinous and Zephyrus (ranged), Persephone, Ah Puch, Tu'er Shen, Pythia, Thelxi, Khepri, Arachne, Charon, Quetzalcoatl, Hecate, Khione, Baba Yaga, Sequana, Morana, Calliope, Caer, Geshtinanna, Guinevere, Lakapati, Tiresias, Ganymede and Asushunamir (support).

**Rules worth knowing:** Healing only reaches the grey part of a health bar, so damage adds up over a round. The golden orb in the middle mends and gives energy to the side that strikes it last. After 75 seconds the arena closes in. Before each round you pick one of three boons for the rest of the match (this can be switched off).

**Playing with others:** Play, then **Casual** looks for people who are waiting, three against three; once two are there it waits a little longer and bots take the empty places. Everybody chooses a champion against the clock, without seeing what the other side takes, and then both sides are shown. Two copies on one computer find each other too. **Ranked** is there but closed. **With friends** opens a room.

**Profile:** made by itself the first time you start, and kept on your computer: every match, win rates, and how each champion has gone. Walking out of a casual match counts as a loss.

**Playing with friends:** pick Play, then With friends. **Online:** one person picks Host online and sends the five letters of the room code; friends type them in. Nobody changes a router, and nobody sees anyone's address. This needs a relay, a small program on a rented server: `relay/README.md` in the source says how, and until the game has one of its own its address is typed on the same page. **On one network:** Host on this network, and friends see the game in their list. **Without a relay:** friends type the host's address, which works if the host's router sends UDP port 24547 to their computer, or if you share a private network such as Tailscale. Everyone needs the same version. Windows may ask the host to allow Hubris through the firewall. Friends can also join a match already under way and take over a bot.

## Changing things
- `scripts/heroes.gd`: every champion's numbers, words and boons. `scripts/kits.gd`: what the kinds of ability do.
- `scripts/map_data.gd`: arenas drawn as text. `scripts/sim.gd`: the rules. `scripts/brain.gd`: the bots. `scripts/net.gd`: playing with friends. `scripts/online.gd`: the queue, the champion select and what is around them. `scripts/versus.gd`: both sides being shown. `scripts/profile.gd`, `scripts/profile_page.gd`: the profile. `scripts/labours.gd`: the Twelve Labours (not in the menu at the moment), their rules and who stands in for whom (`tests/labours.gd` lets bots try them).
- Your own art and sound: put files in the `art` folder beside the game. `ART_GUIDE.md` lists every name and size.
- Tests: `tools/hands_test.sh` clicks and plays through every screen, `tools/balance.sh 8 3 2` plays 32 bot matches and prints a table, `tools/net_test.sh 40 60 3` plays a host and two guests against each other over a poor connection, `godot --headless --script res://tests/checks.gd` tries every ability.
