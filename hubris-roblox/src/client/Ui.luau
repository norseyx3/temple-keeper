--!nocheck
-- Small helpers for building screens, and the colours they share.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Sounds = require(script.Parent.Sounds)
local Ui = {}
local rgb = Color3.fromRGB
Ui.INK, Ui.PANEL, Ui.LINE, Ui.GOLD, Ui.CREAM, Ui.DIM = rgb(17, 18, 32), rgb(33, 35, 58), rgb(78, 82, 122), rgb(255, 202, 92), rgb(250, 244, 230), rgb(172, 174, 200)
Ui.KIN, Ui.FOE, Ui.GOOD = rgb(84, 170, 255), rgb(255, 84, 72), rgb(110, 230, 130)
Ui.TITLE, Ui.BOLD, Ui.TEXT, Ui.FUN = Enum.Font.Merriweather, Enum.Font.GothamBold, Enum.Font.Gotham, Enum.Font.FredokaOne

function Ui.make(class, props, kids)
	local o = Instance.new(class)
	local parent
	for k, v in props or {} do if k == "Parent" then parent = v else o[k] = v end end
	for _, x in kids or {} do x.Parent = o end
	if parent then o.Parent = parent end
	return o
end
local make = Ui.make
function Ui.round(r) return make("UICorner", { CornerRadius = UDim.new(0, r or 8) }) end
function Ui.line(colour, thick) return make("UIStroke", { Color = colour or Ui.LINE, Thickness = thick or 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) end
function Ui.pad(n, m) return make("UIPadding", { PaddingLeft = UDim.new(0, n), PaddingRight = UDim.new(0, n), PaddingTop = UDim.new(0, m or n), PaddingBottom = UDim.new(0, m or n) }) end
function Ui.list(way, gap, across, along)
	return make("UIListLayout", { FillDirection = if way == "x" then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical, Padding = UDim.new(0, gap or 6), SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = across or Enum.HorizontalAlignment.Left, VerticalAlignment = along or Enum.VerticalAlignment.Top })
end
function Ui.screen(name, order)
	local gui = make("ScreenGui", { Name = name, ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = order or 1, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	local scale = make("UIScale", { Parent = gui })
	local function fit()
		local v = workspace.CurrentCamera.ViewportSize
		scale.Scale = math.clamp(math.min(v.Y / 900, v.X / 1500), 0.42, 2)
	end
	fit()
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	-- everything sits in one frame as large as the screen looks at this scale
	local all = make("Frame", { Name = "All", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = gui })
	local function size() local k = 1 / scale.Scale; all.Size = UDim2.fromScale(k, k) end
	size()
	scale:GetPropertyChangedSignal("Scale"):Connect(size)
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return all, gui, scale
end
function Ui.panel(props, kids)
	local p = make("Frame", { BackgroundColor3 = Ui.PANEL, BackgroundTransparency = 0.08, BorderSizePixel = 0 }, kids)
	Ui.round(12).Parent = p
	Ui.line().Parent = p
	local parent = props.Parent
	props.Parent = nil
	for k, v in props do p[k] = v end
	p.Parent = parent
	return p
end
function Ui.text(words, size, props)
	local t = make("TextLabel", { BackgroundTransparency = 1, Text = words, TextSize = size or 18, Font = Ui.TEXT, TextColor3 = Ui.CREAM, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(1, 0, 0, (size or 18) + 6) })
	local parent = props and props.Parent
	for k, v in props or {} do if k ~= "Parent" then t[k] = v end end
	t.Parent = parent
	return t
end
function Ui.button(words, props, fn)
	local b = make("TextButton", { BackgroundColor3 = Ui.PANEL, BorderSizePixel = 0, AutoButtonColor = true, Text = words, TextSize = 20, Font = Ui.BOLD, TextColor3 = Ui.CREAM, Size = UDim2.fromOffset(220, 48) })
	Ui.round(10).Parent = b
	local line = Ui.line()
	line.Parent = b
	local parent = props and props.Parent
	for k, v in props or {} do if k ~= "Parent" then b[k] = v end end
	b.Activated:Connect(function() Sounds.ui("click"); if fn then fn(b) end end)
	b.Parent = parent
	return b, line
end
function Ui.gold(b) b.BackgroundColor3 = Ui.GOLD; b.TextColor3 = Ui.INK; return b end
function Ui.scroll(props, layout)
	local s = make("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, ScrollBarImageColor3 = Ui.LINE, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y }, { layout })
	local parent = props.Parent
	for k, v in props do if k ~= "Parent" then s[k] = v end end
	s.Parent = parent
	return s
end
function Ui.clear(f) for _, x in f:GetChildren() do if x:IsA("GuiObject") then x:Destroy() end end end
function Ui.touch() return UserInputService.TouchEnabled and not UserInputService.MouseEnabled end
return Ui
