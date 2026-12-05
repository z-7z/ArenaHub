local UserInputService = game:GetService("UserInputService")
local TouchLayout = UserInputService.TouchEnabled

local Theme = require(script.Parent:WaitForChild("Theme"))
local State = require(script.Parent:WaitForChild("State"))
local Utils = require(script.Parent:WaitForChild("Utils"))
local Icons = require(script.Parent:WaitForChild("Icons"))

local PALETTE = Theme.Palette
local Hex = Utils.Hex

local Widgets = {}

local COLOR_PRESETS = {
	Hex("#FFB52E"), Hex("#FF5A5A"), Hex("#FF7AB8"), Hex("#A78BFA"),
	Hex("#4DA3FF"), Hex("#38E1D4"), Hex("#4ADE80"), Hex("#A3E635"),
	Hex("#FDE047"), Hex("#F2F2F2"), Hex("#9A9A9A"), Hex("#2B2B2B"),
}

local function Luminance(c)
	return 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
end

local function HexString(c)
	return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

function Widgets.ControlHeight(def)
	if def.Type == "Toggle" then
		return def.Desc and 56 or 46
	end
	if def.Type == "Slider" then
		return TouchLayout and 72 or 64
	end
	if TouchLayout and (def.Type == "Dropdown" or def.Type == "Textbox" or def.Type == "ColorPicker" or def.Type == "Keybind") then
		return 78
	end
	if def.Type == "Label" then
		return def.Height or 36
	end
	if def.Type == "Divider" then
		return 13
	end
	if def.Type == "Button" then
		return def.Desc and 60 or 48
	end
	return 48
end

local function StyleControlSurface(root)
	root.BackgroundColor3 = Hex("#151515")
	root.BackgroundTransparency = 0
	Utils.AddCorner(root, 9, "row")
	local stroke = Utils.AddStroke(root, PALETTE.BorderSoft, 1)
	root.MouseEnter:Connect(function()
		Utils.TweenObj(root, { BackgroundColor3 = Hex("#1B1B1B") }, 0.14)
		Utils.TweenObj(stroke, { Color = PALETTE.Border }, 0.14)
	end)
	root.MouseLeave:Connect(function()
		Utils.TweenObj(root, { BackgroundColor3 = Hex("#151515") }, 0.14)
		Utils.TweenObj(stroke, { Color = PALETTE.BorderSoft }, 0.14)
	end)
	return stroke
end

function Widgets.ClosePopup()
	if State.OpenPopup then
		local refs = State.OpenPopup
		State.OpenPopup = nil
		refs.Close()
	end
end

local function BuildToggle(parent, def)
	local root = Instance.new("Frame")
	root.Name = "Toggle"
	root.Size = UDim2.new(1, 0, 0, Widgets.ControlHeight(def))
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1
	StyleControlSurface(root)

	if def.Desc then
		Utils.CreateLabel(root, {
			Text = def.Text or "",
			TextSize = 14,
			Color = PALETTE.PrimaryText,
			Size = UDim2.new(1, -82, 0, 18),
			Position = UDim2.new(0, 12, 0, 3),
			ZIndex = 2,
		})
		Utils.CreateLabel(root, {
			Text = def.Desc,
			TextSize = 12,
			Color = PALETTE.SecondaryText,
			Size = UDim2.new(1, -82, 0, 16),
			Position = UDim2.new(0, 12, 0, 25),
			ZIndex = 2,
		})
	else
		Utils.CreateLabel(root, {
			Text = def.Text or "",
			TextSize = 14,
			Color = PALETTE.PrimaryText,
			Position = UDim2.new(0, 12, 0, 0),
			Size = UDim2.new(1, -82, 1, 0),
			ZIndex = 2,
		})
	end

	local pill = Utils.CreateButton(root, {
		Size = UDim2.new(0, 44, 0, 24),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Bg = PALETTE.ToggleOff,
		Corner = 13,
		ZIndex = 2,
	})

	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.BackgroundColor3 = PALETTE.KnobOff
	knob.BorderSizePixel = 0
	knob.ZIndex = 3
	Utils.AddCorner(knob, 9)
	knob.Parent = pill

	local toggleStroke = Utils.AddStroke(pill, PALETTE.Border, 1)
	local state = def.Default and true or false
	if state then
		pill.BackgroundColor3 = PALETTE.Accent
		toggleStroke.Color = PALETTE.Accent
		knob.BackgroundColor3 = PALETTE.White
		knob.Position = UDim2.new(0, 23, 0, 3)
	else
		knob.Position = UDim2.new(0, 3, 0, 3)
	end

	local refs = { Type = "Toggle", Root = root }

	local function refresh()
		if state then
			Utils.TweenObj(pill, { BackgroundColor3 = PALETTE.Accent }, 0.18)
			Utils.TweenObj(toggleStroke, { Color = PALETTE.Accent }, 0.18)
			Utils.TweenObj(knob, { Position = UDim2.new(0, 23, 0, 3), BackgroundColor3 = PALETTE.White }, 0.18)
		else
			Utils.TweenObj(pill, { BackgroundColor3 = PALETTE.ToggleOff }, 0.18)
			Utils.TweenObj(toggleStroke, { Color = PALETTE.Border }, 0.18)
			Utils.TweenObj(knob, { Position = UDim2.new(0, 3, 0, 3), BackgroundColor3 = PALETTE.KnobOff }, 0.18)
		end
	end

	function refs.Refresh()
		refresh()
	end

	function refs.Set(value, fire)
		state = value and true or false
		refresh()
		if fire ~= false and def.Callback then
			def.Callback(state)
		end
	end

	function refs.Get()
		return state
	end

	pill.Activated:Connect(function()
		refs.Set(not state, true)
	end)

	root.Parent = parent
	return refs
