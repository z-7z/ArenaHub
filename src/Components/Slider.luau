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
