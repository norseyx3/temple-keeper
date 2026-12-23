class_name Heroes
## Every champion's numbers and words. Change values here to rebalance the game.
##   kind    what it does: swing, shot, lob, zone, nova, leap, dash, blink, friend, self (see kits.gd)
##   cast    seconds before it goes off    cd  cooldown    cost  energy spent    range, rad  metres
##   dmg, heal   health    fx  done to foes: [status, seconds, strength]    gift  given to friends    own  given to yourself
##   move    how fast you walk while casting (1 = full speed)    use  when the bots reach for it
const ORDER := ["raijin", "xochipilli", "wukong", "hyacinthus", "thoth", "persephone", "ah_puch", "tuer_shen"]
const ROLES := ["Melee", "Ranged", "Support"]
const DATA := {
	"raijin": {
		"name": "Raijin", "title": "Drummer of Thunder", "from": "Japan", "role": "Melee", "model": "raijin", "top": 13.0, "eye": 10.9, "h": 2.25, "color": Color(0.45, 0.8, 1.0),
		"hp": 335, "speed": 5.2, "wide": 0.55, "near": 1.9, "hard": 1, "about": "Beats thunder out of eight drums. Jumps in, stays in, and does not let go.",
		"m1": {"name": "Drumbeat", "icon": "drum", "kind": "swing", "cast": 0.24, "rest": 0.2, "reach": 2.4, "cone": 90.0, "dmg": 12.0, "gain": 5.0, "third": {"dmg": 19.0, "reach": 2.9, "cone": 130.0, "third": true}, "snd": "beat", "anim": "attack", "text": "Strike in front of you. Every third beat is wider and hits harder."},
		"m2": {"name": "Thrown Thunder", "icon": "bolt", "kind": "shot", "cast": 0.4, "cd": 7.0, "range": 9.0, "speed": 18.0, "rad": 0.35, "dmg": 16.0, "fx": [["slow", 2.0, 0.35]], "look": "bolt", "snd": "zap", "anim": "cast", "use": "hit", "text": "Throw a bolt that hurts and slows the first foe it hits."},
		"space": {"name": "Ride the Storm", "icon": "leap", "kind": "leap", "cd": 10.0, "range": 7.0, "time": 0.42, "land": {"kind": "nova", "rad": 1.9, "dmg": 10.0, "snd": "thunder"}, "snd": "jump", "use": "engage", "text": "Leap to your cursor and land with a crack that hurts foes close by."},
		"q": {"name": "Charged Skin", "icon": "shield", "kind": "self", "cd": 12.0, "gift": [["shield", 3.0, 32.0], ["haste", 1.5, 0.25]], "snd": "ward", "use": "guard", "text": "A shield of static for three seconds, and a burst of speed."},
		"e": {"name": "Downbeat", "icon": "fist", "kind": "dash", "cast": 0.12, "cd": 11.0, "range": 3.6, "speed": 18.0, "dmg": 9.0, "stop": true, "fx": [["stun", 0.85]], "snd": "beat_big", "anim": "melee", "use": "close", "text": "Lunge at a foe and stun them."},
		"r": {"name": "Rolling Thunder", "icon": "waves", "kind": "nova", "cast": 0.15, "cost": 25.0, "cd": 13.0, "rad": 2.9, "dmg": 6.0, "stream": [5, 0.34], "quiet": true, "snd": "beat", "anim": "cast", "use": "near", "text": "Drum five waves of thunder around you while you move freely."},
		"ex1": {"name": "The Great Drum", "icon": "drum_big", "of": "m2", "kind": "shot", "cast": 0.5, "cd": 9.0, "cost": 25.0, "range": 10.0, "speed": 13.0, "rad": 0.85, "dmg": 18.0, "pierce": true, "fx": [["stun", 0.8]], "look": "drum", "snd": "beat_big", "anim": "cast", "use": "hit", "text": "Send a great drum rolling. It passes through foes and stuns each one."},
		"ex2": {"name": "Eye of the Storm", "icon": "eye", "of": "space", "kind": "leap", "cd": 12.0, "cost": 25.0, "range": 7.0, "time": 0.42, "land": {"kind": "nova", "rad": 3.2, "dmg": 12.0, "pull": 3.0, "fx": [["slow", 1.5, 0.4]], "snd": "thunder"}, "snd": "jump", "use": "engage", "text": "Leap, and drag every foe near your landing toward you."},
		"f": {"name": "Eight Drums", "icon": "storm", "kind": "lob", "cost": 100.0, "range": 9.0, "rad": 1.7, "delay": 0.45, "dmg": 11.0, "stream": [10, 0.42], "gain": 0.0, "own": [["fury", 4.5], ["steady", 4.5]], "boom": "strike", "snd": "thunder", "anim": "cast", "use": "hit", "text": "For four seconds nothing stops you, you hit harder, and lightning strikes wherever you point."},
		"boons": [["Fourth Drum", "Drumbeat reaches further.", ["m1.reach+0.5"]], ["Static", "Thrown Thunder also stuns for a moment.", ["m2.fx:stun,0.4"]], ["Tailwind", "Ride the Storm comes back sooner.", ["space.cd-3"]], ["Thick Hide", "Charged Skin holds 18 more.", ["q.gift:shield,3,18"]], ["Tempo", "Rolling Thunder beats two more times.", ["r.stream=[7,0.34]"]]]},
	"xochipilli": {
		"name": "Xochipilli", "title": "Prince of Flowers", "from": "Mexica", "role": "Melee", "model": "xochipilli", "top": 13.0, "eye": 9.6, "h": 2.05, "color": Color(1.0, 0.5, 0.55),
		"hp": 305, "speed": 5.5, "wide": 0.45, "near": 1.8, "hard": 2, "about": "God of flowers, song, dance and pleasure. Slips through a fight, and turns blows into invitations.",
		"m1": {"name": "Heart Staff", "icon": "heart", "kind": "swing", "cast": 0.2, "rest": 0.2, "reach": 2.3, "cone": 110.0, "dmg": 11.0, "gain": 4.0, "third": {"dmg": 14.0, "drain": 5.0, "third": true}, "snd": "swing", "anim": "attack", "text": "A quick sweep. Every third one mends you for 5."},
		"m2": {"name": "Petal Fan", "icon": "fan", "kind": "shot", "cast": 0.25, "cd": 6.0, "range": 7.5, "speed": 18.0, "rad": 0.28, "count": 3, "spread": 11.0, "dmg": 8.0, "fx": [["slow", 1.5, 0.25]], "look": "petal", "snd": "thorn", "anim": "cast", "use": "hit", "text": "Three petals in a fan. Each hurts and slows."},
		"space": {"name": "Pirouette", "icon": "spin", "kind": "dash", "cd": 9.0, "range": 5.5, "speed": 17.0, "safe": true, "dmg": 8.0, "snd": "wind", "use": "engage", "text": "Whirl through foes toward your cursor. Nothing touches you on the way."},
		"q": {"name": "Encore", "icon": "mask", "kind": "self", "cd": 11.0, "own": [["counter", 1.1]], "riposte": {"fx": [["charm", 1.3]], "own": [["haste", 2.0, 0.3], ["regen", 2.0, 7.0]]}, "snd": "chime", "use": "counter", "text": "For a moment, whoever strikes you is charmed instead, and you mend."},
		"e": {"name": "Heady Bloom", "icon": "bloom", "kind": "lob", "cast": 0.3, "cd": 12.0, "range": 7.5, "rad": 1.8, "delay": 0.5, "dmg": 9.0, "fx": [["fear", 0.9]], "boom": "petals", "snd": "bloom", "anim": "cast", "use": "hit", "text": "A bloom bursts at your cursor. Its scent sends foes stumbling away."},
		"r": {"name": "Song of the Feast", "icon": "note", "kind": "nova", "cast": 0.2, "cost": 25.0, "cd": 14.0, "rad": 5.5, "heal": 8.0, "gift": [["haste", 3.0, 0.25], ["regen", 3.0, 5.0]], "snd": "song", "anim": "cast", "use": "mend_all", "text": "Sing. You and friends nearby mend and move faster."},
		"ex1": {"name": "Butterflies", "icon": "butterfly", "of": "m2", "kind": "shot", "cast": 0.3, "cd": 9.0, "cost": 25.0, "range": 11.0, "speed": 9.0, "rad": 0.3, "count": 8, "spread": 45.0, "homing": 3.5, "dmg": 6.0, "look": "butterfly", "snd": "bloom", "anim": "cast", "use": "hit", "text": "Eight butterflies scatter, then seek out foes."},
		"ex2": {"name": "Grand Entrance", "icon": "leap", "of": "space", "kind": "leap", "cd": 12.0, "cost": 25.0, "range": 8.0, "time": 0.4, "land": {"kind": "nova", "rad": 2.3, "dmg": 8.0, "fx": [["charm", 0.9]], "snd": "bloom"}, "snd": "wind", "use": "engage", "text": "Leap in. Foes where you land are charmed."},
		"f": {"name": "The Flower War", "icon": "sun", "kind": "zone", "here": true, "cast": 0.2, "cost": 100.0, "range": 0.0, "rad": 4.2, "life": 5.0, "every": 0.5, "follow": true, "dmg": 6.0, "heal": 4.0, "fx": [["slow", 0.7, 0.35]], "gift": [["haste", 0.7, 0.2]], "gain": 0.0, "quiet": true, "look": "flowers", "snd": "ult", "anim": "cast", "use": "near", "text": "For five seconds a storm of petals follows you: it cuts and slows foes, and mends friends."},
		"boons": [["Long Stem", "Heart Staff reaches further.", ["m1.reach+0.5"]], ["Full Bouquet", "Petal Fan throws five petals.", ["m2.count=5"]], ["Light Feet", "Pirouette comes back sooner.", ["space.cd-2.5"]], ["Curtain Call", "Encore lasts longer and charms longer.", ["q.own:counter,0.5", "q.cd-2"]], ["Perfume", "Heady Bloom is wider.", ["e.rad+0.6"]]]},
	"wukong": {
		"name": "Sun Wukong", "title": "The Monkey King", "from": "China", "role": "Melee", "model": "wukong", "top": 13.0, "eye": 9.7, "h": 2.05, "color": Color(1.0, 0.78, 0.3),
		"hp": 330, "speed": 5.4, "near": 2.2, "hard": 2, "about": "Born from a stone, struck from the Book of the Dead by his own hand. His staff is as long as he says it is.",
		"m1": {"name": "Golden-Banded Staff", "icon": "staff", "kind": "swing", "cast": 0.22, "rest": 0.2, "reach": 2.6, "cone": 95.0, "dmg": 13.0, "gain": 5.0, "third": {"dmg": 21.0, "reach": 4.4, "cone": 24.0, "third": true}, "snd": "swing", "anim": "attack", "text": "Two sweeps, then a long thrust that reaches much further."},
		"m2": {"name": "Longer!", "icon": "long", "kind": "swing", "cast": 0.42, "cd": 7.0, "reach": 8.0, "cone": 8.0, "dmg": 18.0, "push": 2.0, "snd": "swing_big", "anim": "attack", "use": "line", "text": "The staff shoots out across the arena, through everyone in line, and knocks them back."},
		"space": {"name": "Cloud Somersault", "icon": "cloud", "kind": "leap", "cd": 10.0, "range": 7.5, "time": 0.45, "land": {"kind": "nova", "rad": 1.7, "dmg": 9.0, "snd": "land"}, "snd": "jump", "use": "engage", "text": "Leap to your cursor on a cloud and hurt foes where you land."},
		"q": {"name": "Born of Stone", "icon": "stone", "kind": "self", "cd": 12.0, "own": [["steady", 2.5]], "gift": [["shield", 2.5, 28.0]], "snd": "stone", "use": "guard", "text": "Turn hard as stone: shielded, and nothing can slow, stun or shove you."},
		"e": {"name": "Seventy-Two Changes", "icon": "mask", "kind": "self", "cd": 13.0, "own": [["hide", 1.8], ["haste", 1.8, 0.35], ["ambush", 4.0, 12.0]], "leave": {"kind": "zone", "here": true, "range": 0.0, "rad": 2.0, "delay": 1.3, "dmg": 12.0, "look": "decoy", "boom": "dust", "snd": "stone", "use": ""}, "snd": "blink", "use": "engage_self", "text": "Vanish, leaving a stone likeness that bursts. Your next strike hurts 12 more."},
		"r": {"name": "Whirling Staff", "icon": "spin", "kind": "nova", "cast": 0.1, "cost": 25.0, "cd": 13.0, "rad": 2.7, "dmg": 6.0, "stream": [5, 0.3], "own": [["aegis", 1.5]], "quiet": true, "snd": "swing", "anim": "melee", "use": "near", "text": "Spin the staff: foes around you are struck five times, and shots fly back at whoever sent them."},
		"ex1": {"name": "Pillar of the Sea", "icon": "pillar", "of": "m2", "kind": "lob", "cast": 0.35, "cd": 10.0, "cost": 25.0, "range": 8.0, "rad": 2.0, "delay": 0.6, "dmg": 20.0, "fx": [["stun", 0.9]], "boom": "pillar", "snd": "quake", "anim": "attack", "use": "hit", "text": "The staff grows as thick as a temple column and comes down on your cursor."},
		"ex2": {"name": "108,000 Li", "icon": "cloud", "of": "space", "kind": "leap", "cd": 12.0, "cost": 25.0, "range": 12.0, "time": 0.55, "land": {"kind": "nova", "rad": 2.4, "dmg": 14.0, "fx": [["stun", 0.6]], "snd": "quake"}, "snd": "jump", "use": "engage", "text": "A somersault that crosses the arena. Foes where you land are stunned."},
		"f": {"name": "A Handful of Hairs", "icon": "monkeys", "kind": "shot", "cast": 0.25, "cost": 100.0, "range": 14.0, "speed": 10.5, "rad": 0.4, "spread": 40.0, "homing": 5.0, "dmg": 10.0, "stream": [12, 0.17], "gain": 0.0, "look": "monkey", "snd": "swing", "anim": "cast", "use": "hit", "text": "Pluck a handful of fur and blow: twelve little kings chase down your foes."},
		"boons": [["Eight Tons of Iron", "The staff's third strike hurts more.", ["m1.third={\"dmg\":27.0,\"reach\":4.4,\"cone\":24.0,\"third\":true}"]], ["Longer Still", "Longer! reaches further and comes back sooner.", ["m2.reach+2", "m2.cd-1.5"]], ["Cloud Shoes", "Cloud Somersault comes back sooner.", ["space.cd-3"]], ["Peaches of Immortality", "Born of Stone also mends you.", ["q.gift:regen,2.5,6"]], ["Fiery Eyes", "Your next strike out of hiding hurts even more.", ["e.own:ambush,4,22"]]]},
	"hyacinthus": {
		"name": "Hyacinthus", "title": "Prince of Sparta", "from": "Greece", "role": "Ranged", "model": "hyacinthus", "top": 12.0, "eye": 9.6, "h": 2.0, "color": Color(0.68, 0.6, 1.0),
		"hp": 290, "speed": 5.1, "near": 7.5, "hard": 2, "about": "Loved by Apollo and by the West Wind. His discus is deadliest after it has met a wall.",
		"m1": {"name": "Discus", "icon": "discus", "kind": "shot", "cast": 0.38, "rest": 0.16, "range": 11.0, "speed": 18.0, "rad": 0.3, "dmg": 15.0, "bounce": 1, "gain": 5.0, "look": "discus", "snd": "discus", "anim": "attack", "text": "A bronze discus. It bounces off one wall, and then hits 40% harder."},
		"m2": {"name": "Apollo's Throw", "icon": "hyacinthus_alt", "kind": "shot", "cast": 0.5, "cd": 7.5, "range": 9.5, "speed": 17.0, "rad": 0.45, "dmg": 13.0, "pierce": true, "back_again": true, "look": "sun", "snd": "discus", "anim": "attack", "use": "hit", "text": "A blazing discus that cuts through every foe, then comes back through them."},
		"space": {"name": "West Wind", "icon": "hyacinthus_shift", "kind": "dash", "cd": 10.0, "range": 6.0, "speed": 19.0, "safe": true, "snd": "wind", "use": "escape", "text": "Zephyrus carries you the way you are moving. Nothing touches you on the way."},
		"q": {"name": "Jealous Gust", "icon": "gust", "kind": "swing", "cast": 0.12, "cd": 11.0, "reach": 3.8, "cone": 110.0, "dmg": 5.0, "push": 4.5, "fx": [["slow", 1.0, 0.3]], "snd": "wind", "anim": "cast", "use": "peel", "text": "Blow foes in front of you away."},
		"e": {"name": "Buried Bulb", "icon": "hyacinthus_e", "kind": "zone", "cast": 0.2, "cd": 10.0, "range": 7.5, "rad": 1.0, "delay": 0.6, "life": 9.0, "trap": true, "dmg": 13.0, "fx": [["root", 1.3]], "look": "bulb", "anim": "cast", "use": "hit", "text": "Plant a bulb. It bursts under the first foe to step on it: hurt, and rooted."},
		"r": {"name": "Bed of Hyacinths", "icon": "bloom", "kind": "zone", "cast": 0.25, "cost": 25.0, "cd": 13.0, "range": 7.0, "rad": 2.4, "life": 4.0, "every": 0.5, "heal": 4.0, "fx": [["slow", 0.7, 0.35]], "gain": 0.0, "quiet": true, "look": "flowers", "snd": "bloom", "anim": "cast", "use": "mend_all", "text": "Flowers rise at your cursor: friends mend among them, foes are slowed."},
		"ex1": {"name": "Sunlit Discus", "icon": "sun", "of": "m1", "kind": "shot", "cast": 0.45, "cd": 7.0, "cost": 25.0, "range": 16.0, "speed": 20.0, "rad": 0.4, "dmg": 22.0, "bounce": 3, "splash": 1.8, "fx": [["burn", 2.0, 4.0]], "look": "sun", "snd": "discus", "anim": "attack", "use": "hit", "text": "A discus of sunlight that bounces three times and bursts into flame."},
		"ex2": {"name": "Tailwind", "icon": "gust", "of": "space", "kind": "dash", "cd": 11.0, "cost": 25.0, "range": 7.0, "speed": 20.0, "safe": true, "own": [["haste", 2.5, 0.3]], "gust": [["haste", 2.5, 0.3]], "snd": "wind", "use": "escape", "text": "A longer flight. You and friends close by run faster after it."},
		"f": {"name": "Solar Noon", "icon": "hyacinthus_alt", "kind": "lob", "cast": 0.35, "cost": 100.0, "range": 11.0, "rad": 3.6, "delay": 1.0, "dmg": 46.0, "fx": [["burn", 3.0, 5.0]], "boom": "sunfall", "snd": "ult", "anim": "attack", "use": "hit", "text": "Apollo drops the sun on your cursor after a moment."},
		"on_fall": {"kind": "zone", "here": true, "range": 0.0, "rad": 2.4, "life": 6.0, "every": 0.5, "heal": 4.0, "gain": 0.0, "quiet": true, "look": "flowers"}, "passive": "Where he falls, hyacinths bloom and mend his friends.",
		"boons": [["Angles", "Discus bounces twice.", ["m1.bounce+1"]], ["Heavy Bronze", "Discus hurts more.", ["m1.dmg+3"]], ["Beloved of Zephyrus", "West Wind comes back sooner.", ["space.cd-3"]], ["Deep Roots", "Buried Bulb holds longer.", ["e.fx:root,1.9"]], ["Noon Heat", "Apollo's Throw burns.", ["m2.fx:burn,2,4"]]]},
	"thoth": {
		"name": "Thoth", "title": "Scribe of the Moon", "from": "Egypt", "role": "Ranged", "model": "thoth", "top": 12.0, "eye": 10.6, "h": 2.15, "color": Color(0.45, 0.72, 1.0),
		"hp": 275, "speed": 5.0, "near": 7.5, "hard": 3, "about": "He invented writing, and won five extra days from the moon at dice. What he writes on the ground comes true.",
		"m1": {"name": "Ink Bolt", "icon": "quill", "kind": "shot", "cast": 0.36, "rest": 0.16, "range": 10.5, "speed": 19.0, "rad": 0.28, "dmg": 14.0, "gain": 5.0, "look": "ink", "snd": "chisel", "anim": "cast", "text": "A dart of ink from the reed pen."},
		"m2": {"name": "Hieroglyph", "icon": "glyph", "kind": "lob", "cast": 0.3, "cd": 7.0, "range": 9.5, "rad": 1.6, "delay": 0.65, "dmg": 24.0, "boom": "glyph", "snd": "gaze", "anim": "cast", "use": "hit", "text": "Write a sign on the ground. A moment later it goes off."},
		"space": {"name": "Turn the Page", "icon": "page", "kind": "blink", "cd": 11.0, "range": 6.0, "snd": "blink", "use": "escape", "text": "Be somewhere else: blink to your cursor."},
		"q": {"name": "Moon Disc", "icon": "moon", "kind": "self", "cd": 12.0, "own": [["aegis", 1.5]], "gift": [["shield", 1.5, 15.0]], "snd": "ward", "use": "guard", "text": "For a moment, shots that hit you fly back at whoever sent them."},
		"e": {"name": "Binding Word", "icon": "chain", "kind": "shot", "cast": 0.42, "cd": 11.0, "range": 9.5, "speed": 16.0, "rad": 0.4, "dmg": 8.0, "fx": [["root", 0.9], ["silence", 1.6]], "look": "glyph", "snd": "gaze", "anim": "cast", "use": "hit", "text": "A word that holds the first foe it meets and takes away their abilities."},
		"r": {"name": "Spilled Ink", "icon": "hun_batz_e", "kind": "zone", "cast": 0.25, "cost": 25.0, "cd": 13.0, "range": 9.0, "rad": 2.5, "life": 4.0, "every": 0.5, "dmg": 4.0, "fx": [["slow", 0.7, 0.35], ["ink", 0.7]], "gain": 1.0, "quiet": true, "look": "ink", "snd": "splash", "anim": "cast", "use": "hit", "text": "A pool of ink. Foes in it are slowed and take 25% more damage from everyone."},
		"ex1": {"name": "A Full Sentence", "icon": "glyphs", "of": "m2", "kind": "lob", "cast": 0.3, "cd": 9.0, "cost": 25.0, "range": 9.5, "rad": 1.5, "delay": 0.55, "dmg": 13.0, "stream": [4, 0.25], "boom": "glyph", "snd": "gaze", "anim": "cast", "use": "hit", "text": "Write four signs, one after another, following your cursor."},
		"ex2": {"name": "Five Stolen Days", "icon": "days", "of": "space", "kind": "blink", "cd": 16.0, "cost": 25.0, "range": 6.0, "rewind": 5.0, "land": {"kind": "self", "heal": 14.0}, "snd": "blink", "use": "escape", "text": "Blink and mend. All your other cooldowns lose five seconds."},
		"f": {"name": "It Is Written", "icon": "book", "kind": "lob", "cast": 0.4, "cost": 100.0, "range": 11.0, "rad": 3.8, "delay": 1.1, "dmg": 36.0, "fx": [["stun", 1.4]], "boom": "written", "snd": "ult", "anim": "cast", "use": "hit", "text": "A great seal. Whoever stands in it when it closes is hurt and stunned."},
		"boons": [["Bold Hand", "Hieroglyph is larger.", ["m2.rad+0.4"]], ["Quick Scribe", "Ink Bolt is written faster.", ["m1.cast-0.06"]], ["Loose Leaf", "Turn the Page comes back sooner.", ["space.cd-3"]], ["Full Moon", "Moon Disc lasts longer.", ["q.own:aegis,2.2", "q.gift:shield,2.2,10"]], ["Permanent Ink", "Ink Bolt slows.", ["m1.fx:slow,1,0.2"]]]},
	"persephone": {
		"name": "Persephone", "title": "Queen of Two Worlds", "from": "Greece", "role": "Support", "model": "persephone", "top": 11.7, "eye": 9.5, "h": 2.05, "color": Color(1.0, 0.62, 0.78),
		"hp": 285, "speed": 5.0, "near": 7.0, "hard": 1, "about": "Spring in one hand, the underworld in the other. Keeps friends standing and foes rooted.",
		"m1": {"name": "Thorns", "icon": "thorn", "kind": "shot", "cast": 0.3, "rest": 0.16, "range": 10.0, "speed": 19.0, "rad": 0.28, "dmg": 11.0, "gain": 5.0, "look": "thorn", "snd": "thorn", "anim": "attack", "text": "A sharp thorn."},
		"m2": {"name": "In Bloom", "icon": "persephone_alt", "kind": "friend", "cast": 0.32, "cd": 2.0, "range": 10.0, "heal": 17.0, "gain": 5.0, "snd": "bloom", "anim": "cast", "use": "mend", "text": "Mend the friend nearest your cursor, or yourself."},
		"space": {"name": "Pomegranate Seed", "icon": "persephone_shift", "kind": "seed", "cd": 12.0, "range": 5.5, "life": 4.0, "heal": 14.0, "snd": "blink", "use": "escape", "text": "Slip away and leave a seed behind. Press again within four seconds to return to it and mend."},
		"q": {"name": "Veil of Petals", "icon": "shield", "kind": "friend", "cd": 10.0, "range": 10.0, "cleanse": true, "gift": [["shield", 3.0, 28.0]], "snd": "ward", "anim": "cast", "use": "guard_friend", "text": "Shield a friend, or yourself, and shake off whatever ails them."},
		"e": {"name": "Grasping Roots", "icon": "persephone_e", "kind": "lob", "cast": 0.3, "cd": 10.0, "range": 9.0, "rad": 1.7, "delay": 0.6, "dmg": 9.0, "fx": [["root", 1.4]], "boom": "roots", "snd": "roots", "anim": "cast", "use": "hit", "text": "Roots burst from the ground at your cursor and hold foes in place."},
		"r": {"name": "Ring of Flowers", "icon": "bloom", "kind": "zone", "cast": 0.2, "cost": 25.0, "cd": 14.0, "range": 8.0, "rad": 2.6, "life": 4.0, "every": 0.5, "heal": 5.0, "gain": 0.0, "quiet": true, "look": "flowers", "snd": "spring", "anim": "cast", "use": "mend_all", "text": "A ring of flowers that mends every friend inside."},
		"ex1": {"name": "Full Bloom", "icon": "heart", "of": "m2", "kind": "friend", "cast": 0.3, "cd": 8.0, "cost": 25.0, "range": 10.0, "heal": 30.0, "full": true, "gift": [["haste", 2.0, 0.3]], "gain": 0.0, "snd": "spring", "anim": "cast", "use": "mend", "text": "A great mending that reaches even old wounds, and a burst of speed."},
		"ex2": {"name": "Winter's Grip", "icon": "frost", "of": "e", "kind": "lob", "cast": 0.35, "cd": 12.0, "cost": 25.0, "range": 9.0, "rad": 2.0, "delay": 0.65, "dmg": 12.0, "fx": [["stun", 1.3]], "boom": "frost", "snd": "stone", "anim": "cast", "use": "hit", "text": "The half of the year she is away: foes at your cursor freeze solid."},
		"f": {"name": "Return of Spring", "icon": "sun", "kind": "nova", "cast": 0.35, "cost": 100.0, "rad": 7.0, "heal": 55.0, "full": true, "dmg": 18.0, "fx": [["root", 1.6]], "gift": [["shield", 3.0, 20.0]], "gain": 0.0, "snd": "ult", "anim": "cast", "use": "mend_all", "text": "Spring comes all at once: friends mend, even old wounds, and foes are rooted where they stand."},
		"boons": [["Green Fingers", "In Bloom mends more.", ["m2.heal+4"]], ["Long Thorns", "Thorns hurt more.", ["m1.dmg+3"]], ["Six Seeds", "Pomegranate Seed comes back sooner and mends more.", ["space.cd-2", "space.heal+8"]], ["Thick Veil", "Veil of Petals holds more.", ["q.gift:shield,3,12"]], ["Spreading Roots", "Grasping Roots are wider.", ["e.rad+0.5"]]]},
	"ah_puch": {
		"name": "Ah Puch", "title": "Lord of Xibalba", "from": "Maya", "role": "Support", "model": "ah_puch", "top": 13.6, "eye": 10.0, "h": 2.2, "color": Color(0.72, 0.9, 0.45),
		"hp": 290, "speed": 5.0, "near": 6.5, "hard": 2, "about": "Rot is only life changing hands. What he takes from foes, his friends receive.",
		"m1": {"name": "Rot", "icon": "ah_puch_shift", "kind": "shot", "cast": 0.34, "rest": 0.16, "range": 9.5, "speed": 17.0, "rad": 0.32, "dmg": 8.0, "fx": [["rot", 3.0, 3.0]], "gain": 5.0, "look": "rot", "snd": "rot", "anim": "attack", "text": "A curse that keeps rotting for three seconds. Half of what the rot takes mends friends near you."},
		"m2": {"name": "Owl Messenger", "icon": "ah_puch_alt", "kind": "friend", "cast": 0.3, "cd": 2.6, "range": 11.0, "speed": 16.0, "heal": 13.0, "gift": [["regen", 2.0, 4.0]], "gain": 5.0, "look": "owl", "snd": "owl", "anim": "cast", "use": "mend", "text": "Send an owl to the friend nearest your cursor. It mends at once, and a little longer."},
		"space": {"name": "Dance of Bones", "icon": "spin", "kind": "self", "cd": 13.0, "own": [["ghost", 1.1], ["haste", 1.4, 0.45]], "snd": "bells", "use": "escape", "text": "For a second you are only bones and bells: faster, and nothing can touch you."},
		"q": {"name": "Bell Toll", "icon": "bell", "kind": "nova", "cast": 0.15, "cd": 11.0, "rad": 3.3, "dmg": 6.0, "push": 3.2, "fx": [["silence", 1.0]], "snd": "bells", "anim": "melee", "use": "peel", "text": "The bells on your staff shove foes back and silence them."},
		"e": {"name": "Harvest", "icon": "ah_puch_e", "kind": "harvest", "cast": 0.25, "cd": 8.0, "range": 11.0, "dmg": 15.0, "each": 8.0, "snd": "soul", "anim": "cast", "use": "harvest", "text": "Burst the rot on every foe that carries it. Each burst mends you and your friends."},
		"r": {"name": "Grave Pit", "icon": "pit", "kind": "zone", "cast": 0.25, "cost": 25.0, "cd": 13.0, "range": 8.5, "rad": 2.4, "life": 3.5, "every": 0.5, "dmg": 4.0, "fx": [["slow", 0.7, 0.45], ["wither", 0.7]], "gain": 1.0, "quiet": true, "look": "vapour", "snd": "roots", "anim": "cast", "use": "hit", "text": "The ground opens. Foes inside crawl, and cannot be mended."},
		"ex1": {"name": "Parliament of Owls", "icon": "owls", "of": "m2", "kind": "friend", "cast": 0.3, "cd": 9.0, "cost": 25.0, "range": 11.0, "speed": 16.0, "heal": 20.0, "everyone": true, "gift": [["regen", 2.0, 5.0]], "gain": 0.0, "look": "owl", "snd": "owl", "anim": "cast", "use": "mend_all", "text": "An owl for every friend in reach."},
		"ex2": {"name": "Death Knell", "icon": "skull", "of": "q", "kind": "nova", "cast": 0.3, "cd": 13.0, "cost": 25.0, "rad": 4.0, "dmg": 10.0, "fx": [["fear", 1.2]], "snd": "bells", "anim": "melee", "use": "peel", "text": "A knell that makes every foe nearby run from you."},
		"f": {"name": "House of Xibalba", "icon": "gate", "kind": "zone", "cast": 0.35, "cost": 100.0, "range": 8.0, "rad": 4.4, "delay": 0.4, "life": 5.0, "every": 0.5, "dmg": 6.0, "heal": 6.0, "fx": [["slow", 0.7, 0.3], ["wither", 0.7]], "gain": 0.0, "quiet": true, "look": "xibalba", "snd": "ult", "anim": "cast", "use": "hit", "text": "Open the underworld: foes inside wither and cannot be mended, friends are restored."},
		"boons": [["Spreading Rot", "Rot lasts longer.", ["m1.fx:rot,4.5,3"]], ["Night Flight", "Owl Messenger mends more.", ["m2.heal+4"]], ["Loud Bells", "Bell Toll reaches further.", ["q.rad+0.8"]], ["Rich Harvest", "Harvest comes back sooner.", ["e.cd-2"]], ["Danse Macabre", "Dance of Bones lasts longer.", ["space.own:ghost,1.6", "space.own:haste,1.9,0.45"]]]},
	"tuer_shen": {
		"name": "Tu'er Shen", "title": "The Rabbit God", "from": "China", "role": "Support", "model": "tuer_shen", "top": 13.0, "eye": 9.6, "h": 2.05, "color": Color(1.0, 0.42, 0.45),
		"hp": 300, "speed": 5.2, "near": 5.5, "hard": 2, "about": "Once Hu Tianbao, now the god who looks after love between men. Ties hearts together, and enemies to each other.",
		"m1": {"name": "Needle and Thread", "icon": "needle", "kind": "shot", "cast": 0.3, "rest": 0.16, "range": 8.5, "speed": 18.0, "rad": 0.3, "dmg": 11.0, "heal": 5.0, "gain": 5.0, "look": "needle", "snd": "chisel", "anim": "attack", "text": "A needle trailing red thread. It passes through friends, mending them, and stops in the first foe."},
		"m2": {"name": "Mooncake", "icon": "cake", "kind": "friend", "cast": 0.3, "cd": 2.4, "range": 10.0, "speed": 17.0, "heal": 16.0, "gift": [["haste", 1.0, 0.15]], "gain": 5.0, "look": "cake", "snd": "pluck", "anim": "cast", "use": "mend", "text": "Toss a mooncake to the friend nearest your cursor. It mends, and puts a spring in their step."},
		"space": {"name": "Moon Hop", "icon": "leap", "kind": "leap", "cd": 9.5, "range": 6.0, "time": 0.4, "land": {"kind": "nova", "rad": 1.6, "dmg": 6.0, "fx": [["slow", 1.0, 0.3]], "snd": "land"}, "snd": "jump", "use": "escape", "text": "A great hop to your cursor. Foes where you land are slowed."},
		"q": {"name": "Two Hearts", "icon": "hearts", "kind": "friend", "cd": 11.0, "range": 10.0, "both": true, "gift": [["shield", 3.0, 20.0], ["regen", 3.0, 3.0]], "snd": "chime", "anim": "cast", "use": "guard_friend", "text": "Bind yourself to a friend: both of you are shielded and mend."},
		"e": {"name": "Red Thread", "icon": "thread", "kind": "shot", "cast": 0.36, "cd": 11.0, "range": 9.0, "speed": 18.0, "rad": 0.35, "dmg": 8.0, "pull": 6.0, "fx": [["slow", 1.5, 0.4]], "look": "thread", "snd": "vine", "anim": "cast", "use": "hit", "text": "Catch the first foe and reel them in."},
		"r": {"name": "Pound the Elixir", "icon": "mortar", "kind": "zone", "here": true, "cast": 0.2, "cost": 25.0, "cd": 14.0, "range": 0.0, "rad": 3.0, "life": 4.0, "every": 0.5, "dmg": 3.0, "heal": 4.0, "gain": 0.0, "quiet": true, "look": "moon", "snd": "beat_big", "anim": "attack", "use": "mend_all", "text": "Pound moonlight into the ground around you. It mends friends and hurts foes."},
		"ex1": {"name": "Thousand Li Thread", "icon": "chain", "of": "e", "kind": "shot", "cast": 0.4, "cd": 11.0, "cost": 25.0, "range": 11.0, "speed": 19.0, "rad": 0.5, "dmg": 12.0, "pierce": true, "fx": [["root", 1.3]], "look": "thread", "snd": "vine", "anim": "cast", "use": "hit", "text": "A long thread that passes through every foe in line and ties them where they stand."},
		"ex2": {"name": "Meet Me Halfway", "icon": "hearts", "of": "space", "kind": "fetch", "cd": 13.0, "cost": 25.0, "range": 12.0, "heal": 16.0, "gift": [["shield", 2.0, 18.0]], "snd": "blink", "anim": "cast", "use": "rescue", "text": "Pull a friend out of trouble to your side, mended and shielded."},
		"f": {"name": "Fated", "icon": "heart", "kind": "nova", "cast": 0.4, "cost": 100.0, "rad": 6.5, "dmg": 16.0, "heal": 30.0, "full": true, "fx": [["charm", 1.8]], "gift": [["haste", 3.0, 0.3]], "gain": 0.0, "snd": "ult", "anim": "cast", "use": "near", "text": "Every heart nearby is yours: foes walk to you, helpless, and friends mend."},
		"boons": [["Sharp Needle", "Needle and Thread hurts more.", ["m1.dmg+3"]], ["Lotus Filling", "Mooncake mends more.", ["m2.heal+4"]], ["Strong Legs", "Moon Hop comes back sooner.", ["space.cd-3"]], ["Double Knot", "Red Thread also roots for a moment.", ["e.fx:root,0.7"]], ["Joined Hands", "Two Hearts shields more.", ["q.gift:shield,3,10"]]]},
}
## Boons anyone may be offered.
const COMMON := [
	["Ambrosia", "25 more health.", ["hp+25"]], ["Winged Sandals", "Move 6% faster.", ["speed*1.06"]], ["Sharpened", "Do 6% more damage.", ["dmg*1.06"]], ["Kind Hands", "Mend 12% more.", ["heal*1.12"]],
	["Lifeblood", "Your attacks mend you for 7% of the damage.", ["drain+0.07"]], ["Zeal", "Main attack gives 2 more energy.", ["m1.gain+2"]], ["Head Start", "Begin with 30 energy now.", ["energy+30"]]]