end

local function BuildSlider(parent, def)
	local minV = def.Min or 0
	local maxV = def.Max or 100
	if maxV <= minV then
		maxV = minV + 1
	end
	local inc = def.Increment or 1
	if inc <= 0 then
		inc = 1
	end

	local root = Instance.new("Frame")
	root.Name = "Slider"
	root.Size = UDim2.new(1, 0, 0, Widgets.ControlHeight(def))
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1
	StyleControlSurface(root)

	Utils.CreateLabel(root, {
		Text = def.Text or "",
		TextSize = 14,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(1, -150, 0, 20),
		Position = UDim2.new(0, 12, 0, 2),
		ZIndex = 2,
	})

	local valueLabel = Utils.CreateLabel(root, {
		Font = Enum.Font.Code,
		TextSize = 13,
		Color = PALETTE.TrackText,
		Size = UDim2.new(0, 110, 0, 20),
		Position = UDim2.new(1, -12, 0, 2),
		AnchorPoint = Vector2.new(1, 0),
		XAlignment = Enum.TextXAlignment.Right,
		ZIndex = 2,
	})

	local trackBtn = Utils.CreateButton(root, {
		Size = UDim2.new(1, -24, 0, 24),
		Position = UDim2.new(0, 12, 0, TouchLayout and 42 or 34),
		Transparency = 1,
		ZIndex = 2,
	})

	local trackBg = Instance.new("Frame")
	trackBg.BorderSizePixel = 0
	trackBg.BackgroundColor3 = Hex("#303030")
	trackBg.Size = UDim2.new(1, 0, 0, 5)
	trackBg.Position = UDim2.new(0, 0, 0, 8)
	trackBg.ZIndex = 3
	Utils.AddCorner(trackBg, 3)
	trackBg.Parent = trackBtn

	local fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	fill.BackgroundColor3 = PALETTE.Accent
	fill.Size = UDim2.new(0, 0, 0, 5)
	fill.Position = UDim2.new(0, 0, 0, 8)
	fill.ZIndex = 4
	Utils.AddCorner(fill, 3)
	fill.Parent = trackBtn
	Utils.RegisterAccent(fill, "bg")

	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.Position = UDim2.new(0, 0, 0.5, 0)
	knob.BackgroundColor3 = PALETTE.White
	knob.BorderSizePixel = 0
	knob.ZIndex = 5
	Utils.AddCorner(knob, 9)
	local knobStroke = Utils.AddStroke(knob, PALETTE.Accent, 2)
	Utils.RegisterAccent(knobStroke, "stroke")
	knob.Parent = trackBtn

	local refs = { Type = "Slider", Root = root, Min = minV, Max = maxV, Track = trackBtn }
	local value = def.Value or minV

	local function formatValue(v)
		local decimals = def.Decimals or 0
		return string.format("%." .. decimals .. "f", v) .. (def.Suffix or "")
	end

	local function applyVisual()
		local alpha = (value - minV) / (maxV - minV)
		fill.Size = UDim2.new(alpha, 0, 0, 5)
		knob.Position = UDim2.new(alpha, 0, 0.5, 0)
		valueLabel.Text = formatValue(value)
	end

	function refs.Set(newValue, fire)
		local v = math.clamp(newValue, minV, maxV)
		v = minV + math.floor((v - minV) / inc + 0.5) * inc
		v = math.clamp(v, minV, maxV)
		value = v
		applyVisual()
		if fire ~= false and def.Callback then
			def.Callback(value)
		end
	end

	function refs.Get()
		return value
	end

	function refs.ApplyFromInput(input)
		local absPos = trackBtn.AbsolutePosition
		local absSize = trackBtn.AbsoluteSize
		if absSize.X <= 0 then
			return
		end
		local alpha = math.clamp((input.Position.X - absPos.X) / absSize.X, 0, 1)
		refs.Set(minV + alpha * (maxV - minV), true)
	end

	trackBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			State.SliderDrag = refs
			refs.ApplyFromInput(input)
		end
	end)

	applyVisual()
	root.Parent = parent
	return refs
