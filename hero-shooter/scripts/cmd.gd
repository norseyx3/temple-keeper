class_name Cmd
extends RefCounted
## One tick of intent. The player, the bots and (later) the network all steer a Fighter through this.
var move := Vector2.ZERO        # x = right, y = forward, length up to 1
var yaw := 0.0
var pitch := 0.0
var aim_at := Vector3.ZERO      # the world point being aimed at
var jump := false
var fire := false
var alt := false
var shift := false
var e := false
var q := false
var reload := false
var melee := false
var slide := false

var seq := 0                    # which tick of a guest this was

func copy() -> Cmd:
	var c := Cmd.new()
	for k in ["move", "yaw", "pitch", "aim_at", "jump", "fire", "alt", "shift", "e", "q", "reload", "melee", "slide"]: c.set(k, get(k))
	return c

func held(slot: String) -> bool:
	return get(slot)
