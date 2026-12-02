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