end

local function BuildDropdown(parent, def)
	local options = def.Options or {}

	local root = Instance.new("Frame")
	root.Name = "Dropdown"
	root.Size = UDim2.new(1, 0, 0, Widgets.ControlHeight(def))
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1
	StyleControlSurface(root)

	local section = parent.Parent

	Utils.CreateLabel(root, {
		Text = def.Text or "",
		TextSize = 14,
		Color = PALETTE.PrimaryText,
		Position = UDim2.new(0, 12, 0, TouchLayout and 4 or 0),
		Size = TouchLayout and UDim2.new(1, -24, 0, 20) or UDim2.new(1, -226, 1, 0),
		ZIndex = 2,
	})

	local face = Utils.CreateButton(root, {
		Size = TouchLayout and UDim2.new(1, -24, 0, 38) or UDim2.new(0, 190, 0, 36),
		AnchorPoint = TouchLayout and Vector2.new(0, 0) or Vector2.new(1, 0.5),
		Position = TouchLayout and UDim2.new(0, 12, 0, 34) or UDim2.new(1, -12, 0.5, 0),
		Bg = Hex("#191919"),
		Corner = 9,
		ZIndex = 2,
	})
	Utils.AddStroke(face, PALETTE.Border, 1)

	local faceLabel = Utils.CreateLabel(face, {
		Text = def.Value or options[1] or "",
		TextSize = 13,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(1, -34, 1, 0),
		Position = UDim2.new(0, 12, 0, 0),
		Truncate = true,
		ZIndex = 3,
	})

	Icons.Make(face, "chevron-down", 16, PALETTE.SecondaryText, UDim2.new(1, -20, 0.5, 0), Vector2.new(0.5, 0.5), 3)

	local popupWidth = TouchLayout and 190 or 190
	local popupHeight = #options * 42 + 8
	local popup = Instance.new("Frame")
	popup.Name = "DropdownPopup"
	popup.AnchorPoint = Vector2.new(1, 0)
	popup.Position = UDim2.new(1, -12, 1, 4)
	popup.Size = UDim2.new(0, popupWidth, 0, popupHeight)
	popup.BackgroundColor3 = Hex("#1B1B1B")
	popup.BorderSizePixel = 0
	popup.ClipsDescendants = true
	popup.Visible = false
	popup.ZIndex = 60
	Utils.AddCorner(popup, 10)
	Utils.AddStroke(popup, PALETTE.Border, 1)
	popup.Parent = root

	local value = def.Value or options[1]
	local refs = { Type = "Dropdown", Root = root }
	local checks = {}
	local optionRows = {}
	local optionLabels = {}

	local function refreshChecks()
		for i, option in ipairs(options) do
			local selected = option == value
			checks[i].Visible = selected
			optionRows[i].BackgroundTransparency = selected and 0 or 1
			optionRows[i].BackgroundColor3 = PALETTE.RowActive
			optionLabels[i].TextColor3 = selected and PALETTE.PrimaryText or PALETTE.TrackText
		end
	end

	for i, option in ipairs(options) do
		local btn = Utils.CreateButton(popup, {
			Size = UDim2.new(1, -8, 0, 40),
			Position = UDim2.new(0, 4, 0, 4 + (i - 1) * 42),
			Transparency = 1,
			Corner = 8,
			ZIndex = 61,
		})
		local optionLabel = Utils.CreateLabel(btn, {
			Text = option,
			TextSize = 13,
			Color = PALETTE.TrackText,
			Size = UDim2.new(1, -36, 1, 0),
			Position = UDim2.new(0, 12, 0, 0),
			Truncate = true,
			ZIndex = 62,
		})
		optionRows[i] = btn
		optionLabels[i] = optionLabel
		local check = Icons.Make(btn, "check", 16, PALETTE.Accent, UDim2.new(1, -20, 0.5, 0), Vector2.new(0.5, 0.5), 62)
		Utils.RegisterAccent(check, "tint")
		check.Visible = option == value
		checks[i] = check

		btn.MouseEnter:Connect(function()
			Utils.TweenObj(btn, { BackgroundColor3 = Hex("#242424"), BackgroundTransparency = 0 }, 0.12)
		end)
		btn.MouseLeave:Connect(function()
			Utils.TweenObj(btn, { BackgroundTransparency = 1 }, 0.12)
		end)
		btn.Activated:Connect(function()
			refs.Set(option, true)
			Widgets.ClosePopup()
		end)
	end

	function refs.Set(newValue, fire)
		value = newValue
		faceLabel.Text = tostring(newValue)
		refreshChecks()
		if fire ~= false and def.Callback then
			def.Callback(value)
		end
	end

	function refs.Get()
		return value
	end

	function refs.Close()
		if State.OpenPopup == refs then
			State.OpenPopup = nil
		end
		if section then
			section.ZIndex = 1
		end
		root.ZIndex = 1
		local tw = Utils.TweenObj(popup, { Size = UDim2.new(0, popupWidth, 0, 0) }, 0.16)
		tw.Completed:Connect(function()
			popup.Visible = false
		end)
	end

	local function open()
		Widgets.ClosePopup()
		State.OpenPopup = refs
		if section then
			section.ZIndex = 60
		end
		root.ZIndex = 60
		popup.Visible = true
		popup.Size = UDim2.new(0, popupWidth, 0, 0)
		Utils.TweenObj(popup, { Size = UDim2.new(0, popupWidth, 0, popupHeight) }, 0.18)
	end

	face.Activated:Connect(function()
		if State.OpenPopup == refs then
			Widgets.ClosePopup()
		else
			open()
		end
	end)
	face.MouseEnter:Connect(function()
		Utils.TweenObj(face, { BackgroundColor3 = Hex("#252525") }, 0.15)
	end)
	face.MouseLeave:Connect(function()
		Utils.TweenObj(face, { BackgroundColor3 = Hex("#191919") }, 0.15)
	end)

	root.Parent = parent
	return refs
