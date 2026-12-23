class_name Story
## Every word people say, what the keepsakes do, and what the poets wrote.
## In talk lines, "Name: words" sets who is speaking. A line starting with "!" runs an effect.

const NAMES := {
	"hyacinth": "Hyacinth", "tiresias": "Tiresias", "caeneus": "Caeneus", "tuershen": "Tu'er Shen",
	"xochipilli": "Xochipilli", "sappho": "Sappho", "anactoria": "Anactoria", "atthis": "Atthis",
	"orpheus": "Orpheus", "kalais": "Kalais",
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
	return ["..."]
