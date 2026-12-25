# Placeholder art (made by Claude, for Hya to replace)

Delete or overwrite any of these with your own file of the same name. Then the game uses yours.

| File | What it is | Made |
|---|---|---|
| `tiles/trap_spikes.png`, `trap_fire.png`, `trap_boulder.png`, `trap_gaze.png` | The four trap floors | v0.4.318, from the shared-textures thread |
| `ui/panel.png`, `tooltip.png`, `frame.png`, `button*.png`, `tab*.png`, `bar*.png`, `check_on/off.png` | Bronze interface frames, buttons, tabs, bars, tick boxes | v0.4.318, shared-textures thread |
| `ui/icons/` (gold, faith, dig, sell, every room, trap, power and blessing) | 16x16 icons | v0.4.318, shared-textures thread |
| `effects/lightning.png` | Zeus's bolt, 32x256 | v0.4.317 |
| `effects/stone.png` | Statue stone for petrified Tidecallers | v0.4.317 |
| `models/poseidon, siren, tide_raider, tide_priest, harpooner, tide_digger, wall_breaker, hippocamp_rider, tidewyrm .glb` | Claude's Temple Keeper base models for Poseidon's side (made 23 December, sharp style, starting sea colours, animated; the Digger is Hya's Acolyte recoloured). Source: temple-keeper/poseidon_base_models/ | v0.4.346 |
| `models/zeus, hoplite, oracle, archer, cyclops, supplicant, centaur .glb` | Claude's Temple Keeper base models for Zeus's side (made 22 December, sharp style, animated), painted by Claude in flat Zeus colours: cream, bronze, storm blue. Unpainted originals for you: temple-keeper/zeus_base_models/ | v0.4.347 |
| `models/minotaur.glb` | Claude's Minotaur: the Cyclops body with a bull's head, horns and a double axe, flat colours, Cyclops animations. Source: zeus_base_models/painted/minotaur.bbmodel | v0.4.357 |
| `ui/cursor_hand.png`, `ui/cursor_grab.png` | The hand-of-god mouse cursor, open and holding (32x32) | v0.4.363 |
| `ui/icons/hero.png`, `relic_fleece`, `relic_laurel`, `relic_amphora`, `relic_sandals` | Claude's 16x16 icons in the shared-textures palette (tools/make_icons.py, letter by letter) | v0.4.334 |

| `ui/title_bg.png`, `ui/icon.png`, `ui/icons/achievement_*.png` (25) | Title background, window icon, achievement medals | v0.4.320, shared-textures thread |

Still without art: hero and relic cards.

Still shown as code-built shapes (no model yet): all furniture and the pickups. See docs/ART_SPEC.md.

## Code-made effects (no file to replace; tell Claude if you want one changed)

Added for the Dungeon Keeper feel, v0.4.363 to v0.4.383. A model in art/models/ with the furniture's name (olive_tree, altar) replaces the tree and the orb along with their movement.

| Effect | Where it lives | Made |
|---|---|---|
| Wall torch flames that lick and flicker | `shaders/flame.gdshader` | v0.4.381 |
| Swaying Grove tree tops with speckled leaves | `shaders/sway.gdshader` | v0.4.382 |
| Bobbing, pulsing Shrine orbs | `shaders/orb.gdshader` | v0.4.383 |
| Cracks on rock as it is dug, gold glints | `shaders/block.gdshader` | v0.4.371, v0.4.373 |
| Dust in the air, dust puffs, rock chips, claim wash, floating z | `scripts/effects.gd`, `scripts/acolyte.gd`, `scripts/follower.gd` | v0.4.370 to v0.4.380 |
| Dark edges of the view | `scripts/main.gd` (`_add_edge_shade`) | v0.4.372 |

Generated placeholder sounds (made from tones and noise; a file of the same name in art/sounds/ replaces each, see docs/SOUND_SPEC.md): `step` (v0.4.369), `chant`, `rustle`, `drill`, `thwack` (v0.4.377), and the cave hum (v0.4.363, replaced by `ambient.ogg`).
