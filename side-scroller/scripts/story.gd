class_name Story
## Every word people say, what the keepsakes do, and what the poets wrote.
## In talk lines, "Name: words" sets who is speaking. A line starting with "!" runs an effect.

const NAMES := {
	"hyacinth": "Hyacinth", "tiresias": "Tiresias", "caeneus": "Caeneus", "tuershen": "Tu'er Shen",
	"xochipilli": "Xochipilli", "sappho": "Sappho", "anactoria": "Anactoria", "atthis": "Atthis",
	"orpheus": "Orpheus", "kalais": "Kalais", "inspector": "The Inspector",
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
	"peach": {"name": "Bitten Peach", "cost": 2, "text": "Every fourteenth blow you land gives back a petal.", "pair": "",
		"myth": "Mizi Xia bit a peach, found it sweet, and gave the rest to his duke, who said: how he loves me.", "src": "Han Feizi, chapter 12"},
	"sleeve": {"name": "The Cut Sleeve", "cost": 1, "text": "You are safe for longer after being hurt.", "pair": "",
		"myth": "The emperor Ai woke with Dong Xian asleep on his sleeve, and cut the sleeve off sooner than wake him.", "src": "Book of Han 93"},
	"feather": {"name": "North Wind's Down", "cost": 2, "text": "Nothing can hurt you while you dash.", "pair": "",
		"myth": "Orpheus sat in shady groves and sang of his longing for Kalais.", "src": "Phanocles, fragment 1"},
}

## Stone tablets. The first line is what is carved, the second where it comes from.
const TABLETS := {
	"start": ["[left] [right] to walk, [jump] to jump. Hold it to jump higher.", ""],
	"strike": ["[attack] swings the discus. Hold [up] to swing up. In the air, hold [down] to strike below you and bounce.", ""],
	"heal": ["Striking foes fills your memory. Hold [focus] on the ground to turn memory into a petal.", ""],
	"lethe": ["Whoever drinks forgets all things.", "Plato, Republic 10, on the river of forgetting"],
	"hyacinth": ["He was the youngest of the sons of Amyclas, and the most beautiful.", "after Pausanias 3.1.3"],
	"heaven": ["On the altar they are carving him rising to heaven, with his sister Polyboea.", "after Pausanias 3.19.4"],
	"thamyris": ["The singer Thamyris loved him too, before any god did.", "after Apollodorus 1.3.3"],
	"pines": ["He sank beneath the earth, still living, not bending, hammered down by pine trees.", "after Apollonius, Argonautica 1.59"],
	"leveret": ["Because the crime was love, the officials of the dead laughed at it kindly, and made him god of the affairs of men.", "after Yuan Mei, What the Master Would Not Discuss"],
	"shrine": ["He came to a neighbour in a dream and asked for a shrine. They built it, and people came from everywhere to ask for help.", "after Yuan Mei, What the Master Would Not Discuss"],
	"wind": ["The west wind loved him as well, and it was the wind that turned the discus.", "after Lucian, Dialogues of the Gods 16"],
}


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
