local Modules = {}
local Cache = {}

local function require(path)
	local cached = Cache[path]
	if cached ~= nil then
		return cached
	end
	local factory = Modules[path]
	if not factory then
		error("Arena Gui: module '" .. tostring(path) .. "' was not found", 2)
	end
	local result = factory()
	Cache[path] = result
	return result
end

Modules["Components.Base"] = function()
    local Helpers = require("Utilities.Helpers")
    local Cleanup = require("Utilities.Cleanup")
    local Events = require("Utilities.Events")
    local Icons = require("Utilities.Icons")
    local Animations = require("Services.Animations")

    local Base = {}
    Base.__index = Base

    function Base.Row(window, section, config, height)
    	config = type(config) == "table" and config or {}
    	local self = setmetatable({}, Base)
    	self.Window = window
    	self.Section = section
    	self.Tab = section.Tab
    	self.Theme = window.Theme
    	self.Name = Helpers.ToString(config.Name, "Component")
    	self.Cleanup = Cleanup.new()
    	self.Changed = Events.new()
    	self.State = window.State
    	self.Enabled = true

    	self.Frame = Helpers.Create("Frame", {
    		Name = self.Name,
    		BackgroundTransparency = 1,
    		Size = UDim2.new(1, 0, 0, height or 32),
    		Parent = section.Content,
    	})

    	self.Label = Helpers.Label({
    		Font = self.Theme:Font("Medium"),
    		Text = self.Name,
    		TextSize = 11,
    		TextColor3 = self.Theme:Get("Text"),
    		Size = UDim2.new(1, config.LabelOffset or -90, 1, 0),
    		Parent = self.Frame,
    	})

    	self.Cleanup:Add(self.Theme:Bind(function(colors)
    		self.Label.TextColor3 = colors.Text
    	end))
    	self.Cleanup:Add(self.Frame)

    	if config.Description then
    		self.Frame.Size = UDim2.new(1, 0, 0, (height or 32) + 12)
    		self.Label.Size = UDim2.new(1, config.LabelOffset or -90, 0, 16)
    		self.Label.Position = UDim2.fromOffset(0, 1)
    		self.Description = Helpers.Label({
    			Font = self.Theme:Font("Regular"),
    			Text = Helpers.ToString(config.Description, ""),
    			TextSize = 10,
    			TextColor3 = self.Theme:Get("TextMuted"),
    			Position = UDim2.fromOffset(0, 17),
    			Size = UDim2.new(1, config.LabelOffset or -90, 0, 13),
    			Parent = self.Frame,
    		})
    		self.Cleanup:Add(self.Theme:Bind(function(colors)
    			self.Description.TextColor3 = colors.TextMuted
    		end))
    	end

    	section:RegisterComponent(self.Frame, self.Name)
    	section.Cleanup:Add(self.Cleanup)
    	return self
    end

    function Base:SetVisible(visible)
    	self.Frame.Visible = visible and true or false
    	return self
    end

    function Base:IsVisible()
    	return self.Frame.Visible
    end

    function Base:SetName(name)
    	self.Name = Helpers.ToString(name, self.Name)
    	self.Frame.Name = self.Name
    	self.Label.Text = self.Name
    	return self
    end

    function Base:SetEnabled(enabled)
    	self.Enabled = Helpers.Boolean(enabled, true)
    	return self
    end

    function Base:Destroy()
    	self.Cleanup:Destroy()
    	self.Changed:DisconnectAll()
    end

    function Base.Pill(window, parent, text, color, width)
    	local theme = window.Theme
    	local pill = Helpers.Create("Frame", {
    		BackgroundColor3 = color or theme:Get("SurfaceAlt"),
    		BackgroundTransparency = 0.75,
    		Size = UDim2.fromOffset(width or 44, 18),
    		Parent = parent,
    	})
    	Helpers.Corner(pill, 9)
    	local label = Helpers.Label({
    		Font = theme:Font("Medium"),
    		Text = text,
    		TextSize = 9,
    		TextColor3 = color or theme:Get("TextMuted"),
    		TextXAlignment = Enum.TextXAlignment.Center,
    		Size = UDim2.fromScale(1, 1),
    		Parent = pill,
    	})
    	return pill, label
    end

    function Base.Icon(window, parent, name, size, color)
    	local theme = window.Theme
    	local icon = Icons.Create(name, size or 13, color or theme:Get("TextMuted"), 1.4)
    	icon.AnchorPoint = Vector2.new(0.5, 0.5)
    	icon.Position = UDim2.fromScale(0.5, 0.5)
    	icon.Parent = parent
    	return icon
    end

    function Base.Hover(window, frame, normalKey, hoverKey)
    	local theme = window.Theme
    	frame.MouseEnter:Connect(function()
    		Animations.Tween(frame, {
    			BackgroundColor3 = theme:Get(hoverKey),
    		}, 0.14)
    	end)
    	frame.MouseLeave:Connect(function()
    		Animations.Tween(frame, {
    			BackgroundColor3 = theme:Get(normalKey),
    		}, 0.14)
    	end)
    	return theme:Bind(function(colors)
    		frame.BackgroundColor3 = colors[normalKey]
    	end)
    end

    return Base
end
Modules["Components.Button"] = function()
    local Helpers = require("Utilities.Helpers")
    local Base = require("Components.Base")
    local Icons = require("Utilities.Icons")
    local Events = require("Utilities.Events")
    local Animations = require("Services.Animations")

    local Button = setmetatable({}, {
    	__index = Base,
    })
    Button.__index = Button

    function Button.new(window, section, config)
    	config = type(config) == "table" and config or {}
    	local height = Helpers.Number(config.Height, 34, 24, 90)
    	local self = Base.Row(window, section, {
    		Name = Helpers.ToString(config.Name, "Button"),
    		LabelOffset = -46,
    	}, height)
    	setmetatable(self, Button)

    	local theme = self.Theme
    	local style = Helpers.ToString(config.Style, "Secondary")
    	local isPrimary = style == "Primary"
    	local isDanger = style == "Danger"
    	local isGhost = style == "Ghost"

    	self.Style = style
    	self.Clicked = Events.new()
    	self.Callback = Helpers.Callback(config.Callback)

    	self.Frame.BackgroundColor3 = isPrimary and theme:Get("Inverse") or theme:Get("SurfaceAlt")
    	self.Frame.BackgroundTransparency = isGhost and 1 or 0
    	Helpers.Corner(self.Frame, 9)
    	local stroke = Helpers.Stroke(
    		self.Frame,
    		isDanger and theme:Get("Danger") or theme:Get("Border"),
    		1,
    		isPrimary and 1 or (isDanger and 0.5 or 0.2)
    	)

    	self.Label.TextColor3 = isPrimary and theme:Get("InverseText")
    		or (isDanger and theme:Get("Danger"))
    		or theme:Get("Text")
    	self.Label.Size = UDim2.new(1, -30, 1, 0)

    	if isDanger then
    		self.Frame.BackgroundColor3 = theme:Get("Danger")
    		self.Frame.BackgroundTransparency = 0.86
    	end

    	if config.Icon then
    		local icon = Icons.Create(
    			config.Icon,
    			13,
    			isPrimary and theme:Get("InverseText") or theme:Get("TextMuted"),
    			1.4
    		)
    		icon.AnchorPoint = Vector2.new(0, 0.5)
    		icon.Position = UDim2.new(0, 0, 0.5, 0)
    		icon.Parent = self.Frame
    		self.Label.Position = UDim2.fromOffset(20, 0)
    		self.Label.Size = UDim2.new(1, -20, 1, 0)
    		self.Cleanup:Add(theme:Bind(function(colors)
    			Icons.SetColor(icon, isPrimary and colors.InverseText or colors.TextMuted)
    		end))
    	end

    	local arrowCircle
    	if isPrimary then
    		arrowCircle = Helpers.Create("Frame", {
    			Name = "Arrow",
    			AnchorPoint = Vector2.new(1, 0.5),
    			BackgroundColor3 = theme:Get("InverseText"),
    			BackgroundTransparency = 0.9,
    			Position = UDim2.new(1, 0, 0.5, 0),
    			Size = UDim2.fromOffset(22, 22),
    			Parent = self.Frame,
    		})
    		Helpers.Circle(arrowCircle)
    		local arrow = Icons.Create(config.Icon or "arrow-up-right", 11, theme:Get("InverseText"), 1.5)
    		arrow.Position = UDim2.fromScale(0.5, 0.5)
    		arrow.AnchorPoint = Vector2.new(0.5, 0.5)
    		arrow.Parent = arrowCircle
    		self.Label.Size = UDim2.new(1, -32, 1, 0)
    		Helpers.Padding(self.Frame, 0, 7, 0, 13)
    	end

    	if isPrimary then
    		Helpers.Padding(self.Frame, 0, 7, 0, 13)
    	else
    		Helpers.Padding(self.Frame, 0, 11, 0, 11)
    	end

    	local overlay = Helpers.Create("TextButton", {
    		Name = "Hitbox",
    		BackgroundTransparency = 1,
    		Text = "",
    		Size = UDim2.fromScale(1, 1),
    		Parent = self.Frame,
    	})

    	self.Cleanup:Add(theme:Bind(function(colors)
    		if isPrimary then
    			self.Frame.BackgroundColor3 = colors.Inverse
    			self.Label.TextColor3 = colors.InverseText
    			if arrowCircle then
    				arrowCircle.BackgroundColor3 = colors.InverseText
    			end
    		elseif isDanger then
    			self.Frame.BackgroundColor3 = colors.Danger
    			self.Frame.BackgroundTransparency = 0.86
    			self.Label.TextColor3 = colors.Danger
    			stroke.Color = colors.Danger
    		elseif isGhost then
    			self.Frame.BackgroundTransparency = 1
    			self.Label.TextColor3 = colors.TextMuted
    			stroke.Color = colors.Border
    		else
    			self.Frame.BackgroundColor3 = colors.SurfaceAlt
    			self.Label.TextColor3 = colors.Text
    			stroke.Color = colors.Border
    		end
    	end))

    	overlay.MouseEnter:Connect(function()
    		if isPrimary then
    			Animations.Tween(self.Frame, {
    				BackgroundColor3 = Helpers.Lighten(theme:Get("Inverse"), 0.02),
    			}, 0.14)
    		elseif isDanger then
    			self.Frame.BackgroundTransparency = 0.78
    		elseif isGhost then
    			self.Frame.BackgroundTransparency = 0
    			self.Frame.BackgroundColor3 = theme:Get("SurfaceAlt")
    		else
    			Animations.Tween(self.Frame, {
    				BackgroundColor3 = theme:Get("SurfaceHover"),
    			}, 0.14)
    		end
    	end)

    	overlay.MouseLeave:Connect(function()
    		if isDanger then
    			self.Frame.BackgroundTransparency = 0.86
    		elseif isGhost then
    			self.Frame.BackgroundTransparency = 1
    		else
    			Animations.Tween(self.Frame, {
    				BackgroundColor3 = isPrimary and theme:Get("Inverse") or theme:Get("SurfaceAlt"),
    			}, 0.14)
    		end
    	end)

    	overlay.MouseButton1Down:Connect(function(x, y)
    		local framePosition = self.Frame.AbsolutePosition
    		Animations.Ripple(
    			self.Frame,
    			x - framePosition.X,
    			y - framePosition.Y,
    			isPrimary and theme:Get("InverseText") or theme:Get("Text")
    		)
    	end)

    	overlay.MouseButton1Click:Connect(function()
    		if not self.Enabled then
    			return
    		end
    		self.Clicked:Fire()
    		Helpers.SafeCall(self.Callback)
    		if config.OnClick then
    			Helpers.SafeCall(config.OnClick)
    		end
    	end)
    	self.Overlay = overlay

    	function self:SetText(text)
    		self.Label.Text = Helpers.ToString(text, self.Label.Text)
    		return self
    	end

    	function self:Get()
    		return self.Label.Text
    	end

    	function self:SetEnabled(enabled)
    		self.Enabled = Helpers.Boolean(enabled, true)
    		overlay.Active = self.Enabled
    		self.Label.TextTransparency = self.Enabled and 0 or 0.45
    		return self
    	end

    	function self:Destroy()
    		self.Clicked:DisconnectAll()
    		Base.Destroy(self)
    	end

    	self:SetEnabled(config.Enabled)
    	return self
    end

    return Button
end
Modules["Components.ColorPicker"] = function()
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
end
Modules["Components.Divider"] = function()
    local Helpers = require("Utilities.Helpers")
    local Base = require("Components.Base")

    local Divider = setmetatable({}, {
    	__index = Base,
    })
    Divider.__index = Divider

    function Divider.new(window, section)
    	local self = Base.Row(window, section, {
    		Name = "Divider",
    		LabelOffset = -8,
    	}, 13)
    	setmetatable(self, Divider)

    	local theme = window.Theme
    	self.Label.Visible = false

    	local line = Helpers.Create("Frame", {
    		Name = "Line",
    		AnchorPoint = Vector2.new(0, 0.5),
    		BackgroundColor3 = theme:Get("Border"),
    		BackgroundTransparency = 0.2,
    		Position = UDim2.new(0, 0, 0.5, 0),
    		Size = UDim2.new(1, 0, 0, 1),
    		Parent = self.Frame,
    	})

    	self.Cleanup:Add(theme:Bind(function(colors)
    		line.BackgroundColor3 = colors.Border
    	end))

    	return self
    end

    return Divider
