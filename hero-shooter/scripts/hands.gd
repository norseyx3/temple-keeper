class_name Hands
extends Node3D
## Your own arms in first person. Every movement is a target that springs chase, so nothing starts or stops dead.
# where the hands sit for each model: [arm tilt, weapon tilt, offset, left arm always in view, how far down the shaft slides through the hand]
const HOLD := {
	"zeus": [78, -28, Vector3(0.48, -0.52, -0.78), false, 0.06], "poseidon": [60, -52, Vector3(0.48, -0.47, -0.66), false, 0.3], "hades": [60, -52, Vector3(0.48, -0.47, -0.66), false, 0.17],
	"achilles": [72, -80, Vector3(0.4, -0.44, -0.6), true], "atalanta": [80, 0, Vector3(0.42, -0.46, -0.8), true], "pythia": [62, -40, Vector3(0.46, -0.49, -0.75), false, 0.22],
	"polyphemus": [66, -38, Vector3(0.72, -0.8, -0.95), false], "medusa": [84, 0, Vector3(0.36, -0.42, -0.62), true], "siren": [78, 0, Vector3(0.3, -0.46, -0.75), true],
	"hyacinthus": [68, 0, Vector3(0.46, -0.44, -0.8), false], "hun_batz": [68, -42, Vector3(0.44, -0.46, -0.72), false], "persephone": [62, -40, Vector3(0.46, -0.47, -0.75), false, 0.2], "ah_puch": [62, -40, Vector3(0.46, -0.47, -0.75), false, 0.2], "camazotz": [70, -36, Vector3(0.42, -0.46, -0.7), true],
	"chang_e": [68, 0, Vector3(0.44, -0.44, -0.78), false], "hou_yi": [80, 0, Vector3(0.56, -0.46, -0.8), true], "patroclus": [72, -80, Vector3(0.4, -0.44, -0.6), true],
	"hephaestus": [70, -36, Vector3(0.56, -0.62, -0.85), false], "ne_zha": [70, -78, Vector3(0.4, -0.44, -0.62), false], "set": [62, -40, Vector3(0.46, -0.49, -0.75), false, 0.24],
	"ra": [62, -36, Vector3(0.46, -0.49, -0.78), false, 0.2], "freya": [64, -40, Vector3(0.46, -0.48, -0.74), false, 0.2], "loki": [74, 0, Vector3(0.34, -0.4, -0.62), true],
	"thor": [70, -34, Vector3(0.56, -0.62, -0.85), false], "horus": [64, -62, Vector3(0.45, -0.46, -0.68), true, 0.1], "khepri": [62, -40, Vector3(0.46, -0.47, -0.75), false, 0.2],
	"arachne": [64, -40, Vector3(0.46, -0.54, -0.72), true], "xochipilli": [62, -40, Vector3(0.46, -0.47, -0.75), false, 0.2], "charon": [60, -44, Vector3(0.46, -0.46, -0.70), false, 0.2],
	"heimdall": [70, -36, Vector3(0.56, -0.62, -0.85), false], "xiuhtecuhtli": [66, -48, Vector3(0.54, -0.58, -0.80), false, 0.2], "sun_wukong": [70, -78, Vector3(0.4, -0.44, -0.62), false], "quetzalcoatl": [62, -40, Vector3(0.46, -0.49, -0.75), false, 0.2]}
