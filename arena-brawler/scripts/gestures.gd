class_name Gestures
## How the body moves for every ability that is not the main attack. Each gesture is two poses, drawn back and let go, written as in chains.gd;
## the rest follows from those: a wind-up that slows down, a quick release, a little too far, and an easy way back that never takes less than half a second.
## [drawn back, let go, how the weight shifts: "dip" down in the wind-up, "land" down at the release, "hop" up at the release, "step" forward; "legs": right and left leg at both moments]
const ALL := {
	# for a friend
	"offer": [[[-16, 26, 0], [40, 24, 6], -10, [58, 64, 0]], [[-12, -30, 0], [22, 0, 20], -10, [100, -4, 8]], {"dip": 0.08, "step": 0.2}],
	"bloom": [[[-28, 0, 0], [38, 38, 0], -20, [38, 38, 0]], [[12, 0, 0], [132, -18, 30], -20, [132, -18, 30]], {"dip": 0.2, "hop": 0.12}],
	"breathe": [[[8, 14, 0], [24, 0, 12], 0, [122, 62, 0]], [[-18, -16, 0], [14, 0, 24], 0, [90, -14, 12]], {"step": 0.15}],
	"bless": [[[10, -14, 0], [30, 0, 14], 0, [168, 8, 0]], [[-14, 12, 0], [24, 0, 22], 0, [72, 10, 0]], {"hop": 0.05, "land": 0.08}],
	"ward": [[[4, 0, 0], [84, 56, 0], -20, [84, 56, 0]], [[-18, 0, 0], [94, 0, 8], -40, [94, 0, 8]], {"dip": 0.1, "step": 0.15}],
	"shelter": [[[-20, 20, 0], [30, 10, 0], -10, [30, 40, 0]], [[8, -14, 0], [150, 0, 34], 0, [118, -30, 30]], {"dip": 0.14, "hop": 0.08}],
	# all around
	"burst": [[[-36, 0, 0], [52, 62, 0], -20, [52, 62, 0]], [[18, 0, 0], [98, -44, 62], -60, [98, -44, 62]], {"dip": 0.34, "hop": 0.28}],
	"whirl": [[[-10, 60, 0], [70, 70, 0], -60, [10, 0, 30]], [[4, -56, 0], [92, -60, 20], -90, [84, 30, 50]], {"dip": 0.18, "hop": 0.12}],
	"stomp": [[[14, 0, 4], [118, 0, 34], 20, [118, 0, 34]], [[-26, 0, 0], [28, 0, 44], -70, [28, 0, 44]], {"hop": 0.0, "land": 0.24, "legs": [[78, -6], [14, -16]]}],
	"roar": [[[24, 0, 0], [-20, 0, 34], 0, [-20, 0, 34]], [[-32, 0, 0], [-36, 0, 60], 0, [-36, 0, 60]], {"land": 0.12, "step": 0.2, "legs": [[0, 0], [24, -24]]}],
	# thrown to a place
	"lob": [[[-14, -34, 0], [30, 0, 18], -20, [-48, 0, 12]], [[10, 26, 0], [18, 0, 24], -20, [134, 8, 0]], {"dip": 0.14, "hop": 0.08}],
	"lob_over": [[[16, 30, 0], [24, 0, 16], -10, [188, 0, 14]], [[-22, -24, 0], [10, 0, 28], -20, [70, 12, 0]], {"step": 0.2, "land": 0.08}],
	"call_down": [[[14, -12, 0], [30, 0, 18], 0, [176, 0, 8]], [[-22, 14, 0], [18, 0, 28], 0, [60, 12, 0]], {"hop": 0.06, "land": 0.14}],
	"beckon": [[[-30, 0, 0], [22, 0, 16], -30, [28, 12, 12]], [[14, 0, 0], [40, 0, 34], -20, [136, -10, 22]], {"dip": 0.26, "hop": 0.1}],
	"point": [[[2, 34, 0], [60, 50, 0], -60, [10, 0, 18]], [[-12, -22, 0], [94, -8, 0], -92, [-24, 0, 26]], {"step": 0.12}],
	# laid on the floor
	"plant": [[[10, 0, 0], [128, 0, 14], 20, [96, 0, 14]], [[-34, 0, 0], [40, 12, 12], -60, [54, 12, 0]], {"land": 0.3, "legs": [[10, -6], [62, -54]]}],
	"draw_ring": [[[-4, 52, 0], [30, 0, 14], 0, [80, 84, 0]], [[-18, -44, 0], [22, 0, 24], 0, [66, -76, 14]], {"dip": 0.1, "land": 0.14}],
	"spread_out": [[[-12, 0, 0], [70, 40, 0], -30, [70, 40, 0]], [[-20, 0, 0], [58, -60, 26], -50, [58, -60, 26]], {"land": 0.18}],
	# for oneself
	"gather": [[[12, 0, 0], [98, -64, 32], 0, [98, -64, 32]], [[-14, 0, 0], [72, 44, 0], 0, [72, 44, 0]], {"hop": 0.06, "land": 0.08}],
	"hold_high": [[[-16, -18, 0], [18, -10, 22], -60, [18, 0, 18]], [[14, 12, 0], [174, 4, 8], 0, [-22, 0, 38]], {"dip": 0.2, "hop": 0.2}],
	"brace": [[[8, 16, 0], [60, 30, 0], -10, [60, 30, 0]], [[-20, -26, 0], [88, 56, 0], -14, [78, 52, 0]], {"land": 0.2, "legs": [[0, 0], [30, -26]]}],
	"shroud": [[[20, -44, 0], [168, -16, 30], 10, [110, 84, 0]], [[-24, 34, 0], [96, 40, 0], 60, [112, -70, 34]], {"dip": 0.05, "hop": 0.26, "land": 0.42, "legs": [[34, -8], [28, -36]]}],
	"cast_line": [[[10, -62, 0], [40, -70, 20], -30, [128, -36, 10]], [[-22, 48, 0], [30, 0, 30], -40, [96, 22, 0]], {"dip": 0.08, "step": 0.3, "land": 0.08, "legs": [[16, -16], [-30, 36]]}],
	"wave_off": [[[4, 30, 0], [40, 0, 14], 0, [92, 78, 0]], [[-4, -30, 0], [20, 0, 24], 0, [90, -62, 14]], {"step": -0.12}],
	# somebody else is called
	"whistle": [[[14, 0, 0], [24, 0, 14], 0, [122, 58, 0]], [[-12, -26, 0], [16, 0, 26], 0, [98, -42, 12]], {"dip": 0.05, "step": 0.1}],
	"summon": [[[-26, 0, 0], [30, 20, 10], -40, [30, 20, 10]], [[16, 0, 0], [120, -40, 20], -20, [156, -10, 14]], {"dip": 0.24, "hop": 0.14}],
	"pull": [[[-22, 0, 0], [96, -6, 0], -60, [96, -6, 0]], [[20, 0, 0], [44, 30, 0], -20, [44, 30, 0]], {"step": -0.3, "legs": [[24, -20], [-14, 20]]}],
	# on the move
	"ride": [[[-4, 0, 0], [40, 10, 6], -30, [58, 20, 0]], [[-12, 0, 0], [70, 0, 14], -60, [62, 24, 0]], {"legs": [[62, 62], [74, 74]]}],   # in the saddle, one hand on the reins
	"couch": [[[-2, -30, 0], [10, 0, 14], -80, [58, 24, 0]], [[-20, -16, 0], [34, 0, 4], -94, [60, 26, 0]], {"legs": [[62, 62], [76, 76]]}],   # a lance under the arm
	"stand": [[[4, 30, 0], [30, 0, 18], -10, [20, 0, 30]], [[-8, 34, 0], [52, -10, 24], -20, [16, 0, 44]], {"legs": [[14, -14], [18, -18]]}],   # feet apart on something that carries them
	"dance": [[[-6, 50, 0], [150, 0, 24], 0, [40, 0, 40]], [[6, -50, 0], [166, 0, 34], 0, [80, -60, 30]], {"dip": 0.1, "hop": 0.22, "legs": [[30, -10], [-24, 34]]}],
	"shoulder": [[[-10, -40, 0], [20, 30, 0], -10, [30, 40, 0]], [[-30, 44, 0], [58, 60, 0], -10, [-30, 0, 24]], {"dip": 0.2, "legs": [[10, -10], [-40, 46]]}],
	"slide": [[[6, 20, 0], [30, 0, 24], -10, [30, 0, 24]], [[16, 26, 0], [64, -30, 40], -20, [-24, 0, 44]], {"dip": 0.1, "land": 0.16, "legs": [[20, -10], [40, -30]]}],
	"sprint": [[[-14, 0, 0], [50, 0, 6], -20, [-50, 0, 6]], [[-26, 0, 0], [-58, 0, 10], -60, [62, 0, 6]], {"legs": [[-34, 40], [44, -46]]}],
	"glide": [[[0, 0, 0], [30, 0, 40], 0, [30, 0, 40]], [[-16, 0, 0], [20, 0, 74], 0, [20, 0, 74]], {"dip": 0.05, "hop": 0.1, "legs": [[-10, -6], [-26, -18]]}],
	"dive": [[[6, 0, 0], [40, 0, 18], -20, [40, 0, 18]], [[-34, 0, 0], [-46, 0, 26], -70, [-46, 0, 26]], {"dip": 0.12, "legs": [[0, 0], [44, -40]]}],
	"vault": [[[-24, 0, 0], [-34, 0, 20], -20, [-34, 0, 20]], [[-8, 0, 0], [110, -10, 40], -30, [110, -10, 40]], {"dip": 0.24, "legs": [[20, 20], [60, 34]]}],
	"fade": [[[-10, 24, 0], [70, 60, 0], -20, [96, 70, 0]], [[8, -40, 0], [60, -50, 40], -40, [84, -50, 30]], {"dip": 0.16}],
	# through the air
	"roll": [[[-30, 0, 0], [40, 20, 0], -20, [40, 20, 0]], [[-46, 0, 0], [70, 40, 0], -60, [70, 40, 0]], {"dip": 0.26, "legs": [[20, 20], [92, 92]]}],
	"cork": [[[0, -40, 0], [30, 20, 10], -10, [30, 20, 10]], [[6, 0, 0], [86, 0, 70], -20, [86, 0, 70]], {"dip": 0.18, "legs": [[10, -10], [-12, 26]]}],
	"nosedive": [[[14, 0, 0], [150, 0, 20], 0, [150, 0, 20]], [[-26, 0, 0], [-40, 0, 34], 0, [-40, 0, 34]], {"dip": 0.2, "legs": [[0, 0], [-16, -20]]}],
	"hammerfall": [[[-20, 0, 0], [-30, 0, 10], -20, [-30, 0, 10]], [[20, 0, 0], [186, 14, 0], 30, [186, 14, 0]], {"dip": 0.28, "legs": [[20, 20], [-34, -44]]}],
	"kick": [[[-14, 20, 0], [50, 0, 20], -20, [-30, 0, 20]], [[26, -20, 0], [-30, 0, 40], -10, [80, 0, 40]], {"dip": 0.22, "legs": [[10, -10], [96, -26]]}],
	"pounce": [[[-46, 0, 0], [-30, 0, 24], -10, [-30, 0, 24]], [[-30, 0, 0], [140, -10, 22], -60, [140, -10, 22]], {"dip": 0.3, "legs": [[60, -30], [-40, -50]]}],
	"knees": [[[-16, 0, 0], [30, 0, 10], -10, [30, 0, 10]], [[-6, 0, 0], [66, 30, 0], -30, [66, 30, 0]], {"dip": 0.3, "legs": [[30, 30], [96, 96]]}],
	"stamp_up": [[[-24, 0, 0], [40, 0, 30], -10, [40, 0, 30]], [[12, 0, 0], [150, 0, 46], 0, [150, 0, 46]], {"dip": 0.3, "legs": [[20, 20], [78, -14]]}],
	"swing_on": [[[-10, 20, 0], [60, 0, 10], -10, [150, 0, 0]], [[16, -16, 0], [20, 0, 40], -10, [184, 0, 0]], {"dip": 0.14, "legs": [[0, 0], [44, 14]]}],
	"jet": [[[-20, 0, 0], [20, 0, 30], 0, [20, 0, 30]], [[-10, 0, 0], [-24, 0, 18], 0, [-24, 0, 18]], {"dip": 0.34, "legs": [[30, 30], [-4, -4]]}],
	"perched": [[[0, 0, 0], [50, 10, 0], -20, [50, 10, 0]], [[-8, 0, 0], [86, 10, 10], -40, [60, 30, 0]], {"legs": [[40, 40], [84, 84]]}],
	# gone, and there again
	"snap": [[[0, 24, 0], [30, 0, 14], 0, [120, 0, 10]], [[6, -20, 0], [20, 0, 24], 0, [166, 0, 30]], {"dip": 0.05}],
	"sink": [[[-10, 0, 0], [60, 30, 0], -20, [60, 30, 0]], [[-30, 0, 0], [20, 0, 34], -10, [20, 0, 34]], {"dip": 0.4, "land": 0.3, "legs": [[30, 30], [50, -30]]}],
	"twirl": [[[0, -70, 0], [60, 60, 0], -10, [60, 60, 0]], [[4, 70, 0], [70, -40, 50], -10, [110, -40, 30]], {"dip": 0.08, "hop": 0.16, "legs": [[0, 0], [20, -20]]}],
	"stride": [[[4, 0, 0], [30, 0, 10], -10, [30, 0, 10]], [[-10, 14, 0], [-30, 0, 12], -10, [84, 0, 10]], {"step": 0.3, "legs": [[-20, 20], [44, -36]]}],
	"part": [[[0, 0, 0], [92, 50, 0], -30, [92, 50, 0]], [[6, 0, 0], [92, -56, 10], -30, [92, -56, 10]], {"step": 0.2, "legs": [[0, 0], [26, -20]]}],
	# more ways to send something off
	"underhand": [[[4, -24, 0], [-56, 0, 14], 0, [40, 20, 0]], [[14, 24, 0], [108, 0, 10], -60, [-30, 0, 24]], {"dip": 0.12, "step": 0.16}],
	"backhand": [[[-4, 50, 0], [84, 74, 0], -40, [30, 0, 14]], [[2, -40, 0], [92, -58, 10], -80, [-20, 0, 34]], {"dip": 0.06, "step": 0.18}],
	"two_up": [[[22, 0, 0], [178, 10, 0], 10, [178, 10, 0]], [[-32, 0, 0], [74, 14, 0], -80, [74, 14, 0]], {"step": 0.2, "hop": 0.08}],
	"blow_off": [[[8, 0, 0], [30, 0, 14], 0, [128, 40, 0]], [[-20, 0, 0], [10, 0, 24], 0, [92, 6, 10]], {"step": 0.12}],
	"aimed": [[[0, -56, 0], [92, 10, 0], -80, [80, 60, 0]], [[-6, -62, 0], [94, 0, 0], -92, [40, -40, 40]], {"step": -0.1, "legs": [[14, -14], [18, -18]]}],
	# waiting for a blow: everybody has their own way of asking for it
	"arms_wide": [[[6, 0, 0], [40, 40, 0], -20, [40, 40, 0]], [[20, 0, 0], [70, -40, 62], -10, [70, -40, 62]], {"land": 0.08, "legs": [[0, 0], [18, -18]]}],
	"crossed": [[[4, 0, 0], [60, 10, 20], -30, [60, 10, 20]], [[-8, 0, 0], [96, 66, 0], -60, [100, 70, 0]], {"legs": [[0, 0], [14, -14]]}],
	"parry": [[[6, 34, 0], [40, -20, 20], -20, [30, 0, 10]], [[-10, -36, 0], [112, 58, 0], -70, [-26, 0, 34]], {"land": 0.14, "legs": [[10, -10], [32, -28]]}],
	"overhead": [[[-10, 0, 0], [60, 40, 0], -20, [60, 40, 0]], [[8, 0, 0], [158, 40, 0], -50, [158, 40, 0]], {"land": 0.16, "legs": [[0, 0], [24, -24]]}],
	"crouched": [[[-6, 10, 0], [40, 10, 10], -10, [40, 10, 10]], [[-44, 24, 0], [18, 0, 46], -30, [52, 20, 0]], {"land": 0.34, "legs": [[0, 0], [58, -42]]}],
	"still": [[[0, 0, 0], [50, 40, 0], -30, [50, 40, 0]], [[-6, 0, 0], [74, 52, 0], -84, [74, 52, 0]], {}],
	"turned": [[[0, -30, 0], [30, 0, 14], 0, [30, 0, 14]], [[10, 74, 0], [-22, 0, 24], -30, [84, -40, 0]], {"legs": [[0, 0], [16, -22]]}],
	"dared": [[[8, 20, 0], [30, 0, 20], 0, [60, 0, 10]], [[14, -28, 0], [-20, 0, 40], -10, [104, -10, 16]], {"legs": [[0, 0], [26, -14]]}],
	"kneel_down": [[[-10, 0, 0], [40, 10, 0], -20, [40, 10, 0]], [[-26, -12, 0], [96, 34, 0], -60, [30, 40, 0]], {"land": 0.42, "legs": [[0, 0], [82, -30]]}],
	"cower": [[[0, 0, 0], [60, 30, 0], -20, [60, 30, 0]], [[-30, 0, 0], [128, 52, 0], -96, [128, 52, 0]], {"land": 0.2, "legs": [[0, 0], [20, -12]]}],
	# the main attack's cousins, for shots
	"heave": [[[18, -40, 0], [172, -24, 14], -20, [80, 20, 0]], [[-30, 38, 0], [72, 16, 0], -98, [-44, 0, 28]], {"step": 0.25, "land": 0.1, "legs": [[14, -14], [-28, 34]]}],
	"sling": [[[2, -66, 0], [50, -84, 14], -40, [50, 40, 0]], [[-14, 46, 0], [88, 44, 0], -90, [-30, 0, 36]], {"dip": 0.1, "step": 0.15}],
	"push_out": [[[10, 0, 0], [50, 30, 0], -20, [50, 30, 0]], [[-24, 0, 0], [92, 4, 0], -84, [92, 4, 0]], {"dip": 0.08, "step": 0.22}]}
