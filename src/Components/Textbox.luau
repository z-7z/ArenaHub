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