# moves: hand -> keys of [when 0..1, right, up, back, tip up, turn left, roll], in metres and degrees. "H" stands for the moment a blow lands
const RELOAD := {"zeus": "re_bolt", "patroclus": "re_quiver", "camazotz": "re_hone", "siren": "re_strum", "hephaestus": "re_beat", "medusa": "re_hiss"}   # how each fills an empty weapon. Everyone else draws the light into the head of a staff
const MOVES := {
	"re_charm": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.18, -0.1, -0.04, 0.08, -10, 12, 20], [0.46, -0.17, 0.0, 0.1, -4, 18, 30], [0.72, -0.15, 0.05, 0.08, 3, 16, 25], [0.86, 0.02, 0.05, -0.14, -14, -4, -6], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.2, 0.05, -0.02, 0.02, 6, -8, 0], [0.42, 0.12, 0.05, -0.02, 14, -12, -14], [0.58, 0.14, 0.09, -0.04, 18, -8, 10], [0.72, 0.11, 0.1, -0.04, 18, -12, -10], [0.86, 0.02, 0.03, -0.06, 4, 0, 0], [1, 0, 0, 0, 0, 0, 0]]},
	"re_bolt": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.2, -0.06, 0.3, 0.04, 44, 6, -4], [0.46, -0.09, 0.37, 0.0, 52, 8, -6], [0.56, -0.08, 0.3, 0.05, 42, 8, -4], [0.74, -0.06, 0.27, 0.03, 36, 6, -3], [0.9, 0.0, -0.03, -0.03, -5, 0, 0], [1, 0, 0, 0, 0, 0, 0]]},
	"re_quiver": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.2, 0.16, 0.26, 0.24, 40, -20, -10], [0.42, 0.22, 0.4, 0.42, 74, -26, -14], [0.66, 0.1, 0.2, 0.1, 30, -12, -6], [0.84, -0.03, 0.0, -0.12, -8, 4, 3], [1, 0, 0, 0, 0, 0, 0]]},
	"re_hone": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.16, -0.16, 0.05, 0.04, 6, 30, 34], [0.34, -0.32, 0.12, -0.02, 10, 42, 48], [0.42, -0.18, 0.07, 0.03, 6, 30, 36], [0.6, -0.33, 0.13, -0.02, 10, 43, 50], [0.7, -0.17, 0.06, 0.03, 6, 28, 30], [0.88, 0.02, -0.02, -0.05, -6, -2, -3], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.18, 0.14, 0.08, 0.0, 14, -20, -10], [0.6, 0.17, 0.1, -0.02, 16, -24, -12], [0.88, 0.02, 0.0, 0.0, 3, 0, 0], [1, 0, 0, 0, 0, 0, 0]]},
	"re_strum": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.16, -0.12, 0.18, -0.02, 16, 24, 8], [0.34, -0.3, -0.04, -0.08, -12, 34, 16], [0.5, -0.14, 0.18, -0.02, 16, 26, 8], [0.7, -0.34, -0.06, -0.1, -16, 38, 20], [0.88, -0.02, 0.03, 0.0, 3, 2, 0], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.2, 0.1, 0.06, 0.04, 6, -14, -6], [0.7, 0.13, 0.08, 0.03, 8, -18, -8], [0.88, 0.02, 0.0, 0.0, 0, 0, 0], [1, 0, 0, 0, 0, 0, 0]]},
	"re_beat": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.14, -0.02, 0.22, 0.08, 34, 6, 4], [0.26, -0.2, -0.02, -0.1, -22, 22, 14], [0.4, -0.05, 0.2, 0.06, 30, 10, 6], [0.52, -0.21, -0.03, -0.1, -24, 23, 15], [0.66, -0.04, 0.22, 0.06, 34, 8, 5], [0.78, -0.21, -0.03, -0.1, -25, 23, 15], [0.9, 0.0, 0.03, 0.02, 4, 0, 0], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.16, 0.16, 0.0, -0.04, 14, -20, -20], [0.8, 0.17, 0.01, -0.05, 15, -22, -22], [1, 0, 0, 0, 0, 0, 0]]},
	"re_hiss": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.2, 0.06, 0.1, 0.06, 16, -12, -6], [0.55, 0.1, 0.2, -0.02, 30, -18, -10], [0.8, 0.0, 0.04, -0.12, -4, 4, 0], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.2, -0.02, 0.1, 0.06, 16, 12, 6], [0.55, -0.05, 0.2, -0.02, 30, 18, 10], [0.8, 0.03, 0.04, -0.12, -4, -4, 0], [1, 0, 0, 0, 0, 0, 0]]},
	"reel": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.1, 0.05, 0, 0.18, 2, -6, 0], [0.24, -0.14, 0.05, -0.5, -8, 8, 6], [0.42, -0.12, 0.04, -0.44, -6, 8, 6], [0.68, 0.06, 0.02, 0.2, 14, -8, -8], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.24, 0.1, -0.04, 0.04, 0, -6, 0], [0.42, 0.2, 0.08, -0.34, 6, -12, -10], [0.68, 0.1, 0.02, 0.08, 10, -4, 4], [1, 0, 0, 0, 0, 0, 0]]},
	"heave": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.1, -0.06, 0.34, 0.12, 34, 6, 0], [0.26, -0.14, 0.06, -0.46, -20, 10, 6], [0.52, -0.12, -0.16, -0.36, -32, 9, 6], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.1, 0.12, 0.36, 0.06, 32, -6, 0], [0.26, 0.22, 0.12, -0.48, -14, -10, -6], [0.52, 0.18, -0.12, -0.36, -26, -8, -6], [1, 0, 0, 0, 0, 0, 0]]},
	"blow": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.14, 0.06, -0.08, 0.08, -6, -6, -6], [0.72, 0.07, -0.09, 0.1, -6, -7, -7], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.12, 0.3, 0.1, 0.02, 10, -20, 0], [0.26, 0.36, 0.17, 0.08, 22, -30, 0], [0.72, 0.36, 0.18, 0.06, 26, -30, 0], [1, 0, 0, 0, 0, 0, 0]]},
	"pounce": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.12, 0.08, -0.06, 0.2, -8, -12, 0], [0.28, 0.02, 0.18, -0.42, 22, 4, -8], [0.5, -0.2, 0.0, -0.3, -28, 26, 12], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.12, -0.08, -0.06, 0.2, -8, 12, 0], [0.28, 0.02, 0.2, -0.44, 22, -4, 8], [0.5, 0.24, 0.02, -0.3, -28, -26, -12], [1, 0, 0, 0, 0, 0, 0]]},
	"shriek": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.1, -0.12, 0.08, 0.02, 14, 18, 8], [0.26, 0.24, 0.04, -0.06, 4, -30, -18], [0.72, 0.2, 0.04, -0.05, 4, -26, -16], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.1, 0.16, 0.1, 0.02, 14, -18, -8], [0.26, -0.2, 0.06, -0.08, 4, 30, 18], [0.72, -0.16, 0.05, -0.07, 4, 26, 16], [1, 0, 0, 0, 0, 0, 0]]},
	"skim": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.26, 0.08, -0.06, 0.1, -4, -8, -4], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.1, 0.4, 0.06, 0.04, 6, -40, -20], [0.25, 0.12, 0.12, -0.48, 2, 0, -8], [0.52, -0.16, 0.1, -0.26, 4, 26, 10], [1, 0, 0, 0, 0, 0, 0]]},
	"kiss": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.3, 0.05, -0.05, 0.05, -3, -4, -4], [0.62, 0.05, -0.05, 0.05, -3, -4, -4], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.14, 0.16, 0.12, 0.1, 26, -20, 0], [0.3, 0.06, 0.06, -0.2, 14, -8, 6], [0.62, -0.06, 0.05, -0.36, 4, 6, 14], [1, 0, 0, 0, 0, 0, 0]]},
	"hurl": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.1, 0.1, 0.32, 0.2, 40, -8, -8], [0.24, -0.16, 0.14, -0.5, -30, 12, 6], [0.5, -0.3, -0.12, -0.34, -44, 22, 14], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.24, -0.06, -0.06, 0.1, -4, 6, 4], [0.5, -0.05, -0.05, 0.08, -3, 5, 4], [1, 0, 0, 0, 0, 0, 0]]},
	"glare": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.18, -0.12, 0.02, 0.02, 8, 16, 8], [0.36, 0.1, 0.14, -0.14, 20, -14, -16], [0.74, 0.1, 0.15, -0.14, 20, -15, -17], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.18, 0.16, 0.03, 0.02, 8, -16, -8], [0.36, 0.02, 0.18, -0.18, 22, 14, 18], [0.74, 0.01, 0.19, -0.18, 22, 15, 19], [1, 0, 0, 0, 0, 0, 0]]},
	"bash": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.24, 0.1, -0.08, 0.16, -4, -10, -4], [0.5, 0.08, -0.06, 0.12, -3, -8, -3], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.1, 0.06, -0.02, 0.2, 0, -6, 0], [0.22, 0.3, 0.16, -0.5, 6, -14, -8], [0.5, 0.27, 0.13, -0.4, 4, -12, -7], [1, 0, 0, 0, 0, 0, 0]]},
	"call": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.28, 0, 0.3, -0.1, 38, 0, -6], [0.42, 0, 0.32, -0.1, 42, 0, -6], [0.56, -0.14, -0.06, -0.46, -32, 10, 8], [0.78, -0.1, -0.05, -0.36, -25, 8, 6], [1, 0, 0, 0, 0, 0, 0]]},
	"lift": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.24, -0.04, -0.3, -0.14, -24, 8, 14], [0.52, 0, 0.16, -0.2, 20, -3, -12], [0.74, 0, 0.13, -0.16, 16, -2, -9], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.24, 0.12, -0.2, -0.16, -18, 0, -10], [0.52, 0.12, 0.2, -0.26, 22, 0, 16], [0.74, 0.1, 0.17, -0.22, 18, 0, 13], [1, 0, 0, 0, 0, 0, 0]]},
	"reap": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.24, -0.05, 0.05, -0.34, -12, 8, 10], [0.48, 0.06, -0.07, 0.17, 14, -8, -14], [0.74, 0.05, -0.05, 0.13, 11, -6, -11], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.24, 0.16, 0.12, -0.42, -6, -6, -10], [0.48, 0.04, 0.02, 0.08, 24, 0, 24], [0.74, 0.04, 0.02, 0.06, 20, 0, 20], [1, 0, 0, 0, 0, 0, 0]]},
	"veil": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.24, -0.3, 0.05, -0.1, 6, 40, 20], [0.46, 0.2, 0.1, -0.2, 10, -24, -14], [0.74, 0.15, 0.08, -0.16, 8, -18, -10], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.24, 0.34, 0.07, -0.12, 6, -40, -20], [0.46, -0.14, 0.14, -0.22, 10, 24, 14], [0.74, -0.1, 0.12, -0.18, 8, 18, 10], [1, 0, 0, 0, 0, 0, 0]]},
	"drink": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.42, 0.06, -0.07, 0.06, -4, -4, -4], [0.76, 0.06, -0.07, 0.06, -4, -4, -4], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.22, 0.16, 0.06, -0.1, 4, -6, 0], [0.42, 0.32, 0.14, 0.1, 30, -26, 0], [0.76, 0.33, 0.17, 0.13, 46, -28, 0], [1, 0, 0, 0, 0, 0, 0]]},
	"sing": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.22, -0.1, -0.03, 0.05, 4, 16, 8], [0.48, -0.18, 0.01, 0.09, 8, 24, 12], [0.78, -0.17, 0.01, 0.08, 8, 22, 11], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.22, 0.26, 0.08, 0.04, 10, -24, -10], [0.48, 0.02, 0.2, -0.3, 14, 14, 26], [0.78, -0.1, 0.18, -0.28, 12, 26, 36], [1, 0, 0, 0, 0, 0, 0]]},
	"cup": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.18, -0.04, -0.04, 0.08, 6, 8, 0], [0.38, -0.16, 0.12, 0.02, 16, 24, 4], [0.78, -0.15, 0.11, 0.02, 14, 22, 4], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.18, 0.1, 0, 0.08, 6, -8, 0], [0.38, 0.2, 0.2, 0.02, 20, -26, -4], [0.78, 0.19, 0.19, 0.02, 18, -24, -4], [1, 0, 0, 0, 0, 0, 0]]},
	"roll": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.08, 0.06, -0.18, 0.2, -22, 0, 0], [0.24, -0.08, 0.02, -0.42, -14, 5, 0], [0.5, -0.05, 0.07, -0.34, 4, 3, 0], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.08, 0.02, -0.18, 0.2, -20, 0, 0], [0.24, 0.16, 0.06, -0.46, -8, -6, 0], [0.5, 0.14, 0.12, -0.38, 8, -4, 0], [1, 0, 0, 0, 0, 0, 0]]},
	"toss": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.24, 0.06, -0.05, 0.08, -4, -4, -4], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.1, 0.02, -0.3, 0.18, -22, 0, 0], [0.24, 0.2, 0.2, -0.44, 28, -8, 0], [0.5, 0.17, 0.28, -0.32, 38, -6, 0], [1, 0, 0, 0, 0, 0, 0]]},
	"toss_right": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.1, 0.02, -0.3, 0.18, -22, 0, 0], [0.24, -0.14, 0.16, -0.44, 28, 8, 0], [0.5, -0.12, 0.24, -0.32, 38, 6, 0], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.24, -0.05, -0.05, 0.06, -3, 4, 4], [1, 0, 0, 0, 0, 0, 0]]},
	"dash": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.16, 0.08, -0.08, 0.2, -10, -12, -8], [0.5, 0.1, -0.1, 0.24, -14, -14, -10], [0.75, 0.02, 0.02, -0.03, 4, 2, 2], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.16, -0.08, -0.1, 0.2, -10, 12, 8], [0.5, -0.1, -0.12, 0.24, -14, 14, 10], [0.75, -0.02, 0, -0.03, 4, -2, -2], [1, 0, 0, 0, 0, 0, 0]]},
	"leap": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.16, 0.02, -0.18, 0.06, -14, 0, 0], [0.42, 0.04, 0.16, -0.1, 18, -4, -8], [0.7, 0.02, 0.06, -0.02, 6, -2, -3], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.16, -0.02, -0.2, 0.06, -14, 0, 0], [0.42, 0.04, 0.2, -0.16, 22, 4, 8], [0.7, 0, 0.06, -0.04, 6, 2, 3], [1, 0, 0, 0, 0, 0, 0]]},
	"swirl": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.22, -0.18, 0.02, -0.12, 0, 26, 16], [0.5, 0.16, 0.08, -0.1, 6, -22, -18], [0.75, 0.06, 0.03, -0.03, 2, -8, -6], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.22, 0.2, 0.02, -0.1, 0, -26, -16], [0.5, -0.12, 0.1, -0.1, 6, 22, 18], [0.75, -0.04, 0.03, -0.03, 2, 8, 6], [1, 0, 0, 0, 0, 0, 0]]},
	"throw": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.13, -0.1, -0.02, -0.26, -34, 10, 0], [0.32, -0.08, -0.05, -0.2, -30, 9, 0], [0.7, 0.03, 0.05, 0.07, 12, -3, 0], [1, 0, 0, 0, 0, 0, 0]]},
	"thrust": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.13, -0.1, 0.05, -0.34, -12, 6, 8], [0.3, -0.08, 0.04, -0.24, -9, 5, 6], [0.68, 0.02, -0.03, 0.07, 6, -2, -2], [1, 0, 0, 0, 0, 0, 0]]},
	"wave": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.16, -0.16, 0.1, -0.16, -16, 18, 10], [0.38, -0.1, 0.05, -0.12, -12, 14, 8], [0.72, 0.04, -0.02, 0.04, 5, -5, -3], [1, 0, 0, 0, 0, 0, 0]]},
	"fling": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.14, -0.34, 0.08, -0.26, -8, 44, 16], [0.32, -0.38, 0.05, -0.18, -6, 48, 14], [0.66, 0.08, -0.03, 0.08, 4, -14, -6], [1, 0, 0, 0, 0, 0, 0]]},
	"flick": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.12, -0.07, 0.05, -0.2, -26, 14, 14], [0.3, -0.05, 0.02, -0.14, -20, 11, 9], [0.7, 0.02, 0.02, 0.05, 9, -4, -3], [1, 0, 0, 0, 0, 0, 0]]},
	"pluck": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.16, -0.56, 0.2, -0.06, 10, 30, 10], [0.4, -0.46, 0.14, 0.06, 4, 20, -16], [0.72, -0.1, 0.02, 0.02, 0, 5, -4], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.2, 0.04, 0.03, 0.02, 4, 0, 5], [1, 0, 0, 0, 0, 0, 0]]},
	"hiss": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.2, 0.05, 0.05, -0.12, 8, -8, 0], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.2, -0.05, 0.05, -0.12, 8, 8, 0], [1, 0, 0, 0, 0, 0, 0]]},
	"loose": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.18, 0.12, 0.04, 0.2, 12, -14, 0], [0.5, 0.07, 0.02, 0.1, 6, -8, 0], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.16, 0, -0.02, -0.09, -7, 0, -10], [0.5, 0, 0.01, -0.03, 3, 0, 3], [1, 0, 0, 0, 0, 0, 0]]},
	"stab": {"r": [[0, 0, 0, 0, 0, 0, 0], ["W", 0.06, 0.04, 0.26, 4, -6, 0], ["H", -0.16, 0.08, -0.72, -8, 8, 0], ["F", -0.13, 0.06, -0.56, -6, 7, 0], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], ["H", -0.1, -0.05, 0.12, 0, 8, 0], [1, 0, 0, 0, 0, 0, 0]]},
	"club": {"r": [[0, 0, 0, 0, 0, 0, 0], ["W", 0.16, 0.34, 0.22, 42, -16, -12], ["H", -0.42, 0.1, -0.34, -34, 30, 22], ["F", -0.52, 0.02, -0.28, -42, 36, 26], [1, 0, 0, 0, 0, 0, 0]]},
	"offer": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.18, 0.05, -0.06, 0.1, -8, -4, -8], [0.45, -0.1, 0.07, -0.2, 6, 10, 14], [0.68, -0.08, 0.05, -0.16, 5, 8, 11], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.18, -0.02, -0.1, 0.1, -10, 6, 10], [0.45, 0.18, 0.14, -0.3, 12, -12, -26], [0.68, 0.16, 0.12, -0.25, 10, -10, -22], [1, 0, 0, 0, 0, 0, 0]]},
	"raise": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.2, -0.05, -0.2, -0.02, -18, 6, 8], [0.48, 0.02, 0.18, -0.14, 20, -4, -8], [0.7, 0.02, 0.14, -0.1, 16, -3, -6], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.2, 0.08, -0.22, -0.04, -18, -6, -8], [0.48, 0.02, 0.26, -0.2, 24, 4, 10], [0.7, 0.02, 0.21, -0.16, 19, 3, 8], [1, 0, 0, 0, 0, 0, 0]]},
	"slam": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.26, -0.06, 0.26, 0.12, 32, 6, 0], [0.44, -0.16, -0.12, -0.36, -34, 12, 8], [0.66, -0.14, -0.14, -0.32, -31, 11, 7], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.26, 0.1, 0.28, 0.06, 28, -6, 0], [0.44, 0.2, -0.04, -0.34, -26, -14, -8], [0.66, 0.18, -0.06, -0.3, -23, -12, -7], [1, 0, 0, 0, 0, 0, 0]]},
	"ult": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.2, -0.12, -0.2, 0.14, -14, 16, 14], [0.36, -0.1, 0.24, -0.34, 26, 8, 6], [0.62, -0.08, 0.2, -0.28, 22, 7, 5], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.2, 0.12, -0.2, 0.14, -14, -16, -14], [0.36, 0.14, 0.24, -0.34, 26, -8, -6], [0.62, 0.12, 0.2, -0.28, 22, -7, -5], [1, 0, 0, 0, 0, 0, 0]]},
	"cast": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.26, 0.07, -0.06, 0.12, -6, -6, -6], [0.6, 0.05, -0.04, 0.08, -4, -4, -4], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.1, 0, -0.06, 0.12, -12, 0, 0], [0.28, 0.16, 0.2, -0.24, 22, -6, 0], [0.56, 0.14, 0.17, -0.19, 18, -5, 0], [1, 0, 0, 0, 0, 0, 0]]},
	"sweep": {"r": [[0, 0, 0, 0, 0, 0, 0], ["W", 0.24, 0.14, 0.14, 8, -34, -10], ["H", -0.5, 0.16, -0.36, -12, 44, 26], ["F", -0.78, 0.08, -0.2, -14, 60, 30], [1, 0, 0, 0, 0, 0, 0]]},
	"sweep_left": {"l": [[0, 0, 0, 0, 0, 0, 0], ["W", -0.2, 0.12, 0.14, 8, 30, 8], ["H", 0.5, 0.14, -0.34, -8, -42, -20], ["F", 0.7, 0.06, -0.18, -10, -54, -24], [1, 0, 0, 0, 0, 0, 0]], "r": [[0, 0, 0, 0, 0, 0, 0], ["H", 0.14, -0.1, 0.12, 0, -8, 0], [1, 0, 0, 0, 0, 0, 0]]},
	"punch": {"l": [[0, 0, 0, 0, 0, 0, 0], ["W", -0.08, 0, 0.2, 0, 8, 0], ["H", 0.36, 0.3, -0.66, 12, -14, -10], ["F", 0.32, 0.26, -0.5, 9, -12, -8], [1, 0, 0, 0, 0, 0, 0]], "r": [[0, 0, 0, 0, 0, 0, 0], ["H", 0.1, -0.08, 0.2, 0, -8, 0], [1, 0, 0, 0, 0, 0, 0]]},
	"claw": {"r": [[0, 0, 0, 0, 0, 0, 0], ["W", 0.14, 0.34, 0.12, 34, -18, -8], ["H", -0.16, 0.2, -0.42, 2, 20, 10], ["F", -0.26, 0.06, -0.34, -12, 28, 14], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], ["W", -0.14, 0.34, 0.12, 34, 18, 8], ["H", 0.16, 0.2, -0.42, 2, -20, -10], ["F", 0.26, 0.06, -0.34, -12, -28, -14], [1, 0, 0, 0, 0, 0, 0]]},
	"look": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.18, -0.16, 0.12, 0.02, 14, 26, 24], [0.42, -0.18, 0.14, 0.02, 16, 30, 28], [0.62, -0.12, 0.13, 0, 14, -14, -32], [0.8, -0.1, 0.1, 0, 10, -10, -26], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.3, 0.06, 0.05, 0, 8, -8, -14], [0.7, 0.05, 0.05, 0, 6, 8, 12], [1, 0, 0, 0, 0, 0, 0]]},
	"reload": {"r": [[0, 0, 0, 0, 0, 0, 0], [0.2, 0.04, -0.24, 0.1, -20, 10, 20], [0.5, 0.02, -0.3, 0.1, -26, 14, 28], [0.72, 0.03, -0.2, 0.06, -14, 6, 12], [0.88, 0, 0.05, -0.04, 7, 0, -4], [1, 0, 0, 0, 0, 0, 0]], "l": [[0, 0, 0, 0, 0, 0, 0], [0.3, 0.08, -0.12, 0.05, -8, -6, 0], [0.6, 0.12, -0.05, -0.04, 6, -10, 0], [0.88, 0, 0.03, 0, 3, 0, 0], [1, 0, 0, 0, 0, 0, 0]]}}