end
Modules["Components.Dropdown"] = function()
    local UserInputService = game:GetService("UserInputService")

    local Helpers = require("Utilities.Helpers")
    local Base = require("Components.Base")
    local Icons = require("Utilities.Icons")
    local Animations = require("Services.Animations")

    local Dropdown = setmetatable({}, {
    	__index = Base,
    })
    Dropdown.__index = Dropdown

    local function createShell(self)
    	local theme = self.Theme
    	local labelHeight = self.Description and 30 or 14

    	self.Frame.Size = UDim2.new(1, 0, 0, 62 + (self.Description and 12 or 0))
    	if self.Description then
    		self.Label.Position = UDim2.fromOffset(0, 1)
    		self.Label.Size = UDim2.new(1, -70, 0, 15)
    		self.Description.Size = UDim2.new(1, -70, 0, 13)
    	end

    	local selectFrame = Helpers.Create("TextButton", {
    		Name = "Select",
    		AutoButtonColor = false,
    		BackgroundColor3 = theme:Get("SurfaceAlt"),
    		Text = "",
    		Position = UDim2.fromOffset(0, labelHeight + 4),
    		Size = UDim2.new(1, 0, 0, 30),
    		Parent = self.Frame,
    	})
    	Helpers.Corner(selectFrame, 8)
    	local stroke = Helpers.Stroke(selectFrame, theme:Get("Border"), 1, 0.2)

    	local valueLabel = Helpers.Label({
    		Font = theme:Font("Regular"),
    		Text = "",
    		TextSize = 11,
    		TextColor3 = theme:Get("Text"),
    		Position = UDim2.fromOffset(10, 0),
    		Size = UDim2.new(1, -34, 1, 0),
    		Parent = selectFrame,
    	})

    	local chevron = Icons.Create("chevron-down", 12, theme:Get("TextDim"), 1.4)
    	chevron.AnchorPoint = Vector2.new(0.5, 0.5)
    	chevron.Position = UDim2.new(1, -14, 0.5, 0)
    	chevron.Parent = selectFrame

    	self.Select = selectFrame
    	self.ValueLabel = valueLabel
    	self.Chevron = chevron

    	self.Cleanup:Add(theme:Bind(function(colors)
    		selectFrame.BackgroundColor3 = colors.SurfaceAlt
    		stroke.Color = colors.Border
    		valueLabel.TextColor3 = colors.Text
    		Icons.SetColor(chevron, colors.TextDim)
    	end))

    	selectFrame.MouseEnter:Connect(function()
    		self.SelectHovered = true
    		Animations.Tween(selectFrame, {
    			BackgroundColor3 = theme:Get("SurfaceHover"),
    		}, 0.14)
    	end)
    	selectFrame.MouseLeave:Connect(function()
    		self.SelectHovered = false
    		Animations.Tween(selectFrame, {
    			BackgroundColor3 = theme:Get("SurfaceAlt"),
    		}, 0.14)
    	end)

    	return selectFrame
    end

    local function closeMenu(self)
    	if self.Menu then
    		local menu = self.Menu
    		self.Menu = nil
    		self.MenuHovered = false
    		menu:Destroy()
    	end
    end

    local function positionMenu(self)
    	if not self.Menu then
    		return
    	end
    	local window = self.Window
    	local scale = window.Scale and window.Scale.Scale or 1
    	local layer = window.PopupLayer
    	if not layer then
    		return
    	end
    	local layerPosition = layer.AbsolutePosition
    	local selectPosition = self.Select.AbsolutePosition
    	local selectSize = self.Select.AbsoluteSize
    	local menuWidth = self.Menu.Size.X.Offset
    	local menuHeight = self.Menu.Size.Y.Offset
    	local layerWidth = layer.AbsoluteSize.X / scale
    	local layerHeight = layer.AbsoluteSize.Y / scale
    	local x = (selectPosition.X - layerPosition.X) / scale
    	local y = (selectPosition.Y - layerPosition.Y + selectSize.Y + 6) / scale
    	x = math.clamp(x, 8, math.max(8, layerWidth - menuWidth - 8))
    	if y + menuHeight > layerHeight - 8 then
    		y = math.max(8, (selectPosition.Y - layerPosition.Y) / scale - menuHeight - 6)
    	end
    	self.Menu.Position = UDim2.fromOffset(x, y)
    end

    function Dropdown:Close()
    	closeMenu(self)
    end

    function Dropdown:Open()
    	closeMenu(self)
    	local theme = self.Theme
    	local window = self.Window
    	local options = self.Options
    	local scale = window.Scale and window.Scale.Scale or 1
    	local layer = window.PopupLayer

    	local width = math.max(self.Select.AbsoluteSize.X / scale, 180)
    	local searchable = self.Searchable or #options > 7
    	local visibleCount = math.min(#options, 6)
    	local height = visibleCount * 26 + 10 + (searchable and 32 or 0)
    	if #options == 0 then
    		height = 40
    	end

    	local menu = Helpers.Create("ScrollingFrame", {
    		Name = "Menu",
    		BackgroundColor3 = theme:Get("SurfaceAlt"),
    		BorderSizePixel = 0,
    		CanvasSize = UDim2.new(),
    		AutomaticCanvasSize = Enum.AutomaticSize.Y,
    		ScrollBarThickness = 3,
    		ScrollBarImageColor3 = theme:Get("TextDim"),
    		ScrollBarImageTransparency = 0.4,
    		Size = UDim2.fromOffset(width, height),
    		ZIndex = 70,
    		Parent = layer,
    	})
    	Helpers.Corner(menu, 10)
    	local menuStroke = Helpers.Stroke(menu, theme:Get("BorderStrong"), 1, 0.15)
    	Helpers.Padding(menu, 5, 5, 5, 5)
    	self.Menu = menu

    	local menuScale = Helpers.Scale(menu)
    	menuScale.Scale = 0.94
    	Animations.Tween(menuScale, {
    		Scale = 1,
    	}, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

    	menu.MouseEnter:Connect(function()
    		self.MenuHovered = true
    	end)
    	menu.MouseLeave:Connect(function()
    		self.MenuHovered = false
    	end)

    	local content = Helpers.Create("Frame", {
    		Name = "Content",
    		BackgroundTransparency = 1,
    		Size = UDim2.new(1, -2, 0, 0),
    		AutomaticSize = Enum.AutomaticSize.Y,
    		Parent = menu,
    	})
    	Helpers.List(content, 2)

    	local itemHeight = 26
    	local searchBox

    	if searchable then
    		local searchFrame = Helpers.Create("Frame", {
    			Name = "Search",
    			BackgroundColor3 = theme:Get("Surface"),
    			Size = UDim2.new(1, 0, 0, 26),
    			Parent = content,
    		})
    		Helpers.Corner(searchFrame, 6)
    		local searchIcon = Icons.Create("search", 11, theme:Get("TextDim"), 1.4)
    		searchIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    		searchIcon.Position = UDim2.new(0, 13, 0.5, 0)
    		searchIcon.Parent = searchFrame
    		searchBox = Helpers.Create("TextBox", {
    			BackgroundTransparency = 1,
    			ClearTextOnFocus = false,
    			Font = theme:Font("Regular"),
    			PlaceholderColor3 = theme:Get("TextDim"),
    			PlaceholderText = "Search...",
    			Text = "",
    			TextColor3 = theme:Get("Text"),
    			TextSize = 10,
    			TextXAlignment = Enum.TextXAlignment.Left,
    			Position = UDim2.fromOffset(24, 0),
    			Size = UDim2.new(1, -32, 1, 0),
    			Parent = searchFrame,
    		})
    	end

    	local itemFrames = {}

    	local function refreshItems()
    		for _, item in ipairs(itemFrames) do
    			if self.Multi then
    				local active = self.ValueSet[item.Value] == true
    				item.Check.BackgroundTransparency = active and 0 or 1
    				item.CheckStroke.Transparency = active and 1 or 0.4
    				item.Dot.Visible = active
    				item.Label.TextColor3 = active and self.Theme:Get("Text") or self.Theme:Get("TextMuted")
    				item.Frame.BackgroundColor3 = active and self.Theme:Get("SurfaceHover") or self.Theme:Get("SurfaceAlt")
    			else
    				local active = item.Value == self.Value
    				item.Frame.BackgroundColor3 = active and self.Theme:Get("SurfaceHover") or self.Theme:Get("SurfaceAlt")
    				item.Label.TextColor3 = active and self.Theme:Get("Text") or self.Theme:Get("TextMuted")
    				item.Active.Visible = active
    			end
    		end
    	end

    	local function applySearch(query)
    		for _, item in ipairs(itemFrames) do
    			item.Frame.Visible = Helpers.Matches(item.Value, query)
    		end
    	end

    	if #options == 0 then
    		Helpers.Label({
    			Font = theme:Font("Regular"),
    			Text = "No options available",
    			TextSize = 10,
    			TextColor3 = theme:Get("TextDim"),
    			TextXAlignment = Enum.TextXAlignment.Center,
    			Size = UDim2.new(1, 0, 0, 28),
    			Parent = content,
    		})
    	end

    	for _, option in ipairs(options) do
    		local item = Helpers.Create("TextButton", {
    			Name = option,
    			AutoButtonColor = false,
    			BackgroundColor3 = theme:Get("SurfaceAlt"),
    			Text = "",
    			Size = UDim2.new(1, 0, 0, itemHeight),
    			Parent = content,
    		})
    		Helpers.Corner(item, 6)

    		local itemLabel = Helpers.Label({
    			Font = theme:Font("Regular"),
    			Text = option,
    			TextSize = 10,
    			TextColor3 = theme:Get("TextMuted"),
    			Position = UDim2.fromOffset(8, 0),
    			Size = UDim2.new(1, -30, 1, 0),
    			Parent = item,
    		})

    		local entry = {
    			Frame = item,
    			Label = itemLabel,
    			Value = option,
    		}

    		if self.Multi then
    			local check = Helpers.Create("Frame", {
    				Name = "Check",
    				AnchorPoint = Vector2.new(1, 0.5),
    				BackgroundColor3 = theme:Get("Accent"),
    				BackgroundTransparency = 1,
    				Position = UDim2.new(1, -8, 0.5, 0),
    				Size = UDim2.fromOffset(13, 13),
    				Parent = item,
    			})
    			Helpers.Corner(check, 4)
    			local checkStroke = Helpers.Stroke(check, theme:Get("BorderStrong"), 1, 0.4)
    			local dot = Helpers.Create("Frame", {
    				Name = "Dot",
    				AnchorPoint = Vector2.new(0.5, 0.5),
    				BackgroundColor3 = theme:Get("Inverse"),
    				Position = UDim2.fromScale(0.5, 0.5),
    				Size = UDim2.fromOffset(5, 5),
    				Parent = check,
    			})
    			Helpers.Circle(dot)
    			entry.Check = check
    			entry.CheckStroke = checkStroke
    			entry.Dot = dot
    		else
    			local active = Helpers.Create("Frame", {
    				Name = "Active",
    				AnchorPoint = Vector2.new(1, 0.5),
    				BackgroundColor3 = theme:Get("Accent"),
    				Position = UDim2.new(1, -9, 0.5, 0),
    				Size = UDim2.fromOffset(5, 5),
    				Visible = false,
    				Parent = item,
    			})
    			Helpers.Circle(active)
    			entry.Active = active
    		end

    		item.MouseEnter:Connect(function()
    			if not (self.Multi and self.ValueSet[option]) then
    				item.BackgroundColor3 = theme:Get("SurfaceHover")
    			end
    			itemLabel.TextColor3 = theme:Get("Text")
    		end)
    		item.MouseLeave:Connect(function()
    			refreshItems()
    		end)
    		item.MouseButton1Click:Connect(function()
    			if self.Multi then
    				self:ToggleValue(option)
    				refreshItems()
    			else
    				self:Set(option)
    				closeMenu(self)
    			end
    		end)

    		table.insert(itemFrames, entry)
    	end

    	if searchBox then
    		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
    			applySearch(searchBox.Text)
    		end)
    	end

    	refreshItems()
    	positionMenu(self)
    end

    function Dropdown:ToggleVisible()
    	if self.Menu then
    		closeMenu(self)
    	else
    		self:Open()
    	end
    end

    function Dropdown:SetOptions(options, keepValue)
    	self.Options = Helpers.Options(options)
    	local exists = false
    	for _, option in ipairs(self.Options) do
    		if option == self.Value then
    			exists = true
    			break
    		end
    	end
    	if not exists and #self.Options > 0 then
    		self:Set(self.Options[1], true)
    	elseif #self.Options == 0 then
    		self.Value = ""
    		self.ValueLabel.Text = "No options"
    	end
    	if self.Menu then
    		closeMenu(self)
    	end
    	return self
    end

    function Dropdown:Set(value, silent)
    	local text = Helpers.ToString(value, "")
    	local exists = false
    	for _, option in ipairs(self.Options) do
    		if option == text then
    			exists = true
    			break
    		end
    	end
    	if not exists then
    		return self
    	end
    	self.Value = text
    	self.ValueLabel.Text = text
    	if not silent then
    		self.Changed:Fire(self.Value)
    		Helpers.SafeCall(self.Callback, self.Value)
    	end
    	return self
    end

    function Dropdown:Get()
    	return self.Value
    end

    function Dropdown:Destroy()
    	closeMenu(self)
    	Base.Destroy(self)
    	self.Changed:DisconnectAll()
    end

    function Dropdown.new(window, section, config)
    	config = type(config) == "table" and config or {}
    	local self = Base.Row(window, section, {
    		Name = Helpers.ToString(config.Name, "Dropdown"),
    		Description = config.Description,
    		LabelOffset = -70,
    	}, 62)
    	setmetatable(self, Dropdown)

    	self.Callback = Helpers.Callback(config.Callback)
    	self.Options = Helpers.Options(config.Options)
    	self.Searchable = Helpers.Boolean(config.Searchable, false)
    	self.Value = ""

    	createShell(self, config, false)

    	local default = Helpers.ToString(config.Default, #self.Options > 0 and self.Options[1] or "")
    	local matched = false
    	for _, option in ipairs(self.Options) do
    		if option == default then
    			matched = true
    			break
    		end
    	end
    	self.Value = matched and default or (#self.Options > 0 and self.Options[1] or "")
    	self.ValueLabel.Text = self.Value ~= "" and self.Value or "No options"

    	self.Select.MouseButton1Click:Connect(function()
    		self:ToggleVisible()
    	end)

    	self.Cleanup:Add(UserInputService.InputBegan:Connect(function(input)
    		if not self.Menu then
    			return
    		end
    		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
    			return
    		end
    		if not Helpers.Within(self.Menu, input.Position) and not Helpers.Within(self.Select, input.Position) then
    			closeMenu(self)
    		end
    	end))

    	self.Cleanup:Add(section.Tab.Page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
    		closeMenu(self)
    	end))
    	self.Cleanup:Add(window.TabChanged:Connect(function()
    		closeMenu(self)
    	end))

    	return self
    end

    function Dropdown.newMulti(window, section, config)
    	config = type(config) == "table" and config or {}
    	local self = Base.Row(window, section, {
    		Name = Helpers.ToString(config.Name, "Multi Dropdown"),
    		Description = config.Description,
    		LabelOffset = -70,
    	}, 62)
    	setmetatable(self, Dropdown)

    	self.Callback = Helpers.Callback(config.Callback)
    	self.Options = Helpers.Options(config.Options)
    	self.Searchable = Helpers.Boolean(config.Searchable, true)
    	self.Multi = true
    	self.ValueSet = {}
    	self.Order = {}

    	createShell(self, config, true)

    	local function labelText()
    		if #self.Order == 0 then
    			return Helpers.ToString(config.DefaultText, "None selected")
    		end
    		if #self.Order <= 2 then
    			return table.concat(self.Order, ", ")
    		end
    		return tostring(#self.Order) .. " selected"
    	end

    	function self:RefreshLabel()
    		self.ValueLabel.Text = labelText()
    	end

    	function self:Set(values, silent)
    		self.ValueSet = {}
    		self.Order = {}
    		if type(values) == "table" then
    			for _, value in ipairs(values) do
    				local text = Helpers.ToString(value, "")
    				if self.ValueSet[text] == nil then
    					local exists = false
    					for _, option in ipairs(self.Options) do
    						if option == text then
    							exists = true
    							break
    						end
    					end
    					if exists then
    						self.ValueSet[text] = true
    						table.insert(self.Order, text)
    					end
    				end
    			end
    		end
    		self:RefreshLabel()
    		if not silent then
    			self.Changed:Fire({ table.unpack(self.Order) })
    			Helpers.SafeCall(self.Callback, { table.unpack(self.Order) })
    		end
    		return self
    	end

    	function self:ToggleValue(option)
    		if self.ValueSet[option] then
    			self.ValueSet[option] = nil
    			for index, value in ipairs(self.Order) do
    				if value == option then
    					table.remove(self.Order, index)
    					break
    				end
    			end
    		else
    			self.ValueSet[option] = true
    			table.insert(self.Order, option)
    		end
    		self:RefreshLabel()
    		local copy = { table.unpack(self.Order) }
    		self.Changed:Fire(copy)
    		Helpers.SafeCall(self.Callback, copy)
    		return self
    	end

    	function self:Get()
    		return { table.unpack(self.Order) }
    	end

    	local default = config.Default
    	if default == nil then
    		default = config.Defaults
    	end
    	self:Set(default or {}, true)

    	self.Select.MouseButton1Click:Connect(function()
    		self:ToggleVisible()
    	end)

    	self.Cleanup:Add(UserInputService.InputBegan:Connect(function(input)
    		if not self.Menu then
    			return
    		end
    		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
    			return
    		end
    		if not Helpers.Within(self.Menu, input.Position) and not Helpers.Within(self.Select, input.Position) then
    			closeMenu(self)
    		end
    	end))

    	self.Cleanup:Add(section.Tab.Page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
    		closeMenu(self)
    	end))
    	self.Cleanup:Add(window.TabChanged:Connect(function()
    		closeMenu(self)
    	end))

    	return self
    end

    return Dropdown
end
Modules["Components.Image"] = function()
    local Helpers = require("Utilities.Helpers")
    local Base = require("Components.Base")
    local Icons = require("Utilities.Icons")

    local Image = setmetatable({}, {
    	__index = Base,
    })
    Image.__index = Image

    function Image.new(window, section, config)
    	config = type(config) == "table" and config or {}
    	local height = Helpers.Number(config.Height, 120, 40, 420)
    	local self = Base.Row(window, section, {
    		Name = Helpers.ToString(config.Name or config.Caption, "Image"),
    		LabelOffset = -8,
    	}, height)
    	setmetatable(self, Image)

    	local theme = self.Theme
    	self.Label.Visible = false
    	self.Frame.ClipsDescendants = true
    	self.Frame.BackgroundColor3 = theme:Get("SurfaceAlt")
    	Helpers.Corner(self.Frame, Helpers.Number(config.Radius, 10, 0, 32))
    	local stroke = Helpers.Stroke(self.Frame, theme:Get("Border"), 1, 0.2)

    	local fallback = Helpers.Create("Frame", {
    		Name = "Fallback",
    		BackgroundColor3 = theme:Get("Accent"),
    		BackgroundTransparency = 0.55,
    		Size = UDim2.fromScale(1, 1),
    		Parent = self.Frame,
    	})
    	Helpers.Create("UIGradient", {
    		Color = theme:GetSequence(),
    		Rotation = 135,
    		Parent = fallback,
    	})
    	local fallbackIcon = Icons.Create("image", 20, Color3.fromRGB(255, 255, 255), 1.4)
    	fallbackIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    	fallbackIcon.Position = UDim2.fromScale(0.5, 0.5)
    	fallbackIcon.Parent = fallback

    	local image = Helpers.Create("ImageLabel", {
    		Name = "Media",
    		BackgroundTransparency = 1,
    		Image = Helpers.ToString(config.Image or config.ImageId, ""),
    		ImageTransparency = 1,
    		ScaleType = Enum.ScaleType.Crop,
    		Size = UDim2.fromScale(1, 1),
    		Parent = self.Frame,
    	})
    	self.Media = image
    	self.Fallback = fallback

    	local function applyImage()
    		if image.Image ~= "" then
    			fallback.Visible = false
    			image.ImageTransparency = 0
    			if config.FallbackColour ~= false then
    				fallback.BackgroundTransparency = 0.55
    			end
    		else
    			fallback.Visible = true
    		end
    	end

    	if config.Caption then
    		local shade = Helpers.Create("Frame", {
    			Name = "Shade",
    			AnchorPoint = Vector2.new(0, 1),
    			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    			BackgroundTransparency = 0.45,
    			Position = UDim2.fromScale(0, 1),
    			Size = UDim2.new(1, 0, 0, 34),
    			Parent = self.Frame,
    		})
    		Helpers.Create("UIGradient", {
    			Transparency = Helpers.TransparencySequence(1, 0.15),
    			Rotation = 90,
    			Parent = shade,
    		})
    		Helpers.Label({
    			Font = theme:Font("Medium"),
    			Text = Helpers.ToString(config.Caption, ""),
    			TextSize = 10,
    			TextColor3 = Color3.fromRGB(255, 255, 255),
    			Position = UDim2.fromOffset(10, 0),
    			Size = UDim2.new(1, -20, 0, 34),
    			Parent = self.Frame,
    		})
    	end

    	self.Cleanup:Add(theme:Bind(function(colors)
    		self.Frame.BackgroundColor3 = colors.SurfaceAlt
    		stroke.Color = colors.Border
    		fallback.BackgroundColor3 = colors.Accent
    	end))

    	function self:SetImage(imageId)
    		image.Image = Helpers.ToString(imageId, "")
    		applyImage()
    		return self
    	end

    	function self:GetImage()
    		return image.Image
    	end

    	applyImage()
    	return self
    end

    return Image
end
Modules["Components.Input"] = function()
    local Helpers = require("Utilities.Helpers")
    local Base = require("Components.Base")
    local Animations = require("Services.Animations")

    local Input = setmetatable({}, {
    	__index = Base,
    })
    Input.__index = Input

    function Input.new(window, section, config)
    	config = type(config) == "table" and config or {}
    	local self = Base.Row(window, section, {
    		Name = Helpers.ToString(config.Name, "Input"),
    		Description = config.Description,
    		LabelOffset = -70,
    	}, 52)
    	setmetatable(self, Input)

    	local theme = self.Theme
    	self.Callback = Helpers.Callback(config.Callback)
    	self.SubmitCallback = Helpers.Callback(config.OnSubmit)
    	self.Value = Helpers.ToString(config.Default, "")

    	local labelHeight = self.Description and 30 or 14
    	self.Frame.Size = UDim2.new(1, 0, 0, 48 + labelHeight)
    	self.Label.Size = UDim2.new(1, -70, 0, 15)
    	self.Label.Position = UDim2.fromOffset(0, 1)

    	local field = Helpers.Create("Frame", {
    		Name = "Field",
    		BackgroundColor3 = theme:Get("SurfaceAlt"),
    		Position = UDim2.fromOffset(0, labelHeight + 4),
    		Size = UDim2.new(1, 0, 0, 30),
    		Parent = self.Frame,
    	})
    	Helpers.Corner(field, 8)
    	local stroke = Helpers.Stroke(field, theme:Get("Border"), 1, 0.2)

    	local box = Helpers.Create("TextBox", {
    		Name = "Text",
    		BackgroundTransparency = 1,
    		ClearTextOnFocus = false,
    		Font = theme:Font("Regular"),
    		PlaceholderColor3 = theme:Get("TextDim"),
    		PlaceholderText = Helpers.ToString(config.Placeholder, "Type here..."),
    		Text = self.Value,
    		TextColor3 = theme:Get("Text"),
    		TextSize = 11,
    		TextXAlignment = Enum.TextXAlignment.Left,
    		Position = UDim2.fromOffset(10, 0),
    		Size = UDim2.new(1, -20, 1, 0),
    		Parent = field,
    	})

    	self.Field = field
    	self.TextBox = box

    	function self:Get()
    		return box.Text
    	end

    	function self:Set(value, silent)
    		local text = Helpers.ToString(value, "")
    		box.Text = text
    		self.Value = text
    		if not silent then
    			self.Changed:Fire(text)
    		end
    		return self
    	end

    	self.Cleanup:Add(box:GetPropertyChangedSignal("Text"):Connect(function()
    		self.Value = box.Text
    		self.Changed:Fire(box.Text)
    		Helpers.SafeCall(self.Callback, box.Text)
    	end))

    	self.Cleanup:Add(box.Focused:Connect(function()
    		stroke.Color = theme:Get("Accent")
    		stroke.Transparency = 0
    		Animations.Tween(field, {
    			BackgroundColor3 = theme:Get("SurfaceHover"),
    		}, 0.16)
    	end))

    	self.Cleanup:Add(box.FocusLost:Connect(function(enterPressed)
    		stroke.Color = theme:Get("Border")
    		stroke.Transparency = 0.2
    		field.BackgroundColor3 = theme:Get("SurfaceAlt")
    		if enterPressed then
    			Helpers.SafeCall(self.SubmitCallback, box.Text)
    		end
    	end))

    	self.Cleanup:Add(theme:Bind(function(colors)
    		field.BackgroundColor3 = colors.SurfaceAlt
    		stroke.Color = colors.Border
    		stroke.Transparency = 0.2
    		box.TextColor3 = colors.Text
    		box.PlaceholderColor3 = colors.TextDim
    	end))

    	return self
    end

    return Input
end
Modules["Components.Keybind"] = function()
    local UserInputService = game:GetService("UserInputService")

    local Helpers = require("Utilities.Helpers")
    local Base = require("Components.Base")
    local Animations = require("Services.Animations")

    local Keybind = setmetatable({}, {
    	__index = Base,
    })
    Keybind.__index = Keybind

    local function keyName(keyCode)
    	if keyCode == nil then
    		return "None"
    	end
    	if typeof(keyCode) == "EnumItem" then
    		local name = keyCode.Name
    		if name == "RightShift" then
    			return "Right Shift"
    		elseif name == "LeftShift" then
    			return "Left Shift"
    		elseif name == "LeftControl" then
    			return "Left Ctrl"
    		elseif name == "RightControl" then
    			return "Right Ctrl"
    		elseif name == "LeftAlt" then
    			return "Left Alt"
    		elseif name == "RightAlt" then
    			return "Right Alt"
    		end
    		return (name:gsub("(%u)", " %1"):gsub("^%s+", ""))
    	end
    	return tostring(keyCode)
    end

    Keybind.KeyName = keyName

    function Keybind.new(window, section, config)
    	config = type(config) == "table" and config or {}
    	local self = Base.Row(window, section, {
    		Name = Helpers.ToString(config.Name, "Keybind"),
    		Description = config.Description,
    		LabelOffset = -140,
    	}, 32)
    	setmetatable(self, Keybind)

    	local theme = self.Theme
    	self.Callback = Helpers.Callback(config.Callback)
    	self.Recording = false

    	local button = Helpers.Create("TextButton", {
    		Name = "Bind",
    		AnchorPoint = Vector2.new(1, 0.5),
    		BackgroundColor3 = theme:Get("SurfaceAlt"),
    		AutoButtonColor = false,
    		Text = "",
    		Position = UDim2.new(1, 0, 0.5, 0),
    		Size = UDim2.fromOffset(126, 24),
    		Parent = self.Frame,
    	})
    	Helpers.Corner(button, 7)
    	local stroke = Helpers.Stroke(button, theme:Get("Border"), 1, 0.2)
    	local label = Helpers.Label({
    		Font = theme:Font("Medium"),
    		Text = "None",
    		TextSize = 9,
    		TextColor3 = theme:Get("Text"),
    		TextXAlignment = Enum.TextXAlignment.Center,
    		Size = UDim2.fromScale(1, 1),
    		Parent = button,
    	})
    	self.Button = button
    	self.ValueLabel = label

    	self.KeyCode = nil
    	if typeof(config.Default) == "EnumItem" then
    		self.KeyCode = config.Default
    	elseif type(config.Default) == "string" and config.Default ~= "" then
    		local ok, result = pcall(function()
    			return Enum.KeyCode[config.Default]
    		end)
    		if ok then
    			self.KeyCode = result
    		end
    	end

    	local function paint()
    		label.Text = self.Recording and "Press a key..." or keyName(self.KeyCode)
    		label.TextColor3 = self.Recording and theme:Get("AccentSoft") or theme:Get("Text")
    		stroke.Color = self.Recording and theme:Get("Accent") or theme:Get("Border")
    		button.BackgroundTransparency = 0
    	end

    	function self:Set(keyCode, silent)
    		if typeof(keyCode) == "EnumItem" and keyCode.EnumType == Enum.KeyCode then
    			self.KeyCode = keyCode
    		elseif keyCode == nil then
    			self.KeyCode = nil
    		else
    			return self
    		end
    		paint()
    		if not silent then
    			self.Changed:Fire(keyName(self.KeyCode), self.KeyCode)
    			Helpers.SafeCall(self.Callback, keyName(self.KeyCode), self.KeyCode)
    		end
    		return self
    	end

    	function self:Get()
    		return keyName(self.KeyCode), self.KeyCode
    	end

    	function self:StartRecording()
    		self.Recording = true
    		if self.Window and self.Window.Arena then
    			self.Window.Arena.ToggleSuspended = true
    		end
    		paint()
    		self.Frame.BackgroundTransparency = 0
    		self.Frame.BackgroundColor3 = theme:Get("SurfaceAlt")
    		Animations.Tween(button, {
    			Size = UDim2.fromOffset(136, 24),
    		}, 0.15)
    	end

    	function self:StopRecording()
    		if not self.Recording then
    			return
    		end
    		self.Recording = false
    		if self.Window and self.Window.Arena then
    			self.Window.Arena.ToggleSuspended = false
    		end
    		paint()
    		Animations.Tween(button, {
    			Size = UDim2.fromOffset(126, 24),
    		}, 0.15)
    		self.Frame.BackgroundTransparency = 1
    	end

    	button.MouseButton1Click:Connect(function()
    		if self.Enabled then
    			if self.Recording then
    				self:StopRecording()
    			else
    				self:StartRecording()
    			end
    		end
    	end)

    	self.Cleanup:Add(UserInputService.InputBegan:Connect(function(input, processed)
    		if not self.Recording then
    			return
    		end
    		if processed then
    			return
    		end
    		if input.KeyCode == Enum.KeyCode.Escape then
    			self:StopRecording()
    			return
    		end
    		if input.KeyCode ~= Enum.KeyCode.Unknown then
    			self:Set(input.KeyCode)
    			self:StopRecording()
    		end
    	end))

    	self.Cleanup:AddFunction(function()
    		if self.Recording and self.Window and self.Window.Arena then
    			self.Window.Arena.ToggleSuspended = false
    		end
    	end)

    	self.Cleanup:Add(theme:Bind(function(colors)
    		button.BackgroundColor3 = colors.SurfaceAlt
    		stroke.Color = self.Recording and colors.Accent or colors.Border
    		label.TextColor3 = self.Recording and colors.AccentSoft or colors.Text
    	end))

    	paint()
    	return self
    end

    return Keybind
end
Modules["Components.Label"] = function()
    local Helpers = require("Utilities.Helpers")
    local Base = require("Components.Base")

    local Label = setmetatable({}, {
    	__index = Base,
    })
    Label.__index = Label

    local function resolveColour(colors, value, fallback)
    	if typeof(value) == "Color3" then
    		return value
    	end
    	if type(value) == "string" and value ~= "" then
    		if string.sub(value, 1, 1) == "#" then
    			return Helpers.Hex(value)
    		end
    		if colors[value] then
    			return colors[value]
    		end
    	end
    	return fallback
    end

    function Label.new(window, section, config)
    	if type(config) == "string" then
    		config = {
    			Text = config,
    		}
    	elseif type(config) ~= "table" then
    		config = {}
    	end
    	local text = config.Text or config.Name or "Label"
    	local self = Base.Row(window, section, {
    		Name = Helpers.ToString(text, "Label"),
    		LabelOffset = -8,
    	}, 16)
    	setmetatable(self, Label)

    	local theme = window.Theme
    	self.Label.Text = Helpers.ToString(text, "Label")
    	self.Label.Size = UDim2.new(1, 0, 1, 0)
    	self.Label.Font = theme:Font(config.Bold and "Bold" or "Regular")
    	self.Label.TextSize = Helpers.Number(config.TextSize, 11, 8, 32)
    	self.Label.TextWrapped = Helpers.Boolean(config.Wrapped, false)
    	self.Label.TextTruncate = config.Wrapped and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd

    	if config.Wrapped then
    		self.Frame.Size = UDim2.new(1, 0, 0, 0)
    		self.Frame.AutomaticSize = Enum.AutomaticSize.Y
    		self.Label.Size = UDim2.new(1, 0, 0, 0)
    		self.Label.AutomaticSize = Enum.AutomaticSize.Y
    		self.Label.TextYAlignment = Enum.TextYAlignment.Top
    	end

    	if config.Align == "Center" then
    		self.Label.TextXAlignment = Enum.TextXAlignment.Center
    	elseif config.Align == "Right" then
    		self.Label.TextXAlignment = Enum.TextXAlignment.Right
    	end

    	self.Cleanup:Add(theme:Bind(function(colors)
    		self.Label.TextColor3 = resolveColour(colors, config.Color, colors.TextMuted)
    	end))

    	function self:SetText(value)
    		self.Label.Text = Helpers.ToString(value, self.Label.Text)
    		self.Name = self.Label.Text
    		return self
    	end

    	return self
    end

    return Label
end
Modules["Components.MultiDropdown"] = function()
    local Dropdown = require("Components.Dropdown")

    local MultiDropdown = {}

    function MultiDropdown.new(window, section, config)
    	return Dropdown.newMulti(window, section, config)
    end

    return MultiDropdown
end
Modules["Components.Paragraph"] = function()
    local Helpers = require("Utilities.Helpers")
    local Base = require("Components.Base")

    local Paragraph = setmetatable({}, {
    	__index = Base,
    })
    Paragraph.__index = Paragraph

    function Paragraph.new(window, section, config)
    	if type(config) == "string" then
    		config = {
    			Text = config,
    		}
    	elseif type(config) ~= "table" then
    		config = {}
    	end
    	local text = Helpers.ToString(config.Text or config.Name, "Paragraph")
    	local self = Base.Row(window, section, {
    		Name = text,
    		LabelOffset = -4,
    	}, 32)
    	setmetatable(self, Paragraph)

    	local theme = window.Theme
    	self.Text = text
    	self.Frame.Size = UDim2.new(1, 0, 0, 0)
    	self.Frame.AutomaticSize = Enum.AutomaticSize.Y

    	self.Label.Text = text
    	self.Label.Size = UDim2.new(1, 0, 0, 0)
    	self.Label.AutomaticSize = Enum.AutomaticSize.Y
    	self.Label.Font = theme:Font("Regular")
    	self.Label.TextSize = Helpers.Number(config.TextSize, 11, 8, 24)
    	self.Label.TextWrapped = true
    	self.Label.TextYAlignment = Enum.TextYAlignment.Top

    	self.Cleanup:Add(theme:Bind(function(colors)
    		self.Label.TextColor3 = colors.TextMuted
    	end))

    	function self:SetText(value)
    		self.Text = Helpers.ToString(value, self.Text)
    		self.Label.Text = self.Text
    		return self
    	end

    	return self
    end

    return Paragraph
end
Modules["Components.SearchBar"] = function()
    local Helpers = require("Utilities.Helpers")
    local Base = require("Components.Base")
    local Icons = require("Utilities.Icons")

    local SearchBar = setmetatable({}, {
    	__index = Base,
    })
    SearchBar.__index = SearchBar

    function SearchBar.new(window, section, config)
    	config = type(config) == "table" and config or {}
    	local height = Helpers.Number(config.Height, 32, 24, 60)
    	local self = Base.Row(window, section, {
    		Name = Helpers.ToString(config.Name, "Search"),
    		LabelOffset = -8,
    	}, height)
    	setmetatable(self, SearchBar)

    	local theme = self.Theme
    	self.Label.Visible = false
    	self.Callback = Helpers.Callback(config.OnChanged or config.Callback)
    	self.Frame.BackgroundColor3 = theme:Get("SurfaceAlt")
    	Helpers.Corner(self.Frame, height / 2)
    	local stroke = Helpers.Stroke(self.Frame, theme:Get("Border"), 1, 0.25)

    	local icon = Icons.Create("search", 13, theme:Get("TextDim"), 1.4)
    	icon.AnchorPoint = Vector2.new(0.5, 0.5)
    	icon.Position = UDim2.new(0, 16, 0.5, 0)
    	icon.Parent = self.Frame

    	local box = Helpers.Create("TextBox", {
    		Name = "Text",
    		BackgroundTransparency = 1,
    		ClearTextOnFocus = false,
    		Font = theme:Font("Regular"),
    		PlaceholderColor3 = theme:Get("TextDim"),
    		PlaceholderText = Helpers.ToString(config.Placeholder, "Search..."),
    		Text = Helpers.ToString(config.Default, ""),
    		TextColor3 = theme:Get("Text"),
    		TextSize = 11,
    		TextXAlignment = Enum.TextXAlignment.Left,
    		Position = UDim2.fromOffset(30, 0),
    		Size = UDim2.new(1, -42, 1, 0),
    		Parent = self.Frame,
    	})
    	Helpers.Padding(self.Frame, 0, 12, 0, 0)

    	local clear = Helpers.Create("TextButton", {
    		Name = "Clear",
    		AnchorPoint = Vector2.new(1, 0.5),
    		BackgroundTransparency = 1,
    		Text = "",
    		Position = UDim2.new(1, -10, 0.5, 0),
    		Size = UDim2.fromOffset(16, 16),
    		Visible = box.Text ~= "",
    		Parent = self.Frame,
    	})
    	local clearIcon = Icons.Create("close", 9, theme:Get("TextDim"), 1.3)
    	clearIcon.Position = UDim2.fromScale(0.5, 0.5)
    	clearIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    	clearIcon.Parent = clear

    	self.TextBox = box
    	self.Value = box.Text

    	function self:Get()
    		return box.Text
    	end

    	function self:Set(value, silent)
    		local text = Helpers.ToString(value, "")
    		box.Text = text
    		clear.Visible = text ~= ""
    		self.Value = text
    		if not silent then
    			self.Changed:Fire(text)
    		end
    		return self
    	end

    	function self:Focus()
    		box:CaptureFocus()
    		return self
    	end

    	clear.MouseButton1Click:Connect(function()
    		self:Set("")
    		Helpers.SafeCall(self.Callback, "")
    		box:CaptureFocus()
    	end)

    	self.Cleanup:Add(box:GetPropertyChangedSignal("Text"):Connect(function()
    		self.Value = box.Text
    		clear.Visible = box.Text ~= ""
    		self.Changed:Fire(box.Text)
    		Helpers.SafeCall(self.Callback, box.Text)
    	end))

    	self.Cleanup:Add(box.Focused:Connect(function()
    		stroke.Color = theme:Get("Accent")
    		stroke.Transparency = 0
    		Icons.SetColor(icon, theme:Get("AccentSoft"))
    	end))

    	self.Cleanup:Add(box.FocusLost:Connect(function()
    		stroke.Color = theme:Get("Border")
    		stroke.Transparency = 0.25
    		Icons.SetColor(icon, theme:Get("TextDim"))
    	end))

    	self.Cleanup:Add(theme:Bind(function(colors)
    		self.Frame.BackgroundColor3 = colors.SurfaceAlt
    		stroke.Color = colors.Border
    		box.TextColor3 = colors.Text
    		box.PlaceholderColor3 = colors.TextDim
    		Icons.SetColor(icon, colors.TextDim)
    		Icons.SetColor(clearIcon, colors.TextDim)
    	end))

    	return self
    end

    return SearchBar
end
Modules["Components.Section"] = function()
    local Helpers = require("Utilities.Helpers")
    local Cleanup = require("Utilities.Cleanup")

    local Button = require("Components.Button")
    local Toggle = require("Components.Toggle")
    local Slider = require("Components.Slider")
    local Dropdown = require("Components.Dropdown")
    local MultiDropdown = require("Components.MultiDropdown")
    local Input = require("Components.Input")
    local Textbox = require("Components.Textbox")
    local Keybind = require("Components.Keybind")
    local Label = require("Components.Label")
    local Paragraph = require("Components.Paragraph")
    local Divider = require("Components.Divider")
    local ColorPicker = require("Components.ColorPicker")
    local SearchBar = require("Components.SearchBar")
    local Image = require("Components.Image")

    local Section = {}
    Section.__index = Section

    function Section.new(window, tab, config)
    	local self = setmetatable({}, Section)
    	self.Window = window
    	self.Tab = tab
    	self.Theme = window.Theme
    	self.Entries = {}
    	self.Cleanup = Cleanup.new()

    	local title = config
    	local description = ""
    	if type(config) == "table" then
    		title = config.Name
    		description = config.Description or ""
    	end
    	self.Title = Helpers.ToString(title, "Section")
    	self.Description = Helpers.ToString(description, "")

    	self.Frame = Helpers.Create("Frame", {
    		Name = self.Title,
    		BackgroundColor3 = self.Theme:Get("Surface"),
    		Size = UDim2.new(1, 0, 0, 0),
    		AutomaticSize = Enum.AutomaticSize.Y,
    		Parent = tab.Page,
    	})
    	Helpers.Corner(self.Frame, 14)
    	local stroke = Helpers.Stroke(self.Frame, self.Theme:Get("Border"), 1, 0.15)
    	Helpers.Padding(self.Frame, 14, 14, 14, 14)
    	Helpers.List(self.Frame, 8)

    	local header = Helpers.Create("Frame", {
    		Name = "Header",
    		BackgroundTransparency = 1,
    		Size = UDim2.new(1, 0, 0, 18),
    		Parent = self.Frame,
    	})
    	self.Header = header

    	self.TitleLabel = Helpers.Label({
    		Font = self.Theme:Font("Medium"),
    		Text = self.Title,
    		TextSize = 12,
    		TextColor3 = self.Theme:Get("Text"),
    		Size = UDim2.new(1, 0, 1, 0),
    		Parent = header,
    	})

    	if self.Description ~= "" then
    		header.Size = UDim2.new(1, 0, 0, 32)
    		self.TitleLabel.Size = UDim2.new(1, 0, 0, 16)
    		Helpers.Create("TextLabel", {
    			BackgroundTransparency = 1,
    			Font = self.Theme:Font("Regular"),
    			Text = self.Description,
    			TextSize = 11,
    			TextXAlignment = Enum.TextXAlignment.Left,
    			TextColor3 = self.Theme:Get("TextMuted"),
    			Size = UDim2.new(1, 0, 0, 14),
    			Position = UDim2.fromOffset(0, 17),
    			Parent = header,
    		})
    	end

    	self.Content = Helpers.Create("Frame", {
    		Name = "Content",
    		BackgroundTransparency = 1,
    		Size = UDim2.new(1, 0, 0, 0),
    		AutomaticSize = Enum.AutomaticSize.Y,
    		Parent = self.Frame,
    	})
    	Helpers.List(self.Content, 8)

    	self.Cleanup:Add(self.Frame)
    	self.Cleanup:Add(self.Theme:Bind(function(colors)
    		self.Frame.BackgroundColor3 = colors.Surface
    		stroke.Color = colors.Border
    		self.TitleLabel.TextColor3 = colors.Text
    	end))

    	tab.Cleanup:Add(self.Cleanup)
    	return self
    end

    function Section:RegisterComponent(frame, name)
    	table.insert(self.Entries, {
    		Frame = frame,
    		Name = Helpers.ToString(name, ""),
    	})
    end

    function Section:CreateButton(config)
    	return Button.new(self.Window, self, config)
    end

    function Section:CreateToggle(config)
    	return Toggle.new(self.Window, self, config)
    end

    function Section:CreateSlider(config)
    	return Slider.new(self.Window, self, config)
    end

    function Section:CreateDropdown(config)
    	return Dropdown.new(self.Window, self, config)
    end

    function Section:CreateMultiDropdown(config)
    	return MultiDropdown.new(self.Window, self, config)
    end

    function Section:CreateInput(config)
    	return Input.new(self.Window, self, config)
    end

    function Section:CreateTextbox(config)
    	return Textbox.new(self.Window, self, config)
    end

    function Section:CreateKeybind(config)
    	return Keybind.new(self.Window, self, config)
    end

    function Section:CreateLabel(config)
    	return Label.new(self.Window, self, config)
    end

    function Section:CreateParagraph(config)
    	return Paragraph.new(self.Window, self, config)
    end

    function Section:CreateDivider()
    	return Divider.new(self.Window, self)
    end

    function Section:CreateColorPicker(config)
    	return ColorPicker.new(self.Window, self, config)
    end

    function Section:CreateSearchBar(config)
    	return SearchBar.new(self.Window, self, config)
    end

    function Section:CreateImage(config)
    	return Image.new(self.Window, self, config)
    end

    function Section:SetTitle(title)
    	self.Title = Helpers.ToString(title, self.Title)
    	self.TitleLabel.Text = self.Title
    end

    function Section:Filter(query)
    	local titleMatch = Helpers.Matches(self.Title, query)
    	local anyVisible = false
    	for _, entry in ipairs(self.Entries) do
    		local visible = query == "" or titleMatch or Helpers.Matches(entry.Name, query)
    		entry.Frame.Visible = visible
    		if visible then
    			anyVisible = true
    		end
    	end
    	if query == "" then
    		self.Frame.Visible = true
    	else
    		self.Frame.Visible = anyVisible or titleMatch
    	end
    	return self.Frame.Visible
    end

    function Section:SetVisible(visible)
    	self.Frame.Visible = visible and true or false
    end

    function Section:Destroy()
    	self.Cleanup:Destroy()
    	self.Entries = {}
    end

    return Section
end
Modules["Components.Slider"] = function()
    local Helpers = require("Utilities.Helpers")
    local Base = require("Components.Base")
    local Animations = require("Services.Animations")

    local UserInputService = game:GetService("UserInputService")

    local Slider = setmetatable({}, {
    	__index = Base,
    })
    Slider.__index = Slider

    function Slider.new(window, section, config)
    	config = type(config) == "table" and config or {}
    	local self = Base.Row(window, section, {
    		Name = Helpers.ToString(config.Name, "Slider"),
    		Description = config.Description,
    		LabelOffset = -70,
    	}, 52)
    	setmetatable(self, Slider)

    	local theme = self.Theme
    	if not self.Description then
    		self.Label.Size = UDim2.new(1, -70, 0, 14)
    		self.Label.Position = UDim2.fromOffset(0, 6)
    	end
    	self.Callback = Helpers.Callback(config.Callback)
    	self.Min = Helpers.Number(config.Min, 0, -1e9, 1e9)
    	self.Max = Helpers.Number(config.Max, 100, self.Min + 0.0001, 1e9)
    	self.Step = Helpers.Number(config.Step, (self.Max - self.Min) / 100, 0.0001, self.Max - self.Min)
    	self.Decimals = Helpers.Number(config.Decimals, self.Step < 1 and 2 or 0, 0, 6)
    	self.Suffix = Helpers.ToString(config.Suffix, "")
    	self.Format = Helpers.Callback(config.Format)
    	self.Value = Helpers.Number(config.Default, self.Min, self.Min, self.Max)

    	local valuePill = Helpers.Create("Frame", {
    		Name = "Value",
    		AnchorPoint = Vector2.new(1, 0),
    		BackgroundColor3 = theme:Get("SurfaceAlt"),
    		Position = UDim2.new(1, 0, 0, 0),
    		Size = UDim2.fromOffset(48, 18),
    		Parent = self.Frame,
    	})
    	Helpers.Corner(valuePill, 6)
    	local valueStroke = Helpers.Stroke(valuePill, theme:Get("Border"), 1, 0.2)
    	local valueLabel = Helpers.Label({
    		Font = theme:Font("Medium"),
    		Text = "0",
    		TextSize = 9,
    		TextColor3 = theme:Get("Text"),
    		TextXAlignment = Enum.TextXAlignment.Center,
    		Size = UDim2.fromScale(1, 1),
    		Parent = valuePill,
    	})
    	self.ValuePill = valuePill
    	self.ValueLabel = valueLabel

    	local trackY = self.Description and 38 or 30
    	local track = Helpers.Create("Frame", {
    		Name = "Track",
    		AnchorPoint = Vector2.new(0, 0.5),
    		BackgroundColor3 = theme:Get("SurfaceHover"),
    		Position = UDim2.new(0, 0, 0, trackY),
    		Size = UDim2.new(1, 0, 0, 4),
    		Parent = self.Frame,
    	})
    	Helpers.Circle(track)

    	local fill = Helpers.Create("Frame", {
    		Name = "Fill",
    		BackgroundColor3 = theme:Get("Accent"),
    		Size = UDim2.new(0, 0, 1, 0),
    		Parent = track,
    	})
    	Helpers.Circle(fill)
    	local fillGradient = Helpers.Gradient(fill, theme:GetSequence(), 0)

    	local knob = Helpers.Create("Frame", {
    		Name = "Knob",
    		AnchorPoint = Vector2.new(0.5, 0.5),
    		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    		Position = UDim2.new(0, 0, 0.5, 0),
    		Size = UDim2.fromOffset(12, 12),
    		Parent = track,
    	})
    	Helpers.Circle(knob)
    	local knobStroke = Helpers.Stroke(knob, theme:Get("Accent"), 2, 0)
    	self.Track = track
    	self.Fill = fill
    	self.Knob = knob

    	local hitbox = Helpers.Create("TextButton", {
    		Name = "Hitbox",
    		BackgroundTransparency = 1,
    		Text = "",
    		Size = UDim2.new(1, 0, 0, 20),
    		AnchorPoint = Vector2.new(0, 0.5),
    		Position = UDim2.new(0, 0, 0, trackY),
    		Parent = self.Frame,
    	})

    	local function formatValue(value)
    		if self.Format then
    			local ok, result = pcall(self.Format, value)
    			if ok and result ~= nil then
    				return tostring(result)
    			end
    		end
    		return Helpers.FormatNumber(value, self.Decimals) .. self.Suffix
    	end

    	local function paint(animated)
    		local alpha = (self.Value - self.Min) / (self.Max - self.Min)
    		alpha = math.clamp(alpha, 0, 1)
    		self.ValueLabel.Text = formatValue(self.Value)
    		if animated then
    			Animations.Tween(fill, {
    				Size = UDim2.fromScale(alpha, 1),
    			}, 0.12, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    			Animations.Tween(knob, {
    				Position = UDim2.fromScale(alpha, 0.5),
    			}, 0.12, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    		else
    			fill.Size = UDim2.fromScale(alpha, 1)
    			knob.Position = UDim2.fromScale(alpha, 0.5)
    		end
    	end

    	function self:Set(value, silent)
    		local numeric = Helpers.Number(value, self.Value, self.Min, self.Max)
    		local steps = math.floor((numeric - self.Min) / self.Step + 0.5)
    		numeric = self.Min + steps * self.Step
    		numeric = math.clamp(Helpers.Round(numeric, self.Decimals), self.Min, self.Max)
    		local changed = numeric ~= self.Value
    		self.Value = numeric
    		paint(true)
    		if not silent and changed then
    			self.Changed:Fire(self.Value)
    			Helpers.SafeCall(self.Callback, self.Value)
    		end
    		return self
    	end

    	function self:Get()
    		return self.Value
    	end

    	function self:SetRange(minimum, maximum, step)
    		self.Min = Helpers.Number(minimum, self.Min, -1e9, 1e9)
    		self.Max = Helpers.Number(maximum, self.Max, self.Min + 0.0001, 1e9)
    		self.Step = Helpers.Number(step, self.Step, 0.0001, self.Max - self.Min)
    		self:Set(self.Value, true)
    		return self
    	end

    	local dragging = false

    	local function updateFromInput(positionX)
    		local trackPosition = track.AbsolutePosition
    		local trackWidth = math.max(track.AbsoluteSize.X, 1)
    		local alpha = math.clamp((positionX - trackPosition.X) / trackWidth, 0, 1)
    		self:Set(self.Min + alpha * (self.Max - self.Min))
    	end

    	hitbox.MouseButton1Down:Connect(function(x)
    		dragging = true
    		Animations.Tween(knob, {
    			Size = UDim2.fromOffset(15, 15),
    		}, 0.12)
    		updateFromInput(x)
    	end)

    	self.Cleanup:Add(UserInputService.InputChanged:Connect(function(input)
    		if not dragging then
    			return
    		end
    		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
    			updateFromInput(input.Position.X)
    		end
    	end))

    	self.Cleanup:Add(UserInputService.InputEnded:Connect(function(input)
    		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
    			if dragging then
    				dragging = false
    				Animations.Tween(knob, {
    					Size = UDim2.fromOffset(12, 12),
    				}, 0.12)
    			end
    		end
    	end))

    	hitbox.MouseEnter:Connect(function()
    		Animations.Tween(knob, {
    			Size = UDim2.fromOffset(14, 14),
    		}, 0.12)
    	end)
    	hitbox.MouseLeave:Connect(function()
    		if not dragging then
    			Animations.Tween(knob, {
    				Size = UDim2.fromOffset(12, 12),
    			}, 0.12)
    		end
    	end)

    	self.Cleanup:Add(theme:Bind(function(colors)
    		track.BackgroundColor3 = colors.SurfaceHover
    		valuePill.BackgroundColor3 = colors.SurfaceAlt
    		valueStroke.Color = colors.Border
    		valueLabel.TextColor3 = colors.Text
    		fillGradient.Color = self.Theme:GetSequence()
    		knobStroke.Color = colors.Accent
    	end))

    	self:Set(self.Value, true)
    	return self
    end

    return Slider
end
Modules["Components.Textbox"] = function()
    local Helpers = require("Utilities.Helpers")
    local Base = require("Components.Base")
    local Animations = require("Services.Animations")

    local Textbox = setmetatable({}, {
    	__index = Base,
    })
    Textbox.__index = Textbox

    function Textbox.new(window, section, config)
    	config = type(config) == "table" and config or {}
    	local self = Base.Row(window, section, {
    		Name = Helpers.ToString(config.Name, "Textbox"),
    		Description = config.Description,
    		LabelOffset = -70,
    	}, 92)
    	setmetatable(self, Textbox)

    	local theme = self.Theme
    	self.Callback = Helpers.Callback(config.Callback)
    	self.Value = Helpers.ToString(config.Default, "")
    	local labelHeight = self.Description and 30 or 14
    	local fieldHeight = Helpers.Number(config.FieldHeight, 62, 40, 200)
    	self.Frame.Size = UDim2.new(1, 0, 0, labelHeight + fieldHeight + 18)
    	self.Label.Size = UDim2.new(1, -70, 0, 15)
    	self.Label.Position = UDim2.fromOffset(0, 1)

    	local field = Helpers.Create("Frame", {
    		Name = "Field",
    		BackgroundColor3 = theme:Get("SurfaceAlt"),
    		Position = UDim2.fromOffset(0, labelHeight + 4),
    		Size = UDim2.new(1, 0, 0, fieldHeight),
    		Parent = self.Frame,
    	})
    	Helpers.Corner(field, 9)
    	local stroke = Helpers.Stroke(field, theme:Get("Border"), 1, 0.2)

    	local box = Helpers.Create("TextBox", {
    		Name = "Text",
    		BackgroundTransparency = 1,
    		ClearTextOnFocus = false,
    		Font = theme:Font("Regular"),
    		MultiLine = true,
    		PlaceholderColor3 = theme:Get("TextDim"),
    		PlaceholderText = Helpers.ToString(config.Placeholder, "Write something..."),
    		Text = self.Value,
    		TextColor3 = theme:Get("Text"),
    		TextSize = 11,
    		TextWrapped = true,
    		TextXAlignment = Enum.TextXAlignment.Left,
    		TextYAlignment = Enum.TextYAlignment.Top,
    		Position = UDim2.fromOffset(10, 8),
    		Size = UDim2.new(1, -20, 1, -16),
    		Parent = field,
    	})
    	self.Field = field
    	self.TextBox = box

    	function self:Get()
    		return box.Text
    	end

    	function self:Set(value, silent)
    		local text = Helpers.ToString(value, "")
    		box.Text = text
    		self.Value = text
    		if not silent then
    			self.Changed:Fire(text)
    		end
    		return self
    	end

    	self.Cleanup:Add(box:GetPropertyChangedSignal("Text"):Connect(function()
    		self.Value = box.Text
    		self.Changed:Fire(box.Text)
    		Helpers.SafeCall(self.Callback, box.Text)
    	end))

    	self.Cleanup:Add(box.Focused:Connect(function()
    		stroke.Color = theme:Get("Accent")
    		stroke.Transparency = 0
    		Animations.Tween(field, {
    			BackgroundColor3 = theme:Get("SurfaceHover"),
    		}, 0.16)
    	end))

    	self.Cleanup:Add(box.FocusLost:Connect(function()
    		stroke.Color = theme:Get("Border")
    		stroke.Transparency = 0.2
    		field.BackgroundColor3 = theme:Get("SurfaceAlt")
    	end))

    	self.Cleanup:Add(theme:Bind(function(colors)
    		field.BackgroundColor3 = colors.SurfaceAlt
    		stroke.Color = colors.Border
    		box.TextColor3 = colors.Text
    		box.PlaceholderColor3 = colors.TextDim
    	end))

    	return self
    end

    return Textbox
end
Modules["Components.Toggle"] = function()
    local Helpers = require("Utilities.Helpers")
    local Base = require("Components.Base")
    local Animations = require("Services.Animations")

    local Toggle = setmetatable({}, {
    	__index = Base,
    })
    Toggle.__index = Toggle

    function Toggle.new(window, section, config)
    	config = type(config) == "table" and config or {}
    	local self = Base.Row(window, section, {
    		Name = Helpers.ToString(config.Name, "Toggle"),
    		Description = config.Description,
    		LabelOffset = -50,
    	}, 32)
    	setmetatable(self, Toggle)

    	local theme = self.Theme
    	self.Callback = Helpers.Callback(config.Callback)
    	self.Value = Helpers.Boolean(config.Default, false)

    	local track = Helpers.Create("Frame", {
    		Name = "Track",
    		AnchorPoint = Vector2.new(1, 0.5),
    		BackgroundColor3 = theme:Get("SurfaceHover"),
    		Position = UDim2.new(1, 0, 0.5, 0),
    		Size = UDim2.fromOffset(34, 19),
    		Parent = self.Frame,
    	})
    	Helpers.Circle(track)
    	if self.Description then
    		track.AnchorPoint = Vector2.new(1, 0)
    		track.Position = UDim2.new(1, 0, 0, 2)
    	end
    	local stroke = Helpers.Stroke(track, theme:Get("Border"), 1, 0.2)
    	local knob = Helpers.Create("Frame", {
    		Name = "Knob",
    		AnchorPoint = Vector2.new(0, 0.5),
    		BackgroundColor3 = theme:Get("TextDim"),
    		Position = UDim2.new(0, 2, 0.5, 0),
    		Size = UDim2.fromOffset(13, 13),
    		Parent = track,
    	})
    	Helpers.Circle(knob)
    	local gradient = Helpers.Create("UIGradient", {
    		Color = theme:GetSequence(),
    		Rotation = 0,
    		Parent = track,
    	})
    	self.Track = track

    	local overlay = Helpers.Create("TextButton", {
    		Name = "Hitbox",
    		BackgroundTransparency = 1,
    		Text = "",
    		Size = UDim2.fromScale(1, 1),
    		Parent = self.Frame,
    	})

    	local function paint(animated)
    		local duration = animated == false and 0 or 0.18
    		if self.Value then
    			gradient.Enabled = true
    			track.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    			stroke.Transparency = 1
    			Animations.Tween(knob, {
    				Position = UDim2.new(0, 19, 0.5, 0),
    				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    			}, duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    		else
    			gradient.Enabled = false
    			track.BackgroundColor3 = theme:Get("SurfaceHover")
    			stroke.Transparency = 0.2
    			Animations.Tween(knob, {
    				Position = UDim2.new(0, 2, 0.5, 0),
    				BackgroundColor3 = theme:Get("TextDim"),
    			}, duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    		end
    	end

    	function self:Set(value, silent)
    		self.Value = Helpers.Boolean(value, false)
    		paint(true)
    		if not silent then
    			self.Changed:Fire(self.Value)
    			Helpers.SafeCall(self.Callback, self.Value)
    		end
    		return self
    	end

    	function self:Get()
    		return self.Value
    	end

    	function self:Toggle()
    		return self:Set(not self.Value)
    	end

    	function self:SetEnabled(enabled)
    		self.Enabled = Helpers.Boolean(enabled, true)
    		overlay.Active = self.Enabled
    		self.Label.TextTransparency = self.Enabled and 0 or 0.4
    		track.BackgroundTransparency = self.Enabled and 0 or 0.5
    		return self
    	end

    	overlay.MouseButton1Click:Connect(function()
    		if self.Enabled then
    			self:Toggle()
    		end
    	end)

    	self.Cleanup:Add(theme:Bind(function(colors)
    		gradient.Color = self.Theme:GetSequence()
    		if not self.Value then
    			track.BackgroundColor3 = colors.SurfaceHover
    			stroke.Color = colors.Border
    			knob.BackgroundColor3 = colors.TextDim
    		end
    	end))

    	self:Set(self.Value, true)
    	return self
    end

    return Toggle
end
Modules["Core.Dashboard"] = function()
    local UserInputService = game:GetService("UserInputService")

    local Helpers = require("Utilities.Helpers")
    local Icons = require("Utilities.Icons")
    local Animations = require("Services.Animations")

    local Dashboard = {}

    local MONTHS = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep" }
    local VALUES = { 2380, 2510, 3049, 2870, 2600, 2910, 2760, 2984, 2895 }
    local MONTH_NAMES = {
    	"January 2024",
    	"February 2024",
    	"March 2024",
    	"April 2024",
    	"May 2024",
    	"June 2024",
    	"July 2024",
    	"August 2024",
    	"September 2024",
    }

    local ROWS = {
    	{ Name = "Darlene Stefey", Role = "Marketing", Salary = 478.5, Status = "Paid" },
    	{ Name = "Darrell Steward", Role = "Customer Service", Salary = 393.2, Status = "Pending" },
    	{ Name = "Bessie Cooper", Role = "Reports", Salary = 252.5, Status = "Paid" },
    	{ Name = "Marvin McKinney", Role = "Software Engineer", Salary = 653.1, Status = "Paid" },
    	{ Name = "Kristin Watson", Role = "Software Engineer", Salary = 712.4, Status = "Pending" },
    	{ Name = "Cody Fisher", Role = "Marketing", Salary = 486.0, Status = "Paid" },
    	{ Name = "Esther Howard", Role = "Customer Service", Salary = 331.8, Status = "Paid" },
    	{ Name = "Jenny Wilson", Role = "Reports", Salary = 288.3, Status = "Hold" },
    }

    local AVATAR_COLOURS = {
    	Color3.fromRGB(124, 58, 237),
    	Color3.fromRGB(219, 39, 119),
    	Color3.fromRGB(8, 145, 178),
    	Color3.fromRGB(234, 88, 12),
    	Color3.fromRGB(67, 56, 202),
    	Color3.fromRGB(21, 128, 61),
    }

    local function initialsOf(name)
    	local initials = ""
    	for word in string.gmatch(name, "%S+") do
    		initials = initials .. string.upper(string.sub(word, 1, 1))
    		if #initials >= 2 then
    			break
    		end
    	end
    	return initials
    end

    local function avatarColour(name)
    	local total = 0
    	for index = 1, #name do
    		total = total + string.byte(name, index)
    	end
    	return AVATAR_COLOURS[(total % #AVATAR_COLOURS) + 1]
    end

    local function createCard(parent, theme, size, padding)
    	local card = Helpers.Create("Frame", {
    		BackgroundColor3 = theme:Get("Surface"),
    		Size = size,
    		Parent = parent,
    	})
    	Helpers.Corner(card, 14)
    	local stroke = Helpers.Stroke(card, theme:Get("Border"), 1, 0.15)
    	Helpers.Padding(card, padding or 14)
    	theme:Bind(function(colors)
    		card.BackgroundColor3 = colors.Surface
    		stroke.Color = colors.Border
    	end)
    	return card
    end

    local function cardTitle(parent, theme, text, y)
    	return Helpers.Label({
    		Font = theme:Font("Medium"),
    		Text = text,
    		TextSize = 12,
    		TextColor3 = theme:Get("Text"),
    		Position = UDim2.fromOffset(0, y or 0),
    		Size = UDim2.new(1, 0, 0, 16),
    		Parent = parent,
    	})
    end

    local function buildStatCard(parent, theme, config)
    	local card = createCard(parent, theme, UDim2.new(0.38, -6, 1, 0))
    	cardTitle(card, theme, config.Title or "Total Payroll Expenses")

    	local pill = Helpers.Create("Frame", {
    		AnchorPoint = Vector2.new(1, 0),
    		BackgroundColor3 = theme:Get("SurfaceAlt"),
    		Position = UDim2.new(1, 0, 0, 0),
    		Size = UDim2.fromOffset(42, 18),
    		Parent = card,
    	})
    	Helpers.Corner(pill, 9)
    	local pillStroke = Helpers.Stroke(pill, theme:Get("Border"), 1, 0.15)
    	Helpers.Label({
    		Font = theme:Font("Medium"),
    		Text = config.Tag or "Now",
    		TextSize = 8,
    		TextColor3 = theme:Get("TextMuted"),
    		TextXAlignment = Enum.TextXAlignment.Center,
    		Size = UDim2.fromScale(1, 1),
    		Parent = pill,
    	})

    	local value = Helpers.Label({
    		Font = theme:Font("Bold"),
    		Text = config.Value or "$0.000K",
    		TextSize = 25,
    		TextColor3 = theme:Get("Text"),
    		Position = UDim2.fromOffset(0, 30),
    		Size = UDim2.new(1, 0, 0, 32),
    		Parent = card,
    	})

    	local badge = Helpers.Create("Frame", {
    		BackgroundColor3 = theme:Get("Positive"),
    		BackgroundTransparency = 0.85,
    		Position = UDim2.fromOffset(0, 76),
    		Size = UDim2.fromOffset(44, 18),
    		Parent = card,
    	})
    	Helpers.Corner(badge, 5)
    	local badgeIcon = Icons.Create("arrow-up", 8, theme:Get("Positive"), 1.6)
    	badgeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    	badgeIcon.Position = UDim2.new(0, 8, 0.5, 0)
    	badgeIcon.Parent = badge
    	local badgeLabel = Helpers.Label({
    		Font = theme:Font("Medium"),
    		Text = config.Delta or "2.3%",
    		TextSize = 8,
    		TextColor3 = theme:Get("Positive"),
    		Position = UDim2.fromOffset(13, 0),
    		Size = UDim2.new(1, -14, 1, 0),
    		Parent = badge,
    	})

    	local note = Helpers.Label({
    		Font = theme:Font("Regular"),
    		Text = config.Note or "This month (May 2024)",
    		TextSize = 8,
    		TextColor3 = theme:Get("TextDim"),
    		Position = UDim2.fromOffset(50, 78),
    		Size = UDim2.new(1, -50, 0, 14),
    		Parent = card,
    	})

    	theme:Bind(function(colors)
    		value.TextColor3 = colors.Text
    		pill.BackgroundColor3 = colors.SurfaceAlt
    		pillStroke.Color = colors.Border
    		badge.BackgroundColor3 = colors.Positive
    		badgeLabel.TextColor3 = colors.Positive
    		Icons.SetColor(badgeIcon, colors.Positive)
    		note.TextColor3 = colors.TextDim
    	end)

    	if config.Animate ~= false then
    		local target = 3.049
    		value.Text = "$0.000K"
    		Animations.Count(value, 0, target, 0.9, function(number)
    			return "$" .. string.format("%.3f", number) .. "K"
    		end)
    	end

    	return card
    end

    local function buildPeriodCard(parent, theme, config)
    	local card = createCard(parent, theme, UDim2.new(0.62, -6, 1, 0))
    	local title = cardTitle(card, theme, config.Title or "Payroll Period Breakdown")

    	local workingDays = Helpers.Label({
    		Font = theme:Font("Medium"),
    		Text = tostring(config.WorkingDays or 21),
    		TextSize = 14,
    		TextColor3 = theme:Get("Text"),
    		TextXAlignment = Enum.TextXAlignment.Right,
    		AnchorPoint = Vector2.new(1, 0),
    		Position = UDim2.new(1, -86, 0, -1),
    		Size = UDim2.fromOffset(30, 16),
    		Parent = card,
    	})
    	Helpers.Label({
    		Font = theme:Font("Regular"),
    		Text = "Working days",
    		TextSize = 8,
    		TextColor3 = theme:Get("TextDim"),
    		AnchorPoint = Vector2.new(1, 0),
    		Position = UDim2.new(1, -50, 0, 1),
    		Size = UDim2.fromOffset(50, 14),
    		Parent = card,
    	})
    	Helpers.Label({
    		Font = theme:Font("Regular"),
    		Text = "|",
    		TextSize = 10,
    		TextColor3 = theme:Get("BorderStrong"),
    		AnchorPoint = Vector2.new(1, 0),
    		Position = UDim2.new(1, -46, 0, 0),
    		Size = UDim2.fromOffset(6, 16),
    		Parent = card,
    	})
    	Helpers.Label({
    		Font = theme:Font("Medium"),
    		Text = tostring(config.WorkingHours or 168),
    		TextSize = 14,
    		TextColor3 = theme:Get("Text"),
    		AnchorPoint = Vector2.new(1, 0),
    		Position = UDim2.new(1, -36, 0, -1),
    		Size = UDim2.fromOffset(32, 16),
    		Parent = card,
    	})
    	Helpers.Label({
    		Font = theme:Font("Regular"),
    		Text = "Working hours",
    		TextSize = 8,
    		TextColor3 = theme:Get("TextDim"),
    		AnchorPoint = Vector2.new(1, 0),
    		Position = UDim2.new(1, 0, 0, 1),
    		Size = UDim2.fromOffset(56, 14),
    		Parent = card,
    	})

    	local todayLabel = Helpers.Label({
    		Font = theme:Font("Regular"),
    		Text = "Today",
    		TextSize = 8,
    		TextColor3 = theme:Get("TextMuted"),
    		TextXAlignment = Enum.TextXAlignment.Center,
    		Position = UDim2.new(0, 0, 1, -70),
    		Size = UDim2.new(0.5, 0, 0, 10),
    		Parent = card,
    	})

    	local track = Helpers.Create("Frame", {
    		Name = "Track",
    		AnchorPoint = Vector2.new(0, 1),
    		BackgroundColor3 = theme:Get("SurfaceAlt"),
    		Position = UDim2.new(0, 0, 1, -30),
    		Size = UDim2.new(1, 0, 0, 24),
    		Parent = card,
    	})
    	Helpers.Circle(track)
    	local trackStroke = Helpers.Stroke(track, theme:Get("Border"), 1, 0.2)

    	local progress = Helpers.Clamp(Helpers.Number(config.Progress, 58, 5, 95), 5, 95)
    	local fill = Helpers.Create("Frame", {
    		Name = "Fill",
    		BackgroundColor3 = theme:Get("Accent"),
    		Size = UDim2.new(progress / 100, 0, 1, 0),
    		Parent = track,
    	})
    	Helpers.Circle(fill)
    	Helpers.Gradient(fill, theme:GetSequence(), 0)

    	local span = Helpers.Label({
    		Font = theme:Font("Medium"),
    		Text = config.Range or "Jan 1st - 31st",
    		TextSize = 8,
    		TextColor3 = Color3.fromRGB(43, 19, 56),
    		Position = UDim2.fromOffset(11, 0),
    		Size = UDim2.new(1, -20, 1, 0),
    		Parent = fill,
    	})

    	local handle = Helpers.Create("Frame", {
    		Name = "Handle",
    		AnchorPoint = Vector2.new(0.5, 0.5),
    		BackgroundColor3 = theme:Get("Background"),
    		Position = UDim2.new(progress / 100, 0, 0.5, 0),
    		Size = UDim2.fromOffset(20, 20),
    		Parent = track,
    	})
    	Helpers.Circle(handle)
    	local handleStroke = Helpers.Stroke(handle, Color3.fromRGB(255, 255, 255), 1.5, 0.25)
    	Helpers.Label({
    		Font = theme:Font("Medium"),
    		Text = config.Marker or "25th",
    		TextSize = 7,
    		TextColor3 = Color3.fromRGB(255, 255, 255),
    		TextXAlignment = Enum.TextXAlignment.Center,
    		Size = UDim2.fromScale(1, 1),
    		Parent = handle,
    	})

    	todayLabel.Position = UDim2.new(progress / 100, -18, 1, -70)

    	local footerLabels = {
    		{ Text = "Pay Period", Active = true },
    		{ Text = "Processing", Active = false },
    		{ Text = "Payday", Active = false },
    	}
    	local footer = Helpers.Create("Frame", {
    		Name = "Footer",
    		BackgroundTransparency = 1,
    		Position = UDim2.new(0, 2, 1, -18),
    		Size = UDim2.new(1, -4, 0, 12),
    		Parent = card,
    	})
    	local footerLayout = Helpers.Create("UIListLayout", {
    		FillDirection = Enum.FillDirection.Horizontal,
    		SortOrder = Enum.SortOrder.LayoutOrder,
    		Parent = footer,
    	})
    	footerLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left

    	for index, entry in ipairs(footerLabels) do
    		local label = Helpers.Label({
    			Font = theme:Font(entry.Active and "Medium" or "Regular"),
    			Text = entry.Text,
    			TextSize = 8,
    			TextColor3 = entry.Active and theme:Get("Text") or theme:Get("TextDim"),
    			Size = UDim2.new(1 / 3, -4, 1, 0),
    			LayoutOrder = index,
    			Parent = footer,
    		})
    		if index > 1 then
    			label.TextXAlignment = Enum.TextXAlignment.Center
    		end
    		if index == 3 then
    			label.TextXAlignment = Enum.TextXAlignment.Right
    		end
    	end

    	theme:Bind(function(colors)
    		title.TextColor3 = colors.Text
    		track.BackgroundColor3 = colors.SurfaceAlt
    		trackStroke.Color = colors.Border
    		workingDays.TextColor3 = colors.Text
    		todayLabel.TextColor3 = colors.TextMuted
    		handle.BackgroundColor3 = colors.Background
    		handleStroke.Color = colors.Text
    	end)

    	return card
    end

    local function buildChartCard(parent, theme, config)
    	local card = createCard(parent, theme, UDim2.new(0.46, -6, 1, 0))
    	cardTitle(card, theme, config.Title or "Payroll Expenses Breakdown")

    	local legends = {
    		{ Label = "Base", Colour = theme:Get("AccentSoft") },
    		{ Label = "Overtime", Colour = theme:Get("AccentSecond") },
    		{ Label = "Bonuses", Colour = theme:Get("Accent") },
    	}
    	for index, entry in ipairs(legends) do
    		local dot = Helpers.Create("Frame", {
    			BackgroundColor3 = entry.Colour,
    			Position = UDim2.new(1, -(#legends - index + 1) * 56, 0, 5),
    			Size = UDim2.fromOffset(5, 5),
    			Parent = card,
    		})
    		Helpers.Circle(dot)
    		Helpers.Label({
    			Font = theme:Font("Regular"),
    			Text = entry.Label,
    			TextSize = 8,
    			TextColor3 = theme:Get("TextDim"),
    			Position = UDim2.new(1, -(#legends - index + 1) * 56 + 8, 0, 0),
    			Size = UDim2.fromOffset(46, 14),
    			Parent = card,
    		})
    	end

    	local chartArea = Helpers.Create("Frame", {
    		Name = "Chart",
    		BackgroundTransparency = 1,
    		Position = UDim2.fromOffset(0, 28),
    		Size = UDim2.new(1, 0, 1, -30),
    		Parent = card,
    	})

    	local tooltip = Helpers.Create("Frame", {
    		Name = "Tooltip",
    		BackgroundColor3 = theme:Get("SurfaceAlt"),
    		Size = UDim2.fromOffset(170, 88),
    		Visible = false,
    		ZIndex = 5,
    		Parent = chartArea,
    	})
    	Helpers.Corner(tooltip, 10)
    	local tooltipStroke = Helpers.Stroke(tooltip, theme:Get("BorderStrong"), 1, 0.1)
    	Helpers.Padding(tooltip, 9)
    	local tooltipIcon = Helpers.Create("Frame", {
    		BackgroundColor3 = theme:Get("Surface"),
    		Size = UDim2.fromOffset(20, 20),
    		Parent = tooltip,
    	})
    	Helpers.Corner(tooltipIcon, 6)
    	local baseIcon = Icons.Create("pie", 11, theme:Get("TextMuted"), 1.4)
    	baseIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    	baseIcon.Position = UDim2.fromScale(0.5, 0.5)
    	baseIcon.Parent = tooltipIcon

    	local tooltipTitle = Helpers.Label({
    		Font = theme:Font("Medium"),
    		Text = "Expenses Breakdown",
    		TextSize = 9,
    		TextColor3 = theme:Get("Text"),
    		Position = UDim2.fromOffset(27, 2),
    		Size = UDim2.new(1, -27, 0, 11),
    		Parent = tooltip,
    	})
    	local tooltipMonth = Helpers.Label({
    		Font = theme:Font("Regular"),
    		Text = "March 2024",
    		TextSize = 8,
    		TextColor3 = theme:Get("TextDim"),
    		Position = UDim2.fromOffset(27, 13),
    		Size = UDim2.new(1, -27, 0, 10),
    		Parent = tooltip,
    	})

    	local tooltipRows = {}
    	for index = 1, 3 do
    		local dot = Helpers.Create("Frame", {
    			BackgroundColor3 = legends[index].Colour,
    			Position = UDim2.fromOffset(0, 28 + (index - 1) * 15),
    			Size = UDim2.fromOffset(5, 5),
    			Parent = tooltip,
    		})
    		Helpers.Circle(dot)
    		local label = Helpers.Label({
    			Font = theme:Font("Regular"),
    			Text = legends[index].Label,
    			TextSize = 8,
    			TextColor3 = theme:Get("TextMuted"),
    			Position = UDim2.fromOffset(9, 23 + (index - 1) * 15),
    			Size = UDim2.new(1, -70, 0, 13),
    			Parent = tooltip,
    		})
    		local value = Helpers.Label({
    			Font = theme:Font("Medium"),
    			Text = "$0.00",
    			TextSize = 8,
    			TextColor3 = theme:Get("Text"),
    			TextXAlignment = Enum.TextXAlignment.Right,
    			Position = UDim2.fromOffset(0, 23 + (index - 1) * 15),
    			Size = UDim2.new(1, 0, 0, 13),
    			Parent = tooltip,
    		})
    		table.insert(tooltipRows, {
    			Label = label,
    			Value = value,
    			Dot = dot,
    		})
    	end

    	local barsHost = Helpers.Create("Frame", {
    		Name = "Bars",
    		BackgroundTransparency = 1,
    		Position = UDim2.fromOffset(2, 22),
    		Size = UDim2.new(1, -4, 1, -44),
    		Parent = chartArea,
    	})
    	local barsLayout = Helpers.Create("UIListLayout", {
    		FillDirection = Enum.FillDirection.Horizontal,
    		VerticalAlignment = Enum.VerticalAlignment.Bottom,
    		HorizontalAlignment = Enum.HorizontalAlignment.Center,
    		SortOrder = Enum.SortOrder.LayoutOrder,
    		Padding = UDim.new(0, 6),
    		Parent = barsHost,
    	})
    	barsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

    	local axis = Helpers.Create("Frame", {
    		Name = "Axis",
    		AnchorPoint = Vector2.new(0, 1),
    		BackgroundTransparency = 1,
    		Position = UDim2.new(0, 2, 1, 0),
    		Size = UDim2.new(1, -4, 0, 16),
    		Parent = chartArea,
    	})
    	Helpers.Create("UIListLayout", {
    		FillDirection = Enum.FillDirection.Horizontal,
    		SortOrder = Enum.SortOrder.LayoutOrder,
    		Padding = UDim.new(0, 6),
    		Parent = axis,
    	})

    	local months = config.Months or MONTHS
    	local values = config.Values or VALUES
    	local maximum = 0
    	for _, value in ipairs(values) do
    		maximum = math.max(maximum, value)
    	end
    	if maximum <= 0 then
    		maximum = 1
    	end

    	local bars = {}
    	local activeIndex = math.min(3, #months)

    	local function updateTooltip(index)
    		local month = months[index] or ""
    		local value = values[index] or 0
    		tooltipMonth.Text = config.MonthNames and config.MonthNames[index] or MONTH_NAMES[index] or month
    		local base = value * 0.78
    		local overtime = value * 0.154
    		local bonus = value * 0.066
    		local numbers = { base, overtime, bonus }
    		for rowIndex, row in ipairs(tooltipRows) do
    			row.Value.Text = Helpers.FormatMoney(numbers[rowIndex], 2)
    		end
    	end

    	local function focusBar(index, showTooltip)
    		local bar = bars[index]
    		if not bar then
    			return
    		end
    		for barIndex, entry in ipairs(bars) do
    			local isActive = barIndex == index
    			Animations.Tween(entry.Fill, {
    				BackgroundColor3 = isActive and theme:Get("Accent") or theme:Get("SurfaceHover"),
    			}, 0.16)
    			entry.Bar.BackgroundTransparency = isActive and 0 or 0
    			entry.Label.TextColor3 = isActive and theme:Get("Text") or theme:Get("TextDim")
    		end
    		if showTooltip then
    			tooltip.Visible = true
    			updateTooltip(index)
    			local chartPosition = chartArea.AbsolutePosition
    			local barPosition = bar.Column.AbsolutePosition
    			local offsetX = barPosition.X - chartPosition.X + bar.Column.AbsoluteSize.X / 2 - 85
    			offsetX = math.clamp(offsetX, 0, math.max(0, chartArea.AbsoluteSize.X - 170))
    			tooltip.Position = UDim2.fromOffset(offsetX, 0)
    		end
    	end

    	for index, month in ipairs(months) do
    		local column = Helpers.Create("TextButton", {
    			Name = month,
    			BackgroundColor3 = theme:Get("SurfaceHover"),
    			BackgroundTransparency = 1,
    			AutoButtonColor = false,
    			Text = "",
    			Size = UDim2.new(1 / #months, -6, 1, 0),
    			LayoutOrder = index,
    			Parent = barsHost,
    		})

    		local barHeight = math.clamp((values[index] or 0) / maximum, 0.08, 1) * 0.84
    		local bar = Helpers.Create("Frame", {
    			Name = "Bar",
    			AnchorPoint = Vector2.new(0.5, 1),
    			BackgroundColor3 = theme:Get("SurfaceHover"),
    			Position = UDim2.new(0.5, 0, 1, 0),
    			Size = UDim2.new(1, 0, barHeight, 0),
    			Parent = column,
    		})
    		Helpers.Corner(bar, 6)

    		local fill = Helpers.Create("Frame", {
    			Name = "Tint",
    			BackgroundColor3 = theme:Get("SurfaceHover"),
    			Size = UDim2.fromScale(1, 1),
    			Parent = bar,
    		})
    		Helpers.Corner(fill, 6)

    		local axisLabel = Helpers.Label({
    			Font = theme:Font("Regular"),
    			Text = month,
    			TextSize = 8,
    			TextColor3 = theme:Get("TextDim"),
    			TextXAlignment = Enum.TextXAlignment.Center,
    			Size = UDim2.new(1 / #months, -6, 0, 14),
    			LayoutOrder = index,
    			Parent = axis,
    		})

    		column.MouseEnter:Connect(function()
    			focusBar(index, true)
    		end)
    		column.MouseLeave:Connect(function()
    			focusBar(activeIndex, true)
    		end)

    		table.insert(bars, {
    			Column = column,
    			Bar = bar,
    			Fill = fill,
    			Label = axisLabel,
    		})
    	end

    	local activeFill = bars[activeIndex] and bars[activeIndex].Fill
    	if activeFill then
    		Animations.Tween(activeFill, {
    			BackgroundColor3 = theme:Get("Accent"),
    		}, 0.2)
    		bars[activeIndex].Label.TextColor3 = theme:Get("Text")
    	end
    	focusBar(activeIndex, true)

    	task.delay(0.2, function()
    		focusBar(activeIndex, true)
    	end)

    	theme:Bind(function(colors)
    		chartArea.BackgroundTransparency = 1
    		tooltip.BackgroundColor3 = colors.SurfaceAlt
    		tooltipStroke.Color = colors.BorderStrong
    		tooltipTitle.TextColor3 = colors.Text
    		tooltipMonth.TextColor3 = colors.TextDim
    		for _, row in ipairs(tooltipRows) do
    			row.Label.TextColor3 = colors.TextMuted
    			row.Value.TextColor3 = colors.Text
    		end
    	end)

    	return card
    end

    local function buildTableCard(parent, theme, config)
    	local card = createCard(parent, theme, UDim2.new(0.54, -6, 1, 0))
    	local rowsData = config.Rows or ROWS

    	local tabsBar = Helpers.Create("Frame", {
    		BackgroundColor3 = theme:Get("SurfaceAlt"),
    		Size = UDim2.new(1, 0, 0, 26),
    		Parent = card,
    	})
    	Helpers.Corner(tabsBar, 8)
    	local tabsLayout = Helpers.Create("UIListLayout", {
    		FillDirection = Enum.FillDirection.Horizontal,
    		VerticalAlignment = Enum.VerticalAlignment.Center,
    		SortOrder = Enum.SortOrder.LayoutOrder,
    		Padding = UDim.new(0, 2),
    		Parent = tabsBar,
    	})
    	Helpers.Padding(tabsBar, 3, 3, 3, 3)

    	local tabs = {
    		{ Label = "Recent Payroll", Filter = "recent" },
    		{ Label = "Employees", Filter = "employees" },
    		{ Label = "Attendance", Filter = "attendance" },
    	}
    	local activeTab = 1

    	local search = Helpers.Create("Frame", {
    		AnchorPoint = Vector2.new(0, 1),
    		BackgroundColor3 = theme:Get("SurfaceAlt"),
    		Position = UDim2.new(0, 0, 1, -172),
    		Size = UDim2.new(1, -96, 0, 24),
    		Parent = card,
    	})
    	Helpers.Corner(search, 12)
    	local searchStroke = Helpers.Stroke(search, theme:Get("Border"), 1, 0.3)
    	local searchIcon = Icons.Create("search", 11, theme:Get("TextDim"), 1.4)
    	searchIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    	searchIcon.Position = UDim2.new(0, 13, 0.5, 0)
    	searchIcon.Parent = search
    	local searchBox = Helpers.Create("TextBox", {
    		Name = "Search",
    		BackgroundTransparency = 1,
    		ClearTextOnFocus = false,
    		Font = theme:Font("Regular"),
    		PlaceholderColor3 = theme:Get("TextDim"),
    		PlaceholderText = "Search by employee name...",
    		Text = "",
    		TextColor3 = theme:Get("Text"),
    		TextSize = 9,
    		TextXAlignment = Enum.TextXAlignment.Left,
    		Position = UDim2.fromOffset(24, 0),
    		Size = UDim2.new(1, -32, 1, 0),
    		Parent = search,
    	})

    	local sortButton = Helpers.Create("TextButton", {
    		Name = "Sort",
    		AnchorPoint = Vector2.new(1, 1),
    		BackgroundColor3 = theme:Get("SurfaceAlt"),
    		AutoButtonColor = false,
    		Position = UDim2.new(1, 0, 1, -172),
    		Size = UDim2.fromOffset(88, 24),
    		Text = "",
    		Parent = card,
    	})
    	Helpers.Corner(sortButton, 12)
    	local sortStroke = Helpers.Stroke(sortButton, theme:Get("Border"), 1, 0.3)
    	local sortLabel = Helpers.Label({
    		Font = theme:Font("Regular"),
    		Text = "Sort by Name",
    		TextSize = 9,
    		TextColor3 = theme:Get("TextMuted"),
    		Position = UDim2.fromOffset(10, 0),
    		Size = UDim2.new(1, -26, 1, 0),
    		Parent = sortButton,
    	})
    	local sortIcon = Icons.Create("chevron-down", 10, theme:Get("TextDim"), 1.4)
    	sortIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    	sortIcon.Position = UDim2.new(1, -13, 0.5, 0)
    	sortIcon.Parent = sortButton

    	local headerFrame = Helpers.Create("Frame", {
    		BackgroundTransparency = 1,
    		Position = UDim2.new(0, 4, 1, -142),
    		Size = UDim2.new(1, -8, 0, 14),
    		Parent = card,
    	})
    	local headerLabels = {
    		{ Text = "Employee Name", Width = 0.52, Align = Enum.TextXAlignment.Left },
    		{ Text = "Salary", Width = 0.26, Align = Enum.TextXAlignment.Left },
    		{ Text = "Status", Width = 0.22, Align = Enum.TextXAlignment.Left },
    	}
    	local offsetScale = 0
    	for _, entry in ipairs(headerLabels) do
    		Helpers.Label({
    			Font = theme:Font("Medium"),
    			Text = entry.Text,
    			TextSize = 7,
    			TextColor3 = theme:Get("TextDim"),
    			TextXAlignment = entry.Align,
    			Position = UDim2.fromScale(offsetScale, 0),
    			Size = UDim2.fromScale(entry.Width, 1),
    			Parent = headerFrame,
    		})
    		offsetScale = offsetScale + entry.Width
    	end

    	local list = Helpers.Create("ScrollingFrame", {
    		Name = "Rows",
    		BackgroundTransparency = 1,
    		BorderSizePixel = 0,
    		CanvasSize = UDim2.new(),
    		AutomaticCanvasSize = Enum.AutomaticSize.Y,
    		ScrollBarThickness = 2,
    		ScrollBarImageColor3 = theme:Get("TextDim"),
    		ScrollBarImageTransparency = 0.5,
    		Position = UDim2.new(0, 0, 1, -124),
    		Size = UDim2.new(1, 0, 0, 92),
    		Parent = card,
    	})
    	Helpers.List(list, 4)

    	local emptyLabel = Helpers.Label({
    		Font = theme:Font("Regular"),
    		Text = "No employees match this search.",
    		TextSize = 9,
    		TextColor3 = theme:Get("TextDim"),
    		TextXAlignment = Enum.TextXAlignment.Center,
    		Size = UDim2.new(1, 0, 0, 30),
    		Visible = false,
    		Parent = list,
    	})

    	local footer = Helpers.Create("Frame", {
    		BackgroundTransparency = 1,
    		AnchorPoint = Vector2.new(0, 1),
    		Position = UDim2.new(0, 0, 1, 0),
    		Size = UDim2.new(1, 0, 0, 32),
    		Parent = card,
    	})
    	local footerTitle = Helpers.Label({
    		Font = theme:Font("Medium"),
    		Text = "See All Data Here",
    		TextSize = 9,
    		TextColor3 = theme:Get("Text"),
    		Size = UDim2.fromOffset(120, 14),
    		Parent = footer,
    	})
    	local footerNote = Helpers.Label({
    		Font = theme:Font("Regular"),
    		Text = "8 records in this cycle",
    		TextSize = 7,
    		TextColor3 = theme:Get("TextDim"),
    		Position = UDim2.fromOffset(0, 14),
    		Size = UDim2.fromOffset(140, 12),
    		Parent = footer,
    	})

    	local seeMore = Helpers.Create("TextButton", {
    		Name = "SeeMore",
    		AnchorPoint = Vector2.new(1, 0.5),
    		BackgroundColor3 = theme:Get("Inverse"),
    		AutoButtonColor = false,
    		Position = UDim2.new(1, 0, 0.5, 0),
    		Size = UDim2.fromOffset(72, 24),
    		Text = "",
    		Parent = footer,
    	})
    	Helpers.Corner(seeMore, 12)
    	local seeMoreLabel = Helpers.Label({
    		Font = theme:Font("Medium"),
    		Text = "See More",
    		TextSize = 9,
    		TextColor3 = theme:Get("InverseText"),
    		TextXAlignment = Enum.TextXAlignment.Center,
    		Size = UDim2.fromScale(1, 1),
    		Parent = seeMore,
    	})

    	local sortKey = "Name"
    	local query = ""
    	local expanded = false

    	local function filteredRows()
    		local output = {}
    		for _, row in ipairs(rowsData) do
    			local tab = tabs[activeTab]
    			local matchesTab = true
    			if tab.Filter == "employees" then
    				matchesTab = row.Role == "Software Engineer" or row.Role == "Marketing"
    			elseif tab.Filter == "attendance" then
    				matchesTab = row.Status == "Paid"
    			end
    			if matchesTab and Helpers.Matches(row.Name, query) then
    				table.insert(output, row)
    			end
    		end
    		table.sort(output, function(a, b)
    			local left = a[sortKey]
    			local right = b[sortKey]
    			if type(left) == "number" then
    				return left < right
    			end
    			return tostring(left) < tostring(right)
    		end)
    		return output
    	end

    	local function renderRows()
    		for _, child in ipairs(list:GetChildren()) do
    			if child:IsA("Frame") and child.Name == "Row" then
    				child:Destroy()
    			end
    		end

    		local rows = filteredRows()
    		local limit = expanded and #rows or math.min(3, #rows)
    		emptyLabel.Visible = #rows == 0

    		for index = 1, limit do
    			local row = rows[index]
    			local entry = Helpers.Create("Frame", {
    				Name = "Row",
    				BackgroundTransparency = 1,
    				Size = UDim2.new(1, -4, 0, 28),
    				LayoutOrder = index,
    				Parent = list,
    			})

    			local avatar = Helpers.Create("Frame", {
    				BackgroundColor3 = avatarColour(row.Name),
    				Size = UDim2.fromOffset(24, 24),
    				Parent = entry,
    			})
    			Helpers.Circle(avatar)
    			Helpers.Label({
    				Font = theme:Font("Medium"),
    				Text = initialsOf(row.Name),
    				TextSize = 8,
    				TextColor3 = Color3.fromRGB(255, 255, 255),
    				TextXAlignment = Enum.TextXAlignment.Center,
    				Size = UDim2.fromScale(1, 1),
    				Parent = avatar,
    			})

    			Helpers.Label({
    				Font = theme:Font("Medium"),
    				Text = row.Name,
    				TextSize = 9,
    				TextColor3 = theme:Get("Text"),
    				TextTruncate = Enum.TextTruncate.AtEnd,
    				Position = UDim2.fromOffset(32, 2),
    				Size = UDim2.fromScale(0.52, 0.45),
    				Parent = entry,
    			})
    			Helpers.Label({
    				Font = theme:Font("Regular"),
    				Text = row.Role,
    				TextSize = 7,
    				TextColor3 = theme:Get("TextDim"),
    				TextTruncate = Enum.TextTruncate.AtEnd,
    				Position = UDim2.fromOffset(32, 16),
    				Size = UDim2.fromScale(0.52, 0.4),
    				Parent = entry,
    			})

    			Helpers.Label({
    				Font = theme:Font("Medium"),
    				Text = Helpers.FormatMoney(row.Salary, 2),
    				TextSize = 8,
    				TextColor3 = theme:Get("Text"),
    				Position = UDim2.fromScale(0.54, 0),
    				Size = UDim2.new(0.24, 0, 1, 0),
    				Parent = entry,
    			})

    			local statusColour = theme:Get("Positive")
    			if row.Status == "Pending" then
    				statusColour = theme:Get("Warning")
    			elseif row.Status == "Hold" then
    				statusColour = theme:Get("Danger")
    			end
    			local status = Helpers.Create("Frame", {
    				BackgroundColor3 = statusColour,
    				BackgroundTransparency = 0.86,
    				Position = UDim2.fromScale(0.78, 0.5),
    				AnchorPoint = Vector2.new(0, 0.5),
    				Size = UDim2.fromOffset(52, 18),
    				Parent = entry,
    			})
    			Helpers.Corner(status, 5)
    			Helpers.Label({
    				Font = theme:Font("Medium"),
    				Text = row.Status,
    				TextSize = 7,
    				TextColor3 = statusColour,
    				TextXAlignment = Enum.TextXAlignment.Center,
    				Size = UDim2.fromScale(1, 1),
    				Parent = status,
    			})
    		end

    		footerNote.Text = tostring(#rows) .. " records in this cycle"
    		seeMoreLabel.Text = expanded and "Show Less" or "See More"
    	end

    	local tabButtons = {}
    	for index, tab in ipairs(tabs) do
    		local button = Helpers.Create("TextButton", {
    			Name = tab.Label,
    			BackgroundColor3 = theme:Get("SurfaceHover"),
    			BackgroundTransparency = 1,
    			AutoButtonColor = false,
    			Text = "",
    			Size = UDim2.new(1 / #tabs, -2, 1, -6),
    			LayoutOrder = index,
    			Parent = tabsBar,
    		})
    		Helpers.Corner(button, 6)
    		local label = Helpers.Label({
    			Font = theme:Font("Medium"),
    			Text = tab.Label,
    			TextSize = 7,
    			TextColor3 = theme:Get("TextMuted"),
    			TextXAlignment = Enum.TextXAlignment.Center,
    			TextTruncate = Enum.TextTruncate.AtEnd,
    			Size = UDim2.fromScale(1, 1),
    			Parent = button,
    		})
    		button.MouseButton1Click:Connect(function()
    			activeTab = index
    			for buttonIndex, other in ipairs(tabButtons) do
    				other.BackgroundTransparency = buttonIndex == index and 0 or 1
    				other.Label.TextColor3 = buttonIndex == index and theme:Get("Text") or theme:Get("TextMuted")
    			end
    			renderRows()
    		end)
    		button.BackgroundTransparency = index == 1 and 0 or 1
    		label.TextColor3 = index == 1 and theme:Get("Text") or theme:Get("TextMuted")
    		tabButtons[index] = {
    			Button = button,
    			Label = label,
    		}
    	end

    	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
    		query = searchBox.Text
    		renderRows()
    	end)

    	sortButton.MouseButton1Click:Connect(function()
    		local order = { "Name", "Salary", "Status" }
    		for index, key in ipairs(order) do
    			if key == sortKey then
    				sortKey = order[(index % #order) + 1]
    				break
    			end
    		end
    		sortLabel.Text = "Sort by " .. sortKey
    		renderRows()
    	end)

    	seeMore.MouseButton1Click:Connect(function()
    		expanded = not expanded
    		renderRows()
    	end)

    	footerTitle.MouseEnter:Connect(function()
    		footerTitle.TextColor3 = theme:Get("AccentSoft")
    	end)
    	footerTitle.MouseLeave:Connect(function()
    		footerTitle.TextColor3 = theme:Get("Text")
    	end)

    	theme:Bind(function(colors)
    		tabsBar.BackgroundColor3 = colors.SurfaceAlt
    		search.BackgroundColor3 = colors.SurfaceAlt
    		searchStroke.Color = colors.Border
    		searchBox.TextColor3 = colors.Text
    		searchBox.PlaceholderColor3 = colors.TextDim
    		sortButton.BackgroundColor3 = colors.SurfaceAlt
    		sortStroke.Color = colors.Border
    		sortLabel.TextColor3 = colors.TextMuted
    		seeMore.BackgroundColor3 = colors.Inverse
    		seeMoreLabel.TextColor3 = colors.InverseText
    		footerTitle.TextColor3 = colors.Text
    		footerNote.TextColor3 = colors.TextDim
    		Icons.SetColor(searchIcon, colors.TextDim)
    		Icons.SetColor(sortIcon, colors.TextDim)
    		for index, entry in ipairs(tabButtons) do
    			entry.Label.TextColor3 = index == activeTab and colors.Text or colors.TextMuted
    		end
    	end)

    	renderRows()
    	return card
    end

    function Dashboard.Build(window, config)
    	config = type(config) == "table" and config or {}
    	local tab = window:CreateTab({
    		Name = Helpers.ToString(config.Name, "Dashboard"),
    		Icon = Helpers.ToString(config.Icon, "home"),
    	})

    	if config.Welcome then
    		window.WelcomeLabel.Text = Helpers.ToString(config.Welcome, window.WelcomeLabel.Text)
    	end

    	if config.Action ~= false then
    		tab:AddAction({
    			Name = Helpers.ToString(config.ActionName, "Create a Report"),
    			Style = "Primary",
    			Icon = "arrow-up-right",
    			Callback = config.OnCreateReport,
    		})
    	end

    	local theme = window.Theme
    	local page = tab.Page
    	local compact = window:IsCompactViewport()
    	local gap = compact and 10 or 12
    	local layout = page:FindFirstChildOfClass("UIListLayout")
    	if layout then
    		layout.Padding = UDim.new(0, gap)
    	end

    	local statsRow = Helpers.Create("Frame", {
    		Name = "Stats",
    		BackgroundTransparency = 1,
    		Size = UDim2.new(1, 0, 0, compact and 262 or 126),
    		Parent = page,
    	})
    	Helpers.Create("UIListLayout", {
    		FillDirection = compact and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal,
    		SortOrder = Enum.SortOrder.LayoutOrder,
    		Padding = UDim.new(0, gap),
    		Parent = statsRow,
    	})
    	local statCard = buildStatCard(statsRow, theme, config.Total or {})
    	local periodCard = buildPeriodCard(statsRow, theme, config.Period or {})
    	if compact then
    		statCard.Size = UDim2.new(1, 0, 0, 126)
    		periodCard.Size = UDim2.new(1, 0, 0, 126)
    	end

    	local bodyRow = Helpers.Create("Frame", {
    		Name = "Body",
    		BackgroundTransparency = 1,
    		Size = UDim2.new(1, 0, 0, compact and 630 or 310),
    		Parent = page,
    	})
    	Helpers.Create("UIListLayout", {
    		FillDirection = compact and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal,
    		SortOrder = Enum.SortOrder.LayoutOrder,
    		Padding = UDim.new(0, gap),
    		Parent = bodyRow,
    	})
    	local chartCard = buildChartCard(bodyRow, theme, config.Chart or {})
    	local tableCard = buildTableCard(bodyRow, theme, config.Payroll or config.Table or {})
    	if compact then
    		chartCard.Size = UDim2.new(1, 0, 0, 310)
    		tableCard.Size = UDim2.new(1, 0, 0, 310)
    	end

    	return tab
    end

    return Dashboard
end
Modules["Core.SettingsPage"] = function()
    local Helpers = require("Utilities.Helpers")

    local SettingsPage = {}

    local POSITION_LABELS = {
    	{ label = "Top right", value = "TopRight" },
    	{ label = "Top left", value = "TopLeft" },
    	{ label = "Bottom right", value = "BottomRight" },
    	{ label = "Bottom left", value = "BottomLeft" },
    }

    local function labelForPosition(position)
    	for _, entry in ipairs(POSITION_LABELS) do
    		if entry.value == position then
    			return entry.label
    		end
    	end
    	return POSITION_LABELS[1].label
    end

    local function positionForLabel(label)
    	for _, entry in ipairs(POSITION_LABELS) do
    		if entry.label == label then
    			return entry.value
    		end
    	end
    	return POSITION_LABELS[1].value
    end

    local function positionOptions()
    	local labels = {}
    	for _, entry in ipairs(POSITION_LABELS) do
    		table.insert(labels, entry.label)
    	end
    	return labels
    end

    function SettingsPage.Build(window, config)
    	config = type(config) == "table" and config or {}
    	local arena = window.Arena
    	local theme = window.Theme

    	local tab = window:CreateTab({
    		Name = Helpers.ToString(config.Name, "Settings"),
    		Icon = Helpers.ToString(config.Icon, "gear"),
    	})

    	local themeDropdown
    	local accentPicker

    	if Helpers.Boolean(config.ShowAppearance, true) then
    		local appearance = tab:CreateSection({
    			Name = "Appearance",
    			Description = "Theme palette, accent colour and interface tone.",
    		})

    		themeDropdown = appearance:CreateDropdown({
    			Name = "Theme",
    			Options = arena:GetThemes(),
    			Default = arena:GetTheme(),
    			Callback = function(value)
    				arena:SetTheme(value)
    				themeDropdown:Set(arena:GetTheme())
    			end,
    		})

    		accentPicker = appearance:CreateColorPicker({
    			Name = "Accent colour",
    			Description = "Drives highlights, charts and gradients",
    			Default = theme:Hex("Accent"),
    			Callback = function(colour)
    				arena:SetAccent(colour)
    			end,
    		})

    		appearance:CreateButton({
    			Name = "Cycle theme",
    			Icon = "refresh",
    			Callback = function()
    				local nextName = arena:CycleTheme()
    				themeDropdown:SetOptions(arena:GetThemes())
    				themeDropdown:Set(nextName)
    				accentPicker:Set(theme:Hex("Accent"))
    				arena:Notify({
    					Title = "Theme changed",
    					Description = "Interface palette switched to " .. nextName .. ".",
    					Kind = "info",
    					Duration = 3,
    				})
    			end,
    		})
    	end

    	if Helpers.Boolean(config.ShowNotifications, true) then
    		local alerts = tab:CreateSection({
    			Name = "Notifications",
    			Description = "Delivery position, default duration and test alerts.",
    		})

    		alerts:CreateDropdown({
    			Name = "Position",
    			Options = positionOptions(),
    			Default = labelForPosition(arena.Notifications:GetPosition()),
    			Callback = function(value)
    				arena:SetNotificationPosition(positionForLabel(value))
    			end,
    		})

    		alerts:CreateSlider({
    			Name = "Default duration",
    			Min = 1,
    			Max = 12,
    			Default = arena.Notifications:GetDefaultDuration(),
    			Suffix = "s",
    			Callback = function(value)
    				arena.Notifications:SetDefaultDuration(value)
    			end,
    		})

    		alerts:CreateButton({
    			Name = "Send test notification",
    			Icon = "bell",
    			Callback = function()
    				arena:Notify({
    					Title = "Arena Gui",
    					Description = "Notifications use this position and duration.",
    					Kind = "success",
    					Duration = arena.Notifications:GetDefaultDuration(),
    				})
    			end,
    		})
    	end

    	if Helpers.Boolean(config.ShowInterface, true) then
    		local interface = tab:CreateSection({
    			Name = "Interface",
    			Description = "Keyboard access and window controls.",
    		})

    		interface:CreateKeybind({
    			Name = "Toggle interface",
    			Default = arena:GetToggleKey(),
    			Callback = function(_, keyCode)
    				arena:SetToggleKey(keyCode)
    			end,
    		})

    		interface:CreateButton({
    			Name = "Focus search",
    			Icon = "search",
    			Callback = function()
    				window:FocusSearch()
    			end,
    		})

    		interface:CreateButton({
    			Name = "Minimize window",
    			Icon = "minus",
    			Callback = function()
    				window:Minimize()
    			end,
    		})
    	end

    	local about = tab:CreateSection({
    		Name = "About",
    		Description = "Arena Gui — By Arena Team",
    	})

    	about:CreateLabel({
    		Text = "Arena Gui",
    		Bold = true,
    		TextSize = 14,
    	})

    	about:CreateParagraph("Version " .. tostring(arena.Version) .. ", a modular interface library by the Arena Team. Every component is rendered with native Roblox instances and reacts to live theme changes.")

    	about:CreateDivider()

    	about:CreateButton({
    		Name = "Restore default appearance",
    		Icon = "refresh",
    		Callback = function()
    			arena:SetTheme("Dark")
    			if themeDropdown then
    				themeDropdown:SetOptions(arena:GetThemes())
    				themeDropdown:Set(arena:GetTheme())
    			end
    			if accentPicker then
    				accentPicker:Set(theme:Hex("Accent"))
    			end
    			arena:Notify({
    				Title = "Appearance restored",
    				Description = "The Dark palette and default accent were applied.",
    				Kind = "success",
    				Duration = 3,
    			})
    		end,
    	})

    	return tab
    end

    return SettingsPage
end
Modules["Core.State"] = function()
    local Events = require("Utilities.Events")

    local State = {}
    State.__index = State

    function State.new()
    	return setmetatable({
    		values = {},
    		flags = {},
    		signals = {},
    		Changed = Events.new(),
    	}, State)
    end

    function State:Signal(key)
    	if not self.signals[key] then
    		self.signals[key] = Events.new()
    	end
    	return self.signals[key]
    end

    function State:Set(key, value)
    	if key == nil then
    		return value
    	end
    	if self.values[key] == value then
    		return value
    	end
    	self.values[key] = value
    	self:Signal(key):Fire(value)
    	self.Changed:Fire(key, value)
    	return value
    end

    function State:Get(key, default)
    	local value = self.values[key]
    	if value == nil then
    		return default
    	end
    	return value
    end

    function State:Bind(key, callback, fireNow)
    	local connection = self:Signal(key):Connect(callback)
    	if fireNow ~= false then
    		local value = self.values[key]
    		if value ~= nil then
    			task.spawn(callback, value)
    		end
    	end
    	return connection
    end

    function State:SetFlag(flag, value)
    	if flag == nil then
    		return
    	end
    	self.flags[flag] = value
    end

    function State:GetFlag(flag, default)
    	local value = self.flags[flag]
    	if value == nil then
    		return default
    	end
    	return value
    end

    function State:ToggleFlag(flag)
    	local value = not self:GetFlag(flag, false)
    	self:SetFlag(flag, value)
    	return value
    end

    function State:Clear()
    	self.values = {}
    	self.flags = {}
    	for _, signal in pairs(self.signals) do
    		signal:DisconnectAll()
    	end
    	self.signals = {}
    end

    function State:Destroy()
    	self:Clear()
    	self.Changed:DisconnectAll()
    end

    return State
end
Modules["Core.Tabs"] = function()
    local Helpers = require("Utilities.Helpers")
    local Icons = require("Utilities.Icons")
    local Cleanup = require("Utilities.Cleanup")
    local Animations = require("Services.Animations")
    local Section = require("Components.Section")

    local Tabs = {}
    Tabs.__index = Tabs

    function Tabs.new(window, config)
    	config = type(config) == "table" and config or {}
    	local self = setmetatable({}, Tabs)
    	self.Window = window
    	self.Theme = window.Theme
    	self.Name = Helpers.ToString(config.Name, "Tab")
    	self.Icon = Helpers.ToString(config.Icon, "grid")
    	self.Description = Helpers.ToString(config.Description, "")
    	self.Sections = {}
    	self.Actions = {}
    	self.Cleanup = Cleanup.new()
    	self.Id = window:NextTabId()

    	self.Page = Helpers.Create("ScrollingFrame", {
    		Name = self.Name .. "Page",
    		BackgroundTransparency = 1,
    		BorderSizePixel = 0,
    		Size = UDim2.fromScale(1, 1),
    		CanvasSize = UDim2.new(),
    		AutomaticCanvasSize = Enum.AutomaticSize.Y,
    		ScrollBarThickness = 3,
    		ScrollBarImageColor3 = self.Theme:Get("TextDim"),
    		ScrollBarImageTransparency = 0.3,
    		ScrollingDirection = Enum.ScrollingDirection.Y,
    		Visible = false,
    		Parent = window.PageHost,
    	})
    	local pagePadding = window.Compact and 12 or 20
    	Helpers.Padding(self.Page, pagePadding, pagePadding, pagePadding, pagePadding)
    	Helpers.List(self.Page, window.Compact and 10 or 12)

    	local layout = self.Page:FindFirstChildOfClass("UIListLayout")
    	if layout then
    		layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    	end

    	self.Cleanup:Add(self.Page)
    	self:CreateRailItem()
    	return self
    end

    function Tabs:CreateRailItem()
    	local theme = self.Theme
    	local window = self.Window

    	local item = Helpers.Create("TextButton", {
    		Name = self.Name,
    		BackgroundTransparency = 1,
    		Text = "",
    		Size = UDim2.fromOffset(window.RailItemSize or 36, window.RailItemSize or 36),
    		Parent = window.RailList,
    	})
    	local highlight = Helpers.Create("Frame", {
    		Name = "Highlight",
    		BackgroundColor3 = theme:Get("Inverse"),
    		BackgroundTransparency = 1,
    		Size = UDim2.fromScale(1, 1),
    		Parent = item,
    	})
    	Helpers.Circle(highlight)
    	local indicator = Helpers.Create("Frame", {
    		Name = "Indicator",
    		AnchorPoint = Vector2.new(0, 0.5),
    		BackgroundColor3 = theme:Get("Accent"),
    		BackgroundTransparency = 1,
    		Position = UDim2.new(0, window.Compact and -6 or -9, 0.5, 0),
    		Size = UDim2.fromOffset(3, window.Compact and 12 or 14),
    		Parent = item,
    	})
    	Helpers.Corner(indicator, 2)
    	local gradient = Helpers.Gradient(indicator, theme:GetVerticalSequence(), 90)

    	local icon = Icons.Create(self.Icon, window.Compact and 14 or 16, theme:Get("TextDim"), 1.5)
    	icon.Position = UDim2.fromScale(0.5, 0.5)
    	icon.AnchorPoint = Vector2.new(0.5, 0.5)
    	icon.Parent = item

    	self.RailItem = item
    	self.RailHighlight = highlight
    	self.Cleanup:Add(item)
    	self.RailIndicator = indicator
    	self.RailIcon = icon

    	self.Cleanup:Add(theme:Bind(function(colors)
    		highlight.BackgroundColor3 = colors.Inverse
    		indicator.BackgroundColor3 = colors.Accent
    		gradient.Color = self.Theme:GetVerticalSequence()
    		if self.Selected then
    			Icons.SetColor(icon, colors.InverseText)
    		else
    			Icons.SetColor(icon, colors.TextDim)
    		end
    	end))

    	item.MouseEnter:Connect(function()
    		if not self.Selected then
    			Icons.SetColor(icon, theme:Get("Text"))
    			Animations.Tween(highlight, {
    				BackgroundTransparency = 0.92,
    			}, 0.16)
    		end
    	end)

    	item.MouseLeave:Connect(function()
    		if not self.Selected then
    			Icons.SetColor(icon, theme:Get("TextDim"))
    			Animations.Tween(highlight, {
    				BackgroundTransparency = 1,
    			}, 0.16)
    		end
    	end)

    	item.MouseButton1Click:Connect(function()
    		window:SelectTab(self)
    	end)

    	self.Cleanup:Add(window.Tooltips:Attach(item, self.Name))
    	self.Cleanup:AddFunction(function()
    		window.Tooltips:Hide()
    	end)
    end

    function Tabs:SetSelected(selected)
    	self.Selected = selected
    	self.Page.Visible = selected
    	if not self.RailItem or not self.RailItem.Parent then
    		return
    	end
    	Animations.Tween(self.RailHighlight, {
    		BackgroundTransparency = selected and 0 or 1,
    	}, 0.18)
    	Icons.SetColor(self.RailIcon, self.Theme:Get(selected and "InverseText" or "TextDim"))
    	Animations.Tween(self.RailIndicator, {
    		BackgroundTransparency = selected and 0 or 1,
    	}, 0.18)
    end

    function Tabs:CreateSection(name)
    	local section = Section.new(self.Window, self, name)
    	table.insert(self.Sections, section)
    	return section
    end

    function Tabs:AddAction(config)
    	config = type(config) == "table" and config or {}
    	local theme = self.Theme
    	local name = Helpers.ToString(config.Name, "Action")
    	local style = Helpers.ToString(config.Style, "Secondary")
    	local isPrimary = style == "Primary"

    	local button = Helpers.Create("TextButton", {
    		Name = name,
    		AutoButtonColor = false,
    		BackgroundColor3 = isPrimary and theme:Get("Inverse") or theme:Get("SurfaceAlt"),
    		Size = UDim2.fromOffset(0, 32),
    		AutomaticSize = Enum.AutomaticSize.X,
    		Text = "",
    		Visible = self.Selected == true,
    		LayoutOrder = #self.Actions + 1,
    		Parent = self.Window.ActionHost,
    	})
    	Helpers.Corner(button, 16)
    	local stroke = Helpers.Stroke(button, theme:Get("Border"), 1, isPrimary and 1 or 0)
    	Helpers.Padding(button, 0, 14, 0, 14)

    	local label = Helpers.Label({
    		Font = theme:Font("Medium"),
    		Text = name,
    		TextSize = 12,
    		TextColor3 = isPrimary and theme:Get("InverseText") or theme:Get("Text"),
    		AutomaticSize = Enum.AutomaticSize.X,
    		Size = UDim2.fromOffset(0, 32),
    		Parent = button,
    	})

    	local icon
    	if config.Icon then
    		local layout = Helpers.Create("UIListLayout", {
    			FillDirection = Enum.FillDirection.Horizontal,
    			VerticalAlignment = Enum.VerticalAlignment.Center,
    			HorizontalAlignment = Enum.HorizontalAlignment.Center,
    			SortOrder = Enum.SortOrder.LayoutOrder,
    			Padding = UDim.new(0, 7),
    			Parent = button,
    		})
    		layout.Name = "ActionLayout"

    		icon = Icons.Create(config.Icon, 13, isPrimary and theme:Get("InverseText") or theme:Get("TextDim"), 1.4)
    		icon.LayoutOrder = 2
    		icon.Parent = button
    		label.LayoutOrder = 1
    		Helpers.Padding(button, 0, 14, 0, 14)
    	end

    	local action = {
    		Button = button,
    		Name = name,
    		Tab = self,
    		Visible = self.Selected == true,
    	}

    	function action:SetVisible(visible)
    		self.Visible = visible and true or false
    		self.Button.Visible = self.Visible
    	end

    	function action:Destroy()
    		button:Destroy()
    	end

    	self.Cleanup:Add(theme:Bind(function(colors)
    		button.BackgroundColor3 = isPrimary and colors.Inverse or colors.SurfaceAlt
    		label.TextColor3 = isPrimary and colors.InverseText or colors.Text
    		if isPrimary then
    			stroke.Transparency = 1
    		else
    			stroke.Color = colors.Border
    			stroke.Transparency = 0
    		end
    		if icon then
    			Icons.SetColor(icon, isPrimary and colors.InverseText or colors.TextDim)
    		end
    	end))

    	button.MouseEnter:Connect(function()
    		Animations.Tween(button, {
    			BackgroundColor3 = isPrimary and theme:Get("Inverse") or theme:Get("SurfaceHover"),
    		}, 0.16)
    	end)
    	button.MouseLeave:Connect(function()
    		Animations.Tween(button, {
    			BackgroundColor3 = isPrimary and theme:Get("Inverse") or theme:Get("SurfaceAlt"),
    		}, 0.16)
    	end)
    	button.MouseButton1Click:Connect(function()
    		if config.Callback then
    			Helpers.SafeCall(config.Callback)
    		end
    	end)

    	self.Cleanup:Add(button)
    	table.insert(self.Actions, action)
    	return action
    end

    function Tabs:Filter(query)
    	for _, section in ipairs(self.Sections) do
    		section:Filter(query)
    	end
    end

    function Tabs:SetVisible(visible)
    	if self.Page then
    		self.Page.Visible = visible
    	end
    	if self.RailItem then
    		self.RailItem.Visible = visible
    	end
    end

    function Tabs:Destroy()
    	local window = self.Window
    	if window and not window.Destroyed then
    		for index, candidate in ipairs(window.Tabs) do
    			if candidate == self then
    				table.remove(window.Tabs, index)
    				break
    			end
    		end
    		if window.ActiveTab == self then
    			window.ActiveTab = nil
    			if window.Tabs[1] then
    				window:SelectTab(window.Tabs[1])
    			end
    		end
    	end
    	self.Cleanup:Destroy()
    	self.Sections = {}
    end

    return Tabs
end
Modules["Core.Theme"] = function()
    local Events = require("Utilities.Events")
    local Helpers = require("Utilities.Helpers")

    local Theme = {}

    local PALETTES = {
    	Dark = {
    		Background = "#070708",
    		BackgroundAlt = "#0B0B0D",
    		Surface = "#101012",
    		SurfaceAlt = "#151518",
    		SurfaceHover = "#1D1D22",
    		Border = "#1E1E23",
    		BorderStrong = "#2A2A31",
    		Text = "#F6F6F8",
    		TextMuted = "#8A8A92",
    		TextDim = "#5C5C64",
    		Accent = "#A855F7",
    		AccentSecond = "#EC4899",
    		Positive = "#4ADE80",
    		Warning = "#FBBF24",
    		Danger = "#F87171",
    		Inverse = "#FFFFFF",
    		InverseText = "#08080A",
    	},
    	Midnight = {
    		Background = "#090B12",
    		BackgroundAlt = "#0D1019",
    		Surface = "#12161F",
    		SurfaceAlt = "#171C28",
    		SurfaceHover = "#202736",
    		Border = "#1F2633",
    		BorderStrong = "#2C3648",
    		Text = "#F2F5FF",
    		TextMuted = "#8F9AB6",
    		TextDim = "#5F6A86",
    		Accent = "#6366F1",
    		AccentSecond = "#22D3EE",
    		Positive = "#4ADE80",
    		Warning = "#FBBF24",
    		Danger = "#F87171",
    		Inverse = "#FFFFFF",
    		InverseText = "#0A0D16",
    	},
    	Amethyst = {
    		Background = "#0B0710",
    		BackgroundAlt = "#0F0A16",
    		Surface = "#171021",
    		SurfaceAlt = "#1D1529",
    		SurfaceHover = "#291F38",
    		Border = "#251B32",
    		BorderStrong = "#372844",
    		Text = "#FBF5FF",
    		TextMuted = "#A495B4",
    		TextDim = "#6F617F",
    		Accent = "#C084FC",
    		AccentSecond = "#F472B6",
    		Positive = "#4ADE80",
    		Warning = "#FBBF24",
    		Danger = "#F87171",
    		Inverse = "#FFFFFF",
    		InverseText = "#120A1A",
    	},
    	Light = {
    		Background = "#FFFFFF",
    		BackgroundAlt = "#F7F7FA",
    		Surface = "#F4F4F8",
    		SurfaceAlt = "#EFEFF4",
    		SurfaceHover = "#E5E5EC",
    		Border = "#E3E3EA",
    		BorderStrong = "#D2D2DC",
    		Text = "#101014",
    		TextMuted = "#6C6C78",
    		TextDim = "#9A9AA6",
    		Accent = "#8B5CF6",
    		AccentSecond = "#EC4899",
    		Positive = "#16A34A",
    		Warning = "#D97706",
    		Danger = "#DC2626",
    		Inverse = "#101014",
    		InverseText = "#FFFFFF",
    	},
    }

    local DEFAULTS = {
    	Accent = "#A855F7",
    	AccentSecond = "#EC4899",
    	Positive = "#4ADE80",
    	Warning = "#FBBF24",
    	Question = "#60A5FA",
    }

    local FONTS = {
    	Regular = Enum.Font.Gotham,
    	Medium = Enum.Font.GothamMedium,
    	Bold = Enum.Font.GothamBold,
    	Monospace = Enum.Font.Code,
    }

    local ThemeInstance = {}
    ThemeInstance.__index = ThemeInstance

    function ThemeInstance:Get(key)
    	local value = self.colors[key]
    	if value == nil then
    		return Color3.fromRGB(255, 255, 255)
    	end
    	return value
    end

    function ThemeInstance:Hex(key)
    	return Helpers.ToHex(self:Get(key))
    end

    function ThemeInstance:BuildColours(raw)
    	local colors = {}
    	for key, value in pairs(raw) do
    		if type(value) == "string" and string.sub(value, 1, 1) == "#" then
    			colors[key] = Helpers.Hex(value)
    		elseif typeof(value) == "Color3" then
    			colors[key] = value
    		end
    	end
    	for key, value in pairs(DEFAULTS) do
    		if colors[key] == nil then
    			colors[key] = Helpers.Hex(value)
    		end
    	end
    	return colors
    end

    function ThemeInstance:DeriveAccent(base)
    	local accent = base or self.baseAccent or self:Get("Accent")
    	local hue, saturation, value = accent:ToHSV()
    	local soft = Color3.fromHSV(hue, math.clamp(saturation * 0.72, 0, 1), math.clamp(value * 1.12, 0, 1))
    	local second = self.baseAccentSecond
    	if second == nil then
    		second = Color3.fromHSV((hue + 0.93) % 1, math.clamp(saturation * 0.95, 0, 1), value)
    	end
    	return accent, soft, second
    end

    function ThemeInstance:ApplyAccent(accent, second)
    	self.baseAccent = accent
    	self.baseAccentSecond = second
    	local main, soft, derivedSecond = self:DeriveAccent(accent)
    	self.colors.Accent = main
    	self.colors.AccentSoft = soft
    	self.colors.AccentSecond = second or derivedSecond
    	self.gradient = ColorSequence.new({
    		ColorSequenceKeypoint.new(0, self.colors.Accent),
    		ColorSequenceKeypoint.new(0.55, self.colors.AccentSoft),
    		ColorSequenceKeypoint.new(1, self.colors.AccentSecond),
    	})
    	self.verticalGradient = ColorSequence.new({
    		ColorSequenceKeypoint.new(0, self.colors.AccentSecond),
    		ColorSequenceKeypoint.new(1, self.colors.Accent),
    	})
    end

    function ThemeInstance:Set(name)
    	local palette = PALETTES[name] or PALETTES[self.name] or PALETTES.Dark
    	if type(name) == "string" and PALETTES[name] then
    		self.name = name
    	end
    	self.colors = self:BuildColours(palette)
    	self.accentOverride = nil
    	self.accentSecondOverride = nil
    	self.baseAccent = self.colors.Accent
    	self.baseAccentSecond = self.colors.AccentSecond
    	self:ApplyAccent(self.colors.Accent, self.colors.AccentSecond)
    	self:Refresh()
    end

    function ThemeInstance:SetAccent(accent, second)
    	self.accentOverride = accent
    	self.accentSecondOverride = second
    	self:ApplyAccent(accent, second)
    	self:Refresh()
    end

    function ThemeInstance:Refresh()
    	local colors = self.colors
    	for _, binder in ipairs(self.bindings) do
    		local ok, err = pcall(binder.callback, colors)
    		if not ok then
    			warn("[Arena Gui] theme binding error: " .. tostring(err))
    		end
    	end
    	self.Changed:Fire(colors)
    end

    function ThemeInstance:Bind(callback)
    	table.insert(self.bindings, {
    		callback = callback,
    	})
    	pcall(callback, self.colors)
    	local binding = self.bindings[#self.bindings]
    	return {
    		Disconnect = function()
    			for index, entry in ipairs(self.bindings) do
    				if entry == binding then
    					table.remove(self.bindings, index)
    					break
    				end
    			end
    		end,
    	}
    end

    function ThemeInstance:GetSequence()
    	return self.gradient
    end

    function ThemeInstance:GetVerticalSequence()
    	return self.verticalGradient
    end

    function ThemeInstance:Font(key)
    	return FONTS[key] or FONTS.Regular
    end

    function ThemeInstance:Register(name, palette)
    	if type(name) ~= "string" or type(palette) ~= "table" then
    		return false
    	end
    	PALETTES[name] = palette
    	return true
    end

    function ThemeInstance:GetNames()
    	local names = {}
    	for name in pairs(PALETTES) do
    		table.insert(names, name)
    	end
    	table.sort(names)
    	return names
    end

    function ThemeInstance:IsLight()
    	return self.name == "Light"
    end

    function ThemeInstance:Destroy()
    	self.bindings = {}
    	self.Changed:DisconnectAll()
    end

    function Theme.new(name)
    	local self = setmetatable({
    		name = PALETTES[name] and name or "Dark",
    		colors = {},
    		bindings = {},
    		accentOverride = nil,
    		accentSecondOverride = nil,
    		Changed = Events.new(),
    	}, ThemeInstance)
    	self:Set(self.name)
    	return self
    end

    Theme.Palettes = PALETTES
    Theme.Fonts = FONTS
    Theme.New = Theme.new

    return Theme
end
Modules["Core.Window"] = function()
    local Players = game:GetService("Players")
    local UserInputService = game:GetService("UserInputService")
    local Workspace = game:GetService("Workspace")

    local Helpers = require("Utilities.Helpers")
    local Icons = require("Utilities.Icons")
    local Cleanup = require("Utilities.Cleanup")
    local Events = require("Utilities.Events")
    local Dragging = require("Utilities.Dragging")
    local Animations = require("Services.Animations")
    local TabsModule = require("Core.Tabs")

    local Window = {}
    Window.__index = Window

    local THEME_LABELS = {
    	Dark = "Dark Mode",
    	Midnight = "Midnight Mode",
    	Amethyst = "Amethyst Mode",
    	Light = "Light Mode",
    }

    local function initialsOf(name)
    	local parts = {}
    	for part in string.gmatch(name or "Arena", "%S+") do
    		table.insert(parts, part)
    	end
    	local first = parts[1] or "A"
    	local second = parts[2] or ""
    	return string.upper(string.sub(first, 1, 1) .. string.sub(second, 1, 1))
    end

    function Window.new(arena, config)
    	config = type(config) == "table" and config or {}
    	local self = setmetatable({}, Window)
    	self.Arena = arena
    	self.Theme = arena.Theme
    	self.State = arena.State
    	self.Tooltips = arena.Tooltips
    	self.Notifications = arena.Notifications
    	self.Config = config
    	self.Tabs = {}
    	self.TabCounter = 0
    	self.Minimized = false
    	self.Opened = true
    	self.Cleanup = Cleanup.new()
    	self.TabChanged = Events.new()
    	self.Closed = Events.new()
    	self.MinimizedSignal = Events.new()

    	self.Name = Helpers.ToString(config.Name, "Arena Hub")
    	self.Subtitle = Helpers.ToString(config.Subtitle, "Premium Interface")
    	self.Welcome = Helpers.ToString(config.Welcome, "Welcome back")
    	self.PrivateAccess = config.PrivateAccess
    	if self.PrivateAccess == nil then
    		self.PrivateAccess = "Private Access"
    	end
    	self.AssistantName = config.Assistant
    	if self.AssistantName == nil then
    		self.AssistantName = "AI Assistant"
    	end

    	local viewport = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    	self.Compact = viewport.X < 900
    	self.GuiInset = 0
    	if self.Compact then
    		local ok, inset = pcall(function()
    			return game:GetService("GuiService"):GetGuiInset()
    		end)
    		if ok and inset and inset.Y then
    			self.GuiInset = inset.Y
    		end
    	end
    	local baseWidth, baseHeight
    	if self.Compact then
    		baseWidth = math.clamp(viewport.X - 16, 320, 900)
    		baseHeight = math.clamp(viewport.Y - self.GuiInset - 16, 420, 920)
    	else
    		baseWidth = Helpers.Number(config.Width, 940, 680, 1800)
    		baseHeight = Helpers.Number(config.Height, 630, 460, 1200)
    	end
    	self.BaseSize = Vector2.new(baseWidth, baseHeight)
    	self.MinSize = Vector2.new(620, 440)
    	self.TitlebarHeight = self.Compact and 52 or 56
    	self.HeaderHeight = self.Compact and 64 or 76
    	self.RailWidth = self.Compact and 50 or 58
    	self.RailItemSize = self.Compact and 32 or 36
    	self.RailInset = self.Compact and 9 or 11
    	self.RailSpacing = self.Compact and 6 or 8
    	self.Draggable = Helpers.Boolean(config.Draggable, true)
    	self.Minimizable = Helpers.Boolean(config.Minimizable, true)
    	self.Closable = Helpers.Boolean(config.Closable, true)
    	self.ShowSearch = Helpers.Boolean(config.ShowSearch, true)
    	self.ShowNotifications = Helpers.Boolean(config.ShowNotifications, true)
    	self.ShowProfile = Helpers.Boolean(config.ShowProfile, true)
    	self.ToggleKeybind = config.ToggleKeybind

    	local playerGui = Helpers.GetPlayerGui()
    	self.Gui = Helpers.Create("ScreenGui", {
    		Name = "ArenaGui",
    		IgnoreGuiInset = not self.Compact,
    		ResetOnSpawn = false,
    		DisplayOrder = Helpers.Number(config.DisplayOrder, 50, 1, 9999),
    		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    		Parent = playerGui,
    	})
    	self.Cleanup:Add(self.Gui)

    	self:BuildRoot()
    	self:BuildTitlebar()
    	self:BuildBody()
    	self:BuildPopups()
    	self:BindTheme()
    	self:UpdateResponsive()

    	local camera = Workspace.CurrentCamera
    	self.Cleanup:Add(camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
    		self:UpdateResponsive()
    	end))

    	self.Root.Size = UDim2.fromOffset(self.BaseSize.X * 0.92, self.BaseSize.Y * 0.92)
    	Animations.Tween(self.Root, {
    		Size = UDim2.fromOffset(self.BaseSize.X, self.BaseSize.Y),
    	}, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

    	task.defer(function()
    		if self.Destroyed or not self.Root then
    			return
    		end
    		if self.Opened and not self.Minimized and self.Root.Size.Y.Offset < self.BaseSize.Y * 0.5 then
    			self.Root.Size = UDim2.fromOffset(self.BaseSize.X, self.BaseSize.Y)
    		end
    		if self.Body then
    			self.Body.Visible = true
    		end
    		if self.Content then
    			self.Content.Visible = true
    		end
    		if self.Header then
    			self.Header.Visible = true
    		end
    		if self.PageHost then
    			self.PageHost.Visible = true
    		end
    	end)

    	return self
    end

    function Window:BuildRoot()
    	local theme = self.Theme
    	self.Stage = Helpers.Create("Frame", {
    		Name = "Stage",
    		BackgroundTransparency = 1,
    		Size = UDim2.fromScale(1, 1),
    		Parent = self.Gui,
    	})
    	self.Scale = Helpers.Scale(self.Stage)
    	self.Root = Helpers.Create("Frame", {
    		Name = "Window",
    		Active = true,
    		AnchorPoint = Vector2.new(0.5, 0.5),
    		BackgroundColor3 = theme:Get("Background"),
    		Position = UDim2.fromScale(0.5, 0.5),
    		Size = UDim2.fromOffset(self.BaseSize.X, self.BaseSize.Y),
    		ClipsDescendants = true,
    		Parent = self.Stage,
    	})
    	Helpers.Corner(self.Root, 20)
    	if self.Compact then
    		local launcher = Helpers.Create("TextButton", {
    			Name = "Launcher",
    			AnchorPoint = Vector2.new(1, 1),
    			Position = UDim2.new(1, -18, 1, -18),
    			Size = UDim2.fromOffset(52, 52),
    			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    			AutoButtonColor = false,
    			Text = "",
    			Visible = false,
    			ZIndex = 90,
    			Parent = self.Gui,
    		})
    		Helpers.Circle(launcher)
    		Helpers.Stroke(launcher, theme:Get("BorderStrong"), 1, 0.25)
    		local launcherGradient = Helpers.Gradient(launcher, theme:GetSequence(), 35)
    		local launcherInner = Helpers.Create("Frame", {
    			AnchorPoint = Vector2.new(0.5, 0.5),
    			Position = UDim2.fromScale(0.5, 0.5),
    			Size = UDim2.fromOffset(38, 38),
    			BackgroundColor3 = theme:Get("Background"),
    			Parent = launcher,
    		})
    		Helpers.Circle(launcherInner)
    		local launcherIcon = Icons.Create("sparkle", 18, theme:Get("Text"), 1.6)
    		launcherIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    		launcherIcon.Position = UDim2.fromScale(0.5, 0.5)
    		launcherIcon.Parent = launcherInner
    		self.Cleanup:Add(launcher)
    		self.Cleanup:Add(theme:Bind(function(colors)
    			launcherGradient.Color = self.Theme:GetSequence()
    			launcherInner.BackgroundColor3 = colors.Background
    			Icons.SetColor(launcherIcon, colors.Text)
    		end))
    		launcher.MouseButton1Click:Connect(function()
    			self:Open()
    		end)
    		self.Launcher = launcher
    	end
    	self.Stroke = Helpers.Stroke(self.Root, theme:Get("BorderStrong"), 1, 0.35)
    	self.BackgroundGradient = Helpers.Gradient(
    		self.Root,
    		Helpers.Sequence(Helpers.Lighten(theme:Get("Background"), 0.035), theme:Get("Background")),
    		90
    	)
    end

    function Window:CreateIconButton(parent, iconName, tooltip, callback, size)
    	local theme = self.Theme
    	local button = Helpers.Create("TextButton", {
    		Name = iconName,
    		BackgroundColor3 = theme:Get("SurfaceAlt"),
    		AutoButtonColor = false,
    		Text = "",
    		Size = UDim2.fromOffset(size or 30, size or 30),
    		Parent = parent,
    	})
    	Helpers.Circle(button)
    	local stroke = Helpers.Stroke(button, theme:Get("Border"), 1, 0.2)
    	local icon = Icons.Create(iconName, 14, theme:Get("TextMuted"), 1.4)
    	icon.Position = UDim2.fromScale(0.5, 0.5)
    	icon.AnchorPoint = Vector2.new(0.5, 0.5)
    	icon.Parent = button

    	self.Cleanup:Add(theme:Bind(function(colors)
    		button.BackgroundColor3 = colors.SurfaceAlt
    		stroke.Color = colors.Border
    		Icons.SetColor(icon, colors.TextMuted)
    	end))

    	button.MouseEnter:Connect(function()
    		Animations.Tween(button, {
    			BackgroundColor3 = theme:Get("SurfaceHover"),
    		}, 0.16)
    		Icons.SetColor(icon, theme:Get("Text"))
    	end)
    	button.MouseLeave:Connect(function()
    		Animations.Tween(button, {
    			BackgroundColor3 = theme:Get("SurfaceAlt"),
    		}, 0.16)
    		Icons.SetColor(icon, theme:Get("TextMuted"))
    	end)
    	if callback then
    		button.MouseButton1Click:Connect(function()
    			Helpers.SafeCall(callback)
    		end)
    	end
    	if tooltip and self.Tooltips then
    		self.Cleanup:Add(self.Tooltips:Attach(button, tooltip))
    	end
    	return button, icon
    end

    function Window:BuildTitlebar()
    	local theme = self.Theme
    	local titlebar = Helpers.Create("Frame", {
    		Name = "Titlebar",
    		Active = true,
    		BackgroundColor3 = theme:Get("BackgroundAlt"),
    		Size = UDim2.new(1, 0, 0, self.TitlebarHeight),
    		Parent = self.Root,
    	})
    	self.Titlebar = titlebar

    	self.Cleanup:Add(theme:Bind(function(colors)
    		titlebar.BackgroundColor3 = colors.BackgroundAlt
    	end))

    	local bottomLine = Helpers.Create("Frame", {
    		Name = "Divider",
    		AnchorPoint = Vector2.new(0, 1),
    		BackgroundColor3 = theme:Get("Border"),
    		BackgroundTransparency = 0.35,
    		BorderSizePixel = 0,
    		Position = UDim2.new(0, 0, 1, 0),
    		Size = UDim2.new(1, 0, 0, 1),
    		Parent = titlebar,
    	})
    	self.Cleanup:Add(theme:Bind(function(colors)
    		bottomLine.BackgroundColor3 = colors.Border
    	end))

    	local brand = Helpers.Create("Frame", {
    		Name = "Brand",
    		BackgroundTransparency = 1,
    		Size = UDim2.fromOffset(self.Compact and 46 or 58, self.TitlebarHeight),
    		Parent = titlebar,
    	})
    	local brandLine = Helpers.Create("Frame", {
    		Name = "Divider",
    		AnchorPoint = Vector2.new(1, 0.5),
    		BackgroundColor3 = theme:Get("Border"),
    		BackgroundTransparency = 0.35,
    		BorderSizePixel = 0,
    		Position = UDim2.new(1, 0, 0.5, 0),
    		Size = UDim2.new(0, 1, 1, 0),
    		Parent = brand,
    	})
    	self.Cleanup:Add(theme:Bind(function(colors)
    		brandLine.BackgroundColor3 = colors.Border
    	end))

    	local logo = Helpers.Create("Frame", {
    		Name = "Logo",
    		AnchorPoint = Vector2.new(0.5, 0.5),
    		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    		Position = UDim2.fromScale(0.5, 0.5),
    		Size = UDim2.fromOffset(self.Compact and 24 or 26, self.Compact and 24 or 26),
    		Parent = brand,
    	})
    	Helpers.Circle(logo)
    	local logoGradient = Helpers.Gradient(logo, theme:GetSequence(), 35)
    	local logoInner = Helpers.Create("Frame", {
    		AnchorPoint = Vector2.new(0.5, 0.5),
    		BackgroundColor3 = theme:Get("Background"),
    		Position = UDim2.fromScale(0.5, 0.5),
    		Size = UDim2.fromOffset(19, 19),
    		Parent = logo,
    	})
    	Helpers.Circle(logoInner)
    	local logoCore = Helpers.Create("Frame", {
    		AnchorPoint = Vector2.new(0.5, 0.5),
    		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    		Position = UDim2.fromScale(0.5, 0.5),
    		Size = UDim2.fromOffset(10, 10),
    		Parent = logo,
    	})
    	Helpers.Circle(logoCore)
    	local logoCoreGradient = Helpers.Gradient(logoCore, theme:GetVerticalSequence(), 120)
    	self.Cleanup:Add(theme:Bind(function(colors)
    		logoGradient.Color = self.Theme:GetSequence()
    		logoInner.BackgroundColor3 = colors.Background
    		logoCoreGradient.Color = self.Theme:GetVerticalSequence()
    	end))

    	self.TitleLabel = Helpers.Label({
    		Font = theme:Font("Medium"),
    		Text = self.Name,
    		TextSize = 11,
    		TextColor3 = theme:Get("TextMuted"),
    		TextTruncate = Enum.TextTruncate.AtEnd,
    		Position = UDim2.fromOffset(66, 14),
    		Size = UDim2.fromOffset(122, 14),
    		Parent = titlebar,
    	})
    	self.SubtitleLabel = Helpers.Label({
    		Font = theme:Font("Regular"),
    		Text = self.Subtitle,
    		TextSize = 9,
    		TextColor3 = theme:Get("TextDim"),
    		TextTruncate = Enum.TextTruncate.AtEnd,
    		Position = UDim2.fromOffset(66, 29),
    		Size = UDim2.fromOffset(122, 12),
    		Parent = titlebar,
    	})

    	local compactBar = self.Compact or self.BaseSize.X < 880
    	if compactBar then
    		self.TitleLabel.Visible = false
    		self.SubtitleLabel.Visible = false
    	end
    	local searchX = compactBar and (self.Compact and 54 or 72) or 196
    	local searchWidth
    	if self.Compact then
    		searchWidth = math.max(88, self.BaseSize.X - 54 - 250)
    	elseif compactBar then
    		searchWidth = 168
    	else
    		searchWidth = 206
    	end
    	if not self.ShowSearch then
    		searchWidth = 0
    	end
    	local searchHeight = self.Compact and 28 or 30
    	local showAssistant = self.AssistantName ~= false
    		and self.AssistantName ~= ""
    		and not self.Compact
    		and self.BaseSize.X >= 800

    	if self.ShowSearch then
    		local searchFrame = Helpers.Create("Frame", {
    			Name = "Search",
    			BackgroundColor3 = theme:Get("SurfaceAlt"),
    			Position = UDim2.fromOffset(searchX, math.floor((self.TitlebarHeight - searchHeight) / 2)),
    			Size = UDim2.fromOffset(searchWidth, searchHeight),
    			Parent = titlebar,
    		})
    		Helpers.Corner(searchFrame, 15)
    		local searchStroke = Helpers.Stroke(searchFrame, theme:Get("Border"), 1, 0.25)
    		local searchIcon = Icons.Create("search", 13, theme:Get("TextDim"), 1.4)
    		searchIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    		searchIcon.Position = UDim2.new(0, 15, 0.5, 0)
    		searchIcon.Parent = searchFrame

    		self.SearchBox = Helpers.Create("TextBox", {
    			Name = "SearchBox",
    			BackgroundTransparency = 1,
    			ClearTextOnFocus = false,
    			Font = theme:Font("Regular"),
    			PlaceholderColor3 = theme:Get("TextDim"),
    			PlaceholderText = self.Compact and "Search" or "Type to search...",
    			Text = "",
    			TextColor3 = theme:Get("Text"),
    			TextSize = 11,
    			TextXAlignment = Enum.TextXAlignment.Left,
    			Position = UDim2.fromOffset(27, 0),
    			Size = UDim2.new(1, -37, 1, 0),
    			Parent = searchFrame,
    		})
    		self.SearchFrame = searchFrame

    		local function applyQuery()
    			self.Arena.Search:SetQuery(self.SearchBox.Text)
    		end
    		self.Cleanup:Add(self.SearchBox:GetPropertyChangedSignal("Text"):Connect(applyQuery))
    		self.Cleanup:Add(self.SearchBox.Focused:Connect(function()
    			searchStroke.Color = theme:Get("Accent")
    			searchStroke.Transparency = 0
    			Icons.SetColor(searchIcon, theme:Get("AccentSoft"))
    		end))
    		self.Cleanup:Add(self.SearchBox.FocusLost:Connect(function()
    			searchStroke.Color = theme:Get("Border")
    			searchStroke.Transparency = 0.25
    			Icons.SetColor(searchIcon, theme:Get("TextDim"))
    		end))
    		self.Cleanup:Add(theme:Bind(function(colors)
    			searchFrame.BackgroundColor3 = colors.SurfaceAlt
    			searchStroke.Color = colors.Border
    			searchStroke.Transparency = 0.25
    			self.SearchBox.TextColor3 = colors.Text
    			self.SearchBox.PlaceholderColor3 = colors.TextDim
    			Icons.SetColor(searchIcon, colors.TextDim)
    		end))
    	end

    	local right = Helpers.Create("Frame", {
    		Name = "Controls",
    		AnchorPoint = Vector2.new(1, 0.5),
    		BackgroundTransparency = 1,
    		Position = UDim2.new(1, self.Compact and -10 or -14, 0.5, 0),
    		Size = UDim2.fromOffset(10, 32),
    		AutomaticSize = Enum.AutomaticSize.X,
    		Parent = titlebar,
    	})
    	Helpers.Create("UIListLayout", {
    		FillDirection = Enum.FillDirection.Horizontal,
    		VerticalAlignment = Enum.VerticalAlignment.Center,
    		HorizontalAlignment = Enum.HorizontalAlignment.Right,
    		SortOrder = Enum.SortOrder.LayoutOrder,
    		Padding = UDim.new(0, self.Compact and 6 or 8),
    		Parent = right,
    	})
    	if showAssistant then
    		local assistant = Helpers.Create("TextButton", {
    			Name = "Assistant",
    			BackgroundColor3 = theme:Get("SurfaceAlt"),
    			AutoButtonColor = false,
    			Text = "",
    			Size = UDim2.fromOffset(118, 30),
    			LayoutOrder = 1,
    			Parent = titlebar,
    		})
    		assistant.AnchorPoint = Vector2.new(0, 0.5)
    		assistant.Position = UDim2.new(0, searchX + searchWidth + 10, 0.5, 0)
    		Helpers.Corner(assistant, 15)
    		local assistantStroke = Helpers.Stroke(assistant, theme:Get("Border"), 1, 0.25)
    		local assistantIcon = Icons.Create("sparkle", 13, theme:Get("AccentSoft"), 1.4)
    		assistantIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    		assistantIcon.Position = UDim2.new(0, 15, 0.5, 0)
    		assistantIcon.Parent = assistant
    		local assistantLabel = Helpers.Label({
    			Font = theme:Font("Medium"),
    			Text = self.AssistantName,
    			TextSize = 11,
    			TextColor3 = theme:Get("TextMuted"),
    			Position = UDim2.fromOffset(25, 0),
    			Size = UDim2.new(1, -34, 1, 0),
    			Parent = assistant,
    		})
    		self.Cleanup:Add(theme:Bind(function(colors)
    			assistant.BackgroundColor3 = colors.SurfaceAlt
    			assistantStroke.Color = colors.Border
    			assistantLabel.TextColor3 = colors.TextMuted
    			Icons.SetColor(assistantIcon, colors.AccentSoft)
    		end))
    		assistant.MouseEnter:Connect(function()
    			Animations.Tween(assistant, {
    				BackgroundColor3 = theme:Get("SurfaceHover"),
    			}, 0.16)
    		end)
    		assistant.MouseLeave:Connect(function()
    			Animations.Tween(assistant, {
    				BackgroundColor3 = theme:Get("SurfaceAlt"),
    			}, 0.16)
    		end)
    		assistant.MouseButton1Click:Connect(function()
    			if type(self.Config.OnAssistant) == "function" then
    				Helpers.SafeCall(self.Config.OnAssistant, self)
    			else
    				self:FocusSearch()
    			end
    		end)
    		if self.Tooltips then
    			self.Cleanup:Add(self.Tooltips:Attach(assistant, self.AssistantName))
    		end
    	end

    	local themeButton = Helpers.Create("TextButton", {
    		Name = "Theme",
    		BackgroundTransparency = 1,
    		AutoButtonColor = false,
    		Text = "",
    		Size = UDim2.fromOffset(self.Compact and 30 or 96, 30),
    		LayoutOrder = 2,
    		Parent = right,
    	})
    	local themeIcon = Icons.Create("palette", 14, theme:Get("Text"), 1.4)
    	themeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    	if self.Compact then
    		themeIcon.Position = UDim2.fromScale(0.5, 0.5)
    	else
    		themeIcon.Position = UDim2.new(0, 10, 0.5, 0)
    	end
    	themeIcon.Parent = themeButton
    	local themeLabel
    	if not self.Compact then
    		themeLabel = Helpers.Label({
    			Font = theme:Font("Medium"),
    			Text = THEME_LABELS[self.Theme.name] or "Dark Mode",
    			TextSize = 11,
    			TextColor3 = theme:Get("Text"),
    			Position = UDim2.fromOffset(22, 0),
    			Size = UDim2.new(1, -22, 1, 0),
    			Parent = themeButton,
    		})
    	end
    	self.ThemeButton = themeButton
    	self.ThemeLabel = themeLabel
    	self.Cleanup:Add(theme:Bind(function(colors)
    		Icons.SetColor(themeIcon, colors.Text)
    		if themeLabel then
    			themeLabel.TextColor3 = colors.Text
    			themeLabel.Text = THEME_LABELS[self.Theme.name] or self.Theme.name
    		end
    	end))
    	themeButton.MouseButton1Click:Connect(function()
    		self.Arena:CycleTheme()
    	end)
    	if self.Tooltips then
    		self.Cleanup:Add(self.Tooltips:Attach(themeButton, "Cycle interface theme"))
    	end

    	local bell
    	if self.ShowNotifications then
    		bell = self:CreateIconButton(right, "bell", "Notifications", function()
    			self:ToggleNotifications()
    		end, 30)
    		bell.LayoutOrder = 3
    		self.BellButton = bell
    		local dot = Helpers.Create("Frame", {
    			Name = "Dot",
    			AnchorPoint = Vector2.new(0.5, 0.5),
    			BackgroundColor3 = theme:Get("AccentSecond"),
    			Position = UDim2.new(1, -8, 0, 8),
    			Size = UDim2.fromOffset(6, 6),
    			Parent = bell,
    		})
    		Helpers.Circle(dot)
    	end

    	if self.ShowProfile then
    		local profile = Helpers.Create("TextButton", {
    			Name = "Profile",
    			BackgroundTransparency = 1,
    			AutoButtonColor = false,
    			Text = "",
    			Size = UDim2.fromOffset(32, 32),
    			LayoutOrder = 4,
    			Parent = right,
    		})
    		local ring = Helpers.Create("Frame", {
    			Name = "Ring",
    			AnchorPoint = Vector2.new(0.5, 0.5),
    			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    			Position = UDim2.fromScale(0.5, 0.5),
    			Size = UDim2.fromOffset(32, 32),
    			Parent = profile,
    		})
    		Helpers.Circle(ring)
    		local ringGradient = Helpers.Gradient(ring, theme:GetSequence(), 220)
    		local inner = Helpers.Create("Frame", {
    			AnchorPoint = Vector2.new(0.5, 0.5),
    			BackgroundColor3 = theme:Get("Background"),
    			Position = UDim2.fromScale(0.5, 0.5),
    			Size = UDim2.fromOffset(28, 28),
    			Parent = ring,
    		})
    		Helpers.Circle(inner)
    		local avatarFrame = Helpers.Create("Frame", {
    			AnchorPoint = Vector2.new(0.5, 0.5),
    			BackgroundColor3 = theme:Get("SurfaceHover"),
    			Position = UDim2.fromScale(0.5, 0.5),
    			Size = UDim2.fromOffset(24, 24),
    			ClipsDescendants = true,
    			Parent = ring,
    		})
    		Helpers.Circle(avatarFrame)

    		local player = Players.LocalPlayer
    		local displayName = "Arena"
    		if player then
    			displayName = player.DisplayName or player.Name
    		end
    		local avatarText = Helpers.Label({
    			Font = theme:Font("Bold"),
    			Text = initialsOf(displayName),
    			TextSize = 9,
    			TextColor3 = theme:Get("Text"),
    			TextXAlignment = Enum.TextXAlignment.Center,
    			Size = UDim2.fromScale(1, 1),
    			Parent = avatarFrame,
    		})
    		local avatarImage = Helpers.Create("ImageLabel", {
    			BackgroundTransparency = 1,
    			ImageTransparency = 1,
    			ScaleType = Enum.ScaleType.Crop,
    			Size = UDim2.fromScale(1, 1),
    			Parent = avatarFrame,
    		})

    		if player then
    			task.spawn(function()
    				local ok, content = pcall(function()
    					return Players:GetUserThumbnailAsync(
    						player.UserId,
    						Enum.ThumbnailType.HeadShot,
    						Enum.ThumbnailSize.Size100x100
    					)
    				end)
    				if ok and typeof(content) == "string" and content ~= "" and avatarImage.Parent then
    					avatarImage.Image = content
    					Animations.Tween(avatarImage, {
    						ImageTransparency = 0,
    					}, 0.2)
    				end
    			end)
    		end

    		local presence = Helpers.Create("Frame", {
    			AnchorPoint = Vector2.new(0.5, 0.5),
    			BackgroundColor3 = theme:Get("Positive"),
    			Position = UDim2.fromScale(0.86, 0.86),
    			Size = UDim2.fromOffset(7, 7),
    			Parent = ring,
    		})
    		Helpers.Circle(presence)

    		self.Cleanup:Add(theme:Bind(function(colors)
    			ringGradient.Color = self.Theme:GetSequence()
    			inner.BackgroundColor3 = colors.Background
    			avatarFrame.BackgroundColor3 = colors.SurfaceHover
    			avatarText.TextColor3 = colors.Text
    			presence.BackgroundColor3 = colors.Positive
    		end))

    		self.ProfileButton = profile
    		profile.MouseButton1Click:Connect(function()
    			self:ToggleProfile()
    		end)
    		if self.Tooltips then
    			self.Cleanup:Add(self.Tooltips:Attach(profile, displayName))
    		end
    	end

    	if self.Minimizable then
    		local minimize = self:CreateIconButton(right, "minus", "Minimize", function()
    			if self.Minimized then
    				self:Restore()
    			else
    				self:Minimize()
    			end
    		end, self.Compact and 30 or 26)
    		minimize.LayoutOrder = 5
    	end

    	if self.Closable then
    		local close = self:CreateIconButton(right, "close", "Close", function()
    			self:Close()
    		end, self.Compact and 30 or 26)
    		close.LayoutOrder = 6
    		close.MouseEnter:Connect(function()
    			Animations.Tween(close, {
    				BackgroundColor3 = theme:Get("Danger"),
    			}, 0.16)
    		end)
    	end

    	titlebar.MouseButton1Click:Connect(function()
    		if self.Minimized then
    			self:Restore()
    		end
    	end)

    	if self.Draggable then
    		self.DragConnection = Dragging.Bind(self.Root, titlebar, {
    			Padding = 6,
    			Scale = function()
    				return self.Scale.Scale
    			end,
    		})
    	end
    end

    function Window:BuildBody()
    	local theme = self.Theme
    	local body = Helpers.Create("Frame", {
    		Name = "Body",
    		BackgroundTransparency = 1,
    		Position = UDim2.fromOffset(0, self.TitlebarHeight),
    		Size = UDim2.new(1, 0, 1, -self.TitlebarHeight),
    		Parent = self.Root,
    	})
    	self.Body = body

    	local rail = Helpers.Create("Frame", {
    		Name = "Rail",
    		BackgroundTransparency = 1,
    		Size = UDim2.new(0, self.RailWidth, 1, 0),
    		Parent = body,
    	})
    	local railLine = Helpers.Create("Frame", {
    		Name = "Divider",
    		AnchorPoint = Vector2.new(1, 0),
    		BackgroundColor3 = theme:Get("Border"),
    		BackgroundTransparency = 0.35,
    		BorderSizePixel = 0,
    		Position = UDim2.new(1, 0, 0, 0),
    		Size = UDim2.new(0, 1, 1, 0),
    		Parent = rail,
    	})
    	self.Cleanup:Add(theme:Bind(function(colors)
    		railLine.BackgroundColor3 = colors.Border
    	end))

    	self.RailList = Helpers.Create("Frame", {
    		Name = "Items",
    		BackgroundTransparency = 1,
    		Position = UDim2.fromOffset(self.RailInset, self.Compact and 12 or 16),
    		Size = UDim2.new(0, self.RailItemSize, 0, 0),
    		AutomaticSize = Enum.AutomaticSize.Y,
    		Parent = rail,
    	})
    	Helpers.List(self.RailList, self.RailSpacing, false, Enum.HorizontalAlignment.Center)

    	local content = Helpers.Create("Frame", {
    		Name = "Content",
    		BackgroundTransparency = 1,
    		Position = UDim2.fromOffset(self.RailWidth, 0),
    		Size = UDim2.new(1, -self.RailWidth, 1, 0),
    		Parent = body,
    	})
    	self.Content = content

    	local header = Helpers.Create("Frame", {
    		Name = "Header",
    		BackgroundTransparency = 1,
    		Size = UDim2.new(1, 0, 0, self.HeaderHeight),
    		Parent = content,
    	})
    	self.Header = header

    	local welcome = Helpers.Create("TextLabel", {
    		BackgroundTransparency = 1,
    		Font = theme:Font("Regular"),
    		Text = self.Welcome,
    		TextSize = 11,
    		TextXAlignment = Enum.TextXAlignment.Left,
    		TextColor3 = theme:Get("TextMuted"),
    		Position = UDim2.fromOffset(self.Compact and 14 or 20, self.Compact and 8 or 12),
    		Size = UDim2.new(1, self.Compact and -28 or -160, 0, 14),
    		TextTruncate = Enum.TextTruncate.AtEnd,
    		Parent = header,
    	})
    	self.WelcomeLabel = welcome

    	local titleRow = Helpers.Create("Frame", {
    		Name = "TitleRow",
    		BackgroundTransparency = 1,
    		Position = UDim2.fromOffset(self.Compact and 14 or 20, self.Compact and 25 or 30),
    		Size = UDim2.new(1, self.Compact and -28 or -180, 0, self.Compact and 27 or 30),
    		Parent = header,
    	})
    	Helpers.List(titleRow, 10, true, Enum.HorizontalAlignment.Left)
    	local titleLayout = titleRow:FindFirstChildOfClass("UIListLayout")
    	if titleLayout then
    		titleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    	end

    	self.HeaderTitle = Helpers.Create("TextLabel", {
    		BackgroundTransparency = 1,
    		Font = theme:Font("Bold"),
    		Text = self.Name,
    		TextSize = self.Compact and 20 or 24,
    		TextXAlignment = Enum.TextXAlignment.Left,
    		TextColor3 = theme:Get("Text"),
    		AutomaticSize = Enum.AutomaticSize.X,
    		Size = UDim2.fromOffset(0, 30),
    		Parent = titleRow,
    	})
    	Helpers.Create("UITextSizeConstraint", {
    		MaxTextSize = self.Compact and 20 or 24,
    		MinTextSize = 10,
    		Parent = self.HeaderTitle,
    	})

    	if self.PrivateAccess and self.PrivateAccess ~= "" and not self.Compact then
    		local pill = Helpers.Create("Frame", {
    			Name = "Access",
    			BackgroundColor3 = theme:Get("SurfaceAlt"),
    			Size = UDim2.fromOffset(0, 21),
    			AutomaticSize = Enum.AutomaticSize.X,
    			Parent = titleRow,
    		})
    		Helpers.Corner(pill, 11)
    		local pillStroke = Helpers.Stroke(pill, theme:Get("Border"), 1, 0.15)
    		Helpers.Padding(pill, 0, 9, 0, 7)
    		Helpers.Create("UIListLayout", {
    			FillDirection = Enum.FillDirection.Horizontal,
    			VerticalAlignment = Enum.VerticalAlignment.Center,
    			SortOrder = Enum.SortOrder.LayoutOrder,
    			Padding = UDim.new(0, 5),
    			Parent = pill,
    		})
    		local lock = Icons.Create("lock", 10, theme:Get("TextMuted"), 1.4)
    		lock.LayoutOrder = 1
    		lock.Parent = pill
    		local accessLabel = Helpers.Label({
    			Font = theme:Font("Medium"),
    			Text = Helpers.ToString(self.PrivateAccess, ""),
    			TextSize = 9,
    			TextColor3 = theme:Get("TextMuted"),
    			AutomaticSize = Enum.AutomaticSize.X,
    			Size = UDim2.fromOffset(0, 21),
    			LayoutOrder = 2,
    			Parent = pill,
    		})
    		self.Cleanup:Add(theme:Bind(function(colors)
    			pill.BackgroundColor3 = colors.SurfaceAlt
    			pillStroke.Color = colors.Border
    			accessLabel.TextColor3 = colors.TextMuted
    			Icons.SetColor(lock, colors.TextMuted)
    		end))
    		self.AccessPill = pill
    	end

    	self.ActionHost = Helpers.Create("Frame", {
    		Name = "Actions",
    		AnchorPoint = Vector2.new(1, 0.5),
    		BackgroundTransparency = 1,
    		Position = UDim2.new(1, -20, 0, 46),
    		Size = UDim2.fromOffset(0, 34),
    		AutomaticSize = Enum.AutomaticSize.X,
    		Visible = not self.Compact,
    		Parent = header,
    	})
    	local actionLayout = Helpers.Create("UIListLayout", {
    		FillDirection = Enum.FillDirection.Horizontal,
    		VerticalAlignment = Enum.VerticalAlignment.Center,
    		HorizontalAlignment = Enum.HorizontalAlignment.Right,
    		SortOrder = Enum.SortOrder.LayoutOrder,
    		Padding = UDim.new(0, 8),
    		Parent = self.ActionHost,
    	})
    	actionLayout.Name = "ActionLayout"

    	self.PageHost = Helpers.Create("Frame", {
    		Name = "Pages",
    		BackgroundTransparency = 1,
    		Position = UDim2.fromOffset(0, self.HeaderHeight),
    		Size = UDim2.new(1, 0, 1, -self.HeaderHeight),
    		ClipsDescendants = true,
    		Parent = content,
    	})

    	self.Cleanup:Add(theme:Bind(function(colors)
    		welcome.TextColor3 = colors.TextMuted
    		self.HeaderTitle.TextColor3 = colors.Text
    	end))
    end

    function Window:BuildPopups()
    	self.PopupLayer = Helpers.Create("Frame", {
    		Name = "PopupLayer",
    		BackgroundTransparency = 1,
    		Size = UDim2.fromScale(1, 1),
    		ZIndex = 60,
    		ClipsDescendants = false,
    		Parent = self.Root,
    	})
    	self.ActivePopup = nil

    	self.Cleanup:Add(UserInputService.InputBegan:Connect(function(input)
    		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
    			return
    		end
    		if self.ActivePopup and not Helpers.Within(self.ActivePopup.frame, input.Position) then
    			if self.PopupAnchor and Helpers.Within(self.PopupAnchor, input.Position) then
    				return
    			end
    			local popup = self.ActivePopup
    			task.delay(0.05, function()
    				if self.ActivePopup == popup then
    					self:ClosePopup()
    				end
    			end)
    		end
    	end))
    end

    function Window:ClosePopup()
    	if not self.ActivePopup then
    		return
    	end
    	local popup = self.ActivePopup
    	self.ActivePopup = nil
    	self.PopupHovered = false
    	self.PopupAnchor = nil
    	if popup.destroy then
    		popup.destroy()
    	end
    end

    function Window:OpenPopup(identifier, width, height, build)
    	if self.ActivePopup and self.ActivePopup.identifier == identifier then
    		self:ClosePopup()
    		return nil
    	end
    	self:ClosePopup()
    	self.PopupAnchor = nil

    	local frame = Helpers.Create("Frame", {
    		Name = identifier,
    		AnchorPoint = Vector2.new(1, 0),
    		BackgroundColor3 = self.Theme:Get("Surface"),
    		Position = UDim2.new(1, -14, 0, 50),
    		Size = UDim2.fromOffset(width, height),
    		Parent = self.PopupLayer,
    	})
    	Helpers.Corner(frame, 13)
    	local stroke = Helpers.Stroke(frame, self.Theme:Get("BorderStrong"), 1, 0.2)
    	local frameScale = Helpers.Scale(frame)
    	frameScale.Scale = 0.92
    	Animations.Tween(frameScale, {
    		Scale = 1,
    	}, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    	local painter = self.Theme:Bind(function(colors)
    		frame.BackgroundColor3 = colors.Surface
    		stroke.Color = colors.BorderStrong
    	end)

    	local popup = {
    		identifier = identifier,
    		frame = frame,
    		destroy = function()
    			painter:Disconnect()
    			frame:Destroy()
    		end,
    	}
    	self.ActivePopup = popup
    	self.PopupHovered = false

    	frame.MouseEnter:Connect(function()
    		self.PopupHovered = true
    	end)
    	frame.MouseLeave:Connect(function()
    		self.PopupHovered = false
    	end)

    	if build then
    		build(frame)
    	end
    	return popup
    end

    function Window:ToggleNotifications()
    	if self.ActivePopup and self.ActivePopup.identifier == "Notifications" then
    		self:ClosePopup()
    		return
    	end
    	local theme = self.Theme
    	self:OpenPopup("Notifications", 264, 316, function(frame)
    		self.PopupAnchor = self.BellButton
    		Helpers.Padding(frame, 14, 14, 14, 14)
    		Helpers.List(frame, 8)

    		local header = Helpers.Create("Frame", {
    			BackgroundTransparency = 1,
    			Size = UDim2.new(1, 0, 0, 18),
    			Parent = frame,
    		})
    		Helpers.Label({
    			Font = theme:Font("Medium"),
    			Text = "Notifications",
    			TextSize = 12,
    			TextColor3 = theme:Get("Text"),
    			Size = UDim2.fromScale(1, 1),
    			Parent = header,
    		})

    		local history = self.Notifications:GetHistory()
    		if #history == 0 then
    			Helpers.Label({
    				Font = theme:Font("Regular"),
    				Text = "Nothing here yet. New alerts will appear as they arrive.",
    				TextSize = 11,
    				TextColor3 = theme:Get("TextMuted"),
    				TextWrapped = true,
    				TextYAlignment = Enum.TextYAlignment.Top,
    				Size = UDim2.new(1, 0, 0, 48),
    				Parent = frame,
    			})
    			return
    		end

    		for index = 1, math.min(#history, 4) do
    			local item = history[index]
    			local row = Helpers.Create("Frame", {
    				BackgroundColor3 = theme:Get("SurfaceAlt"),
    				Size = UDim2.new(1, 0, 0, 54),
    				Parent = frame,
    			})
    			Helpers.Corner(row, 9)
    			Helpers.Label({
    				Font = theme:Font("Medium"),
    				Text = item.Title,
    				TextSize = 11,
    				TextColor3 = theme:Get("Text"),
    				Position = UDim2.fromOffset(10, 8),
    				Size = UDim2.new(1, -20, 0, 14),
    				Parent = row,
    			})
    			Helpers.Label({
    				Font = theme:Font("Regular"),
    				Text = item.Description ~= "" and item.Description or "New activity",
    				TextSize = 10,
    				TextColor3 = theme:Get("TextMuted"),
    				TextWrapped = true,
    				TextTruncate = Enum.TextTruncate.AtEnd,
    				Position = UDim2.fromOffset(10, 23),
    				Size = UDim2.new(1, -20, 0, 22),
    				Parent = row,
    			})
    		end
    	end)
    end

    function Window:ToggleProfile()
    	if self.ActivePopup and self.ActivePopup.identifier == "Profile" then
    		self:ClosePopup()
    		return
    	end
    	local theme = self.Theme
    	local player = Players.LocalPlayer
    	local displayName = player and (player.DisplayName or player.Name) or "Arena User"
    	self:OpenPopup("Profile", 226, 96, function(frame)
    		self.PopupAnchor = self.ProfileButton
    		Helpers.Padding(frame, 14, 14, 14, 14)
    		Helpers.Label({
    			Font = theme:Font("Medium"),
    			Text = displayName,
    			TextSize = 12,
    			TextColor3 = theme:Get("Text"),
    			Size = UDim2.new(1, 0, 0, 15),
    			Parent = frame,
    		})
    		Helpers.Label({
    			Font = theme:Font("Regular"),
    			Text = "Arena private access",
    			TextSize = 10,
    			TextColor3 = theme:Get("TextMuted"),
    			Position = UDim2.fromOffset(0, 18),
    			Size = UDim2.new(1, 0, 0, 13),
    			Parent = frame,
    		})
    		local badge = Helpers.Create("Frame", {
    			BackgroundColor3 = theme:Get("SurfaceAlt"),
    			Position = UDim2.fromOffset(0, 38),
    			Size = UDim2.fromOffset(112, 20),
    			Parent = frame,
    		})
    		Helpers.Corner(badge, 10)
    		Helpers.Label({
    			Font = theme:Font("Medium"),
    			Text = "Session verified",
    			TextSize = 9,
    			TextColor3 = theme:Get("Positive"),
    			TextXAlignment = Enum.TextXAlignment.Center,
    			Size = UDim2.fromScale(1, 1),
    			Parent = badge,
    		})
    	end)
    end

    function Window:BindTheme()
    	local theme = self.Theme
    	self.Cleanup:Add(theme:Bind(function(colors)
    		self.Root.BackgroundColor3 = colors.Background
    		self.Stroke.Color = colors.BorderStrong
    		self.BackgroundGradient.Color = Helpers.Sequence(Helpers.Lighten(colors.Background, 0.035), colors.Background)
    		self.TitleLabel.TextColor3 = colors.TextMuted
    		self.SubtitleLabel.TextColor3 = colors.TextDim
    		self.WelcomeLabel.TextColor3 = colors.TextMuted
    		self.HeaderTitle.TextColor3 = colors.Text
    		if self.ThemeLabel then
    			self.ThemeLabel.TextColor3 = colors.Text
    		end
    	end))
    end

    function Window:NextTabId()
    	self.TabCounter = self.TabCounter + 1
    	return self.TabCounter
    end

    function Window:CreateTab(config)
    	local tab = TabsModule.new(self, config)
    	table.insert(self.Tabs, tab)
    	if #self.Tabs == 1 then
    		self:SelectTab(tab)
    	end
    	return tab
    end

    function Window:GetTabs()
    	return self.Tabs
    end

    function Window:CreateDashboard(config)
    	local Dashboard = require("Core.Dashboard")
    	return Dashboard.Build(self, config)
    end

    function Window:CreateSettings(config)
    	local SettingsPage = require("Core.SettingsPage")
    	return SettingsPage.Build(self, config)
    end

    function Window:GetActiveTab()
    	return self.ActiveTab
    end

    function Window:GetGui()
    	return self.Gui
    end

    function Window:SelectTab(tab)
    	if type(tab) == "string" then
    		for _, candidate in ipairs(self.Tabs) do
    			if candidate.Name == tab then
    				tab = candidate
    				break
    			end
    		end
    	end
    	if type(tab) ~= "table" or tab.Window ~= self then
    		return
    	end

    	self.ActiveTab = tab
    	for _, candidate in ipairs(self.Tabs) do
    		candidate:SetSelected(candidate == tab)
    	end

    	self.HeaderTitle.Text = tab.Name
    	if self.WelcomeLabel then
    		self.WelcomeLabel.Text = tab.Description ~= "" and tab.Description or self.Welcome
    	end
    	for _, candidate in ipairs(self.Tabs) do
    		for _, action in ipairs(candidate.Actions) do
    			action:SetVisible(candidate == tab)
    		end
    	end

    	tab.Page.CanvasPosition = Vector2.new(0, 0)
    	self.TabChanged:Fire(tab)
    end

    function Window:SetTitle(title)
    	self.Name = Helpers.ToString(title, self.Name)
    	self.TitleLabel.Text = self.Name
    end

    function Window:SetSubtitle(subtitle)
    	self.Subtitle = Helpers.ToString(subtitle, self.Subtitle)
    	if self.SubtitleLabel then
    		self.SubtitleLabel.Text = self.Subtitle
    	end
    end

    function Window:Notify(config)
    	return self.Arena:Notify(config)
    end

    function Window:SetTheme(name)
    	self.Arena:SetTheme(name)
    	return self
    end

    function Window:SetAccent(colour, second)
    	self.Arena:SetAccent(colour, second)
    	return self
    end

    function Window:FocusSearch()
    	if self.SearchBox then
    		self.SearchBox:CaptureFocus()
    	end
    end

    function Window:SetDraggable(enabled)
    	self.Draggable = Helpers.Boolean(enabled, self.Draggable)
    	if self.DragConnection then
    		if self.Draggable then
    			self.DragConnection.Clamp()
    		else
    			self.DragConnection:Disconnect()
    			self.DragConnection = nil
    		end
    	end
    end

    function Window:UpdateResponsive()
    	local camera = Workspace.CurrentCamera
    	local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
    	local padding = self.Compact and 8 or 28
    	local scale = math.min(1, (viewport.X - padding) / self.BaseSize.X, (viewport.Y - padding) / self.BaseSize.Y)
    	local clamped = math.clamp(scale, 0.3, 1)
    	self.Scale.Scale = clamped
    	self.Stage.Size = UDim2.fromScale(1, 1)
    	self.Root.Position = UDim2.fromScale(0.5, 0.5)
    	self.IsCompact = viewport.X < 900
    	self.Root.Size = UDim2.fromOffset(self.BaseSize.X, self.Minimized and self.TitlebarHeight or self.BaseSize.Y)
    	if self.DragConnection then
    		self.DragConnection:Clamp()
    	end
    end

    function Window:IsCompactViewport()
    	return self.IsCompact == true
    end

    function Window:Open()
    	if self.Opened then
    		return
    	end
    	self.Opened = true
    	self.Root.Visible = true
    	if self.Launcher then
    		self.Launcher.Visible = false
    	end
    	local openHeight = self.Minimized and self.TitlebarHeight or self.BaseSize.Y
    	self.Root.Size = UDim2.fromOffset(self.BaseSize.X * 0.92, openHeight * 0.92)
    	Animations.Tween(self.Root, {
    		Size = UDim2.fromOffset(self.BaseSize.X, openHeight),
    	}, 0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    end

    function Window:Close()
    	if not self.Opened then
    		return
    	end
    	self.Opened = false
    	self:ClosePopup()
    	local closedHeight = self.Minimized and self.TitlebarHeight or self.BaseSize.Y
    	Animations.Tween(self.Root, {
    		Size = UDim2.fromOffset(self.BaseSize.X * 0.9, closedHeight * 0.9),
    	}, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    	if self.Launcher then
    		self.Launcher.Visible = true
    	end
    	task.delay(0.22, function()
    		if not self.Opened and self.Root then
    			self.Root.Visible = false
    		end
    	end)
    	self.Closed:Fire()
    end

    function Window:Toggle()
    	if self.Opened then
    		self:Close()
    	else
    		self:Open()
    	end
    end

    function Window:Minimize()
    	if not self.Minimizable then
    		return
    	end
    	self.Minimized = true
    	self.MinimizedSignal:Fire(true)
    	self:ClosePopup()
    	Animations.Tween(self.Root, {
    		Size = UDim2.fromOffset(self.BaseSize.X, self.TitlebarHeight),
    	}, 0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    end

    function Window:Restore()
    	if not self.Minimized then
    		return
    	end
    	self.Minimized = false
    	self.MinimizedSignal:Fire(false)
    	Animations.Tween(self.Root, {
    		Size = UDim2.fromOffset(self.BaseSize.X, self.BaseSize.Y),
    	}, 0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    end

    function Window:Destroy()
    	if self.Destroyed then
    		return
    	end
    	self.Destroyed = true
    	if self.Arena then
    		for index, candidate in ipairs(self.Arena.Windows) do
    			if candidate == self then
    				table.remove(self.Arena.Windows, index)
    				break
    			end
    		end
    	end
    	self:ClosePopup()
    	if self.DragConnection then
    		self.DragConnection:Disconnect()
    	end
    	for index = #self.Tabs, 1, -1 do
    		self.Tabs[index]:Destroy()
    	end
    	self.Tabs = {}
    	self.Cleanup:Destroy()
    	if self.Gui then
    		self.Gui:Destroy()
    		self.Gui = nil
    	end
    end

    return Window
end
Modules["Services.Animations"] = function()
    local TweenService = game:GetService("TweenService")

    local Animations = {}

    Animations.DefaultDuration = 0.22
    Animations.DefaultStyle = Enum.EasingStyle.Quint
    Animations.DefaultDirection = Enum.EasingDirection.Out

    function Animations.Tween(instance, properties, duration, style, direction)
    	if not instance then
    		return nil
    	end
    	local info = TweenInfo.new(
    		duration or Animations.DefaultDuration,
    		style or Animations.DefaultStyle,
    		direction or Animations.DefaultDirection,
    		0,
    		false,
    		0
    	)
    	local tween = TweenService:Create(instance, info, properties)
    	tween:Play()
    	return tween
    end

    function Animations.Cancel(tween)
    	if tween then
    		pcall(function()
    			tween:Cancel()
    		end)
    	end
    end

    function Animations.Fade(instance, target, duration)
    	if not instance then
    		return nil
    	end
    	local properties = {}
    	if instance:IsA("GuiObject") then
    		properties.BackgroundTransparency = target
    	end
    	if instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox") then
    		properties.TextTransparency = target
    	end
    	if instance:IsA("ImageLabel") or instance:IsA("ImageButton") then
    		properties.ImageTransparency = target
    	end
    	if instance:IsA("UIStroke") then
    		properties.Transparency = target
    	end
    	return Animations.Tween(instance, properties, duration)
    end

    function Animations.Ripple(parent, x, y, color)
    	if not parent then
    		return
    	end
    	local size = math.max(parent.AbsoluteSize.X, parent.AbsoluteSize.Y) * 1.8
    	local ripple = Instance.new("Frame")
    	ripple.Name = "Ripple"
    	ripple.AnchorPoint = Vector2.new(0.5, 0.5)
    	ripple.BackgroundColor3 = color or Color3.fromRGB(255, 255, 255)
    	ripple.BackgroundTransparency = 0.78
    	ripple.BorderSizePixel = 0
    	ripple.Position = UDim2.fromOffset(x, y)
    	ripple.Size = UDim2.fromOffset(0, 0)
    	ripple.ZIndex = (parent.ZIndex or 1) + 2
    	ripple.Parent = parent
    	Instance.new("UICorner", ripple).CornerRadius = UDim.new(1, 0)

    	Animations.Tween(ripple, {
    		Size = UDim2.fromOffset(size, size),
    		BackgroundTransparency = 1,
    	}, 0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    	task.delay(0.5, function()
    		if ripple and ripple.Parent then
    			ripple:Destroy()
    		end
    	end)
    end

    function Animations.Pulse(instance)
    	if not instance then
    		return
    	end
    	Animations.Tween(instance, {
    		BackgroundTransparency = 0.35,
    	}, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    	task.delay(0.12, function()
    		Animations.Tween(instance, {
    			BackgroundTransparency = 1,
    		}, 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    	end)
    end

    function Animations.Hover(gui, callbacks)
    	if not gui or not callbacks then
    		return
    	end
    	local enter = gui.MouseEnter:Connect(function()
    		callbacks.OnEnter()
    	end)
    	local leave = gui.MouseLeave:Connect(function()
    		callbacks.OnLeave()
    	end)
    	return {
    		Disconnect = function()
    			enter:Disconnect()
    			leave:Disconnect()
    		end,
    	}
    end

    function Animations.SlideIn(gui, offsetX, offsetY, duration)
    	if not gui then
    		return
    	end
    	local target = gui.Position
    	gui.Position = UDim2.new(
    		target.X.Scale,
    		target.X.Offset + (offsetX or 0),
    		target.Y.Scale,
    		target.Y.Offset + (offsetY or 24)
    	)
    	gui.Visible = true
    	Animations.Tween(gui, {
    		Position = target,
    	}, duration or 0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    end

    function Animations.Count(label, from, to, duration, format)
    	if not label then
    		return
    	end
    	local start = os.clock()
    	local render = format or function(value)
    		return tostring(math.floor(value + 0.5))
    	end
    	task.spawn(function()
    		while true do
    			local alpha = math.clamp((os.clock() - start) / (duration or 0.8), 0, 1)
    			local eased = 1 - (1 - alpha) ^ 3
    			label.Text = render(from + (to - from) * eased)
    			if alpha >= 1 then
    				break
    			end
    			task.wait()
    		end
    	end)
    end

    function Animations.GradientOffset(gradient, from, to, duration)
    	if not gradient then
    		return
    	end
    	gradient.Offset = Vector2.new(from, 0)
    	Animations.Tween(gradient, {
    		Offset = Vector2.new(to, 0),
    	}, duration or 4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
    end

    return Animations
end
Modules["Services.Notifications"] = function()
    local Helpers = require("Utilities.Helpers")
    local Cleanup = require("Utilities.Cleanup")
    local Animations = require("Services.Animations")
    local Icons = require("Utilities.Icons")

    local Notifications = {}
    Notifications.__index = Notifications

    Notifications.MaxVisible = 4
    Notifications.DefaultDuration = 5

    local POSITIONS = {
    	TopRight = {
    		AnchorPoint = Vector2.new(1, 0),
    		Position = UDim2.new(1, -20, 0, 20),
    		VerticalAlignment = Enum.VerticalAlignment.Top,
    		HorizontalAlignment = Enum.HorizontalAlignment.Right,
    	},
    	TopLeft = {
    		AnchorPoint = Vector2.new(0, 0),
    		Position = UDim2.new(0, 20, 0, 20),
    		VerticalAlignment = Enum.VerticalAlignment.Top,
    		HorizontalAlignment = Enum.HorizontalAlignment.Left,
    	},
    	BottomRight = {
    		AnchorPoint = Vector2.new(1, 1),
    		Position = UDim2.new(1, -20, 1, -20),
    		VerticalAlignment = Enum.VerticalAlignment.Bottom,
    		HorizontalAlignment = Enum.HorizontalAlignment.Right,
    	},
    	BottomLeft = {
    		AnchorPoint = Vector2.new(0, 1),
    		Position = UDim2.new(0, 20, 1, -20),
    		VerticalAlignment = Enum.VerticalAlignment.Bottom,
    		HorizontalAlignment = Enum.HorizontalAlignment.Left,
    	},
    }

    local KIND_ICONS = {
    	info = "sparkle",
    	success = "check",
    	warning = "bell",
    	error = "close",
    	message = "mail",
    }

    function Notifications.new(arena)
    	local self = setmetatable({
    		Arena = arena,
    		Position = "TopRight",
    		DefaultDuration = Notifications.DefaultDuration,
    		History = {},
    		Toasts = {},
    		Cleanup = Cleanup.new(),
    	}, Notifications)

    	self.Gui = Helpers.Create("ScreenGui", {
    		Name = "ArenaGuiNotifications",
    		IgnoreGuiInset = true,
    		ResetOnSpawn = false,
    		DisplayOrder = 220,
    		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    		Parent = Helpers.GetPlayerGui(),
    	})

    	self.Container = Helpers.Create("Frame", {
    		Name = "Stack",
    		AnchorPoint = Vector2.new(1, 0),
    		BackgroundTransparency = 1,
    		Position = UDim2.new(1, -20, 0, 20),
    		Size = UDim2.fromOffset(324, 0),
    		AutomaticSize = Enum.AutomaticSize.Y,
    		Parent = self.Gui,
    	})
    	Helpers.List(self.Container, 9, false, Enum.HorizontalAlignment.Right)

    	self.Cleanup:Add(self.Gui)
    	self:SetPosition(self.Position)
    	return self
    end

    function Notifications:GetPosition()
    	return self.Position
    end

    function Notifications:SetDefaultDuration(value)
    	self.DefaultDuration = Helpers.Number(value, self.DefaultDuration or Notifications.DefaultDuration, 0, 60)
    	return self.DefaultDuration
    end

    function Notifications:GetDefaultDuration()
    	return self.DefaultDuration or Notifications.DefaultDuration
    end

    function Notifications:SetPosition(name)
    	local position = POSITIONS[name] or POSITIONS.TopRight
    	self.Position = POSITIONS[name] and name or "TopRight"
    	self.Container.AnchorPoint = position.AnchorPoint
    	self.Container.Position = position.Position
    	local layout = self.Container:FindFirstChildOfClass("UIListLayout")
    	if layout then
    		layout.VerticalAlignment = position.VerticalAlignment
    		layout.HorizontalAlignment = position.HorizontalAlignment
    	end
    end

    function Notifications:Notify(config)
    	config = type(config) == "table" and config or {}
    	local title = Helpers.ToString(config.Title, "Notification")
    	local description = Helpers.ToString(config.Description, "")
    	local kind = Helpers.ToString(config.Kind, "info")
    	if not KIND_ICONS[kind] then
    		kind = "info"
    	end
    	local duration = Helpers.Number(config.Duration, self.DefaultDuration or Notifications.DefaultDuration, 0, 60)
    	local theme = self.Arena.Theme
    	local height = description ~= "" and 74 or 54

    	while #self.Toasts >= Notifications.MaxVisible do
    		local oldest = table.remove(self.Toasts, 1)
    		if oldest then
    			oldest.remove()
    		end
    	end

    	local card = Helpers.Create("CanvasGroup", {
    		Name = "Toast",
    		BackgroundColor3 = theme:Get("Surface"),
    		Size = UDim2.fromOffset(324, height),
    		Parent = self.Container,
    	})
    	Helpers.Corner(card, 13)
    	local stroke = Helpers.Stroke(card, theme:Get("BorderStrong"), 1, 0.25)
    	local cardScale = Helpers.Scale(card)
    	cardScale.Scale = 0.96

    	local iconWrap = Helpers.Create("Frame", {
    		Name = "Icon",
    		BackgroundColor3 = theme:Get("Accent"),
    		BackgroundTransparency = 0.86,
    		Position = UDim2.fromOffset(12, 12),
    		Size = UDim2.fromOffset(28, 28),
    		Parent = card,
    	})
    	Helpers.Corner(iconWrap, 9)
    	local icon = Icons.Create(KIND_ICONS[kind], 14, theme:Get("Accent"), 1.6)
    	icon.Position = UDim2.fromScale(0.5, 0.5)
    	icon.AnchorPoint = Vector2.new(0.5, 0.5)
    	icon.Parent = iconWrap

    	local titleLabel = Helpers.Label({
    		Font = theme:Font("Medium"),
    		Text = title,
    		TextSize = 12,
    		TextColor3 = theme:Get("Text"),
    		Position = UDim2.fromOffset(50, 12),
    		Size = UDim2.new(1, -78, 0, 15),
    		Parent = card,
    	})

    	local descriptionLabel
    	if description ~= "" then
    		descriptionLabel = Helpers.Create("TextLabel", {
    			BackgroundTransparency = 1,
    			Font = theme:Font("Regular"),
    			Text = description,
    			TextSize = 11,
    			TextWrapped = true,
    			TextXAlignment = Enum.TextXAlignment.Left,
    			TextYAlignment = Enum.TextYAlignment.Top,
    			TextColor3 = theme:Get("TextMuted"),
    			Position = UDim2.fromOffset(50, 30),
    			Size = UDim2.new(1, -72, 0, 32),
    			Parent = card,
    		})
    	end

    	local closeButton = Helpers.Create("TextButton", {
    		Name = "Close",
    		BackgroundTransparency = 1,
    		Text = "",
    		Position = UDim2.new(1, -30, 0, 10),
    		Size = UDim2.fromOffset(20, 20),
    		Parent = card,
    	})
    	local closeIcon = Icons.Create("close", 10, theme:Get("TextDim"), 1.3)
    	closeIcon.Position = UDim2.fromScale(0.5, 0.5)
    	closeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    	closeIcon.Parent = closeButton

    	local progress = Helpers.Create("Frame", {
    		Name = "Progress",
    		AnchorPoint = Vector2.new(0, 1),
    		BackgroundColor3 = theme:Get("Accent"),
    		BorderSizePixel = 0,
    		Position = UDim2.new(0, 0, 1, 0),
    		Size = UDim2.new(1, 0, 0, 2),
    		Parent = card,
    	})
    	Helpers.Corner(progress, 2)
    	local progressGradient = Helpers.Gradient(progress, theme:GetSequence(), 90)

    	local dismissed = false
    	local dismissToken = 0
    	local progressTween
    	local painter

    	local function accentFor(colors)
    		if kind == "success" then
    			return colors.Positive
    		elseif kind == "warning" then
    			return colors.Warning
    		elseif kind == "error" then
    			return colors.Danger
    		end
    		return colors.Accent
    	end

    	local function remove()
    		if dismissed then
    			return
    		end
    		dismissed = true
    		dismissToken = dismissToken + 1
    		if progressTween then
    			progressTween:Cancel()
    		end
    		if painter then
    			painter:Disconnect()
    		end
    		for index, entry in ipairs(self.Toasts) do
    			if entry.Frame == card then
    				table.remove(self.Toasts, index)
    				break
    			end
    		end
    		Animations.Tween(card, {
    			GroupTransparency = 1,
    		}, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    		Animations.Tween(cardScale, {
    			Scale = 0.94,
    		}, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    		task.delay(0.22, function()
    			if card then
    				card:Destroy()
    			end
    		end)
    	end

    	painter = theme:Bind(function(colors)
    		local accent = accentFor(colors)
    		card.BackgroundColor3 = colors.Surface
    		stroke.Color = colors.BorderStrong
    		titleLabel.TextColor3 = colors.Text
    		if descriptionLabel then
    			descriptionLabel.TextColor3 = colors.TextMuted
    		end
    		iconWrap.BackgroundColor3 = accent
    		iconWrap.BackgroundTransparency = 0.86
    		Icons.SetColor(icon, accent)
    		Icons.SetColor(closeIcon, colors.TextDim)
    		progress.BackgroundColor3 = accent
    		progressGradient.Color = theme:GetSequence()
    	end)

    	local function schedule(seconds)
    		dismissToken = dismissToken + 1
    		local token = dismissToken
    		task.delay(seconds, function()
    			if token == dismissToken and not dismissed then
    				remove()
    			end
    		end)
    	end

    	if duration > 0 then
    		progressTween = Animations.Tween(progress, {
    			Size = UDim2.new(0, 0, 0, 2),
    		}, duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
    		schedule(duration)
    	end

    	card.MouseEnter:Connect(function()
    		dismissToken = dismissToken + 1
    		if progressTween then
    			progressTween:Pause()
    		end
    	end)

    	card.MouseLeave:Connect(function()
    		if duration <= 0 or dismissed then
    			return
    		end
    		if progressTween then
    			progressTween:Play()
    		end
    		schedule(1.4)
    	end)

    	closeButton.MouseButton1Click:Connect(remove)
    	closeButton.MouseEnter:Connect(function()
    		Icons.SetColor(closeIcon, theme:Get("Text"))
    	end)
    	closeButton.MouseLeave:Connect(function()
    		Icons.SetColor(closeIcon, theme:Get("TextDim"))
    	end)

    	card.GroupTransparency = 1
    	Animations.Tween(card, {
    		GroupTransparency = 0,
    	}, 0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    	Animations.Tween(cardScale, {
    		Scale = 1,
    	}, 0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    	table.insert(self.Toasts, {
    		Frame = card,
    		remove = remove,
    	})

    	table.insert(self.History, 1, {
    		Title = title,
    		Description = description,
    		Kind = kind,
    		Time = os.time(),
    	})
    	while #self.History > 30 do
    		table.remove(self.History)
    	end

    	return {
    		Dismiss = remove,
    		Frame = card,
    	}
    end

    function Notifications:GetHistory()
    	return self.History
    end

    function Notifications:Clear()
    	local entries = self.Toasts
    	self.Toasts = {}
    	for _, entry in ipairs(entries) do
    		if entry.remove then
    			entry.remove()
    		end
    	end
    end

    function Notifications:Destroy()
    	self:Clear()
    	if self.Cleanup then
    		self.Cleanup:Destroy()
    	end
    	if self.Gui then
    		self.Gui:Destroy()
    		self.Gui = nil
    	end
    end

    return Notifications
end
Modules["Services.Search"] = function()
    local Helpers = require("Utilities.Helpers")
    local Events = require("Utilities.Events")

    local Search = {}
    Search.__index = Search

    function Search.new(arena)
    	return setmetatable({
    		Arena = arena,
    		Window = nil,
    		Query = "",
    		Changed = Events.new(),
    	}, Search)
    end

    function Search:SetQuery(text)
    	self.Query = Helpers.Trim(text)
    	local windows = {}
    	if self.Arena and self.Arena.Windows then
    		windows = self.Arena.Windows
    	elseif self.Window then
    		windows = { self.Window }
    	end
    	for _, window in ipairs(windows) do
    		for _, tab in ipairs(window:GetTabs()) do
    			tab:Filter(self.Query)
    		end
    	end
    	self.Changed:Fire(self.Query)
    end

    function Search:GetQuery()
    	return self.Query
    end

    function Search:Clear()
    	self:SetQuery("")
    end

    function Search:Focus()
    	if self.Window then
    		self.Window:FocusSearch()
    	end
    end

    function Search:Apply()
    	self:SetQuery(self.Query)
    end

    function Search:Destroy()
    	self.Changed:DisconnectAll()
    	self.Query = ""
    end

    return Search
end
Modules["Services.Tooltips"] = function()
    local TextService = game:GetService("TextService")
    local Workspace = game:GetService("Workspace")

    local Helpers = require("Utilities.Helpers")
    local Cleanup = require("Utilities.Cleanup")
    local Animations = require("Services.Animations")

    local Tooltips = {}
    Tooltips.__index = Tooltips

    local MAX_WIDTH = 260

    function Tooltips.new(arena)
    	local self = setmetatable({
    		Arena = arena,
    		Cleanup = Cleanup.new(),
    		Bindings = {},
    	}, Tooltips)

    	local playerGui = Helpers.GetPlayerGui()
    	self.Gui = Helpers.Create("ScreenGui", {
    		Name = "ArenaGuiTooltips",
    		IgnoreGuiInset = true,
    		ResetOnSpawn = false,
    		DisplayOrder = 250,
    		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    		Parent = playerGui,
    	})

    	self.Frame = Helpers.Create("Frame", {
    		Name = "Tooltip",
    		AnchorPoint = Vector2.new(0, 1),
    		BackgroundColor3 = arena.Theme:Get("SurfaceAlt"),
    		Size = UDim2.fromOffset(0, 24),
    		Visible = false,
    		ZIndex = 4,
    		Parent = self.Gui,
    	})
    	Helpers.Corner(self.Frame, 7)
    	local stroke = Helpers.Stroke(self.Frame, arena.Theme:Get("BorderStrong"), 1, 0.15)

    	self.Label = Helpers.Label({
    		Font = arena.Theme:Font("Medium"),
    		Text = "",
    		TextSize = 11,
    		TextColor3 = arena.Theme:Get("Text"),
    		TextXAlignment = Enum.TextXAlignment.Center,
    		Size = UDim2.new(1, 0, 1, 0),
    		Parent = self.Frame,
    	})
    	Helpers.Padding(self.Frame, 0, 9, 0, 9)

    	self.Cleanup:Add(arena.Theme:Bind(function(colors)
    		self.Frame.BackgroundColor3 = colors.SurfaceAlt
    		self.Label.TextColor3 = colors.Text
    		if stroke then
    			stroke.Color = colors.BorderStrong
    		end
    	end))

    	self.Cleanup:Add(self.Frame)
    	return self
    end

    function Tooltips:Show(text, position)
    	if not text or text == "" then
    		return
    	end
    	self.Label.Text = text
    	local textSize = TextService:GetTextSize(text, 11, self.Arena.Theme:Font("Medium"), Vector2.new(MAX_WIDTH, 40))
    	self.Frame.Size = UDim2.fromOffset(math.ceil(textSize.X) + 18, 24)

    	local viewport = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    	local x = math.clamp(position.X, 6, math.max(6, viewport.X - self.Frame.AbsoluteSize.X - 6))
    	local y = math.clamp(position.Y, self.Frame.AbsoluteSize.Y + 6, viewport.Y - 6)
    	self.Frame.Position = UDim2.fromOffset(x, y)
    	self.Frame.Visible = true
    	self.Frame.BackgroundTransparency = 1
    	self.Label.TextTransparency = 1
    	Animations.Tween(self.Frame, {
    		BackgroundTransparency = 0,
    	}, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    	Animations.Tween(self.Label, {
    		TextTransparency = 0,
    	}, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    end

    function Tooltips:Hide()
    	if not self.Frame then
    		return
    	end
    	Animations.Tween(self.Frame, {
    		BackgroundTransparency = 1,
    	}, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    	Animations.Tween(self.Label, {
    		TextTransparency = 1,
    	}, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    	task.delay(0.14, function()
    		if self.Frame then
    			self.Frame.Visible = false
    		end
    	end)
    end

    function Tooltips:Attach(object, text)
    	if not object or not text or text == "" then
    		return {
    			Disconnect = function() end,
    		}
    	end

    	local active = true
    	local showToken = 0
    	local connectionEnter = object.MouseEnter:Connect(function()
    		showToken = showToken + 1
    		local token = showToken
    		local position = object.AbsolutePosition
    		task.delay(0.32, function()
    			if not active or token ~= showToken then
    				return
    			end
    			if not object.Parent then
    				return
    			end
    			self:Show(text, Vector2.new(position.X + object.AbsoluteSize.X / 2, position.Y - 6))
    		end)
    	end)
    	local connectionLeave = object.MouseLeave:Connect(function()
    		showToken = showToken + 1
    		self:Hide()
    	end)

    	local binding = {
    		Disconnect = function()
    			active = false
    			connectionEnter:Disconnect()
    			connectionLeave:Disconnect()
    			self:Hide()
    		end,
    	}
    	table.insert(self.Bindings, binding)
    	return binding
    end

    function Tooltips:Destroy()
    	for _, binding in ipairs(self.Bindings) do
    		binding:Disconnect()
    	end
    	self.Bindings = {}
    	if self.Cleanup then
    		self.Cleanup:Destroy()
    	end
    	if self.Gui then
    		self.Gui:Destroy()
    		self.Gui = nil
    	end
    end

    return Tooltips
end
Modules["Utilities.Cleanup"] = function()
    local Cleanup = {}
    Cleanup.__index = Cleanup

    function Cleanup.new()
    	return setmetatable({
    		items = {},
    		destroyed = false,
    	}, Cleanup)
    end

    function Cleanup:Add(item)
    	if item == nil then
    		return item
    	end
    	if self.destroyed then
    		if type(item) == "function" then
    			pcall(item)
    		elseif type(item) == "table" and type(item.Disconnect) == "function" then
    			pcall(function()
    				item:Disconnect()
    			end)
    		elseif typeof(item) == "Instance" then
    			item:Destroy()
    		end
    		return item
    	end
    	table.insert(self.items, item)
    	return item
    end

    function Cleanup:AddFunction(callback)
    	if type(callback) == "function" then
    		table.insert(self.items, callback)
    	end
    	return callback
    end

    function Cleanup:Destroy()
    	if self.destroyed then
    		return
    	end
    	self.destroyed = true
    	for index = #self.items, 1, -1 do
    		local item = self.items[index]
    		self.items[index] = nil
    		local itemType = type(item)
    		if itemType == "function" then
    			pcall(item)
    		elseif itemType == "table" and type(item.Disconnect) == "function" then
    			pcall(function()
    				item:Disconnect()
    			end)
    		elseif itemType == "table" and type(item.Destroy) == "function" then
    			pcall(function()
    				item:Destroy()
    			end)
    		elseif typeof(item) == "Instance" then
    			pcall(function()
    				item:Destroy()
    			end)
    		end
    	end
    	self.items = {}
    end

    return Cleanup
end
Modules["Utilities.Dragging"] = function()
    local UserInputService = game:GetService("UserInputService")
    local Workspace = game:GetService("Workspace")

    local Dragging = {}

    local function getViewport()
    	local camera = Workspace.CurrentCamera
    	if camera then
    		return camera.ViewportSize
    	end
    	return Vector2.new(1280, 720)
    end

    local function clampToViewport(gui, padding, scale)
    	local viewport = getViewport()
    	local position = gui.AbsolutePosition
    	local size = gui.AbsoluteSize
    	local maxX = math.max(padding, viewport.X - size.X - padding)
    	local maxY = math.max(padding, viewport.Y - size.Y - padding)
    	local targetX = math.clamp(position.X, padding, maxX)
    	local targetY = math.clamp(position.Y, padding, maxY)
    	if targetX == position.X and targetY == position.Y then
    		return
    	end
    	local deltaX = (targetX - position.X) / (scale or 1)
    	local deltaY = (targetY - position.Y) / (scale or 1)
    	gui.Position = UDim2.new(
    		gui.Position.X.Scale,
    		gui.Position.X.Offset + deltaX,
    		gui.Position.Y.Scale,
    		gui.Position.Y.Offset + deltaY
    	)
    end

    function Dragging.Bind(gui, dragArea, options)
    	options = options or {}
    	local padding = options.Padding or 8
    	local dragging = false
    	local dragStart
    	local startPosition
    	local connections = {}

    	local function currentScale()
    		if type(options.Scale) == "function" then
    			return options.Scale() or 1
    		end
    		return options.Scale or 1
    	end

    	local function stop()
    		if not dragging then
    			return
    		end
    		dragging = false
    		if options.OnEnd then
    			options.OnEnd(gui.Position)
    		end
    	end

    	table.insert(connections, dragArea.InputBegan:Connect(function(input)
    		if options.Enabled ~= false then
    			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
    				dragging = true
    				dragStart = input.Position
    				startPosition = gui.Position
    				if options.OnStart then
    					options.OnStart()
    				end
    			end
    		end
    	end))

    	table.insert(connections, UserInputService.InputChanged:Connect(function(input)
    		if not dragging then
    			return
    		end
    		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
    			return
    		end
    		local delta = input.Position - dragStart
    		local scale = currentScale()
    		gui.Position = UDim2.new(
    			startPosition.X.Scale,
    			startPosition.X.Offset + delta.X / scale,
    			startPosition.Y.Scale,
    			startPosition.Y.Offset + delta.Y / scale
    		)
    		clampToViewport(gui, padding, scale)
    	end))

    	table.insert(connections, UserInputService.InputEnded:Connect(function(input)
    		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
    			stop()
    		end
    	end))

    	return {
    		Disconnect = function()
    			for _, connection in ipairs(connections) do
    				connection:Disconnect()
    			end
    			connections = {}
    		end,
    		Clamp = function()
    			clampToViewport(gui, padding, currentScale())
    		end,
    	}
    end

    Dragging.Clamp = clampToViewport

    return Dragging
end
Modules["Utilities.Events"] = function()
    local Events = {}

    local Signal = {}
    Signal.__index = Signal

    local function newSignal()
    	return setmetatable({
    		handlers = {},
    		counter = 0,
    	}, Signal)
    end

    function Signal:Connect(callback)
    	if type(callback) ~= "function" then
    		return {
    			Disconnect = function() end,
    		}
    	end
    	self.counter = self.counter + 1
    	local id = self.counter
    	self.handlers[id] = callback
    	local connection = {}
    	function connection:Disconnect()
    		self.Connected = false
    		self.handlers[id] = nil
    	end
    	connection.Connected = true
    	connection.handlers = self.handlers
    	return connection
    end

    function Signal:Once(callback)
    	local connection
    	connection = self:Connect(function(...)
    		connection:Disconnect()
    		callback(...)
    	end)
    	return connection
    end

    function Signal:Fire(...)
    	local snapshot = {}
    	for id, callback in pairs(self.handlers) do
    		snapshot[id] = callback
    	end
    	for _, callback in pairs(snapshot) do
    		local ok, err = pcall(callback, ...)
    		if not ok then
    			warn("[Arena Gui] signal handler error: " .. tostring(err))
    		end
    	end
    end

    function Signal:DisconnectAll()
    	self.handlers = {}
    end

    function Signal:Destroy()
    	self:DisconnectAll()
    end

    function Events.new()
    	return newSignal()
    end

    Events.Signal = Signal

    return Events
end
Modules["Utilities.Helpers"] = function()
    local Helpers = {}

    function Helpers.Create(className, properties, children)
    	local instance = Instance.new(className)
    	if properties then
    		local parent = properties.Parent
    		for key, value in pairs(properties) do
    			if key ~= "Parent" and value ~= nil then
    				instance[key] = value
    			end
    		end
    		if parent then
    			instance.Parent = parent
    		end
    	end
    	if children then
    		for _, child in ipairs(children) do
    			child.Parent = instance
    		end
    	end
    	return instance
    end

    function Helpers.Corner(parent, radius)
    	return Helpers.Create("UICorner", {
    		CornerRadius = UDim.new(0, radius or 10),
    		Parent = parent,
    	})
    end

    function Helpers.Circle(parent)
    	return Helpers.Create("UICorner", {
    		CornerRadius = UDim.new(1, 0),
    		Parent = parent,
    	})
    end

    function Helpers.Stroke(parent, color, thickness, transparency)
    	return Helpers.Create("UIStroke", {
    		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    		Color = color or Color3.fromRGB(255, 255, 255),
    		Thickness = thickness or 1,
    		Transparency = transparency or 0,
    		Parent = parent,
    	})
    end

    function Helpers.Gradient(parent, colorSequence, rotation, transparencySequence)
    	return Helpers.Create("UIGradient", {
    		Color = colorSequence,
    		Rotation = rotation or 0,
    		Transparency = transparencySequence,
    		Parent = parent,
    	})
    end

    function Helpers.Padding(parent, top, right, bottom, left)
    	return Helpers.Create("UIPadding", {
    		PaddingTop = UDim.new(0, top or 0),
    		PaddingRight = UDim.new(0, right or top or 0),
    		PaddingBottom = UDim.new(0, bottom or top or 0),
    		PaddingLeft = UDim.new(0, left or right or top or 0),
    		Parent = parent,
    	})
    end

    function Helpers.List(parent, padding, horizontal, alignment)
    	return Helpers.Create("UIListLayout", {
    		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
    		HorizontalAlignment = alignment or Enum.HorizontalAlignment.Left,
    		VerticalAlignment = Enum.VerticalAlignment.Top,
    		SortOrder = Enum.SortOrder.LayoutOrder,
    		Padding = UDim.new(0, padding or 0),
    		Parent = parent,
    	})
    end

    function Helpers.Scale(parent)
    	return Helpers.Create("UIScale", {
    		Scale = 1,
    		Parent = parent,
    	})
    end

    function Helpers.Text(properties, parent)
    	if parent then
    		properties.Parent = parent
    	end
    	if properties.BackgroundTransparency == nil then
    		properties.BackgroundTransparency = 1
    	end
    	if properties.Font == nil then
    		properties.Font = Enum.Font.Gotham
    	end
    	if properties.TextSize == nil then
    		properties.TextSize = 12
    	end
    	return Helpers.Create("TextLabel", properties)
    end

    function Helpers.Label(properties, parent)
    	if properties.BackgroundTransparency == nil then
    		properties.BackgroundTransparency = 1
    	end
    	if properties.Font == nil then
    		properties.Font = Enum.Font.Gotham
    	end
    	if properties.TextXAlignment == nil then
    		properties.TextXAlignment = Enum.TextXAlignment.Left
    	end
    	if properties.TextSize == nil then
    		properties.TextSize = 12
    	end
    	return Helpers.Create("TextLabel", properties, parent and { parent } or nil)
    end

    function Helpers.Hex(value)

    	local hex = tostring(value or "#ffffff"):gsub("#", "")
    	if #hex == 3 then
    		hex = hex:sub(1, 1):rep(2) .. hex:sub(2, 2):rep(2) .. hex:sub(3, 3):rep(2)
    	end
    	if #hex ~= 6 then
    		return Color3.fromRGB(255, 255, 255)
    	end
    	local r = tonumber(hex:sub(1, 2), 16) or 255
    	local g = tonumber(hex:sub(3, 4), 16) or 255
    	local b = tonumber(hex:sub(5, 6), 16) or 255
    	return Color3.fromRGB(r, g, b)
    end

    function Helpers.ToHex(color)
    	local r = math.floor(color.R * 255 + 0.5)
    	local g = math.floor(color.G * 255 + 0.5)
    	local b = math.floor(color.B * 255 + 0.5)
    	return string.format("#%02x%02x%02x", r, g, b)
    end

    function Helpers.WithAlpha(color, alpha)
    	return Color3.new(color.R * alpha, color.G * alpha, color.B * alpha)
    end

    function Helpers.LerpColor(a, b, t)
    	return a:Lerp(b, math.clamp(t, 0, 1))
    end

    function Helpers.Sequence(a, b)
    	return ColorSequence.new({
    		ColorSequenceKeypoint.new(0, a),
    		ColorSequenceKeypoint.new(1, b),
    	})
    end

    function Helpers.TransparencySequence(a, b)
    	return NumberSequence.new({
    		NumberSequenceKeypoint.new(0, a or 0),
    		NumberSequenceKeypoint.new(1, b or 0),
    	})
    end

    function Helpers.Clamp(value, minimum, maximum)
    	return math.clamp(value, minimum, maximum)
    end

    function Helpers.Round(value, decimals)
    	local factor = 10 ^ (decimals or 0)
    	return math.floor(value * factor + 0.5) / factor
    end

    function Helpers.FormatNumber(value, decimals)
    	decimals = math.max(0, math.floor(decimals or 0))
    	local rounded = Helpers.Round(value, decimals)
    	local negative = rounded < 0
    	local absolute = math.abs(rounded)
    	local whole = math.floor(absolute)
    	local fraction = math.floor((absolute - whole) * (10 ^ decimals) + 0.5)
    	if fraction >= 10 ^ decimals then
    		whole = whole + 1
    		fraction = 0
    	end
    	local text = Helpers.CommaNumber(whole)
    	if decimals > 0 then
    		text = text .. "." .. string.format("%0" .. decimals .. "d", fraction)
    	end
    	return (negative and "-" or "") .. text
    end

    function Helpers.FormatMoney(value, decimals)
    	return "$" .. Helpers.FormatNumber(value, decimals == nil and 2 or decimals)
    end

    function Helpers.CommaNumber(value)
    	local text = tostring(math.floor(value + 0.5))
    	local reversed = text:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
    	return reversed
    end

    function Helpers.SafeCall(callback, ...)
    	if type(callback) ~= "function" then
    		return
    	end
    	local ok, err = pcall(callback, ...)
    	if not ok then
    		warn("[Arena Gui] callback error: " .. tostring(err))
    	end
    end

    function Helpers.Number(value, default, minimum, maximum)
    	local number = tonumber(value)
    	if number == nil then
    		number = default
    	end
    	if minimum ~= nil then
    		number = math.max(minimum, number)
    	end
    	if maximum ~= nil then
    		number = math.min(maximum, number)
    	end
    	return number
    end

    function Helpers.Boolean(value, default)
    	if value == nil then
    		return default
    	end
    	return value and true or false
    end

    function Helpers.ToString(value, default)
    	if type(value) == "string" then
    		return value
    	end
    	if type(value) == "number" then
    		return tostring(value)
    	end
    	return default or ""
    end

    function Helpers.Table(value, default)
    	if type(value) ~= "table" then
    		return default or {}
    	end
    	return value
    end

    function Helpers.Within(gui, position)
    	if not gui or not position then
    		return false
    	end
    	local absolute = gui.AbsolutePosition
    	local size = gui.AbsoluteSize
    	return position.X >= absolute.X
    		and position.X <= absolute.X + size.X
    		and position.Y >= absolute.Y
    		and position.Y <= absolute.Y + size.Y
    end

    function Helpers.Callback(value)
    	if type(value) == "function" then
    		return value
    	end
    	return nil
    end

    function Helpers.Options(value)
    	local options = {}
    	for _, option in ipairs(Helpers.Table(value)) do
    		local text = Helpers.ToString(option, nil)
    		if text ~= "" then
    			table.insert(options, text)
    		end
    	end
    	return options
    end

    function Helpers.Lower(value)
    	return string.lower(Helpers.ToString(value, ""))
    end

    function Helpers.Matches(text, query)
    	if query == nil or query == "" then
    		return true
    	end
    	return string.find(Helpers.Lower(text), Helpers.Lower(query), 1, true) ~= nil
    end

    function Helpers.Trim(text)
    	return (Helpers.ToString(text, ""):gsub("^%s+", ""):gsub("%s+$", ""))
    end

    function Helpers.Debounce(callback, delay)
    	local scheduled = 0
    	return function(...)
    		local args = table.pack(...)
    		scheduled = scheduled + 1
    		local current = scheduled
    		task.delay(delay or 0.1, function()
    			if current == scheduled then
    				callback(table.unpack(args, 1, args.n))
    			end
    		end)
    	end
    end

    function Helpers.AbsoluteToLocal(parent, object)
    	local parentPosition = parent.AbsolutePosition
    	local objectPosition = object.AbsolutePosition
    	return objectPosition.X - parentPosition.X, objectPosition.Y - parentPosition.Y
    end

    function Helpers.GetPlayerGui()
    	local players = game:GetService("Players")
    	local localPlayer = players.LocalPlayer
    	if localPlayer then
    		local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
    		if playerGui then
    			return playerGui
    		end
    		local ok, result = pcall(function()
    			return localPlayer:WaitForChild("PlayerGui", 5)
    		end)
    		if ok then
    			return result
    		end
    	end
    	return nil
    end

    function Helpers.Lighten(color, amount)
    	local hue, saturation, value = color:ToHSV()
    	return Color3.fromHSV(hue, math.clamp(saturation * (1 - amount * 0.35), 0, 1), math.clamp(value + amount, 0, 1))
    end

    function Helpers.Darken(color, amount)
    	local hue, saturation, value = color:ToHSV()
    	return Color3.fromHSV(hue, saturation, math.clamp(value - amount, 0, 1))
    end

    function Helpers.ShiftHue(color, amount)
    	local hue, saturation, value = color:ToHSV()
    	return Color3.fromHSV((hue + amount) % 1, saturation, value)
    end

    function Helpers.Destroy(instance)
    	if instance and typeof(instance) == "Instance" then
    		instance:Destroy()
    	end
    end

    return Helpers
end
Modules["Utilities.Icons"] = function()
    local Helpers = require("Utilities.Helpers")

    local Icons = {}

    local function line(fromX, fromY, toX, toY, thickness)
    	return {
    		kind = "line",
    		from = { fromX, fromY },
    		to = { toX, toY },
    		thickness = thickness,
    	}
    end

    local function ring(x, y, width, height, radius)
    	return {
    		kind = "ring",
    		x = x,
    		y = y,
    		w = width,
    		h = height,
    		radius = radius,
    	}
    end

    local function fill(x, y, width, height, radius, rotation)
    	return {
    		kind = "fill",
    		x = x,
    		y = y,
    		w = width,
    		h = height,
    		radius = radius,
    		rotation = rotation,
    	}
    end

    local function dot(x, y, size)
    	return {
    		kind = "dot",
    		x = x,
    		y = y,
    		size = size,
    	}
    end

    local SHAPES = {
    	search = { ring(0.44, 0.42, 0.52, 0.52), line(0.68, 0.68, 0.9, 0.9) },
    	home = { line(0.1, 0.5, 0.5, 0.16), line(0.5, 0.16, 0.9, 0.5), ring(0.5, 0.63, 0.62, 0.46, 0.08) },
    	chart = {
    		fill(0.13, 0.52, 0.16, 0.36, 0.1),
    		fill(0.42, 0.32, 0.16, 0.56, 0.1),
    		fill(0.71, 0.16, 0.16, 0.72, 0.1),
    	},
    	users = {
    		ring(0.34, 0.34, 0.32, 0.32),
    		fill(0.12, 0.58, 0.44, 0.32, 0.14),
    		ring(0.7, 0.4, 0.22, 0.22),
    	},
    	grid = {
    		fill(0.12, 0.12, 0.28, 0.28, 0.1),
    		fill(0.6, 0.12, 0.28, 0.28, 0.1),
    		fill(0.12, 0.6, 0.28, 0.28, 0.1),
    		fill(0.6, 0.6, 0.28, 0.28, 0.1),
    	},
    	gear = {
    		ring(0.5, 0.5, 0.62, 0.62),
    		ring(0.5, 0.5, 0.22, 0.22),
    		dot(0.5, 0.06, 0.1),
    		dot(0.5, 0.94, 0.1),
    		dot(0.06, 0.5, 0.1),
    		dot(0.94, 0.5, 0.1),
    	},
    	help = {
    		ring(0.5, 0.5, 0.84, 0.84),
    		dot(0.5, 0.33, 0.11),
    		line(0.5, 0.46, 0.5, 0.58),
    		dot(0.5, 0.74, 0.1),
    	},
    	bell = {
    		ring(0.5, 0.46, 0.56, 0.5, 0.22),
    		line(0.16, 0.74, 0.84, 0.74),
    		dot(0.5, 0.86, 0.1),
    	},
    	lock = {
    		ring(0.5, 0.36, 0.34, 0.4),
    		fill(0.14, 0.44, 0.72, 0.46, 0.12),
    		dot(0.5, 0.66, 0.08),
    	},
    	dots = { dot(0.22, 0.5, 0.12), dot(0.5, 0.5, 0.12), dot(0.78, 0.5, 0.12) },
    	minus = { line(0.16, 0.5, 0.84, 0.5) },
    	plus = { line(0.16, 0.5, 0.84, 0.5), line(0.5, 0.16, 0.5, 0.84) },
    	close = { line(0.2, 0.2, 0.8, 0.8), line(0.8, 0.2, 0.2, 0.8) },
    	check = { line(0.16, 0.52, 0.42, 0.76), line(0.42, 0.76, 0.86, 0.26) },
    	["chevron-down"] = { line(0.2, 0.38, 0.5, 0.66), line(0.5, 0.66, 0.8, 0.38) },
    	["chevron-left"] = { line(0.62, 0.18, 0.36, 0.5), line(0.36, 0.5, 0.62, 0.82) },
    	["chevron-right"] = { line(0.38, 0.18, 0.64, 0.5), line(0.64, 0.5, 0.38, 0.82) },
    	["arrow-up"] = { line(0.5, 0.84, 0.5, 0.18), line(0.22, 0.44, 0.5, 0.16), line(0.5, 0.16, 0.78, 0.44) },
    	["arrow-down"] = { line(0.5, 0.16, 0.5, 0.82), line(0.22, 0.56, 0.5, 0.84), line(0.5, 0.84, 0.78, 0.56) },
    	["arrow-up-right"] = { line(0.2, 0.8, 0.8, 0.2), line(0.34, 0.2, 0.8, 0.2), line(0.8, 0.2, 0.8, 0.66) },
    	sparkle = { fill(0.26, 0.26, 0.3, 0.3, 0.05, 45), fill(0.6, 0.58, 0.2, 0.2, 0.05, 45) },
    	pie = { ring(0.44, 0.56, 0.72, 0.72), line(0.44, 0.56, 0.44, 0.18), line(0.44, 0.56, 0.9, 0.56) },
    	download = {
    		line(0.5, 0.14, 0.5, 0.62),
    		line(0.26, 0.42, 0.5, 0.68),
    		line(0.5, 0.68, 0.74, 0.42),
    		line(0.18, 0.86, 0.82, 0.86),
    	},
    	refresh = {
    		ring(0.5, 0.52, 0.68, 0.68),
    		line(0.68, 0.14, 0.86, 0.14),
    		line(0.86, 0.14, 0.86, 0.32),
    	},
    	play = { line(0.34, 0.2, 0.34, 0.8), line(0.34, 0.8, 0.78, 0.5), line(0.78, 0.5, 0.34, 0.2) },
    	shield = {
    		line(0.5, 0.12, 0.84, 0.28),
    		line(0.84, 0.28, 0.76, 0.64),
    		line(0.76, 0.64, 0.5, 0.88),
    		line(0.5, 0.88, 0.24, 0.64),
    		line(0.24, 0.64, 0.16, 0.28),
    		line(0.16, 0.28, 0.5, 0.12),
    	},
    	mail = { ring(0.5, 0.5, 0.84, 0.64, 0.08), line(0.14, 0.28, 0.5, 0.56), line(0.86, 0.28, 0.5, 0.56) },
    	image = {
    		ring(0.5, 0.5, 0.84, 0.72, 0.1),
    		dot(0.32, 0.34, 0.1),
    		line(0.16, 0.78, 0.42, 0.5),
    		line(0.42, 0.5, 0.62, 0.66),
    		line(0.62, 0.66, 0.74, 0.54),
    		line(0.74, 0.54, 0.86, 0.68),
    	},
    	palette = { ring(0.5, 0.5, 0.84, 0.84), dot(0.34, 0.38, 0.1), dot(0.62, 0.32, 0.1), dot(0.7, 0.62, 0.1) },
    	key = { ring(0.32, 0.5, 0.34, 0.34), line(0.49, 0.5, 0.9, 0.5), line(0.74, 0.5, 0.74, 0.68) },
    	code = {
    		line(0.36, 0.28, 0.16, 0.5),
    		line(0.16, 0.5, 0.36, 0.72),
    		line(0.64, 0.28, 0.84, 0.5),
    		line(0.84, 0.5, 0.64, 0.72),
    	},
    	user = { ring(0.5, 0.32, 0.34, 0.34), fill(0.18, 0.58, 0.64, 0.32, 0.16) },
    	clock = { ring(0.5, 0.5, 0.82, 0.82), line(0.5, 0.5, 0.5, 0.26), line(0.5, 0.5, 0.68, 0.6) },
    }

    local DEFAULT_SHAPE = SHAPES.dots

    local function lineAngle(deltaX, deltaY)
    	if deltaX == 0 then
    		return deltaY >= 0 and 90 or -90
    	end
    	local angle = math.atan(deltaY / deltaX)
    	if deltaX < 0 then
    		angle = angle + math.pi
    	end
    	return math.deg(angle)
    end

    local function buildShape(parent, shape, size, color, thickness)
    	local frame = Instance.new("Frame")
    	frame.BorderSizePixel = 0
    	frame.ZIndex = parent.ZIndex

    	if shape.kind == "line" then
    		local fromX, fromY = shape.from[1] * size, shape.from[2] * size
    		local toX, toY = shape.to[1] * size, shape.to[2] * size
    		local deltaX, deltaY = toX - fromX, toY - fromY
    		local length = math.sqrt(deltaX * deltaX + deltaY * deltaY)
    		frame.AnchorPoint = Vector2.new(0.5, 0.5)
    		frame.Position = UDim2.fromOffset((fromX + toX) / 2, (fromY + toY) / 2)
    		frame.Size = UDim2.fromOffset(length, shape.thickness or thickness)
    		frame.Rotation = lineAngle(deltaX, deltaY)
    		frame.BackgroundColor3 = color
    		Helpers.Circle(frame)
    		frame:SetAttribute("ArenaIconMode", "fill")
    	elseif shape.kind == "ring" then
    		local width, height = shape.w * size, shape.h * size
    		frame.AnchorPoint = Vector2.new(0.5, 0.5)
    		frame.Position = UDim2.fromScale(shape.x, shape.y)
    		frame.Size = UDim2.fromOffset(width, height)
    		frame.BackgroundTransparency = 1
    		local stroke = Helpers.Stroke(frame, color, thickness, 0)
    		stroke.Parent = frame
    		Helpers.Create("UICorner", {
    			CornerRadius = UDim.new(shape.radius or 1, 0),
    			Parent = frame,
    		})
    		frame:SetAttribute("ArenaIconMode", "stroke")
    	elseif shape.kind == "fill" then
    		frame.Position = UDim2.fromScale(shape.x, shape.y)
    		frame.Size = UDim2.fromScale(shape.w, shape.h)
    		frame.BackgroundColor3 = color
    		frame.Rotation = shape.rotation or 0
    		Helpers.Create("UICorner", {
    			CornerRadius = UDim.new(0, math.max(1, (shape.radius or 0.08) * size)),
    			Parent = frame,
    		})
    		frame:SetAttribute("ArenaIconMode", "fill")
    	else
    		local dotSize = (shape.size or 0.12) * size
    		frame.AnchorPoint = Vector2.new(0.5, 0.5)
    		frame.Position = UDim2.fromScale(shape.x, shape.y)
    		frame.Size = UDim2.fromOffset(dotSize, dotSize)
    		frame.BackgroundColor3 = color
    		Helpers.Circle(frame)
    		frame:SetAttribute("ArenaIconMode", "fill")
    	end

    	return frame
    end

    function Icons.Create(name, size, color, thickness)
    	size = size or 16
    	color = color or Color3.fromRGB(255, 255, 255)
    	thickness = thickness or math.max(1.2, size * 0.095)
    	local container = Instance.new("Frame")
    	container.Name = "Icon"
    	container.BackgroundTransparency = 1
    	container.Size = UDim2.fromOffset(size, size)
    	container.ZIndex = 2
    	container:SetAttribute("ArenaIcon", name or "dots")

    	local shapes = SHAPES[name] or DEFAULT_SHAPE
    	for _, shape in ipairs(shapes) do
    		local part = buildShape(container, shape, size, color, thickness)
    		part.Parent = container
    	end
    	return container
    end

    function Icons.SetColor(container, color)
    	if not container then
    		return
    	end
    	for _, part in ipairs(container:GetDescendants()) do
    		local mode = part:GetAttribute("ArenaIconMode")
    		if mode == "fill" and part:IsA("Frame") then
    			part.BackgroundColor3 = color
    		elseif mode == "stroke" then
    			local stroke = part:FindFirstChildOfClass("UIStroke")
    			if stroke then
    				stroke.Color = color
    			end
    		end
    	end
    end

    function Icons.Names()
    	local names = {}
    	for name in pairs(SHAPES) do
    		table.insert(names, name)
    	end
    	table.sort(names)
    	return names
    end

    return Icons
end
Modules["init"] = function()
    local UserInputService = game:GetService("UserInputService")

    local Theme = require("Core.Theme")
    local State = require("Core.State")
    local Window = require("Core.Window")
    local Dashboard = require("Core.Dashboard")
    local Notifications = require("Services.Notifications")
    local Tooltips = require("Services.Tooltips")
    local Search = require("Services.Search")
    local Helpers = require("Utilities.Helpers")
    local Cleanup = require("Utilities.Cleanup")
    local Icons = require("Utilities.Icons")
    local Animations = require("Services.Animations")

    local Arena = {}
    Arena.__index = Arena

    Arena.Version = "1.0.0"
    Arena.Author = "Arena Team"
    Arena.Name = "Arena Gui"

    function Arena.new()
    	local self = setmetatable({}, Arena)
    	self.Version = Arena.Version
    	self.Author = Arena.Author
    	self.Name = Arena.Name
    	self.Theme = Theme.new("Dark")
    	self.State = State.new()
    	self.Cleanup = Cleanup.new()
    	self.Windows = {}
    	self.Notifications = Notifications.new(self)
    	self.Tooltips = Tooltips.new(self)
    	self.Search = Search.new(self)
    	self.ToggleKey = nil
    	self.ToggleConnection = nil
    	self.ToggleSuspended = false
    	self.Destroyed = false
    	return self
    end

    function Arena:CreateWindow(config)
    	config = type(config) == "table" and config or {}
    	if config.Theme then
    		self:SetTheme(config.Theme)
    	end

    	local window = Window.new(self, config)
    	window.Search = self.Search
    	self.Search.Window = window
    	table.insert(self.Windows, window)

    	if config.ToggleKeybind then
    		self:SetToggleKey(config.ToggleKeybind)
    	end

    	return window
    end

    function Arena:CreateDashboard(config, window)
    	local target = window or self.Windows[1]
    	if not target then
    		target = self:CreateWindow({
    			Name = "Arena Hub",
    			Subtitle = "Premium Interface",
    		})
    	end
    	return Dashboard.Build(target, config)
    end

    function Arena:GetWindows()
    	return self.Windows
    end

    function Arena:GetWindow()
    	return self.Windows[1]
    end

    function Arena:Notify(config)
    	return self.Notifications:Notify(config)
    end

    function Arena:GetNotifications()
    	return self.Notifications:GetHistory()
    end

    function Arena:SetNotificationPosition(position)
    	self.Notifications:SetPosition(position)
    	return self
    end

    function Arena:SetTheme(name)
    	if type(name) ~= "string" then
    		return self
    	end
    	local names = self.Theme:GetNames()
    	local found = false
    	for _, candidate in ipairs(names) do
    		if string.lower(candidate) == string.lower(name) then
    			found = true
    			name = candidate
    			break
    		end
    	end
    	if not found then
    		warn("[Arena Gui] unknown theme: " .. tostring(name))
    		return self
    	end
    	self.Theme:Set(name)
    	return self
    end

    function Arena:CycleTheme()
    	local names = self.Theme:GetNames()
    	local current = self.Theme.name
    	local index = 1
    	for position, name in ipairs(names) do
    		if name == current then
    			index = position
    			break
    		end
    	end
    	local nextName = names[(index % #names) + 1]
    	self:SetTheme(nextName)
    	return nextName
    end

    function Arena:GetTheme()
    	return self.Theme.name
    end

    function Arena:GetThemes()
    	return self.Theme:GetNames()
    end

    function Arena:RegisterTheme(name, palette)
    	if type(name) ~= "string" or type(palette) ~= "table" then
    		return false
    	end
    	return self.Theme:Register(name, palette)
    end

    function Arena:SetAccent(colour, second)
    	local accent = colour
    	if type(accent) == "string" then
    		accent = Helpers.Hex(accent)
    	end
    	if typeof(accent) ~= "Color3" then
    		return self
    	end
    	local secondary = second
    	if type(secondary) == "string" then
    		secondary = Helpers.Hex(secondary)
    	end
    	self.Theme:SetAccent(accent, secondary)
    	return self
    end

    function Arena:SetToggleKey(keyCode)
    	if self.ToggleConnection then
    		self.ToggleConnection:Disconnect()
    		self.ToggleConnection = nil
    	end
    	if keyCode == nil or keyCode == false then
    		self.ToggleKey = nil
    		return self
    	end
    	local code = keyCode
    	if type(code) == "string" then
    		local ok, result = pcall(function()
    			return Enum.KeyCode[code]
    		end)
    		if not ok then
    			warn("[Arena Gui] invalid keybind: " .. tostring(keyCode))
    			return self
    		end
    		code = result
    	end
    	if typeof(code) ~= "EnumItem" or code.EnumType ~= Enum.KeyCode then
    		warn("[Arena Gui] invalid keybind: " .. tostring(keyCode))
    		return self
    	end

    	self.ToggleKey = code
    	self.ToggleConnection = UserInputService.InputBegan:Connect(function(input, processed)
    		if processed or self.ToggleSuspended then
    			return
    		end
    		if input.KeyCode == code then
    			self:Toggle()
    		end
    	end)
    	return self
    end

    function Arena:GetToggleKey()
    	return self.ToggleKey
    end

    function Arena:Toggle()
    	local window = self:GetWindow()
    	if window then
    		window:Toggle()
    	end
    	return self
    end

    function Arena:Open()
    	local window = self:GetWindow()
    	if window then
    		window:Open()
    	end
    	return self
    end

    function Arena:Close()
    	local window = self:GetWindow()
    	if window then
    		window:Close()
    	end
    	return self
    end

    function Arena:SearchInterface(query)
    	self.Search:SetQuery(query)
    	return self
    end

    function Arena:Create(className, properties, children)
    	return Helpers.Create(className, properties, children)
    end

    function Arena:Destroy()
    	if self.Destroyed then
    		return
    	end
    	self.Destroyed = true
    	if self.ToggleConnection then
    		self.ToggleConnection:Disconnect()
    		self.ToggleConnection = nil
    	end
    	for index = #self.Windows, 1, -1 do
    		self.Windows[index]:Destroy()
    	end
    	self.Windows = {}
    	if self.Notifications then
    		self.Notifications:Destroy()
    	end
    	if self.Tooltips then
    		self.Tooltips:Destroy()
    	end
    	if self.Search then
    		self.Search:Destroy()
    	end
    	if self.State then
    		self.State:Destroy()
    	end
    	if self.Theme then
    		self.Theme:Destroy()
    	end
    	if self.Cleanup then
    		self.Cleanup:Destroy()
    	end
    end

    Arena.Helpers = Helpers
    Arena.Icons = Icons
    Arena.Animations = Animations
    Arena.Dashboard = Dashboard

    return Arena.new()
end

return require("init")
