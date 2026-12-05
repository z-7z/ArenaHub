local Modules = script.Parent:WaitForChild("Modules")

local Theme = require(Modules:WaitForChild("Theme"))
local State = require(Modules:WaitForChild("State"))
local Utils = require(Modules:WaitForChild("Utils"))
local Icons = require(Modules:WaitForChild("Icons"))
local Tabs = require(Modules:WaitForChild("Tabs"))
local Widgets = require(Modules:WaitForChild("Widgets"))
local Window = require(Modules:WaitForChild("Window"))

local Settings = Theme.Settings

local function ResetSettings()
	Settings.Animations = true
	Settings.CountsVisible = true
	Settings.Compact = false
	Settings.SidebarWidth = 230
	Settings.ScaleOverride = nil

	Utils.SetAccent(Theme.DefaultAccent)
	Utils.SetCornerRadius("card", 12)
	Utils.SetCornerRadius("row", Theme.Sizes.CornerRow)

	Tabs.SetTabFilter("")
	Tabs.RefreshResponsive()
	Tabs.RefreshCountsVisibility()
end

local Main = {
	Palette = Theme.Palette,
	Sizes = Theme.Sizes,
	Settings = Settings,
	Icons = Icons,

	Create = function()
		Window.BuildInterface()
	end,

	AddGroup = function(name, id)
		return Tabs.CreateGroup(id or Utils.NextId("group"), name)
	end,

	AddTab = Tabs.AddTab,
	AddSection = Tabs.AddSection,
	AddControl = Tabs.AddControl,
	RemoveSection = Tabs.RemoveSection,
	RemoveControl = Tabs.RemoveControl,
	RemoveTab = Tabs.RemoveTab,
	RenameTab = Tabs.RenameTab,
	SetTabCount = Tabs.SetTabCount,
	MoveTab = Tabs.MoveTab,

	SelectTab = function(tabId, instant)
		Tabs.SelectTab(tabId, instant)
	end,
	GetActiveTab = function()
		return State.ActiveTabId
	end,

	SetControl = Widgets.SetControlById,
	GetControl = function(id)
		return State.ControlRefs[id]
	end,

	SetAccent = function(color)
		if type(color) == "string" then
			Utils.SetAccent(Utils.Hex(color))
		else
			Utils.SetAccent(color)
		end
	end,
	SetCornerRadius = Utils.SetCornerRadius,

	SetCompact = function(v)
		Settings.Compact = v and true or false
		Tabs.RefreshResponsive()
	end,

	SetScale = function(value)
		Settings.ScaleOverride = value
		Tabs.RefreshResponsive()
	end,

	SetCountsVisible = function(value)
		Settings.CountsVisible = value and true or false
		Tabs.RefreshCountsVisibility()
	end,

	AddRailItem = Tabs.AddRailItem,

	SetSidebarWidth = function(v)
		Settings.SidebarWidth = v
		Tabs.ApplySidebarWidth()
		Tabs.LayoutSidebar(false)
	end,

	SetTabFilter = Tabs.SetTabFilter,
	ResetSettings = ResetSettings,

	ToggleInterface = Window.ToggleInterface,
	SetInterfaceVisible = Window.SetVisible,
	HideInterface = function()
		Window.SetVisible(false)
	end,
	ShowInterface = function()
		Window.SetVisible(true)
	end,

	SelectRailItem = function(railId, instant)
		Tabs.SelectRailItem(railId, instant)
	end,
	SetRailBadge = Tabs.SetRailBadge,

	Destroy = function()
		if State.UI.ScreenGui then
			State.UI.ScreenGui:Destroy()
			State.UI.ScreenGui = nil
		end
	end,
}

return Main
