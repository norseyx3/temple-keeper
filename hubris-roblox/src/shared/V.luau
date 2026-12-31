--!nocheck
-- Flat vectors: x and y are metres on the arena floor. Uses Luau's built-in vector type, so nothing is allocated.
local V = {}
V.zero = vector.create(0, 0, 0)
V.TAU = math.pi * 2
function V.new(x: number, y: number) return vector.create(x, y, 0) end
function V.len(v) return vector.magnitude(v) end
function V.dist(a, b) return vector.magnitude(a - b) end
function V.norm(v)
	local n = vector.magnitude(v)
	return if n > 0 then v / n else V.zero
end
function V.limit(v, far)
	local n = vector.magnitude(v)
	return if n > far and n > 0 then v * (far / n) else v
end
function V.dot(a, b) return a.x * b.x + a.y * b.y end
function V.cross(a, b) return a.x * b.y - a.y * b.x end
function V.side(v) return vector.create(v.y, -v.x, 0) end -- a quarter turn, as Godot's orthogonal()
function V.lerp(a, b, k) return a + (b - a) * k end
function V.angle(v) return math.atan2(v.y, v.x) end
function V.of(angle) return vector.create(math.cos(angle), math.sin(angle), 0) end
function V.turn(v, by)
	local c, s = math.cos(by), math.sin(by)
	return vector.create(v.x * c - v.y * s, v.x * s + v.y * c, 0)
end
function V.between(a, b) return math.atan2(V.cross(a, b), V.dot(a, b)) end -- from a to b, signed
function V.slerp(a, b, k) -- both of length one
	if vector.magnitude(a) < 1e-6 or vector.magnitude(b) < 1e-6 then return V.lerp(a, b, k) end
	return V.turn(a, V.between(a, b) * k)
end
function V.toward(a, b, far)
	local v = b - a
	local n = vector.magnitude(v)
	return if n <= far or n < 1e-5 then b else a + v * (far / n)
end
function V.wrap(angle) return (angle + math.pi) % V.TAU - math.pi end
function V.turnTo(from, to, by)
	local d = V.wrap(to - from)
	return from + math.clamp(d, -by, by)
end
function V.onSegment(p, a, b)
	local ab = b - a
	local l = V.dot(ab, ab)
	if l < 1e-12 then return a end
	return a + ab * math.clamp(V.dot(p - a, ab) / l, 0, 1)
end
function V.nearSegment(p, a, b) return V.dist(V.onSegment(p, a, b), p) end
return V
