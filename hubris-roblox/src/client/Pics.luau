--!nocheck
-- The champions' portraits and the signs on abilities, painted into two pictures when the game starts.
-- Needs the same switch as the champions' shapes ("Mesh / Image APIs"); without it letters and emoji stand in.
local AssetService = game:GetService("AssetService")
local Shared = game.ReplicatedStorage.Shared
local P = require(Shared.Pictures)
local Figure = require(script.Parent.Figure)
local Ui = require(script.Parent.Ui)
local make = Ui.make
local Pics = {}
local sheet, art

local function picture(size, fill)
	local img = AssetService:CreateEditableImage({ Size = Vector2.new(size[1], size[2]) })
	if not img then error("no memory for pictures") end
	local b = buffer.create(size[1] * size[2] * 4)
	fill(b)
	img:WritePixelsBuffer(Vector2.zero, Vector2.new(size[1], size[2]), b)
	return img
end
function Pics.ready() -- once, true if there are pictures
	if sheet ~= nil then return sheet ~= false end
	local ok, why = pcall(function()
		art = picture(P.art, function(b)
			local runs, n = Figure.raw(P.runs)
			local at = 0
			for i = 0, n - 1 do
				local x = buffer.readu8(runs, i)
				local white = 0x00FFFFFF + (x // 16) * 17 * 0x1000000
				for _ = 0, x % 16 do buffer.writeu32(b, at, white); at += 4 end
			end
		end)
		sheet = picture(P.sheet, function(b)
			local pal = Figure.raw(P.palette)
			local dots, n = Figure.raw(require(Shared.Faces))
			local colours = {}
			for i = 0, 255 do colours[i] = buffer.readu8(pal, i * 3) + buffer.readu8(pal, i * 3 + 1) * 0x100 + buffer.readu8(pal, i * 3 + 2) * 0x10000 + 0xFF000000 end
			for i = 0, n - 1 do buffer.writeu32(b, i * 4, colours[buffer.readu8(dots, i)]) end
		end)
	end)
	if not ok then sheet = false; warn("Hubris: no pictures, using letters:", why) end
	return ok
end

local function show(img, i, across, cell, props)
	local l = make("ImageLabel", { BackgroundTransparency = 1, BorderSizePixel = 0, ImageRectOffset = Vector2.new(i % across * cell, i // across * cell), ImageRectSize = Vector2.new(cell, cell) })
	l.ImageContent = Content.fromObject(img)
	local parent = props.Parent
	for k, v in props do if k ~= "Parent" then l[k] = v end end
	l.Parent = parent
	return l
end
function Pics.face(hero, props, tall) -- a portrait, or nothing; tall: how much of its height to show
	if not Pics.ready() or not P.faces[hero] then return nil end
	local l = show(sheet, P.faces[hero], P.across, P.face, props)
	if tall then
		l.ImageRectOffset += Vector2.new(0, math.floor(P.face * (1 - tall)))
		l.ImageRectSize = Vector2.new(P.face, math.floor(P.face * tall))
	end
	return l
end
local function sign(name, colour, props)
	props.ImageColor3 = colour
	return show(art, P.signs[name], P.row, P.cell, props)
end
function Pics.word(hero, slot) return P.tiles[hero] and P.tiles[hero][slot][6] or "" end
-- An ability's tile: the colour says what it does, the shape behind how it is used, the sign what it is. Returns nothing if there are no pictures.
function Pics.tile(hero, slot, props, round)
	local t = P.tiles[hero] and P.tiles[hero][slot]
	if not t or not Pics.ready() then return nil end
	local c = Color3.new(t[3], t[4], t[5])
	local deep = if t[2] == "=rays" then 0.68 else 0.45
	local f = make("Frame", { BackgroundTransparency = 1, BorderSizePixel = 0 })
	if round then make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(c.R * deep, c.G * deep, c.B * deep), BorderSizePixel = 0, Parent = f }, { make("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
	else sign("=tile", Color3.new(c.R * deep, c.G * deep, c.B * deep), { Size = UDim2.fromScale(1, 1), Parent = f }) end
	local k = if round then 0.76 else 1
	sign(t[2], c, { Size = UDim2.fromScale(k, k), Position = UDim2.fromScale(0.5 - k / 2, 0.5 - k / 2), Parent = f })
	k = if round then 0.62 else 0.72
	for _, o in { 0.035, -0.02 } do sign(t[1], Color3.new(0.05, 0.04, 0.09), { Size = UDim2.fromScale(k + 0.02, k + 0.02), Position = UDim2.fromScale(0.49 - k / 2 + o, 0.49 - k / 2 + o), Parent = f }) end
	sign(t[1], Color3.new(1, 0.98, 0.9), { Size = UDim2.fromScale(k, k), Position = UDim2.fromScale(0.5 - k / 2, 0.5 - k / 2), Parent = f })
	local parent = props.Parent
	for n, v in props do if n ~= "Parent" then f[n] = v end end
	f.Parent = parent
	return f
end
return Pics
