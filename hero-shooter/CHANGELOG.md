# Agon changelog

## v0.2.0 (2026-12-23 12:46 UTC): Play with friends
- Play with friends: one person hosts, up to nine join, and bots fill the empty places. Works in King of the Hill and Flashpoint.
- Matches on the same network show up in a list by themselves. Friends elsewhere type the host's address (the host's router has to let UDP port 24545 through, or use a private network such as Tailscale).
- A lobby to pick hero and side, with the host choosing mode, map and how good the bots are. One of each hero per side, and the one tank, two damage, two support rule holds.
- Friends can join a match that is already running and take over from a bot. If someone leaves, a bot takes over from them.
- When you and your killer fall together, the screen says so.

## v0.1.2 (2026-12-23 12:37 UTC): The Houses of Xibalba
- A second Flashpoint map, The Houses of Xibalba: five altars in the test houses of the Popol Vuh (Cold, Jaguar, Dark, Bat and Fire), each with its own coloured torches and a raised rim to fight from.
- Every Flashpoint altar has a name now, shown on screen when it lights and when it is claimed.
- Pick a map next to the hero list, or leave it on Any.

## v0.1.1 (2026-12-23 12:33 UTC): New maps and a practice range
- Every King of the Hill round now has its own map: The Broken Court (Olympus), the Ball Court of Xibalba, and Asphodel, the white meadow of the underworld, each with its own sky and colours.
- Practice range on the title screen: any hero, four enemies to hit (one keeps moving), one hurt friend to heal, and abilities that return fast.
- Fights last longer: all damage is down, and Hun Batz, Ah Puch, Pythia and Thelxi have 225 health.
- Persephone heals more, Atalanta hits harder, Hun Batz's chisel hits a little less.
- Bots pick on the healers less.
- Fixed errors in the on-screen display when a fighter fell.

## v0.1.0 (2026-12-23): first playable
- First person, 5v5, one tank, two damage, two support, against and alongside bots (Easy, Normal, Hard).
- **King of the Hill** on The Broken Court: best of three rounds, 100% to win, overtime.
- **Flashpoint** on The Five Altars: the middle altar first, then the others in random order; first to three. Your side's home moves so both walk about the same distance.
- Thirteen fighters with a full set of abilities, models and hands. Hya's: Hades (tank), Hyacinthus and Hun Batz (damage), Persephone and Ah Puch (support). Extra: Poseidon, Achilles, Polyphemus (tank), Zeus, Atalanta, Medusa (damage), Pythia, Thelxi the Siren (support).
- Hero select with a turning model and ability list, change hero at home or while fallen, scoreboard, kill feed, options with key changes.
- Placeholder sounds made by code; drop your own into art/sounds.
