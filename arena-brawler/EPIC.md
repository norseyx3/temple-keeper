# Playing online through Epic Online Services

Epic's relay carries the game, so nobody opens a port and nobody sees anybody's address. Players need no Epic account.

1. Sign in to the [Epic developer portal](https://dev.epicgames.com/portal), make an organization if you have none, and press "Create Product".
2. Open "Product Settings", then "Clients", and accept the agreements it shows. Press "Add New Client Policy", choose the type **Peer2Peer** and save. Press "Add New Client", give it that policy and save.
3. Copy the five ids from Product Settings: Product ID, Sandbox ID, Deployment ID, Client ID, Client Secret. They go in `epic.cfg`.
4. Get the plugin (EOSG 3.1 or newer) from [the Godot asset store](https://store.godotengine.org/asset/delano-lourenco/epic-online-services-godot-eosg/) or [its releases page](https://github.com/3ddelano/epic-online-services-godot/releases), and run `tools/epic_setup.sh THE.zip`.
5. Release as always. "Casual" then finds players anywhere, and "With friends" hosts through Epic and joins with a room code. Without the ids a release leaves the plugin out.

The queue is an Epic lobby with the mark QUEUE = "casual-VERSION", so only people with the same version meet. The mark is taken off when the match begins.

Without the plugin or with an id missing, the game offers your own relay (`relay/README.md`) and the local network, as before.
`epic.cfg` and the plugin stay out of git. The ids do go into every copy of the game: that is how Epic means it, and the Peer2Peer policy is what limits them.

The code is `scripts/epic.gd`, and it can be copied into another Godot 4 game together with the list of letters in `scripts/relay.gd`.
Tests: `tools/epic_test.sh fails` and `tools/epic_test.sh 25 60 3` use a stand-in and never reach Epic.
A real test needs two computers, because Epic counts two copies on one computer as the same player.