end

local function BuildButton(parent, def)
	local root = Instance.new("Frame")
	root.Name = "Button"
	root.Size = UDim2.new(1, 0, 0, Widgets.ControlHeight(def))
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1

	local style = def.Style or "Secondary"
	local baseColor = Hex("#242424")
	local textColor = PALETTE.PrimaryText
	local outlineColor = PALETTE.Border
	if style == "Primary" then
		baseColor = PALETTE.Accent
		textColor = Hex("#201503")
		outlineColor = Utils.Shade(PALETTE.Accent, -0.2)
	elseif style == "Danger" then
		baseColor = PALETTE.DangerBg
		textColor = PALETTE.DangerText
		outlineColor = PALETTE.DangerBorder
	end

	local btn = Utils.CreateButton(root, {
		Text = def.Text or "Button",
		Font = Enum.Font.GothamSemibold,
		TextSize = 14,
		Color = textColor,
		Size = UDim2.new(1, 0, 0, 42),
		Position = UDim2.new(0, 0, 0, 3),
		Bg = baseColor,
		Corner = 9,
		CornerKind = "row",
		XAlignment = def.Icon and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
		ZIndex = 2,
	})
	local buttonStroke = Utils.AddStroke(btn, outlineColor, 1)
	if style == "Primary" then
		Utils.RegisterAccent(btn, "bg")
	end

	if def.Icon then
		Utils.AddPadding(btn, 42, 0, 14, 0)
		Icons.Make(btn, def.Icon, 17, textColor, UDim2.new(0, 21, 0.5, 0), Vector2.new(0.5, 0.5), 3)
	else
		Utils.AddPadding(btn, 14, 0, 14, 0)
	end

	local function currentBase()
		if style == "Primary" then
			return PALETTE.Accent
		end
		return baseColor
	end

	btn.MouseEnter:Connect(function()
		local hoverColor
		if style == "Primary" then
			hoverColor = Utils.Shade(currentBase(), 0.12)
		elseif style == "Danger" then
			hoverColor = Hex("#3A2020")
		else
			hoverColor = Hex("#303030")
		end
		Utils.TweenObj(btn, { BackgroundColor3 = hoverColor }, 0.14)
		Utils.TweenObj(buttonStroke, { Color = style == "Primary" and PALETTE.Accent or PALETTE.OuterBorder }, 0.14)
	end)
	btn.MouseLeave:Connect(function()
		Utils.TweenObj(btn, { BackgroundColor3 = currentBase() }, 0.14)
		Utils.TweenObj(buttonStroke, { Color = outlineColor }, 0.14)
	end)
	btn.Activated:Connect(function()
		Utils.TweenObj(btn, { BackgroundColor3 = Utils.Shade(currentBase(), -0.1) }, 0.06)
		task.delay(0.08, function()
			Utils.TweenObj(btn, { BackgroundColor3 = currentBase() }, 0.13)
		end)
		if def.Callback then
			def.Callback()
		end
	end)

	if def.Desc then
		Utils.CreateLabel(root, {
			Text = def.Desc,
			TextSize = 11,
			Color = PALETTE.SecondaryText,
			Size = UDim2.new(1, -8, 0, 14),
			Position = UDim2.new(0, 4, 0, 45),
			ZIndex = 2,
		})
	end

	local refs = { Type = "Button", Root = root, Button = btn }
	function refs.Set() end
	function refs.Get()
		return nil
	end

	root.Parent = parent
	return refs