const PRIMARY := {"zeus": "throw", "hades": "thrust", "poseidon": "thrust", "achilles": "stab", "polyphemus": "club", "hyacinthus": "fling", "hun_batz": "flick", "atalanta": "loose", "medusa": "hiss", "camazotz": "flick", "persephone": "wave", "ah_puch": "wave", "pythia": "wave", "siren": "pluck",
	"chang_e": "fling", "hou_yi": "loose", "patroclus": "throw", "hephaestus": "throw", "ne_zha": "stab", "set": "wave", "ra": "wave", "freya": "wave", "loki": "claw", "thor": "club", "horus": "thrust", "khepri": "wave", "arachne": "flick", "xochipilli": "wave", "charon": "flick", "heimdall": "sweep", "xiuhtecuhtli": "thrust", "sun_wukong": "stab", "quetzalcoatl": "wave"}
const STREAKS := {"sweep": ["r"], "sweep_left": ["l"], "club": ["r"], "claw": ["r", "l"]}   # blows that draw a line in the air, and with which hand
const JAB := {"zeus": "punch", "achilles": "punch", "polyphemus": "punch", "medusa": "claw", "camazotz": "claw", "atalanta": "sweep_left", "siren": "sweep_left", "hou_yi": "sweep_left", "patroclus": "punch", "horus": "punch", "loki": "claw", "heimdall": "punch", "xiuhtecuhtli": "punch"}

