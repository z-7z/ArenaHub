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