end

local function BuildTextbox(parent, def)
	local root = Instance.new("Frame")
	root.Name = "Textbox"
	root.Size = UDim2.new(1, 0, 0, Widgets.ControlHeight(def))
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1
	StyleControlSurface(root)

	if def.Text then
		Utils.CreateLabel(root, {
			Text = def.Text,
			TextSize = 14,
			Color = PALETTE.PrimaryText,
			Position = UDim2.new(0, 12, 0, TouchLayout and 4 or 0),
			Size = TouchLayout and UDim2.new(1, -24, 0, 20) or UDim2.new(1, -238, 1, 0),
			ZIndex = 2,
		})
	end

	local box = Instance.new("TextBox")
	box.AnchorPoint = TouchLayout and Vector2.new(0, 0) or Vector2.new(1, 0.5)
	box.Position = TouchLayout and UDim2.new(0, 12, 0, 34) or UDim2.new(1, -12, 0.5, 0)
	box.Size = TouchLayout and UDim2.new(1, -24, 0, 38) or UDim2.new(0, 200, 0, 36)
	box.BackgroundColor3 = PALETTE.InputBg
	box.BorderSizePixel = 0
	box.Font = Enum.Font.Gotham
	box.TextSize = 13
	box.TextColor3 = PALETTE.PrimaryText
	box.PlaceholderColor3 = PALETTE.SecondaryText
	box.PlaceholderText = def.Placeholder or ""
	box.Text = def.Default or ""
	box.ClearTextOnFocus = false
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.ZIndex = 2
	Utils.AddCorner(box, 9)
	local inputStroke = Utils.AddStroke(box, PALETTE.Border, 1)
	if def.Icon then
		Utils.AddPadding(box, 34, 0, 10, 0)
		Icons.Make(box, def.Icon, 16, PALETTE.SecondaryText, UDim2.new(0, 18, 0.5, 0), Vector2.new(0.5, 0.5), 3)
	else
		Utils.AddPadding(box, 10, 0, 10, 0)
	end
	box.Parent = root

	local refs = { Type = "Textbox", Root = root, Box = box }
	function refs.Set(v)
		box.Text = tostring(v or "")
	end
	function refs.Get()
		return box.Text
	end

	box.Focused:Connect(function()
		Utils.TweenObj(inputStroke, { Color = PALETTE.Accent }, 0.14)
	end)
	box.FocusLost:Connect(function(enterPressed)
		Utils.TweenObj(inputStroke, { Color = PALETTE.Border }, 0.14)
		if enterPressed and def.Callback then
			def.Callback(box.Text)
		end
	end)

	if def.OnChanged then
		box:GetPropertyChangedSignal("Text"):Connect(function()
			def.OnChanged(box.Text)
		end)
	end

	root.Parent = parent
	return refs
