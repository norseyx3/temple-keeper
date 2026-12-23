--!strict
-- Loading and saving. Each profile is locked to one server at a time, so joining
-- a second server quickly can never copy or lose items.
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Rules = require(Shared.Rules)
local Types = require(Shared.Types)

type Stored = { data: Types.Profile, lock: { job: string, at: number }? }

local Profiles = {}

Profiles.VERSION = 1
local STORE = "Profiles_v1"
local LOCK_SECONDS = 180 -- a lock older than this belongs to a server that crashed
local closing: { [number]: boolean } = {} -- players whose last save is under way
local job = if game.JobId ~= "" then game.JobId else "studio"

local store: DataStore? = nil
do
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(STORE)
	end)
	if ok then
		store = result
	else
		warn("[Profiles] Saving is off:", result)
	end
end

function Profiles.fresh(): Types.Profile
	return {
		version = Profiles.VERSION,
		coins = Rules.START_COINS,
		faith = 0,
		seeds = {},
		gear = {},
		bag = {},
		plants = {},
		rows = Rules.START_ROWS,
		bagSize = Rules.START_BAG,
		acolytes = 0,
		beasts = {},
		eggs = {},
		orders = {},
		ordersAt = 0,
		nextId = 1,
		found = {},
		foundMut = {},
		stats = {},
		step = 1,
		bought = { slot = 0, seeds = {}, gear = {} },
		fountains = {},
		receipts = {},
		once = {},
		settings = { music = true, sound = true, effects = true },
	}
end

-- Fill in anything an older save does not have yet.
local function upgrade(data: any): Types.Profile
	for key, value in Profiles.fresh() :: any do
		if data[key] == nil then
			data[key] = value
		end
	end
	data.version = Profiles.VERSION
	return data
end

local function key(userId: number): string
	return `player_{userId}`
end

-- Returns the profile, or nil and a reason to show the player.
function Profiles.load(userId: number): (Types.Profile?, string?)
	closing[userId] = nil
	local current = store
	if not current then
		if RunService:IsStudio() then
			return Profiles.fresh(), nil
		end
		return nil, "Saved gardens can't be reached right now. Please rejoin in a minute."
	end
	for attempt = 1, 6 do
		local busy = false
		local ok, result = pcall(function()
			return current:UpdateAsync(key(userId), function(old: Stored?)
				busy = false
				local stored: Stored = old or { data = Profiles.fresh() }
				local lock = stored.lock
				if lock and lock.job ~= job and os.time() - lock.at < LOCK_SECONDS then
					busy = true
					return nil -- leave it alone, another server is still saving
				end
				stored.lock = { job = job, at = os.time() }
				return stored
			end)
		end)
		if ok and not busy and result then
			return upgrade((result :: Stored).data), nil
		end
		if not ok then
			if RunService:IsStudio() then
				warn("[Profiles] Studio can't reach saved data, so this garden will not be kept.", result)
				return Profiles.fresh(), nil
			end
			warn("[Profiles] load failed", userId, attempt, result)
		end
		if attempt < 6 then
			task.wait(4 + attempt * 2)
		end
	end
	return nil, "Your garden is still being saved by another server. Please rejoin in a minute."
end

-- Returns true if the save is known to be good.
function Profiles.save(userId: number, profile: Types.Profile, release: boolean): boolean
	local current = store
	if not current then
		return false
	end
	if release then
		closing[userId] = true
	end
	for attempt = 1, 3 do
		local owned = true
		local ok, problem = pcall(function()
			current:UpdateAsync(key(userId), function(old: Stored?)
				owned = true
				if closing[userId] and not release then
					owned = false
					return nil -- a slow autosave must not lock the garden again
				end
				if old and old.lock and old.lock.job ~= job then
					owned = false
					return nil -- another server took over; never overwrite it
				end
				return { data = profile, lock = if release then nil else { job = job, at = os.time() } }
			end)
		end)
		if ok then
			return owned
		end
		if RunService:IsStudio() then
			return false
		end
		warn("[Profiles] save failed", userId, attempt, problem)
		if attempt < 3 then
			task.wait(attempt * 2)
		end
	end
	return false
end

return Profiles
