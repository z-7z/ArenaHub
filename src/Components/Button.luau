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
