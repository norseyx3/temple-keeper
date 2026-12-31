--!nocheck
-- Sounds. Until the game's own sounds are uploaded, these are ones every Roblox client carries, played higher or lower.
-- To use your own: upload the files, then put their numbers in OWN, for example  swing = 1234567890
local SoundService = game:GetService("SoundService")
local Figure = require(script.Parent.Figure)
local Sounds = { volume = 0.6 }
local OWN = {}
local BUILT = { -- file, pitch, loudness
	swing = { "swordslash.wav", 1.15, 0.35 }, swing_big = { "swordlunge.wav", 0.85, 0.5 }, hit = { "hit.wav", 1.25, 0.4 }, hit_big = { "hit.wav", 0.8, 0.7 }, clang = { "unsheath.wav", 1.2, 0.5 },
	jump = { "Rocket whoosh 01.wav", 1.6, 0.25 }, blink = { "Rocket whoosh 01.wav", 2.2, 0.25 }, charge = { "Rocket whoosh 01.wav", 1.1, 0.35 }, wind = { "Rocket whoosh 01.wav", 0.9, 0.35 }, wave = { "impact_water.mp3", 0.8, 0.5 }, splash = { "impact_water.mp3", 1.1, 0.5 },
	quake = { "collide.wav", 0.5, 0.8 }, land = { "collide.wav", 0.8, 0.5 }, stone = { "collide.wav", 0.7, 0.6 }, thunder = { "collide.wav", 0.35, 0.9 }, bolt = { "electronicpingshort.wav", 0.6, 0.35 }, zap = { "electronicpingshort.wav", 0.8, 0.35 },
	heal = { "electronicpingshort.wav", 1.6, 0.25 }, ward = { "electronicpingshort.wav", 1.2, 0.25 }, chime = { "electronicpingshort.wav", 1.9, 0.3 }, soul = { "electronicpingshort.wav", 0.45, 0.35 }, gaze = { "electronicpingshort.wav", 0.4, 0.4 }, ult = { "victory.wav", 0.7, 0.4 },
	thorn = { "snap.mp3", 1.3, 0.35 }, pluck = { "snap.mp3", 1.6, 0.35 }, spring = { "snap.mp3", 0.9, 0.35 }, roots = { "snap.mp3", 0.6, 0.6 }, chain = { "unsheath.wav", 0.7, 0.5 }, venom = { "splat.wav", 1.2, 0.35 }, slither = { "splat.wav", 0.8, 0.3 }, cerberus = { "collide.wav", 0.45, 0.8 },
	click = { "clickfast.wav", 1, 0.4 }, buy = { "victory.wav", 1.3, 0.4 }, won = { "victory.wav", 1, 0.6 }, count = { "electronicpingshort.wav", 1, 0.4 }, go = { "electronicpingshort.wav", 1.5, 0.5 }, hurt = { "hit.wav", 0.6, 0.5 },
}
local last = {}
local function make(n)
	local x = BUILT[n] or BUILT.ward
	local s = Instance.new("Sound")
	s.SoundId = if OWN[n] then "rbxassetid://" .. OWN[n] else "rbxasset://sounds/" .. x[1]
	s.PlaybackSpeed = (if OWN[n] then 1 else x[2]) * (0.95 + math.random() * 0.1)
	s.Volume = x[3] * Sounds.volume
	return s
end
local function tooSoon(n)
	local now = os.clock()
	if last[n] and now - last[n] < 0.05 then return true end
	last[n] = now
	return false
end
function Sounds.at(n, p) -- somewhere in the arena
	if Sounds.volume <= 0 or tooSoon(n) then return end
	local a = Instance.new("Attachment")
	a.Position = Vector3.new(p.x * Figure.S, 3, p.y * Figure.S)
	a.Parent = workspace.Terrain
	local s = make(n)
	s.RollOffMode, s.RollOffMinDistance, s.RollOffMaxDistance = Enum.RollOffMode.InverseTapered, 60, 260
	s.Parent = a
	s:Play()
	task.delay(3, a.Destroy, a)
end
function Sounds.ui(n)
	if Sounds.volume <= 0 then return end
	local s = make(n)
	s.Parent = SoundService
	s:Play()
	task.delay(4, s.Destroy, s)
end
return Sounds
