--!strict
-- Where everything stands. The world builder, the server and the client all read this.
local Rules = require(script.Parent.Rules)

local Layout = {}

Layout.PLOTS = 6
Layout.PLOT_RADIUS = 92 -- centre of the island to the centre of a garden
Layout.PLOT_WIDTH = 46
Layout.PLOT_DEPTH = 58
Layout.CELL = 5
Layout.AISLE = 5 -- the path down the middle
Layout.AGORA_RADIUS = 48
Layout.BED_TOP = 0.7 -- soil height above the garden floor

function Layout.plot(index: number): CFrame
	local angle = (index - 1) / Layout.PLOTS * math.pi * 2
	-- In a garden's own space, +Z points to the middle of the island.
	return CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -Layout.PLOT_RADIUS)
end

function Layout.cellOffset(cell: number): Vector3
	local col, row = Rules.colRow(cell)
	local x = (col - (Rules.COLS + 1) / 2) * Layout.CELL
	x += if col > Rules.COLS / 2 then Layout.AISLE / 2 else -Layout.AISLE / 2
	local z = Layout.PLOT_DEPTH / 2 - 9.5 - (row - 1) * (Layout.CELL + 0.6)
	return Vector3.new(x, Layout.BED_TOP, z)
end

function Layout.cellPosition(plot: number, cell: number): Vector3
	return (Layout.plot(plot) * CFrame.new(Layout.cellOffset(cell))).Position
end

function Layout.spawn(plot: number): CFrame
	-- Just inside the gate, looking down the garden.
	return Layout.plot(plot) * CFrame.new(0, 4, Layout.PLOT_DEPTH / 2 - 3)
end

-- Stalls stand around the altar. angle is in degrees.
export type Stall = { id: string, name: string, keeper: string, angle: number, color: Color3, action: string }
Layout.STALL_RADIUS = 31
Layout.stalls = {
	{ id = "seeds", name = "Demeter's Seeds", keeper = "Demeter", angle = 0, color = Color3.fromRGB(112, 168, 84), action = "Buy seeds" },
	{ id = "sell", name = "Hermes's Market", keeper = "Hermes", angle = 60, color = Color3.fromRGB(222, 168, 66), action = "Sell crops" },
	{ id = "gear", name = "Hephaestus's Forge", keeper = "Hephaestus", angle = 120, color = Color3.fromRGB(196, 92, 60), action = "Buy tools" },
	{ id = "beasts", name = "Artemis's Beasts", keeper = "Artemis", angle = 180, color = Color3.fromRGB(110, 134, 196), action = "Beasts and eggs" },
	{ id = "orders", name = "Pilgrims' Rest", keeper = "Pilgrim", angle = 240, color = Color3.fromRGB(176, 120, 170), action = "Pilgrim requests" },
	{ id = "temple", name = "Acolytes' Hall", keeper = "Acolyte", angle = 300, color = Color3.fromRGB(236, 232, 220), action = "Improve your garden" },
} :: { Stall }

function Layout.stall(index: number): CFrame
	-- Offset by half a step so the paths to the gardens stay clear.
	local angle = math.rad(Layout.stalls[index].angle + 30)
	return CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -Layout.STALL_RADIUS)
end

return Layout
