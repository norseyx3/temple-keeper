class_name Story
## Every word people say, what the keepsakes do, and what the poets wrote.
## In talk lines, "Name: words" sets who is speaking. A line starting with "!" runs an effect.

const NAMES := {
	"hyacinth": "Hyacinth", "tiresias": "Tiresias", "caeneus": "Caeneus", "tuershen": "Tu'er Shen",
	"xochipilli": "Xochipilli", "sappho": "Sappho", "anactoria": "Anactoria", "atthis": "Atthis",
	"orpheus": "Orpheus", "thamyris": "Thamyris", "callisto": "Callisto", "gilgamesh": "Gilgamesh", "enkidu": "Enkidu", "kalais": "Kalais", "inspector": "The Inspector",
	"apollo": "Apollo", "narcissus": "Narcissus", "karpos": "Karpos", "kalamos": "Kalamos",
	"zephyrus": "Zephyrus", "achilles": "Achilles", "patroclus": "Patroclus", "iphis": "Iphis", "ianthe": "Ianthe",
	"hermaphroditus": "Hermaphroditus",
	"asushunamir": "Asushunamir", "macuil": "Macuilxochitl", "coyote": "Old Coyote",
}

const POWERS := {
	"dash": {"name": "Feather of Kalais", "how": "Press [dash] to dash, on the ground or once in the air.",
		"text": "The north wind's son left this for whoever needed to leave in a hurry."},
	"slam": {"name": "The Unbending", "how": "In the air, hold [down] and press [dash] to drop like a pine trunk. It breaks cracked floors.",
		"text": "They could not wound him, so they drove him into the ground. He taught the ground to be afraid of it."},
	"throw": {"name": "Apollo's Cast", "how": "Tap [focus] to throw the discus. It costs a third of your memory. Hold [focus] to heal instead.",
		"text": "The last throw was his. The next one is yours."},
	"double": {"name": "Rabbit's Leap", "how": "Press [jump] again in the air.",
		"text": "Granted by the office that handles the affairs of men."},
	"debt": {"name": "The West Wind's Debt", "how": "The thrown discus flies further and strikes harder.",
		"text": "He will never turn it again. He said so twice."},
	"climb": {"name": "Morning Glory", "how": "Push into a wall to cling to it. Press [jump] to leap away.",
		"text": "Ololiuqui, the vine that climbs toward the sun and does not ask the wall."},
}

const CHARMS := {
	"reed": {"name": "Kalamos's Reed", "cost": 1, "text": "Throwing the discus hurts foes a little more.", "pair": "With Karpos's Fruit, all your blows are stronger.",
		"myth": "When Karpos drowned, Kalamos let the river take him too, and became the reeds that sigh there.", "src": "Nonnus, Dionysiaca 11"},
	"fruit": {"name": "Karpos's Fruit", "cost": 1, "text": "Fallen foes leave more obols.", "pair": "With Kalamos's Reed, all your blows are stronger.",
		"myth": "Karpos was swimming a race against the one he loved when the wind turned the water on him.", "src": "Nonnus, Dionysiaca 11"},
	"myrtle": {"name": "Mourners' Myrtle", "cost": 2, "text": "Heal faster.", "pair": "",
		"myth": "In the underworld a myrtle wood hides those whom love consumed.", "src": "Virgil, Aeneid 6"},
	"shell": {"name": "Nerites's Shell", "cost": 2, "text": "Gain more memory from each blow.", "pair": "",
		"myth": "Poseidon loved Nerites, and Nerites loved him back. People say answered love, Anteros, began with them.", "src": "Aelian, On Animals 14.28"},
	"bow": {"name": "Athis's Bow", "cost": 2, "text": "At one petal, your blows are much stronger.", "pair": "",
		"myth": "Lycabas saw Athis fall, took up his bow, and died beside him.", "src": "Ovid, Metamorphoses 5"},
	"javelin": {"name": "Cyparissus's Javelin", "cost": 2, "text": "Your swing reaches further.", "pair": "",
		"myth": "He killed his own tame stag by mistake and asked to grieve forever. Apollo made him the cypress.", "src": "Ovid, Metamorphoses 10"},
	"root": {"name": "Lapith's Stance", "cost": 1, "text": "Striking no longer pushes you back.", "pair": "",
		"myth": "Caeneus went under the earth upright. He never bent a knee.", "src": "Apollonius, Argonautica 1"},
	"violet": {"name": "Crown of Violets", "cost": 2, "text": "Healing costs less memory.", "pair": "",
		"myth": "She was leaving and weeping. Sappho told her to go gladly, and to remember the crowns of violets they wove together.", "src": "Sappho, fragment 94"},
	"peach": {"name": "Bitten Peach", "cost": 2, "text": "Every fourteenth blow you land gives back a petal.", "pair": "",
		"myth": "Mizi Xia bit a peach, found it sweet, and gave the rest to his duke, who said: how he loves me.", "src": "Han Feizi, chapter 12"},
	"sleeve": {"name": "The Cut Sleeve", "cost": 1, "text": "You are safe for longer after being hurt.", "pair": "",
		"myth": "The emperor Ai woke with Dong Xian asleep on his sleeve, and cut the sleeve off sooner than wake him.", "src": "Book of Han 93"},
	"jar": {"name": "The Golden Jar", "cost": 3, "text": "Once between rests, a blow that would end you leaves you one petal.", "pair": "",
		"myth": "Patroclus asked that one golden jar hold the bones of them both. Achilles saw to it.", "src": "Homer, Iliad 23"},
	"votive": {"name": "Iphis's Tablet", "cost": 2, "text": "Memory slowly fills by itself.", "pair": "",
		"myth": "On it, two lines: these gifts, vowed by Iphis the girl, are paid by Iphis the man.", "src": "Ovid, Metamorphoses 9"},
	"mirror": {"name": "Aphroditos's Mirror", "cost": 1, "text": "Healing strikes every foe close to you.", "pair": "",
		"myth": "On Cyprus stood a Venus with a beard. Men came to her dressed as women, and women dressed as men.", "src": "Macrobius, Saturnalia 3.8"},
	"anklet": {"name": "Dancer's Bells", "cost": 2, "text": "Swing faster.", "pair": "",
		"myth": "Small gold bells tied at the ankle, so that the feet can answer the drum.", "src": "after the festival dancers in the Florentine Codex, book 2"},
	"skin": {"name": "The Waterskin", "cost": 3, "text": "Healing gives two petals at a time, and costs half as much again.", "pair": "",
		"myth": "Asushunamir pleased the queen of the dead, and when she was in a good mood asked her for the waterskin.", "src": "The Descent of Ishtar"},
	"plectrum": {"name": "Thamyris's Plectrum", "cost": 2, "text": "Every fourth blow you land strikes twice as hard.", "pair": "",
		"myth": "He boasted he could beat the Muses themselves. They took his sight and made him forget the lyre.", "src": "Homer, Iliad 2.594"},
	"stars": {"name": "Callisto's Stars", "cost": 2, "text": "When you are hurt, starlight strikes every foe near you.", "pair": "",
		"myth": "She swore to hunt beside Artemis for ever. They made her a bear, and then they made the bear into stars that never set.", "src": "Ovid, Metamorphoses 2"},
	"plant": {"name": "Plant of Heartbeat", "cost": 3, "text": "Down to your last petal, another slowly grows back.", "pair": "",
		"myth": "Gilgamesh dived for it with stones on his feet. A snake ate it while he was having a bath.", "src": "Epic of Gilgamesh, tablet 11. How he got it back is ours"},
	"feather": {"name": "North Wind's Down", "cost": 2, "text": "Nothing can hurt you while you dash.", "pair": "",
		"myth": "Orpheus sat in shady groves and sang of his longing for Kalais.", "src": "Phanocles, fragment 1"},
}