## Which gestures suit what an ability does; a champion's own number picks among them, and no kit uses one twice while there is another
const FITS := {"heal": ["offer", "bloom", "breathe"], "guard": ["ward", "bless", "shelter"], "blast": ["burst", "stomp", "roar", "whirl"], "hush": ["bloom", "spread_out", "shelter", "bless"], "lob": ["lob", "call_down", "beckon", "lob_over", "point"],
	"zone": ["plant", "draw_ring", "beckon", "spread_out", "point"], "self": ["gather", "hold_high", "brace", "wave_off"], "counter": ["brace", "wave_off"], "call": ["whistle", "summon"], "pull": ["pull"], "dash": ["dive", "sprint", "shoulder", "slide"], "leap": ["vault", "glide"], "blink": ["fade", "twirl", "stride"], "shot": ["heave", "sling", "push_out", "underhand", "backhand", "two_up", "aimed", "blow_off"], "great": ["hold_high", "burst", "summon", "beckon"]}
## Picked by hand, where the gesture is the character
const OWN := {"persephone": {"m2": "offer", "q": "ward", "e": "beckon", "r": "draw_ring", "ex1": "bloom", "ex2": "plant", "f": "summon"}, "thor": {"f": "hold_high", "m2": "brace"}, "zeus": {"e": "call_down", "f": "hold_high"}, "charon": {"m2": "breathe"},
	"poseidon": {"f": "beckon"}, "geb": {"f": "stomp", "e": "plant"}, "polyphemus": {"m2": "stomp"}, "calliope": {"m2": "bless"}, "siren": {"f": "bloom"}, "medusa": {"f": "roar"}, "fafnir": {"f": "roar"}, "tiamat": {"f": "roar"}, "hecate": {"f": "summon"}, "baba_yaga": {"f": "whistle"}, "hades": {"m2": "cast_line", "q": "shroud", "f": "whistle"},
	"khione": {"m2": "breathe"}, "hyacinthus": {"f": "call_down"}, "sequana": {"m2": "offer"}, "heimdall": {"f": "hold_high"}, "wukong": {"m2": "whistle"},
	"arthur": {"f": "hold_high", "m2": "brace", "q": "sling", "e": "call_down"}, "galahad": {"m2": "brace", "r": "bless", "f": "summon"}, "merlin": {"m2": "summon", "q": "call_down", "e": "beckon"}, "morgan": {"m2": "shroud"}, "gawain": {"m2": "brace"},
	"guinevere": {"m2": "offer", "q": "wave_off", "e": "bless", "r": "plant"}, "lakapati": {"m2": "offer", "q": "cast_line", "e": "spread_out", "r": "bloom"}, "bastet": {"e": "wave_off"},
	"cu_chulainn": {"m2": "brace", "q": "sling", "e": "spread_out", "f": "hold_high"}, "riastrad": {"m2": "brace", "e": "hold_high", "q": "wave_off", "f": "sling"},
	"dionysus": {"m2": "summon", "q": "sling", "e": "beckon", "r": "hold_high", "ex1": "wave_off", "f": "spread_out"}, "caeneus": {"m2": "brace", "q": "sling", "e": "stomp", "r": "roar", "ex1": "sling", "f": "hold_high"},
	"gilgamesh": {"m2": "brace", "q": "call_down", "e": "hold_high", "r": "roar", "ex2": "offer", "f": "plant"}, "enkidu": {"m2": "ward", "q": "cast_line", "r": "sling", "ex1": "stomp", "ex2": "whistle", "f": "roar"},
	"zephyrus": {"m2": "spread_out", "q": "breathe", "e": "bloom", "r": "whistle", "ex2": "beckon", "f": "draw_ring"}, "antinous": {"m2": "shroud", "q": "sling", "e": "call_down", "r": "offer", "ex1": "whistle", "f": "summon"},
	"hermaphroditus": {"m2": "shroud", "q": "beckon", "e": "summon", "r": "spread_out", "ex1": "beckon", "ex2": "summon", "f": "draw_ring"}, "ganymede": {"m2": "offer", "q": "whistle", "e": "wave_off", "r": "hold_high", "ex1": "whistle", "f": "call_down"},
	"tiresias": {"m2": "bless", "q": "summon", "e": "draw_ring", "r": "ward", "ex2": "offer", "f": "plant"}, "asushunamir": {"m2": "offer", "q": "spread_out", "e": "hold_high", "r": "bless", "ex1": "sling", "f": "bloom"},
}
const BACK := 0.5                # seconds from the release to standing easy again
static var picked := {}; static var made := {}

