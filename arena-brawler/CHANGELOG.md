# Hubris changelog

## v0.129.0 (2026-12-31 15:57 UTC): Read the Name
- Names over heads are a little bigger and brighter, and the word above them (Stunned, Blinded and so on) has moved up, so its timer no longer runs through the name.
- The card that announces your side's ultimate now sits below the news on the left instead of covering the third line.

## v0.128.0 (2026-12-31 15:48 UTC): Blue Is a Friend
- An enemy's shield is no longer the same blue as an ally: it is pearl with a hint of the enemy color, also with yellow or magenta enemies.
- Allies no longer carry words like "Unstoppable" or "Rapid shots" over their heads, which piled up over names in team fights. You still see them over enemies and yourself.

## v0.127.0 (2026-12-31 15:37 UTC): One Name Each
- Practice range: the First Steps card no longer lies over the champion switcher, and all champions now fit in four even rows.
- Every ability name now belongs to one champion. Renamed: Horus's Falcon Grip, Quetzalcoatl's Lord of the Dawn, Asushunamir's Past the Porter, Tiresias's Reading the Birds, Sequana's Upper Seine, Thelxi's On the Tide, Thor's Hammer Down and Hermaphroditus's Salmacis' Spring.
- Ability signs, the words over heads and the descriptions now use the same names for the same effect (Exposed, Brittle).
- Four boon texts now also mention the shield they give (Raijin, Uriel, Itztlacoliuhqui, Dullahan).
- "Allies" and "enemy" everywhere instead of a mix with "friends" and "foe" in the settings and the practice range.
- Balance after 600 bot matches: a little more health for Caer Ibormeith, Pythia, Hephaestus, Geb, Hyacinthus, Medusa, Mordred, Hou Yi, Enkidu and Heimdall (Caer and Pythia also hit a bit harder); a little less for Zurvan, Barbatos, Hecate, Itztlacoliuhqui, Khione, Arachne and Wukong (Zurvan and Barbatos also hit a bit softer).

## v0.126.0 (2026-12-31 15:04 UTC): Travelling Light
- Memory no longer grows from match to match. After fourteen matches the game used over 940 MB, now it stays at about 565 MB. This matters most in a browser.
- Fixed a small leak: some thrown things and marks left an invisible piece behind every time, a few each second.
- New tests: every ability is cast and compared with its text's promises, random button presses for a minute, long matches, and whether a controller reaches every button. No further faults found.

## v0.125.0 (2026-12-31 14:30 UTC): Nothing Gives Them Away
- Fixed: an enemy who turned invisible still showed the red ring at their feet, and walls near them went see-through. Now nothing gives them away.
- Fixed: bots never used the ultimates of Khione, Guinevere, Lakapati, Tiresias, Ganymede and Asushunamir, and hardly those of Baba Yaga and Sequana. They also skipped several smaller abilities, such as Geb's right click, Arthur's Round Table and Hades' R. They use all of them now.
- Blinded, Can't heal, Brittle and Marked have a sign over the champion's head, like Stunned and Charmed already had.
- Words over a champion's head match the ability texts: Marked (was Signed), Blinded (was Blindfolded), Can't heal (was Withered), Exposed (new, takes 25% more damage). When several apply, the worst one shows.
- 16 ability descriptions now mention something they left out, such as the stun in Raijin's counter and the bleeding from Mordred's, Bastet's and the changed Cú Chulainn's 1.
- Balance after some 580 matches between bots. A little stronger: Gawain, Ah Puch, Heimdall, Sequana, Pythia, Eitri. A little weaker: Zurvan, Atalanta.
- A tall MVP's hat no longer covers the word Victory.

## v0.124.0 (2026-12-31 13:50 UTC): Fair Weather
- Balance, about 5% each, after 590 matches between bots. A little weaker: Cú Chulainn, Bastet, Zephyrus, Hermaphroditus, Zurvan, Gilgamesh, Dionysus. A little stronger: Caer, Merlin, Arthur, Uriel, Freya, Ek Chuah, Quetzalcoatl, Lilith.
- Merlin's Falling Star lands a little sooner.
- Leaps and dashes: Achilles leaves red feathers from the helmet, Patroclus leaves olive leaves and Ek Chuah leaves cacao, where all three left the same brown dust.
- Clouds drift apart and no longer tumble like stones.

## v0.123.0 (2026-12-31 13:26 UTC): Steady Hands
- Quick abilities move smoothly. Before, the arm jumped from drawn back to thrown in a single picture when an ability was let go fast.
- Main attacks of melee champions have a slightly longer visible swing. Damage lands at the same moment as before.
- Arms lifted straight up no longer swing round from behind the body.

## v0.122.0 (2026-12-31 13:14 UTC): What It Leaves Behind
- Shots trail and flash in what they are made of. Lightning zigzags, water leaves drops, petals and leaves wave behind, stone and bone crumble, stars and frost glitter, clouds puff, and arrows and bullets leave one thin line.
- The flash when a shot leaves the hand and when it lands has the same shape: a flower for Persephone, a splash for Tiamat, a star for Chang'e.

## v0.121.0 (2026-12-31 12:45 UTC): On Guard
- Champions hold their weapons their own way, standing and walking. Arthur keeps the sword upright, Lancelot levels the lance, Mordred aims low, Cú Chulainn lifts the spear to throw, Uriel holds the sword high, Patroclus crouches behind the shield, and Wukong and Gilgamesh rest theirs on the shoulder.
- Charges push the champion's own element ahead of them: lightning, water, stone, fire, ice and more.
- The codex shows the whole champion: wings and weapons are no longer cut off at the sides.
- Less stutter the first time a mount or an animal form appears.
- Bastet is a little weaker. Fafnir and Lilith are a little stronger.

## v0.120.0 (2026-12-31 12:14 UTC): Claws, Fire and Water
- Melee swings leave twelve different kinds of mark in the air: claws, fire, water, lightning, broken stone, light, wind, leaves, shadow, two blades, ice and plain steel.
- Every counter has a stance of its own that is held until the blow comes, and the champion's own things circle inside the same orange shell. When it works, they strike out.
- Leaps differ: Raijin and Cú Chulainn somersault, Quetzalcoatl spins, Uriel dives head first, Hou Yi kicks, Tu'er Shen hops, Hun Batz swings. Teleports and thrown abilities got many new gestures too.
- Shots break into what the champion's magic is made of when they hit, and the flash no longer covers the target.
- An ultimate from both bars is drawn as large as it really reaches.
- Fixed: Light Feather and Closed Fist gave health instead of costing it.

## v0.119.0 (2026-12-31 11:38 UTC): Horses, Hawks and Second Cups
- C cancels everything you have under way: charges, breaths, dashes, leaps and ultimates. A cancelled ability is back after 3 seconds. The main attack has no such wait. Fafnir's ultimate now really stops.
- Every counter does something of its own when it is hit: a leap for a moment, a trade of places, a blow stored for later, energy taken, a stronger next attack and more. No two are alike. When a counter gives you a second move, its key says "Again!".
- Ultimates cost between 80 and 130 energy, depending on how strong they are. Cú Chulainn's bar fills to the end now.
- New row of runes, Cup. Second Cup gives a second energy bar in violet: fill both and the ultimate is far stronger and everything else is ready again. Small Cup makes the ultimate cheaper and weaker.
- The knights no longer share a dash. Arthur rides through enemies, Lancelot charges with a couched lance, Gawain's horse jumps walls, Galahad rides to an ally and shields them, Mordred slips through the shadows and Guinevere dances away and leaves healing flowers.
- Merlin really turns into a stag, and into a hawk for the dash.
- More champions ride or change shape when they move: Heimdall, Thor's goat chariot, Dionysus on a leopard, Ra's boat, Poseidon's water horse, Enkidu among gazelles, Caeneus among centaurs, Freya, Horus, Lilith, Caer Ibormeith, Camazotz, Bastet and more. Others got their own way of dashing.
- Breath attacks are one rolling cloud from the mouth to the end of their reach. Fafnir's is called Venom Breath and sits on Q.
- Lancelot is from France, as in the story.
- The Labours are gone from the game.

## v0.118.1 (2026-12-27 14:05 UTC): Casual queue in the browser fixed
- Fixed: whoever joined the casual queue second in a browser could be told that the server cannot be reached.

## v0.118.0 (2026-12-27 13:53 UTC): Online play in the browser
- Browser players can play online. Casual finds a match with whoever is waiting, and "With friends" gives a five letter room code. Bots fill the empty places.
- Browser players connect straight to each other, so they can find out each other's internet address. The game says so on both pages. Very strict networks may not get through.
- Browser players and Windows players cannot meet in one match.

## v0.117.0 (2026-12-27 13:15 UTC): Ten more champions, a codex, brighter abilities
Ten more champions, 81 in all:
- Fighters: Dionysus and Gilgamesh. Tanks: Caeneus and Enkidu. Ranged: Zephyrus, Antinous and Hermaphroditus. Support: Ganymede, Tiresias and Asushunamir.
- Each comes with a kit, effects, icons, sounds, a model and a story of their own.

A codex, on the main menu:
- One page for each of the 81 champions with their best known story and where it was first told. The search finds a name or a pantheon, and "Try in practice" starts the practice range with whoever you are reading about.

Abilities look like more:
- Every ability throws light on the floor and the champions around it. The arena goes a little darker for the length of an ultimate.
- Things in flight leave a trail, lightning forks and flickers, and a swung weapon draws its arc through the air.
- Whatever lands on a spot can now be seen coming. It falls from above, gathers in a spiral, or cracks the floor and rises out of it, in the shapes of the champion who sent it.
- Charges push a wave of air ahead of them. Khepri's and Hyacinthus's suns light the floor before they arrive, and Thoth's signs are written stroke by stroke.
- Flying pieces that used to cover a whole fight are smaller.

Browser version:
- Hubris runs in a browser: practice and matches against bots, with sound, full screen and your settings and profile kept in that browser. Playing with other people is not in the browser version yet.

## v0.116.0 (2026-12-27 11:03 UTC): Arthur's court, Bastet, Lakapati and Cú Chulainn
- Seventy-one champions, eleven of them new. Arthur's court: Arthur and Galahad (tanks), Lancelot, Mordred and Gawain (fighters), Merlin and Morgan le Fay (ranged), Guinevere (support). Also Bastet (fighter) and Lakapati (support, they/them, Tagalog giver of fields and rice).
- Lancelot and Guinevere are a pair: both walk faster near each other.
- Champion select, online select and the switcher in practice have a search box. Type a name, a role or a pantheon, or pick a pantheon from the list.
- Inside the game every champion has a number, in the order they were added. Raijin is 1, Lakapati 70, Cú Chulainn 71.
- Lancelot's flurry and Mordred's cuts have effects of their own: a point of light that runs out to the end of its reach.
- Cú Chulainn (fighter, number 71). His ultimate, Ríastrad, takes 130 energy instead of 100 and turns him into his battle form until the match is over: another model, more health, and nine other abilities with an ultimate of their own, the Gáe Bolg. Boons and runes carry over. His page has a button that shows both sets.
- Online: a guest now sees the lines of hooks, chains and threads. They were missing on every screen but the host's since v0.114.0.