## The last pages: words, and where they come from.
const ENDING := [
	["They say he wrote his grief on the flower. Look closer. It was never a cry. It was a name, over and over, so that he couldn't lose it.", "Ovid, Metamorphoses 10, has the petals marked AI AI. The rest is ours."],
	["In Sparta they kept three days for him. On the first nobody sang and nobody wore a crown.", "after Athenaeus 4.139, on the Hyakinthia"],
	["And then they sang. There were dances, and feasts, and girls racing in painted carts, and the whole city went out to see.", "after Athenaeus 4.139"],
	["On the altar they carved him going up into heaven, a grown man with a beard, and his sister beside him.", "after Pausanias 3.19.4"],
	["Every spring, something purple comes up through the cold ground, a little earlier than anybody expected.", ""],
]

## Stone tablets. The first line is what is carved, the second where it comes from.
const TABLETS := {
	"start": ["[left] [right] to walk, [jump] to jump. Hold it to jump higher.", ""],
	"strike": ["[attack] swings the discus. Hold [up] to swing up. In the air, hold [down] to strike below you and bounce.", ""],
	"heal": ["Striking foes fills your memory. Hold [focus] on the ground to turn memory into a petal.", ""],
	"drop": ["Hold [down] and press [jump] to drop through a thin ledge.", ""],
	"lethe": ["Whoever drinks forgets all things.", "Plato, Republic 10, on the river of forgetting"],
	"hyacinth": ["He was the youngest of the sons of Amyclas, and the most beautiful.", "after Pausanias 3.1.3"],
	"heaven": ["On the altar they are carving him rising to heaven, with his sister Polyboea.", "after Pausanias 3.19.4"],
	"thamyris": ["The singer Thamyris loved him too, before any god did.", "after Apollodorus 1.3.3"],
	"pines": ["He sank beneath the earth, still living, not bending, hammered down by pine trees.", "after Apollonius, Argonautica 1.59"],
	"remember": ["I believe someone will remember us, in a time that isn't ours.", "after Sappho, fragment 147"],
	"best": ["Some say the finest thing on the dark earth is cavalry, or infantry, or ships. I say it is whatever you love.", "after Sappho, fragment 16"],
	"head": ["The sea carried his head and his lyre to Lesbos. Ever since, the island has been full of songs.", "after Phanocles, fragment 1"],
	"frag1": ["...and I would rather see the way she walks, and the light that moves in her face, than every chariot in Lydia...", ""],
	"frag2": ["...I loved you, Atthis, long ago, when you thought of me as nothing much...", ""],
	"frag3": ["...she is like the moon with rosy fingers, after sunset, putting out the stars around her...", ""],
	"leveret": ["Because the crime was love, the officials of the dead laughed at it kindly, and made him god of the affairs of men.", "after Yuan Mei, What the Master Would Not Discuss"],
	"shrine": ["He came to a neighbour in a dream and asked for a shrine. They built it, and people came from everywhere to ask for help.", "after Yuan Mei, What the Master Would Not Discuss"],
	"flowersong": ["Not forever on the earth, only a little while here.", "after the Cantares Mexicanos, a song given to Nezahualcoyotl"],
	"statue": ["In stone he sits cross-legged, singing. Tobacco, morning glory and sinicuichi climb his body, and a butterfly drinks at his feet.", "the statue of Xochipilli found at Tlalmanalco"],
	"fast": ["For the feast of flowers they fasted four days. Those who broke the fast had him to answer to.", "after Sahagun, Florentine Codex, book 1"],
	"modern": ["Today many call him the friend of men who love men. The surviving books do not say so. Most of the books did not survive.", "a modern reading, not an ancient source"],
	"leuke": ["A man sent here to be healed came home and said he had seen Achilles living, and Patroclus with him.", "after Pausanias 3.19.13"],
	"myrmidons": ["Had you no reverence for our many kisses?", "Achilles over Patroclus, after Aeschylus, Myrmidons, a lost play"],
	"isis": ["Do not be afraid. Bring up the child, whatever it is.", "Isis to the mother of Iphis, after Ovid, Metamorphoses 9"],
	"narcissus": ["Even here he found a pool, and went on looking.", "after Ovid, Metamorphoses 3, where the pool is the Styx"],
	"daughter": ["Hard Strife bore painful Toil, and Forgetting, and Hunger, and tearful Sorrows.", "after Hesiod, Theogony 226"],
	"two": ["You will find a spring to the left of the house of Hades. Do not go near it. Say: I am a child of Earth and starry Heaven. Give me the water of Memory.", "after the gold tablets buried with the dead, 4th century BC"],
	"kurnugi": ["The house where those who enter have no light. Dust is their food and clay is their bread, and they are dressed like birds, in feathers.", "after The Descent of Ishtar, from Nineveh, 7th century BC"],
	"assinnu": ["Ea thought of it, and made Asushunamir, the assinnu: go, turn your face to the gate of the land of no return, and the seven gates shall open for you.", "after The Descent of Ishtar. Scholars still argue about the word assinnu. It was somebody in Ishtar's service who wasn't counted as a man like other men"],
	"friend": ["My friend, whom I loved so dearly, who went with me through every danger. Six days and seven nights I wept for him.", "after the Epic of Gilgamesh, tablet 10"],
	"arktos": ["Everything else in the sky goes down to bathe in the ocean. The Bear alone does not.", "after Homer, Iliad 18.487"],
	"wind": ["The west wind loved him as well, and it was the wind that turned the discus.", "after Lucian, Dialogues of the Gods 16"],
}


