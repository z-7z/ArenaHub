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
