--!nocheck
-- The shape an ability takes on the floor. Rules, bots and pictures all ask here, so they always agree.
local V = require("./V")
local Form = {}

function Form.turned(a, face) return if a.across then V.side(face) else face end

local function box(x, y)
	local ox, oy = math.max(x, 0), math.max(y, 0)
	return math.sqrt(ox * ox + oy * oy) + math.min(math.max(x, y), 0)
end

function Form.out(a, rad, side, v) -- metres from the edge; below zero is inside
	local shape = a.shape
	if not shape or shape == "" then return V.len(v) - rad end
	if shape == "ring" then return math.max(V.len(v) - rad, a.hole - V.len(v)) end
	local x, y = math.abs(V.dot(v, side)), math.abs(V.cross(v, side))
	if shape == "lane" then return box(x - rad, y - a.thin) end
	if shape == "square" then return box(x - rad, y - rad) end
	if shape == "cross" then return math.min(box(x - rad, y - a.thin), box(y - rad, x - a.thin)) end
	if shape == "roads" then
		local o = 99
		for k = 0, 2 do
			local u = V.turn(side, V.TAU * k / 3)
			o = math.min(o, box(math.abs(V.dot(v, u) - rad * 0.5) - rad * 0.5, math.abs(V.cross(v, u)) - a.thin))
		end
		return o
	end
	return V.len(v) - rad
end

function Form.away(a, rad, side, v) -- the quickest way out
	if not a.shape or a.shape == "" then return if V.len(v) > 0.1 then V.norm(v) else V.zero end
	local best, far = V.zero, -99
	for k = 0, 7 do
		local d = V.of(V.TAU * k / 8)
		local o = math.max(Form.out(a, rad, side, v + d * 0.5), Form.out(a, rad, side, v + d * 1.2) - 0.5)
		if o > far then far = o; best = d end
	end
	return best
end

function Form.thick(a, rad)
	if a.shape == "ring" then return (rad - a.hole) * 0.5 end
	if a.shape == "lane" or a.shape == "cross" or a.shape == "roads" then return a.thin end
	return rad
end
return Form
