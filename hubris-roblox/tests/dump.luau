--!nocheck
-- Writes what stands in the pretend world as JSON (for tests/look.gd, which draws it with Godot) and its screens as a web page (for a browser).
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local function fontOf(o) local ok, n = pcall(function() return o.Font.Name end); return if ok then n else "Gotham" end
return function(Fake)
	local out = {}
	local written = {}
	function out.scene(path)
		local cam = Fake.game.Workspace.CurrentCamera
		local L = Fake.game:GetService("Lighting")
		local s = { cam = { cam.CFrame:GetComponents() }, fov = cam.FieldOfView, parts = {}, meshes = {}, amb = { L.Ambient.R, L.Ambient.G, L.Ambient.B } }
		for _, o in Fake.game.Workspace:GetDescendants() do
			if o:IsA("BasePart") and o.ClassName ~= "Terrain" and o.Transparency < 0.99 and o.CFrame.Position.Y > -100 then
				local kind = "b"
				if o.ClassName == "MeshPart" then
					local id = o:GetAttribute("_mesh")
					kind = tostring(id)
					if not s.meshes[kind] then
						local em = Fake.meshes[id]
						local v, c, f = {}, {}, {}
						for i, p in em.v do v[i * 3 - 2], v[i * 3 - 1], v[i * 3] = p.X, p.Y, p.Z end
						for i, p in em.c do c[i * 3 - 2], c[i * 3 - 1], c[i * 3] = p.R, p.G, p.B end
						for i, t in em.f do f[i * 3 - 2], f[i * 3 - 1], f[i * 3] = t[1] - 1, t[2] - 1, t[3] - 1 end
						s.meshes[kind] = { v = v, c = c, f = f }
					end
				elseif o:FindFirstChildOfClass("SpecialMesh") then kind = "s"
				elseif o.Shape.Name == "Ball" then kind = "s" elseif o.Shape.Name == "Cylinder" then kind = "c" end
				table.insert(s.parts, { kind, { o.CFrame:GetComponents() }, { o.Size.X, o.Size.Y, o.Size.Z }, { o.Color.R, o.Color.G, o.Color.B }, o.Transparency, if o.Material.Name == "Neon" then 1 elseif o.Material.Name == "ForceField" then 2 else 0 })
			end
		end
		fs.writeFile(path, serde.encode("json", s))
	end
	local function u2(u) return { u.X.Scale, u.X.Offset, u.Y.Scale, u.Y.Offset } end
	local function hex(c) return string.format("#%02x%02x%02x", math.clamp(c.R * 255, 0, 255), math.clamp(c.G * 255, 0, 255), math.clamp(c.B * 255, 0, 255)) end
	local function node(o)
		local x = { k = o.ClassName, kids = {} }
		if o:IsA("GuiObject") then
			if not o.Visible then return nil end
			x.size, x.pos, x.anchor = u2(o.Size), u2(o.Position), { o.AnchorPoint.X, o.AnchorPoint.Y }
			x.bg, x.clear, x.order, x.z, x.auto, x.clip, x.rot = hex(o.BackgroundColor3), o.BackgroundTransparency, o.LayoutOrder, o.ZIndex, o.AutomaticSize.Name, o.ClipsDescendants, o.Rotation
			if o:IsA("TextLabel") or o:IsA("TextButton") then x.text, x.ts, x.tc, x.font, x.ax, x.ay, x.tt, x.wrap, x.rich = o.Text, o.TextSize, hex(o.TextColor3), fontOf(o), o.TextXAlignment.Name, o.TextYAlignment.Name, o.TextTransparency, o.TextWrapped, o.RichText; x.stroke = o.TextStrokeTransparency end
			if o:IsA("ImageLabel") and o:GetAttribute("_img") then
				x.img, x.tint, x.faint, x.rect = o:GetAttribute("_img"), hex(o.ImageColor3), o.ImageTransparency, { o.ImageRectOffset.X, o.ImageRectOffset.Y, o.ImageRectSize.X, o.ImageRectSize.Y }
				end
		elseif o:IsA("UICorner") then x.r = if o.CornerRadius.Scale > 0 then 999 else o.CornerRadius.Offset
		elseif o:IsA("UIStroke") then x.c, x.t, x.clear = hex(o.Color), o.Thickness, o.Transparency
		elseif o:IsA("UIListLayout") then x.way, x.gap, x.ha, x.va = o.FillDirection.Name, o.Padding.Offset, o.HorizontalAlignment.Name, o.VerticalAlignment.Name
		elseif o:IsA("UIGridLayout") then x.cell, x.pad = u2(o.CellSize), u2(o.CellPadding)
		elseif o:IsA("UIPadding") then x.l, x.t = o.PaddingLeft.Offset, o.PaddingTop.Offset
		elseif o:IsA("UIScale") then x.s = o.Scale end
		for _, q in o:GetChildren() do local n = node(q); if n then table.insert(x.kids, n) end end
		return x
	end
	function out.gui(path, root)
		local l = {}
		for _, g in root:GetChildren() do if g:IsA("ScreenGui") and g.Enabled then local n = node(g); n.order = g.DisplayOrder; table.insert(l, n) end end
		local cam = Fake.game.Workspace.CurrentCamera
		local tan = math.tan(math.rad(cam.FieldOfView) / 2)
		for _, g in Fake.game.Workspace:GetDescendants() do -- what hangs in the air
			if g.ClassName == "BillboardGui" and g.Enabled then
				local at = cam.CFrame:PointToObjectSpace(g.Parent.CFrame.Position + g.StudsOffset)
				if at.Z < -1 and g.Parent.CFrame.Position.Y > -100 then
					local x, y = (at.X / -at.Z / tan / 16 * 9 + 1) * 800, (1 - at.Y / -at.Z / tan) * 450
					local n = node(g)
					local w, h = g.Size.X.Offset, g.Size.Y.Offset
					table.insert(l, { k = "ScreenGui", order = 0, kids = { { k = "Frame", size = { 0, w, 0, h }, pos = { 0, x - w / 2, 0, y - h / 2 }, anchor = { 0, 0 }, bg = "#000000", clear = 1, order = 0, z = 1, auto = "None", rot = 0, kids = n.kids } } })
				end
			end
		end
		for i, x in Fake.images do -- raw dots; tests/shots.sh makes pictures of them
			local f = string.match(path, "^(.*)/") .. `/img{i}_{x.w}x{x.h}.rgba`
			if x.b and not fs.isFile(f) then fs.writeFile(f, x.b) end
		end
		fs.writeFile(path, `<!doctype html><meta charset=utf-8><body style="margin:0;background:#56607a;overflow:hidden"><script>const DATA={serde.encode("json", l)}</script><script src="gui.js"></script>`)
	end
	return out
end