## A weight on a spring. `goal` is chased; `v` can be kicked.
class Spring:
	var x: Array[float] = []; var v: Array[float] = []; var goal: Array[float] = []
	var k: float; var c: float
	func _init(n: int, stiff: float, damp: float) -> void:
		k = stiff; c = 2.0 * sqrt(stiff) * damp
		x.resize(n); v.resize(n); goal.resize(n)
	func run(dt: float) -> void:
		var n := ceili(dt / 0.005); var h := dt / n
		for s in n:
			for i in x.size(): v[i] += ((goal[i] - x[i]) * k - v[i] * c) * h; x[i] += v[i] * h

var f: Fighter
var arm := {}                    # "r", "l" -> the node that holds that arm
var rest := {}
var reach := {}                  # "r", "l" -> [the arm behind the hand, the node with the hand, where the hand is in it, its size]
var pose := {"r": Spring.new(6, 1500.0, 0.85), "l": Spring.new(6, 1500.0, 0.85)}
var sway := Spring.new(3, 130.0, 0.62)     # behind the mouse: turn, pitch, roll
var body := Spring.new(3, 150.0, 0.5)      # up and down (jumps, landings), forward, side
var going := 0.0
var step := 0.0
var t := 0.0
var still := 0.0
var move := ""; var move_t := 0.0; var secs := 1.0; var land_at := 0.3
var reloading := false
var old_look := Vector2.ZERO
var was_air := false
var fall := 0.0
var left_shown := 0.0
var drift := Vector3.ZERO          # breath and steps, for things held in both hands
var bow: BowView
var held: Node3D                 # what the shots come from, and its far end in its own space
var end := Vector3.ZERO
var away: Projectile             # a weapon that was thrown and is on its way back
const PALE := ["chang_e"]
const SLEEVED := ["chang_e", "pythia", "charon"]   # wide sleeves are pushed up a little, so there is a hand to see
const THROWN := ["zeus", "hyacinthus", "patroclus"]   # these throw what they hold, and a new one forms in the hand
var thrown := 1.0