end

local function BuildColorPicker(parent, def)
	local root = Instance.new("Frame")
	root.Name = "ColorPicker"
	root.Size = UDim2.new(1, 0, 0, Widgets.ControlHeight(def))
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1
	StyleControlSurface(root)

	local section = parent.Parent

	Utils.CreateLabel(root, {
		Text = def.Text or "",
		TextSize = 14,
		Color = PALETTE.PrimaryText,
		Position = UDim2.new(0, 12, 0, TouchLayout and 4 or 0),
		Size = TouchLayout and UDim2.new(1, -24, 0, 20) or UDim2.new(1, -194, 1, 0),
		ZIndex = 2,
	})

	local current = def.Value or Hex("#FFB52E")

	local swatch = Utils.CreateButton(root, {
		Size = TouchLayout and UDim2.new(1, -24, 0, 38) or UDim2.new(0, 148, 0, 34),
		AnchorPoint = TouchLayout and Vector2.new(0, 0) or Vector2.new(1, 0.5),
		Position = TouchLayout and UDim2.new(0, 12, 0, 34) or UDim2.new(1, -12, 0.5, 0),
		Bg = current,
		Corner = 9,
		ZIndex = 2,
	})
	Utils.AddStroke(swatch, PALETTE.Border, 1)

	local hexLabel = Utils.CreateLabel(swatch, {
		Font = Enum.Font.Code,
		TextSize = 12,
		Size = UDim2.new(1, 0, 1, 0),
		XAlignment = Enum.TextXAlignment.Center,
		ZIndex = 3,
	})

	local cols = TouchLayout and 3 or 4
	local rows = math.ceil(#COLOR_PRESETS / cols)
	local popupW = 8 + cols * 52 + (cols - 1) * 6 + 8
	local popupH = 8 + rows * 26 + (rows - 1) * 6 + 8

	local popup = Instance.new("Frame")
	popup.Name = "ColorPopup"
	popup.AnchorPoint = Vector2.new(1, 0)
	popup.Position = UDim2.new(1, -12, 1, 4)
	popup.Size = UDim2.new(0, popupW, 0, popupH)
	popup.BackgroundColor3 = Hex("#1B1B1B")
	popup.BorderSizePixel = 0
	popup.ClipsDescendants = true
	popup.Visible = false
	popup.ZIndex = 60
	Utils.AddCorner(popup, 10)
	Utils.AddStroke(popup, PALETTE.Border, 1)
	popup.Parent = root

	local refs = { Type = "ColorPicker", Root = root }

	local function refreshSwatch()
		swatch.BackgroundColor3 = current
		hexLabel.Text = HexString(current)
		if Luminance(current) > 0.6 then
			hexLabel.TextColor3 = Hex("#151515")
		else
			hexLabel.TextColor3 = PALETTE.White
		end
	end

	for i, preset in ipairs(COLOR_PRESETS) do
		local col = (i - 1) % cols
		local row = math.floor((i - 1) / cols)
		local btn = Utils.CreateButton(popup, {
			Size = UDim2.new(0, 52, 0, 26),
			Position = UDim2.new(0, 8 + col * 58, 0, 8 + row * 32),
			Bg = preset,
			Corner = 7,
			ZIndex = 61,
		})
		local presetColor = preset
		btn.Activated:Connect(function()
			refs.Set(presetColor, true)
			Widgets.ClosePopup()
		end)
	end

	function refs.Set(v, fire)
		current = v
		refreshSwatch()
		if fire ~= false and def.Callback then
			def.Callback(current)
		end
	end

	function refs.Get()
		return current
	end

	function refs.Close()
		if State.OpenPopup == refs then
			State.OpenPopup = nil
		end
		if section then
			section.ZIndex = 1
		end
		root.ZIndex = 1
		local tw = Utils.TweenObj(popup, { Size = UDim2.new(0, popupW, 0, 0) }, 0.16)
		tw.Completed:Connect(function()
			popup.Visible = false
		end)
	end

	local function open()
		Widgets.ClosePopup()
		State.OpenPopup = refs
		if section then
			section.ZIndex = 60
		end
		root.ZIndex = 60
		popup.Visible = true
		popup.Size = UDim2.new(0, popupW, 0, 0)
		Utils.TweenObj(popup, { Size = UDim2.new(0, popupW, 0, popupH) }, 0.18)
	end

	swatch.Activated:Connect(function()
		if State.OpenPopup == refs then
			Widgets.ClosePopup()
		else
			open()
		end
	end)

	refreshSwatch()
	root.Parent = parent
	return refs
end

local function BuildKeybind(parent, def)
	local root = Instance.new("Frame")
	root.Name = "Keybind"
	root.Size = UDim2.new(1, 0, 0, Widgets.ControlHeight(def))
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1
	StyleControlSurface(root)

	Utils.CreateLabel(root, {
		Text = def.Text or "",
		TextSize = 14,
		Color = PALETTE.PrimaryText,
		Position = UDim2.new(0, 12, 0, TouchLayout and 4 or 0),
		Size = TouchLayout and UDim2.new(1, -24, 0, 20) or UDim2.new(1, -190, 1, 0),
		ZIndex = 2,
	})

	local btn = Utils.CreateButton(root, {
		Size = TouchLayout and UDim2.new(1, -24, 0, 38) or UDim2.new(0, 150, 0, 36),
		AnchorPoint = TouchLayout and Vector2.new(0, 0) or Vector2.new(1, 0.5),
		Position = TouchLayout and UDim2.new(0, 12, 0, 34) or UDim2.new(1, -12, 0.5, 0),
		Bg = PALETTE.InputBg,
		Corner = 8,
		ZIndex = 2,
	})
	local keyStroke = Utils.AddStroke(btn, PALETTE.Border, 1)

	local keyLabel = Utils.CreateLabel(btn, {
		Font = Enum.Font.Code,
		TextSize = 13,
		Color = PALETTE.TrackText,
		Size = UDim2.new(1, 0, 1, 0),
		XAlignment = Enum.TextXAlignment.Center,
		ZIndex = 3,
	})

	local current = def.Key

	local function displayName()
		if current then
			return current.Name
		end
		return "None"
	end

	keyLabel.Text = displayName()

	local refs = { Type = "Keybind", Root = root }
	function refs.Set(v, fire)
		current = v
		keyLabel.Text = displayName()
		Utils.TweenObj(keyStroke, { Color = PALETTE.Border }, 0.12)
		if fire ~= false and def.Callback then
			def.Callback(current)
		end
	end
	function refs.Get()
		return current
	end

	btn.Activated:Connect(function()
		if TouchLayout then
			keyLabel.Text = "Keyboard only"
			return
		end
		State.ListeningBind = refs
		keyLabel.Text = "Press a key"
		Utils.TweenObj(keyStroke, { Color = PALETTE.Accent }, 0.12)
	end)
	btn.MouseEnter:Connect(function()
		Utils.TweenObj(btn, { BackgroundColor3 = Hex("#222222") }, 0.15)
	end)
	btn.MouseLeave:Connect(function()
		Utils.TweenObj(btn, { BackgroundColor3 = PALETTE.InputBg }, 0.15)
	end)

	root.Parent = parent
	return refs
end

local function BuildLabelControl(parent, def)
	local root = Instance.new("Frame")
	root.Name = "Label"
	root.Size = UDim2.new(1, 0, 0, Widgets.ControlHeight(def))
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1

	local label = Utils.CreateLabel(root, {
		Text = def.Text or "",
		TextSize = def.TextSize or 13,
		Color = PALETTE.SecondaryText,
		Size = UDim2.new(1, 0, 1, 0),
		YAlignment = Enum.TextYAlignment.Top,
		Wrapped = true,
		ZIndex = 2,
	})

	local refs = { Type = "Label", Root = root }
	function refs.Set(v)
		label.Text = tostring(v or "")
	end
	function refs.Get()
		return label.Text
	end

	root.Parent = parent
	return refs
end

local function BuildDivider(parent, def)
	local root = Instance.new("Frame")
	root.Name = "Divider"
	root.Size = UDim2.new(1, 0, 0, 13)
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1

	local line = Instance.new("Frame")
	line.BorderSizePixel = 0
	line.BackgroundColor3 = PALETTE.Border
	line.Size = UDim2.new(1, 0, 0, 1)
	line.Position = UDim2.new(0, 0, 0, 6)
	line.ZIndex = 2
	line.Parent = root

	local refs = { Type = "Divider", Root = root }
	function refs.Set() end
	function refs.Get()
		return nil
	end

	root.Parent = parent
	return refs
end

local ControlBuilders = {
	Toggle = BuildToggle,
	Slider = BuildSlider,
	Dropdown = BuildDropdown,
	Button = BuildButton,
	Textbox = BuildTextbox,
	ColorPicker = BuildColorPicker,
	Keybind = BuildKeybind,
	Label = BuildLabelControl,
	Divider = BuildDivider,
}

function Widgets.BuildControl(parent, ctrlDef, tab, order)
	local builder = ControlBuilders[ctrlDef.Type]
	if not builder then
		return nil
	end
	local refs = builder(parent, ctrlDef, tab)
	refs.Root.LayoutOrder = order
	refs.Type = ctrlDef.Type
	if ctrlDef.Id then
		State.ControlRefs[ctrlDef.Id] = refs
		tab.ControlRefs[ctrlDef.Id] = refs
	end
	return refs
end

function Widgets.BuildSection(scroll, def, tab, order)
	local startY = def.Subtitle and 56 or 44
	local total = startY + 14
	local controls = def.Controls or {}
	for i, ctrl in ipairs(controls) do
		total = total + Widgets.ControlHeight(ctrl)
		if i > 1 then
			total = total + 8
		end
	end

	local section = Instance.new("Frame")
	section.Name = "Section"
	section.Size = UDim2.new(1, 0, 0, total)
	section.LayoutOrder = order
	section.BackgroundColor3 = PALETTE.SectionBg
	section.BorderSizePixel = 0
	section.ZIndex = 1
	Utils.AddCorner(section, Theme.Sizes.CornerCard, "card")
	Utils.AddStroke(section, PALETTE.Border, 1)

	Utils.CreateLabel(section, {
		Text = def.Title or "",
		Font = Enum.Font.GothamSemibold,
		TextSize = 14,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(0, 340, 0, 20),
		Position = UDim2.new(0, 16, 0, 12),
		ZIndex = 2,
	})

	if def.Subtitle then
		Utils.CreateLabel(section, {
			Text = def.Subtitle,
			TextSize = 12,
			Color = PALETTE.SecondaryText,
			Size = UDim2.new(1, -32, 0, 16),
			Position = UDim2.new(0, 16, 0, 34),
			ZIndex = 2,
		})
	end

	local container = Instance.new("Frame")
	container.Name = "Controls"
	container.Position = UDim2.new(0, 16, 0, startY)
	container.Size = UDim2.new(1, -32, 1, -(startY + 14))
	container.BackgroundTransparency = 1
	container.BorderSizePixel = 0
	container.ZIndex = 1

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	layout.VerticalAlignment = Enum.VerticalAlignment.Top
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 8)
	layout.Parent = container

	container.Parent = section

	for i, ctrlDef in ipairs(controls) do
		Widgets.BuildControl(container, ctrlDef, tab, i)
	end

	section.Parent = scroll
	return section, container
end

function Widgets.SetControlById(id, value, fire)
	local refs = State.ControlRefs[id]
	if refs and refs.Set then
		refs.Set(value, fire)
	end
end

function Widgets.HandleInputChanged(input)
	if State.SliderDrag then
		State.SliderDrag.ApplyFromInput(input)
		return true
	end
	return false
end

function Widgets.HandleInputEnded(input)
	if input.UserInputType ~= Enum.UserInputType.MouseButton1
		and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	if State.SliderDrag then
		State.SliderDrag = nil
	end
end

function Widgets.HandleInputBegan(input, gameProcessed)
	if State.ListeningBind then
		if input.UserInputType == Enum.UserInputType.Keyboard then
			local refs = State.ListeningBind
			State.ListeningBind = nil
			refs.Set(input.KeyCode, true)
		end
		return
	end
	if gameProcessed then
		return
	end
	if Theme.Settings.ToggleKey and input.KeyCode == Theme.Settings.ToggleKey and not UserInputService:GetFocusedTextBox() then
		if State.UI.ToggleVisibility then
			State.UI.ToggleVisibility()
		elseif State.UI.Container then
			State.UI.Container.Visible = not State.UI.Container.Visible
		end
	end
end

return Widgets
