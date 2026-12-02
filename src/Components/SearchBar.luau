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
