class_name Gods
extends RefCounted
## Playable gods (v0.4.214). Each god names its powers, blessings, art and colours, so a second
## god (Athena is proposed in the design doc) is mostly a new entry here plus her own powers
## and art. Co-op waits for her (Hya, 2026-12-22). Only Zeus is playable for now.

const LIST := {
	"zeus": {
		"name": "Zeus", "title": "King of the Gods",
		"art": "zeus",                  # zeus_floor.png, zeus_throne.png, zeus_wall_top/side.png
		"tint": Color(0.85, 0.8, 0.65),
		"powers": [Powers.LIGHTNING, Powers.SUMMON, Powers.FAVOR, Powers.THUNDERCLAP, Powers.CALL, Powers.POSSESS, Powers.SIGHT],
		"blessings": [],                # empty = every blessing
		"home_biome": "mediterranean",
		"attitude": "callous",          # how the god talks about followers (v0.4.305): see VOICES
		"playable": true,
	},
}

## How each kind of god talks about their followers in messages (v0.4.305, Hya: Zeus treats
## them as fodder, in a funny way; other gods can be kinder). %s is the follower's kind.
## Add a new attitude here and set it on a god; missing lines fall back to "callous".
const VOICES := {
	"callous": {
		"died": ["A %s has died. There are more where that came from.", "A %s is dead. Someone sweep that up.",
			"A %s has perished heroically. Or stupidly. Hard to tell from up here.", "One %s fewer. Zeus didn't notice.",
			"A %s died. Their wages are saved, at least."],
		"left": ["A %s has lost faith and left. Rude.", "A %s walked out. Zeus is devastated. (He is not.)",
			"A %s has quit. Good luck finding a better god."],
		"arrived": ["A %s has come through the Pilgrim Gate. Fresh fodder.", "A new %s arrives, full of hope. Adorable.",
			"A %s has come to serve. They'll do."],
		"level": ["A %s reached level %d. It might survive a little longer now.", "A %s reached level %d. Slightly less disposable."],
		"mourn": ["A %s mourns a fallen comrade, then fights twice as hard. Grief is a great motivator."],
		"friends": ["Two of your followers have become friends. How sweet. Try not to get them killed. Or do."],
		"hero_fell": ["%s, Hero of Zeus, has fallen. Zeus will need a new favourite."],
		"ignored": ["Their prayer goes unanswered. Zeus was busy. Zeus is always busy.",
			"Prayer ignored. They'll get over it, or they won't.", "No answer from above. They should have prayed harder.",
			"The prayer echoes off the ceiling. Nobody important heard it."],
		"sacrifice": ["You cash in a %s. Zeus feels slightly better. The others pretend not to notice.",
			"A %s is offered up to Zeus. It was that or a raise.", "Zeus sacrifices a %s. Nothing personal. Well, a bit personal.",
			"A %s goes up in a flash of holy light. Tidy."],
		"yelp_pick": ["Wheee!", "Not again!", "Put me down!", "My lord?!", "I can see my bed from here!", "Mind the ceiling!"],
		"yelp_prod": ["Hurry!", "Ow!", "Faster!", "Chop chop!", "Yes, lord!", "I'm going, I'm going!"],
		"yelp_drop": ["Incoming!", "Fodder away!", "Catch!", "Special delivery!", "AAAAAA!"],
		"payday": ["Payday! Your followers down tools and queue at the Treasury. Of course they do.", "Payday. Watch them run for the gold faster than they ever ran into battle."],
		"paid": ["Payday: wages paid. They'll only spend it on olives.", "Payday: wages paid, grudgingly.", "Payday: wages paid. Zeus wonders why gods pay at all."],
		"unpaid": ["Payday: %d follower(s) went unpaid. They're sulking. Dig more gold.", "Payday: %d follower(s) got nothing. Faith should be its own reward, but apparently not."],
		"brawl": ["Unhappy followers are brawling! Entertaining, but feed, house and pay them, or bring Zeus near.", "A brawl! Zeus would watch, but fix their food, beds or pay before they leave."],
		"content": ["All your followers are content. Suspicious.", "Nobody needs anything. Enjoy it while it lasts."],
		"eulogy": ["%d followers gave their lives this level. Zeus has already forgotten them.", "%d followers were spent this level. Money well spent.",
			"In memory of %d followers, whose names nobody wrote down."],
		"yelp_shield": ["Meat shield!", "Ow! For you, lord!", "Why always me?!", "Honoured... ow..."],
		"prayer_feast": ["You grant a feast. They eat like they've never seen food. Bless them, they're simple."],
		"prayer_healing": ["You heal every follower. They'll only get hurt again, but fine."],
		"prayer_courage": ["You grant courage. Everyone fights with Divine Favor for 20s, briefly forgetting they're expendable."],
		"prayer_wages": ["You hand out a bonus. Morale soars. Your Treasury weeps."],
	},
}

static var current := "zeus"

## A line in the current god's voice. args fill the %s / %d in it.
static func line(event: String, args := []) -> String:
	var v: Dictionary = VOICES.get(info().get("attitude", "callous"), VOICES["callous"])
	var pool: Array = v.get(event, VOICES["callous"].get(event, ["%s"]))
	var t: String = pool[randi() % pool.size()]
	return t % args if not args.is_empty() else t

static func info(god := "") -> Dictionary:
	return LIST.get(god if god != "" else current, LIST["zeus"])

static func display_name(god := "") -> String:
	return info(god)["name"]

static func has_power(p: int, god := "") -> bool:
	return (info(god)["powers"] as Array).has(p)

static func has_blessing(id: String, god := "") -> bool:
	var list: Array = info(god)["blessings"]
	return list.is_empty() or list.has(id)

static func playable() -> Array:
	return LIST.keys().filter(func(g): return LIST[g].get("playable", false))