func tip() -> Vector3:   # where a shot leaves, on this screen
	if bow: return global_transform * (BowView.GRIP_UP + Vector3(0.03, 0.03, -0.35))
	if held: return held.global_transform * end
	if brood: return brood[biter].on.global_transform * Vector3(0, -0.01, -0.11)
	return global_transform * Vector3(0.14, -0.3, -0.9)

static func point(w: Node3D, blunt := false) -> Variant:   # the far end of a weapon, or its middle. Null when there is nothing in it
	var box := AABB(); var any := false
	for x: MeshInstance3D in w.find_children("*", "MeshInstance3D", true, false):
		var b := x.transform * x.get_aabb(); box = b if not any else box.merge(b); any = true
	if not any: return null
	var at := box.get_center(); var i := box.size.max_axis_index()
	if not blunt: at[i] = box.end[i] if absf(box.end[i]) > absf(box.position[i]) else box.position[i]
	return at

func _find_tip() -> void:
	held = null; away = null; thrown = 1.0
	for side in ["r", "l"]:
		var w: Node3D = arm[side].find_child("weapon", true, false) if arm.has(side) else null
		if w == null or side == "l" and f.d.model != "siren": continue
		var far = point(w, side == "l")
		if far == null: continue
		held = w; end = far
		return

func build(who: Fighter) -> void:
	if f and f.body.acted.is_connected(act): f.body.acted.disconnect(act)
	f = who
	for c in get_children(): c.queue_free()
	arm.clear(); reach.clear(); more.clear(); brood.clear(); move = ""; reloading = false
	var h: Array = HOLD[f.d.model]
	var src := Art.model(f.d.model)
	var k: float = minf(f.d.h, 2.2) / (float(f.d.top) / 16.0)
	for side in ["r", "l"]:
		var a := src.find_child("arm_right" if side == "r" else "arm_left", true, false) as Node3D
		if a == null: continue
		a.get_parent().remove_child(a); a.owner = null
		var hold := Node3D.new(); add_child(hold); hold.add_child(a); arm[side] = hold
		a.position = Vector3.ZERO; a.rotation = Vector3(deg_to_rad(h[0]), 0, 0); a.scale = Vector3.ONE * k * 0.74
		var o: Vector3 = h[2]
		rest[side] = (o if side == "r" else Vector3(-o.x if o.x > 0.2 else -0.3, o.y, o.z)) + Vector3(0.12 if side == "r" else -0.08, -0.05, 0.04)
		var weapon := a.find_child("weapon", true, false) as Node3D
		if weapon: weapon.rotation.x = deg_to_rad(-h[0] + h[1])
		if weapon and h.size() > 4: weapon.position -= weapon.transform.basis.y.normalized() * float(h[4]) / (k * 0.74)
		var fist := a.find_child("hand_right_m" if side == "r" else "hand_left_m", true, false) as MeshInstance3D
		if fist:   # the rounded fighters have longer arms: the hand stays where it is seen well, and the arm runs on out of view
			var mid := fist.get_aabb().get_center(); var wrist := lerpf(mid.y, fist.get_aabb().end.y, 0.55)   # the arm is drawn out from here
			a.position = a.transform.basis * (Vector3(0, -0.2, -0.04) - mid) + Vector3(-0.05 if side == "r" else 0.05, 0.09, 0.0)
			var to := Node3D.new(); add_child(to); var scale_ := a.transform.basis.get_scale(); to.scale = scale_
			for x: MeshInstance3D in a.find_children("*", "MeshInstance3D", false, false):
				if x == fist or ["knife", "shield", "disc"].any(func(w): return String(x.name).begins_with(w)): continue
				a.remove_child(x); to.add_child(x); x.position = Vector3(-mid.x, -0.7 * wrist - mid.y + (fist.get_aabb().size.y * (1.5 if f.d.model != "charon" else 0.9) if f.d.model in SLEEVED and String(x.name).begins_with("sleeve") else 0.0), -mid.z); x.scale.y = 1.7
				if f.d.model == "charon" and String(x.name).begins_with("sleeve"): x.scale.x = 1.22; x.scale.z = 1.22; x.position.x *= 1.22; x.position.z *= 1.22   # clear of the bare arm inside it
			var parts := to.find_children("*", "MeshInstance3D", false, false); var low := INF; var high := -INF; var long := 0.1
			for x: MeshInstance3D in parts: low = minf(low, x.get_aabb().position.y); high = maxf(high, x.get_aabb().end.y)
			for x: MeshInstance3D in parts: x.mesh = _drawn_out(x.mesh, lerpf(low, high, 0.72)); long = maxf(long, x.position.y + x.get_aabb().end.y * 1.7)
			reach[side] = [to, a, mid, scale_, long * scale_.y]
			_own_fist(side, a, fist, mid, weapon)
		var all: Array = a.find_children("*", "MeshInstance3D", true, false)
		if reach.has(side): all += reach[side][0].find_children("*", "MeshInstance3D", true, false)   # the arm itself, which hangs apart from the hand
		for x: MeshInstance3D in all:
			x.owner = null; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			x.set_meta("fp", true)
			if ["pauldron", "cloud", "hound"].any(func(w): return String(x.name).begins_with(w)): x.visible = false   # nothing from the shoulder up
			for i in x.mesh.get_surface_count():
				var mt := (x.mesh.surface_get_material(i) as StandardMaterial3D).duplicate() as StandardMaterial3D
				Art.dress(mt)
				if f.d.model in PALE and String(x.name).begins_with("sleeve"): mt.albedo_color = mt.albedo_color * Color(0.82, 0.84, 0.92)   # white cloth this near the eye burns out in the sun and swallows its own folds
				x.set_surface_override_material(i, mt)
	bow = null
	if BowView.fits(arm.get("l")): bow = BowView.new(); add_child(bow); bow.setup(self)
	_find_tip()
	charge = Charge.make(self, [], 0.006, 0.008); add_child(charge)
	if f.d.model == "zeus" and held: Crackle.fire(held, held.find_children("*", "MeshInstance3D", true, false))
	src.queue_free()
	f.body.acted.connect(act)
	raise()

