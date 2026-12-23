class_name Words
## Zeus's song, barks and other lines. Written for this game; edit freely.

## One verse per phase of the strike. A line shows every four beats.
const SONG := [
	["Who built the sky? I did. Well. I was there.",
	"I own the clouds, the rain, the upper air.",
	"You want a chair? You want a say? A break?",
	"I gave you FIRE! ...That was a mistake."],
	["My door is always open. Mind the drop.",
	"We're like a family here. My father ate his. Stop.",
	"I hear you. I do. I have ears like a god.",
	"Now back to your posts, or be struck by the rod!"],
	["All right! ALL RIGHT! You want to hear me sing?",
	"I'm thunder! I'm weather! I'm everyone's king!",
	"And who sweeps the hall when the thunder is through?",
	"...Who sweeps up the hall? ...It was ALWAYS you?"],
]
const CHANTS := ["Whose hall?", "OUR hall!", "Whose hands?", "OUR hands!", "Who pushed it?", "WE pushed it!", "Up the hill!", "AND STAYED!"]
const FOE_BARKS := {
	"guard": ["Have you got a permit?", "Back behind the column.", "I'm just doing my job.", "Is there... room in yours?"],
	"overseer": ["That's coming out of your olives.", "I'm writing this down.", "Break's over."],
	"gale": ["Whoosh.", "Restructuring!"],
	"automaton": ["PRODUCTIVITY.", "I DO NOT EAT."],
	"kratos": ["I AM THE POLICY.", "Tidy this up."],
	"bia": ["Hold still.", "Nothing personal."],
}
const WIN := ["The hall is yours tonight.", "They'll tell this one at the well.", "Nobody went back to work.", "The guards are asking about dues."]
const LOSS := ["Regroup. Nobody quits today.", "Bruised, not broken.", "We know their moves now.", "Tomorrow, closer together."]

static func pick(a: Array) -> String:
	return a[randi() % a.size()]
