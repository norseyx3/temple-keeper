# Playing online with a room code

One player hosts and gets a code of five letters. Friends type it in. Everything goes through a small relay, so nobody
opens a port on a router and no player sees another player's address. Players need no account.

| Piece | What it is |
|---|---|
| `relay/server.py` | The relay. One file, Python 3.9 or newer, nothing to install, one UDP port (24650). |
| `scripts/relay.gd` | The game's side, for Godot 4. Knows nothing about this game. |

## Putting the relay on a server
Any small Linux machine with a public address will do; the smallest size on offer is plenty.

**The short way:** when you make the server, choose Ubuntu and paste the whole of `setup.sh` (made by `tools/relay_setup.sh`) into the box for user data or an initialization script. A few minutes later it is running; then go to step 4.

**By hand:**
1. Copy the two files: `scp server.py hubris-relay.service root@SERVER:`
2. On the server: `mkdir -p /opt/relay && mv server.py /opt/relay/ && mv hubris-relay.service /etc/systemd/system/ && systemctl enable --now hubris-relay`
3. Let UDP port 24650 through the server's firewall, and the provider's if it has one of its own.
4. Put the server's name or address in `const RELAY` in `scripts/net.gd` and release. Before that, anyone can try it by typing the address under "Relay, if you run one" on the Play with friends page.

There is a `Dockerfile` too. On Fly.io a relay must listen on `fly-global-services` and needs its own IPv4 address: `CMD ["python3", "-u", "/server.py", "--bind", "fly-global-services"]`.

## How much it carries
Hubris sends each guest about 17 kB a second, so a full match of six uses about 0.3 GB an hour.
The relay stays out of trouble by itself: it answers nobody with more than they sent, checks that an address is real before it opens a room, limits how much each person may send, closes rooms that go quiet for 20 seconds, and stops anyone who guesses codes. It writes no addresses down. Whoever runs the server can see them, as with any server.

## In another game
Copy `scripts/relay.gd`. The host starts an ENet server as usual and then calls `host(relay, "mygame", port, seats)`; `opened(code)` brings the code. A guest calls `join(relay, "mygame", code)`, and at `joined(port)` connects ENet to `127.0.0.1` at that port. One relay serves any number of games; the name keeps their rooms apart.

## Tests
`python3 tests/relay_test.py` (the rules), `tools/relay_test.sh fails` (what players are told), `tools/relay_test.sh 25 60 3` (a match of three copies of the game, 60 ms each way, 3% lost).