static func kind(a: Dictionary, slot: String) -> String:
	if a.has("riposte"): return "counter"
	match a.kind:
		"friend": return "heal" if a.has("heal") else "guard"
		"nova": return "great" if slot == "f" and not a.has("dmg") else ("blast" if a.has("dmg") or a.has("fx") else "hush")
		"lob": return "lob"
		"zone": return "zone"
		"shot", "chain", "sweep", "swap": return "shot"
		"dash", "stead", "join": return "dash"
		"leap": return "leap"
		"blink", "seed": return "blink"
		"fetch", "recall", "harvest": return "pull"
		"call", "muster": return "call"
		"swing": return "swing"
	return "great" if slot == "f" else "self"

static func of(hero: String, slot: String) -> String:   # the name of a gesture here, or of a blow in chains.gd
	if not picked.has(hero): picked[hero] = _pick(hero)
	return picked[hero].get(slot, "gather")
const MOVES := {"arthur": {"space": "ride", "ex2": "ride"}, "lancelot": {"space": "couch"}, "gawain": {"space": "ride"}, "galahad": {"space": "ride", "ex2": "stand"}, "heimdall": {"space": "ride"}, "thor": {"space": "stand"}, "dionysus": {"space": "ride"},
	"poseidon": {"space": "ride"}, "ra": {"space": "stand"}, "zephyrus": {"space": "stand"}, "wukong": {"space": "stand", "ex2": "stand"}, "guinevere": {"space": "dance"}, "xochipilli": {"space": "dance"}, "enkidu": {"space": "sprint"}, "atalanta": {"space": "sprint", "ex2": "sprint"}, "achilles": {"space": "sprint"},
	"caeneus": {"space": "shoulder"}, "asag": {"space": "shoulder"}, "skadi": {"space": "slide", "ex2": "slide"}, "medusa": {"space": "slide", "ex2": "slide"}, "fafnir": {"space": "slide"}, "hyacinthus": {"space": "glide", "ex2": "glide"}, "khione": {"space": "glide"}, "ne_zha": {"space": "slide", "ex2": "slide"}, "siren": {"space": "dive"}, "antinous": {"space": "dive"},
	"barbatos": {"space": "slide"}, "patroclus": {"space": "shoulder", "ex2": "vault"}, "chang_e": {"space": "glide"}, "khepri": {"space": "glide"}, "mordred": {"ex2": "shoulder"}}   # how they get about: no two of a kind move alike
