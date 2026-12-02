local UserInputService = game:GetService("UserInputService")

local Helpers = require("Utilities.Helpers")
local Base = require("Components.Base")
local Animations = require("Services.Animations")

local ColorPicker = setmetatable({}, {
	__index = Base,
})
ColorPicker.__index = ColorPicker

local PANEL_WIDTH = 244
local PANEL_HEIGHT = 238
local SATURATION_SIZE = Vector2.new(220, 104)

local HUE_SEQUENCE = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 59, 59)),
	ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 233, 59)),
	ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(59, 255, 106)),
	ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(59, 249, 255)),
	ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(59, 106, 255)),
	ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 59, 220)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 59, 59)),
})

function ColorPicker:Close()
	if self.Panel then
		local panel = self.Panel
		self.Panel = nil
		self.PanelHovered = false
		panel:Destroy()
	end
end

function ColorPicker:Open()
	self:Close()
	local theme = self.Theme
	local window = self.Window
	local scale = window.Scale and window.Scale.Scale or 1
	local layer = window.PopupLayer

	local panel = Helpers.Create("Frame", {
		Name = "ColorPanel",
		BackgroundColor3 = theme:Get("SurfaceAlt"),
		Size = UDim2.fromOffset(PANEL_WIDTH, PANEL_HEIGHT),
		ZIndex = 80,
		Parent = layer,
	})
	Helpers.Corner(panel, 12)
	local panelStroke = Helpers.Stroke(panel, theme:Get("BorderStrong"), 1, 0.15)
	Helpers.Padding(panel, 12)
	self.Panel = panel

	panel.MouseEnter:Connect(function()
		self.PanelHovered = true
	end)
	panel.MouseLeave:Connect(function()
		self.PanelHovered = false
	end)

	local panelScale = Helpers.Scale(panel)
	panelScale.Scale = 0.94
	Animations.Tween(panelScale, {
		Scale = 1,
	}, 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

	local hueBase = Helpers.Create("Frame", {
		Name = "Saturation",
		BackgroundColor3 = Color3.fromRGB(255, 0, 0),
		Size = UDim2.fromOffset(SATURATION_SIZE.X, SATURATION_SIZE.Y),
		Parent = panel,
	})
	Helpers.Corner(hueBase, 9)
	local whiteOverlay = Helpers.Create("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		Size = UDim2.fromScale(1, 1),
		Parent = hueBase,
	})
	Helpers.Corner(whiteOverlay, 9)
	Helpers.Create("UIGradient", {
		Color = Helpers.Sequence(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255)),
		Transparency = Helpers.TransparencySequence(0, 1),
		Rotation = 0,
		Parent = whiteOverlay,
	})
	local blackOverlay = Helpers.Create("Frame", {
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		Size = UDim2.fromScale(1, 1),
		Parent = hueBase,
	})
	Helpers.Corner(blackOverlay, 9)
	Helpers.Create("UIGradient", {
		Transparency = Helpers.TransparencySequence(1, 0),
		Rotation = 90,
		Parent = blackOverlay,
	})

	local marker = Helpers.Create("Frame", {
		Name = "Marker",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(12, 12),
		Parent = hueBase,
	})
	Helpers.Circle(marker)
	Helpers.Stroke(marker, Color3.fromRGB(255, 255, 255), 2, 0)

	local hueBar = Helpers.Create("Frame", {
		Name = "Hue",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		Position = UDim2.fromOffset(0, SATURATION_SIZE.Y + 12),
		Size = UDim2.fromOffset(SATURATION_SIZE.X, 10),
		Parent = panel,
	})
	Helpers.Corner(hueBar, 5)
	Helpers.Create("UIGradient", {
		Color = HUE_SEQUENCE,
		Rotation = 0,
		Parent = hueBar,
	})
	local hueMarker = Helpers.Create("Frame", {
		Name = "HueMarker",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		Parent = hueBar,
	})
	Helpers.Circle(hueMarker)
	Helpers.Stroke(hueMarker, Color3.fromRGB(255, 255, 255), 2, 0)

	local preview = Helpers.Create("Frame", {
		Name = "Preview",
		BackgroundColor3 = self.Color,
		Position = UDim2.fromOffset(0, SATURATION_SIZE.Y + 34),
		Size = UDim2.fromOffset(28, 28),
		Parent = panel,
	})
	Helpers.Corner(preview, 8)
	local previewStroke = Helpers.Stroke(preview, theme:Get("BorderStrong"), 1, 0.2)

	local hexLabel = Helpers.Label({
		Font = theme:Font("Medium"),
		Text = Helpers.ToHex(self.Color),
		TextSize = 11,
		TextColor3 = theme:Get("Text"),
		Position = UDim2.fromOffset(38, SATURATION_SIZE.Y + 34),
		Size = UDim2.new(1, -38, 0, 14),
		Parent = panel,
	})
	Helpers.Label({
		Font = theme:Font("Regular"),
		Text = "Drag to adjust. Updates live.",
		TextSize = 9,
		TextColor3 = theme:Get("TextDim"),
		Position = UDim2.fromOffset(38, SATURATION_SIZE.Y + 47),
		Size = UDim2.new(1, -38, 0, 12),
		Parent = panel,
	})

	local done = Helpers.Create("TextButton", {
		Name = "Done",
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = theme:Get("Inverse"),
		AutoButtonColor = false,
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 26),
		Text = "",
		Parent = panel,
	})
	Helpers.Corner(done, 8)
	Helpers.Label({
		Font = theme:Font("Medium"),
		Text = "Done",
		TextSize = 10,
		TextColor3 = theme:Get("InverseText"),
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		Parent = done,
	})
	done.MouseButton1Click:Connect(function()
		self:Close()
	end)

	self.Cleanup:AddFunction(function()
		if panel and panel.Parent then
			panel:Destroy()
		end
	end)

	self.HueBase = hueBase
	self.Marker = marker
	self.HueMarker = hueMarker
	self.Preview = preview
	self.HexLabel = hexLabel
	self.PanelStroke = panelStroke

	local hue, saturation, value = self.Color:ToHSV()
	self.Hue = hue
	self.Saturation = saturation
	self.Value = value

	local function paint()
		hueBase.BackgroundColor3 = Color3.fromHSV(self.Hue, 1, 1)
		marker.Position = UDim2.fromScale(self.Saturation, 1 - self.Value)
		hueMarker.Position = UDim2.fromScale(self.Hue, 0.5)
		preview.BackgroundColor3 = self.Color
		hexLabel.Text = Helpers.ToHex(self.Color)
		self.Swatch.BackgroundColor3 = self.Color
		self.SwatchStroke.Color = theme:Get("BorderStrong")
	end

	function self:ApplyColour(animated, silent)
		local colour = Color3.fromHSV(self.Hue, self.Saturation, self.Value)
		self.Color = colour
		self.HexColor = Helpers.ToHex(colour)
		paint()
		if not silent then
			self.Changed:Fire(colour, self.HexColor)
			Helpers.SafeCall(self.Callback, colour, self.HexColor)
		end
	end

	local function updateSaturation(positionX, positionY)
		local rect = hueBase.AbsolutePosition
		local size = hueBase.AbsoluteSize
		self.Saturation = math.clamp((positionX - rect.X) / math.max(size.X, 1), 0, 1)
		self.Value = 1 - math.clamp((positionY - rect.Y) / math.max(size.Y, 1), 0, 1)
		self:ApplyColour(true)
	end

	local function updateHue(positionX)
		local rect = hueBar.AbsolutePosition
		local size = math.max(hueBar.AbsoluteSize.X, 1)
		self.Hue = math.clamp((positionX - rect.X) / size, 0, 0.9999)
		self:ApplyColour(true)
	end

	local draggingMode = nil

	hueBase.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		draggingMode = "saturation"
		updateSaturation(input.Position.X, input.Position.Y)
	end)

	hueBar.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		draggingMode = "hue"
		updateHue(input.Position.X)
	end)

	local connection = UserInputService.InputChanged:Connect(function(input)
		if not draggingMode then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if not hueBase.Parent then
			return
		end
		if draggingMode == "hue" then
			updateHue(input.Position.X)
		else
			updateSaturation(input.Position.X, input.Position.Y)
		end
	end)
	local ended = UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingMode = nil
		end
	end)

	self.Cleanup:AddFunction(function()
		connection:Disconnect()
		ended:Disconnect()
	end)

	local scaleValue = scale
	local layerPosition = layer.AbsolutePosition
	local anchorPosition = self.Frame.AbsolutePosition
	local x = (anchorPosition.X - layerPosition.X) / scaleValue
	local y = (anchorPosition.Y - layerPosition.Y + self.Frame.AbsoluteSize.Y + 6) / scaleValue
	local windowWidth = window.Root.AbsoluteSize.X / scaleValue
	local windowHeight = window.Root.AbsoluteSize.Y / scaleValue
	x = math.clamp(x, 8, math.max(8, windowWidth - PANEL_WIDTH - 8))
	if y + PANEL_HEIGHT > windowHeight - 8 then
		y = math.max(8, (anchorPosition.Y - layerPosition.Y) / scaleValue - PANEL_HEIGHT - 6)
	end
	panel.Position = UDim2.fromOffset(x, y)

	paint()
	return panel