## v0.115.0 (2026-12-27 09:44 UTC): Right click defends
- Right click now defends (shield, counter, wall, heal) and Q attacks, for every champion who has one of each: 35 champions had the two swapped. Hades keeps his hook on right click and his counter on Q.
- Breaths (Asag, Fafnir, Eitri, Set) are channels of about two and a half seconds. The breath stays at the mouth and turns with you, and the floor shows how far it reaches. You walk a little slower, C stops it, and so does any other ability.
- Every ability that goes on for a while is larger and hits harder, because it can be interrupted. C stops all of them.
- Melee swings stay live for a fifth of a second and move with you, so walking into someone during the swing hits them. Nobody is hit twice by one swing.
- Walls that champions raise stop enemies on foot and dashing, as well as their shots. Leaps still go over, and your own side walks through.
- Achilles and Patroclus hold a big round shield out in front of them for as long as they block. Anyone who counters or reflects stands braced, with their weapon up.
- The practice range has a sixth dummy that shoots arrows at you, to dodge, block or counter. You heal up when nothing has hit you for a moment.

## v0.114.0 (2026-12-27 09:26 UTC): Plain words, counters and a hook
- Every ability and every bio is rewritten to say plainly what happens. The numbers sit on their own line above it.
- Hades has a new kit. Right click throws a hook on a chain that drags the first enemy it hits all the way to you. Space is a leap that knocks everyone at the landing into the air, and 2 is a longer, wider version of it. Q counters for one second and then stays a shield for three.
- Persephone and Hades have new models and are a little better at everything. They walk faster near each other.
- Counters for most melee champions and many others: 27 champions now have one. Hit someone in the orange bubble and you pay for it.
- C cancels a cast, also one that is still waiting its turn. You can change the key in Options.
- Ability icons show what the ability does (heal, stun, pull, counter and so on) with the word underneath. Main attacks and ultimates keep their own picture.
- The scoreboard, the victory screen and the match history show damage taken.
- Everything that pulls is now on a visible line: chains, cords, silk. Shield and counter bubbles are bigger and stronger.
- Ra has 5% less health and does 5% less damage.

## v0.113.0 (2026-12-27 00:18 UTC): Online
- Online play through Epic is switched on. Casual looks for players anywhere, and With friends has "Host online" with a room code of five letters. Nobody opens a port, and nobody sees anybody's address.
- The two people have to sit at two computers: Epic counts two copies on one computer as the same player.

## v0.112.0 (2026-12-26 22:50 UTC): Finding a match
- Play now opens a page with four ways to play: Casual, Ranked (closed for now), Against bots, With friends.
- Casual is a queue, three against three. It finds whoever is waiting. Once two people are there it waits up to 25 seconds more, then bots take the empty places. Alone, you can start with bots at once. Until Epic's ids are in, it finds players on your own network, and other copies on the same computer.
- Champion select before every match with other people: 45 seconds, your side's choices in view, the other side only "Choosing" or "Ready". What a friend has locked in is taken. Friends' rooms use it too, so the row of champions is gone from the room.
- Load-in: your side walks on, then theirs, then both stand face to face in front of the arena. Also before matches against bots, where a click skips it (Options can turn it off).
- Profile: made by itself on the first start, with a name you can change. Match history, win rate, streak, takedowns, MVPs, and how each champion has gone, over all matches or one kind. Kept on your own computer. Walking out of a casual match counts as a loss.
- If the host leaves the queue or the champion select, the others go back into the queue by themselves.
- The Twelve Labours are out of the menu.
- The victory screen follows the picture settings, so it is lighter on slower computers.

## v0.111.0 (2026-12-25 16:32 UTC): Faces, clouds and stones
- Ek Chuah is remade: brown skin, an ordinary face and tied-up hair. The old pictures of him have black paint and a great red lip, and copied into this style that looked like a racist caricature.
- Horus and Ra have proper falcon faces, Thoth's is cleaner, and Patroclus is no longer up to his ears in his cloak.
- Medusa's snakes and Pythia's python have eyes and proper heads.
- Storm clouds are real clouds: Thor's and Zeus's storms, Sun Wukong's trail, Caer Ibormeith's dream.
- Dust puffs go out softly, one round after another. They used to get round holes like a cheese, and the floor cut them off.
- Asag's sons are cut from broken stone like their father, open graves have real clods round them, and the sheep in the fold have wool.
- Champions in a rage, untouchable or brittle keep most of their own colours. Painted red all over, a friend looked like a foe.
- The marks for rounds won have a dark plate behind them, so nobody walking past hides them.

## v0.110.0 (2026-12-25 16:04 UTC): Better faces
- Zeus's lightning bolt is a real bolt with points at both ends.
- Sun Wukong and Hun Batz have monkeys' faces: a pale heart round the eyes and a proper muzzle.
- Set and Camazotz have eyes instead of yellow beads. Set holds his long snout up, and Quetzalcoatl keeps his bill shut.
- Patroclus has curls. Itztlacoliuhqui wears his blindfold right round his head, and Xiuhtecuhtli's ear plugs are round.
- The Twelve Labours: the hind, the mares and the belt say under the clock what counts, and the friends at your side are never the same champion as one of your foes.
- "Any arena" never gives you the same arena twice running.
- The painted columns in the Duat draw in fewer pieces.

## v0.109.0 (2026-12-25 15:43 UTC): The Twelve Labours
- The Twelve Labours, on the title page: twelve fights against the computer to play alone or with a friend or two beside you, one round each, and each with a rule of its own. A lion you can only hurt from behind, a hydra that comes back twice, a hind to catch, a race for the ambrosia. Champions stand in for the monsters.
- Each labour you finish earns a laurel, bronze, silver or gold by how hard the bots were, and keeps your best time.
- Bots go round to the back of somebody who can't be hurt from the front.

## v0.108.0 (2026-12-25 15:23 UTC): Pick your ground
- Choosing an arena opens a page with a picture and a line about each, instead of a button that stepped through seven names. The host's lobby uses it too.
- The Duat, Yggdrasil and Kunlun have music of their own: harp, oud and reed flute on the river; fiddle, horn and big drums in the snow; zither, bamboo flute and a gong in the garden. Made by code and only measured, so tell Claude how it sounds.
- Esc, or B on a pad, goes back one page in every menu.
- The snow of Yggdrasil is calmer, so champions stand out better on it.

## v0.107.0 (2026-12-25 15:00 UTC): Two new homes
- A fifth arena, Pillars of the Duat: a hall of painted papyrus columns on the river of the dead, with cats and jars on the walls. Plenty of cover, no long lines.
- A sixth arena, Roots of Yggdrasil: snow, icicles, ravens on the walls and carved timber walls. More open in the middle, with ponds that cut the short way.
- Fafnir and Tiamat have scaled bellies, Fafnir's hoard is made of coins, Sequana's duck has proper eyes, and Baba Yaga's skull glows from round ones.
- The Egyptian and Norse champions finally fight at home.

## v0.106.0 (2026-12-25 14:39 UTC): Cut like cloth
- "First steps" on the practice range: six small things to do (walk, attack, escape, defend, spend energy, ultimate), ticked off as you go. N skips them, and "Try it in practice" on How to play brings them back.
- Champions look less like stacked boxes. The cloth hanging down the front of 26 of them is thin, has folds and swings; it used to be a thick tongue. Collars, shawls and furs slope with the shoulders, and everyone has a waist.
- Bots walk in curves and circle a foe for longer. They used to turn on the spot about 49 times a minute, and could walk against a wall that stood between them and a foe.
- The fight behind the title screen has already begun when you arrive, and stands beside the buttons instead of behind them.
- Every page has been looked at on wide, normal and old square screens. All of them fit.

## v0.105.0 (2026-12-25 14:00 UTC): Proper light
- Beams of light look like light now: bright inside, coloured at the edge. They used to look like planks.
- Flashes and clouds of smoke are whole. The floor used to cut off their lower half.
- Remade landings: the bronze gate is a real double door with rings, the black glass falls as shards, the vines curl up with leaves and grapes, the ribs are curved bones, Sun Wukong's pillar is his staff, and the scorpion's tail has a sting.
- Skadi's ultimate is a real snowy mountain now, with ice round its foot and her hall on top.

## v0.104.0 (2026-12-25 13:47 UTC): Nothing sticks out
- Tidier champions: Medusa's snakes have real heads, Raijin's drums and Eitri's bellows are round, Thor's gloves are no longer boxes, and the bare heads of Polyphemus, Ah Puch, Camazotz, Quetzalcoatl and Tu'er Shen are round at the back.
- Legs and hair no longer poke through the clothes of Heimdall, Hun Batz, Sun Wukong, Loki, Thor, Camazotz, Tu'er Shen, Polyphemus, Patroclus, Hecate and Morana.
- Hephaestus has his moustache back, round goggles and no strap through his beard. Baba Yaga's mortar, mallets and cuffs are round.
- Ek Chuah's burning incense makes real smoke. It used to be a heap of plain white balls.
- The sign over a side altar gets small while a fight goes on around it, so it no longer hides anyone.
- Burning, poison and bleeding you cause on one foe is one running number.
- Names over champions keep clear of each other, and the words of a call-out step aside for them.
- The fallen no longer lie half over the arena's edge.
- "Surprise me" on the selection page picks a champion for you. How to play says where to look up abilities and scores.

## v0.103.0 (2026-12-25 13:00 UTC): Rounder still
- Every ability of all sixty champions has been filmed and looked through. What stood out is fixed, below.
- Dashes and leaps leave a lighter trail. Chang'e, Khepri and others used to vanish inside their own.
- Mephisto leaves a lit door behind with "The Way He Came In", as its text says. It used to be Persephone's pomegranate seed.
- Mending yourself (Itzpapalotl, Ek Chuah, Thoth, Polyphemus) is now seen: a little of your own petals, coins or stones goes up round you.
- Fewer small numbers in a crowd. What others do to each other is one running total for each champion, not a pile of numbers.
- Rounder champions: shields, suns, moons and drums are true circles, and crowns, wreaths and headbands are round and lie over the hair on two dozen champions.
- Tidier pieces on Xiuhtecuhtli (crown and collar), Asag (the hill on his shoulder), Heimdall (the rainbow cape), Dullahan (collar), Geshtinanna (grapes) and Ek Chuah (scorpion tail).

## v0.102.0 (2026-12-25 12:12 UTC): Nothing wasted
- An ability that would find nothing is no longer wasted. Ah Puch's Harvest and Chang'e's Call Them Home are refused, and their icons are dark, until there is something to gather. A small number on the icon says how much: foes with the rot, or moon blades on the ground.
- Your own champion keeps their colours when their own flowers, feathers or drops fly past in front of them. They used to turn a blotchy green.
- Heals and bursts that rise around a champion now open outwards from the start, so the champion is never buried in them.
- Shoulder plates on Achilles, Hades, Heimdall, Hou Yi and Wukong are round caps, not boxes.

