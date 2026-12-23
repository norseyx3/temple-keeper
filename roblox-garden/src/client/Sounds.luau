--!strict
-- Every sound in the game. To use your own, upload it to Roblox and put its id here,
-- like "rbxassetid://1234567890". The ones below come with Roblox itself.
local SoundService = game:GetService("SoundService")

local State = require(script.Parent.State)

local Sounds = {}

local list: { [string]: { id: string, volume: number, speed: number? } } = {
	click = { id = "rbxasset://sounds/clickfast.wav", volume = 0.4 },
	plant = { id = "rbxasset://sounds/snap.mp3", volume = 0.35, speed = 0.8 },
	pick = { id = "rbxasset://sounds/snap.mp3", volume = 0.45, speed = 1.3 },
	coins = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.45, speed = 1.2 },
	good = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.4, speed = 0.8 },
	bad = { id = "rbxasset://sounds/bass.wav", volume = 0.35, speed = 1.4 },
	water = { id = "rbxasset://sounds/impact_water.mp3", volume = 0.4 },
	thunder = { id = "rbxasset://sounds/collide.wav", volume = 0.6, speed = 0.4 },
	music = { id = "", volume = 0.3 }, -- looped background music, once there is some
}

local made: { [string]: Sound } = {}

function Sounds.play(name: string)
	local entry = list[name]
	if not entry or entry.id == "" or (State.profile and State.profile.settings.sound == false) then
		return
	end
	local sound = made[name]
	if not sound then
		sound = Instance.new("Sound")
		sound.Name = name
		sound.SoundId = entry.id
		sound.Volume = entry.volume
		sound.PlaybackSpeed = entry.speed or 1
		sound.Parent = SoundService
		made[name] = sound
	end
	sound:Play()
end

function Sounds.music()
	local entry = list.music
	if entry.id == "" then
		return
	end
	local sound = made.music
	if not sound then
		sound = Instance.new("Sound")
		sound.Name = "Music"
		sound.SoundId = entry.id
		sound.Volume = entry.volume
		sound.Looped = true
		sound.Parent = SoundService
		made.music = sound
	end
	if State.profile.settings.music then
		sound:Play()
	else
		sound:Stop()
	end
end

return Sounds
