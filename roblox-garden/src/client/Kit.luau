--!strict
-- Small helpers for building the interface, and the look they share.
local Sounds = require(script.Parent.Sounds)

local Kit = {}

local rgb = Color3.fromRGB
Kit.colors = {
	paper = rgb(250, 243, 226),
	card = rgb(255, 252, 243),
	line = rgb(214, 196, 158),
	ink = rgb(64, 48, 44),
	soft = rgb(122, 100, 88),
	blue = rgb(62, 98, 162),
	gold = rgb(222, 166, 58),
	green = rgb(92, 154, 80),
	red = rgb(192, 80, 70),
	off = rgb(176, 168, 156),
	white = rgb(255, 255, 255),
	faith = rgb(128, 108, 200),
}
Kit.title = Enum.Font.Fondamento
Kit.bold = Enum.Font.BuilderSansBold
Kit.text = Enum.Font.BuilderSansMedium

type Props = { [string]: any }

-- make("Frame", { Size = ... }, { children }) sets the properties and returns the instance.
function Kit.make(className: string, props: Props, children: { Instance }?): any
	local made = Instance.new(className :: any) :: any
	if made:IsA("GuiObject") then
		made.BorderSizePixel = 0
	end
	local parent = props.Parent
	for key, value in props do
		if key ~= "Parent" then
			made[key] = value
		end
	end
	for _, child in children or {} do
		child.Parent = made
	end
	made.Parent = parent
	return made
end
local make = Kit.make

function Kit.corner(radius: number): Instance
	return make("UICorner", { CornerRadius = UDim.new(0, radius) })
end

function Kit.stroke(color: Color3, thickness: number?): Instance
	return make("UIStroke", { Color = color, Thickness = thickness or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

function Kit.pad(x: number, y: number?): Instance
	return make("UIPadding", {
		PaddingLeft = UDim.new(0, x),
		PaddingRight = UDim.new(0, x),
		PaddingTop = UDim.new(0, y or x),
		PaddingBottom = UDim.new(0, y or x),
	})
end

function Kit.list(gap: number, across: boolean?, align: Enum.HorizontalAlignment?): Instance
	return make("UIListLayout", {
		Padding = UDim.new(0, gap),
		FillDirection = if across then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical,
		HorizontalAlignment = align or Enum.HorizontalAlignment.Left,
		VerticalAlignment = if across then Enum.VerticalAlignment.Center else Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
end

function Kit.label(text: string, size: number, props: Props?): any
	local all: Props = {
		BackgroundTransparency = 1,
		Text = text,
		TextSize = size,
		Font = Kit.text,
		TextColor3 = Kit.colors.ink,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, size + 4),
	}
	for key, value in props or {} do
		all[key] = value
	end
	return make("TextLabel", all)
end

function Kit.button(text: string, color: Color3, props: Props?, onClick: (() -> ())?): any
	local all: Props = {
		BackgroundColor3 = color,
		Text = text,
		TextSize = 18,
		Font = Kit.bold,
		TextColor3 = Kit.colors.white,
		AutoButtonColor = true,
		Size = UDim2.fromOffset(110, 40),
	}
	for key, value in props or {} do
		all[key] = value
	end
	local button = make("TextButton", all, { Kit.corner(10) })
	if onClick then
		button.Activated:Connect(function()
			Sounds.play("click")
			onClick()
		end)
	end
	return button
end

function Kit.clear(holder: Instance)
	for _, child in holder:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

-- A scrolling column that grows with what is inside.
function Kit.scroll(props: Props): any
	local all: Props = {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = Kit.colors.line,
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}
	for key, value in props do
		all[key] = value
	end
	return make("ScrollingFrame", all)
end

return Kit