## v0.101.0 (2026-12-25 11:44 UTC): Round helmets
- Pressing Fight, Again or Try it in practice no longer freezes the page for a moment. It goes dark first, and the arena is built behind that. An arena you have already seen opens about a third faster.
- Achilles, Hades and Fafnir wear round helmets. From above they looked like boxes.
- Skin and cloth no longer come through the cloaks, collars, shoulder plates and cuffs worn over them, on all sixty champions. Thor has his iron gloves on properly.
- Speed that is shared with friends (Atalanta's Footrace and five others) shows a gust that runs out to them. Before, nothing was seen at all.
- Heimdall's rainbow bridge has smooth stripes, with light running along each of them.

## v0.100.0 (2026-12-25 11:01 UTC): Clear lines
- Menu pages now lie over the fight going on behind them, darkened and out of focus, instead of over a flat dark blue.
- Ah Puch has a real skull for a face, with deep eye sockets, a nose and teeth. Asag's eyes sit in the stone where they belong.
- The MVP mark on the score page always follows the points. Before, during a match it could mark somebody from the other side with fewer points.
- Every label in the options starts on the same line.
- Eitri looks out over the beard instead of from behind it, and Charon's beard grows from the jaw.
- The plants on and around the arenas have broad leaves that bend, in place of folded paper stars.
- The border between what you see and what you don't is a soft, exact line from the corner that hides it. It used to be ragged and it shivered while you turned.

## v0.99.0 (2026-12-25 10:41 UTC): Nothing pops
- Nothing pops any more. A patch of ground spreads out as it lands and draws together when it ends, walls and drifts sink back into the floor, and the flash of a hit closes instead of being switched off.
- Whoever lands on top of somebody is shouldered aside, not moved from one picture to the next.
- The camera's shake is a tremble with a rhythm of its own now, the same on every screen, not noise.
- The Dullahan rides a real horse: a deep chest, knees, fetlocks, hoofs, and a head that narrows to the nose.
- White things keep their shape in bright light: snow, moon blades, feathers, bones.
- Whoever is inked or blindfolded is tinted, no longer nearly black. Portraits fill their tiles on the selection page.

## v0.98.0 (2026-12-25 10:26 UTC): In motion
- Limbs ease into a blow and out of it. Before, arms, hips and weapons went from standing to full speed within one picture; in the same fights there are now about one in twenty of those jolts left, nearly all of them dashes and blinks.
- Wings no longer jerk. Their beat jumped to a random place with every change of pace, and it got worse the longer a match lasted.
- Champions in a scuffle drift apart a little, so that they stop standing inside each other. Walking is stronger: you can still press in.
- Portraits are centred on the eyes. Every face shows, whatever hat, horns or crown sits above it.
- Beards grow round the jaw from ear to ear, for seven bearded gods. Polyphemus has one great living eye, Ek Chuah and the Dullahan's carried head have real eyes, and all of them blink. Arachne has a round spider's body, Zurvan's ring is round.

## v0.97.0 (2026-12-25 10:00 UTC): Faces
- Portraits are closer and better lit, and each stands on its champion's own colour, so that a face is found at a glance on the selection page, at the top of the screen and in the news.
- Under a blow the feet stay apart instead of snapping together.
- The sign over a side altar makes itself small while somebody stands there, and no longer covers them.

## v0.96.0 (2026-12-25 09:49 UTC): On guard
- Every champion has a stance of their own: feet apart, weight shifting, weapon ready. Spears go shield side first, archers stand side on, hammers rest by the shoulder, claws spread wide, healers open their hands. It lets go the moment a blow begins, and comes along, more lightly, when they walk.
- Whoever stands in a dome, a flood or behind a ward keeps their own colours. See-through effects colour the space round champions now, never the champions, so a crowded fight stays readable.
- Fafnir and Tiamat have proper eyes, one on each side of the skull. Fafnir's jaw closes, and his arms and legs have scales like the rest of him.

## v0.95.0 (2026-12-25 09:22 UTC): Clear signs
- All 540 ability icons are drawn anew, as clean outlines instead of dots: a hammer is a hammer, a swan is a swan. Each shows the ability it stands for, no two in a kit look alike, and they stay sharp at any size. The signs for the four roles, the runes, How to play and the news are in the same hand.
- Animals have proper legs now, with a haunch and a hock, and hoofs or paws to stand on. Swans have one smooth neck, and the scorpion's tail is one jointed limb.
- No two champions throw the same thing any more: Hrungnir's whetstone, the golden net, a pouch of copal and Loki's little adder have shapes of their own.
- Loose stones along the walls are chipped, like the ones that are thrown.

## v0.94.0 (2026-12-25 08:55 UTC): Things with a shape
- Thrown things have a shape you can name. Thor's hammer is a hammer with bands, a wrapped grip and a strap. Set's coffin is a painted mummy case. Souls have a small face and a tail, rot drips, ink trails drops, and an omen has a ring round it. The Open Hand has real fingers, Calliope's ships have curved hulls and striped sails, the web flies as a net, and Baba Yaga's skull looks up at you with flames behind it.
- What is set on the ground, too: Hephaestus' turret stands on bent legs with a barrel and pipes, molten rock is a dark crag with lava running down it, the forest from the comb is fir trees, Geb's hill is turf over rock, and Arachne's tapestry is announced by bobbins of thread.
- Asag is built of broken boulders instead of cushions.

## v0.93.0 (2026-12-25 08:45 UTC): Whose is that?
- Every patch of ground and every wide ultimate now has a crisp outline in its side's colour, toothed for foes, so you can tell whose it is whatever it is painted like.
- Beams have a hot core and a coloured edge. Splashes look like splashes, with drops flying off, instead of starfish.
- Broken stone looks like broken stone. Rubble from a heavy blow, thrown rocks, hearths and the pieces of Sun Wukong's double have flat faces and sharp corners. They had been getting rounder and rounder, like pebbles.
- Ne Zha's golden brick is a cast ingot with a red seal. Molten metal runs in an uneven pool with crust on it. Caer Ibormeith's swans have necks and wings. The Dullahan's coach is a hearse with a vaulted roof and ribs.
- Altars carry the same dark badge with a gold bolt as the signs at the edge of the screen.
- The ultimate call-out grows with a long name, and portraits fade with their plate. A cooldown never shows 0.0. Signs at the edge of the screen lie under names and health bars.
- Foes no longer include a champion who is already on your side in matches against bots.

## v0.92.0 (2026-12-25 08:13 UTC): Made of their own stuff
- Every burst now has a surface of its own: flames lick up Xiuhtecuhtli's, a wave climbs Tiamat's, stone courses crack on Geb's, lightning runs over Raijin's, and there are leaves, feathers, sun rays, ice, bones, music and webs. Before, they were all the same blue glass. The rim still says whose side it is on.
- The glass over lasting patches of ground lost its white ribs, so the patch itself can be seen.
- No more stalls the first time an ability is seen. While a match is still dark, everything its champions can do is drawn once out of sight. Before, the graphics card had about seventy new things to learn in the first seconds of the first fight.
- For testing: `hitch:hero:seconds:seed` lists late frames.

## v0.91.0 (2026-12-25 07:22 UTC): Something growing
- The four arenas have something of their own on their walls: olives in clay pots and amphoras on Olympus, skulls with jade eyes and censers in Xibalba, asphodels and blue lamps on the meadow, tray pines and stone lanterns on Kunlun, and creepers down the sides. Both halves of an arena wear the same, nothing stands on the floor, and it all turns see-through together with its wall.
- Trees, stones and shrubs grow in the empty land between the arena and the stands: cypresses and broken columns, palms and carved stones, willows, pines and bamboo. Tall ones only stand behind the arena, where they cannot hide anybody.
- Seven more ultimates redrawn: Geshtinanna's clay tablet has wedge writing that is struck out line by line, Morana's snow melts back over cracked ice, Chang'e stands on a moon with craters, Fafnir breathes billowing gas, Sequana's river has long streaks of foam, Achilles stands in dark moving water, and Calliope's scroll is written in Greek letters.
- Names and health bars find their places faster, so they lie on top of each other about half as often as before.

## v0.90.0 (2026-12-25 07:02 UTC): Painted grounds
- Ghosts are ghosts now. The riders of the Wild Hunt, Hecate's other selves, the heroes on Calliope's scroll, Achilles standing round Patroclus, and what a dash or a blink leaves behind used to be piles of see-through scraps. They are one clear body with a bright edge and their own painted folds. Champions who are hidden or cannot be hit are drawn the same way.
- Thoth's ultimate is a real page: eyes, water, suns, ankhs, reeds and ibises in ruled columns on papyrus, some of them in red ink.
- Redrawn patches of ground: Xiuhtecuhtli's embers are coals with glowing cracks, Ek Chuah's market is a woven cloth, the fold has straw in it, the moon has craters, and Ne Zha's nine dragons have proper bodies.
- Redrawn ultimates: Uriel's sword is a blade of fire with flames streaming off it, Medusa's eye has an iris and the floor round it cracks into stone, Charon stands in a real boat with a hull and benches, Heimdall's rainbows are smooth rings, Hephaestus' mountain runs with lava, and Itztlacoliuhqui's scythe is one curved blade over cracking ice.
- Foam on rivers is long drops instead of bricks.

## v0.89.0 (2026-12-25 06:06 UTC): Seen from behind
- Champions look cleaner from behind, which is how you see them most. Hou Yi's sun and Chang'e's moon are smooth and round, and so are Ra's and Khepri's suns and Raijin's drums.
- Medusa's hood is smaller and sits behind the neck, so the snakes show above it.
- Stray flecks are gone from the capes of Zeus and Thoth, and Chang'e's ribbon no longer pokes through the moon.

## v0.88.0 (2026-12-25 05:01 UTC): Four new faces
- Four champions have a new face. Khepri looks out from under the scarab's wing cases, Quetzalcoatl has proper eyes beside a shorter beak, Baba Yaga's nose and hair no longer hide the eyes, and Barbatos wears a cravat instead of what looked like a cup before the chin. Their portraits changed with them.
- The signs for altars at the edge of the screen step back when somebody's name is under them.

## v0.87.0 (2026-12-25 04:02 UTC): Turning pages
- Menu pages glide into each other: the old one fades out as the new one fades in, and the darkness behind them changes evenly instead of jumping.
- The panel that says you fell turns see-through while somebody you can see stands behind it, just like the ability bar.
- The signs for altars and the ambrosia at the edge of the screen keep below the notices on the left and the list of falls on the right.

## v0.86.0 (2026-12-25 03:22 UTC): Between rounds
- Rounds flow into each other. A round ends with a short fade, and the next one opens at your own side, instead of a hard cut and a camera racing across the arena. The victory page opens the same way.
- The boon you take comes forward for a moment while the others fall away, and the dark behind the boons fades in and out.
- The count now says which round it is: Round 2, 2, 1, Fight. Before, the number covered the name of the round at once.

## v0.85.0 (2026-12-25 03:14 UTC): Nowhere to hide
- Nobody hides behind the ability bar. It turns see-through while a champion in sight stands behind it, and comes back as soon as they leave or your cursor is on it.
- The fight sits a little higher on the screen, clear of the bar.
- Names and health bars stay below the clock and the portraits instead of sliding under them.

## v0.84.0 (2026-12-25 03:07 UTC): Never lost
- You never lose your own champion. When a foe, a boulder or anything else solid covers them, a soft green shape and their outline show through.
- A friend's pin on a foe you can already see is now two small arrows over the name, with room of its own. The large portrait stays for foes out of sight. A pin goes when its foe falls.
- Notices about altars and the ambrosia are on the left edge, as the fallen are on the right, so the middle of the screen belongs to the fight.

## v0.83.0 (2026-12-25 02:57 UTC): Room to fall
- Damage and healing numbers no longer land on each other. The newest one that concerns you keeps its place, older ones make room upwards, and none of them covers a name or a health bar.
- The fallen can be told apart. They lose their outline and fade to dusk colours instead of turning into black lumps, and the floor takes them in. They fall where there is room and no longer end up inside or behind a wall.

## v0.82.0 (2026-12-25 02:03 UTC): No press lost
- Presses are not lost any more. The game remembered a press for 0.3 seconds, but many casts take longer, so an ability asked for early in another cast never came. Now it always follows. A press in the last moment of a stun counts too.
- The bar shows it: a pale ring round the ability that is coming next. Red is now only for a real no, and when energy is what is missing, the energy bar flashes how much it would have cost.
- Tu'er Shen's hop no longer snaps the legs back between hops.

## v0.81.0 (2026-12-25 01:42 UTC): Feet on the floor
- Champions who walk no longer slide. Strides are longer and a little quicker, worked out from each one's legs and speed, so a foot stays about where it was put. The body rides over the lowest heel or toe, which keeps feet out of the floor and gives each walk its own bob. Those who glide, skate or hop still do.
- When one champion makes the same kind of sound with several abilities, each has its own rhythm. Zeus's four thunders and Poseidon's five waves can be told apart by ear. There were 41 such pairs and now there are none.
- For testing: a picture job that measures how far feet slip.

## v0.80.0 (2026-12-25 01:01 UTC): Heavy hitters, heard
- The sounds are evened out. The heavy champions (Asag, Polyphemus, Geb, Raijin and others) were much quieter than flutes and glass, though their blows are the biggest. Now every sound is about as loud as the next to an ear, and deep thumps have overtones, so small speakers can play them too.
- Names and health bars no longer show through behind the cards while you choose a boon.

## v0.79.0 (2026-12-25 00:28 UTC): Whose spear is that
- Thrown things that two champions shared are told apart. Patroclus's javelin is light, bound in red, with a ribbon behind it, so it no longer looks like the spear of Achilles. Freya's ten spears are ten riders with winged helms. Raijin throws the three commas off his drum, not Zeus's bolt.
- Three champions used the same ice. Persephone's Winter's Grip is her flowers caught in it, and Itztlacoliuhqui's frost is black, with dead stalks bent over. Morana keeps the blue ice.

## v0.78.0 (2026-12-25 00:21 UTC): Nine more landings
- Nine more abilities land as what they are called. Medusa's shed skin is a long empty skin leaking venom, Wukong's likeness bursts into stone, both of Loki's burst into laughing masks, Hephaestus's vent is a boiler going up in steam and Etna drops burning rock. Raijin's drums fall as drums, Thor throws down the pieces of the whetstone, and Atalanta's golden apple lies there shining for as long as it tempts.
- Four of these used to share one puff of dust, and the drums and the whetstone shared Zeus's lightning.
- For testing: a check keeps two champions from sharing a landing, and there is a picture job that shows landings alone.

## v0.77.0 (2026-12-25 00:12 UTC): Seven landings
- Seven abilities that borrowed somebody else's landing, or hardly showed one, have their own. Ne Zha drops a real golden brick, Hun Batz's ink pot bursts into a black splash, Set raises lightning out of the dunes, Ra brings the sun down low, Quetzalcoatl's breath is a whirlwind with feathers in it, Hephaestus's slag is a glowing puddle with a dark crust, and Pythia's omen is an eye that opens over their heads.
- Loki's little snake is a small blue Jormungand, coiled up, whose head follows the nearest foe. It used to be Medusa's nest.

## v0.76.0 (2026-12-24 23:49 UTC): Twelve more grounds
- Twelve more abilities that leave something on the ground drew the same faint disc. Now Thoth's ink is a black spill with signs rising out of it, Tu'er Shen pounds on a full moon, Set's sandstorm is sand going round, Mephisto's wine burns, Hephaestus's floor cracks open over the fire, Ra has the noon sun and Khepri the dawn, Hyacinthus a thick bed of hyacinths, Persephone a ring of flowers with a clear middle, Morana's snow melts back to snowdrops, Pythia has the tripod over the crack at Delphi, and Tartarus has no floor, only chains.
- Thrown things look like their names: Hou Yi's burning arrow, Horus's winged sun and falcons, Freya's amber necklace, Ne Zha's ring with its ribbon and his red sash, Atalanta's heavy arrow, Khepri's ball of dawn.

## v0.75.0 (2026-12-24 23:35 UTC): Nine grounds
- Nine abilities that leave something on the ground used to draw the same blue disc. Now Poseidon's whirlpool turns, Chang'e's pool has the moon in it, the dead bob in Charon's Styx, Baba Yaga's towel is a stitched towel with a river in the middle, Medusa's venom creeps and has snakes in it, Ah Puch's grave is a hole with hands reaching out, Quetzalcoatl's wind is a pillar with feathers going up it, Zeus hangs a ring of clouds that strikes, and Freya's seidr is a wheel of staves. The outline still shows whose side it is on.
- Four waves used to be the same wave. Uriel's flood carries the ark, Tiamat's is a dark wall of sea, the siren's has notes running along the top; Poseidon keeps the old one.
- Camazotz throws flint knives, and Quetzalcoatl's Morning Star is a star.

## v0.74.0 (2026-12-24 23:20 UTC): Gifts
- Gifts to a friend look like what the ability is called. Hecate throws keys, Baba Yaga rolls a ball of thread, Ra gives an ankh, Morana a wreath, Tu'er Shen sends hearts, Horus the eye, Charon his lamp, Khepri a scarab, Hephaestus cogs, Zurvan an hourglass, Geshtinanna the good jar. Before, each champion threw the same thing for every one of their gifts.
- A single gift hangs over whoever got it for a moment, facing you, so you can see what you were given.

## v0.73.1 (2026-12-24 23:06 UTC): Nothing there to hit
- Whoever can't be touched for a moment now looks it: they turn see-through and their own stuff whirls where they stood. Ne Zha is petals, Zeus swan's feathers, Ah Puch bones and Mephisto flames. Before, Camazotz's Hang in the Dark, Ne Zha's Lotus Body and Mephisto's Borrowed Cloak showed almost nothing.
- When Quetzalcoatl, Khione or Charon makes a friend untouchable, it is their feathers, snow or mist that whirls.
- The stun stars are drawn once, not twice.

## v0.73.0 (2026-12-24 22:56 UTC): Seeing stars
- You can see what is wrong with a champion without reading it: stars circle a stunned head, hearts a charmed one, notes a lured one, a sleeper breathes Zs, somebody afraid has bolts over them, and a silenced champion a crossed-out speech sign. The name and health bar step up to leave room.
- Whoever is held by the feet is held by something of the champion who did it: Arachne's silk, Hephaestus's bronze, Khione's ice, bones, water, stone, or vines.
- The signs shake just before they wear off.
- Itzpapalotl's wing spots are round.
- The art pack has the newest models.

## v0.72.0 (2026-12-24 22:32 UTC): Held fast
- Abilities that hold you in place used to go off in the same puff of dust. Now Hephaestus drops a bronze net, the hands of the dead reach up for Hades, the Python coils round your cursor for Pythia, vines shoot up and curl over for Persephone, and ice stands up in blades for her winter, Itztlacoliuhqui and Morana.
- Whoever vanishes and comes out somewhere else does it in their own stuff: stars for Ishtar, bolts for Zeus, notes for Calliope, leaves for Pythia.

## v0.71.1 (2026-12-24 22:15 UTC): Tracks
- Dashes and leaps leave something of the champion's own behind them: petals for Hyacinthus, lightning for Thor, snow for Skadi, water for Poseidon, rainbow stars for Heimdall. They all left the same green or red haze before.

## v0.71.0 (2026-12-24 22:07 UTC): No two sweeps alike
- Nineteen sweeping abilities used to draw the same white arc. Now each looks like what it is: Poseidon's rolls out as a wave, Heimdall's horn, Hun Batz's howl and Camazotz's shriek send out rings of sound, Medusa and the Dullahan cast a beam of light from the eyes, Charon's oar throws water, Skadi throws snow, Hyacinthus a gust full of petals and Set a cloud of sand.
- Fafnir breathes green venom instead of orange fire.

## v0.70.3 (2026-12-24 21:56 UTC): Beards in their place
- Zeus, Poseidon, Hades, Heimdall, Hephaestus, Hou Yi, Thor and Zurvan: their beards start below the eyes, so you can see their faces.

## v0.70.2 (2026-12-24 21:48 UTC): Clear faces
- Clearer faces: Barbatos and Thor's beards no longer climb over their eyes, Morana's eyes are open and calm, and Camazotz, Charon and Quetzalcoatl have round eyes instead of square ones.
- Zurvan's A Long Afternoon is a sundial now, with a hand that drags itself from mark to mark and sand that hardly falls.

## v0.70.1 (2026-12-24 21:38 UTC): Whose shield
- Every champion's shield has its own look: small things circle inside it that show whose gift it is, such as stones for Asag, bolts for Thor, feathers for Freya, petals for Persephone and snow for Khione. They spin faster when the shield is struck.

## v0.70.0 (2026-12-24 21:26 UTC): Standing walls
- Walls and columns never sink into the floor any more. They always stand at full height.
- One turns half see-through only while it covers you, an enemy you can see, or ground in your sight. It never fades for an enemy you can't see, so a fading wall gives nobody away.
- The shadow of a see-through wall stays, and your own `wall.glb` and `column.glb` from the art folder fade the same way.

## v0.69.1 (2026-12-24 21:14 UTC): Clear shields
- Shields, counters and guards are much easier to see, on pale floors above all: a shield is blue glass with a clear edge, a counter is orange bands, and scales that throw shots back are gold.

## v0.69.0 (2026-12-24 21:06 UTC): Now you see me
- Whoever hides (Loki, Hades and others) now turns pale and see-through for themselves and their friends, so you can tell that it worked. Foes still see nothing.
- Hair no longer pokes through Sequana's veil.
- Your own `altar.glb` in the art folder replaces the sign above the side altars.

## v0.68.1 (2026-12-24 21:00 UTC): Signposts
- Small signs at the edge of the screen point to burning altars, and to the ambrosia, while they are out of view. The sign takes the colour of the side that is claiming the altar.

## v0.68.0 (2026-12-24 20:48 UTC): Rooms and altars
- Every arena is about 40% bigger and drawn anew. All of them are the same after half a turn, so neither side has better ground.
- Each side starts in its own room, bottom left and top right, with two doors. A wall stands before each door, so the rooms never see each other.
- Two side altars, one at the top and one at the bottom. Stand on one for two seconds with no foe beside you and you alone gain a quarter of your energy. First after 4 seconds, then again 25 seconds after each claim.
- The sprint at the start of a round is shorter and slower, so the walk out of the room is a choice of where to go.
- Bots go for altars when nobody is near. New line in How to play, and a hint the first time you are close to one.

## v0.67.0 (2026-12-24 20:28 UTC): Small faults mended
- Loki, Xochipilli, Lilith and Itzpapalotl lose their big painted mouths and get the small one everybody has. Itzpapalotl's eyes sit inside their dark rings.
- Raijin's face is no longer hidden behind tusks and a jaw, and the plate over the bare chest is gone.
- Medusa's lower body is scaled and rests on round coils instead of a box. Tiamat's coils are round too.
- Layered wings (Itzpapalotl, Ishtar, Uriel, Lilith, Caer Ibormeith) show their pattern from behind, which is the side you mostly see.
- Ishtar's horn no longer has a thin spike in it. Uriel's belt fits too.

## v0.66.0 (2026-12-24 20:11 UTC): Belts that fit
- Belts and sashes hug the waist, and skirts start underneath them. They used to stick out like swim rings, most of all on slender champions.

## v0.65.0 (2026-12-24 19:59 UTC): One by one
- Ne Zha has hips and red trousers. There used to be a gap between his belt and his legs.
- Eitri's arms sit on his shoulders, Medusa's snakes are smooth and banded, and Skadi's braid hangs beside her face instead of over an eye.
- Patroclus has brown hair, so it no longer blends into his skin.

## v0.64.0 (2026-12-24 19:40 UTC): Small smiles
- Champions have one small, simple mouth. Before, a wide blurry mouth was painted almost ear to ear with a second one drawn on top.
- Noses are small buttons, and no longer push the lower face out like a muzzle.

## v0.63.0 (2026-12-24 19:08 UTC): Every body different
- Champions have different builds. Persephone, Chang'e, Freya, Loki, Thoth and 22 others are slender, sixteen are fit, and only the heavy ones such as Zeus, Thor and Hades are muscular.
- Eyes are calmer, with less white and a bigger, deeper iris.
- Ten champions fight with empty hands: Persephone, Khione, Ishtar, Freya, Pythia, Ra, Khepri and Quetzalcoatl with magic, Camazotz and Itzpapalotl with claws.
- A glow in the champion's colour gathers in the hands of the eight who use magic, just before they cast.

## v0.62.0 (2026-12-24 18:43 UTC): Hats off the health bars
- Names and health bars sit above each champion's real height, so they no longer cover faces, crowns, horns and halos.

## v0.61.0 (2026-12-24 18:38 UTC): Plaits and locks
- Hair has a smooth crown and falls in uneven locks. It used to have even grooves that met on top like a pumpkin.
- Freya, Khione and Morana wear real plaits.

## v0.60.0 (2026-12-24 18:25 UTC): Broad shoulders
- Arms grow out of the shoulder, taper to the wrist and hang a little away from the body. They used to hang beside the chest like separate pieces.
- Shoulder armour, shells and sleeves, and Zeus's storm clouds, sit closer to match.

## v0.59.0 (2026-12-24 18:12 UTC): Brows and smiles
- Champions have eyebrows in the colour of their hair, and a small mouth. Everybody shares one simple, soft face, and the brows, hair and headwear tell them apart: Ishtar frowns, Persephone doesn't.
- Brows and mouths stay put when a champion blinks.
- The selection page looks champions in the face. It used to look down on their heads.

## v0.58.0 (2026-12-24 17:54 UTC): Kinder eyes
- Every champion's eyes are clean and calm, with an iris in their own colour. Before, the layers of the eyes cut through each other, which made almost everyone look angry.
- The eyes are a little rounder and brighter, so faces read better on the selection page.

## v0.57.0 (2026-12-24 17:30 UTC): Seen from behind
- Hair follows the shape of the head, falls in locks and ends in points. It used to be a box behind the face.
- Flames glow from within, ice glints, and boar hide, rabbits and geese have fur and down.
- Capes and wings, which is what you see most of the time, are folded, veined and hemmed on the back too.

## v0.56.0 (2026-12-24 17:19 UTC): Coats of fur
- Hounds, horses, wolves, lions, the Bull of Heaven and everything else that is summoned are painted by hand like the champions, with brushed coats and shaded bellies.
- What champions throw and build has the same brushwork.

## v0.55.0 (2026-12-24 17:14 UTC): Woven borders
- Hems, collars and belts carry a woven pattern, a different one for each part of the world: Greek keys, Mexican and Maya steps, clouds from China and Japan, northern knots and more.
- Halos, rings and Ra's ankh are unbroken circles.
- Dark champions such as Charon and Dullahan show their folds and shapes instead of one dark patch.

## v0.54.0 (2026-12-24 17:00 UTC): Shoulders and fists
- Champions have sloping shoulders, a waist, elbows, wrists and fists. The slim ones no longer have blocks for arms.
- Asag is made of cracked stone, Fafnir and Tiamat have scales, and Hun Batz, Wukong and Tu'er Shen have fur.

## v0.53.0 (2026-12-24 16:41 UTC): Hand-painted
- All sixty champions are shaped and painted again, so that they stop looking like modelling clay.
- Cloth falls in folds and ends in a clean hem. Hair, beards and plumes have strands. Gold and steel are worn bright along their edges.
- Champions have feet, fists with fingers, elbows, jaws, noses and mouths. Bare chests and breastplates have muscles.
- Calmer, slightly smaller eyes.
- Halos, rings and Chang'e's hair loops are whole again.

## v0.52.0 (2026-12-24 15:57 UTC): What guards them
- Shields are now a pale bubble around the champion that flashes when struck and shatters when it is broken.
- A guard that throws shots back is a shell of golden scales, and Achilles' raised shield is a bronze wall on the side it covers.
- Whoever is waiting to answer your blow stands inside amber bands. Don't hit them.
- Fury burns around the feet, haste leaves streaks of wind, and slow mending lets leaves rise.
- All of these flicker just before they run out.

## v0.51.0 (2026-12-24 15:36 UTC): Bowls of fire
- A match opens with a look over the whole arena. Then the camera finds you, and the champions come in.
- Bowls of fire burn beside the stairs of every arena, pale blue at the Asphodel Ford.
- Something hangs in the air of each arena: golden dust on Olympus, embers in Xibalba, pale wisps at the ford, peach petals in Kunlun. It is sparse and faint, so that it is never taken for an ability.
- On the selection page light turns behind the champion, in their own colour.

## v0.50.0 (2026-12-24 15:20 UTC): An evening in the arena
- The victory screen has a place to happen in: an evening sky with light turning behind the best one, and the stands full of people cheering. A lost match has a duller evening.
- The paper that rains on the winner turns as it falls.
- Horus, Thoth and Ra have big round bird's eyes either side of the beak. Tu'er Shen's snout, Xochipilli's lips and Loki's smile no longer cover their eyes, and Charon has only the two lights under his hood.
- Options: the colour foes wear is three dots to pick from.

## v0.49.0 (2026-12-24 15:06 UTC): The way of the blow
- Champions fall the way the blow sent them: on their back when struck from in front, on their face when struck from behind.
- Lightning is one unbroken bolt with small forks, and it closes to a thread instead of vanishing. Every beam of light does the same.
- Zeus, Poseidon and Hades keep their legs under their robes when they throw and strike.
- Long names on the selection tiles are easier to read.
- The plate for a foe's ultimate waits below the list of falls instead of covering it.
- The stands are lighter to draw when the simpler picture is on.

## v0.48.0 (2026-12-24 14:56 UTC): Rounder
- All 60 champions are rounder: heads, bodies, arms, legs and robes are closer to barrels than to boxes, which shows most from the game's own camera.
- What is round in life is round now: suns, moons, Raijin's drums, lanterns, goggles, Zurvan's beads, the cyclops's eye.
- The last pixel specks are gone from their paint, so robes, wings and stone skin have clean colours. Bands and stripes stay.
- News such as "Your side took the ambrosia" comes on a small plate instead of loose letters.

## v0.47.0 (2026-12-24 14:30 UTC): Through a friend's eyes
- When you fall, the ability bar makes way for a plate that says who felled you and with what, and which friend you are watching. Click (or press any ability) to watch the next one, online too.
- Names, health bars and the words over heads make room for one another in a crowd, words included.
- A friend's "foe" sign follows that foe while you can see them, and stays where they were last seen when you can't.
- The arenas' rounded corners have lost their stray dark lines, and shadows on the champions' backs are smooth instead of blocky.

## v0.46.0 (2026-12-24 14:14 UTC): Something to cheer about
- Every swing now leaves a drawn sweep behind the weapon: thick where it is, thin where it came from, running the way that blow runs. Stabs and hammer blows drive a wave outward.
- Shots flash in their own colour as they leave the hand. When they miss they drop and fade; when they strike stone they glance off it.
- Sparks are real little stars now instead of thin crosses.
- The people in the stands are people: heads, hair, clothes and arms, which they throw up when somebody falls or an ultimate goes off.

## v0.45.0 (2026-12-24 14:00 UTC): Clouds and stars
- Ultimates: the last blocky pieces are gone. Thor's and Zeus's clouds are round and their bolts are bolts, Ah Puch's ribs and skull, Zurvan's lamps, Fafnir's venom and the witches are smooth, and Nut now arches over the arena as one body full of stars.
- The mark a blow leaves (star, cut, claws, teeth, petals, splash and so on) has smooth sides, a hot middle and a dark edge, so it stands out on every floor.
- While you choose a boon, both sides are shown below the cards, with their roles, so you can choose against who you face.

## v0.44.0 (2026-12-24 13:45 UTC): Bark and bone
- About 25 thrown things have proper shapes: chains with links, musical notes, a wave that curls, lightning, harpoons with a rope, sun and frost arrows, a moon cake, a dumpling, a skull with a flame behind it, the rabbit, the sickle and more.
- The owls, magpies, imps, the king with the horn and Hou Yi's stone sons are rounded like the other creatures.
- Walls set down in the arena are no longer rows of blocks: Khione's snow is snow, Poseidon's water curls over, Geb's hill has turf and barley, Hephaestus's lava runs in streams.
- When somebody points out a foe, the sign stands above the foe's name instead of on it.

## v0.43.0 (2026-12-24 13:37 UTC): Creatures
- Champions blink. They wince when something hits them, screw up their eyes when stunned, blinded or afraid, open them wide for an ultimate, and close them when they fall.
- Every creature that runs at people has a real body now, with shoulders, a waist and legs that gallop: Fenrir, Cerberus, Gullinbursti, the Bull of Heaven, the lion, the stag, the doe, Baba Yaga's riders, the hounds, the poodle, the goose, the scorpion man, the serpents and more.
- The headless coach has wheels with spokes.
- What a champion throws or calls is prepared before the round, so the first use no longer catches.

## v0.42.0 (2026-12-24 13:27 UTC): The stands
- The crowd can be heard: a low murmur during the match, a cheer when a foe falls, a gasp when one of yours does, and a roar when you take a round. It gets louder as the stands jump. Options has a switch for it.
- 3, 2, 1 is counted on a drum and "Fight" is a gong with horns. The horn, victory, defeat, takedown, fall, heal and shield sounds are now real drums, bells, harps and horns in place of the last computer beeps.
- Buttons answer softly when the cursor reaches them.

## v0.41.0 (2026-12-24 13:23 UTC): Seats
- "Round 1", the countdown, "Fight" and "Round won" stand on a dark ribbon near the top, clear of the champions. The end of a round also shows the score of the match.
- The page for a game with friends has a seat for each player, with their champion's picture, and an outline of a helmet where a bot will play.
- Champions' portraits and the four role signs are smooth at every size, with no pixel edges.

## v0.40.0 (2026-12-24 13:12 UTC): Pennants
- Long pennants stand beside the arena stairs and move in the wind, each arena in its own colour.
- Quetzalcoatl's serpent is a real feathered serpent now: a round winding body, a ruff and wings of coloured feathers.
- The Seine's boat is a proper duck, with a hull, a neck and wings, and the ducklings are round.

## v0.39.0 (2026-12-24 13:06 UTC): Wings and tails
- Wings are alive: they fold back on a run, beat in the air and spring open behind a blow or an ability. Tails follow a turn, and Medusa's snakes never keep still.
- "How to play" is eight short cards with a sign each instead of a wall of text, shows your own keys, and has a button straight to the practice range.
- Sliders and switches in the options are in the game's own gold.
- The line of help in the practice range has a plate behind it, so it reads on any wall.

## v0.38.0 (2026-12-24 12:58 UTC): Smooth ground
- Every arena floor is now one slab with a soft, rounded outline and a low stone kerb, so you can always see where it ends. The square patches of different tiles are gone.
- Each side starts on a curved path edged in stone.
- The crowd's stands no longer cover the corners of the floor.
- The last blocky things have real shapes: stars over the stunned, Arachne's spider, Khepri's rolled sun, iron teeth and leaves of the snare, the straw doll, seeds, bulbs, thorns, icicles and the falling staff.
- Those who throw put their body into it; archers and Hephaestus are pushed back by the shot.
- The art pack has the new rounded models, smooth icons, painted surfaces and portraits, and the art guide says the right sizes for them.

## v0.37.0 (2026-12-24 10:28 UTC): Weight
- Capes, cloaks, hair, beards, ears, plumes and skirts now move by themselves: they trail behind a run, swing round on a turn and settle a moment late.
- The whole body goes into a blow. Fighters lean back before it and throw themselves into it as it lands, hardest on the last blow of a chain. Archers are pushed back by the shot.
- The champions' new eyes are really in now. The files in v0.36.0 were still the old ones by mistake.
- Smoother shading on every champion: no more blotches on arms and shoulders.
- The end page has stone steps, columns and gold rings in the style of the arenas, warmer light on the three best, and the score beside the word instead of behind a tall champion.
- "Play", "Fight" and "Again" are gold, so the main way on is easy to spot. Menu buttons and panels have rounder corners.
- The title page fades softly into the arena instead of in stripes.

## v0.36.0 (2026-12-24 10:00 UTC): Face to face
- The page for choosing a champion is new: they stand large on a plinth in their own light, their abilities are in a row, and pointing at one tells you about it and shows them doing it.
- Champions have real eyes, in their own colour, instead of two dark dots.
- Ability icons are smooth, on tiles with round corners.
- Bars, portraits, plates and the score table in a match have round corners to match.
- Letters in titles no longer run into each other.
- Faces are better lit in portraits.

## v0.35.0 (2026-12-24 09:38 UTC): Wings, petals and suns
- Thrown things, summoned birds and bats, heals and bursts have real shapes instead of small blocks: wings with feathers or skin, petals, leaves, flames, blades, coins, stars, hearts, suns and moons.
- Many ultimates rebuilt from them: Persephone's meadow, Khione's pines, Caer's swans, Itzpapalotl's knife wings, Horus's sun and moon, Lilith's moon, Poseidon's jets, Xochipilli's flower war and others.
- Tu'er Shen's heart on the ground is a proper heart.
- White things keep their shading instead of burning out.
- Thorns are thorns, and flowers that grow on the ground have petals.

## v0.34.0 (2026-12-24 09:23 UTC): Runes
- Runes: a small page beside the champion choice and in the lobby. Three rows, one pick from each. Every rune gives a little and takes a little, all are open from the start, and plain ones change nothing.
- Champions have richer, lighter colours, so they stand out more from the ground.
- If a match runs below 40 frames a second for a while, the game switches to the simpler picture by itself, once. Fine picture in Options turns it back.
- Runes work online and in the practice range.

## v0.33.0 (2026-12-24 09:13 UTC): Fire and sparks
- Fire, smoke, dust, sparks, petals, drops and hit stars are drawn like a cartoon now, in the colours of whoever made them.
- A champion who falls or vanishes leaves petals, drops, embers or stones of their own colour.
- Thrown things and summoned creatures have soft light and shade instead of one flat colour.
- The ambrosia is a golden ball with two turning bands, and the small cups are real goblets.

## v0.32.0 (2026-12-24 09:06 UTC): Round and painted
- A new look, aimed at SUPERVIVE's kind of picture: no more pixels or hard boxes.
- All 60 champions are rounded and softly painted, with shade in the folds. Joints and animations are the same.
- Four newly painted arenas: ground with a large emblem in the middle, stone walls with carved bands, round columns, basins with a stone rim, curved stands and rounder worshippers.
- Rings under champions, danger areas, domes and the edge of your sight are clean lines now.
- Ability icons are smooth, panels and buttons have round corners, portraits are brighter.
- Walls and columns cast a soft shade on the ground around them.
- New option: Fine picture. Turn it off if the game runs slowly.
- Your own floors and walls now go in art/surfaces. The art guide says how.

## v0.31.0 (2026-12-24 08:41 UTC): Smoother screens
- Pages fade into each other instead of jumping, and every page is equally dark behind.
- A match opens and closes out of the dark.
- Buttons rise a little under the cursor and give when pressed.
- Boon cards are dealt one after the other, and the one under the cursor comes up.
- The title's shade fades out at its edge, so the line under the name is always readable.

## v0.30.0 (2026-12-24 08:32 UTC): Made of what they are
- The blasts that go off around a champion no longer share one plain ring. There are 77 of them, and each is made of its owner's own stuff: Geb's turf, Fafnir's gold, Lilith's feathers, Ah Puch's bones, Zeus's bolts, Hades' cold fire, Khione's snowflakes.
- They move by what they do to you, whoever they come from. A shove races outwards, fear stands up at the edge and leans in, a stun runs through the floor in rings, silence closes in, charm winds round as hearts, a slow lies down everywhere, and a gift goes up like a fountain.

## v0.29.0 (2026-12-24 08:24 UTC): Weight
- Heavy blows land: both champions hold still for the blink in which it happens, and the camera is knocked the way the blow goes and swings back.
- The last fall of a round gets its moment. The camera leans in on it and, when you play against bots, time slows down. The winners celebrate after that, not during.
- Names and health bars no longer lie on top of each other in a crowd: yours stays put, and the others make room.
- Damage and healing that you neither dealt nor took is written small and faint, so your own numbers stand out.
- Geb's ultimate heaves broken turf instead of a thick bright green ring, and the sky over it is darker.

## v0.28.0 (2026-12-24 08:09 UTC): You can see it on them
- Whoever is not master of themselves now looks it. Stunned champions reel with stars round their heads instead of freezing in place, the frightened hunch and shake behind their hands, the charmed lean in with their arms out, the blinded feel their way, the rooted pull at their feet and the slowed trudge.
- Each of these fades in and out, so nobody snaps back into shape when it wears off.

## v0.27.0 (2026-12-24 08:06 UTC): To you, from me
- Every healer now sends something of their own across, and it travels in its own way: Persephone's petals tumble, Quetzalcoatl's plumes fly side by side, Khepri rolls the sun, Arachne sews a thread through the air, Hecate's torches circle each other, Khione's snow falls on the friend, Sequana pours, Morana's shoots come up along the ground, Charon tosses a coin, the Siren sings a line of notes. Twenty-nine champions in all.
- Where it lands it always opens in the same green for a mend, and in pale blue for a shield or another favour, so the meaning stays the same whoever sent it.

## v0.26.0 (2026-12-24 07:57 UTC): Ready for Epic's relay
- Room codes can now go through Epic's free relay: host online, send the five letters, and nobody needs an account, an open port or anybody's address. It switches on once the game is registered with Epic (EPIC.md); until then the menu offers what it did before.
- Clear words for what can go wrong on the way: a wrong code, a full room, a host who does not answer, Epic out of reach.
- Pictures of the match that arrive late are thrown away instead of holding up the newer ones, on every kind of connection.

## v0.25.0 (2026-12-24 07:07 UTC): Lands on its feet
- A dash or a leap is one movement from start to end: the body stretches out for as long as it flies, leans into a jump, and gives at the knees when it lands. Before, it was back in its resting pose halfway there.
- A cast that is called off or interrupted lowers the arms at once, instead of finishing the gesture for nothing.
- Geshtinanna's Trellis is fewer, darker vines, so the people standing in it can be seen.
- `tools/relay_setup.sh` makes one script that turns a fresh server into the relay for online play.

## v0.24.0 (2026-12-24 07:00 UTC): Room codes
- Host online: you get a code of five letters, friends type it in, and you play. Nobody opens a port on a router, nobody needs an account, and no player sees another player's address.
- It works through a relay, a small program on a server. The game does not have a server of its own yet, so for now its address is typed on the Play with friends page. `relay/README.md` says how to run one.
- The lobby shows the code in large letters, with a button that copies it. Guests see it too, so they can invite others.
- When something goes wrong it says what: a wrong code, a full room, a relay that does not answer, a host who left.

## v0.23.0 (2026-12-24 06:51 UTC): A gesture for everything
- Every ability has a whole-body movement of its own kind: a healer gathers a heal at the chest and holds it out, seeds are planted on one knee, stones are thrown from behind the shoulder, shields are pushed out with both hands. There are 31, and before there were two.
- Movements wind up slowly, let go quickly, go a little too far and take their time coming back, instead of being squeezed or stretched to fit. The body leads, the arms follow, the weapon comes last.
- Feet that are walking go on walking while you cast.
- Persephone has hers picked by hand, and so have twenty others where the movement is the character.
- A heal that has no missile of its own is seen crossing from the healer to the friend, in the healer's own petals, water, snow or light, and opens where it lands.
- Your own art can bring clips for single abilities: `skill_q`, `skill_f` and so on. See the art guide.

## v0.22.0 (2026-12-24 06:42 UTC): Clearer in a crowd
- The green, blue or red outline now runs only round the outer edge of a champion. Before, it was drawn round every small part as well, which hid their own colours.
- White clothes and pale champions are a little less bright, so you can see their folds.
- Heimdall's Gjallarhorn is seven thin see-through rings instead of thick solid ones.
- The pillar of light in Hyacinthus' Solar Noon is see-through. It was meant to be, and was solid.
- Whatever falls from the sky no longer passes in front of the camera.
- Balance after about 90 bot matches with the bigger circle of vision. Up: Calliope, Geshtinanna, Itztlacoliuhqui, Lilith, Khione. Down: Barbatos, Zurvan, Thelxiepeia, Medusa, Thor.

## v0.21.0 (2026-12-24 06:22 UTC): The Podium
- A victory screen: the best three of the match stand on a podium, third first and the MVP last and highest, showing off their attacks. Each has a card with takedowns, assists, falls, damage, mending and what they were best at. The full table is behind "Scores".
- MVP points: takedown 60, assist 40, fall -35, 100 damage 12, 100 mended 17, 100 taken 5, ambrosia 30, winning 60. Over 36 bot matches ranged champions were MVP 14 times, supports 10, tanks 8 and fighters 4.
- Assists count: whoever hurt the fallen in the last six seconds, or mended the one who felled them in the last five.
- An icon for each role: a shield for tanks, crossed blades for fighters, sights for ranged, a cross for support. They stand beside every champion in the Tab table, the champion page, the lobby and the practice picker. They can be replaced: art/icons/role_tank.png and so on.
- The circle in which you see everything around you is bigger: 3 metres instead of 1.8.
- Champions make an entrance when a round begins: some drop from above, some rise from the floor, some arrive in a flash, some walk in.
- Dashes and leaps leave afterimages, and whoever blinks leaves a little of themselves behind.

## v0.20.0 (2026-12-24 06:10 UTC): Blow by Blow
- Online: a guest's own attacks, leaps and dashes start the moment the button is pressed, instead of waiting for the host's answer. On a test line with 60 ms each way and 3% loss, corrections of more than 30 cm went from about one in sixteen to about one in ninety.
- Every kind of blow leaves its own mark for a fifth of a second: three lines for claws, one for a blade, a star for a hammer, petals, water, glass, ink and more.
- Champions fall in their own way: Asag goes to rubble, Persephone to petals, Sequana to water, Uriel to embers.
- Whoever is still standing on the winning side shows off their own little habit after the round.

## v0.19.0 (2026-12-24 06:00 UTC): Everyone Walks Differently
- All 60 champions carry themselves in their own way. Tu'er Shen hops with both feet, Asag and Polyphemus stamp, Skadi skates on her skis, Xochipilli never stops dancing, Thoth wades and nods like an ibis, Charon and Sequana rock in their boats, Itzpapalotl flutters, Lilith and Uriel barely touch the floor.
- Wings beat and tails swing all the time, each at its own speed.
- Small, short-lived traces on the floor behind many champions: snow, petals, embers, ripples, coins. A hidden foe leaves none.
- The champion page shows the champion in 3D: standing, walking and showing their main attack. The page no longer runs off the right side of the screen, and the whole kit fits for nearly everyone.
- A one-second cooldown is no longer listed on abilities that cost energy.
- Balance over some 180 bot matches: Calliope, Geshtinanna, Arachne, Thelxi, Baba Yaga, Patroclus and Asag up. Barbatos, Camazotz, Ah Puch, Persephone, Khepri, Tiamat, Pythia and Poseidon down.

## v0.18.1 (2026-12-24 05:44 UTC): A to Z
- The practice range lists all champions from A to Z. The champion page and the lobby are A to Z within each role.

## v0.18.0 (2026-12-24 05:42 UTC): Sixty
- Sixty champions. New: Fafnir and Xiuhtecuhtli (tanks), Itzpapalotl, Lilith and Ek Chuah (fighters), Barbatos and Zurvan (ranged), Calliope, Caer Ibormeith and Geshtinanna (support).
- New tricks: Zurvan steps back to where he was three seconds ago, and inside his ultimate the cooldowns of foes stop while those of friends run three times as fast. Barbatos calls four kings with their trumpets. Geshtinanna trades places with a friend.
- Pythia now sits in her bronze tripod, in ivory and laurel, so that nobody takes her for Hecate. Hun Batz is a ginger howler with a ruff, so that nobody takes him for Xochipilli.
- Tiamat's base is round.
- First balance pass for the ten; Calliope, Lilith, Geshtinanna and Baba Yaga up, Barbatos, Fafnir, Xiuhtecuhtli, Khione and Pythia down.

## v0.17.0 (2026-12-24 05:20 UTC): Fifty
- Six new champions, 50 in all.
- Asag (tank), the fever demon of Sumer: a walking heap of boulders. Three of his stone sons run at foes, and his ultimate brings ten of them marching round him.
- Geb (tank), the Egyptian earth, with a goose on his head. He throws the goose. His ultimate heaves the ground in waves while Nut bends over the field and shields friends.
- The Dullahan (fighter), Ireland's headless rider: on a black horse, his own head held out like a lantern, with a whip made of a spine. His ultimate brings a troop of dead riders.
- Ishtar (ranged), Queen of Heaven: eight-pointed stars, a hunting lion, the doors of the underworld dropped on foes, and the Bull of Heaven charging across the whole arena.
- Tiamat (ranged), the salt sea as a horned serpent: splashing water, vipers, a scorpion man who stands guard, and eleven different monsters one after another.
- Morana (support), the straw woman the Slavs burn and drown every spring: a sickle that cuts foes and mends friends both ways, and an ultimate that makes fallen friends get straight up again. The kill messages show who brought them back, and with what.
- Creatures that champions send out now run on their own legs.
- The lobby and the practice champion picker are ordered by role and fit everyone on screen.
- Balance: 216 matches with all 50. Asag, Geb, Eitri, Hecate, Uriel, Medusa, Pythia and Hyacinthus a little weaker; Thoth, Persephone, Heimdall and Horus a little stronger.

## v0.16.0 (2026-12-24 04:59 UTC): Snow, Straw and Chicken Legs
- **Ability icons are easy to tell apart.** Every ability has a coloured tile: the colour says what it does (red and orange hurt, purple holds, green mends, blue protects, turquoise moves you, gold is the ultimate) and the shape says how you use it (an arrow is a shot, a disc is a place on the floor, a slash is a blow, a star goes off around you, chevrons are movement). No two abilities of a champion share a colour, and 22 icons that looked too much like another in their kit were drawn anew. The same tiles are used in the champion screen, the boons and the kill messages.
- Four new champions, which makes 44:
- **Skadi**, ranged: a hunter on skis. After pushing off she can shoot on the run, she hangs Loki's snake over a spot, and her father's mountain hall comes up under foes as her ultimate.
- **Itztlacoliuhqui**, fighter: the blindfolded frost lord with the sun's arrow through his cap. His broom sweeps foes back and wipes enemy fires, webs, walls and traps off the floor, and he can blindfold someone so that they only see what is right beside them.
- **Baba Yaga**, support: rides a mortar, throws skulls and dumplings, turns a comb into a forest and a towel into a river. Her ultimate is the hut on chicken legs, which stamps.
- **Sequana**, support: the Seine, in a duck boat. Ducklings swim after foes, and her currents carry people along with them. Her ultimate is the whole river in flood.
- The champion screen has room for more.
- 41 new sounds. The art pack and guide include all four.
- Balance after about 216 bot matches: Sequana, Baba Yaga, Camazotz, Hou Yi, Hyacinthus and Thoth a little stronger; Hun Batz, Hades, Chang'e, Pythia and Itztlacoliuhqui a little weaker.

## v0.15.0 (2026-12-24 04:34 UTC): Forty
- Four new champions, which makes 40: 8 tanks, 10 fighters, 11 ranged and 11 supports.
- **Uriel**, fighter: wings of fire and the sword that turned every way. A hand of flame drags foes in, a crack to the abyss holds them, and for his ultimate the sword of Eden, as long as a gate is wide, goes round him three times.
- **Mephisto**, ranged: his contracts write down all the harm done to a foe, and then the foe pays part of it again. He can trade places with a foe, he leaves by the way he came in, and his poodle is not a poodle.
- **Hecate**, support: a torch in each hand, pale hounds that hold foes by the ankle, and three roads that mend and hurry friends and slow foes. For her ultimate there are three of her.
- **Khione**, support: she shields more than she mends. Snowballs that dust everyone near, thin ice, a snowdrift that stops shots, and a snowfall that settles on friends as a growing shield.
- A new shape for abilities: three roads that meet.
- 40 new sounds, 36 new icons, and the art pack and guide include all four.
- Small balance changes after 144 bot matches: Uriel, Polyphemus, Heimdall and Hun Batz a little stronger; Pythia, Chang'e, Camazotz and Loki a little weaker.
- Fixed before release: playing with friends could not have carried one more kind of status than it had; now it can.

## v0.14.0 (2026-12-24 04:14 UTC): The Smith and the Boar
- New champion: **Eitri**, the dwarf who forged Mjolnir. A tank in the spirit of Ornn: his bellows make foes brittle, so the next heavy blow, stun or shove cracks them; his Slag Pillar cools into cover he can charge into; his ultimate sends the golden boar Gullinbursti out and back.
- Every ultimate has a look of its own. About 25 of them were a see-through dome or a flash; now Thoth unrolls a written page, Arachne weaves a round tapestry, Persephone covers the floor in flowers, Tu'er Shen draws a heart, Heimdall opens the rainbow.
- Champions are picked in four groups now: Tank, Fighter, Ranged and Support. A side of bots still has one tank or fighter, one ranged and one support.
- Supports hit about a quarter harder and mend about a quarter less. Pythia is the exception: she is still mostly a healer.
- Small balance changes after 180 bot matches: Achilles, Eitri, Khepri, Ra, Sun Wukong, Camazotz and Thelxi are a little stronger; Horus, Hephaestus and Xochipilli a little weaker.
- 22 new sounds for Eitri, and the art pack and art guide include him.

## v0.13.0 (2026-12-24 03:56 UTC): Every Blow Its Own
- **Attack chains.** All 16 melee champions now strike in chains of 3 or 4 different blows, each with its own movement and sweep. The last one is the heaviest. Stop for a moment and the chain starts over.
- **Every ranged and support champion attacks in their own way:** Thoth writes, Hephaestus hammers rivets, Thelxi strums up and down, Khepri pushes the sun, Arachne casts a line, and so on.
- **384 new sounds.** Each champion has an instrument that all their abilities are played on, each ultimate has its own theme, each melee weapon its own swing, and what you hit with decides how it lands.
- **Practice range.** It opens at once. Tab switches champion on the spot, with no menu and no reset. There is a dummy that stands, a walking foe, a walking friend to heal, and a pair that hit each other so there is always someone to mend. T refills cooldowns and energy, Y turns them off. Your damage and damage per second are shown.
- **Point at an ability** to read what it does, with its numbers.
- **Energy abilities** have a cooldown of one second. Only those that keep going for longer wait until they are done. They no longer give energy back.
- **Zoom** with the mouse wheel, plus and minus, or a pinch. The arenas are about 17% bigger.
- **Summons look like what they are.** Arachne's Daughters are four large spiders on silk threads that leave a web where they bite, poison and slow. Hun Batz's Troupe are six howlers that bound through the air, splash ink and leap on to a second foe. Sun Wukong's hairs are little kings running in a line. Khepri's scarabs roll small suns. Bats and birds beat their wings.
- Fixed: sparks and splashes could appear in the middle of the arena instead of where the blow landed.

## v0.12.1 (2026-12-24 03:08 UTC): Fairer Fights
- Balance after about 380 matches between bots: Poseidon and Atalanta have more health and hit a little harder, and Raijin has more health. Achilles has less health and hits a little softer, and Patroclus hits a little softer.

## v0.12.0 (2026-12-24 02:56 UTC): Level Ground
- **The arenas read as flat.** Anyone behind a pillar used to be drawn through a dotted hole in it, which made them look as if they stood on top. Now a wall or pillar sinks into the floor while it would hide somebody you can see, and rises again afterwards. It still blocks movement, shots and sight.
- The land around each arena and the ponds are level with the arena floor.
- **The ambrosia shows that it is being hurt.** It flashes red, shakes, throws off chips and shrinks. It has a health bar and damage numbers, and it throbs red when it is nearly broken. You only see this while you are looking at it.
- **Persephone is remade:** long loose hair, one blossom tucked in it, and a soft pink dress. The branches, the collar of petals and the tall staff are gone.
- **Hou Yi has one plain sun** behind his shoulders instead of a ring of nine.
- Small pieces are gone from Zeus, Poseidon, Hades, Raijin, Ne Zha, Thor, Patroclus, Pythia, Hyacinthus, Xochipilli, Chang'e, Tu'er Shen, Ah Puch, Hun Batz, Thoth, Thelxi, Arachne, Charon, Polyphemus and Medusa. Each keeps one or two large shapes.
- The art pack has the new models.

## v0.11.0 (2026-12-24 01:46 UTC): Watchman and Serpent
- Two new champions, from the hero shooter: Heimdall and Quetzalcoatl. That makes 35.
- Heimdall, melee: broad sweeps of a long sword and a horn that throws foes back. Hears the Grass Grow shows him and friends near him where every foe is for four seconds, behind them, in the dark and through walls. Rainbow Bridge is a long lane that hurries and mends friends and slows foes. A rainbow stands behind him.
- Quetzalcoatl, support: feathers that cut foes and mend friends, and a wind that lifts a friend out of trouble. His ultimate is the great feathered serpent. It flies through walls, stuns foes, and mends friends past their limit.
- Both have plainer paint here than in the hero shooter, to match the others.
- Balance after another 192 bot matches: Sun Wukong and Medusa a little weaker; Hades, Ra and Hyacinthus a little stronger.
- The art guide lists the right sizes for thrown things. Some lengths were too short.

## v0.10.0 (2026-12-24 01:19 UTC): Call it out
- Call-outs, since friends don't share sight. Press G to mark a spot, or the foe under your cursor, for your side. Only your side sees it. On a controller it is Up on the d-pad, and the key can be changed in Options.
- A mark is a pin with a face on it: the foe's face in red, or the caller's face where they want you to look. If the place is off your screen, the pin waits at the edge and points to it.
- You can only mark a foe you can see, so a call-out never gives away somebody hidden.
- Friendly bots call out foes near you that you can't see. They come to the spots you mark and go for the foes you mark.
- Balance measured again over another 80 bot matches. The champions changed in v0.9.0 now win between 36% and 65%. Small new changes: Camazotz, Medusa and Hephaestus a little weaker; Ra and Hades a little stronger.

## v0.9.0 (2026-12-24 01:13 UTC): Told apart at a glance
- Every champion now has one or two large shapes and stronger colours of their own, chosen to read from the camera above, as Hya asked. A little more detail, not a lot.
- Greece: Zeus wears storm clouds and a crown of lightning. Poseidon has shells, coral and a wave at his back. Hades burns ghost green. Achilles has a horse-mane crest and a red cloak, Patroclus is sky blue under green laurel. Atalanta wears the boar. Medusa has a cobra's hood, Pythia her python, Thelxi great fins and coral hair, Hyacinthus his flower opening behind him, Persephone branches in blossom. Hephaestus carries a lit forge. A sheep rides on Polyphemus. Charon has a lantern and Arachne a web.
- Everyone else: Thor has a winged steel helm and a pale fur, Loki long gold horns, Freya a collar of falcon feathers, Chang'e the full moon behind her, Hou Yi all nine suns, Ne Zha a lotus, Tu'er Shen a loop of red thread, Set a red mane, Khepri open wing cases, Thoth his scrolls, Hun Batz jade ear spools and his book, Ah Puch an owl with open wings, Raijin storm marks on his drums.
- Camazotz, Horus, Ra, Sun Wukong and Xochipilli already stood out and keep their looks.
- Portraits, the art pack and the art guide show the new looks. Names of files, parts and animations are the same as before.
- Small balance changes after 160 bot matches: Ah Puch, Freya and Hephaestus a little weaker; Ne Zha, Thoth, Khepri and Zeus a little stronger. These have not been measured again yet.

## v0.8.0 (2026-12-24 01:03 UTC): Eyes in front
- Sight, as Hya asked. You see a 150 degree cone toward your cursor, and walls and columns block it. The part of the arena you can't see is dark, and foes in it are hidden: no body, no name, no health, no numbers.
- You still notice a foe who is right beside you, the ground still shows where something is about to land, and you still hear fights you can't see. If something hits you from out of sight, a red arrow shows which way it came from.
- Friends see for themselves. To try it the other way, "Own eyes only" on the champion page turns into "Friends share sight". A host can switch it for an online game too. When you have fallen you watch through a friend's eyes.
- Bots play by the same rule. They only know about foes they can see, go looking where they last saw one, turn when they are struck from behind, and come to help a friend in a fight.
- Online, the host no longer tells players where hidden foes are.
- Walls and columns are now a little taller than the gods. They open up in a grid of holes where they would cover someone you can see.
- Kill messages show the icon of the ability that did it, instead of "felled". The closing ring has its own icon.
- High ground is gone, as Hya asked. Gardens of Kunlun is now a flat arena with columns, walls and ponds.
- The top bar shows a foe's health as you last saw it.

## v0.7.0 (2026-12-24 00:07 UTC): High ground
- A fourth arena, the Terraces of Kunlun: two raised terraces above a low middle, with a healing cup on each.
- High ground: feet climb by the steps, leaps and blinks land up there directly, and anyone can drop off the edge. A ledge stops a dash.
- From the terraces, shots fly over the low walls.
- Rings, danger marks and shapes on the ground follow the steps and ledges.
- Bots find the steps, drop off edges, and go up for the healing cups.
- Balance: 256 more bot matches since the last release. Hephaestus, Medusa, Hun Batz, Xochipilli and Ah Puch a little weaker; Hyacinthus, Khepri, Atalanta, Ra, Zeus and Camazotz a little stronger.

## v0.6.0 (2026-12-23 23:46 UTC): Abilities in three dimensions
- Area abilities stand up from the ground: bubbles, low walls, tall columns and wedges, all faint and see-through in their side's colour. Foes' walls have a toothed top, friends' are smooth.
- New shapes instead of circles: Sun Wukong's pillar topples in a lane, Hephaestus cracks a line of fire, Charon's river and Set's wall of thunder run across your path, Persephone's ice and Polyphemus' cracks are crosses, Thoth's seal and Arachne's tapestry are squares, and Pythia's serpent is a ring with a safe middle.
- Height matters: five storms stand tall and hurt foes who leap through them (Zeus' Thundercloud, Set's Sandstorm and Storm over the Dunes, Camazotz' House of Bats, Thor's Whole Storm). A leap still clears everything else.
- You see what is coming: boulders, apples, ink pots and slag fly in an arc, suns fall out of the sky, the staff tips over, roots and ice push up.
- Foes who are thrown back leave the ground, and sweeping blows have a raised edge.
- Aiming shows the real shape of the ability where it will land.
- Bots step out of the new shapes the short way.
- Balance: 96 more bot matches. Charon, Thoth and Poseidon a little stronger; Hephaestus, Medusa and Patroclus a little weaker. These last changes are not measured yet.

## v0.5.0 (2026-12-23 23:31 UTC): Easier to read
- Calmer arenas: the same floor tiles, but darker and with less contrast and colour during a match, so champions stand out. "Calm arena colours" in Options turns it off.
- Friend and foe at a glance: you are green, friends are blue, foes are red. Foes have a thicker outline and a toothed ring at their feet, friends a smooth one, so it does not depend on colour alone. Options can make foes yellow or magenta.
- Danger shows before it lands: when a foe winds up a swing, a blast or a charge, the area it will hit fills up on the ground.
- Everything thrown has an outline and a trail in its side's colour, and changes colour when it is thrown back.
- Foes' ground areas are striped with a thick edge. Friends' areas are faint.
- Champions are drawn 14% bigger with a little light of their own. The fallen turn grey and vanish sooner. How far things reach has not changed.
- Less clutter: smaller bursts, damage numbers add up instead of piling up, and fewer words over heads.
- Balance: about 480 bot matches over the thirty-three. Twenty champions adjusted, among them Hun Batz weaker and Sun Wukong stronger. The last small changes are not measured yet.

## v0.4.0 (2026-12-23 23:06 UTC): Thirty-three champions
- Fourteen more champions, with their new models from the hero shooter: Patroclus, Hou Yi, Ne Zha, Set, Horus, Loki and Thor (melee), Chang'e, Hephaestus, Ra and Freya (ranged), Khepri, Arachne and Charon (support). That makes thirty-three.
- Chang'e and Hou Yi are a pair. Her moon blades stay where they land until she calls them all back through her foes, and three hits root. He leaps into fights, and can fly to her from more than twice as far as to anyone else. Near each other, both walk faster.
- Achilles and Patroclus are a pair too. If either falls, the other fights in a fury.
- Charon's boat carries friends who stand close, and nothing can touch anyone on board.
- Hephaestus sets down bronze automatons that shoot the nearest foe.
- 65 new ability icons, 16 new thrown things, and new ground effects: fire, sand and webs.
- Smaller tiles in champion select and the lobby, so everyone fits on one page.
- Balance: strengths were measured over about 150 bot matches while adding the new ones. With this many champions that is only a rough first pass.
- Art guide and art pack cover all thirty-three, with a Blockbench file each.

## v0.3.0 (2026-12-23 22:47 UTC): Eleven more champions
- Eleven more champions, each with nine abilities and five boons of their own, using their models from the hero shooter: Hades, Poseidon, Achilles, Polyphemus and Camazotz (melee), Zeus, Atalanta, Medusa and Hun Batz (ranged), Pythia and Thelxi (support). That makes nineteen.
- New things to dodge: Poseidon raises a wall of water that stops shots, Medusa leaves a nest that spits venom, Zeus' lightning jumps from foe to foe, Hades lets Cerberus loose down a lane, and Camazotz turns the ground around him into a house of bats.
- Champion select and the lobby fit the bigger roster, sorted by role.
- Balance: the new ones were measured against the old over about 60 bot matches and the outliers pulled in. Poseidon, Hades and Hyacinthus are stronger, Achilles and Raijin a little weaker.
- Art guide, art pack and swappable pieces cover all nineteen, including a Blockbench file for each.

## v0.2.0 (2026-12-23 22:08 UTC): Play with friends
- **Play with friends:** one person hosts, up to five others join, and bots fill the empty places. Games on the same network show up in a list; anyone else types the host's address.
- A lobby to choose sides, champions, match size, bot strength, arena and boons.
- Friends can join a match that is already going and take over a bot. If someone leaves, a bot takes their place.
- Your own walking is shown at once even when the connection is slow.
- The round title no longer shows in practice.

## v0.1.0 (2026-12-23 21:53 UTC): first playable
- Eight champions: Raijin, Xochipilli, Sun Wukong, Hyacinthus, Thoth, Persephone, Ah Puch and Tu'er Shen the Rabbit God. Each has nine abilities: two attacks, an escape, a defence, a trick, three stronger abilities paid for with energy, and an ultimate.
- 1v1, 2v2 and 3v3 against bots at three strengths. First to three rounds.
- Healing is limited to recent damage, an ambrosia orb in the middle to fight over, small healing cups, and a ring that closes after 75 seconds.
- Boons: pick one of three before each round. Every champion has five of their own, plus seven that anyone can get. They can be switched off.
- Three arenas: Steps of Olympus, Ball Court of Xibalba, Asphodel Ford.
- Practice with still opponents, how to play page, options with key changes, controller support.
- Your own art, models, sounds and music from an `art` folder beside the game.
