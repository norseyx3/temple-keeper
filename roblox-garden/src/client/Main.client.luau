--!strict
-- Starts everything on the player's side.
local ProximityPromptService = game:GetService("ProximityPromptService")

local Creatures = require(script.Parent.Creatures)
local GardenView = require(script.Parent.GardenView)
local Hands = require(script.Parent.Hands)
local Hud = require(script.Parent.Hud)
local Panels = require(script.Parent.Panels)
local SkyView = require(script.Parent.SkyView)
local Sounds = require(script.Parent.Sounds)
local State = require(script.Parent.State)

GardenView.start()
Creatures.start()
SkyView.start()
Hud.start()
Panels.start()
Hands.start()

-- Every stall has a prompt named after the window it opens.
ProximityPromptService.PromptTriggered:Connect(function(prompt)
	Panels.open(prompt.Name)
end)

State.on("welcome", Sounds.music)
State.on("changed:settings", Sounds.music)

-- Listen last, so nothing arrives before the screens are ready for it.
State.start()