func _own_fist(side: String, a: Node3D, was: MeshInstance3D, mid: Vector3, weapon: Node3D) -> void:   # a closer hand than the one others see, closed round the shaft, with the wrist towards the arm
	var own := Art.model("fist_" + String(f.d.model))
	if own == null: return
	var m := 1.0 if side == "r" else -1.0; var turn := a.transform.basis.orthonormalized(); var knife := a.get_children().any(func(x): return String(x.name).begins_with("knife"))
	var y := turn * weapon.transform.basis.orthonormalized().y if weapon else (turn * Vector3.FORWARD if knife else Vector3(0.12 * m, 0.95, -0.28).normalized())
	var back: Vector3 = (Vector3(0.62 * m, -0.62, 0.3) - rest[side]).normalized(); var along := smoothstep(0.55, 0.95, absf(y.dot(back)))   # 1: the shaft lies along the arm, as a spear does
	var side_way := Vector3(m * lerpf(1.0, 0.75, along), lerpf(0.1, -0.65, along), 0.0).cross(y) * m
	var z := back - y * back.dot(y) + side_way * 0.3; z = (z - y * z.dot(y)).normalized()
	var lean := 0.75 * along * signf(y.dot(-back)); var y2 := (y + z * lean).normalized(); z = (z - y * lean).normalized(); y = y2   # then it crosses the palm at a slant
	was.visible = false; a.add_child(own); own.transform = Transform3D(turn.inverse() * Basis(y.cross(z) * m, y, z), mid)

func raise() -> void:   # come up from below: after choosing a hero, and after coming back
	body.x[0] = -0.7; body.v[0] = 0.0; still = 0.0; move = ""; left_shown = 0.0

func act(kind: String, long: float, hit_at: float) -> void:
	var now: String = kind.trim_prefix("cast:") if kind.begins_with("cast:") else {"attack": PRIMARY[f.d.model], "cast": "cast", "ult": "ult", "melee": JAB.get(f.d.model, "sweep")}[kind]
	move = now; move_t = 0.0; still = 0.0; secs = maxf(long, 0.16); land_at = clampf(hit_at / secs, 0.1, 0.6)
	body.v[1] -= 0.5 if kind == "attack" else 0.9
	if bow and now == "loose": bow.loosed()
	if now in STREAKS: Streak.along(self, STREAKS[now])
	jabbing = 0.4 if kind == "melee" or kind == "attack" and now in STREAKS else 0.0
	if kind == "attack" and f.d.model in THROWN or now == "hurl" and f.d.model == "achilles": thrown = 0.0

## a smooth curve through the keys, with no corners where they meet
func key(keys: Array, at: float) -> Array:
	var when := func(i: int) -> float:
		var w = keys[i][0]
		return w if not w is String else {"W": land_at * 0.55, "H": land_at, "F": minf(land_at + 0.14, 0.85)}[w]
	var i := 0
	while i < keys.size() - 2 and at > when.call(i + 1): i += 1
	var a: float = when.call(i); var b: float = when.call(i + 1); var gap := maxf(b - a, 0.001); var u := clampf((at - a) / gap, 0, 1)
	var out := []
	for j in range(1, 7):
		var p: float = keys[i][j]; var q: float = keys[i + 1][j]; var ma := 0.0; var mb := 0.0
		if i > 0: ma = _slope(p - float(keys[i - 1][j]), a - when.call(i - 1), q - p, gap) * gap
		if i + 2 < keys.size(): mb = _slope(q - p, gap, float(keys[i + 2][j]) - q, when.call(i + 2) - b) * gap
		var u2 := u * u; var u3 := u2 * u
		out.append((2 * u3 - 3 * u2 + 1) * p + (u3 - 2 * u2 + u) * ma + (3 * u2 - 2 * u3) * q + (u3 - u2) * mb)
	return out
func _slope(d0: float, t0: float, d1: float, t1: float) -> float:   # flat at a turning point, so it never overshoots a key
	if d0 * d1 <= 0.0: return 0.0
	var a := d0 / maxf(t0, 0.001); var b := d1 / maxf(t1, 0.001)
	return signf(a) * minf(absf(a + b) * 0.5, 3.0 * minf(absf(a), absf(b)))

