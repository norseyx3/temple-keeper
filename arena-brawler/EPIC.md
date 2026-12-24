# Playing online through Epic Online Services

Epic's relay carries the game, so nobody opens a port and nobody sees anybody's address. Players need no Epic account.

1. In the [Epic developer portal](https://dev.epicgames.com/portal) create an organization and a product. Under Product Settings, Clients, add a client with a policy of the type **Peer2Peer**.
2. Get the plugin's zip from [its releases page](https://github.com/3ddelano/epic-online-services-godot/releases) and run `tools/epic_setup.sh THE.zip`.
3. Put the five ids from Product Settings in `epic.cfg`.
4. Release as always. The menu "Play with friends" now hosts through Epic and joins with a room code.

Without the plugin or with an id missing, the game offers your own relay (`relay/README.md`) and the local network, as before.
`epic.cfg` and the plugin stay out of git. The ids do go into every copy of the game: that is how Epic means it, and the Peer2Peer policy is what limits them.

The code is `scripts/epic.gd`, and it can be copied into another Godot 4 game together with the list of letters in `scripts/relay.gd`.
Tests: `tools/epic_test.sh fails` and `tools/epic_test.sh 25 60 3` use a stand-in and never reach Epic.
A real test needs two computers, because Epic counts two copies on one computer as the same player.
