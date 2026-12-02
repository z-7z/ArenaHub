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