const GATES := ["The first gate. Here she gave up her crown.", "The second gate. Her earrings.", "The third gate. The beads around her neck.",
	"The fourth gate. The jewels on her breast.", "The fifth gate. Her girdle of birthstones.", "The sixth gate. The bangles on her hands and feet.",
	"The seventh gate. Her robe. Your keepsakes sleep until you climb back out."]

## What people say the first time you see them after the ending.
const LATER := {
	"tiresias": ["Tiresias: Footsteps, and they're coming DOWN. Nobody comes down twice on purpose.",
		"Hyacinth: I get three days up there, when the flowers are out. Then I come back and tell everyone how it was.",
		"Tiresias: Seven years of this, seven of that. You'll find you get used to being two things. Sit. How was it?"],
	"caeneus": ["Caeneus: You went up! And you came back! In that order! Do you know how rare that is?"],
	"tuershen": ["Tu'er Shen: Your file is closed. I closed it myself. I used the good ink.",
		"Hyacinth: What does it say?",
		"Tu'er Shen: 'Granted.'"],
	"sappho": ["Sappho: I heard it. The whole island heard it. He's written eleven songs about your left ear.",
		"Hyacinth: Are they good?",
		"Sappho: Two are good. I've sent notes."],
	"xochipilli": ["Xochipilli: So! Does he dance?", "Hyacinth: Terribly.", "Xochipilli: Ah. Then it's love."],
	"achilles": ["Achilles: Is it strange, having him back?", "Hyacinth: I keep checking he's there.", "Achilles: That goes on for about a thousand years. It's all right. He'll be checking too."],
	"zephyrus": ["Zephyrus: I carried it straight.", "Hyacinth: You did.", "Zephyrus: I'd like to go on carrying things. If anybody has something that needs to arrive."],
	"hermaphroditus": ["Hermaphroditus: The man of the hour! No discount. All right, a smile."],
	"asushunamir": ["Asushunamir: You went up and came back, and nobody had to be left in your place?", "Hyacinth: Nobody.",
		"Asushunamir: Hm. They should have tried that the first time."],
	"apollo": ["Apollo: It's only been a season. I counted. I wasn't going to say that I counted.", "Hyacinth: Is the song finished?",
		"Apollo: No. I don't want to finish it. Come up when you like. I'll leave the thread where it is."],
}


static func after(who: String) -> Array:
	if G.flag("ended") and G.flag("met_" + who) and LATER.has(who) and not G.flag("later_" + who):
		return ["!flag later_" + who] + LATER[who]
	return talk(who)