end

function ColorPicker:Set(color, silent)
	local colour = color
	if type(color) == "string" then
		colour = Helpers.Hex(color)
	end
	if typeof(colour) ~= "Color3" then
		return self
	end
	self.Color = colour
	local hue, saturation, value = colour:ToHSV()
	self.Hue = hue
	self.Saturation = saturation
	self.Value = value
	self.HexColor = Helpers.ToHex(colour)
	self.Swatch.BackgroundColor3 = colour
	if self.Panel then
		local hueBase = self.HueBase
		if hueBase then
			hueBase.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
			self.Marker.Position = UDim2.fromScale(saturation, 1 - value)
			self.HueMarker.Position = UDim2.fromScale(hue, 0.5)
			self.Preview.BackgroundColor3 = colour
			self.HexLabel.Text = self.HexColor
		end
	end
	if not silent then
		self.Changed:Fire(colour, self.HexColor)
		Helpers.SafeCall(self.Callback, colour, self.HexColor)
	end
	return self
end

function ColorPicker:Get()
	return self.Color
end

function ColorPicker:GetHex()
	return self.HexColor
end

function ColorPicker:Destroy()
	self:Close()
	Base.Destroy(self)
end

function ColorPicker.new(window, section, config)
	config = type(config) == "table" and config or {}
	local self = Base.Row(window, section, {
		Name = Helpers.ToString(config.Name, "Accent Color"),
		Description = config.Description,
		LabelOffset = -70,
	}, 32)
	setmetatable(self, ColorPicker)

	local theme = self.Theme
	self.Callback = Helpers.Callback(config.Callback)
	local initial = config.Default
	if initial == nil then
		initial = "#A855F7"
	end
	self.Color = type(initial) == "string" and Helpers.Hex(initial) or initial
	if typeof(self.Color) ~= "Color3" then
		self.Color = theme:Get("Accent")
	end
	self.HexColor = Helpers.ToHex(self.Color)

	local swatch = Helpers.Create("TextButton", {
		Name = "Swatch",
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = self.Color,
		AutoButtonColor = false,
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(38, 22),
		Text = "",
		Parent = self.Frame,
	})
	Helpers.Corner(swatch, 6)
	local swatchStroke = Helpers.Stroke(swatch, theme:Get("BorderStrong"), 1, 0.1)
	self.Swatch = swatch
	self.SwatchStroke = swatchStroke

	swatch.MouseButton1Click:Connect(function()
		if self.Panel then
			self:Close()
		else
			self:Open()
		end
	end)

	self.Cleanup:Add(UserInputService.InputBegan:Connect(function(input)
		if not self.Panel then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if not Helpers.Within(self.Panel, input.Position) and not Helpers.Within(self.Swatch, input.Position) then
			self:Close()
		end
	end))

	swatch.MouseEnter:Connect(function()
		self.SwatchHovered = true
		swatchStroke.Color = theme:Get("Accent")
	end)
	swatch.MouseLeave:Connect(function()
		self.SwatchHovered = false
		swatchStroke.Color = theme:Get("BorderStrong")
	end)

	self.Cleanup:Add(section.Tab.Page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		self:Close()
	end))
	self.Cleanup:Add(window.TabChanged:Connect(function()
		self:Close()
	end))

	return self
end

return ColorPicker
