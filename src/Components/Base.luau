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