const WAITS := {"asag": {"m2": "crouched"}, "fafnir": {"ex2": "arms_wide"}, "xiuhtecuhtli": {"m2": "crossed"}, "raijin": {"m2": "overhead"}, "xochipilli": {"m2": "turned"}, "wukong": {"m2": "dared"}, "uriel": {"m2": "parry"}, "itztlacoliuhqui": {"m2": "still"}, "dullahan": {"m2": "overhead"}, "lilith": {"r": "dared"}, "mephisto": {"m2": "turned"}, "zurvan": {"m2": "still"}, "hades": {"q": "arms_wide"}, "poseidon": {"ex2": "overhead"}, "camazotz": {"m2": "crossed"}, "atalanta": {"m2": "crouched"}, "medusa": {"m2": "cower"}, "hun_batz": {"m2": "dared"}, "pythia": {"ex1": "still"}, "patroclus": {"m2": "kneel_down"}, "ne_zha": {"m2": "still"}, "set": {"m2": "crossed"}, "loki": {"m2": "arms_wide"}, "thor": {"m2": "crossed"}, "arthur": {"m2": "parry"}, "galahad": {"m2": "kneel_down"}, "lancelot": {"m2": "dared"}, "mordred": {"m2": "arms_wide"}, "gawain": {"m2": "kneel_down"}, "cu_chulainn": {"m2": "crouched"}, "riastrad": {"m2": "arms_wide"}, "morgan": {"m2": "turned"}, "dionysus": {"m2": "overhead"}, "caeneus": {"m2": "still"}, "gilgamesh": {"m2": "crossed"}}   # how they wait for a blow
const LEAPS := {"raijin": {"space": "roll", "ex2": "cork"}, "xochipilli": {"ex2": "cork"}, "uriel": {"space": "nosedive", "ex2": "hammerfall"}, "itzpapalotl": {"space": "glide"}, "tuer_shen": {"space": "knees"}, "hades": {"space": "hammerfall", "ex2": "stamp_up"}, "achilles": {"ex2": "vault"}, "polyphemus": {"space": "stamp_up"}, "camazotz": {"ex2": "nosedive"}, "hun_batz": {"space": "swing_on", "ex2": "roll"}, "hou_yi": {"space": "kick"}, "set": {"ex2": "pounce"}, "horus": {"ex2": "nosedive"}, "thor": {"ex2": "hammerfall"}, "quetzalcoatl": {"space": "cork"}, "hephaestus": {"space": "jet"}, "arachne": {"space": "swing_on"}, "baba_yaga": {"space": "perched"}, "lancelot": {"ex2": "hammerfall"}, "cu_chulainn": {"space": "roll", "ex2": "kick"}, "riastrad": {"space": "pounce", "ex2": "hammerfall"}, "dionysus": {"ex2": "roll"}, "gilgamesh": {"space": "kick"}, "ganymede": {"space": "swing_on"}, "geb": {"space": "sink"}, "thoth": {"space": "snap", "ex2": "part"}, "mephisto": {"space": "sink"}, "ishtar": {"space": "part", "ex2": "stride"}, "tiamat": {"space": "nosedive"}, "persephone": {"space": "twirl"}, "zeus": {"space": "stride"}, "pythia": {"space": "part"}, "loki": {"space": "twirl", "ex2": "snap"}, "hecate": {"space": "part"}, "morana": {"space": "twirl"}, "calliope": {"space": "stride"}, "mordred": {"space": "sink"}, "morgan": {"space": "fade", "ex2": "stride"}, "hermaphroditus": {"space": "stride"}, "asushunamir": {"space": "part"}}   # through the air, and through nothing
const TURNS := {"roll": Vector2(-1, 0), "cork": Vector2(0, 2), "nosedive": Vector2(-0.24, 0)}   # how often the whole body goes over and round on the way
static func _pick(hero: String) -> Dictionary:
	var out: Dictionary = OWN.get(hero, {}).duplicate(); out.merge(MOVES.get(hero, {}), true); out.merge(WAITS.get(hero, {}), true); out.merge(LEAPS.get(hero, {}), true); var kit: Dictionary = Heroes.DATA[hero]; var n := Heroes.ORDER.find(hero); var blows: Array = Chains.OF.get(hero, [])
	for s in ["m2", "q", "e", "r", "ex1", "ex2", "f", "space"]:
		if out.has(s) or not kit.has(s): continue
		var a: Dictionary = kit[s]; var k := kind(a, s)
		if k == "swing":
			if float(a.get("cone", 90)) > 300.0: out[s] = "spin"
			elif a.has("push"): out[s] = "bash" if not out.values().has("bash") else "push_out"
			elif Chains.fights(hero): out[s] = blows[(blows.size() - 1 + out.size()) % blows.size()]
			else: out[s] = "sling"
			continue
		var fit: Array = FITS[k]
		for i in fit.size():
			var g: String = fit[(n + i) % fit.size()]
			if not out.values().has(g) or i == fit.size() - 1: out[s] = g; break
	return out