static func get_data(id: String) -> Dictionary: return DATA[id]

static func offer(b: Body, rng: RandomNumberGenerator) -> Array:   # three to choose from: two of their own, one for anyone
	var mine: Array = b.d.boons.filter(func(x): return not x[0] in b.boons)
	var any: Array = COMMON.filter(func(x): return not x[0] in b.boons and (x[0] != "Kind Hands" or b.d.role == "Support"))
	var out := []
	for l in [mine, mine, any]:
		if l.is_empty(): l = any
		if l.is_empty(): continue
		var x: Array = l[rng.randi() % l.size()]; l.erase(x); out.append({"name": x[0], "text": x[1], "do": x[2]})
	return out

## "m2.cd-2", "m1.dmg*1.1", "q.count=5", "m1.fx:slow,1,0.2" (adds a status), "hp+25"
static func apply(b: Body, x: Dictionary) -> void:
	for rule: String in x.do:
		var re := RegEx.create_from_string("^([a-z0-9_]+)(?:\\.([a-z_]+))?([-+*=:])(.+)$").search(rule)
		var slot := re.get_string(1); var key := re.get_string(2); var op := re.get_string(3); var val := re.get_string(4)
		if key == "":
			var v := float(val)
			match slot:
				"hp": b.max_hp += v
				"speed": b.speed_mul *= v
				"dmg": b.dmg_mul *= v
				"heal": b.heal_mul *= v
				"drain": b.drain += v
				"energy": b.energy = minf(100.0, b.energy + v)
			continue
		var a: Dictionary = b.abil[slot]
		if op == ":":
			var p := val.split(","); var l: Array = a.get(key, []).duplicate(true); var new := [p[0], float(p[1])]
			if p.size() > 2: new.append(float(p[2]))
			var found := false
			for i in l.size(): if l[i][0] == p[0]:
				if p[0] == "shield": l[i][2] += new[2]
				elif p[0] == "counter": l[i][1] += new[1]
				else: l[i] = new
				found = true
			if not found: l.append(new)
			a[key] = l; continue
		if op == "=": a[key] = str_to_var(val)
		else:
			var v := float(val); var old: float = a.get(key, 0.0)
			a[key] = old + v if op == "+" else (old - v if op == "-" else old * v)

