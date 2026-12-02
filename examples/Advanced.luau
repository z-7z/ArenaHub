local Arena = loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/ArenaHub/main/dist/ArenaGui.luau"))()

local Window = Arena:CreateWindow({
	Name = "Arena Hub",
	Subtitle = "Premium Interface",
	Theme = "Dark",
	Width = 940,
	Height = 630,
	PrivateAccess = "Arena Private Access",
	ToggleKeybind = Enum.KeyCode.RightShift,
	OnAssistant = function(Window)
		Window:Notify({
			Title = "Arena Assistant",
			Description = "Ask about payroll trends, pending reviews or employee records.",
			Kind = "info",
			Duration = 5,
		})
	end,
})

local Home = Window:CreateTab({
	Name = "Home",
	Icon = "home",
})

local Interface = Window:CreateTab({
	Name = "Interface",
	Icon = "grid",
})

local Settings = Window:CreateTab({
	Name = "Settings",
	Icon = "gear",
})

local Overview = Home:CreateSection({
	Name = "Overview",
	Description = "A quick summary of the current session.",
})

Overview:CreateLabel({
	Text = "Welcome to Arena Gui",
	Bold = true,
	TextSize = 15,
})

Overview:CreateParagraph("Arena Gui is a modular interface library with a consistent component system, smooth motion and full theme support. Every component below is interactive.")

Overview:CreateDivider()

Overview:CreateButton({
	Name = "Send a test notification",
	Icon = "bell",
	Style = "Primary",
	Callback = function()
		Arena:Notify({
			Title = "Notification sent",
			Description = "This toast was created from a button callback.",
			Kind = "success",
			Duration = 4,
		})
	end,
})

local Inputs = Interface:CreateSection("Inputs")

Inputs:CreateInput({
	Name = "Display name",
	Default = "Arena Gui",
	Placeholder = "Enter a display name",
	Callback = function(Value)
		print("Input", Value)
	end,
})

Inputs:CreateTextbox({
	Name = "Notes",
	Placeholder = "Write a short note",
	Callback = function(Value)
		print("Textbox", Value)
	end,
})

Inputs:CreateSearchBar({
	Placeholder = "Search this tab...",
	OnChanged = function(Value)
		Arena:SearchInterface(Value)
	end,
})

local Selections = Interface:CreateSection("Selections")

Selections:CreateDropdown({
	Name = "Theme preset",
	Options = { "Dark", "Midnight", "Amethyst", "Light" },
	Default = "Dark",
	Callback = function(Value)
		Arena:SetTheme(Value)
	end,
})

Selections:CreateMultiDropdown({
	Name = "Notification channels",
	Options = { "Payroll", "Employees", "Reports", "Attendance" },
	Default = { "Payroll", "Reports" },
	Callback = function(Values)
		print("Selected", table.concat(Values, ", "))
	end,
})

Selections:CreateKeybind({
	Name = "Toggle interface",
	Default = Enum.KeyCode.RightShift,
	Callback = function(Name)
		print("Keybind", Name)
	end,
})

local Appearance = Settings:CreateSection({
	Name = "Appearance",
	Description = "Theme and accent customisation.",
})

Appearance:CreateToggle({
	Name = "Compact spacing",
	Default = false,
	Callback = function(Value)
		print("Compact", Value)
	end,
})

Appearance:CreateSlider({
	Name = "Interface opacity",
	Min = 0,
	Max = 100,
	Default = 80,
	Suffix = "%",
	Callback = function(Value)
		print("Opacity", Value)
	end,
})

Appearance:CreateColorPicker({
	Name = "Accent colour",
	Default = "#A855F7",
	Callback = function(Colour, Hex)
		Arena:SetAccent(Colour)
		print("Accent", Hex)
	end,
})

local Behavior = Settings:CreateSection("Behavior")

Behavior:CreateButton({
	Name = "Cycle theme",
	Icon = "refresh",
	Callback = function()
		local Theme = Arena:CycleTheme()
		Arena:Notify({
			Title = "Theme changed",
			Description = "Interface palette switched to " .. Theme .. ".",
			Kind = "info",
			Duration = 3,
		})
	end,
})

Behavior:CreateButton({
	Name = "Notify from the window",
	Icon = "sparkle",
	Callback = function()
		Window:Notify({
			Title = "Window notification",
			Description = "Windows can forward notifications to the Arena service.",
			Kind = "info",
			Duration = 4,
		})
	end,
})

Behavior:CreateImage({
	Image = "rbxassetid://6863584930",
	Height = 120,
	Caption = "Arena Gui",
})

Home:AddAction({
	Name = "Open documentation",
	Icon = "code",
	Callback = function()
		Arena:Notify({
			Title = "Documentation",
			Description = "The README contains the complete API reference.",
			Kind = "info",
			Duration = 5,
		})
	end,
})

Window:SelectTab(Home)

Arena:Notify({
	Title = "Arena Gui loaded",
	Description = "Two tabs, every component and live theming are ready.",
	Kind = "success",
	Duration = 5,
})
