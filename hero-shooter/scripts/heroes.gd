class_name Heroes
## Every fighter's numbers and words. Change values here to rebalance the game.
## h = height in metres, r = body radius, head = height of the head's centre, head_r = crit radius.
## cd = cooldown in seconds. Faith (the ultimate) fills from damage, healing, time and the altar.

const ORDER := ["hades", "poseidon", "achilles", "polyphemus", "hyacinthus", "hun_batz", "zeus", "atalanta", "medusa", "camazotz", "persephone", "ah_puch", "pythia", "siren"]
const ROLES := ["Tank", "Damage", "Support"]
const NEED := {"Tank": 1, "Damage": 2, "Support": 2}   # one, two, two: the shape of every team
# top = height of the model in its own units, eye = middle of the face in the same units

const DATA := {
	"zeus": {
		"name": "Zeus", "kind": "God", "role": "Damage", "title": "King of Olympus", "pantheon": "Greek", "model": "zeus", "top": 18.1, "eye": 15.3,
		"color": Color(0.55, 0.78, 1.0), "hp": 225, "speed": 6.0, "h": 2.35, "r": 0.5, "head_r": 0.27,
		"range": 16.0, "faith": 1500,
		"fire": {"name": "Thunderbolt", "rate": 0.5, "dmg": 42, "speed": 55.0, "rad": 0.18, "splash": 1.4, "ammo": 10, "reload": 1.3, "text": "Hurl a fast bolt that bursts on impact."},
		"alt": {"name": "Chain Lightning", "cd": 6.0, "text": "Lightning leaps between up to three foes near your aim."},
		"shift": {"name": "Storm Step", "cd": 7.0, "text": "Flash forward on a crack of thunder."},
		"e": {"name": "Thundercloud", "cd": 12.0, "text": "Leave a cloud that strikes whoever stands under it."},
		"q": {"name": "Wrath of Olympus", "text": "For six seconds the sky strikes wherever you look."},
	},
	"poseidon": {
		"name": "Poseidon", "kind": "God", "role": "Tank", "title": "Lord of the Deep", "pantheon": "Greek", "model": "poseidon", "top": 17.2, "eye": 15.3,
		"color": Color(0.3, 0.8, 0.8), "hp": 450, "speed": 5.7, "h": 2.6, "r": 0.6, "head_r": 0.28,
		"range": 9.0, "faith": 1700,
		"fire": {"name": "Trident Spray", "rate": 0.75, "dmg": 16, "speed": 40.0, "rad": 0.2, "count": 5, "spread": 5.0, "life": 0.5, "ammo": 7, "reload": 1.5, "text": "Five jets of water. Best up close."},
		"alt": {"name": "Undertow", "cd": 8.0, "text": "Throw a riptide that drags the first foe it hits to you."},
		"shift": {"name": "Breaker", "cd": 8.0, "text": "Ride a wave forward and shove foes aside."},
		"e": {"name": "Tidal Wall", "cd": 15.0, "text": "Raise a wall of water that stops enemy shots."},
		"q": {"name": "Earthshaker", "text": "Strike the ground: foes around you are hurt and stunned."},
	},
	"achilles": {
		"name": "Achilles", "kind": "Hero", "role": "Tank", "title": "Best of the Greeks", "pantheon": "Greek", "model": "achilles", "top": 11.7, "eye": 9.6,
		"color": Color(0.95, 0.45, 0.35), "hp": 460, "speed": 6.3, "h": 2.1, "r": 0.5, "head_r": 0.25,
		"range": 3.0, "faith": 1600,
		"fire": {"name": "Spear Thrust", "rate": 0.55, "dmg": 48, "reach": 4.4, "cone": 28.0, "text": "A long thrust that hits everyone in line."},
		"alt": {"name": "Bronze Shield", "cd": 0.0, "hold": true, "text": "Hold to block attacks from the front. The shield mends when lowered."},
		"shift": {"name": "Swift-Footed", "cd": 7.0, "text": "Charge forward and knock down the first foe in the way."},
		"e": {"name": "Pelian Spear", "cd": 8.0, "text": "Throw the great ash spear for heavy damage."},
		"q": {"name": "Dipped in the Styx", "text": "Seven seconds unhurt, except from behind: mind your heel."},
	},
	"atalanta": {
		"name": "Atalanta", "kind": "Hero", "role": "Damage", "title": "The Huntress", "pantheon": "Greek", "model": "atalanta", "top": 11.4, "eye": 9.5,
		"color": Color(0.75, 0.85, 0.4), "hp": 200, "speed": 6.6, "h": 1.95, "r": 0.42, "head_r": 0.24,
		"range": 24.0, "faith": 1500,
		"fire": {"name": "Hunting Bow", "rate": 0.35, "dmg": 110, "min": 28, "draw": 0.7, "speed": 75.0, "rad": 0.1, "crit": 2.0, "text": "Hold to draw. A full draw to the head is deadly."},
		"alt": {"name": "Split Arrow", "cd": 7.0, "text": "Loose a fan of five arrows at once."},
		"shift": {"name": "Fleet of Foot", "cd": 6.0, "text": "Leap high in the direction you are moving."},
		"e": {"name": "Golden Apple", "cd": 12.0, "text": "Toss an apple no foe can resist chasing for a moment."},
		"q": {"name": "The Great Hunt", "text": "Eight seconds of instant full draws, and you see foes through walls."},
	},
	"pythia": {
		"name": "Pythia", "kind": "Hero", "role": "Support", "title": "Oracle of Delphi", "pantheon": "Greek", "model": "pythia", "top": 12.5, "eye": 9.6,
		"color": Color(0.55, 0.92, 0.75), "hp": 225, "speed": 6.0, "h": 2.0, "r": 0.45, "head_r": 0.25,
		"range": 14.0, "faith": 1500,
		"fire": {"name": "Omen", "rate": 0.42, "dmg": 26, "heal": 28, "speed": 30.0, "rad": 0.3, "homing": 5.0, "ammo": 16, "reload": 1.3, "text": "Orbs that curve to their mark: heal friends, hurt foes."},
		"alt": {"name": "Ward", "cd": 7.0, "text": "Shield the friend you aim at (or yourself) for 90."},
		"shift": {"name": "Foresight", "cd": 7.0, "text": "Blink a short way in the direction you are moving."},
		"e": {"name": "Delphic Vapours", "cd": 13.0, "text": "A cloud of vapour that heals friends and slows foes."},
		"q": {"name": "Prophecy", "text": "For five seconds no friend near you can fall: it is not yet their time."},
	},
	"polyphemus": {
		"name": "Polyphemus", "kind": "Monster", "role": "Tank", "title": "Shepherd of Etna", "pantheon": "Greek", "model": "polyphemus", "top": 16.9, "eye": 14.8,
		"color": Color(0.9, 0.75, 0.45), "hp": 600, "speed": 5.5, "h": 2.9, "r": 0.75, "head_r": 0.34,
		"range": 3.2, "faith": 1800,
		"fire": {"name": "Tree-Trunk Club", "rate": 0.95, "dmg": 75, "reach": 4.6, "cone": 55.0, "knock": 5.0, "text": "A slow swing that sends foes flying."},
		"alt": {"name": "Boulder", "cd": 6.0, "text": "Hurl a rock in an arc. Hurts everyone near where it lands."},
		"shift": {"name": "Stomp", "cd": 9.0, "text": "Leap, then land hard: foes nearby are hurt and slowed."},
		"e": {"name": "Eat a Sheep", "cd": 13.0, "text": "Restore 220 health over two seconds."},
		"q": {"name": "Nobody's Fury", "text": "Eight seconds of rage: faster, tougher and hitting harder."},
	},
	"medusa": {
		"name": "Medusa", "kind": "Monster", "role": "Damage", "title": "The Gorgon", "pantheon": "Greek", "model": "medusa", "top": 12.1, "eye": 10.4,
		"color": Color(0.6, 0.85, 0.35), "hp": 225, "speed": 6.1, "h": 2.05, "r": 0.48, "head_r": 0.27,
		"range": 13.0, "faith": 1550,
		"fire": {"name": "Venom Fangs", "rate": 0.11, "dmg": 9, "speed": 60.0, "rad": 0.12, "spread": 1.6, "ammo": 40, "reload": 1.6, "text": "The snakes spit a stream of venom."},
		"alt": {"name": "Stony Gaze", "cd": 8.0, "text": "Glare at a foe: slowed at once, then briefly stone if you hold your aim."},
		"shift": {"name": "Slither", "cd": 7.0, "text": "Rush along the ground, faster and harder to hurt."},
		"e": {"name": "Snake Nest", "cd": 14.0, "text": "Drop a nest of snakes that spit at foes."},
		"q": {"name": "Petrify", "text": "Foes in front of you who are facing you turn to stone and take more damage."},
	},
	"siren": {
		"name": "Thelxi", "kind": "Monster", "role": "Support", "title": "The Siren", "pantheon": "Greek", "model": "siren", "top": 11.3, "eye": 9.4,
		"color": Color(0.45, 0.9, 0.7), "hp": 225, "speed": 6.0, "h": 1.95, "r": 0.45, "head_r": 0.25,
		"range": 13.0, "faith": 1500,
		"fire": {"name": "Lyre", "rate": 0.3, "dmg": 19, "speed": 38.0, "rad": 0.22, "ammo": 20, "reload": 1.2, "text": "Pluck sharp notes. Friends close to you mend while you sing."},
		"alt": {"name": "Soothing Verse", "cd": 5.0, "text": "A burst of song heals friends around you for 75."},
		"shift": {"name": "Riptide", "cd": 7.0, "text": "Glide away on a current. You and friends nearby speed up."},
		"e": {"name": "Lullaby", "cd": 12.0, "text": "A slow note that puts a foe to sleep until hurt."},
		"q": {"name": "Siren Song", "text": "Foes who hear you walk helplessly toward you for three seconds."},
	},
	"hades": {
		"name": "Hades", "kind": "God", "role": "Tank", "title": "Lord of the Dead", "pantheon": "Greek", "model": "hades", "top": 18.6, "eye": 15.3,
		"color": Color(0.72, 0.5, 1.0), "hp": 550, "speed": 5.6, "h": 2.6, "r": 0.6, "head_r": 0.28,
		"range": 11.0, "faith": 1750,
		"fire": {"name": "Bident", "rate": 0.62, "dmg": 27, "speed": 38.0, "rad": 0.2, "splash": 1.5, "ammo": 12, "reload": 1.4, "text": "Twin bolts of soulfire that burst on impact."},
		"alt": {"name": "Chains of Tartarus", "cd": 8.0, "text": "Chain the first foe you hit in place and drain them to mend yourself."},
		"shift": {"name": "Helm of Darkness", "cd": 11.0, "text": "Vanish for three seconds and move faster. Attacking reveals you."},
		"e": {"name": "Wall of Shades", "cd": 12.0, "text": "The dead gather around you: a ward of 75, plus 60 for each foe nearby."},
		"q": {"name": "Loose Cerberus", "text": "The hound of the gate charges ahead, trampling and stunning everything in its path."},
	},
	"hyacinthus": {
		"name": "Hyacinthus", "kind": "Hero", "role": "Damage", "title": "Prince of Sparta", "pantheon": "Greek", "model": "hyacinthus", "top": 12.0, "eye": 9.6,
		"color": Color(0.66, 0.58, 1.0), "hp": 200, "speed": 6.3, "h": 1.95, "r": 0.42, "head_r": 0.25,
		"range": 15.0, "faith": 1500,
		"fire": {"name": "Discus", "rate": 0.62, "dmg": 55, "speed": 42.0, "rad": 0.24, "bounce": 2, "crit": 1.5, "text": "A bronze discus that bounces off walls twice, and hits 40% harder for each bounce."},
		"alt": {"name": "Apollo's Throw", "cd": 7.0, "text": "A blazing discus that cuts through foes, then comes back through them."},
		"shift": {"name": "West Wind", "cd": 6.0, "text": "Zephyrus carries you wherever you look, even upward."},
		"e": {"name": "Buried Bulb", "cd": 10.0, "text": "Plant a bulb. It bursts into bloom under the first foe to step on it: hurt and rooted."},
		"q": {"name": "Favour of the Sun", "text": "For seven seconds your discuses are small suns: thrown faster, and bursting on every hit."},
		"passive": {"name": "From the Blood, a Flower", "text": "Where you fall, hyacinths bloom and mend your friends."},
	},
	"hun_batz": {
		"name": "Hun Batz", "kind": "God", "role": "Damage", "title": "Howler Monkey Scribe", "pantheon": "Maya", "model": "hun_batz", "top": 11.2, "eye": 9.4,
		"color": Color(0.35, 0.85, 0.6), "hp": 225, "speed": 6.6, "h": 1.9, "r": 0.44, "head_r": 0.26,
		"range": 9.0, "faith": 1500,
		"fire": {"name": "Obsidian Chisels", "rate": 0.5, "dmg": 21, "speed": 52.0, "rad": 0.14, "count": 3, "spread": 2.4, "life": 0.7, "crit": 1.5, "ammo": 12, "reload": 1.2, "text": "Three volcanic glass chisels in a tight fan."},
		"alt": {"name": "Howl", "cd": 8.0, "text": "A howl heard for miles: hurts, shoves back and briefly stuns foes in front."},
		"shift": {"name": "Vine Swing", "cd": 6.0, "text": "Swing to the spot you aim at."},
		"e": {"name": "Ink Pot", "cd": 10.0, "text": "Splash foes with ink. Whoever is written in the codex takes 25% more damage for four seconds."},
		"q": {"name": "The Troupe", "text": "Eight monkey spirits leap from your page and hunt down foes."},
		"passive": {"name": "Canopy", "text": "Jump again in the air, and hold jump against a wall to climb."},
	},
	"camazotz": {
		"name": "Camazotz", "kind": "Monster", "role": "Damage", "title": "Death Bat of Xibalba", "pantheon": "Maya", "model": "camazotz", "top": 11.1, "eye": 9.6,
		"color": Color(0.95, 0.35, 0.4), "hp": 200, "speed": 6.2, "h": 1.95, "r": 0.44, "head_r": 0.26,
		"range": 12.0, "faith": 1550,
		"fire": {"name": "Sacrificial Flints", "rate": 0.27, "dmg": 25, "speed": 54.0, "rad": 0.14, "crit": 1.5, "ammo": 18, "reload": 1.2, "text": "Fling stone knives, quick and straight."},
		"alt": {"name": "Blood Drink", "cd": 8.0, "text": "Swoop where you aim and bite the first foe you meet. You mend as much as you bite."},
		"shift": {"name": "Take Wing", "cd": 7.0, "text": "Burst up into the air, with your wings rested."},
		"e": {"name": "Echo Shriek", "cd": 12.0, "text": "A shriek that hurts and slows foes in front. For four seconds its echoes show you every foe through walls."},
		"q": {"name": "House of Bats", "text": "For six seconds a storm of bats flies around you, tearing at every foe near you and feeding you. Your wings never tire."},
		"passive": {"name": "Night Flight", "text": "Hold jump in the air to fly up. When your wings tire you glide, and they rest when you land."},
	},
	"persephone": {
		"name": "Persephone", "kind": "God", "role": "Support", "title": "Queen of Two Worlds", "pantheon": "Greek", "model": "persephone", "top": 11.7, "eye": 9.5,
		"color": Color(1.0, 0.62, 0.78), "hp": 225, "speed": 6.0, "h": 2.05, "r": 0.45, "head_r": 0.25,
		"range": 14.0, "faith": 1550,
		"fire": {"name": "Thorns", "rate": 0.24, "dmg": 15, "speed": 46.0, "rad": 0.14, "crit": 1.5, "ammo": 24, "reload": 1.3, "text": "A quick stream of thorns."},
		"alt": {"name": "In Bloom", "cd": 0.0, "hold": true, "text": "Hold to wrap the friend you aim at in flowers, mending 90 health a second. Blows against them do 15% less, and you mend 30 a second yourself."},
		"shift": {"name": "Pomegranate Seeds", "cd": 10.0, "text": "Leave a seed. Within eight seconds, press again: like it or not, you return to it, and mend 60."},
		"e": {"name": "Grasping Roots", "cd": 11.0, "text": "Roots burst from the ground and hold foes in place."},
		"q": {"name": "Return of Spring", "text": "Friends who fell nearby in the last ten seconds rise again. The living mend 120."},
	},
	"ah_puch": {
		"name": "Ah Puch", "kind": "God", "role": "Support", "title": "Lord of Xibalba", "pantheon": "Maya", "model": "ah_puch", "top": 12.0, "eye": 9.9,
		"color": Color(0.7, 0.88, 0.45), "hp": 225, "speed": 6.0, "h": 2.0, "r": 0.42, "head_r": 0.25,
		"range": 13.0, "faith": 1500,
		"fire": {"name": "Rot", "rate": 0.5, "dmg": 20, "speed": 34.0, "rad": 0.25, "ammo": 14, "reload": 1.3, "text": "Curses that keep rotting for four seconds. All the life your rot takes mends friends near you."},
		"alt": {"name": "Owl Messenger", "cd": 4.5, "text": "Send an owl of Xibalba to the friend you aim at. It mends 100 over two seconds."},
		"shift": {"name": "Dance of Bones", "cd": 9.0, "text": "Whirl for just over a second: faster, and almost nothing can hurt you."},
		"e": {"name": "Harvest", "cd": 10.0, "text": "Burst the rot on every foe in sight. Each burst hurts one foe and mends all friends near you."},
		"q": {"name": "House of Xibalba", "text": "Open the underworld under your aim: foes inside wither and cannot be healed, friends are restored."},
	},
}

const MELEE := {"hades": "Bident sweep", "poseidon": "Trident sweep", "achilles": "Shield bash", "polyphemus": "Left fist", "zeus": "Left hook", "hyacinthus": "Discus slap", "hun_batz": "Tail whirl",
	"atalanta": "Bow swipe", "medusa": "Snake bite", "camazotz": "Wing buffet", "persephone": "Branch sweep", "ah_puch": "Bell staff", "pythia": "Staff sweep", "siren": "Lyre swing"}
const SLOTS := ["alt", "shift", "e"]

static func get_data(id: String) -> Dictionary:
	return DATA[id]
