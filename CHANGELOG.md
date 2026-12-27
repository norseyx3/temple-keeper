# Changelog

Each version is saved as a branch `version/vX.Y.Z` on GitHub and as a zip in the project files.
**v0.3.1 is the last step of the original plan** (level 1 playable start to finish). Everything after it is iteration.

## v0.4.390: Easier drops, quicker pace (iteration)
- **Easier drops (Hya):** while you hold a unit, pointing at the top or side of a wall right next to open floor now drops onto that floor instead of refusing because the wall is in the way. The highlighted tile shows where it will land. The nearest open tile to the cursor wins, within about a tile.
- **Quicker pace (Hya: "now it feels TOO slow compared to before"):** the v0.4.316 slow-down is put back about halfway. Acolytes dig rock in 2.7s (was 3.5), gold in 4.6s (was 6), claim in 2s (was 2.5), fortify in 4s (was 5) and walk faster. Followers arrive more often, research is quicker, levels need 25% less training. Fights: units have 15% extra health (was 30%) and swing 10% slower (was 20%). The first raid comes at 9 minutes (was 12), then every 4m20s (was 5m30s). Poseidon's Throne has 12,000 health (was 16,000). Omens, trials, weather and other interruptions stay as calm as they were.
- Bot check: level 1 took the scripted bot 17 minutes.

## v0.4.389: Prisoners rattle (iteration)
- Prisoners now rattle their bars every so often: a quick shake and a quiet clank when the camera is near the Prison, so you remember they're down there.

## v0.4.388: Stealing looks different (iteration)
- Stealing Poseidon's floor now looks different from claiming bare dirt: a pale scrubbed wash spreads across the tile instead of the golden one, and little sea-blue motes lift off it as the Acolyte works.

## v0.4.387: Coins into the Treasury (iteration)
- When an Acolyte drops off gold at the Treasury, a handful of coins now arcs from their hands onto the pile (more coins for bigger loads), along with the clink and the +gold number.

## v0.4.386: Masonry rises (iteration)
- While Acolytes fortify a rock wall, courses of dressed stone with pale mortar lines now rise up its faces as they work, until it becomes a fortified wall. If they walk off part-way, the half-built masonry goes.

## v0.4.385: Unit shadows (iteration)
- Every unit now has a small stepped, pixel-art shadow on the floor beneath it, so units stand on the ground even in torchlight (which casts no shadows). While you hold a unit, its shadow stays on the floor under the hand, shrinking the higher it is, and shows where it will land, like Dungeon Keeper.

## v0.4.384: Placeholder list (iteration)
- art/PLACEHOLDERS.md now lists the code-made effects and generated sounds added for the Dungeon Keeper feel (torch flames, Grove trees, Shrine orbs, cracks, dust, chips, room work sounds), with where each lives and what replaces it. docs/AI_DISCLOSURE.md lists them too.

