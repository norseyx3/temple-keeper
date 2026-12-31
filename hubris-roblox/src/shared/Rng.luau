--!nocheck
-- A small repeatable random number maker, the same in Roblox and in the tests.
local Rng = {}
Rng.__index = Rng
function Rng.new(seed: number)
	local r = setmetatable({ s = bit32.bxor(bit32.band(seed, 0xffffffff), 0x9e3779b9) }, Rng)
	if r.s == 0 then r.s = 1 end
	for _ = 1, 8 do r:float() end
	return r
end
function Rng:float() -- 0 up to 1
	local x = self.s
	x = bit32.bxor(x, bit32.lshift(x, 13))
	x = bit32.bxor(x, bit32.rshift(x, 17))
	x = bit32.bxor(x, bit32.lshift(x, 5))
	self.s = x
	return x / 4294967296
end
function Rng:range(a, b) return a + (b - a) * self:float() end
function Rng:int(a, b) return a + math.floor(self:float() * (b - a + 1)) end
return Rng
