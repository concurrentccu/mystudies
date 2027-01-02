-- Christmas add-on for Blossom: theme, string lights and falling snow.
-- Usage: Christmas(Blossom, Window) right after Blossom.new

local RunService = game:GetService("RunService")
local RGB = Color3.fromRGB

return function(Blossom, Window)
	Blossom.Themes.Christmas = {
		Background = RGB(18, 40, 32), Tab = RGB(13, 31, 25), Outline = RGB(58, 92, 72), Inline = RGB(25, 52, 41),
		Text = RGB(248, 242, 228), InactiveText = RGB(145, 170, 152), Accent = RGB(214, 52, 64), Element = RGB(31, 63, 49),
		Gradient = RGB(190, 196, 188), Shadow = RGB(0, 0, 0), HoveredElement = RGB(48, 88, 68),
	}
	if not table.find(Blossom.ThemeOrder, "Christmas") then
		table.insert(Blossom.ThemeOrder, 1, "Christmas")
	end
	Window:ApplyTheme("Christmas", true) -- overrides an autosaved theme

	local function frame(parent, props)
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		for key, value in props do f[key] = value end
		f.Parent = parent
		return f
	end

	local function round(f)
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.5, 0)
		corner.Parent = f
	end

	-- Plain frames don't take input, so clicks pass through to the menu.
	local layer = frame(Window.Root, {
		Name = "Festive", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		ClipsDescendants = true, ZIndex = 15,
	})

	-- String lights along the top edge
	frame(layer, { Position = UDim2.fromOffset(8, 3), Size = UDim2.new(1, -16, 0, 1), BackgroundColor3 = RGB(8, 18, 14) })
	local colors = { RGB(235, 64, 72), RGB(255, 196, 64), RGB(82, 200, 120), RGB(90, 165, 245) }
	local bulbs = {}
	for i = 1, 20 do
		local bulb = frame(layer, {
			Position = UDim2.new((i - 0.5) / 20, -3, 0, 3), Size = UDim2.fromOffset(6, 8),
			BackgroundColor3 = colors[(i - 1) % #colors + 1],
		})
		round(bulb)
		bulbs[i] = bulb
	end

	-- Snow
	local flakes = {}
	for i = 1, 35 do
		local size = math.random(2, 4)
		local f = frame(layer, {
			Size = UDim2.fromOffset(size, size), BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = math.random(45, 75) / 100,
		})
		round(f)
		flakes[i] = { Frame = f, X = math.random(), Y = math.random(), Speed = size * 0.018, Phase = math.random() * 6 }
	end

	local clock, step = 0, -1
	table.insert(Window.Connections, RunService.RenderStepped:Connect(function(dt)
		layer.Visible = Window.ThemeName == "Christmas"
		if not (layer.Visible and Window.Visible) then return end
		clock += dt

		for _, flake in flakes do
			flake.Y += flake.Speed * dt * 3
			if flake.Y > 1 then flake.Y, flake.X = -0.02, math.random() end
			flake.Frame.Position = UDim2.fromScale(flake.X + math.sin(clock + flake.Phase) * 0.012, flake.Y)
		end

		local now = math.floor(clock * 1.5)
		if now ~= step then
			step = now
			for i, bulb in bulbs do
				local base = colors[(i - 1) % #colors + 1]
				bulb.BackgroundColor3 = (i + now) % 2 == 0 and base or base:Lerp(Color3.new(0, 0, 0), 0.55)
			end
		end
	end))
end