## v0.4.383: Shrine orbs float (iteration)
- The orbs on Shrine altars now bob gently and pulse with light, each on its own timer, so the Shrine feels alive. (Claude's placeholder altar: an altar model in art/models/ replaces it.)

## v0.4.382: Grove trees sway (iteration)
- Olive Grove trees now sway gently, each on its own timer, and their leaves have a pixel speckle instead of a flat green ball. (Still Claude's placeholder tree: an olive_tree model in art/models/ replaces it.)

## v0.4.381: Torch flames flicker (iteration)
- Wall torch flames are no longer still balls of light: each one now tapers to a tip, licks upward and sways on its own timer, in stepped bands from pale yellow at the base to orange at the tip.

## v0.4.380: Rock chips (iteration)
- Digging Acolytes now knock a few small chips off the rock with their pickaxe swings, in the block's own colour (gold chips from gold seams). Off at high game speed.

## v0.4.379: Claiming spreads (iteration)
- While an Acolyte claims a tile, a warm golden wash now spreads across it from their side as they work, and the tile turns yours when it reaches the far edge, instead of flipping all at once.

## v0.4.378: Slaps squash (iteration)
- The Divine Prod (right-click your own unit with an empty hand) now has some weight: the unit squashes flat for an instant, then springs back with a wobble, with a few sparks.

## v0.4.377: Rooms sound busy (iteration)
- Rooms now sound busy when the camera is near them: Oracles murmur at the Shrine, leaves rustle and snip in the Grove, practice blows knock in the Barracks and arrows thwack into Range targets. All quiet, only near the middle of the view, and off at high game speed. The sounds are generated placeholders; files named chant, rustle, drill and thwack in art/sounds/ replace them (docs/SOUND_SPEC.md).

## v0.4.376: Drops land with a thump (iteration)
- Units you drop from the hand now fall the last bit to the floor and land in a little puff of dust, instead of appearing on the spot.

## v0.4.375: Sleepers snore (iteration)
- Sleeping followers now give off a small "z" every couple of seconds that drifts up and fades, so you can see at a glance who is resting in the Dormitory.

## v0.4.374: Dust puff on building (iteration)
- Building a room tile now kicks up a low puff of dust that rolls out across the floor, along with the build sound, so new rooms feel set down into the place.

## v0.4.373: Gold glints (iteration)
- Gold and gem seams now glint: every few seconds a few of their brightest pixels flash briefly, so seams catch your eye in the dark, like treasure in Dungeon Keeper. Unexplored seams don't glint.

## v0.4.372: Soft dark edges (iteration)
- In underground levels the edges of the view now fade softly into darkness, so your eye goes to the lit middle, like a lantern-lit cave. Off with Options > Classic camera, and in daylight levels.

## v0.4.371: Rock cracks as it's dug (iteration)
- Rock, gold and walls now crack as Acolytes dig them: pale, jagged lines appear on the block and grow longer and more numerous until it breaks, like Dungeon Keeper. The progress bar above the block is still there.

## v0.4.370: Dust in the air (iteration)
- Faint dust motes drift slowly through the air near the middle of your view in underground biomes, catching the light. It's subtle and easiest to notice in motion.

## v0.4.369: Footsteps (iteration)
- Units near the middle of your view make quiet footsteps on the stone, with a little cave echo. There are a few a second at most, so a crowd patters instead of drumming, and they're off at x2 and x3 speed. Your own `art/sounds/step.ogg` (or step_2, step_3 ... for variety) replaces the generated one.

## v0.4.368: Rooms that glow (iteration)
- Some rooms now light their surroundings near the camera: the Forge's fires flicker orange, the Shrine glows a soft pale blue and Statues of Zeus gleam warm white. Six lights follow whichever of these rooms are closest to the middle of your view, on top of the wall torches.

## v0.4.367: View outline on the minimap (iteration)
- The minimap now outlines exactly what the camera sees (a wedge that turns and grows with the view, like Dungeon Keeper's map) instead of four dots around the centre.

## v0.4.366: Right-click slap (iteration)
- With an empty hand (and Zeus not selected), right-clicking one of your Acolytes or followers slaps it, like Dungeon Keeper's slap. This is the existing Divine Prod: it works and fights 40% harder for 12 s, but stings a little and costs followers some mood. Middle-click and Ctrl+click still work. The F1 help, the hint bar and the README say so.

## v0.4.365: Held units dangle (iteration)
- Units you're holding now dangle from the hand like in Dungeon Keeper: they swing behind when you move the hand fast, and wriggle a little while held. They stand straight again when dropped.

## v0.4.364: No label on bare floor (iteration)
- Hovering your own bare floor no longer shows a "Claimed" label under the hand. Rooms, rock, the Gate, thrones, relics and units still get their labels.
- Checked the new close camera at its furthest zoom: no gaps at the edges of the view.

## v0.4.363: Feel like you're there (iteration)
Hya asked how Dungeon Keeper makes you feel like you're actually there. This release tries all five things that make up that feel:
- **Camera:** the default view is closer and lower (tilted 42° instead of 55°, starting at distance 9 instead of 14), so walls stand up in front of you. The old view is in Options > "Classic camera (higher and further out)".
- **Light:** wall torches now give real, flickering warm light. Twelve lights follow whichever torches are near the middle of your view. Underground temples are darker overall (ambient light 45%, sun 55%), so the torches make pools of light.
- **Sound:** sounds in the world get a soft cave echo, a quiet earth hum plays underneath in underground biomes (your own art/sounds/ambient.ogg replaces it), and water drips come a bit more often.
- **The hand:** the mouse cursor is a pixel hand of god, open while empty and a fist while holding something. It's placeholder art (art/ui/cursor_hand.png and cursor_grab.png).
- **Fog:** unexplored rock is darker (70% instead of 55%), so the unknown reads as solid and dark.

## v0.4.362: No empty-hand line (iteration)
- The panel no longer says "In hand: nothing". The line only appears while you hold something, and it keeps its space, so nothing jumps.

## v0.4.361: Tutorial opens the right tab (iteration)
- Tutorial: steps about rooms open the Rooms tab for you, and the Lightning Bolt step opens the Powers tab.

## v0.4.360: Next goal in the message (iteration)
- "Goal complete" messages now name the next goal too ("Goal complete: Tunnel to the Pilgrim Gate and claim it. Next: Build a Dormitory and a Barracks to attract Hoplites."). The goal line sits in the Temple tab, so you no longer have to switch tabs to see what's next.
- README points to the Temple tab for the goal line.

## v0.4.359: Help matches the tabs (iteration)
- F1 help now matches the tabbed panel: research, the next raid's foresight, the wage bill and prayer answers are all in the Temple tab (it said "the Rooms tab" or "the side panel"). The leftover "Forge (K)" key is gone too.

## v0.4.358: Advisor tips without old keys (iteration)
- Advisor tips no longer mention keys that rooms, traps and powers don't have any more. One tip still read "Gorgon's Gaze (Y, ...)" and "Rolling Boulder ([)", which the clean-up missed. The trap tip now points to the Traps tab, and the Summon tip to the Powers tab.

## v0.4.357: A Minotaur model (iteration)
- The Minotaur in its buried lair has a model now instead of code-built shapes: the Cyclops's heavy body with a bull's head, horns and a double axe, using the Cyclops's animations. It's a placeholder listed in PLACEHOLDERS.md, and the source is in zeus_base_models/painted/minotaur.bbmodel. Every unit in the game now has a model.

## v0.4.356: Warnings stay on screen (iteration)
- When lots happens at once, warnings (raids, attacks, Zeus falling) stay on screen and the oldest ordinary message goes first. Before, a burst of "A Tide Raider is down" or level-ups could push "Your Throne is under attack!" off within a second. Everything is still in the message history.

## v0.4.355: Prayer icon on the Temple tab (iteration)
- While a follower's prayer waits, the Temple tab shows a blinking Faith icon (like Dungeon Keeper's flashing panel buttons). It stops blinking while you're on that tab. The tabs keep their width while it blinks, so nothing jumps.

## v0.4.354: Calmer rock (iteration)
- Uncut rock has about a third as many crystals, spikes and boulders on top, in smaller patches. The map reads calmer and closer to Dungeon Keeper's plain rock, and your temple stands out more.

## v0.4.353: Prayers point to the Temple tab (iteration)
- A follower's prayer now says "Answer it in the Temple tab" (and the Codex says the same) instead of "in the panel", since the panel has tabs now.

## v0.4.352: Prices on the room buttons (iteration)
- Rooms and Traps tabs: the number beside each button is now its price per tile (as in Dungeon Keeper's panel), gold when you can afford a tile and red when you can't. It used to be a bare tile count with no label.
- How many tiles you have of each moved to the button's tooltip ("Treasury: 50 gold a tile. You have 3 tiles.").

## v0.4.351: Powers tab in order (iteration)
- Powers tab: locked powers are listed in the order they unlock (Divine Favor 150, Eagle's Sight 200, Possess 250, Thunderclap 400, Call to Arms 700) instead of a jumbled order.
- Blessings sit one per row, cheapest first, and read like powers: "Bountiful Groves (250 faith)", or "(owned)". Two columns had cut some prices off ("Bountiful Groves 25" was really 250, and Hearth of Olympus showed no price at all).

## v0.4.350: Tidier Followers tab (iteration)
- Followers tab: Acolytes carrying gold no longer split the list ("digging 3, digging (carrying 70 gold) 1" is now "digging 4").
- Kinds you don't have yet are faded, so the ones you do have stand out.

## v0.4.349: Timers in minutes (iteration)
- The Temple tab's timers (next raid, payday, Zeus's return, weather) read as minutes once they pass a minute: "Raid in 11:47" instead of "Raid in 707s". Short ones still read "45s".

## v0.4.348: One raid warning (iteration)
- The "sea stirs" raid warning could show twice in the same second. Now it shows once per raid, however the timer steps.
- J after the raid warning now jumps to Poseidon's temple, where the raid will come from.

## v0.4.347: Zeus's own models (iteration)
- Zeus, Hoplites, Oracles, Archers and Cyclopes now use Temple Keeper's own sharp-style base models instead of the arena brawler's stand-ins. Supplicants and Centaurs get a model for the first time.
- Claude painted them in flat Zeus colours (cream, bronze, storm blue, with a red crest for Hoplites, purple for Oracles and green for Archers). These are placeholders listed in PLACEHOLDERS.md. The unpainted originals for Hya are still in zeus_base_models/, and the painted .bbmodel files are in zeus_base_models/painted/.

## v0.4.346: Poseidon's own models (iteration)
- **Poseidon's side has its own models:** all nine kinds now use the Temple Keeper-style base models made on 23 December, in the sharp style with sea colours and their own walk, work, attack and die animations, instead of the arena brawler stand-ins. That covers Poseidon, Siren, Tide Raider, Tide Priest, Harpooner, Tide Digger (your Acolyte, recoloured), Wall Breaker, Hippocamp Rider and Tidewyrm. The Raider, Digger and Rider had no model at all before.
- Zeus's side keeps the brawler stand-ins for now, because the Temple Keeper base models for it are still unpainted white. art/PLACEHOLDERS.md and docs/AI_DISCLOSURE.md are updated.
- Screenshot tool: `models2` shows all eight Tidecaller kinds, and `models3` shows every follower and Zeus.

## v0.4.345: Acolyte job animations (iteration)
- **Each Acolyte job looks different now (Hya's ask):**
  - **Digging** keeps the pickaxe swing.
  - **Claiming** floor: a slow bow and sway over the tile, with gold glints at their feet.
  - **Stealing** Poseidon's floor: a deeper, faster, more frantic bow, with sea-blue glints.
  - **Fortifying** a wall, or shoring one up under attack: a rhythmic lean and push into the stone, with dust glints on the wall.
- Your Acolyte model can have its own `claim`, `steal` and `fortify` clips. docs/ART_SPEC.md lists them, and any clip you add replaces the pose for that job.
- Screenshot tool: a new `jobs` view shows all four side by side.

## v0.4.344: Tidier side panel (iteration)
- **Tidier side panel (Hya's ask):** only the minimap, gold and Faith stay above the tabs. The tabs are now **Temple, Rooms, Traps, Powers, Followers**.
  - Rooms and traps have separate tabs, each with Sell and Dig.
  - The status lines (Zeus and Throne health, Poseidon's Throne, payday, time, raid, gate, idle Acolytes, weather), prayers, the current goal, research and the Captives order all moved to the Temple tab. The tab reads "Temple !" while a prayer is waiting.
  - The "Tool:" line is gone. The "In hand" line keeps a fixed height, so the panel no longer jumps up and down as lines come and go.
- **No keys for rooms, traps and powers:** they have no hotkeys by default, and the buttons, tutorial, help and messages no longer show them. Anyone who wants them can still set them in Options, Controls. Sell (X), Esc and the camera keys are unchanged. An old keys file's room, trap and power keys are dropped once.

## v0.4.343: Powers announced together (iteration)
- **Powers announced together:** when growing Faith unlocks several powers at once (it happened at minute 7 in a bot game), one message lists them all: "unlocks new powers: Divine Favor (8), Possess (V) and Eagle's Sight (B)". Before, they came as three separate messages.
- Bot check on level 1 with research on: the Shrine discovered rooms between minutes 11 and 19, and the bot won at minute 23.

## v0.4.342: Hand count (iteration)
- **Hand count:** the side panel groups what you're holding and counts it against the limit: "In hand (4/8): 3 Hoplites, Acolyte" instead of "Hoplite, Hoplite, Hoplite, Acolyte".

## v0.4.341: Readable help (iteration)
- **Readable help screen:** the F1 help's single huge Followers paragraph is now four short sections: Followers, Kinds, Moods and pay, and Renown and Heroes. It's tighter and up to date with the payday walk, rising wages and the "Wages!" and "Begging" thoughts.

## v0.4.340: Roster wages (iteration)
- **Roster wages:** the Roster has a Wage column, and its title shows the total ("7 followers, for now. Wages 245 a payday"), so it's easy to see who's eating your gold.
- The Roster sits lower, so on-screen messages no longer cover its title. A low mood shows red again even when it matches the kill count (a small display bug).

## v0.4.339: End stats wording (iteration)
- End screen wording: "Zeus never fell", "Zeus fell once" or "Zeus fell 3 times". v0.4.338 had read "Zeus fell never".

## v0.4.338: Clean end screen (iteration)
- **A clean end screen:** hover text for rooms and floating lines like Zeus's last word no longer show through the Victory and Defeat screens, and the backdrop is a little darker. The stats say "Zeus fell never/once/3 times" instead of "0 time(s)".

## v0.4.337: No payday mid-raid (iteration)
- **No queueing for pay mid-raid:** if raiders are inside your temple when payday comes, or break in while followers are queueing, everyone is paid where they stand. Nobody walks away from a fight to fetch their wages.
- A soft coin clink plays as each follower collects their pay.
- Bot check on level 3: 30 minutes ran with 0 script errors.

## v0.4.336: Wages! over heads (iteration)
- **"Wages!" over their heads:** on payday, followers walking to the Treasury show a little gold "Wages!" thought, so you can see why the Barracks just emptied.

## v0.4.335: Wage bill (iteration)
- **Wage bill in the side panel:** "Payday in 187s (305 gold)" shows what the next payday will cost, now that wages rise with level. It adds "short!" when the Treasury can't cover it, so you can dig more gold, or sacrifice a veteran, before payday comes.
- Bot check on level 1, Gentle: it won at minute 12, with no one unpaid and no one leaving.

## v0.4.334: Relic and Hero icons (iteration)
- **Placeholder icons for the last empty slots:** the four relic cards (Golden Fleece, Laurel of Victory, Amphora of Plenty, Winged Sandals) and the Hero icon now have 16x16 pictures. They use the same palette and dark outline as the shared-textures icons. Every icon the game looks for now has art. They're drawn letter by letter in tools/make_icons.py (which never overwrites a file that's already there) and listed in art/PLACEHOLDERS.md and docs/AI_DISCLOSURE.md.

## v0.4.333: Captives get carried (iteration)
- **Fix: captives get carried again.** Knocked-out raiders almost never reached the Penitentiary. In a level 3 bot game, all 13 died where they fell, because busy Acolytes never looked for them. Now, once a captive has 45 seconds left, the nearest Acolyte drops what it's doing and fetches it, and only one Acolyte goes per captive. Captives also last 75 seconds instead of 40, to match the slower pace. In the same bot game, 14 of 15 were locked up.
  - This bends your job order (dig > claim > fortify > carry) for captives about to die. Normal carrying still comes last.
- "Locked in the Penitentiary" now goes to Message history only. The rest of the README matches the payday walk and rising wages.
- The advisor no longer says "Build a Treasury" when you have one that's full.
- Bot tool: `BOT_CAPTIVES=1` lists captives waiting to be carried.

## v0.4.332: Veterans cost more (iteration)
- **Veterans cost more, like Dungeon Keeper:** a follower's wage rises 20% with every level above 1. A level 3 Oracle wants 56 instead of 40. A big, seasoned army now strains the Treasury, so a sacrifice or two can make good business sense. The wage shows when you hover a follower, and the Codex's Payday entry explains it.
- Bot check on level 1: it won at minute 24, with 0 script errors.

## v0.4.331: Smaller thought words (iteration)
- **Smaller thought words:** "Angry", "Starving", "No bed" and the rest over followers' heads are about half their old size. They still stand out, but no longer cover the followers or the room next to them when you zoom in.

## v0.4.330: Proper plurals (iteration)
- **Proper plurals:** messages say "1 follower has no bed" and "3 followers have no bed" instead of "follower(s)". This covers payday, Call to Arms, the advisor and the prisoner count.

## v0.4.329: Codex: payday and the hand (iteration)
- **Codex:** new entries for Payday (the walk to the Treasury) and The Hand (holds up to 8 things; dropping a follower into a fight stuns foes nearby).
- Bot check on level 3 with 8 Hoplites: it won at minute 26, with 0 script errors.

## v0.4.328: Models for Poseidon's side (iteration)
- **Stand-in models for four of Poseidon's units**, borrowed from the arena brawler: the Tide Priest uses Sequana (a river goddess), the Harpooner uses Charon (the ferryman), the Wall Breaker uses Geb (an earth god), and the Tidewyrm uses Fafnir (a dragon). They're listed in art/PLACEHOLDERS.md and docs/AI_DISCLOSURE.md as stand-ins to replace. Tide Raiders, Diggers, Hippocamp Riders, Minotaurs, Supplicants and Centaurs still use the simple built-in shapes, because nothing in the brawler fits them.
- Screenshot tool: a new `models2` view shows the four.

## v0.4.327: Less chatter in fights (iteration)
- **Less chatter in fights:** Zeus and Poseidon each taunt at most once every 30 seconds. Lines for big moments (Poseidon's last stand, his fall) always play. Before this, a single skirmish could bring "Zeus is under attack", two taunts and "Zeus has fallen" within ten seconds.
- **Deaths in one fight read as one line:** followers of the same kind who die within 8 seconds of each other share a message, which counts up ("A Hoplite has died. There are more where that came from. (x3)") instead of filling the message list.

## v0.4.326: Events take turns (iteration)
- **Events take turns:** Trials of Zeus, prayers and omens never start within 60 seconds of each other, and never while raiders are inside your temple. A delayed one tries again 20 seconds later. Before this, an omen, a trial and a friendship could all land in the same second (it happened at minute 4 in a bot game). Now they come about 80 seconds apart or more.

## v0.4.325: Quieter advisor (iteration)
- **Quieter advisor:** at most one tip every 90 seconds, and the same tip at most once every 5 minutes. Before this, "3 follower(s) can't train" and "2 follower(s) can't train" counted as different tips, so the same advice came back every 15 seconds. Over 20 bot minutes, advisor messages dropped from about 20 to 9.
- A captive dying on the way to the Penitentiary now goes to Message history only.
- Bot tool: `BOT_MESSAGES=1` prints every message from the run, so we can judge how busy a game feels.

## v0.4.324: Calmer numbers (iteration)
- **Calmer floating numbers:** quick hits on the same spot within half a second now add up into one number (two 60s and a 60 make one "180") instead of piling on top of each other. Other numbers nearby (heals, gold) stack neatly above instead of overlapping.

## v0.4.323: Hand holds eight (iteration)
- **The hand holds at most 8 things**, like Dungeon Keeper. Grabbing a ninth shows "Your hand is full (8). Even a god has only so many fingers." Before this you could scoop up the whole army and drop it in one spot, which made fights frantic. Now big moves take a few trips.

## v0.4.322: Payday walk (iteration)
- **Payday walk, like Dungeon Keeper:** on payday your followers down tools and walk to the nearest Treasury tile to collect their wages ("Payday! Your followers down tools and queue at the Treasury. Of course they do."). Each is paid on arrival, with a little "-30" over their head. Anyone who can't get there within 40 seconds (asleep, far away) is paid where they stand. If gold runs out partway, the ones still queuing go unpaid, and one message afterwards says how many. With no Treasury, everyone is paid on the spot as before.
- Bot check on level 1: the win came at minute 29, after a failed first assault.

## v0.4.321: Gold is precious, Poseidon is stronger (iteration)
- **Gold is precious:** each gold tile gives 70 offerings (was 100), so rooms and wages are a real choice, like Dungeon Keeper.
- **Poseidon is stronger:** his temple starts with 6 guards (was 4), the garrison grows to 12 (was 9), and his Throne has 16,000 health (was 10,000). A quick early rush no longer wins. Bot check on level 1: the first assault at 6 minutes broke on his defences, and the bot won on a second push at about minute 22.

## v0.4.320: Title picture and medals (iteration)
- **Title picture, window icon and medals (placeholders):** the title screen now has a pixel-art background (temple columns, braziers and a waterfall), the game window has an icon, and all 25 achievements have medals. These were drawn by the shared-textures thread, are listed in PLACEHOLDERS.md, and your own files with the same names replace them.
- The hint and fastest-win lines on the title screen have a dark outline so they stay readable over the picture.

## v0.4.319: Quieter messages (iteration)
- **Quieter messages, one thing at a time:** at most 4 messages show at once (was 6), and the same message again soon after is counted ("... (x3)") instead of stacking up. Minor news (level-ups, new friendships, wages paid on time) now goes only to Message history in the pause menu. Level-ups still show their sparks over the follower.

## v0.4.318: Framed interface and icons (iteration)
- **Framed interface and icons (placeholders):** the side panel, buttons, tabs, bars, tooltips, minimap frame and tick boxes now have bronze pixel frames, and every room, trap, power, blessing and resource has a 16x16 icon. The four trap floors are replaced with better ones in the colours of your zeus_floor. All of it was drawn by the shared-textures thread, nothing of yours is replaced, and it's all listed in PLACEHOLDERS.md and AI_DISCLOSURE.md. Save your own picture under the same name to replace any of it.
- Buttons have a little less padding above and below, so the framed side panel still fits on screen. The Sell button now reads "X Sell" (hover it for "half back").

## v0.4.317: Placeholders and more models (iteration)
- **Placeholder art, with a list:** the four trap floors (Spikes, Greek Fire, Rolling Boulder, Gorgon's Gaze) had only flat colours. Now they have simple pixel floors made by Claude. Zeus's lightning bolt and the stone of petrified Tidecallers got placeholder pictures too. Every placeholder and stand-in is listed in `art/PLACEHOLDERS.md` (also in the project files), so you know what to replace. Drop your own file with the same name over it. AI_DISCLOSURE.md lists them as Claude-made.
- **More stand-in models from the arena brawler:** Oracles use Pythia, Archers use Atalanta, and Hoplites use Patroclus.

## v0.4.316: Dungeon Keeper pace (iteration)
Hya: "the game should be closer in pace to Dungeon Keeper. Right now it's really fast", and "hectic sometimes".
- **Slower build-up:** Acolytes dig rock in 3.5s (was 2), gold in 6s (was 3.5), claim in 2.5s (was 1.5), fortify in 5s (was 3), and walk a little slower. Followers come half as often. Shrine research is 40% slower, and every follower level needs twice the training.
- **Later, rarer raids:** the first raid comes at 12 minutes (was 5), then every 5.5 minutes (was 3), never closer than 3m20s (was 1m40s). Poseidon's garrison grows more slowly, and his Throne has 10,000 health (was 4,000).
- **Calmer fights:** every unit has 30% more health and swings 20% slower, and units walk 15% slower, so fights last longer and are easier to follow.
- **Fewer interruptions:** omens, weather, the gods' trials, prayers, paydays, Gate gifts and new friendships all come much less often.
- **New models:** Zeus, Poseidon, the Sirens and the Cyclopes now use the models made for the arena brawler (Polyphemus stands in for the Cyclopes). They're stand-ins you can replace, noted in ART_SPEC.md.
- Bot check: level 1 now takes the scripted bot about 16 minutes (was 7). A person will take longer. Level 3 ran 25 minutes.

## v0.4.315: No peeking, part 2 (iteration)
- **No peeking, part 2 (bug fix, reported by Hya):** the Shift-drag rectangle preview (and the single-tile hover highlight) drew hidden open spaces at floor level instead of on top of the rock, which gave them away. They now highlight exactly like rock.

## v0.4.314: No peeking (iteration)
- **No peeking (bug fix, reported by Hya):** you could find hidden caves, lairs and pockets by marking the whole map to dig and seeing which tiles refused the mark. Now an unexplored open space takes a dig mark exactly like rock, and the cursor treats it as rock too, so marking gives nothing away. When your tunnels reach the space and it's revealed, the leftover marks just disappear.

## v0.4.313: Meat shield (iteration)
- **Meat shield:** a follower standing right beside Zeus now takes 30% of every blow meant for him, sometimes with a complaint ("Why always me?!", "Honoured... ow..."). Walking Zeus into a fight with an escort keeps him alive longer, at their expense. F1 help explains it. (L3 bot test still wins at minute 9.)
- Note: there is no v0.4.311. I skipped the number by mistake.

## v0.4.312: Zeus shrugs (iteration)
- **Zeus shrugs:** with "Gods speak" on, Zeus sometimes comments when a follower dies ("Plenty more where that came from.", "Was that one important? No? Good.") and always when you sacrifice one ("Your service is noted. Briefly."). These are new voice lines you can record in the Sound Test, and they're listed in SOUND_SPEC.md (`zeus_fodder_1-3`, `zeus_sacrifice_1-3`).

## v0.4.310: A eulogy, of sorts (iteration)
- **A eulogy, of sorts:** if you lost or sacrificed followers, the end screen says so in Zeus's voice: "12 followers gave their lives this level. Zeus has already forgotten them." or "In memory of 12 followers, whose names nobody wrote down."

## v0.4.309: Nothing Personal (iteration)
- **New achievement, Nothing Personal (25 in all):** sacrifice 5 of your own followers in one level. Icon slot `achievement_sacrifice` is listed in ART_SPEC.md.
- **Codex:** a Sacrifice entry under Followers.

## v0.4.308: More of Zeus's voice (iteration)
- **More of Zeus's voice:** payday ("Wages paid. They'll only spend it on olives."), unpaid followers ("Faith should be its own reward, but apparently not."), brawls ("Entertaining, but feed, house and pay them...") and the N key's "nobody needs anything" ("All your followers are content. Suspicious.") now speak with Zeus's attitude.

## v0.4.307: Yelps (iteration)
- **Yelps:** followers and Acolytes sometimes yelp when you pick them up ("Wheee!", "Not again!", "Mind the ceiling!"). Prodding gets a random protest ("Ow!", "I'm going, I'm going!"), and a follower hurled into Tidecallers shouts on landing ("Fodder away!", "Special delivery!"). The lines are part of Zeus's attitude, so another god can have their own.

## v0.4.306: Sacrifice (iteration)
- **Sacrifice your followers:** pick up one of your followers and press **X** (the Sell key) to cash them in for Faith: 40 per level, so seasoned ones are worth more. A bolt of lightning strikes by Zeus, and everyone else's mood dips a little as they pretend not to notice. In Zeus's voice: "A Hoplite is offered up to Zeus. It was that or a raise." The side panel shows the price while you hold one, and F1 help explains it.

## v0.4.305: Zeus doesn't care (iteration)
Hya's direction: the player is a god and sees followers as fodder, in a funny way.
- **No more names:** ordinary followers are just "a Hoplite" again. Zeus can't be bothered to learn names. Renaming (F2) and the Rename buttons are gone. The Roster lists followers by kind, level, kills and mood only. Only Heroes keep their grand names, and the end screen lists just the **Fallen Heroes**.
- **Callous messages:** deaths, desertions, arrivals, level-ups, mourning and friendships are now announced in Zeus's voice, e.g. "A Hoplite is dead. Someone sweep that up.", "A new Archer arrives, full of hope. Adorable.", "An Oracle reached level 3. Slightly less disposable."
- **Each god has an attitude:** the voice is set per god (Zeus = callous), so a kinder god added later can talk about followers differently.
- **Wishes are now prayers, and they cost you:** every few minutes a follower prays for a feast (150 gold: everyone fed), healing (100 Faith: everyone healed), courage (120 Faith: everyone gets Divine Favor for 20s) or a pay rise (200 gold: a big mood boost). Press **Answer** in the side panel to pay, or **Ignore** it, and the one who prayed sulks a little. "Begging" shows over their head. No more free Faith for granting them. The Codex and F1 help are updated, and the achievement is now "Answer 3 prayers in one level".
- Messages now say "an Oracle", not "a Oracle".

## v0.4.304: Roster (iteration)
- **Roster:** a new button at the bottom of the Followers tab opens a list of every follower by name, with their level, kills, mood (red when angry) and friend, sorted strongest first. Click a name to move the camera to them, or click **Rename** to rename them. Hover a name to see their quirk.

## v0.4.303: More wishes, Codex entries (iteration)
- **More kinds of wish:** a follower may now wish to be fed an olive from your own hand (pick one up from the Grove and right-click it onto them), or to train and gain a level.
- **Codex:** new entries for Names, Friends and Wishes under Followers, with their numbers.

## v0.4.302: Two new achievements (iteration)
- **Two new achievements (24 in all):** *Answered Prayers* for granting 3 wishes in one level, and *Kindred Spirits* for having 3 pairs of friends at once. Icon slots `achievement_wishes` and `achievement_friends` are listed in ART_SPEC.md.

## v0.4.301: Find the wish (iteration)
- **Find the wish:** the follower who made a wish shows a pink **Wish** over their head, and clicking the wish line in the side panel moves the camera to them. N (next follower in need) finds them too.

## v0.4.300: Wishes (iteration)
- **Wishes:** every few minutes (once you have 3 followers) one of them makes a wish, shown in the side panel with a countdown: a visit from Zeus, 300 more gold in the Treasury, 4 more tiles of Olive Grove, or a new Statue. Grant it within 3 minutes and they're overjoyed, every follower's mood rises, and you get +60 Faith. If not, the wish just fades with no penalty. F1 help explains it.
- The side panel's status lines now wrap instead of running off the edge.

## v0.4.299: Friendships (iteration)
- **Friendships:** followers who spend time close together may become friends ("Nikias the Hoplite and Theano the Oracle have become friends."). Near each other their mood rises a little. If one dies, the other mourns (a mood drop) but swears vengeance and fights with Divine Favor for 12 seconds. Hover a follower to see their friend. Friends are kept in saves, and F1 help explains it.

## v0.4.298: Rename followers (iteration)
- **Rename followers:** point at a follower and press **F2** to give them your own name (name them after your friends!). Enter keeps it, Esc cancels. Heroes can be renamed too and stay Heroes. The camera doesn't move while you type. Kept in saves. Listed in F1 help.
- The old F2 "summon a free Acolyte" debug key is gone from the game (it was a cheat left in by mistake).

## v0.4.297: Names in messages (iteration)
- **Names in messages:** messages now say who: "Theano the Oracle reached level 3.", "Nikias the Hoplite has come through the Pilgrim Gate.", "The Cyclopes forged Bronze Arms for Gorgo the Archer.", possessing, omens and Hero promotions too.
- A Supplicant who takes up a calling keeps their name, kills and quirk ("Euphro, a devoted Supplicant, has become a Hoplite.").

## v0.4.296: Remembered (iteration)
- **Remembered:** the end screen now lists the followers who died that level by name ("Remembered: Nikias the Hoplite, Theano the Oracle ..."), up to six and then "and N more". Kept in saves.
- The Honours line no longer repeats the follower's kind now that they have names.

## v0.4.295: Followers have names (iteration)
- **Followers have names:** every follower now arrives with a Greek name, like *Nikias the Hoplite* or *Theano the Oracle*. No two share a name until all 60 are used. You see it when you hover or pick one up, and the messages say who left or died ("Nikias the Hoplite has died."). Names are kept in saves. Heroes still get their grand hero names.

## v0.4.294: Delete a recording (iteration)
- **Delete a recording:** every sound and voice line in the Sound Test now has an **x** button. Click it twice to delete your recording, and the stand-in (or your older file) plays again. Only .wav files can be deleted this way, so a file you made elsewhere as .ogg or .mp3 is safe.
- The Sound Test no longer scrolls sideways: long voice lines wrap instead. Voice lines you haven't recorded say "not yet", and the note at the top explains Rec and x.

## v0.4.293: Record voice lines (iteration)
- **Record voice lines in the game:** the Sound Test now lists every spoken line (Poseidon's taunts, Zeus's lines and the tutorial steps) with the words to read. Click **Rec**, read it into your microphone, click **Stop** (20 seconds at most). It's saved as `art/voice/<name>.wav` and used in the game from then on. Press **Play** to hear what you recorded.

## v0.4.292: Record sounds in the game (iteration)
- **Record sounds in the game:** the Sound Test (title screen) now has a red **Rec** button beside every sound. Click it, make the sound into your microphone, click **Stop** (6 seconds at most), and it's saved straight away as `art/sounds/<name>.wav` and used from then on, no restart needed. Recording only silence keeps the old sound. In an exported build the file goes to your user folder instead. SOUND_SPEC.md explains it.

## v0.4.291: Test fix for quirks (iteration)
- Fix (tests only): v0.4.290 went out with one failing test, because a follower's random quirk (Brave) nudged a number the test checks exactly. Tests now turn quirks off, with their own test that quirks still roll. The game itself was fine. The release script now refuses to publish unless the last test run passed.

## v0.4.290: Pick-up voice slots (iteration)
- **Pick-up voice slots:** each unit can now have a sound for being grabbed by the hand and for landing again: `art/sounds/<unit>_pick.ogg` (a yelp, a "whoa!") and `<unit>_land.ogg`, e.g. `acolyte_pick.ogg`. Silent until Hya records them. SOUND_SPEC.md lists the new events.

## v0.4.289: Raid repelled cheer (iteration)
- **Raid repelled cheer:** when you beat back a raid, every follower who isn't still fighting gives a little hop of joy, as they do on victory.

## v0.4.288: Save on leave (iteration)
- **Save on leave:** closing the game window or going back to the title screen in the middle of a level now autosaves first, so "Continue saved game" picks up exactly where you left off. (Not after a win or loss, or in LAN games.)

## v0.4.287: Zoom toward the mouse (iteration)
- **Zoom toward the mouse:** the mouse wheel now zooms toward whatever is under the cursor (like a map app), so you can dive straight into a spot. "Zoom toward the mouse" in Options (Camera) switches back to zooming on the middle of the screen.

## v0.4.286: Two new omens (iteration)
- **Two new omens:** "a shower of gold" (Zeus drops a few piles of gold on your floor for the Acolytes to gather) and the bad omen "the sun darkens" (for a minute followers' mood sinks a little faster, except near a Statue of Zeus).
- Fix: the raid warning added in v0.4.271 doubled one the game already had (15 seconds ahead, with a note when the temple is unguarded). The extra one is gone.

## v0.4.285: Restart level (iteration)
- **Restart level:** the pause menu has a "Restart level" button that starts the same level over (same map, biome, challenge or seed). It asks for a second click within 3 seconds, so a slip of the mouse can't throw a game away.

## v0.4.284: Game clock (iteration)
- **Game clock:** the side panel now shows how long the level has run (minutes:seconds, game time) next to Payday, handy for challenges, Today's temple and chasing fastest wins.

## v0.4.283: AI disclosure update (iteration)
- **AI disclosure update:** `docs/AI_DISCLOSURE.md` (and the copy in project files) now counts all 32 code-made placeholder sounds and lists the effects drawn by code (lightning, sparks, glints, statue stone, danger glow), noting which of Hya's files replace them.

## v0.4.282: Gold glints (iteration)
- **Gold glints:** gold seams near where you're looking now twinkle now and then with a small star of light (orichalcum in blue-green), so they catch the eye in dark rock, as the tutorial promises.

## v0.4.281: Follower quirks (iteration)
- **Follower quirks:** about half of new followers now arrive with one quirk that gives them a little personality: Brave (hits 10% harder), Swift (walks 10% faster), Hardy (tires 30% slower), Cheerful (loses mood 40% slower), Glutton (gets hungry 40% faster) or Grumpy (loses mood 40% faster). Hover a follower to see theirs; saves keep them, and the Codex lists them all.

## v0.4.280: Relic cards (iteration)
- **Relic cards:** finding a relic now slides in a card with its name and what it did, alongside the message. Each relic can show Hya's icon (`relic_fleece`, `relic_laurel`, `relic_amphora`, `relic_sandals` in `art/ui/icons/`, listed in ART_SPEC.md and Art check).

## v0.4.279: Follow Zeus (iteration)
- **Follow Zeus:** press Z (Select Zeus) a second time and the camera glides after him as he moves, handy when he leads a march. Panning, dragging the view, clicking the minimap or jumping elsewhere stops it. Listed in the F1 help.

## v0.4.278: Gorgon statues (iteration)
- **Gorgon statues:** a Tidecaller turned to stone by the Gorgon's Gaze now stays where it stood as a pale stone statue of itself, instead of being flung away like a normal death (up to 24 statues at once; the oldest crumble). No more "1000000" damage number over it either. A new slot, `art/effects/stone.png`, textures the statues with Hya's own stone. ART_SPEC.md and Art check list it.

## v0.4.277: Lightning art slot (iteration)
- **Lightning art slot:** Zeus's lightning bolt can now use Hya's own picture: `art/effects/lightning.png`, a tall thin image (32x256 is a good start) that the game stands 9 tiles high, always facing the camera, and fades out with the flash of light. Without it the glowing code-built bolt stays. ART_SPEC.md has a new "Effects" section.

## v0.4.276: Art check additions (iteration)
- **Art check:** the title screen's Art check now also lists the new big-piece model slots (both Thrones and the Pilgrim Gate) and all 22 achievement icons, each showing whether Hya's file is in.

## v0.4.275: Challenge maps (iteration)
- **Challenge maps:** the Map Builder has a new Rules picker, so a custom map can be played with a challenge's rules (Hold the Line, Empty Coffers, Thunder Run, Glass Throne or Rising Tide). It's saved in the map file as `rules: <id>`, so friends who open the map get the same challenge. MAP_BUILDER.md explains it.

## v0.4.274: Leap timer (iteration)
- **Leap timer:** the side panel now shows whether Zeus's Lightning Leap (Shift+right-click) is ready, or how many seconds until it is, next to his health.

## v0.4.273: Controller notice (iteration)
- **Controller notice:** plugging in a controller now shows its name and the basic buttons (in game as a message, on the title screen as a card), and unplugging it says so too.

## v0.4.272: Victory cheer (iteration)
- **Victory cheer:** when you win, Zeus, your followers and your Acolytes hop for joy a few times (each a little out of step), behind the victory screen.

## v0.4.271: Raid warning (iteration)
- **Raid warning:** from the second raid on, a message warns you 15 seconds before a raid sets out, so you have time to pull followers back or get Zeus home.

## v0.4.270: Idle Acolyte nudge (iteration)
- **Idle Acolytes:** when any of your Acolytes truly have nothing to do (no digging, claiming, fortifying or carrying left), the side panel says how many are idle, as a nudge to mark more rock.

## v0.4.269: Today's temple (iteration)
- **Today's temple:** the Challenges screen now starts with a random map that's the same all day (its seed is the date). Your win time for the day is kept, so you can compare with friends playing the same map.

## v0.4.268: Hover ring (iteration)
- **Hover ring:** a thin ring now shows on the floor under whoever the mouse is over, gold for your own people and red for foes (orange with the colour-blind option), so you can see what a click will pick up or attack in a crowd.

## v0.4.267: Challenge achievements (iteration)
- **Challenge achievements:** "Tested by the Gods" for winning any challenge and "Favoured of Olympus" for winning all five (22 achievements now). Icon names `achievement_challenger` and `achievement_all_challenges` are in ART_SPEC.md.
- Test bot: `BOT_CHALLENGE=<id>` plays a challenge. It won Hold the Line and Glass Throne with no errors.

## v0.4.266: Challenges (iteration)
- **Challenges:** a new Challenges button on the title screen (beside New game and Tutorial) with five one-off games on the first temple, each changing the rules:
  - **Hold the Line:** raids every 75 seconds from the start; keep your Throne standing for 12 minutes.
  - **Empty Coffers:** start with no gold and only 200 Faith.
  - **Thunder Run:** break Poseidon's Throne within 15 minutes, or lose.
  - **Glass Throne:** your Throne has only 400 health.
  - **Rising Tide:** every Tidecaller is 50% tougher and hits 50% harder.
  The side panel shows the time left where it matters, saves remember the challenge, and your fastest win of each is kept on the Challenges screen.

## v0.4.265: Hero cards (iteration)
- **Hero cards:** when a follower reaches the top level and becomes a named Hero, a card slides in at the top right with their new name, and a golden ring spreads out from them. The card shows Hya's `hero` icon once there is one (`art/ui/icons/hero.png`, listed in ART_SPEC.md).

## v0.4.264: Cave ambience (iteration)
- **Cave ambience:** quiet water drops now fall now and then somewhere near where you're looking (caves, snow and underwater levels). There's a new `drip` sound slot, and a looping background slot: `art/sounds/ambient.ogg`, or `ambient_<biome>.ogg` for one biome. Both are in the Sound Test and SOUND_SPEC.md.

## v0.4.263: Follower kills and honours (iteration)
- **Kill counts and honours:** each follower now counts the foes they finish off (shown when you hover them, and kept in saves). The win/lose screen names your three deadliest followers under "Honours".
- Checked: the test bot played levels 1, 3, 6, 9 and 12 for 8 minutes each with no script errors.

## v0.4.262: Easier-to-read help (iteration)
- **Easier-to-read help:** the F1 guide now leaves a gap between topics and shows each topic name in gold, and points to the Codex for exact numbers.

## v0.4.261: Solid menu windows (iteration)
- **Solid menu windows:** every pop-up window (pause menu, help, save slots, achievements and the rest) now has a solid dark background with a bronze edge until Hya's `panel.png` exists, so text over the busy game view stays easy to read.

## v0.4.260: Tidier Options (iteration)
- **Tidier Options:** the Options window is now grouped under headings (Sound, Display, Camera, Game, Accessibility) and has a solid background, so the game behind no longer shows through the text. Hya's `panel.png` still replaces the background when it exists.

## v0.4.259: Colour-blind option (iteration)
- **Colour-blind friendly option:** shows your people as blue and foes as orange on the minimap, and health bars go from blue (healthy) to orange (hurt) instead of green to red. Off by default.

## v0.4.258: Reduce flashing option (iteration)
- **Reduce flashing:** a new option for players sensitive to flashing light. Lightning (yours and the storm's) glows much less brightly and fades more slowly, the red Throne-danger glow stays steady instead of pulsing, and the minimap's event marker stays lit instead of blinking. Screen shake keeps its own option.

## v0.4.257: Codex (iteration)
- **Codex:** a new Codex (title screen, and the pause menu in game) lists every follower, Tidecaller, room, trap and power with its numbers (health, damage, reach, swing speed, wages, costs, keys) and a short note on what it does. The numbers are read from the game's settings, so they stay right after balance changes. Tidecaller numbers are for temple level 1 on Normal; they get tougher on later levels.

## v0.4.256: Message history (iteration)
- **Message history:** the pause menu has a new "Message history" button that lists every message of the game so far (up to the last 300), each with the game time it happened, in its own colour. It opens scrolled to the newest. Handy when a message vanished before you could read it.
- Test bot: after 15 minutes it now attacks with half its usual escort, so later levels get tested too (level 5: it marches with 9 Hoplites and loses, so the later levels are as hard as planned).

## v0.4.255: Zeus answers back (iteration)
- **Zeus answers back:** Zeus now has his own lines too, when he returns after falling, when he levels up, when he slays Poseidon for good and when you win. Each can be recorded as `art/voice/zeus_<event>_<n>.ogg` (table in SOUND_SPEC.md). The option is now called "Gods speak" and turns both gods' lines off.

## v0.4.254: Throne and Gate model slots (iteration)
- **Throne and Gate model slots:** the last big pieces built only from code can now take Hya's 3D models: `art/models/zeus_throne.glb`, `poseidon_throne.glb` and `pilgrim_gate.glb`. A model replaces the code shapes, while the lights and the Gate's glowing pit stay. When a Throne breaks, its model tips over. ART_SPEC.md "Big pieces" gives the sizes.

## v0.4.253: Level-up sparks (iteration)
- **Level-up sparks:** when a follower levels up, a ring of golden sparks rises around them with a glowing ring on the floor, next to the "Level N!" text. Zeus gets a pale blue version when he grows mightier.

## v0.4.252: Undo dig marks (iteration)
- **Undo dig marks:** Ctrl+Z takes back your last dig-marking drag (paint or rectangle), marking or unmarking those tiles as they were. Press it again to go further back, up to 20 drags. Rooms and selling aren't undone, since those cost or refund gold.

## v0.4.251: Poseidon voice slots (iteration)
- **Poseidon voice slots:** each of Poseidon's lines can now have a recording. Save it as `art/voice/poseidon_<event>_<n>.ogg` and it plays along with the text. SOUND_SPEC.md has a table of every file name and its line, ready to record.

## v0.4.250: Poseidon taunts (iteration)
- **Poseidon taunts you:** your rival now has a voice in the message log (and over his head when he's on screen) at big moments: when a raid sets out, when you repel one, when either god falls, when your Throne drops below half, and when he calls his last stand. All lines are original. Turn it off with "Poseidon taunts you" in Options. Voice-over could later replace the text (see SOUND_SPEC.md).

## v0.4.249: Health bars on demand (iteration)
- **Health bars on demand:** hold Alt to see every unit's health bar, not just the hurt ones, so you can size up a fight at a glance. There's also an "Always show health bars" option in Options. (Alt+click still pings the map.)

## v0.4.248: Off-screen fight alerts (iteration)
- **Fights you can't see:** when one of your Acolytes, followers or Zeus is hit somewhere away from where the camera is looking, you get an alarm and a message ("Your followers are under attack! (J to look)"), and the minimap flashes the spot. At most once every 25 seconds, so a long battle doesn't spam it. Fights on screen stay quiet.

## v0.4.247: Camera bookmarks (iteration)
- **Camera bookmarks:** press Ctrl+F6, Ctrl+F7 or Ctrl+F8 to remember where the camera is (position, turn and zoom), then F6, F7 or F8 to jump straight back. Good for flicking between the Throne, the Gate and the front line. Listed in the F1 help.

## v0.4.246: Send Zeus from the minimap (iteration)
- **Send Zeus from the minimap:** right-click a spot on the minimap and Zeus walks there (followers near him fall in behind, as usual). Handy for answering a raid on the far side of the temple without scrolling there first. Left-click still moves the camera.

## v0.4.245: UI art fixes (iteration)
- **UI art fixes** (found while writing the UI art guide):
  - Hya's `bar_fill.png` now shows on the Offerings bar; before, a flat gold fill always covered it.
  - `frame.png` now frames the minimap (it was listed but never loaded).
  - The `gold` and `faith` icons beside the numbers now scale by whole numbers, so a 16x16 icon stays crisp at 16 and a 24x24 shows at 24.
  - ART_SPEC.md now says small frames keep a thinner border (5 px on 24x16 buttons, 2 px on 16x8 bars) and lists `frame.png`.

## v0.4.244: Level chart (iteration)
- **Level chart:** the win/lose screen now shows a small line chart of how many followers you had and how many Tidecallers were on the map over the level (sampled every 30 seconds), so you can see when a raid turned the tide. Levels shorter than a minute skip it.

## v0.4.243: Throne danger glow (iteration)
- **Throne in danger:** when your Throne drops below 35% health, a red glow pulses at the edges of the screen, stronger the lower it gets, so you notice even while busy elsewhere. It fades out once the Throne is safe again (it can't be repaired, so it stays while the Throne is low). Screenshot mode `danger`.

## v0.4.242: Achievement cards (iteration)
- **Achievement cards:** unlocking an achievement now slides in a card at the top right for a few seconds, with its name in the title font, what it was for, and Hya's achievement icon once there is one (`art/ui/icons/achievement_<id>.png`). The message log still notes it too.

## v0.4.241: Cave bats (iteration)
- **Cave bats:** a few bats flit about bare dug tunnels (unclaimed dirt floor), for some life in the dark. They scatter when a unit comes near, and drift away after a while or once the tunnel is claimed. They're only for looks: they don't fight or block anything. None in the underwater level.
- Tools: the balance bot now prints how long each frame took, to watch performance. A 10-minute level 3 game ran at 2 to 4.5 ms of game logic per frame.

## v0.4.240: Continue picks the newest save (iteration)
- **Continue** on the title screen and **F9** now load the newest save of all: quicksave, autosave or any of the five slots.

## v0.4.239: Save slots (iteration)
- **Save slots:** the pause menu has "Save to a slot..." and "Load a slot...", with five slots besides the quicksave (F5/F9) and the autosave. Each slot shows the level (or "custom map"), minutes played and when it was saved. Empty slots can't be loaded.

## v0.4.238: Gamepad controls (iteration)
- **Gamepad controls (for Steam Deck and controllers):** the pad drives the mouse, so every screen works with it.
  - Left stick moves the cursor (gently at first, faster the further you push). A is left click, B is right click, and holding either while moving drags, so digging, rectangles, sliders and map-dragging all work.
  - Right stick pans the camera, LB/RB zoom, and LT/RT turn the camera.
  - Start pauses, Back shows the help, X selects Zeus, Y jumps to the latest event.
  - Keyboard and mouse keep working alongside it. Listed in the F1 help.
- Not yet tried on a real controller, only in tests: please tell Claude if anything feels off.

## v0.4.237: Claim and fortify feedback (iteration)
- **Claiming:** a tile flashes gold for half a second as an Acolyte claims it, so you can see your temple spread.
- **Fortifying:** golden motes drift up a wall when an Acolyte finishes fortifying it.

## v0.4.236: Rubble when digging (iteration)
- **Digging feedback:** when Acolytes break a block, chunks in the block's colour (grey rock, gold, orichalcum) burst out and tumble, and a soft puff of dust rises. Screenshot mode `rubble`.

## v0.4.235: Pause when a raid sets out (iteration)
- **Options:** "Pause when a raid sets out" (off by default). When a Tidecaller raid leaves Poseidon's temple, the game pauses so you can plan. Press Space to carry on.

## v0.4.234: Photo mode (iteration)
- **Photo mode (F10):** hides the whole interface and pauses the game so you can line up a clean shot for Steam or a trailer. The camera still pans (right-drag or keys), turns and zooms. F12 saves the picture, and F10 or Esc brings everything back. Listed in the F1 help.

## v0.4.233: Two achievements for flinging (iteration)
- **New achievements (now 20):** "Strike!" (knock down 3 Tidecallers with one flung body) and "Far Flung" (send a Tidecaller flying 6 tiles). Their icon names are in the art guide.

## v0.4.232: VSync, Show FPS, visible tick boxes (iteration)
- **Options:** "VSync" (on by default) and "Show FPS", which puts a frames-per-second readout in the top-right corner, on every screen.
- **Fix:** unticked boxes in Options were nearly invisible on the dark panel. Until Hya draws `check_on`/`check_off`, the game draws plain boxes with a light outline and a gold tick.

## v0.4.231: Hit sparks (iteration)
- **Hit sparks:** every blow throws a small burst of sparks off the unit it hits, away from the attacker. Bigger hits throw more sparks, faster (4 for a scratch, up to 28 for a blow worth a unit's whole health). Hits with no attacker (traps, weather) don't spark.

## v0.4.230: Die clips with Ragdolls off (iteration)
- **With Ragdolls switched off**, a unit with a model now plays its own `die` animation where it fell, lies there for a few seconds and sinks away, instead of vanishing on the spot. Units still made of code shapes vanish as before.

## v0.4.229: Pickup model slots, art guide refresh (iteration)
- **Pickups take models:** `art/models/olive.glb` (golden olives use it bigger and glowing), `spoils.glb` (what slain raiders drop) and `gold_pile.glb` (the Treasury's gold, stretched taller as it fills) replace the code shapes. The Art check lists them.
- **Art guide refresh:** "What to draw next" now shows what's done (all rooms, Poseidon's tiles, logo, Acolyte) and what's left (traps, UI pieces, title background and icon, painting the Zeus base models). "Coming later" no longer claims units can't take models.

## v0.4.228: Heavy hits shove units back (iteration)
- **Knockback:** a heavy blow that doesn't kill shoves the unit back a little, up to about 0.4 tiles for a hit worth half its health. Light hits do nothing, and walls stop the shove. It goes with the "Ragdolls" option. Bot check: level 3 still won at minute 9.

## v0.4.227: Screen shake (iteration)
- **Screen shake:** the view shakes on Lightning strikes, thunderstorm bolts, big finishing blows (the ones that send bodies flying) and hits on your Throne (gently, scaled by the damage). Things far from where you're looking shake it less or not at all. It fades out in well under a second.
- **Options:** "Screen shake" tick box to turn it off.

## v0.4.226: Bodies bowl over their friends (iteration)
- **Bodies bowl over their friends:** a body flung hard (by Lightning, a Cyclops or a big Zeus hit) knocks down units of its own side in its path. They're stunned for 0.8 seconds and take a little damage, more the faster the body flies. Blasting the front raider of a pack into the ones behind now buys you a moment.
- **Options:** new "Ragdolls" tick box (on by default) to switch the flying bodies off.

## v0.4.225: AI content list for Steam (iteration)
- **New: docs/AI_DISCLOSURE.md**, the list Steam's AI disclosure needs: what Claude wrote (all code), what's built by code (shapes, particles, recolours), the art files Claude generated (gate marble and columns, prop grit, bridge, tile variants, room fills, the Acolyte model), Hya's art that Claude touched up and how, and the code-generated stand-in sounds and music. Ends with suggested wording for the Steam form. Two items are marked to check with Hya. A copy is in the project files.

## v0.4.224: Hya's Acolyte model in the game (iteration)
- **Hya's Acolyte model** (the sharpened version made with the Blockbench thread) is now in the game as `art/models/acolyte.glb`. Every Acolyte uses it, with its idle, walk, work, attack and die animations, ragdoll limbs included. To go back to the old shapes, delete that one file.

## v0.4.223: Fix: first model of a kind collapsed (iteration)
- **Fix (models):** the first unit of each kind with a 3D model, which always includes Zeus, could collapse into a lump: parts with a pivot jumped to the middle. The rest-pose clip from v0.4.222 was added too late for that first unit. It's now built once when the model loads, before any unit uses it. Every unit's animation player also uses it now, not just the first. Found and patched by the Blockbench thread while testing the 8 Zeus base models; a new test spawns the first unit of a kind, runs it through walk, idle and work, and checks no part collapses (it fails without the fix). Ragdolls still flop all 5 limbs with the fix.

## v0.4.222: Smoother model animations (iteration)
- **Smoother model animations (Hya):**
  - Attack swings now play to their end. Before, they were cut off after about 0.2 seconds, so a 0.6 to 0.9 second swing never finished. A swing only stops early if the unit walks off or dies.
  - Clips blend into each other over a quarter second instead of 0.15 s.
  - The game builds a RESET pose from the model's rest pose. Any part a clip doesn't animate now eases back to rest instead of snapping, and never jumps to the origin when one clip moves a part's position and another doesn't.

## v0.4.221: Ragdoll deaths (iteration)
- **Ragdoll deaths (Hya):** when a unit dies, its body is thrown away from whoever struck it and tumbles. How far depends on the final blow compared to the unit's health: a light finishing tap makes it crumple where it stands, while a blow as big as its whole health (Lightning, a Cyclops, the Tidewyrm) sends it flying several tiles, bouncing off the floor and walls. Bodies roll onto their back or front, lie still for 6 seconds, then sink into the floor. At most 30 lie around at once.
- Blockbench models with parts named `head`, `arm_right`, `arm_left`, `leg_right`, `leg_left` also flail their limbs in the air, then settle splayed out. Tested on the sample Acolyte model: all 5 parts flop. This replaces the model's `die` clip, which never got time to play anyway because the unit was removed the moment it died.
- Simulated by hand (scripts/ragdoll.gd), no physics engine, so it's cheap and the same on every machine. Settings live in config.gd (RAGDOLL_*).
- Screenshot mode `ragdoll`; tests check a big blow throws further than a small one, bodies end up lying down and then go away.

## v0.4.220: Model animations loop and reset (iteration)
- **Fix (models):** a unit model's `idle`, `walk` and `work` clips played once and then froze, because .glb files carry no loop setting. The game now loops those three itself; `attack` and `die` still play once. Names like `loop_walk` keep working.
- **Fix (models):** when a clip didn't move a part (for example idle not touching the legs), the part kept its pose from the last clip, so legs could stay stuck mid-stride after walking. Every part now goes back to its rest pose when the clip changes.
- ART_SPEC.md's animation section says so. Both bugs were found while testing a sample Acolyte model for the Blockbench guide.

## v0.4.219: Hya's Forge, Sentry and doorway floors (iteration)
- **Hya's Forge floor** (`room_forge.png`): red panels with an iron X and cross channels that join up into a lattice across the room. Claude made it about 25% lighter (Hya: "maybe make lighter if it's too dark"), added fine grit and a few faint embers in the red panels.
- **Hya's Sentry Post floor** (`room_sentry.png`): a framed flagstone with a round boss for the post. Fine grit added.
- **Hya's doorway floor** (`room_door.png`): paving with a dark threshold groove. The picture turns a quarter when the door sits in an east-west passage, so the threshold always runs across the way you walk through (`GameMap._passage_runs_east_west`, test added). Fine grit added.
- Screenshot modes `forge`, `sentry` and `door`.

## v0.4.218: Hya's fonts, Statue and Range floors (iteration)
- **Hya's fonts:** all text now uses **Inter Tight** (at a sturdy weight so it reads well on dark panels). Titles and headings use **Cinzel Decorative**: the side panel's "Temple of Zeus", the pause banner, Victory/Defeat, Options, Controls, the title-screen panels and the Map Builder. Both are free under the SIL Open Font License; the files and licences are in `fonts/` and the Credits list them. `art/ui/font.ttf` and the new `art/ui/title_font.ttf` slot still override them.
- **Hya's marble Statue floor** (`room_statue.png`): white marble with grey veins and a green inlay with corner squares. The inlay only runs round the room's outline. Inside, a fill with the inlay painted out and the veins carried through is used. Claude added soft clouding to the marble (tools/statue_floor.py).
- **Hya's Archery Range floor** (`room_range.png`): green turf, chalk lane lines with distance markers, dark frame round the outline. Claude's changes (tools/range_floor.py): grass texture and blades; lane lines spaced every 8 px instead of 4 and running the full tile height, so the lanes carry on from tile to tile and don't look stripy; a little wear on the chalk.
- Screenshot modes `statue` and `range`.

## v0.4.217: Hya's Penitentiary floor (iteration)
- **Hya's Penitentiary floor** (`room_prison.png`): cobblestones with a dark 2 px frame. Same treatment as the other room floors: the frame only runs round the room's outline, and inside the room a plain fill (`room_prison_fill.png`) is used.
- Claude's touch-ups (tools/prison_floor.py): the fill carries the cobbles across the tile edges, so stones line up from tile to tile with no seam lines. Each cobble gets its own slight shade, plus fine grit and a soft highlight on its top-left edge.
- Screenshot mode `prison` shows a block and an L-shaped Penitentiary.

## v0.4.216: Hya's logo (iteration)
- **Hya's logo** (`art/ui/logo.png`, 220x60) now replaces the plain "TEMPLE KEEPER" text on the title screen, scaled up 2x by whole pixels so it stays crisp. Claude made the dark background transparent so it sits on the title band; the letters are untouched.

## v0.4.215: Acolytes only flee foes they can see (iteration)
- **Fix (Hya):** Acolytes ran from danger when an enemy was close but on the other side of solid rock or a wall, such as a buried Minotaur lair or a sleeping guard. Now they only flee an enemy that's in range **and in plain sight**, with no rock, wall or vein between them. Petrified enemies don't count either.

## v0.4.214: Gods are swappable (iteration)
- **Gods are now swappable in the code.** Zeus is defined like any god: his name, powers, blessings, art and colours. The side panel's title and Powers tab follow the current god, and saves remember which god you played. Nothing changes in play yet, since Zeus is the only playable god.
- You chose to add a second god before co-op. The design doc now has a first **proposal for Athena**: powers (Spear of Athena, Aegis, Owl's Eye, Strategist's Call, Weaver's Hand), blessings, the art set she'd need (`athena_floor`, `athena_throne`, `athena_wall_top/side`) and a home biome. It's all open to change.
- The early co-op work (player two's temple site and floor colours) is parked on its own branch and isn't in this build.

## v0.4.213: Watchers follow the host's view (iteration)
- **Watchers follow the host's view** in LAN play. Their camera glides along with the host's (position, turn and zoom), so they see what the host sees. Moving the camera yourself switches to a free camera, and **F** follows the host again.

## v0.4.212: Tick box art slots (iteration)
- **Tick box art:** `art/ui/check_on.png` and `check_off.png` (16x16) restyle every tick box in Options. Templates are in `docs/ui_templates/`, and the art guide and Art check list them.

## v0.4.211: Weather option, Options fits (iteration)
- **Weather events** can be turned off in Options, for calmer games or fair map testing.
- The Options panel had grown taller than the screen, which hid Controls and Done. It now fits the screen and scrolls if needed, and Controls and Done are always visible.
- Balance check after the night's changes: level 3 (Plains) won at minute 12, level 5 (Desert) won once and lost once, and level 5 in the Temple biome won at minute 10. That's within the bot's normal ups and downs.

## v0.4.210: Window icon, pause when away (iteration)
- **Window icon slot:** `art/ui/icon.png` (32x32 or 64x64) becomes the game window's taskbar icon. It's in the art guide and Art check.
- **Pauses when you switch windows** (alt-tab), so the temple waits for you. You can turn this off in Options. It never pauses in LAN games.

## v0.4.209: Credits and licences (iteration)
- **Credits** on the title screen. It credits you for design, art and direction, and code written with Claude. It also includes the Godot Engine licence and third-party notices, which the licence asks to ship with any build you give out (needed for the playtest builds and Steam).
- The title menu is tidier again. Options and LAN play share a row, and the small buttons (Sound Test, Art check, Achievements, What's new, Credits) share one row.

## v0.4.208: Art check screen (iteration)
- **Art check** on the title screen (beside Sound Test). It lists every art slot the game looks for, in four groups: tiles, 3D models, interface pieces and icons. Your files show with their picture and a gold name, and the rest are grey (still the built-in look). The top line counts what's yours so far, for example "Tiles 25 / 35".
- Help (F1) mentions Enter to chat and Alt+click to ping in LAN play.

## v0.4.207: Pings (iteration)
- **Pings** in LAN play. **Alt+click** (or a watcher's middle click) puts a green ring on that spot for everyone, with a chime and a message. Press **J** to jump the camera there. Handy for "raiders coming from here!". Checked over the network.

## v0.4.206: Chat in game (iteration)
- **Chat in game** during LAN play. Press **Enter**, type, and press Enter again to send (Esc closes). Messages, including who joined or left, show as announcements for everyone. Checked with two games on one machine, chatting both ways.

## v0.4.205: LAN play: watch a friend's game (iteration)
- **LAN play (early test).** This is the first multiplayer step. On the title screen, open **LAN play**:
  - One player presses **Host**. Friends on the same network type the host's address (it's shown after hosting) and press **Join**.
  - Everyone sees who's connected and can **chat**.
  - When the host presses **Start**, the others **watch the host's game live**: the same map, followers, raiders, Zeus and numbers, updated several times a second. Watchers can move their own camera but can't give orders yet. A friend who joins mid-game goes straight in.
  - **Co-op is the next step.** It uses the same connection and snapshots, plus each player's own temple and orders sent to the host.
- Tested with two games talking over the network on one machine. The watcher matched the host's 4 Acolytes, 1 Hoplite, 7 Tidecallers and Offerings exactly. The README explains setup, including the Windows firewall prompt (port 24680).

## v0.4.204: Ready-to-play builds (iteration)
- **Ready-to-play builds.** Each release now also makes a Windows and a Linux build, so friends can playtest without installing Godot. They're in the project files' `play/` folder: `TempleKeeper-windows.zip` (unzip, run `TempleKeeper.exe`) and `TempleKeeper-linux.zip`.
  - Windows may warn about an unknown publisher because the build isn't signed. Click "More info", then "Run anyway".
  - Saves, settings and achievements live in the player's own user folder, as usual.
  - Art you drop into `art/` shows in the Godot project straight away, and in these builds from the next release.
- The README explains this.

## v0.4.203: Shared seeds, tidier title (iteration)
- **Seed box** beside Random map. Type a seed someone shared to play their map. Leave it empty for a new one.
- The title menu is tidier. Sound Test, Achievements and What's new share a row, so everything fits on screen even with the level picker showing.

## v0.4.202: Random maps (iteration)
- **Random map** button on the title screen. It makes a fresh temple layout every time, as tough as the temple level picked above (level 1 until you've won one). The biome picker works with it too.
  - The seed shows at the start, so a good map can be shared. "Next temple" after a win rolls a new random map.
  - Random maps don't move your campaign progress. Saves remember the seed.
- Checked 60 random seeds: every one had a full Throne, Pilgrim Gate and rival temple, all reachable by digging.

## v0.4.201: Thunderstorms (iteration)
- **Thunderstorm** weather in the Mediterranean, Outdoors, Plains and Forest biomes. It's Zeus's own sky:
  - Every power costs half as much while it lasts.
  - Every 6 to 12 seconds a stray bolt strikes a raider you can see, for 60% of a Lightning Bolt's damage.
  - Rain falls, and the side panel shows how long the storm has left.

## v0.4.200: What's new screen (iteration)
- **What's new** button on the title screen. It shows the latest 12 changelog entries, nicely formatted, so you and your playtesters can see what changed without opening the file.

## v0.4.199: Lava scorches, ice slides (iteration)
- **Lava scorches.** In the Lava and Volcano biomes, anyone standing on or beside the lava loses 1% of their health each second. That goes for followers, Zeus and raiders alike, so a fight on the lava's edge hurts both sides.
- **Ice slides.** On the Snow biome's frozen lakes, everyone moves 40% faster, raiders included.
- The biome descriptions mention both.
- Test bot: an L1 game in Lava was won at minute 7 and one in Snow at minute 10, so the hazards don't break the balance. The bot can now pick a biome with BOT_BIOME.

## v0.4.198: Lifetime totals (iteration)
- The Achievements screen shows **lifetime totals**: levels played and won, foes slain, captives turned, gold mined and minutes played.
- Checked level 2 (now Mediterranean) with the test bot on Normal: won at minute 10, as before.

## v0.4.197: Autosave and screenshot key (iteration)
- **Autosave** every 5 minutes of play, in a separate slot from your F5 save. **Continue** on the title screen and **F9** load whichever save is newer.
- **F12 takes a screenshot**, saved in a `screenshots` folder in the game's user folder. The message shows the full path. Handy for sharing progress or a future Steam page.
- Help (F1) lists both.

## v0.4.196: Achievements (iteration)
- **Achievements.** There are 18 to earn, for example The First Stone (win a level), Swift as Hermes (win in under 10 minutes), Unbowed (Zeus never falls), Wyrmslayer, Stone Cold (petrify with the Gorgon's Gaze), Weathered (win during a storm), Well Travelled (win in 6 biomes) and Master of the Deep (win level 12).
  - A message and a chime show when you earn one. They're saved between games.
  - The title screen has an **Achievements** button that lists them all. Earned ones are gold, and the rest say how to earn them.
  - The ids are fixed, so they can map one-to-one onto Steam achievements later.
- Optional achievement icons (`art/ui/icons/achievement_<id>.png`) are listed in the art guide.

## v0.4.195: Title logo and background slots (iteration)
- **Title screen art.** `art/ui/logo.png` replaces the words "TEMPLE KEEPER" with your logo, scaled up by whole pixels so it stays crisp. `art/ui/title_bg.png` puts a picture behind the menu.
- The art guide's "UI elements" section has the sizes (logo about 110x30 or 220x60, background 480x270).

## v0.4.194: Change any key (iteration)
- **Controls.** Options now has a **Controls...** button. Click any action, then press the key you want. It covers camera panning and turning, pause, speed, sound, Zeus, every room, trap and power, and the other shortcuts.
  - If the key was already in use, the two actions swap, so nothing ends up without a key.
  - **Reset to defaults** puts everything back.
  - The arrow keys, Space, Esc and the F-keys keep their fixed jobs, so you can't lock yourself out.
  - Saved between games. Room and power buttons, and the "discovered" messages, show your keys.

## v0.4.193: Interface size option (iteration)
- **Interface size** slider in Options (75%, 100%, 125%, 150%). It makes the side panel, menus and text bigger or smaller. It's saved.
- The side panel scrolls when it doesn't fit, at a large Interface size or in a short window. At the normal size it looks the same as before.

## v0.4.192: Twelve-biome campaign (iteration)
- **The campaign now passes through all twelve biomes:** Temple caverns, Mediterranean, Plains, Forest, Desert, Beach, Jungle, Snow, Outdoors, Lava, Volcano, and finally Under the sea in Poseidon's home waters for level 12. After that it starts the round again, harder each time.
  - Earlier it cycled through six. Saves keep the biome they started in.
  - The order is easy to change (one line in scripts/biomes.gd).
- The side panel shows any current weather and how many seconds it has left.

## v0.4.191: Slots for your UI art (iteration)
- **Your UI art.** Drop PNGs into `art/ui/` and the game uses them in the title screen, side panel, pause menu, Map Builder and popups. Any piece you haven't drawn keeps the current look.
  - 9-slice frames that stretch to fit: `panel`, `button` (+ `button_hover`, `button_pressed`, `button_disabled`), `tab` (+ `tab_off`, `tab_hover`), `bar` + `bar_fill`, `tooltip`.
  - Icons in `art/ui/icons/` show on the room, trap, power, blessing, Dig and Sell buttons, and beside Offerings and Faith.
  - `art/ui/font.ttf` or `.otf` replaces the font everywhere.
  - Pixel art stays crisp (no blur) once any UI art is present.
- **Starter templates** in `docs/ui_templates/`: a plain bronze frame for every piece at the right size, two sample icons, and a slicing guide.
- Art guide: new "UI elements" section with sizes, the 6-pixel border rule, every icon name, and free pixel fonts.

## v0.4.190: Biome weather (iteration)
- **Weather events.** Most biomes now get passing weather every 3 to 6 minutes, lasting a minute or more:
  - Sandstorm (Desert): everyone walks 25% slower.
  - Blizzard (Snow): everyone walks 20% slower, and followers get hungry 50% faster.
  - Ashfall (Lava, Volcano): followers tire 50% faster.
  - Rain (Jungle, Forest, Plains, Outdoor, Beach, Mediterranean): hunger 30% slower, prayers 10% stronger, with falling rain.
  - Heatwave (Desert, Plains, Beach, Mediterranean): followers tire 30% faster, and Tidecallers are 10% weaker.
- Fog thickens and the biome's particles speed up during a storm. A message says when it starts and when it passes.

## v0.4.189: Surface features, less shiny option (iteration)
- **Surface features (Hya):** the uncut rock gets features in clusters that fit the biome: tree groves, olive trees and cypresses, pines, rocky boulders, dunes and sandstone spires, ice spikes, obsidian and smoking vents, coral and kelp, stalagmites and glowing crystals in the temple caverns. Mountains stand on the bedrock edge. They vanish as you dig, and they still hide unexplored tunnels.
- **Less monotone rock:** soft, large patches of lighter and darker rock across the map, one tone per block so the pixel art stays crisp.
- Replace any feature with your own model: `art/models/decor_<name>.glb` (names in the art guide).
- **Less shiny option** (Options): takes the highlights and most of the metal sheen off everything and softens the glow and hand light.
- **Art guide:** new "Tools (all free)" section for pixel art, 3D models, sound effects, music and voice-over, plus a note on CC0 sounds for Steam.

## v0.4.188: Biome music (iteration)
- **Biome music:** `art/music/<biome>_<mood>.ogg` (for example `snow_calm.ogg`, `volcano_battle.ogg`) plays in that biome instead of the general track. Missing ones fall back. SOUND_SPEC.md lists the biome names.

## v0.4.187: Six more biomes, day and night (iteration)
- **Six more biomes (Hya):** Mediterranean (Zeus's homeland: olive scrub, white limestone, terracotta floors, turquoise sea; prayers +10%), Jungle (fireflies; hunger slower, tiredness faster), Beach (sea spray; Tidecallers +10%), Volcano (falling ash, lava nobody swims; tiredness +15%), Forest (falling leaves; hunger slower), Plains (pollen; tiredness slower). Pick them on the title screen or in the Map Builder. The campaign order is unchanged for now.
- **Day and night:** outdoor biomes have an 8-minute day: the sun crosses the sky, evening glows orange, and night turns blue and dark. Looks only.
- **Co-op decided (Hya):** each co-op player gets their own allied temple. The design doc is updated, and its biome table lists all twelve.

## v0.4.186: Ice and lava (iteration)
- **Snow:** lakes freeze. Anyone can walk across the ice, raiders too, so lakes stop being walls. Bot check: Snow level 3 still won by minute 8.
- **Lava:** nobody swims lava. Hippocamp Riders stay home and raids send Tide Raiders in their place.
- Saves remember their biome, so Continue and F9 bring you back to the same place.

## v0.4.185: Furniture models and unit sounds (iteration)
- **Furniture models:** `art/models/bed.glb`, `olive_tree.glb`, `altar.glb`, `training_dummy.glb` and the rest (art guide lists all 14) replace a room's placeholder shapes on every tile.
- **Unit sounds:** `art/sounds/<unit>_attack.ogg`, `_hurt`, `_die` give a creature its own voice (for example `hoplite_attack.ogg`, `tide_raider_die.ogg`, variants with `_2`). Without one the general sound plays.

## v0.4.184: Tutorial (iteration)
- **Tutorial** (Hya's "short tutorial via voice over or text box"): a Tutorial button next to New game. 13 text boxes walk through the camera, digging, gold, the Treasury, the Pilgrim Gate, rooms, followers, the hand, Zeus and powers. Each step waits until you've done it; Skip tutorial ends it.
- Raids hold off during the tutorial, then start their normal clock.
- **Voice-over slots:** record `art/voice/tutorial_<id>.ogg` and it plays with its box. Every line is listed in docs/SOUND_SPEC.md.

## v0.4.183: Biome rules (iteration)
- **Biomes change the rules a little** (first pick, easy to change), announced when the level starts:
  - Desert: the heat tires followers 20% faster.
  - Snow: the cold makes followers 25% hungrier.
  - Lava: Tidecallers 10% weaker, prayers 10% stronger.
  - Under the sea: Poseidon's home waters, Tidecallers 15% stronger.
  - Outdoors: Oracles pray 15% better under the open sky.

## v0.4.182: Command layer (iteration)
- **Multiplayer groundwork:** every action you take on the game (dig marks, rooms, selling, powers, pick up, drop, prod, Zeus's orders and Lightning Leap) now goes through one `command()` path as a small message naming the player. Units and olives get network ids. In a networked game the host runs the game and the other players send these messages. Nothing changes in how it plays.
- The last 500 commands are kept in memory, ready for replays or bug reports later.

## v0.4.181: PvP map groundwork (iteration)
- **PvP maps can be made now:** the Map Builder has a Mode picker (Campaign/solo, 1v1, Free-for-all 3-4, 2v2) and **Start 3** / **Start 4** markers. Zeus's Throne is start 1, Poseidon's is start 2. 2v2 teams are starts 1+3 against 2+4.
- The builder checks each mode has the right number of starts; `.tkmap` files gain a `mode:` line.
- Until multiplayer is playable, a PvP map plays solo against Poseidon and starts 3 and 4 are empty temple sites to claim.
- **Design doc:** new "Multiplayer plan" (groundwork, then co-op vs AI, then 1v1, then FFA/2v2; host runs the game) and "Biomes" sections. One open question for Hya: should co-op share one temple or run two allied temples?
- docs/MAP_BUILDER.md explains biome, mode and starts.

## v0.4.180: Biomes (iteration)
- **Biomes (Hya):** Desert, Snow, Lava, Under the sea and Outdoors join the Temple caverns. Each recolours the natural tiles (rock, dirt, bedrock, water), changes the light and fog, and adds drifting dust, snow, embers, bubbles or leaves. Floors, walls and rooms keep their art.
- Lava biome: the water becomes glowing lava. Snow: the water freezes still. Outdoors: rock tops become grassy hedges over earth sides.
- **Campaign order** (easy to change): level 1 Temple, 2 Desert, 3 Snow, 4 Lava, 5 Outdoors, 6 Under the sea (Poseidon's home), then repeating.
- **Title screen:** a Biome picker to play any level in any biome. The level label shows its biome.
- **Map Builder:** a Biome picker; `.tkmap` files gain a `biome:` line.
- Your own biome tiles: `art/tiles/<biome>/rock_top.png` etc. replace the recolour (art guide, "Biomes").

## v0.4.179: 3D model loader (iteration)
- **3D models load:** put `art/models/<name>.glb` (Blockbench export) in place and every unit of that kind shows your model instead of the code shapes. Health bars, the mood orb, carried gold and Zeus's ring stay.
- Clips named `idle`, `walk`, `work`, `attack`, `die` play by themselves (Blockbench's `animation.x.walk` style counts). A missing clip falls back to the old waddle or lean.
- Un-imported `.glb` files are read straight from disk, so a fresh export works after a restart.
- Models are turned to match Blockbench's "front faces north" rule from the art guide.
- Art guide lists every unit file name. Furniture and props come next once you start on them.

## v0.4.178: Sound and music system (iteration)
- **Your own sounds:** drop `<name>.ogg/.wav/.mp3` into `art/sounds/` to replace a stand-in. `<name>_2`, `_3` ... are variants picked at random. Files Godot hasn't imported yet are read straight from disk.
- **Music:** new mood system (title, calm, tense, battle, victory, defeat) that crossfades as the game changes. Files go in `art/music/<mood>.ogg`, with `_2`, `_3` alternatives taking turns. Until you make tracks, a quiet generated lyre loop stands in (Options can turn it off).
- **Options:** Music volume slider and a "stand-in music" checkbox. M mutes music too.
- **Sound Test** on the title screen: Play every sound and mood, and see which are yours.
- 10 new sounds with stand-ins: click, build, sell, convert, level_up, spawn (Gate pit), trap, heal, petrify, raid_horn.
- **docs/SOUND_SPEC.md:** every name, when it plays, folders, and format tips.
- Design choice (easy to change): calmer moods wait 8 s before taking over so short lulls don't cut the battle music.

## v0.4.177: Flush room borders (iteration)
- Grove and Barracks borders run flush along the room's edge (Hya): straight runs now take the border from the middle of the tile's side instead of its corner, so there's no little notch where two room tiles meet.

## v0.4.176: Room floors (iteration)
- Hya's floors for the Treasury (checked marble), Olive Grove (dirt, tree pit, grass edge), Shrine (blue and gold mosaic) and Barracks (packed sand, bronze frame) are in, with a texture pass to match the other tiles (tools/room_floors.py).
- The Grove's grass and the Barracks' frame now run only round the room's outline, with inside corners, instead of round every tile (same system as the Dormitory rug; plain fills room_grove_fill.png and room_barracks_fill.png are used inside).
- Screenshot mode "rooms" shows every starting room as a block.

## v0.4.175: Back to every-tile emblems (iteration)
- Reverted v0.4.174 at Hya's request: every claimed and Poseidon floor tile shows its emblem again, as in v0.4.173. The blank floor tiles are removed. (The spacing idea is parked for later.)

## v0.4.174: Fewer emblems on big floors (iteration)
- Floor emblems are spaced out like the rug medallions (Hya): a claimed or Poseidon floor tile shows its bolt or trident only when all 8 neighbours are the same plain floor, and never within 2 tiles of another emblem. A 3x3 patch has one in the middle; narrow tunnels show none. Throne floors are unchanged.
- New tiles `zeus_floor_blank.png` and `poseidon_floor_blank.png`: Hya's floors with the emblem painted out, used everywhere else. The dark lip next to rooms works on both.

## v0.4.173: Poseidon walls match Zeus's (iteration)
- Poseidon's wall top is now Zeus's wall top with the gold turned to blues (Hya), and every side's wall tops use the same rock fill (rock_top.png), so the two sets match. The gold dots on Poseidon's wall side are blue too.

## v0.4.172: Inset wall columns (iteration)
- Fortified walls are now built in 3D with a lip (Hya): the side art's top 3 rows form a cap and its bottom 3 rows a base, both flush with the tile edge, and the columns between sit 3 px back (Config.WALL_INSET), with small ledges joining them. Works for every side's walls. Rock and other blocks are unchanged.

## v0.4.171: Walls in each side's colours (iteration)
- Poseidon's walls (Hya): `poseidon_wall_side.png` (Hya's teal columns) and `poseidon_wall_top.png` (Hya's top, recoloured to his navy and teal with grit, gold kept).
- Walls now belong to a side (new scripts/factions.gd; GameMap.wall_owner, saved). Poseidon's temple is ringed in his own fortified walls instead of rock; the way in stays open. Wall tops only join walls of the same side.
- Tidecallers open their own walls like rock (no siege, no alarm); your Acolytes can still dig through them, as slowly as any fortified wall. Cyclopes don't rebuild enemy walls.
- Spare sides for later PvP (Crimson, Violet) get Zeus's wall art recoloured in their colour until they have art of their own. Screenshot mode "walls sides" shows them.

## v0.4.170: Dark lip where floor meets rooms (iteration)
- Claimed floor gets a dark 2 px lip on any side (and a small notch at any corner) that touches a room, so rooms like the Dormitory rug no longer start abruptly (Hya). Built at runtime from zeus_floor.png, one layer per edge pattern.

## v0.4.169: Dormitory rug, raised throne emblems (iteration)
- Hya's Dormitory floor: a rug with a gold key border. Woven texture added (tools/rug_weave.py). New scripts/rug_tiles.gd cuts it at runtime: the border runs around the room's outline only, rotated per side, with small closed key squares at outside and inside (L-shaped) corners; every tile whose 8 neighbours are all Dormitory gets a round gold medallion (a 3x3 rug has one, a 3x4 has two).
- Throne emblems raised 2 px like the floor symbols: Zeus's eagle and Poseidon's winged horse in the middle of each 3x3, plus the bolts on Zeus's 8 outer throne tiles.
- tools/raise_emblem.py can now raise only inside a box ("only").
- Screenshot mode "rug" (a 3x4 and an L-shaped Dormitory).

## v0.4.168: Raised tridents (iteration)
- Hya kept the 2 px raised lightning bolt on Zeus's floor.
- The tridents on Poseidon's floor and on the 8 outer tiles of his throne are raised 2 px the same way (the winged horse in the middle is left flat). New tool: tools/raise_emblem.py.

## v0.4.167: Poseidon tiles, raised bolt test (iteration)
- Poseidon floor: Hya's corrected tile (teal slabs, gold trident, no stray blue line) replaces Claude's recolour.
- Poseidon throne: Hya's 96x96 art is cut across his 3x3 like Zeus's (winged horse in the middle). His seat moved further back so the centre shows.
- Test: Zeus floor's lightning bolt is raised 2 px (drawn 2 px higher, with a shadow where it stood). A 1 px version is in the shared shots folder.

## v0.4.166: Poseidon's throne floor (iteration)
- Hya's Poseidon throne floor installed as `poseidon_throne.png` (deep teal slabs with a big gold trident, tiled across the 3x3).
- Poseidon's throne seat now stands at the back (east) of the 3x3 on a small dais instead of a big slab covering the whole floor, so the art shows (like Zeus's Throne). The backrest now faces the right way.

## v0.4.165: Poseidon's floor (iteration)
- Hya's Poseidon temple floor installed as `poseidon_floor.png`. Of the two versions, the navy-grout one was picked (the cream one was too close to Zeus's floor). Fix-up: the flat gold slabs are now three shades of sea-green with grit (so they no longer look like gold ore), the trident is gold, and the grout has a little grit.

## v0.4.164: Fog in the Gate pit (iteration)
- Dark fog churns inside the Pilgrim Gate's pit and creeps out over the lip onto the floor (Hya). Two particle layers: a thick one in the shaft, a thinner one that rises, settles low and spreads out.
- New followers arriving at the Gate spin up out of the fog in the pit (two turns, about a second) and walk straight on.

## v0.4.163: Gate pit and textured props (iteration)
- Pilgrim Gate rebuilt (Hya): a temple front along the back edge (four fluted columns, architrave, pediment), and in the middle a glowing arrival pit with a raised marble lip, like a Dungeon Keeper portal. The pit's floor is the centre of Hya's gate art; it glows brighter once the Gate is claimed.
- New generated textures from the colours of Hya's claim wall: `gate_marble.png` (stonework) and `gate_column.png` (fluted columns). Tool: tools/make_marble.py.
- Gate floor: grit texture added (tools/floor_grit.py) and a normal map made from its brightness, so slabs look raised and grout sunken.
- Plain-coloured props now have a pixel texture: room furniture (beds, trees, targets, dummies), torch brackets, Shrine pedestals, ruin columns, statues, boulders, and both Thrones (marble and hammered gold). `prop_grit.png` is multiplied by each prop's colour.

## v0.4.162: Pilgrim Gate floor (iteration)
- Hya's new gate floor art is installed as `gate_floor.png` (96x96, cut across the 3x3 Pilgrim Gate like the Throne). The lightning bolts were removed (the Gate belongs to no god) and the dark tiles lifted a little.
- With gate floor art present, the Pilgrim Gate is open to the sky: columns on plinths, a ring of beams and two gables, no solid roof or steps, so the floor and its glowing arrival stone show.

## v0.4.161: Enslave captives as Acolytes (iteration)
- New Penitentiary order, set with the "Captives:" button in the Rooms tab (Hya's call: followers can be converted or enslaved into Acolytes).
  - Convert (default): as before, captives join you as followers after 90s (Tide Diggers become Acolytes).
  - Enslave: any captive is broken in 45s and becomes a Bound Acolyte. Bound Acolytes wear iron shackles and a duller robe, and dig/claim/fortify 15% slower than willing ones.
- Oracles preaching and neat walled cells speed up both orders. The order and Bound status are saved.

## v0.4.160: Bridges that turn (iteration)
- Bridge planks now follow the bridge through turns and junctions. Each tile counts its links (bridge links count double), so a T keeps its main line, the branch runs its own way, and corners follow the bridge, not the shore.
- Rails and posts already went along every edge facing water, including dead ends.
- Screenshot mode "bridge turn" builds a T and an L to check.

## v0.4.159: Animated water, textured rails, no wall gaps (iteration)
- Water is animated: the texture drifts slowly with a gentle sway, moving in whole pixels so it stays crisp (shaders/water.gdshader). It's also continuous across a whole lake now.
- Bridge posts and rails use the bridge's plank texture at the same pixel size as the tiles. The deck has wooden sides down to the water.
- Light dithering on the bridge planks along each plank's light and dark edge.
- Fixed the black gaps where walls meet water: wall faces now reach below the sunken water surface.

## v0.4.158: Cleaner bridge planks (iteration)
- The bridge tile was redrawn from Hya's palette as four clean planks: light top edge, dark bottom edge, a dark gap between boards, long grain lines, staggered joints and a nail at each board end.
- tools/make_bridge.py makes it; Hya's first version is kept in project files.

## v0.4.157: Wooden bridge (iteration)
- Hya's bridge.png is in. Planks always run across the bridge: east-west bridges use the art turned a quarter.
- Bridges now have wooden posts and a rail along every side that faces water.
- The old drawn plank seams only show when there is no bridge art.

## v0.4.156: Water and a darker game (iteration)
- Hya's water.png is in.
- The whole game is a little darker by default (Hya's ask). Options has a new Brightness slider (0.4 to 1.3, default 0.7). It darkens colours evenly and adds a touch of saturation so the art stays rich.

## v0.4.155: Throne art and darker unexplored rock (iteration)
- Hya's new zeus_floor and a 96x96 zeus_throne. A Throne picture three tiles wide is cut across the 3x3 Throne floor, row by row.
- The Throne's seat now stands at the back of the 3x3 on a smaller dais, so the eagle in the middle shows.
- Unexplored rock is darkened by the block shader instead of needing separate "unknown" art. Hidden chambers look like the rock around them, and explored rock stands out.

## v0.4.154: Rock blending (iteration)
- Blocks now blend into each other (ian's ask), using a small shader (shaders/block.gdshader) with pixel-stepped shading so it stays crisp:
  - Rock tops get a dark edge where they touch gold or orichalcum.
  - Wall faces darken along outer corners (where a wall turns away) and inner corners (where another wall juts out), like a soft shadow.
  - The top rows of every wall face are darker, so the dark block tops flow down onto the face.
- Strengths are uniforms at the top of the shader (edge_dark, corner_dark, top_band) if they need tuning.
- Screenshot mode "blend" shows a test room with a step, a pillar and gold beside rock.

## v0.4.153: New rock style (iteration)
- ian redrew rock_top and rock_side in the gritty dirt style: blotchy stone, no cobble outlines.
- Touched up with tools/grit.py for in-between shades.
- The rock oddity variants (cracks, moss) were rebuilt on the new base with tools/rock_variants.py, so they match.

## v0.4.152: Blue orichalcum veins and gritty stone (iteration)
- Orichalcum now uses the same vein style as ian's new gold, rotated so it doesn't match, in bluer tones with the green taken out.
- The grey stone (rock, its variants, bedrock, and the rock around gold and orichalcum veins) now has the same gritty texture as the dirt floor. Each grey moves one shade up or down in small clumps, so the cobbles keep their shapes. Moss, roots and veins are untouched.
- tools/grit.py is the script that adds the grit, for re-running on redrawn tiles.

## v0.4.151: Gritty gold (iteration)
- ian redrew gold_top and gold_side in the gritty dirt style: gold veins in clumps through dark rock, with a few bright sparkles.

## v0.4.150: Seamless dirt (iteration)
- ian redrew dirt.png so it tiles seamlessly: dug floor now reads as one patch of earth instead of a grid of squares.
- The three variants (dirt_2 to dirt_4) are rebuilt from the new tile.

## v0.4.149: Dirt art (iteration)
- ian's dug-floor tile (dirt.png) is in: darker brown, so unclaimed floor reads apart from the marble.
- Three variants (dirt_2 to dirt_4), made from mirrored and slightly re-shaded copies of it, break up the repeat.
- Art guide: 12 tiles done, 24 to go.

## v0.4.148: Bluer orichalcum (iteration)
- ian redrew orichalcum_top and orichalcum_side in a bluer green, so the seams no longer blend in with ivy and moss.
- The minimap and the Map Builder show orichalcum blue-green to match.

## v0.4.147: Gold and orichalcum art (iteration)
- ian's gold_top, gold_side, orichalcum_top and orichalcum_side are in.
- Orichalcum is green in ian's art, so the minimap and the Map Builder now show it green too.
- Art guide: 11 tiles done, 25 to go.
- Screenshot mode "ores" shows a tunnel between a gold seam and an orichalcum seam.

## v0.4.146: Bedrock art (iteration)
- ian's bedrock_top.png and bedrock_side.png are in. Undiggable rock now has its own dark look.
- Art guide: 7 tiles done, 29 to go.
- Screenshot mode "bedrock" shows a dug pocket against the border.

## v0.4.145: Art named per god (iteration)
- Art that belongs to one god is now named after that god, so more gods can be added later (ian's scheme): `zeus_floor.png` (was claimed), `zeus_throne.png` (was throne_floor), `zeus_wall_top.png` / `zeus_wall_side.png` (were fortified_top/side), `poseidon_floor.png` (was rival_floor), `poseidon_throne.png` (was rival_throne_floor). Variants follow the same pattern (`zeus_wall_side_2.png` ...).
- ian's existing tiles were renamed to match. Old names still load as a fallback.
- docs/ART_SPEC.md uses the new names and explains the scheme.

## v0.4.144: Map Builder (iteration)
- New **Map Builder** on the title screen. Paint rock, bedrock, gold, orichalcum, dug floor, water, claimed floor and fortified walls from above, then place Zeus's Throne, Poseidon's Throne, the Pilgrim Gate, relic chambers, lost Hoplites and Archers, ancient Shrines and Barracks, and Minotaur lairs.
- Brushes from 1x1 to 9x9, Shift+drag rectangles, undo and redo, zoom and pan, and mirror painting (left-right, top-bottom, both, or rotated) for fair maps.
- Each map sets its own temple level (toughness), starting Faith and size (32 to 96 tiles each way).
- A problems box says what would stop a map from playing. **Test play** runs it, and Title screen from the pause menu brings you back to the builder.
- Maps are small `.tkmap` text files. Share them as files (the Maps folder button opens the folder) or as text with Copy as text / Paste text.
- **Custom maps** on the title screen lists every map to play. Two example maps ship with the game (the classic level 1 and level 3 temples). Saves remember which custom map they were on. Custom maps don't count toward fastest-win records.
- Random temple makes a normal generated temple to start from.
- Guide for ian and friends: docs/MAP_BUILDER.md.

## v0.4.143: Research and working any room (iteration)
- New games start with only the basic rooms: Treasury, Dormitory, Olive Grove, Shrine and Barracks.
- Followers working in a Shrine now also research new rooms, one at a time: Penitentiary, Archery Range, Door, Sentry Post, Forge, Bridge, then Statue. A line in the Rooms tab shows what is being researched and how far along it is.
- Traps are researched at the Forge: while traps are still undiscovered, half of the forge work goes into research (Spikes, Fire, Gorgon Gaze, Rolling Boulder).
- Locked room buttons are greyed out with a "?" and a tooltip saying where they are researched.
- New option: "Unlock all rooms and traps (skip research)" for testing. Old saves load with everything researched.
- Any follower can now work any work room (Shrine, Barracks, Range, Forge, Grove) when their own room is full, at half pace. The activity text says so.
- Barracks give XP fastest; the Range gives 70% of that, other rooms 40%.

## v0.4.142: Gorgon petrifies (iteration)
- Gorgon's Gaze traps now turn any Tidecaller caught below a quarter of its health to stone: it dies on the spot (never captured), leaving a grey stone figure behind. Each one adds 5 Renown. Poseidon, the Tidewyrm and the Minotaur are too strong to be petrified.

## v0.4.141: Trampled groves (iteration)
- Tidecallers marching through an Olive Grove now trample any olives lying on the tiles they cross (ones a follower is already walking to fetch are spared). Keep raids out of your Grove, or post a Centaur or two there.

## v0.4.140: Cyclopean masonry (iteration)
- Once every follower has Bronze Arms, Cyclopes with time on their hands walk to the nearest plain fortified wall beside your floor and spend 20 seconds rebuilding it in Cyclopean masonry. Those walls take Tidecallers twice as long to break (Wall Breakers included) and are marked with a bronze plate on top. Hovering the Cyclops shows "Laying Cyclopean masonry". Saved with the game.

## v0.4.139: Saves keep the raid (iteration)
- Saved games now remember which Tidecallers belong to the raid on its way (so "Raid repelled!" and the raid arrow still work after loading), which ones are fleeing home, and which are secretly about to defect.
- Hovering the Minotaur says "Asleep in its lair"; fleeing Tidecallers say "Fleeing home".

## v0.4.138: Defectors (iteration)
- From 150 Renown, each raid has a chance (Renown/1000, at most 50%) that one raider is secretly wavering: when it reaches your temple floor it throws down its weapon and joins you on the spot.
- Captured or defecting Hippocamp Riders now become Centaurs (they used to become Hoplites).

## v0.4.137: Raid arrow (iteration)
- While a raid is on its way and off screen, an orange "→ Raid →" marker sits on the edge of the view pointing toward it. It disappears once the raiders are in view, or once the raid is beaten, captured or fleeing.

## v0.4.136: Later temples vary (iteration)
- Later temples now look and play a little differently: from level 2 there is a second, smaller underground lake somewhere near your temple (bridge it, or watch Riders swim it), and from level 3 two Minotaurs lurk in separate lairs.

## v0.4.135: Zeus defends his Throne (iteration)
- When your Throne is attacked, Zeus now joins the followers rushing to defend it, provided he is within 14 tiles and has no orders (not walking, guarding or attacking somewhere you sent him). A Zeus you've given orders keeps to them.

## v0.4.134: Pilgrim gifts (iteration)
- Every 3 minutes, pilgrims passing a temple with a claimed Pilgrim Gate leave gold there: half your Renown, up to 250 (nothing until your Renown reaches 20). Building rooms, Statues and Heroes now pays a little income too.

## v0.4.133: Oracle's ward (iteration)
- Oracles now chant against the Sirens: any of your units within 3 tiles of an Oracle resists Siren song ("Warded") instead of standing entranced. Bring an Oracle along when Sirens raid.

## v0.4.132: Vengeance (iteration)
- When a Hero falls, every follower within 8 tiles swears vengeance and fights with Divine Favor (+damage) for 20 seconds. The announcement tells you how many took the oath.

## v0.4.131: More Trials of Zeus (iteration)
- Two new kinds of Trial of Zeus: "build 12 new room tiles" (3 minutes, 150 Faith; offered when you have 600+ gold) and "repel the next raid" (5 minutes, 300 Offerings; offered when the next raid is due in time).

## v0.4.130: Harpoon hooks (iteration)
- Harpooners got nastier: every third throw hooks its target and reels it 1.5 tiles closer (briefly stunned), pulling followers and Acolytes out of their shield line. Zeus is too mighty to be reeled.

## v0.4.129: Standing together (iteration)
- When a Tidecaller strikes one of your units (Zeus, an Acolyte or a follower), followers within 10 tiles who aren't already fighting drop what they're doing and come to fight it. Badly hurt sleepers stay in bed.
- Followers now give up a chase once the foe is more than 12 tiles away, so they no longer follow fleeing raiders all the way back to Poseidon's temple.

## v0.4.128: Honours (iteration)
- Each win now earns up to three honours, shown on the victory screen: Victory, Swift (won in under 15 minutes) and Unbowed (Zeus never fell and your Throne stayed above half health). The best count for each level and difficulty is saved, and the title screen shows it as stars next to your fastest times.

## v0.4.127: Lightning Leap (iteration)
- With Zeus selected, Shift+right-click any floor you can see: he vanishes in a bolt and strikes down there at once, stunning Tidecallers within 2 tiles for 1.5s. Costs 50 Faith, then 45 seconds before he can leap again. Handy to rush home when a raid hits an unguarded temple, or to join a fight across the map.

## v0.4.126: Unguarded warning (iteration)
- The 15-second raid warning now also tells you when your temple is unguarded, meaning no follower (and not Zeus) is within 14 tiles of your Throne, for example while your whole army is marching on Poseidon. Followers posted on a Sentry Post stay home.

## v0.4.125: Poseidon's last stand (iteration)
- When Poseidon's Throne falls below a quarter of its health, he makes his last stand: every raider still in the field is called home to defend it, Poseidon himself returns to guard it, and two fresh guards appear. The final push on his temple is now a real battle, but your own temple gets a breather.
- Balance check (scripted player, level 3, Normal): rushing Poseidon with 6 Hoplites around minute 4 often fails and leaves the temple open; waiting for 8 Hoplites wins around minute 16. Turtling on level 3 holds comfortably for 18+ minutes.

## v0.4.124: Heroes inspire (iteration)
- Heroes now lead by example: every other follower within 3.5 tiles of a Hero fights and works 10% harder (training, praying, forging and tending included).

## v0.4.123: Temple renown (iteration)
- Your temple now has Renown: one point per room tile, plus 10 per Statue tile, 25 per Hero and 30 per relic found. The Followers tab shows it. Every 120 Renown, new followers walk through the Pilgrim Gate one level higher (up to level 3), already trained.

## v0.4.122: The Minotaur (iteration)
- Every temple level now hides a Minotaur's lair: a 3x3 chamber deep in the rock where the beast sleeps (420 hp, hits hard). It wakes and fights anything that comes within a few tiles, chases a little, then returns to its lair to heal. It can't be captured. Slay it for 150 Faith and its hoard of 400 gold (more on tougher temples), left as spoils for your Acolytes to carry home.
- Fix: the Tidewyrm now drops its spoils too (v0.4.118 skipped it because it stands guard).

## v0.4.121: Bridges (iteration)
- New build option: the Bridge (key ], 60 gold a tile). Paint it over water next to your own floor (or an existing bridge) to lay planks across the underground lake. Your units can then cross, and chase Hippocamp Riders who swim it. Tidecallers can use your bridges too. Bridges are permanent (they can't be sold).

## v0.4.120: Battle morale (iteration)
- When Poseidon is slain, every Raider, Priest, Harpooner, Siren and Rider still in the field loses heart and runs for home. Chase them down while they flee.
- When Zeus strikes a foe down, followers near him cheer up a little (+4 mood).

## v0.4.119: Centaurs (iteration)
- New follower: the Centaur. A 12-tile Olive Grove (with free beds) brings them through the Pilgrim Gate. Centaurs are the fastest followers (120 hp, 45 wage). Their first blow in every fight is a charge that hits twice as hard. Between fights they tend the Grove: each tree they work beside drops olives about twice as fast.
- They have their own row in the Followers tab, and the advisor mentions them once your Grove is half way there.

## v0.4.118: Spoils of war (iteration)
- Slain Tidecallers now leave a small pile of gold where they fall (25, more on tougher temples; the Tidewyrm leaves five times that). Acolytes with nothing better to do than fortify walk over, gather it and carry it to storage. Hovering an Acolyte shows "Gathering spoils of war".

## v0.4.117: Rolling Boulder trap (iteration)
- New trap: the Rolling Boulder (key [, 220 gold). When a Tidecaller steps on it, a great stone breaks loose and rolls down the longest open tunnel from the trap (up to 12 tiles), crushing every Tidecaller in its way for 70 damage and stunning them briefly. Your own followers are safe. It re-arms after 35 seconds. Best placed at the end of a long straight corridor raiders must use.

## v0.4.116: Riders swim (iteration)
- Hippocamp Riders now swim: they cut straight across the underground lake (faster than going round), so expect them from unexpected directions. Your followers can't follow them into the water; Archers and Lightning can still reach them.

## v0.4.115: Offer captives at the Shrine (iteration)
- Captives now have three fates. Leave them in a cell to convert, drop them on your Throne to ransom them for gold, or (new) drop them on any Shrine tile to offer them up to Zeus: a thunderbolt takes them and you gain 120 Faith (more on later, tougher temples).

## v0.4.114: Archers pick their shots (iteration)
- Once in a fight, Archers choose their target among the foes in reach: Tide Priests (who heal) and Sirens (who entrance) first, then whoever is closest to falling, so fleeing raiders get finished off. Poseidon still holds their attention while they fight him.

## v0.4.113: Ancient ruins (iteration)
- Every temple level now hides two ancient rooms in 3x3 chambers in the rock: a Shrine and a Barracks of an older faith, marked by broken columns once you see them. Tunnel in and let your Acolytes claim the floor: each tile they claim there becomes that room for free (a full 9-tile Shrine is enough to bring Oracles).
- Hovering a ruin tile says what it is. Ruins are saved with the game.

## v0.4.112: Oracles preach to captives (iteration)
- With captives in the Penitentiary, an Oracle choosing what to do next sometimes walks over and preaches beside a cell instead of praying at the Shrine. A captive with an Oracle preaching next to it converts twice as fast. Hovering the Oracle shows "Preaching to a captive".

## v0.4.111: Mentors (iteration)
- A Hoplite or Archer training next to a veteran of the same kind (at least 2 levels higher, also drilling, within 3.5 tiles) learns 50% faster. Keep a seasoned follower in the Barracks or Range to bring recruits up quickly.

## v0.4.110: Wounded Tidecallers flee (iteration)
- Raiders, Priests, Harpooners, Sirens and Riders below 20% health break off and run back to Poseidon's temple, where they heal and join the garrison. Chase them down or knock them out for your Penitentiary before they get home. Wall Breakers, Diggers, Thieves and the Tidewyrm never flee.
- Tidecallers resting at home heal slowly.
- A raid counts as repelled once its last member is dead, captured or running home.

## v0.4.109: Trials of Zeus (iteration)
- Four minutes into a level, and every few minutes after, Zeus sets a timed trial: mine 400 gold (more each time), slay 3 or more Tidecallers (after the first raid), or convert a captive (once you have a Penitentiary). The trial shows in gold where the current goal usually is, with progress and time left.
- Passing pays 150 Faith (or 300 Offerings for a conversion). Missing one costs nothing; another comes later.
- The end screen counts trials passed. Saved games keep the count and the timer.

## v0.4.108: Brawling (iteration)
- Followers whose mood falls below 18 may pick a fight with a neighbour, as in the classics: both take a few points of damage and lose more mood. Brawls never kill anyone, but a sour temple gets sourer, so feed, house and pay your people or keep Zeus close. A warning tells you when it starts.

## v0.4.107: Raids repelled (iteration)
- When every Tidecaller of a raid has been slain or captured (Poseidon counts once he is dead or back home), the temple celebrates: "Raid repelled!", +30 Faith (+10 more for each raid repelled before) and +10 mood for every follower. Holding the line now pays off, not just surviving it.
- The victory and defeat screens count raids repelled. Saved games keep the count.

## v0.4.106: Supplicants rise (iteration)
- A Supplicant who reaches level 3 (by praying beside the Throne) takes up a proper calling as soon as you have a room that attracts followers: they become a Hoplite, Oracle, Archer or Cyclops (whichever your rooms call for), keeping their level and mood. Your humble early followers now grow into real ones.
- Tests: the Spike Trap re-arm check no longer trips when a follower happens to hit the test raider.

## v0.4.105: Oracle foresight (iteration)
- While at least one Oracle is praying at a Shrine, the panel's raid timer also shows how many Tidecallers the next raid will bring ("Raid in 140s: 9 foes"). Hover the status lines to see which kinds ("2 Harpooners, 1 Siren, 1 Rider...").

## v0.4.104: specialties (iteration)
- **Archers on a Sentry Post** shoot 1.5 tiles further from the raised platform. Post a couple at a tunnel mouth.
- **Cyclopes** daze whatever they hit with every third hammer blow (1 second; Poseidon is too proud to be dazed).

## v0.4.103: early warnings (iteration)
- You now hear about trouble while there's still time: "A Tide Priest is defiling your Pilgrim Gate!" the moment one starts (it takes 8 seconds), and "A Hippocamp Rider is hunting your Acolytes!" when a Rider picks an Acolyte to chase. Both work with J to jump there, and they don't repeat more than every 30 to 45 seconds.

## v0.4.102: to the Throne! (iteration)
- When your Throne comes under attack, every healthy follower within 14 tiles drops what they're doing and rushes to defend it for 15 seconds, like a free Call to Arms (wounded, fleeing and already-mustered followers are left alone).

## v0.4.101: Wrathful means it (iteration)
- **Wrathful** difficulty is harder: Tidecallers have 40% more health and damage (was 30%) and Poseidon's Throne has 40% more health. **Gentle** gives his Throne 20% less. In bot tests, Wrathful level 1 is now a close win and Wrathful level 3 a loss for the scripted player, where both were easy wins before.
- Test bot: set BOT_DIFF=0/1/2 to pick the difficulty.

## v0.4.100: two more Blessings (iteration)
- **Hearth of Olympus** (350 Faith): sleeping in a Dormitory heals and rests 50% faster.
- **Tireless Anvil** (350 Faith): Cyclopes forge Bronze Arms 50% faster.
- Both are in the Powers tab with the other Blessings.

## v0.4.99: guide refresh (iteration)
- README milestones and the F1 guide brought up to date with everything since v0.4.19. The guide scrolls with the mouse wheel now that it's longer than one screen.

## v0.4.98: new sounds (iteration)
- New sounds: a Siren's song when she entrances someone, the Tidewyrm's roar when it rises, Greek Fire bursting, and the ring of a Cyclops's hammer at the Forge. All made in code like the others; a file in art/sounds/ with the same name (song, roar, fire, forge) replaces each.

## v0.4.97: planning view (iteration)
- **O** shows or hides a label over every room: its efficiency (red when sprawling, green when neat and walled) and who is using it. It updates every second while shown, so you can reshape a room and watch the number climb.
- **R** picks the last room or trap tool again.

## v0.4.96: who's using it (iteration)
- Room tooltips now say who is using that kind of room: "3 of 8 beds free" for Dormitories, "2 prisoner(s)" for the Penitentiary, "4 at work" for Barracks, Shrines, Ranges, Forges, Groves and Sentry Posts.
- Tidecallers in a melee now spread out a little too, like your followers.

## v0.4.95: defiled gate (iteration)
- Tide Priests in a raid now make for your Pilgrim Gate instead of your Throne. If one stands at the gate for 8 seconds it defiles it: no more pilgrims arrive until an Acolyte claims it again (they do so on their own when it touches your floor). Guard the gate, or catch Priests on the way.

## v0.4.94: room to swing (iteration)
- Followers trading blows now spread out a little instead of piling onto one spot, so fights read better and you can see how many are fighting. They never step onto a Bronze Door while doing it.
- The Tidewyrm now rises just south of Poseidon's Throne, clear of Poseidon himself.

## v0.4.93: the Tidewyrm (iteration)
- When Poseidon's Throne drops below half its health, the **Tidewyrm** rises once beside it: a huge sea serpent (650 hp, hits for 28) that guards the Throne. It can't be captured. Slaying it is worth 250 Faith. The final push on Poseidon's temple now has a proper last stand.
- Saves remember whether it has risen.

## v0.4.92: Zeus's Aegis (iteration)
- From level 5 (25 kills of his own), Zeus's Aegis shields followers within 3 tiles of him: they take 15% less damage. It stacks with the Hoplite phalanx. The level-up message tells you when it unlocks.
- The follower tooltip now shows the total damage cut from phalanx and Aegis together ("shielded -28% damage").

## v0.4.91: find the trouble (iteration)
- **N** jumps the camera to the next follower with a need word over their head and says who it is and what they lack ("Timon the Bright (Hoplite): No bed, 1 of 3 in need"). Press again for the next one. If nobody is in need, it says so.

## v0.4.90: thought words (iteration)
- Followers now show what's wrong over their heads, like thought bubbles: **Angry** (mood under 25), **Starving**, **No bed**, **No Offerings** (can't pay for training) or **Leaving!**. Only the most pressing one shows, and nothing shows when they're content, so a glance at the temple tells you where the trouble is.

## v0.4.89: ransom (iteration)
- **Ransom captives:** pick up a knocked-out Tidecaller and drop it on your Throne, and Poseidon pays 180 gold to get it back (scaled up on later temples). Convert the ones you want, ransom the rest when gold is short.
- Advisor: if raiders keep killing Acolytes and you have no Sentry Post, it suggests one.

## v0.4.88: Hippocamp Riders (iteration)
- New Tidecaller, the **Hippocamp Rider**: a lancer on a sea-horse mount, 60% faster than other Tidecallers. Riders spot Acolytes from half again as far and go for them before anything else, so a raid can now cut down your workers out in the tunnels. They join raids from the 4th raid on, one more every third raid (up to 2). Sentry Posts and traps near your digging sites help.
- Converted Riders become Hoplites. The raid alarm names them.

## v0.4.87: small comforts (iteration)
- **Ambrosia:** about 1 in 25 olives a Grove grows is golden ambrosia. Whoever eats it (or is hand-fed it) is fully healed and rested and gets +25 mood.
- **Sanctuary:** followers standing near the Throne heal 2 hp a second while they aren't fighting. Drop a wounded Hoplite beside it.
- When a named Hero falls, the whole temple hears of it.

## v0.4.86: Acolyte ranks (iteration)
- Acolytes now get better with practice. After 2, 5 and 10 minutes of actual work (digging, claiming, fortifying, shoring up walls) they rank up and work 12%, 24% and 36% faster. Their rope belt turns bronze, then silver, then gold, and the tooltip shows their rank. Losing a veteran Acolyte now hurts.
- Saves keep each Acolyte's experience.

## v0.4.85: Greek Fire (iteration)
- New trap, **Greek Fire** (key I, 180 gold). When a Tidecaller steps on it the jar bursts and the spot burns for 6 seconds, hurting every Tidecaller within 1.3 tiles by 14 a second. It refills after 20 seconds. Pair it with Gorgon's Gaze: stunned raiders stand in the flames.

## v0.4.84: best times (iteration)
- Winning a temple now records your time for that temple level and difficulty. The victory screen says whether it's your first win, a new record (and what it beat), or shows the time to beat. The title screen lists your fastest wins on the current difficulty.

## v0.4.83: difficulty (iteration)
- New **Difficulty** option in Options (title screen or pause menu): **Gentle** (Tidecallers have 25% less health and damage, raids come 25% slower), **Normal**, or **Wrathful** (30% tougher, 30% sooner). It takes effect for Tidecallers spawned and raids scheduled from then on, and it's remembered between games. The F1 stats line shows which one you're on.
- Tests: the save round trip now covers Heroes, Bronze Arms, Sentry posts, Forge progress and found pilgrim bands.

## v0.4.82: hurled from on high (iteration)
- Dropping a follower right among the Tidecallers now lands with a small thunderclap: every Tidecaller within 1.8 tiles is stunned for 1.2 seconds (once every 4 seconds, so you can't chain it). Grab a Hoplite and drop them into the fight.
- Lost pilgrims sit around a little campfire in their chamber, which goes out when they join you.

## v0.4.81: lost pilgrims (iteration)
- Every temple now hides two buried chambers of **lost pilgrims**, asleep in the rock: two Archers in one, two Hoplites in the other (11 to 28 tiles from your Throne). Dig a tunnel that reaches a chamber and they wake up and join you, happy and free of charge, with no Pilgrim Gate or bed needed to arrive. Eagle's Sight is a good way to find them.
- Saves remember which bands you've already found.

## v0.4.80: Heroes of Zeus (iteration)
- A follower who reaches level 6 becomes a **Hero of Zeus**: they get a name and title (e.g. "Timon the Bright"), a golden halo, +10% health and damage, and their mood falls half as fast. The whole temple hears about it.
- Hero names show in tooltips and in the Followers tab. Saves keep them.

## v0.4.79: Storm Strike (iteration)
- From level 3 (8 kills), every third blow Zeus lands arcs as lightning to up to two more Tidecallers within 3 tiles of each other, for half his damage each. The level-up message tells you when it unlocks. Kills from the arc count toward his next level.

## v0.4.78: Sentry Posts (iteration)
- New room, the **Sentry Post** (key L, 40 gold a tile). Followers with no work spot free stand guard on it instead of wandering, and anyone on a Sentry Post spots Tidecallers 60% further away.
- **Posting:** drop a follower onto a Sentry Post tile and it becomes their post ("On guard"). They go back to it after every meal and nap, until you pick them up and drop them somewhere else. Good for holding a tunnel mouth or guarding the Treasury against Tide Thieves.
- Saves keep each follower's post.

## v0.4.77: know your enemy (iteration)
- The raid alarm now names the dangerous troops in it, e.g. "A Tidecaller raid of 9 has set out! With: Tide Thief, 2 Harpooners, Wall Breaker, Siren."
- Cyclopes are siege troops: they hit Poseidon's Throne 1.5 times as hard as Hoplites.
- Advisor: suggests a Forge once you have 4+ Hoplites and spare gold, and Archers or Lightning once Sirens start coming.

## v0.4.76: Sirens (iteration)
- New Tidecaller, the **Siren**: frail (55 hp) but sings from 3.5 tiles away. Every song that lands leaves a follower or Acolyte entranced, standing still for 2 seconds. Zeus shrugs it off. Sirens join raids from the 4th raid on, one more every fourth raid (up to 2). Kill them first, with Archers, Lightning or Zeus himself.
- A Siren converted in the Penitentiary becomes an Oracle.
- The F1 guide now fills the screen height and scrolls if it ever outgrows it.

## v0.4.75: archers keep their distance (iteration)
- Archers and Oracles now step back when a melee Tidecaller gets within arm's reach, then shoot again from the new spot (at most once every 1.4 seconds, never through rock corners, and only to a spot still in range). Harpooners and other ranged foes don't make them back off.

## v0.4.74: Oracles mend (iteration)
- Oracles now heal: every 2.5 seconds each Oracle mends the most wounded friend within 3 tiles (followers and Zeus) for 6 hp, more at higher levels, with Favor, or with Zeus nearby. They do it while praying, walking or fighting, but not asleep. An Oracle or two behind the Hoplite line keeps it standing much longer.

## v0.4.73: the phalanx (iteration)
- Hoplites standing close together lock shields: each other Hoplite within 1.6 tiles cuts the damage they take by 15%, counting up to two neighbours (30% less). Keep your Hoplites in a block at the chokepoint rather than scattered.
- The tooltip shows it while it's working ("phalanx -30% damage"). Help screen explains it.

## v0.4.72: the Forge and the Cyclopes (iteration)
- New room, the **Forge** (key K, 125 gold a tile). A Forge of 9+ tiles brings **Cyclopes** through the Pilgrim Gate: big, slow, tough fighters (170 hp, heavy hammer, wage 50).
- Cyclopes work the Forge. Every 40 seconds of forging (faster in a neat, walled Forge, or with Favor or Zeus nearby) makes one set of **Bronze Arms** for a follower: +25% damage and +20% health, shown as a bronze breastplate. Hoplites get theirs first, then Archers, Oracles and Supplicants, highest level first.
- A Wall Breaker converted in the Penitentiary now becomes a Cyclops.
- Followers tab: a Cyclopes row with how far along the next Bronze Arms are, and an "armed" count per kind. Tooltips show Bronze Arms. Saves keep both.

## v0.4.71: Eagle's Sight (iteration)
- New power, **Eagle's Sight** (key B, 100 Faith, unlocks after 200 Faith earned): click anywhere on the map, even unseen rock, and Zeus's eagle reveals everything within 5 tiles for good. Good for scouting gem seams, the rival temple, or a raid's tunnel before it arrives.
- Help screen and README list the new key.

## v0.4.70: restful dorms, Zeus's bolts (iteration)
- Sleeping in a neat, walled Dormitory now cheers followers up (up to +0.5 mood a second at 125%); a sprawling open one makes them a little grumpy (down to -0.5 at 75%). 100% is neutral
- Kills with Lightning count as Zeus's own kills, so they level him up too

## v0.4.69: Tide Thieves (iteration)
- From raid 3, one raider in each raid is a **Tide Thief**: it sneaks to your nearest Treasury (only fighting what blocks its way), grabs up to 250 Offerings and runs home. Kill or knock it out on the way and you get the Offerings back; if it gets home they're gone
- Advisor warns when followers can't train because you're out of Offerings

## v0.4.68: training costs Offerings (iteration)
- Hoplites in the Barracks and Archers on the Range cost 1 Offering every 2 seconds each while they train (free once they hit the top level). With no Offerings they learn nothing, and their tooltip says so
- Gives late-game gold a use; early on it means digging gold matters more. Bot check: the 8-Hoplite march now leaves at 520s instead of 440s and still wins at minute 11

## v0.4.67: Wall Breakers (iteration)
- New Tidecaller: the **Wall Breaker**, a tough raider with a coral maul. Joins raids from raid 5 (one more every third raid, up to 2)
- Breakers smash a fortified wall in 20s instead of 90s, and they plan their route straight through your walls instead of going round, so the rest of the raid can follow them in. Acolytes can still shore the wall up
- Converted Wall Breakers become Hoplites
- Bot check: 20-minute game ran clean through raid 6

## v0.4.66: Zeus levels up (iteration)
- Zeus grows mightier with foes he slays himself: levels 2 to 5 at 3 / 8 / 15 / 25 kills (Poseidon counts as 5). Each level adds 15% hp and damage and heals him a little
- His level shows in the side panel and his tooltip, and is kept in saves

## v0.4.65: help update (iteration)
- F1 help covers the 90s walls, Acolytes shoring up walls, sticky dropped Acolytes, right-click cancelling, and lists all six Blessings (checked that it still fits at 1600x900)

## v0.4.64: Acolytes shore up walls (iteration)
- When a raider is hammering a fortified wall, up to 2 Acolytes rush to the inside of it and shore it up (top priority, and they don't flee while doing it). Each undoes 0.6s of hammering per second, so two Acolytes hold off one raider; two raiders still get through
- Bot check: 25-minute game with no attack ran clean

## v0.4.63: progress bars (iteration)
- Blocks your Acolytes are digging show a gold progress bar on top
- Fortified walls a raider is hammering show a red bar, so you can see how long it will hold

## v0.4.62: Hoplites lead sieges (iteration)
- Oracles, Archers and Supplicants still attack Poseidon's Throne, but for 40% of the damage. Hoplites (and Zeus) are the siege troops, so Archers can't safely shoot the Throne down from range
- Bot check on levels 2 and 3: no script errors; level 3 won at minute 10 with 8 Hoplites

## v0.4.61: wall alarm (iteration)
- When a raider starts hammering a fortified wall you get a warning with how long it will hold (J jumps there). At most once a minute
- Raiders hammering walls now make hit sounds

## v0.4.60: room preview (iteration)
- With a room picked, the tooltip shows how efficient it would be before you build: hover a tile, or Shift-drag a rectangle, e.g. "Shrine here: 9 tiles, 100% efficient (shape 100%, walls 89%)". It counts the room it would join

## v0.4.59: advisor spots sprawling rooms (iteration)
- The advisor now names your least efficient room (4+ tiles, under 80%) and suggests squaring it off and walling it in
- Bot check: a 30-minute game with no attack ran clean (no script errors, 11 raids held off)

## v0.4.58: every room cares about its shape (iteration)
- **Treasury** space now follows room efficiency: 375 to 625 gold a tile (500 for an open rectangle)
- **Penitentiary** prisoners convert faster in a neat, walled prison (90s at 100%, 72s at 125%)
- Hovering any room tile now shows its efficiency, Treasury and Penitentiary included
- A dropped Acolyte's tooltip says which job it's sticking to

## v0.4.57: wall stone lines up, raiders go round (iteration)
- The stone inside wall-top frames is now ian's rock top pixel for pixel, so the cobbles line up with the rock beside the wall (as in his original tile)
- Raiders price a fortified wall by how long it takes to break (90s), so they look for an open tunnel first instead of camping at a wall
- Bot check: raids reach the temple and get knocked out; the 8-Hoplite march wins at minute 9

## v0.4.56: closed wall frames (iteration)
- Wall-top gold frames are now closed at outside corners, wall ends and inside corners (a proper 5x5 corner square)
- Removed the silver quartz rock variant. The crack and moss variants are just as rare as before

## v0.4.55: joined wall tops (iteration)
- ian's `fortified_top.png` (gold-trimmed band, dark stone, spine and medallion)
- **Wall tops join up:** every piece (straights, corners, T-junctions, crossings, ends and inside corners) is cut from that one PNG while the game loads. The band shows only on sides facing floor or rock, the spine runs toward joined walls, and inside corners get a small gold square. Redraw the one file and every piece follows
- **Ivy on top:** each wall's top gets the same amount of ivy as its side (clean, light, medium or overgrown), creeping in from the open edges

## v0.4.54: ian's control and AI asks (iteration)
- **Right-click cancels anything picked:** a power, a room, a door, a trap or Sell (Zeus stays selected)
- **Dropped Acolytes stick to the task:** drop one on a claim job and it keeps claiming anywhere until nothing is left to claim (same for digging and fortifying), then returns to dig > claim > fortify. Replaces the 30-second "work within 1 block" rule
- **Acolytes can't be dropped on Poseidon's floor** (neutral floor and yours are fine)
- **Diggers line up:** up to 3 Acolytes on one rock now stand side by side in a row facing it
- **Every follower attacks Poseidon's Throne** when it's close and nothing else is (before, only Hoplites did)
- **Fortified walls hold:** a raider needs 90 seconds per fortified wall (was 12; Blessed Walls doubles it). Raids no longer punch a road into your temple for you, so dig your own tunnel to Poseidon. The bot now does, and wins at minute 6

## v0.4.53: tile variants, ivy walls (iteration)
- **Tile variants:** any tile can have extra looks named `<tile>_2.png`, `_3` ... Each map tile always picks the same one. `TILE_BASE_WEIGHT` in config makes some rarer
- ian's `fortified_side.png` (columns) plus 4 ivy versions: clean, light, medium and overgrown, mixed evenly
- Rare rock oddities (about 1 tile in 6 overall): a crack, a moss patch, a quartz vein on tops; a crack, hanging roots and moss on wall faces
- Art guide has a new Variants section
- `tests/screenshot.gd ... walls` fortifies the temple's walls for an art check

## v0.4.52: calmer claimed floor (iteration)
- ian's updated `claimed.png`: darker slabs and a smaller bolt

## v0.4.51: claimed floor (iteration)
- ian's `claimed.png`: cream tiled slabs with a golden thunderbolt

## v0.4.50: rock walls (iteration)
- ian's `rock_side.png`: rock wall faces to match his rock tops

## v0.4.49: rock tile, take three (iteration)
- ian's updated `rock_top.png`

## v0.4.48: darker rock (iteration)
- ian's second `rock_top.png`: darker grey cobbled rock, so the temple stands out

## v0.4.47: ian's first tile (iteration)
- `art/tiles/rock_top.png`: ian's cracked rock top, drawn in LibreSprite. Tiles seamlessly

## v0.4.46: room shape matters (iteration)
- Every room now has an **efficiency** score, from 75% to 125%:
  - half is **shape**: how much of its bounding rectangle the room fills (a neat rectangle is 100%)
  - half is **walls**: how much of its edge is rock, fortified wall or a **Bronze Door**. One open doorway is free
  - an open rectangle in a big hall comes out at 100%, so old temples play the same
- It speeds up training (Barracks, Archery Range), Oracle prayer (Shrine), sleep and healing (Dormitory), olive growth (Olive Grove) and Statue Faith
- Hover a room tile to see e.g. "Barracks 9 tiles, 100% efficient (shape 100%, walls 100%)"
- Bot check: 6-Hoplite rush still wins at minute 11

## v0.4.45: cleaner panel, free Possess (iteration)
- **Right-click cancels** a picked power (before, it would drop or move Zeus)
- **Possess is free** (no entry cost, no drain)
- **Side panel trimmed** to things you can't already see on the map: no more "Beds free", "Olives on floor" or "Gate claimed". The gate line only appears when it's blocking new followers (for example "Gate needs free beds")

## v0.4.44: ian's playtest asks (iteration)
- **Start with 1,000 Faith**
- **Summon Acolyte gets pricier** the more you have: 40 + 20 per Acolyte you already own
- **Drop focus:** a dropped Acolyte spends 30 seconds on dig, claim and fortify jobs within 1 block of where it landed, then goes back to the normal dig > claim > fortify > carry order
- **Supplicants:** a low-level follower who comes through the Pilgrim Gate when you have none of the needed rooms (Barracks, Shrine, Archery Range) but spare claimed floor. Up to 6, one per 6 free tiles, no bed needed. They pray near the Throne for a little Faith
- **Fortified corners:** when two fortified walls meet at a corner, Acolytes fortify the corner block too
- **Gold pouch:** Acolytes carry up to 600 gold without stopping work. When their jobs run out (only fortifying left) they drop it at storage before going back to normal
- **Art guide** rewritten around LibreSprite: canvas sizes, seam check with Tiled Mode, PNG export into `art/tiles/`

## v0.4.43: late-game Blessings (iteration)
- A 45-minute bot game ran clean (no script errors) but ended with 15,000 unspent Faith, so there are two pricier Blessings:
  - **Aegis** (1,200): Zeus and the Throne of Olympus take 25% less damage
  - **Thunder Lord** (1,500): Lightning Bolt strikes a 3x3 area
- Powers tab is a little more compact so all six Blessings fit

## v0.4.42: advisor knows the new tools (iteration)
- Advisor suggests a Spike Trap or Gorgon's Gaze once raids keep coming and you have gold to spare
- After 15 minutes it warns when Poseidon's Tide Diggers have spread his floor a long way

## v0.4.41: help update (iteration)
- The F1 help screen has a new "World" line covering orichalcum, traps, Tide Diggers and omens (checked that it still fits at 1600x900)

## v0.4.40: Statue of Zeus, tidier Rooms tab (iteration)
- New room: **Statue of Zeus** (U, 250 a tile). Followers within 4 tiles of a statue slowly cheer up, and each statue tile adds a trickle of Faith
- The Rooms tab is now two columns with short names (hover a button for the full name and cost), so there is room to spare. The tool line shows the cost per tile while building
- Art: `room_statue.png` added to the art spec

## v0.4.39: Tide Diggers (iteration)
- Poseidon now has two **Tide Diggers** (small, with a pick) who dig out rock around his temple and claim it as his floor, slowly growing his territory up to 11 tiles from his Throne (about 7 tiles a minute)
- They barely fight. Kill them to stop the growth, or capture one: a converted Tide Digger becomes your Acolyte
- A lost Digger is replaced every 2 minutes while his Throne stands
- Your Acolytes can still claim his floor back once your tunnels reach it

## v0.4.38: fullscreen (iteration)
- **F11** switches fullscreen on and off (title screen and in game); also a checkbox in Options. Remembered between games

## v0.4.37: options (iteration)
- **Options** window on the title screen and in the pause menu: sound volume, camera speed, scroll at the screen edge on/off, floating numbers on/off
- Saved in `user://settings.json`, so they stick between games

## v0.4.36: a little life (iteration)
- Units waddle side to side as they walk (faster walkers waddle faster) and lean into every blow they strike
- Possessed followers waddle too

## v0.4.35: pause menu (iteration)
- Pausing (P or Space) now shows buttons: Resume, Save game, Load game, Help and Title screen

## v0.4.34: title screen (iteration)
- The game now opens on a **title screen**: New game, Continue saved game (your F5 quicksave), and Quit
- After you win a temple, a level picker appears there so you can start straight at any level you have reached (progress is kept in `user://progress.json`)
- The Victory/Defeat screen has a Title screen button
- `tests/title_check.gd` screenshots the title screen

## v0.4.33: possession fixes (iteration)
- Loading a game (F9), Play again or Next temple while possessing a follower no longer leaves the mouse pointer hidden
- Pausing while possessing frees the mouse pointer so you can use the panel; unpausing grabs it again. The view no longer turns while paused
- Winning or losing while possessed returns you to the normal view

## v0.4.32: omens and camera keys (iteration)
- **Omens:** every 4 to 6 minutes (first at minute 4) something happens:
  - Festival of Zeus: followers cheer up and Oracles pray twice as hard for a minute
  - Bountiful harvest: 8 olives fall in your Groves
  - Wandering pilgrim: a free follower arrives at the gate, even without a bed
  - Calm seas: the next raid is 60s later
  - Storm surge (bad): the next raid is 45s sooner
- **H** moves the camera to your Throne; **Z** selects Zeus and looks at him

## v0.4.31: retreat and rest (iteration)
- Followers no longer fight to the death on their own: below 20% hp (Hoplites) or 30% (Oracles, Archers) they shout "Retreat!", ignore enemies for 6s and run to their bed
- Out of combat, a follower under half health goes to bed and sleeps until healed (they used to wake as soon as they were rested)
- Followers answering a Call to Arms or marching with Zeus still stand and fight
- Hover text shows "Retreating to heal" / "Resting to heal"

## v0.4.30: traps (iteration)
Traps are painted onto claimed floor like rooms (Rooms tab, sell for half back), one per tile. Tidecallers who step on one spring it:
- **Spike Trap** (T, 120): 45 damage to everyone on the tile, re-arms after 6s
- **Gorgon's Gaze** (Y, 200): a stone head whose glowing eyes stun every Tidecaller within 1.6 tiles for 4s, rests 15s
- Good in the tunnel from the gate and in front of a Bronze Door
- Art: `trap_spikes.png`, `trap_gaze.png` floor tiles added to the art spec

## v0.4.29: Harpooners and orichalcum (iteration)
- New enemy: the **Harpooner** throws harpoons from 4 tiles. One joins raid 4, two from raid 6, up to three. A converted Harpooner becomes an Archer
- New tile: **orichalcum**, the gods' own metal (orange blocks). Two seams sit a medium tunnel from home. Mark one and Acolytes mine 40 gold a chunk from it forever; unmark it when you need them elsewhere. Raiders can't tunnel through it
- Why: bot games showed gold running out around minute 17, after which wages went unpaid and armies stopped growing. With orichalcum the treasury stays full
- Art: `orichalcum_top.png` / `orichalcum_side.png` added to the art spec

## v0.4.28: Possess (iteration)
- New power **Possess** (V, unlocks at 250 Faith earned): click a follower and the camera drops in just behind them
  - WASD walk, mouse (or Q/E) turns, left-click strikes the enemy in front (Archers shoot), Esc or right-click leaves
  - Hoplites can hack at Poseidon's Throne while possessed
  - The possessed follower fights 30% harder; it costs 40 Faith to enter and 2 Faith a second to stay
  - Ends by itself when Faith runs out, the follower dies or Zeus falls
- A status line at the bottom shows hp and Faith while you are inside

## v0.4.27: polish (iteration)
- Advisor has three new tips: build an Archery Range when raids keep killing followers, spend piled-up Faith on Blessings, and a hint about relics if none is found after 10 minutes
- The hover tooltip no longer shows through the Victory/Defeat screen
- Sharper Bronze now says it boosts all followers (it always did, Archers included)

## v0.4.26: next temple (iteration)
- After a victory the end screen offers **Next temple (level 2, 3, ...)**: a new map (different gold, rock and relic spots) and tougher Tidecallers
- Each level: enemies +15% hp and damage, Poseidon's Throne +25% hp, raids 12% sooner, one more starting guard
- The panel title shows the level; it is saved with F5. "Play again" replays the same level
- Bot check: level 2 won at minute 14 with 6 Hoplites, level 3 at minute 17 with 11

## v0.4.25: Archers (iteration)
- New follower: the **Archer**. Fragile (70 hp) but shoots arrows from 4.5 tiles, so they pick off raiders while Hoplites hold the line. Wage 35
- New room: **Archery Range** (key =, 100 per tile). A Range of 6+ tiles attracts Archers through the Pilgrim Gate; they train there like Hoplites
- Archers have their own row in the Followers tab. Room buttons are a little more compact so the list still fits
- Art: `room_range.png` added to the art spec

## v0.4.24: buried relics (iteration)
Exploring now pays off. Four small chambers are hidden in the rock, each with a glowing relic on a pedestal. Dig to one and the Acolyte who claims its tile takes it:
- **Golden Fleece:** +1,500 gold
- **Laurel of Victory:** every follower gains a level
- **Amphora of Plenty:** 12 olives spill around the Throne
- **Winged Sandals:** the whole map is revealed
- Hover a relic to see what it does. Relics found are saved and shown on the end screen

## v0.4.23: game speed (iteration)
- **F** cycles game speed x1, x2, x3 (shown top right). The camera and messages keep normal speed. Quickload and Play again reset it to x1

## v0.4.22: Blessings (iteration)
Faith used to pile up into the thousands late in a game. Now spare Faith buys permanent **Blessings** (Powers tab, each once per game):
- **Blessed Walls** (300): raiders take twice as long to dig through fortified walls
- **Bountiful Groves** (250): olives drop 50% faster
- **Sharper Bronze** (400): Hoplites and Oracles deal 15% more damage
- **Swift Pilgrims** (300): followers arrive every 12s instead of 20s
- Saved with F5. Panel tidied so everything fits at 1600x900 (long button labels are clipped instead of widening the panel)

## v0.4.21: scales to your screen (iteration)
- The game now scales its interface to the window: on a 1080p or 1440p monitor (or a resized or maximised window) the panel and text grow to match instead of staying small. Wider screens show more of the map. Clicking units and tiles was checked at 1920x1080
- Checked performance: a full map redraw takes about 2 ms, and the game logic well under 1 ms a frame

## v0.4.20: Divine Prod (iteration)
- **Middle-click** (or **Ctrl+click**) one of your Acolytes or followers to prod it: for 12 seconds it digs, claims, trains and fights 40% harder and moves 25% faster. Each prod costs it 4 health, and followers lose 5 mood. Useful to rush a tunnel or a claim before a raid
- "Hurry!" floats above the prodded unit

## v0.4.19: powers unlock with Faith (iteration)
- Like research in the genre, the stronger powers unlock as your temple earns Faith over the whole game (spending doesn't undo it): **Divine Favor at 150**, **Thunderclap at 400**, **Call to Arms at 700**. Lightning and Summon Acolyte are available from the start
- Locked powers show their progress in the Powers tab ("unlocks at 230 / 400 faith earned"), and each unlock is announced
- Change the thresholds with `POWER_UNLOCK` in `scripts/config.gd` (set them to 0 to have everything from the start)

## v0.4.18: advisor (iteration)
- An advisor message (lavender, "Advisor: ...") points out problems you might miss: storage full with Acolytes holding gold, followers starving (no Grove, or not enough olives), followers with no bed, a gate that nobody will come through yet, unhappy followers about to leave, and running short of Acolytes
- At most one tip every 15 seconds, and the same tip at most every 2 minutes

## v0.4.17: jump to events (iteration)
- **J** moves the camera to the latest important event: a raid setting out, Poseidon leading one, intruders in your temple, the Throne under attack, a door smashed, a new follower, a convert or a level-up
- The minimap flashes a yellow box around that spot for 6 seconds, and the alarm messages say "(J to look)"

## v0.4.16: Call to Arms (iteration)
- New power **Call to Arms** (C, 60 Faith): click any open tile you can see. A golden banner goes up and every follower drops what they're doing and rushes there for 30 seconds, fighting whatever comes near. Starving or exhausted followers ignore it
- Good for holding a Bronze Door when a raid hits, or gathering an army before marching with Zeus

## v0.4.15: torches and ranks (iteration)
- Fortified walls get a torch every few tiles, facing your floor, so a well-kept temple glows
- Soft glow (bloom) on flames, orbs and lightning
- Hoplite helmet crests change colour with rank: red, orange, gold, blue, purple, then white at level 6

## v0.4.14: unit gear (iteration)
- Placeholder bodies now have gear so you can tell units apart at a glance: Acolytes carry a pick and a rope belt; Hoplites have a round bronze shield, a spear and a red helmet crest; Oracles wear a hood and carry a staff; Tide Raiders have a fin crest and a harpoon; Tide Priests wear a conch-shell mitre; Poseidon has a golden crown with his trident
- `tests/screenshot.gd -- out.png units` shows a close-up line-up (see docs/screens/v0.4.14-units.png)

## v0.4.13: Poseidon takes the field (iteration)
- **Poseidon leads every fourth raid himself** (if he's in good health), announced when it sets out
- **Tidal Surge:** every 15s, if your units are within 2.5 tiles, he hits them all for 15 and stuns them for 2s (blue ring)
- **Retreat:** below 35% hp he breaks off and goes home, where he heals 3 hp/s. Catch him on the way back
- He respawns as a guard. Scripted player: a 6-Hoplite rush wins at about minute 9, an 11-Hoplite army at about minute 17; an idle temple falls at about minute 10

## v0.4.12: fixes from a review pass (iteration)
- Fix: a slain Poseidon became visible again a moment after dying (bug since v0.4.3)
- Fix: the first goal could get stuck if you never dug the gold beside the temple. Any gold now counts
- Fix: a knocked-out Tidecaller in your hand was listed as "Olive"
- Checked: a 60-minute scripted game runs with no script errors

## v0.4.11: help screen and stats (iteration)
- **F1** opens a one-page how-to-play covering goals, digging, followers, rooms, Zeus, the hand, powers, prisoners, camera and keys, plus your stats so far. The hint bar mentions it
- The Victory and Defeat screens show stats: time, gold mined, Tidecallers slain, converted, most followers, followers and Acolytes lost, and how often Zeus fell

## v0.4.10: Bronze Doors (iteration)
- New build option: **Bronze Door** (key -, 150 per tile). Put one in a corridor on your floor. Your units walk straight through it
- Tidecallers have to stop and hammer at a door for 25 seconds before it breaks, and the break is announced. Raiders avoid doors when digging around one is cheaper, so fortify the walls beside a door to make it really hold
- Fix: raiders no longer freeze when the unit they're chasing can't be reached, and re-routing no longer resets their digging progress
- Panel: Sell and Dig share one row to make room

## v0.4.9: Zeus guards and inspires (iteration)
Based on your earlier idea that the deity could "boost morale, help tasks or guard an area":
- **Divine presence:** your Acolytes and followers within 3 tiles of Zeus dig, claim, train and fight 25% harder (this stacks with Divine Favor). He already lifted mood
- **Guard (G):** with Zeus selected, press G and he holds that spot. He goes after any enemy within 6 tiles of it, then walks back. Any move or attack order ends guarding
- Scripted player: a 6-Hoplite rush wins at about minute 11, a 10-Hoplite army at about minute 24

## v0.4.8: quicksave (iteration)
- F5 saves, F9 loads (one slot, `user://quicksave.json`). It keeps the map and what you've explored, rooms, dig marks, Offerings, Faith, timers, both thrones, Zeus and Poseidon (including respawn timers), and every Acolyte, follower (level, hunger, energy, mood) and Tidecaller
- Not saved: jobs in progress, gold being carried, olives on the floor and knocked-out captives. Everyone simply picks up new work after loading

## v0.4.7: floating numbers (iteration)
- Damage floats up from anything hit (red when it's yours, white when it's theirs), healing in green, gold in yellow when Acolytes bank it, and "Level N!" on level-ups
- Turn them off with `SHOW_POPS` in `scripts/config.gd`

## v0.4.6: goals (iteration)
- The side panel shows your next goal (9 in all): dig the gold, claim the gate, Dormitory and Barracks, 4 followers, a 9-tile Shrine, a Penitentiary, find Poseidon's temple, slay Poseidon, destroy his Throne
- Each finished goal is announced with a chime
- Minimap is a little smaller so the panel fits at 1600x900

## v0.4.5: balance pass (iteration)
Tuned with a new scripted player (`tests/bot.gd`) that digs, builds, defends and attacks. Before: it went broke after the first two gold tiles and lost at minute 15. Once it had gold, it won by minute 8.
- **More gold:** 22 bigger gold seams instead of 12 small ones, plus two guaranteed 3x2 seams a short tunnel from home (north and south-west)
- **Gold shows through the darkness**, so you can plan tunnels to it. Only open spaces (caves, the lake, Poseidon's temple) stay hidden
- **Acolytes run from danger:** when an enemy comes within 3.5 tiles they drop their work and run to Zeus, or to the Throne if Zeus is busy fighting or dead
- **Gate status explains itself:** the panel says when the gate needs a Barracks or Shrine, or free beds
- **Pilgrims balance out:** with both a Barracks and a Shrine, the rarer kind arrives first
- **Raids are gentler and capped:** 180s apart at first, shrinking 10s each, minimum 100s. They stop growing at 6 raiders and 2 priests
- **Poseidon's temple is tougher:** 4 guards at the start, plus one more every 90s up to 9 (every fourth is a priest). Poseidon has 450 hp and hits for 26. His Throne has 4,000 hp
- **Thrones are warded:** followers do 35% damage to a throne and Lightning 25%. Zeus does full damage, so bring him along
- **Faith:** Oracles pray for 0.75/s (was 1.5). Powers can only be cast on explored tiles
- Results: a 6-Hoplite rush wins at about minute 10, a turtling player holds for 40+ minutes, and an idle temple falls at about minute 10

## v0.4.4: placeholder sounds (iteration)
- 17 sound effects generated in code at start-up, so no audio files are needed: digging taps, rock breaking, gold clink, claim, sword hits, lightning, thunderclap, summon, favor, level-up and new-follower chimes, raid and Throne alarms, deaths, pick up and drop, prisoner locked up, victory and defeat
- World sounds get quieter the further they are from the camera; alarms always play at full volume
- M toggles sound. `SFX_VOLUME_DB` in config sets overall loudness. Drop a `.wav`/`.ogg` with the same name into `art/sounds/` to replace any sound (names in ART_SPEC.md)

## v0.4.3: unexplored darkness (iteration)
- Rock you haven't dug near is drawn as dark unknown stone, so gold veins, the lake and Poseidon's temple stay hidden until you tunnel close. Anything you can walk to from your Throne is revealed, along with the walls around it, and stays revealed
- The Pilgrim Gate and Poseidon's Throne are always shown as landmarks
- Tidecallers in unexplored areas are invisible (also on the minimap) until they come into the open; when their raids tunnel into you, the tunnel reveals the way back to their temple
- You can still mark unexplored rock for digging, but you can't drop anything there
- Turn it off with `FOG_OF_WAR` in `scripts/config.gd`

## v0.4.2: Penitentiary, capture and conversion (iteration)
- New room: **Penitentiary** (key 0, 125 offerings per tile, bars on each tile). Each tile is one cell
- While you have a free cell, Tide Raiders and Priests are knocked out instead of killed (Poseidon can't be captured)
- Acolytes carry knocked-out Tidecallers to a free cell. This is their lowest priority, after dig, claim and fortify, as you asked. You can also pick a captive up with left-click and drop it onto a cell yourself
- A captive left lying for 40s dies. After 90s in a cell, a prisoner turns to Zeus: raiders become Hoplites, priests become Oracles
- With every cell full, enemies die as before

## v0.4.1: levels and Zeus's retinue (iteration)
- Hoplites and Oracles level up (to 6) from training or praying, plus 15 xp per kill: +12% hp and +15% damage per level, Oracles pray 15% better per level. Level-ups are announced; the tooltip shows level and hp, the Followers tab shows the best level
- **Retinue:** when you order Zeus to move or attack, followers within 3 tiles fall in behind him for 25s (unless starving or exhausted). March him to Poseidon's temple with an escort
- Followers can be dropped on any open floor within 2.5 tiles of Zeus, not just your own floor

## v0.4.0: announcements and pause (iteration)
- Messages at the top of the screen for things you need to know: raid warning 15s ahead, raid setting out, intruders in your temple, Throne under attack, Zeus fallen and returned, Poseidon slain, Thrones broken, gate claimed, follower arrived, left or died, payday paid or unpaid
- P or Space pauses the game; you can still look around, use the panel and the minimap

## v0.3.1: Poseidon's Tidecallers (END OF THE ORIGINAL PLAN)
This is the last step of the original three-milestone plan: level 1 is playable from start to victory or defeat.
- Poseidon's temple in the east: sea-green floor, a coral-and-bronze Throne (1,500 hp), Poseidon himself (320 hp, trident) and 2 guards
- Raids: the first comes after 5 minutes, then every 150s, 15s sooner each time (min 60s). Raids grow: 2 raiders, then 3, then 4 with a priest, and so on
- Tide Raiders tunnel through rock toward your Throne (3s per rock tile, 12s per fortified wall, so fortifying really matters) and fight anything within 4 tiles
- Tide Priests heal wounded Tidecallers
- Your side fights automatically: Hoplites engage within 6 tiles, Oracles cast from 3.5 tiles, Acolytes only hit back at enemies right beside them, Zeus defends within 3 tiles
- Right-click an enemy with Zeus selected to attack it; right-click Poseidon's Throne to smash it. Hoplites near Poseidon's Throne attack it on their own
- Lightning Bolt also damages Poseidon's Throne
- Your units take 20% less damage on your own floor
- Acolytes can claim Tidecaller floor, so you can push your territory into their temple and drop followers there
- Each kill gives 10 Faith (50 for Poseidon). Poseidon respawns like Zeus while his Throne stands
- **Victory:** Poseidon dead and his Throne destroyed. **Defeat:** Zeus dead and your Throne destroyed
- Panel: next raid timer and Poseidon's Throne hp; minimap shows enemies in red and Poseidon in blue
- Left alone with no player input, the temple falls in about 12 minutes (tests/soak.gd)

## v0.3.0: Zeus in danger, and his powers
- Health for every unit, with a bar over anyone hurt; olives heal 40 hp, sleep heals over time
- Zeus has 300 hp (about three Hoplites). If he dies he returns at the Throne after 3 minutes (+1 minute each later death, max 5)
- The Throne of Olympus has 1,500 hp and can't be repaired. **You lose only when Zeus is dead and the Throne is destroyed**, in either order; Victory/Defeat screen with Play again
- Powers tab (keys 6 to 9), paid in Faith, half price within 4 tiles of Zeus:
  - Lightning Bolt (50): 60 damage to enemies on a tile
  - Summon Acolyte (100, +25 each time): works even while Zeus is dead
  - Divine Favor (80): full heal, then 30s of +50% damage and work and +30% speed
  - Thunderclap (150): stuns enemies within 2.5 tiles for 5s
- While Zeus is dead every power except Summon is greyed out
- Panel shows Zeus's hp or respawn countdown and the Throne's hp

## v0.2.2: side panel UI
- Left-hand panel inspired by classic keeper games: title, minimap (click or drag to move the camera), Offerings with a storage bar, Faith, beds, olives on the floor, payday timer, gate status
- Tabs: **Rooms** (build buttons with tile counts, Sell, Dig), **Powers** (placeholder until v0.3.0), **Followers** (counts, what each group is doing, average mood; click a row to pick one up, right-click a row to jump the camera to them)
- Tool and "in hand" readouts
- Hover tooltip: follower activity, mood, hunger and energy; tile and room names; marked tiles; gate status

## v0.2.1: olives, drops, priorities
- Olive Grove trees drop olives on the floor; hungry followers fetch and eat them
- Pick up an olive and drop it on a follower to feed them instantly
- Acolytes and olives can be dropped on any open floor; other followers only on your floor
- Acolyte job priority: dig > claim > fortify (> carry creature, reserved for prisons/conversion)

## v0.2.0: milestone 2 (build and attract) + Pilgrim Gate
- Rooms: Treasury, Dormitory, Olive Grove, Shrine, Barracks; sell for half
- Treasury storage and gold piles; Faith from the Throne and praying Oracles
- Hoplites (Barracks) and Oracles (9+ Shrine tiles) arrive through the claimed Pilgrim Gate when a bed is free
- Needs, wages, mood, leaving; Zeus lifts nearby mood

## v0.1.0: milestone 1 (dig and claim)
- Grid map, camera, paint/rectangle digging, Acolytes dig, claim, fortify and carry gold; shared digging; pick up and drop; Zeus moves