var charge: Charge
func run(dt: float, look: Vector2) -> void:
	t += dt; still += dt
	if is_instance_valid(charge): charge.run(dt, f.has("fury"))
	# --- the mouse: hands trail behind the view and catch up
	var turn := Vector2(wrapf(look.x - old_look.x, -PI, PI), look.y - old_look.y) / maxf(dt, 0.001); old_look = look
	sway.goal[0] = clampf(turn.x * 0.022, -0.11, 0.11); sway.goal[1] = clampf(turn.y * 0.02, -0.09, 0.09)
	# --- the feet
	var local := f.velocity.rotated(Vector3.UP, -look.x); var v := Vector2(local.x, local.z).length()
	going = lerpf(going, clampf(v / 5.5, 0, 1.25) if f.grounded and f.dash_t <= 0.0 and not f.sliding() else 0.0, 1.0 - exp(-dt * 9.0))
	step += dt * (3.0 + v * 1.0) * (1.0 if going > 0.03 else 0.0)
	sway.goal[2] = clampf(-local.x * 0.009, -0.07, 0.07)
	body.goal[0] = clampf(-f.velocity.y * 0.007, -0.05, 0.07) if not f.grounded else 0.0
	body.goal[1] = clampf(local.z * 0.004, -0.04, 0.04) + (0.13 if f.dash_t > 0.0 else 0.0); body.goal[2] = clampf(-local.x * 0.003, -0.025, 0.025)
	if f.grounded and was_air: body.v[0] -= clampf(-fall * 0.17, 0.0, 2.4)
	elif not f.grounded and not was_air and f.velocity.y > 3.0: body.v[0] -= 0.55
	was_air = not f.grounded
	if was_air: fall = f.velocity.y
	sway.run(dt); body.run(dt); jabbing = maxf(0.0, jabbing - dt)
	# --- what the hands are doing
	if f.reloading > 0.0 and not reloading:
		reloading = true; move = RELOAD.get(f.d.model, "re_charm"); move_t = 0.0; secs = f.reloading; Sfx.at(f.match_, "chime", f.global_position, -20, 0.8)
		if is_instance_valid(filling): filling.queue_free()
		if f.d.model != "medusa": filling = Gather.into(self)
	elif f.reloading <= 0.0: reloading = false
	if is_instance_valid(filling):
		if move.begins_with("re_"): filling.run(move_t, held.global_transform * (end * 0.9) if held else tip())
		else: filling.queue_free(); filling = null
	if v > 0.5 or turn.length() > 0.4 and still > 2.0 and move != "look" or f.draw > 0.0 or f.vars.get("blocking", false): still = minf(still, 1.0)
	if move == "look" and still < 2.0: move = ""
	if still > 7.0 and move == "": move = "look"; move_t = 0.0; secs = 3.4; still = 2.5
	if move:
		if move == "stab" and move_t < land_at + 0.04 and move_t + dt / secs >= land_at + 0.04 and held: Streak.jolt(self, held, end, 0.4)
		if move == "punch" and move_t < land_at + 0.08 and move_t + dt / secs >= land_at + 0.08: Streak.jolt(self)
		move_t += dt / secs
		if move_t >= 1.0: move = ""
	if v > 0.5 and move == "look": move = ""
	var always: bool = HOLD[f.d.model][3]
	var sliding := f.sliding() and move in ["", "look"] and f.draw <= 0.0 and f.body.poured < 0.01   # leaning into it, the free hand out for balance
	var wants: bool = always or sliding or f.body.pour > 0.0 and f.hero != "xiuhtecuhtli" or (move != "" and move != "reload" and move != "look" and MOVES[move].has("l") and move_t < 0.8)
	left_shown = move_toward(left_shown, 1.0 if wants else 0.0, dt * (9.0 if wants else 4.0))
	var blocking: bool = f.vars.get("blocking", false)
	var calm := 1.0 - clampf(going, 0, 1)
	for side: String in arm:
		var p: Spring = pose[side]
		var g := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
		if move and MOVES[move].has(side): g = key(MOVES[move][side], FighterModel.early(move, move_t, secs))
		if bow and move == "loose": g = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]   # BowView has it
		if f.draw > 0.0 and move == "" and not bow:   # the bowstring
			var pull := f.draw * f.draw * (3.0 - 2.0 * f.draw)
			if side == "r": g = [0.03 * pull, 0.03 * pull, 0.34 * pull, 4 * pull, -8 * pull, 0]
			else: g = [0.02 * pull, 0.03 * pull, -0.05 * pull, 0, 0, -7 * pull]
			g[1] += sin(t * 31.0) * 0.0025 * float(f.draw >= 1.0)
		var pour := f.body.poured
		if pour > 0.01 and move in ["", "look"]:   # holding a thread to someone: the hand leans in and sways, for as long as it lasts
			var w := t * 3.2 + (0.0 if side == "r" else 1.4)
			g = [(0.0 + 0.018 * cos(w)) * pour, (0.05 + 0.02 * sin(w)) * pour, -0.13 * pour, (7.0 + 3.0 * sin(w * 0.8)) * pour, 12.0 * pour, (9.0 + 4.0 * cos(w)) * pour] if side == "r" else [(0.15 + 0.015 * sin(w)) * pour, (0.1 + 0.02 * cos(w)) * pour, (-0.2) * pour, 10.0 * pour, -10.0 * pour, (-18.0 + 5.0 * sin(w)) * pour]
		if sliding: g = [0.03, 0.015, 0.05, 7, 4, -13] if side == "r" else [-0.03, -0.03, -0.05, 6, 0, 24]
		elif f.crouch and g == [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]: g = [-0.015, -0.012, 0.045, 3, 0, 0]
		if blocking and side == "l": g = [0.3, 0.24, -0.1, 4, -10, 0]
		if blocking and side == "r": g = [0.1, -0.1, 0.14, -8, -6, 0]
		for i in 6: p.goal[i] = g[i]
		p.run(dt)
		var s := 1.0 if side == "r" else -1.0; var lag := 0.0 if side == "r" else 0.9
		var breath := Vector3(sin(t * 0.8 + lag) * 0.005, sin(t * 1.7 + lag) * 0.009, 0) * (0.35 + 0.65 * calm)
		var walk := Vector3(cos(step + lag * 0.4) * 0.02, sin(step * 2.0 + lag * 0.4) * 0.013, 0) * going
		var n: Node3D = arm[side]
		var hide := 0.0 if always or side == "r" else 1.0 - left_shown * left_shown * (3.0 - 2.0 * left_shown)
		n.position = rest[side] + Vector3(p.x[0], p.x[1] - hide * 0.75, p.x[2]) + breath + walk
		n.rotation = Vector3(deg_to_rad(p.x[3]) + sin(t * 1.7 + 0.5 + lag) * 0.012 * calm + sin(step * 2.0 + 0.8) * 0.014 * going, deg_to_rad((8.0 if side == "r" else -10.0) + p.x[4]), deg_to_rad(p.x[5]) + s * cos(step + 0.6) * 0.02 * going)
		n.visible = hide < 0.98
		if side == "l": drift = breath + walk
	if bow: bow.run(dt)
	_reach()
	if held and not bow:
		if is_instance_valid(away) or move in ["re_bolt", "re_quiver"] and move_t > 0.12 and move_t < 0.46: thrown = 0.0
		elif not (move == "throw" and move_t < 0.5 or move == "fling" and move_t < 0.5 or move == "hurl" and move_t < 0.75): thrown = minf(1.0, thrown + dt * 7.0)
		held.visible = thrown > 0.02; held.scale = Vector3.ONE * maxf(0.05, thrown)
	if f.d.model == "ne_zha": _more_arms(dt)
	if f.d.model == "medusa": _snakes(dt)
	position = Vector3(body.x[2] + sway.x[0] * 0.45, body.x[0] - sway.x[1] * 0.4, body.x[1])
	rotation = Vector3(-sway.x[1] + body.x[0] * 0.25, -sway.x[0], sway.x[2] + sway.x[0] * 0.5)

