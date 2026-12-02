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