static func knows(g: String) -> bool: return ALL.has(g) or Chains.THROWS.has(g) or Chains.POSES.has(g)
static func weight(g: String) -> Dictionary: return ALL[g][2] if ALL.has(g) else {}

## One second is one second here: `cast` until it is let go, `hold` for as long as it goes on (with a beat every `beat`), and then the way back.
static func clip(g: String, cast: float, hold: float, beat: float, where: Dictionary, left: bool) -> Animation:
	var robe := where.has("robe"); var bow := 0.45 if robe else (1.0 if where.has("leg_right") else 0.5)   # a gown is all one piece: bend it far and its hem goes through the floor
	var an := Animation.new(); an.length = cast + hold + BACK; var hand := -1.0 if left else 1.0; var tr := {}
	var back: Array; var go: Array; var legs: Array = weight(g).get("legs", [[0, 0], [0, 0]]) if not robe else [[4, -4], [-6, 6]]   # small steps under a long robe
	if ALL.has(g): back = ALL[g][0]; go = ALL[g][1]
	elif Chains.THROWS.has(g): back = Chains.THROWS[g][0]; go = Chains.THROWS[g][1]
	else: back = Chains.POSES[g][1][1]; go = Chains.POSES[g][3][1]
	for limb in ["body", "head", "arm_right", "arm_left", "weapon", "leg_right", "leg_left"]:
		if where.has(limb): tr[limb] = an.add_track(Animation.TYPE_ROTATION_3D); an.track_set_path(tr[limb], where[limb]); an.track_set_interpolation_type(tr[limb], Animation.INTERPOLATION_CUBIC)
	var put := func(limb: String, t: float, q: Quaternion): if tr.has(limb): an.rotation_track_insert_key(tr[limb], clampf(t, 0.0, an.length), q)
	var mine := "arm_left" if left else "arm_right"; var other := "arm_right" if left else "arm_left"
	var keys := []   # when, pose, legs
	var full := clampf(cast / 0.28, 0.0, 1.0); var hit := maxf(cast + 0.03 * (1.0 - full), 0.09)   # a short wind-up is a small one, and the release always takes long enough to be seen
	if cast > 0.05: var wound: Array = Chains._mix(Chains.REST, back, lerpf(0.3, 1.0, full)); keys = [[0.0, Chains.REST, [0, 0]], [minf(cast * 0.62, hit - 0.085), wound, legs[0]], [hit - maxf(cast * 0.2, 0.07), Chains._mix(wound, go, 0.08), legs[0]]]
	else: keys = [[0.0, Chains._mix(Chains.REST, back, 0.35), legs[0]]]   # it has happened already: straight to the release
	keys.append([hit, go, legs[1]])
	if hold > 0.0:
		var t := beat * 0.5
		while t < hold: keys.append([hit + t, Chains._mix(back, go, 0.72), legs[1]]); keys.append([hit + minf(t + beat * 0.5, hold), go, legs[1]]); t += beat
	var end := hit + hold
	keys.append_array([[end + 0.09, Chains._mix(back, go, 1.08), legs[1]], [end + 0.24, Chains._mix(Chains.REST, go, 0.62), [legs[1][0] * 0.5, legs[1][1] * 0.5]], [end + 0.36, Chains._mix(Chains.REST, go, 0.2), [0, 0]], [an.length, Chains.REST, [0, 0]]])
	for i in keys.size():
		var t: float = keys[i][0]; var p: Array = keys[i][1]; var b: Array = p[0]; var arm: Array = p[1]; var off: Array = p[3]; var last := i == keys.size() - 1
		var late := 0.0 if i == 0 or last else 1.0   # the body leads, the arms follow, the weapon comes last
		put.call("body", t - 0.025 * late, Quaternion.from_euler(Vector3(deg_to_rad(b[0] * bow), deg_to_rad(b[1] * hand), deg_to_rad(b[2] * hand)))); put.call("head", t, Quaternion.from_euler(Vector3(deg_to_rad(b[0] * (0.4 - bow)), deg_to_rad(clampf(-b[1] * hand * 0.7, -40, 40)), 0)))
		put.call(mine, t, Chains._q(arm[0], arm[1], arm[2], hand)); put.call(other, t + 0.012 * late, Chains._q(off[0], off[1], off[2], -hand)); put.call("weapon", t + 0.02 * late, Quaternion(Vector3.RIGHT, deg_to_rad(float(p[2]) - arm[0])))
		put.call("leg_right", t, Quaternion(Vector3.RIGHT, deg_to_rad(keys[i][2][0]))); put.call("leg_left", t, Quaternion(Vector3.RIGHT, deg_to_rad(keys[i][2][1])))
	return an

static func sway(g: String, t: float, cast: float, hold: float) -> Vector2:   # how far the whole body is up and forward, t seconds in
	var w := weight(g)
	if w.is_empty(): return Vector2.ZERO
	var hit := maxf(cast, 0.09); var wind := smoothstep(0.0, hit * 0.62, t) * (1.0 - smoothstep(hit * 0.8, hit + 0.04, t)) if cast > 0.05 else 0.0
	var out := smoothstep(hit - 0.05, hit + 0.06, t) * (1.0 - smoothstep(hit + hold + 0.12, hit + hold + 0.42, t)); var up := sin(clampf((t - hit + 0.04) / 0.34, 0, 1) * PI)
	return Vector2(-wind * float(w.get("dip", 0.0)) - out * float(w.get("land", 0.0)) + up * float(w.get("hop", 0.0)), out * float(w.get("step", 0.0)) - wind * float(w.get("step", 0.0)) * 0.35)
