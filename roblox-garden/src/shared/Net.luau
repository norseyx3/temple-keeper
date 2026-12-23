--!strict
-- All traffic goes through two remotes: Act (client asks) and Tell (server says).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = {}

local function remote(className: string, name: string): Instance
	if RunService:IsServer() then
		local found = ReplicatedStorage:FindFirstChild(name)
		if found then
			return found
		end
		local made = Instance.new(className :: any)
		made.Name = name
		made.Parent = ReplicatedStorage
		return made
	end
	return ReplicatedStorage:WaitForChild(name)
end

Net.act = remote("RemoteEvent", "Act") :: RemoteEvent
Net.tell = remote("RemoteEvent", "Tell") :: RemoteEvent

return Net