const FX_WORDS := {"stun": "stun", "root": "root", "slow": "slow", "silence": "silence", "charm": "charm", "fear": "fear", "ink": "ink", "wither": "no mending", "burn": "burn", "rot": "rot", "shield": "shield", "haste": "speed", "regen": "mending", "ghost": "untouchable", "counter": "counter", "aegis": "throws shots back", "fury": "fury", "steady": "unstoppable", "hide": "hidden", "ambush": "next strike harder", "lure": "lure", "sleep": "sleep"}
static func facts(a: Dictionary) -> String:   # the small print under an ability, always from the real numbers
	var l := []
	var src: Dictionary = a.get("land", {})
	var dmg: float = a.get("dmg", src.get("dmg", 0.0)); var mend: float = a.get("heal", src.get("heal", 0.0))
	var n: int = a.stream[0] if a.has("stream") else (int(roundf(a.life / a.get("every", 0.5))) if a.has("life") and a.has("every") else 1)
	var x := (" x%d" % n) if n > 1 else ""
	if dmg: l.append("%d damage%s" % [roundi(dmg), x])
	if mend and a.kind != "swing": l.append("mends %d%s" % [roundi(mend), x])
	for k in ["fx", "gift", "own"]:
		for s in a.get(k, src.get(k, [])): l.append(("%s %d" % [FX_WORDS[s[0]], roundi(s[2])] if s[0] == "shield" else ("%s %.1f s" % [FX_WORDS[s[0]], s[1]]).replace(".0 s", " s")))
	if a.get("cd", 0.0): l.append(("%.1f s cooldown" % a.cd).replace(".0 s", " s"))
	if a.get("cost", 0.0): l.append("%d energy" % roundi(a.cost))
	return "  ·  ".join(l)