static func talk(who: String) -> Array:
	var f := func(k: String) -> bool: return G.flag(k)
	match who:
		"tiresias":
			if not f.call("met_tiresias"):
				return ["!flag met_tiresias", "!map",
					"Tiresias: Stop there. Let me listen to you.",
					"Tiresias: Hm. Flowers in the hair, bronze in the hand, and a crack at the temple that never closed. You're Hyacinth.",
					"Hyacinth: ...You know my name?",
					"Tiresias: I know everyone's. It's a poor sort of prophet who can't remember. That is the trouble down here, just now.",
					"Tiresias: The river Lethe is rising. It takes the dates first, then the faces. Then it takes who you loved, and leaves the word 'friend' where they were.",
					"Hyacinth: That isn't what he was.",
					"Tiresias: No. Say it like that. Keep saying it like that.",
					"Tiresias: I've been a man, and a woman for seven years, and a man again, and dead. I've walked every road here in more than one pair of shoes. Take my map.",
					"Tiresias: Rest at the benches and your map will fill in. Then go east. There's someone under the pines who shouldn't be."]
			if not f.call("boss_monychus"):
				return [
					"Tiresias: Still with me? Good. East, through the tall stalks. There's a feather there you'll want before you try the pines.",
					"Tiresias: Mind the centaur. He's been winning the same fight for three thousand years and it has made him very dull."]
			if not f.call("tiresias_2"):
				return ["!flag tiresias_2",
					"Tiresias: Two sets of footsteps under the pines last night, and one of them was laughing. You found Caeneus.",
					"Hyacinth: He was only waiting for somebody to dig.",
					"Tiresias: So are a great many people. This floor is cracked, you know. I've been standing politely to one side of it since you came in."]
			return ["Tiresias: The snakes say hello. They have been together longer than most marriages."]
		"caeneus":
			if not f.call("met_caeneus"):
				return ["!flag met_caeneus", "!power slam",
					"Caeneus: Is it over? Is he down?",
					"Hyacinth: He's down.",
					"Caeneus: Ha! HA! Three thousand years with a forest on my head.",
					"Caeneus: Sorry. Caeneus. King of the Lapiths, sailor on the Argo, once. The sea god owed me a wish and I spent it on being myself. No regrets.",
					"Caeneus: The centaurs had another name they liked to shout at me. They shouted it the whole time they were burying me. You'll notice I didn't bend.",
					"Hyacinth: What was it like, down there?",
					"Caeneus: Quiet. I kept thinking, somebody's going to tell this wrong. So: I was not a woman in armour, and I wasn't a trick. I was a man no spear could get through.",
					"Caeneus: Here. You've got a good heavy bronze thing there. Let me show you what to do when they push you down."]
			return ["Caeneus: Straight back, straight down, and mean it. Any floor with a crack in it is asking.",
				"Caeneus: I may just stand here a while. Do you know how long it's been since I saw a sky? Even this one."]
		"sappho":
			if not f.call("met_sappho"):
				return ["!flag met_sappho",
					"Sappho: Hush. Listen. No, it's gone. There was a word there and it's gone.",
					"Hyacinth: Are you all right?",
					"Sappho: I'm in pieces, darling. It's not a figure of speech. They had nine whole books of me in Alexandria. Now I'm scraps, and the river is after the scraps.",
					"Sappho: And upstairs in the library there's a man with four pens going through what's left. Wherever I wrote 'I love her', he writes 'friend' in the margin.",
					"Hyacinth: They did that to me too.",
					"Sappho: I know, sweetheart. We should have a club.",
					"Sappho: Three pieces blew away when he opened the window. One went along the shore, one into the cave, one's still up there with him. Bring them to me, and I'll make you something."]
			if int(G.flags.get("fragments", 0)) >= 3 and not f.call("sappho_whole"):
				return ["!flag sappho_whole", "!charm violet",
					"Sappho: Give them here. Oh. Oh, there she is.",
					"Sappho: 'I loved you, Atthis, long ago.' I'd lost that line. I knew there was a hole there and I couldn't tell what shape it was.",
					"Hyacinth: What does it feel like, getting one back?",
					"Sappho: Like putting your foot down in the dark and finding the stair.",
					"Sappho: Sit still. Violets. You already have the hair for it."]
			if f.call("boss_scholiast"):
				return ["Sappho: He's put his pens down? All four?",
					"Sappho: Then go and look at the margins before you leave. Somebody ought to see them with nothing written there.",
					"Sappho: Past the library the air smells of tobacco flowers and somebody's always drumming. I've been meaning to visit."]
			return ["Sappho: One along the shore, one in the cave, one up with him. And don't fold them.",
				"Sappho: You've got a face like a man with a song stuck in it."]
		"anactoria":
			if not f.call("met_anactoria"):
				return ["!flag met_anactoria",
					"Anactoria: She'd take my walk over all the chariots in Lydia. She put that in a poem. In public!",
					"Hyacinth: Were you embarrassed?",
					"Anactoria: I walked past her house eleven times the next day."]
			if f.call("sappho_whole"):
				return ["Anactoria: Atthis came home. They've been finishing each other's lines for an hour. I'm going to walk past the window."]
			return ["Anactoria: If the pens stick in the ground, that's your moment. Pull them up by hitting them very hard."]
		"atthis":
			return ["!flag met_atthis",
				"Atthis: I heard my name. All the way out where the river goes flat, I heard someone say my name and 'long ago'.",
				"Atthis: She says I thought nothing of her, back then. That isn't true. I was every kind of terrified.",
				"Hyacinth: Did you ever tell her?",
				"Atthis: I'm telling her now. I'm just telling you first, for practice."]
		"xochipilli":
			if not f.call("met_xochipilli"):
				return ["!flag met_xochipilli", "!power climb",
					"Xochipilli: Shh, shh. Wait for it. There, that's where the drum should come in. Every time. And every time, nothing.",
					"Hyacinth: I can hear a drum.",
					"Xochipilli: You hear my friend the coyote being sad with his hands. It isn't the same. I'm Xochipilli. Flowers, songs, dancing, corn when it's young. Sit in the good grass.",
					"Hyacinth: I turn into a flower. At the end.",
					"Xochipilli: At the end! No, no. That's the middle. Any gardener will tell you.",
					"Xochipilli: People bring me candles, you know. Men who love men. Women who love women. They say, you're ours, aren't you? I'm told the old books don't mention it. A great many old books were burned.",
					"Hyacinth: What do you tell them?",
					"Xochipilli: I look at them. They've brought flowers, they're singing, somebody is crying and somebody is holding him. And I say, well, of course I am.",
					"Xochipilli: But my other self has stopped the music. Five Flower. He's me when I'm playing to win. The river got in his ears and he's lost the count, so nobody may dance until somebody keeps time with him.",
					"Xochipilli: He's up over the wall. Here, this is ololiuqui, morning glory. It never asked a wall for anything."]
			if not f.call("boss_macuil"):
				return ["Xochipilli: Lean into the wall and it will hold you. Then leap off, and lean in again.",
					"Xochipilli: When you meet him, don't fight the drum. The floor lights up one beat before it blooms. One, and TWO."]
			if not f.call("xochipilli_2"):
				return ["!flag xochipilli_2",
					"Xochipilli: Ah! There! Did you hear where the drum came in?",
					"Hyacinth: My feet did.",
					"Xochipilli: Then you've been introduced. Whoever's on the end of that red thread of yours, does he dance?",
					"Hyacinth: He plays. He used to play and watch me. He'd get the tune wrong if I looked back.",
					"Xochipilli: A god of music, and you put him off his count. Hold on to that one. The river can have the name, it can't have the wrong notes.",
					"Xochipilli: There's a wind that comes over my garden from the west and never says sorry. Go carefully when you meet him."]
			return ["Xochipilli: Stay for one more song. There's always one more, that's the trick of it."]
		"coyote":
			if not f.call("met_coyote"):
				return ["!flag met_coyote",
					"Old Coyote: Huehuecoyotl. Very old coyote. I do the drumming, the gossip, and most of the bad ideas.",
					"Old Coyote: If you see one of my drums lying about, come down on it hard. It'll throw you higher than your mother ever let you go."]
			if f.call("boss_macuil"):
				return ["Old Coyote: He came down here and asked ME for the count. Me! I gave it to him in five and he laughed until his feathers shook."]
			return ["Old Coyote: Drum, then strike down, then up you go. I'd show you, but my knees are nine hundred years old."]
		"macuil":
			if not f.call("met_macuil"):
				return ["!flag met_macuil",
					"Macuilxochitl: You stepped on my foot twice.",
					"Hyacinth: You set the floor on fire.",
					"Macuilxochitl: In time! I set it on fire in time. Did you hear it? It came back. I'd been counting to four and falling off the end for I don't know how long.",
					"Macuilxochitl: I play for blankets, for feathers, for a man's whole house. Nobody ever stayed just to finish the dance.",
					"Macuilxochitl: You win. Take the bells. And come back when you're happy, I'd like to see what that looks like on you."]
			return ["Macuilxochitl: Again? No? Your ankles, then, not mine."]
		"kalais":
			if not f.call("met_kalais"):
				return ["!flag met_kalais",
					"Kalais: That's my feather. No, keep it, it suits you. I'm Kalais. My father's the north wind, so I come up here to argue with my uncle.",
					"Hyacinth: Someone in a cave on Lesbos asked if you were well.",
					"Kalais: ...Is he still singing?",
					"Hyacinth: He says it's the only thing the river can't get hold of.",
					"Kalais: He sang about me, you know. Me. I'd be up a mast with tar on my hands and he'd find a rhyme for it.",
					"Kalais: The columns of air will carry you. Step in and don't fight. And if my uncle Zephyrus says it was an accident, ask him to say it again slower."]
			if f.call("met_orpheus"):
				return ["Kalais: Tell him I'm well. No. Tell him I'm coming down. I know the way, I just kept not going."]
			return ["Kalais: Let the air have your weight. It's stronger than it looks."]
		"achilles":
			if not f.call("met_achilles"):
				return ["!flag met_achilles",
					"Achilles: Don't tell me about the war. Everyone who comes here wants to tell me about the war.",
					"Hyacinth: I was going to ask about the lyre.",
					"Achilles: Oh! Sit down, then. I was always better at this. Ask him.",
					"Patroclus: He was not better at this.",
					"Achilles: They wrote ten thousand lines about how angry I was, and it's all one line really. Somebody took him from me."]
			if f.call("boss_zephyrus") and not f.call("charm_jar"):
				return ["!flag charm_jar", "!charm jar",
					"Achilles: You put the west wind on his back. I heard it from here. Good arm?",
					"Hyacinth: Good teacher.",
					"Achilles: Then take this. It's what we were buried in, the two of us, all mixed together so nobody could sort us out afterwards. They've tried. 'Close companions', they say.",
					"Achilles: We don't need it any more. We've got a house."]
			return ["Achilles: One more song and I'll help with the washing. I said I would and I will.",
				"Patroclus: He's said that since Troy."]
		"patroclus":
			if not f.call("met_patroclus"):
				return ["!flag met_patroclus",
					"Patroclus: Welcome to the White Isle. There's soup. There are also two hundred sea birds and they sweep the temple floor with their wings every morning. I've stopped asking.",
					"Hyacinth: You two found each other. After.",
					"Patroclus: I waited on the wrong side of the river a while. I came to him in a dream and he tried to hold me, and it was like holding smoke.",
					"Patroclus: So I know what it is, being on one side with him on the other. It ends. I promise you it ends."]
			return ["Patroclus: Yours plays the lyre as well? Oh, you poor thing. Take some soup."]
		"iphis":
			if not f.call("met_iphis"):
				return ["!flag met_iphis", "!charm votive",
					"Iphis: Mind the garlands! Sorry. We renew it every year. The wedding. We nearly didn't get the first one, so we've been greedy since.",
					"Hyacinth: What happened to the first one?",
					"Iphis: I'd been brought up a boy, and I was one, and nobody but my mother and Isis knew there'd be an argument about it. The night before, I was in the temple in pieces. I'd run out of delays.",
					"Iphis: And I walked out behind my mother with a longer stride than I went in with. That's how he tells it, the Roman. I say the goddess only signed for what was already delivered.",
					"Iphis: I promised her a tablet, and I paid. This is the spare. Hang it somewhere."]
			return ["Iphis: Does this look straight? No, the flowers. The flowers."]
		"ianthe":
			if not f.call("met_ianthe"):
				return ["!flag met_ianthe",
					"Ianthe: Everyone asks him what it was like. Nobody asks me. I'd have married him the week before, too.",
					"Ianthe: He kept finding reasons to put it off. A fever, an omen, a bird. I thought he'd gone off me. I was so relieved it was only the gods."]
			return ["Ianthe: This is the three-thousandth and something. He still cries at the same part."]
		"zephyrus":
			if not f.call("met_zephyrus"):
				return ["!flag met_zephyrus", "!power debt",
					"Zephyrus: I only wanted you to look up.",
					"Hyacinth: Say it again slower.",
					"Zephyrus: ...I was jealous. You were laughing, and it was at something he'd said. I leaned on the discus. I knew where it would go.",
					"Hyacinth: He thinks it was him. He has thought it was his hand, all this time.",
					"Zephyrus: I know. I hear him. I'm the wind, I hear all of it.",
					"Hyacinth: I don't forgive you.",
					"Zephyrus: No.",
					"Hyacinth: But you're going to carry something for me. When I get to the river, and I call him, you're going to carry it all the way up, and you're not going to bend one word.",
					"Zephyrus: Not one word. I'll never turn it again. I'll never turn it again."]
			return ["Zephyrus: Go on to the river. When you call, I'll be there. It's the least of what I owe."]
		"hermaphroditus":
			if not f.call("met_hermaphroditus"):
				return ["!flag met_hermaphroditus",
					"Hermaphroditus: Obols! You've got pockets full of obols and nobody down here to spend them on. Lucky for you I'm in the trade.",
					"Hermaphroditus: Hermaphroditus. Father's Hermes, god of merchants. Mother's Aphrodite, goddess of wanting things. What else was I going to be?",
					"Hyacinth: I heard a story about you and a pool.",
					"Hermaphroditus: Everyone has. It's a bad one, told by somebody who thought two in one must be a punishment. On Cyprus they knew better. They'd put a beard on Aphrodite and throw a party.",
					"Hermaphroditus: He, she, they, darling, whatever's nearest to hand. Now. Look at the tray."]
			return ["Hermaphroditus: Everything on the tray fell off the back of a ferry. Have a look."]
		"narcissus":
			if not f.call("met_narcissus"):
				return ["!flag met_narcissus",
					"Narcissus: Shh. He's just about to say something.",
					"Hyacinth: That's you.",
					"Narcissus: Everyone says that. Have you seen how he looks at me? Nobody ever looked at me like that and wanted to know what I thought.",
					"Hyacinth: What does he think?",
					"Narcissus: ...He never says. I always go first.",
					"Hyacinth: You're a flower too, you know. Up there. You come out just before me.",
					"Narcissus: Do we get on?",
					"Hyacinth: People plant us in the same pot."]
			return ["Narcissus: I asked him a question and then I kept quiet. It was awful. I think I heard something, though."]
		"karpos":
			if not f.call("met_karpos"):
				return ["!flag met_karpos",
					"Karpos: Race you! Oh, sorry, thought you were him. We're always racing. He lets me win and then he denies it.",
					"Hyacinth: You drowned.",
					"Karpos: Wind changed. Mouthful of river. One minute I was ahead by a length. Then he came in after me, and I've been cross about it ever since. You were supposed to go HOME, Kalamos.",
					"Karpos: I'm in the corn now, up there. Fruit, generally. He's the reeds. When it's windy you can hear him telling me off."]
			if G.wears("reed") and G.wears("fruit"):
				return ["Karpos: You're wearing us! Both of us! On the same string! Kalamos, look, we're jewellery."]
			return ["Karpos: Don't drink it. Don't swim in it. Honestly just stay off rivers."]
		"kalamos":
			if not f.call("met_kalamos"):
				return ["!flag met_kalamos",
					"Kalamos: My father was a river. I grew up thinking water would do as I asked.",
					"Kalamos: This one doesn't know anyone's father. She'll take your name first, because it's on top. When she does, don't hold on to yours. Hold on to someone else's.",
					"Hyacinth: Whose?",
					"Kalamos: Anyone's. How many people have you met, coming down here? They all know who you are. That's a lot of rope."]
			return ["Kalamos: He did win, that last race. I've told him. I'll deny it if you repeat it."]
		"apollo":
			if not f.call("met_apollo"):
				return ["!flag met_apollo",
					"Hyacinth: Hello?",
					"Apollo: ...Don't. Don't do that. I've heard that voice every morning for three thousand years and there's never anyone there.",
					"Hyacinth: You used to lose the count if I looked back at you while you played. You'd pretend it was a new song.",
					"Apollo: ...",
					"Apollo: It WAS a new song.",
					"Hyacinth: Apollo.",
					"Apollo: Say it again.",
					"Hyacinth: Apollo. Apollo, Apollo. I had it all along. I only had to come and find somebody to say it to.",
					"Apollo: It was my hand. I threw it. I'm a god of medicine and I held you and I couldn't",
					"Hyacinth: It was the wind. He told me. He's carried this up to you without bending a word, so you can believe it. It was never your hand.",
					"Apollo: I can't come down there. It's the one place I can't go.",
					"Hyacinth: I know. So I walked.",
					"Hyacinth: You've still got your end of the thread?",
					"Apollo: I never let go of it. Not to sleep. Not once.",
					"Hyacinth: Then pull.", "!end"]
			return ["Apollo: Come up, come up. I've got a new song and it goes wrong in the middle.", "Hyacinth: Pull, then.", "!end"]
		"orpheus":
			if not f.call("met_orpheus"):
				return ["!flag met_orpheus", "!charm feather",
					"Orpheus: Don't be alarmed. It's only my head. The rest of me had other engagements.",
					"Orpheus: You're wearing something of his. That feather. Did he... was he well?",
					"Hyacinth: I only found it. It was sitting where the wind comes in.",
					"Orpheus: Kalais, son of the north wind. I used to sit under the trees and sing about him, and forget to eat.",
					"Orpheus: They always tell the other one. The wife, the stairs, the looking back. I did love her. And afterwards I loved him. People can hold two songs, if they breathe properly.",
					"Orpheus: The women of Thrace did not care for the second song. Hence all this.",
					"Orpheus: Take this. It's down from his wing. When he flew nothing could lay a hand on him."]
			return ["Orpheus: Stay a while, or don't. I sing either way. It's the only thing I ever found that the river can't get hold of."]
		"tuershen":
			if not f.call("met_tuershen"):
				return ["!flag met_tuershen", "!power double",
					"Tu'er Shen: Next! Ah. You're not from this department at all, are you?",
					"Hyacinth: The floor broke.",
					"Tu'er Shen: It does that. Sit, sit. I'm Tu'er Shen. The Rabbit God, on the banners. Before that I was Hu Tianbao, and I looked at a man for too long and told him why.",
					"Hyacinth: What did he say?",
					"Tu'er Shen: He had me beaten to death.",
					"Tu'er Shen: So I came down here, and the officials opened my file. They read it twice. They couldn't find a crime in it. Only love. So they gave me a desk.",
					"Tu'er Shen: People write to me. 'Let him notice me.' 'Let my mother come to the wedding.' I read every single one.",
					"Tu'er Shen: But the river got into the archive, and the Inspector has come down to try me again. He doesn't remember what for. He only remembers that he was sure.",
					"Hyacinth: I could go and talk to him.",
					"Tu'er Shen: He's up that wall, behind a great many stamps. Here. A leap from me, and a leap on top of that. Rabbits don't ask the ground for permission twice."]
			if not f.call("boss_inspector"):
				return ["Tu'er Shen: Jump, and then jump again, as if you'd changed your mind about coming down.",
					"Tu'er Shen: If he raises that seal of his, don't stand and admire it."]
			if not f.call("tuershen_2"):
				return ["!flag tuershen_2",
					"Tu'er Shen: It's gone quiet up there.",
					"Hyacinth: He finally read the file.",
					"Tu'er Shen: Ah.",
					"Tu'er Shen: I used to imagine that day. I thought I'd have something cutting to say. Now I mostly hope they find him some useful work.",
					"Tu'er Shen: And you? Somebody tied a thread to your wrist, long ago, and it goes straight up through the ceiling. It's still pulled tight.",
					"Hyacinth: ...He's still holding the other end?",
					"Tu'er Shen: My dear, he has been holding it for three thousand years. There is singing above the pale meadow. Start there."]
			return ["Tu'er Shen: This one says, 'He laughed at my joke. What do I do?' Laugh at his, of course. Honestly."]
		"callisto":
			if not f.call("met_callisto"):
				return ["!flag met_callisto",
					"Callisto: Stand downwind. No, other downwind. There. Sorry, I get startled, and then I get large.",
					"Hyacinth: You've got ears.",
					"Callisto: I've got a whole bear. I'm Callisto. I ran with Artemis. Forty women, sixty dogs, no husbands. I swore I'd never leave her side, and it was the easiest thing I ever said.",
					"Hyacinth: What happened?",
					"Callisto: Somebody wore her face to get near me. I don't tell that part. I tell the part where I could pick her out by her footsteps, among forty.",
					"Callisto: They say she was the one who sent me away. She was made to look angry. I know what she looks like angry, and it isn't that.",
					"Hyacinth: Does she know where you are?",
					"Callisto: I'm seven stars, love. I'm the only ones that never go under the sea. She hunts at night. Who do you think she's steering by?"]
			if f.call("ended"):
				return ["Callisto: You found yours. Good. Mine looks up every night around moonrise and pretends she's checking the weather."]
			return ["Callisto: There's a thing of mine on the ledge there. When something hurts you, let the stars out."]
		"gilgamesh":
			if f.call("reunited"):
				if not f.call("charm_plant"):
					return ["!flag charm_plant",
						"Gilgamesh: He's eaten nothing but dust for four thousand years and the first thing he said was that I look tired.",
						"Enkidu: You do look tired.",
						"Gilgamesh: I walked to the end of the world because I couldn't stand it. I dived to the bottom of the sea for a plant that makes you young. A snake got it. It took me this long to find the snake.",
						"Gilgamesh: I only wanted it for him. And he says he doesn't need it, he says sit down. So you have it, little discus man.", "!charm plant"]
				return ["Gilgamesh: I built walls you can see from three days away. I'd swap every brick for this bit of floor."]
			if f.call("met_enkidu"):
				return ["!flag met_gilgamesh", "!flag reunited",
					"Gilgamesh: ENKIDU! No answer. That's this floor. Next, the",
					"Hyacinth: He's downstairs. Past the bench, over the high wall. He's dressed in feathers and he's too proud to shout.",
					"Gilgamesh: ...",
					"Gilgamesh: You've seen him. You've seen him with your eyes. What did he",
					"Hyacinth: He asked if you'd washed.",
					"Gilgamesh: HA! Out of my way.", "!gone gilgamesh"]
			if not f.call("met_gilgamesh"):
				return ["!flag met_gilgamesh",
					"Gilgamesh: ENKIDU! ...No. You're too small. Have you seen a man? Big. Hair like a field of barley. Would fight a bull, has fought a bull.",
					"Hyacinth: Who is he to you?",
					"Gilgamesh: Before he came I dreamed about him. A star fell and I couldn't lift it. I told my mother I'd loved it the way you love a wife. She laughed and said, well, that'll be your friend, then.",
					"Gilgamesh: When he died I sat with him seven days. I wouldn't let them take him. I covered his face like a bride's.",
					"Gilgamesh: I'm Gilgamesh. King of Uruk. I'm doing one floor at a time."]
			return ["Gilgamesh: ENKIDU! ...I'll wait a bit and then shout again. He might have been chewing."]
		"enkidu":
			if f.call("reunited"):
				return ["Enkidu: He came through that wall like a bull. I'd forgotten the noise he makes. I'd forgotten there was noise.",
					"Enkidu: They let me up for one hour, once, through a hole in the ground. We held each other and he asked me what it was like down here. I said, if I tell you, you'll sit down and cry. He said, then I'll sit down and cry."]
			if not f.call("met_enkidu"):
				return ["!flag met_enkidu",
					"Enkidu: Dust. Clay. Dust. You get so you can tell them apart.",
					"Hyacinth: You're not from the city. You smell of grass.",
					"Enkidu: I grew up with gazelles. Then there was a door in Uruk, and a king trying to walk through it who shouldn't, and I stood in it. We broke the doorpost. We broke most of the wall. Then he kissed me, and we were friends.",
					"Hyacinth: There's somebody shouting on the stairs."] + (["Enkidu: Big voice? Counts the floors wrong?", "Hyacinth: That's him.",
					"Enkidu: ...Has he washed? When I went he put on a lion's skin and let his hair go. Tell him I'm here. Tell him I'm not shouting back, I've got feathers on, I look like a duck."] if f.call("met_gilgamesh") else
					["Enkidu: People do shout, at first. ...What sort of voice?", "Hyacinth: Like a king who's lost something.", "Enkidu: Has he washed? Go and see if he's washed. And tell him I'm not shouting back. I look like a duck."])
			return ["Enkidu: Go on. He'll be on the wrong floor. He's always on the wrong floor."]
		"thamyris":
			if not f.call("met_thamyris"):
				return ["!flag met_thamyris",
					"Thamyris: Don't tell me who it is. The step's lighter. You used to run.",
					"Hyacinth: ...Thamyris?",
					"Thamyris: They say I was the first man who ever loved a man. I don't know who was counting. I only know it was you, and I was unbearable about it.",
					"Hyacinth: You wrote me a song with forty verses.",
					"Thamyris: Forty-one! Then somebody with better hair came along and played it back to me, improved. I was so cross I went and challenged the Muses.",
					"Hyacinth: How did that go?",
					"Thamyris: They took my eyes and they took the tunes. I've had three thousand years to get the tunes back. The eyes I've stopped minding.",
					"Thamyris: I hear you've been fighting. I'm making songs of it, but I need to hear each one again to get it right. Stand here, I'll play, and it'll be as if you were there. Nothing in a song can hurt you for long.",
					"Thamyris: Sing me all of them in one breath some day, and I'll give you the thing I played you with."]
			if f.call("sung_all") and not f.call("charm_plectrum"):
				return ["!flag charm_plectrum",
					"Thamyris: All of it, end to end. I didn't miss a bar. Did you hear me not miss a bar?",
					"Hyacinth: I heard. It was better than the forty-one verses.",
					"Thamyris: It had a better ending. Here. I only ever played one person with it, and he's happy. That'll do.", "!charm plectrum"]
			return ["Thamyris: Which one shall I play?"]
		"asushunamir":
			if not f.call("met_asushunamir"):
				return ["!flag met_asushunamir",
					"Asushunamir: Oh, a visitor. With his own face still on. How did you get past seven gates?",
					"Hyacinth: The floor broke. It keeps doing that.",
					"Asushunamir: I'm Asushunamir. 'His looks are dazzling.' Or 'her'. My maker wasn't fussy, and neither am I.",
					"Asushunamir: Ishtar came down here and couldn't get out, and upstairs all the love stopped. Bulls, donkeys, husbands. So wise Ea thought, who could walk in where nobody walks out? Somebody the rule forgot to mention.",
					"Hyacinth: And it worked?",
					"Asushunamir: I made the queen of the dead laugh! She swore me an oath before she knew what she was swearing. Ishtar went home by all seven gates, and she got her earrings back.",
					"Asushunamir: I got a curse. Bread from the gutter, and the shadow of the wall to stand in. That's the thanks. You'll find people like me by a lot of walls.",
					"Hyacinth: I'll stand here too, for a bit.",
					"Asushunamir: ...Well. There's room.",
					"Asushunamir: I never did get to keep the waterskin. Namtar has it, the queen's vizier, over that wall. He let sixty diseases out once and he's still trying to count them back in. Climb if you go. And don't stand where he's looking."]
			if f.call("boss_namtar") and not f.call("charm_skin"):
				return ["!flag charm_skin",
					"Asushunamir: You've got it. You've actually got it. Do you know I asked her for that so sweetly that they wrote it down?",
					"Asushunamir: No, you carry it. I only wanted to win.",
					"Asushunamir: They tell a new ending now, up there. That Ishtar was sorry, and gave people like me the gift of seeing what's coming. It isn't on any old tablet. I like it anyway.",
					"Hyacinth: What do you see coming?",
					"Asushunamir: You, going up. After that it's very bright and I have to squint.", "!charm skin"]
			if f.call("boss_namtar"):
				return ["Asushunamir: It's a good wall, really. It just wanted company."]
			return ["Asushunamir: When he breathes the sixty out in a ring, look for the door in it. There's always a door. That's my whole philosophy."]
		"inspector":
			if not f.call("met_inspector"):
				return ["!flag met_inspector",
					"The Inspector: I have it here. The file. It is one page long.",
					"The Inspector: 'He said that he admired me.' That is the whole of the charge. I wrote the sentence underneath in a very neat hand.",
					"The Inspector: I had people waiting. I thought about how it would look. I did not think about him at all.",
					"Hyacinth: You could tell him that.",
					"The Inspector: Yes. I think I will wait in the queue, like everyone else."]
			return ["The Inspector: There are four hundred people ahead of me. It is quite all right."]
	return ["..."]
