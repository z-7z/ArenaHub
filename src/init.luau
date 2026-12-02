local UserInputService = game:GetService("UserInputService")

local Theme = require("Core.Theme")
local State = require("Core.State")
local Window = require("Core.Window")
local Dashboard = require("Core.Dashboard")
local Notifications = require("Services.Notifications")
local Tooltips = require("Services.Tooltips")
local Search = require("Services.Search")
local Helpers = require("Utilities.Helpers")
local Cleanup = require("Utilities.Cleanup")
local Icons = require("Utilities.Icons")
local Animations = require("Services.Animations")

local Arena = {}
Arena.__index = Arena

Arena.Version = "1.0.0"
Arena.Author = "Arena Team"
Arena.Name = "Arena Gui"

function Arena.new()
	local self = setmetatable({}, Arena)
	self.Version = Arena.Version
	self.Author = Arena.Author
	self.Name = Arena.Name
	self.Theme = Theme.new("Dark")
	self.State = State.new()
	self.Cleanup = Cleanup.new()
	self.Windows = {}
	self.Notifications = Notifications.new(self)
	self.Tooltips = Tooltips.new(self)
	self.Search = Search.new(self)
	self.ToggleKey = nil
	self.ToggleConnection = nil
	self.ToggleSuspended = false
	self.Destroyed = false
	return self
end

function Arena:CreateWindow(config)
	config = type(config) == "table" and config or {}
	if config.Theme then
		self:SetTheme(config.Theme)
	end

	local window = Window.new(self, config)
	window.Search = self.Search
	self.Search.Window = window
	table.insert(self.Windows, window)

	if config.ToggleKeybind then
		self:SetToggleKey(config.ToggleKeybind)
	end

	return window
end

function Arena:CreateDashboard(config, window)
	local target = window or self.Windows[1]
	if not target then
		target = self:CreateWindow({
			Name = "Arena Hub",
			Subtitle = "Premium Interface",
		})
	end
	return Dashboard.Build(target, config)
end

function Arena:GetWindows()
	return self.Windows
end

function Arena:GetWindow()
	return self.Windows[1]
end

function Arena:Notify(config)
	return self.Notifications:Notify(config)
end

function Arena:GetNotifications()
	return self.Notifications:GetHistory()
end

function Arena:SetNotificationPosition(position)
	self.Notifications:SetPosition(position)
	return self
end

function Arena:SetTheme(name)
	if type(name) ~= "string" then
		return self
	end
	local names = self.Theme:GetNames()
	local found = false
	for _, candidate in ipairs(names) do
		if string.lower(candidate) == string.lower(name) then
			found = true
			name = candidate
			break
		end
	end
	if not found then
		warn("[Arena Gui] unknown theme: " .. tostring(name))
		return self
	end
	self.Theme:Set(name)
	return self
end

function Arena:CycleTheme()
	local names = self.Theme:GetNames()
	local current = self.Theme.name
	local index = 1
	for position, name in ipairs(names) do
		if name == current then
			index = position
			break
		end
	end
	local nextName = names[(index % #names) + 1]
	self:SetTheme(nextName)
	return nextName
end

function Arena:GetTheme()
	return self.Theme.name
end

function Arena:GetThemes()
	return self.Theme:GetNames()
end

function Arena:RegisterTheme(name, palette)
	if type(name) ~= "string" or type(palette) ~= "table" then
		return false
	end
	return self.Theme:Register(name, palette)
end

function Arena:SetAccent(colour, second)
	local accent = colour
	if type(accent) == "string" then
		accent = Helpers.Hex(accent)
	end
	if typeof(accent) ~= "Color3" then
		return self
	end
	local secondary = second
	if type(secondary) == "string" then
		secondary = Helpers.Hex(secondary)
	end
	self.Theme:SetAccent(accent, secondary)
	return self
end

function Arena:SetToggleKey(keyCode)
	if self.ToggleConnection then
		self.ToggleConnection:Disconnect()
		self.ToggleConnection = nil
	end
	if keyCode == nil or keyCode == false then
		self.ToggleKey = nil
		return self
	end
	local code = keyCode
	if type(code) == "string" then
		local ok, result = pcall(function()
			return Enum.KeyCode[code]
		end)
		if not ok then
			warn("[Arena Gui] invalid keybind: " .. tostring(keyCode))
			return self
		end
		code = result
	end
	if typeof(code) ~= "EnumItem" or code.EnumType ~= Enum.KeyCode then
		warn("[Arena Gui] invalid keybind: " .. tostring(keyCode))
		return self
	end

	self.ToggleKey = code
	self.ToggleConnection = UserInputService.InputBegan:Connect(function(input, processed)
		if processed or self.ToggleSuspended then
			return
		end
		if input.KeyCode == code then
			self:Toggle()
		end
	end)
	return self
end

function Arena:GetToggleKey()
	return self.ToggleKey
end

function Arena:Toggle()
	local window = self:GetWindow()
	if window then
		window:Toggle()
	end
	return self
end

function Arena:Open()
	local window = self:GetWindow()
	if window then
		window:Open()
	end
	return self
end

function Arena:Close()
	local window = self:GetWindow()
	if window then
		window:Close()
	end
	return self
end

function Arena:SearchInterface(query)
	self.Search:SetQuery(query)
	return self
end

function Arena:Create(className, properties, children)
	return Helpers.Create(className, properties, children)
end

function Arena:Destroy()
	if self.Destroyed then
		return
	end
	self.Destroyed = true
	if self.ToggleConnection then
		self.ToggleConnection:Disconnect()
		self.ToggleConnection = nil
	end
	for index = #self.Windows, 1, -1 do
		self.Windows[index]:Destroy()
	end
	self.Windows = {}
	if self.Notifications then
		self.Notifications:Destroy()
	end
	if self.Tooltips then
		self.Tooltips:Destroy()
	end
	if self.Search then
		self.Search:Destroy()
	end
	if self.State then
		self.State:Destroy()
	end
	if self.Theme then
		self.Theme:Destroy()
	end
	if self.Cleanup then
		self.Cleanup:Destroy()
	end
end

Arena.Helpers = Helpers
Arena.Icons = Icons
Arena.Animations = Animations
Arena.Dashboard = Dashboard

return Arena.new()