## Medusa fights with her hair: two of her snakes hang into the upper corners of her view, look about, and strike in turn.
var brood: Array[Dictionary] = []
var filling: Gather
var jabbing := 0.0   # a quick blow is under way: its line in the air follows the weapon, so no wide one is needed
var biter := 0
func bite() -> void:   # the next of them spits
	if brood.is_empty(): return
	biter = 1 - biter; brood[biter].hit = 1.0
func _snakes(dt: float) -> void:
	if brood.is_empty():
		for s: float in [1.0, -1.0]:
			var x := Art.prop("hair_snake"); if x == null: return
			var box := AABB(); for y: MeshInstance3D in x.find_children("*", "MeshInstance3D", true, false): box = box.merge(y.transform * y.get_aabb()); y.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; y.set_meta("fp", true)
			var on := Node3D.new(); add_child(on); on.add_child(x); x.scale = Vector3(s, 1, 1) * 0.50 / maxf(box.size.z, 0.01); brood.append({"on": on, "side": s, "hit": 0.0, "out": 0.0, "busy": 0.0})
	for k in brood:
		var s: float = k.side; k.hit = move_toward(k.hit, 0.0, dt * 6.0); k.out = lerpf(k.out, k.hit, 1.0 - exp(-dt * (45.0 if k.hit > 0.6 else 14.0)))
		k.busy = 2.5 if k.hit > 0.0 else k.busy - dt; k.near = lerpf(k.get("near", 0.0), float(k.busy > 0.0), 1.0 - exp(-dt * (14.0 if k.busy > 0.0 else 3.0)))   # they come down to fight and draw back afterwards
		var out: float = k.out; var n := t * 1.15 + s * 1.3
		k.on.position = Vector3(s * (0.70 - 0.12 * out) + sin(n) * 0.014, 0.44 - 0.08 * k.near - 0.06 * out + sin(n * 1.7) * 0.010, -0.76 - 0.18 * out)
		k.on.rotation = Vector3(-0.10 + sin(n * 1.3) * 0.07 * (1.0 - out), s * (0.42 - 0.1 * out) + sin(n * 0.7) * 0.16 * (1.0 - out), sin(n * 0.9) * 0.10)

## Three heads, six arms: while it lasts Ne Zha sees four more arms of gold light about their own, a beat behind them.
var more: Array[Dictionary] = []
var worn := 0.0
func _more_arms(dt: float) -> void:
	var on := false
	for c in f.get_children(): if c is Regalia and c.of == "ne_zha" and c.t < c.secs - 0.3: on = true
	worn = move_toward(worn, 1.0 if on else 0.0, dt * 4.0)
	if worn <= 0.0:
		for k in more: k.on.visible = false
		return
	if more.is_empty():
		for i in 4:
			var o := Node3D.new(); add_child(o); var mt := ShaderMaterial.new(); mt.shader = Fx._shader("regal_ghost", Regalia.GHOST); mt.set_shader_parameter("col", Color(1.0, 0.72, 0.28)); var from: Array[Node3D] = [arm.r]
			if reach.has("r"): from.append(reach.r[0])
			var to: Array[Node3D] = []
			for x in from:
				var y: Node3D = x.duplicate(0); o.add_child(y); to.append(y)
				for z: Node in y.find_children("*", "", true, false):
					if z is MeshInstance3D: z.material_override = mt; z.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					elif z is GPUParticles3D or z is CPUParticles3D: z.queue_free()
			more.append({"on": o, "from": from, "to": to, "mat": mt, "was": []})
	for i in 4:
		var k: Dictionary = more[i]; var s := 1.0 if i % 2 == 0 else -1.0; var far := float(i / 2)   # right and left, near and far
		var now: Array = k.from.map(func(x): return x.transform); k.was.append(now)
		if k.was.size() > 5 + 4 * i: k.was.pop_front()
		for j in k.to.size(): k.to[j].transform = k.was[0][j]; k.to[j].visible = true
		var up := smoothstep(0.0, 1.0, worn); var turn := Basis(Vector3.BACK, -(0.42 + 0.42 * far) * up) * Basis(Vector3.UP, -0.06 * far); var pivot := Vector3(0.55, -0.75, -0.7)
		var b := Basis.from_scale(Vector3(s, 1, 1)) * turn
		k.on.transform = Transform3D(b, Vector3(s * (pivot.x + 0.10 + 0.16 * far), pivot.y + 0.10 + 0.06 * far - (1.0 - up) * 0.6 + sin(t * 2.1 + i * 1.7) * 0.012, pivot.z - 0.10 - 0.15 * far) - b * pivot)
		k.on.visible = true; k.mat.set_shader_parameter("here", worn * (0.85 - 0.25 * far))

static var _long := {}
static func _drawn_out(mesh: Mesh, from: float) -> Mesh:   # the same arm with its plain upper part four times as long. Bracers and hems keep their shape
	if mesh.get_aabb().end.y <= from + 0.001: return mesh
	if _long.has(mesh): return _long[mesh]
	var out := ArrayMesh.new()
	for i in mesh.get_surface_count():
		var a := mesh.surface_get_arrays(i); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		for j in v.size():
			if v[j].y > from: v[j].y = from + (v[j].y - from) * 4.0
		a[Mesh.ARRAY_VERTEX] = v; out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); out.surface_set_material(i, mesh.surface_get_material(i))
	_long[mesh] = out; return out

func _reach() -> void:   # an arm always runs from the hand to its shoulder, out of view, whatever the hand is doing
	for side in reach:
		var k: Array = reach[side]; var n: Node3D = k[0]; var w: Transform3D = (arm[side] as Node3D).transform * (k[1] as Node3D).transform; var m := 1.0 if side == "r" else -1.0
		var hand := w * (k[2] as Vector3); var turn := w.basis.orthonormalized(); var now := turn * Vector3(-0.03 * m, 0.95, 0.3).normalized(); var want := (Vector3(0.62 * m, -0.62, 0.3) - hand).normalized()
		n.visible = (arm[side] as Node3D).visible
		var far := clampf((Vector3(0.62 * m, -0.62, 0.3) - hand).length() / float(k[4]), 1.0, 1.3)   # a hand thrown far forward draws the arm out with it: its end is never seen
		n.transform = Transform3D(Basis(Quaternion(now, want)) * turn * Basis.from_scale((k[3] as Vector3) * Vector3(1, far, 1)), hand)
