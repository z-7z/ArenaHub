local URL = "https://raw.githubusercontent.com/z-7z/ArenaHub/main/dist/ArenaGui.luau"

local function showLoadError(Message)
	local PlayerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	local Previous = PlayerGui:FindFirstChild("ArenaGuiLoadError")
	if Previous then
		Previous:Destroy()
	end
	local Holder = Instance.new("ScreenGui")
	Holder.Name = "ArenaGuiLoadError"
	Holder.ResetOnSpawn = false
	Holder.Parent = PlayerGui
	local Card = Instance.new("Frame")
	Card.AnchorPoint = Vector2.new(0.5, 0.5)
	Card.Position = UDim2.fromScale(0.5, 0.5)
	Card.Size = UDim2.fromOffset(320, 104)
	Card.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
	Card.Parent = Holder
	local Corner = Instance.new("UICorner")
	Corner.CornerRadius = UDim.new(0, 14)
	Corner.Parent = Card
	local Label = Instance.new("TextLabel")
	Label.BackgroundTransparency = 1
	Label.Position = UDim2.fromOffset(16, 0)
	Label.Size = UDim2.new(1, -32, 1, 0)
	Label.Font = Enum.Font.Gotham
	Label.TextSize = 13
	Label.TextWrapped = true
	Label.TextColor3 = Color3.fromRGB(246, 246, 248)
	Label.Text = Message
	Label.Parent = Card
end

local Ok, Arena = pcall(function()
	return loadstring(game:HttpGet(URL))()
end)

if not Ok or type(Arena) ~= "table" or not Arena.CreateWindow then
	showLoadError("Arena Gui could not load. Enable HttpGet and loadstring in your executor, then run the script again.")
	return
end

for _, Existing in ipairs(Arena:GetWindows()) do
	Existing:Destroy()
end

local Options = {
	Name = "Arena Hub",
	Subtitle = "Premium Interface",
	Welcome = "Welcome back, Athan",
	PrivateAccess = "Arena Private Access",
	Assistant = "AI Assistant",
	Theme = "Dark",
	ToggleKeybind = Enum.KeyCode.RightShift,
	OnAssistant = function(Target)
		Target:Notify({
			Title = "Arena Assistant",
			Description = "Ask about payroll trends, pending reviews or employee records.",
			Kind = "info",
			Duration = 5,
		})
	end,
}

local Created, Window = pcall(function()
	return Arena:CreateWindow(Options)
end)

if not Created or not Window then
	for _, Existing in ipairs(Arena:GetWindows()) do
		Existing:Destroy()
	end
	showLoadError("Arena Gui could not start: " .. tostring(Window))
	return
end

Window:CreateDashboard({
	Name = "Dashboard",
	Icon = "home",
	Welcome = "Welcome back, Athan",
	ActionName = "Create a Report",
	OnCreateReport = function()
		Arena:Notify({
			Title = "Report created",
			Description = "The payroll summary is ready in the reports folder.",
			Kind = "success",
			Duration = 4,
		})
	end,
	Total = {
		Title = "Total Payroll Expenses",
		Tag = "Now",
		Value = "$3.049K",
		Delta = "2.3%",
		Note = "This month (May 2024)",
	},
	Period = {
		Title = "Payroll Period Breakdown",
		WorkingDays = 21,
		WorkingHours = 168,
		Progress = 58,
		Range = "Jan 1st - 31st",
		Marker = "25th",
	},
	Chart = {
		Title = "Payroll Expenses Breakdown",
	},
	Payroll = {
		Title = "Recent Payroll",
	},
})

local Components = Window:CreateTab({
	Name = "Components",
	Icon = "grid",
	Description = "Every control is interactive and theme aware.",
})

Components:AddAction({
	Name = "Create a Report",
	Icon = "arrow-up-right",
	Style = "Primary",
	Callback = function()
		Arena:Notify({
			Title = "Action pressed",
			Description = "Header actions belong to the active tab.",
			Kind = "success",
			Duration = 4,
		})
	end,
})

local Overview = Components:CreateSection({
	Name = "Overview",
	Description = "A short introduction to the component system.",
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

local Inputs = Components:CreateSection("Inputs")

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
	Placeholder = "Search the interface...",
	OnChanged = function(Value)
		Arena:SearchInterface(Value)
	end,
})

local Selections = Components:CreateSection("Selections")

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

Selections:CreateColorPicker({
	Name = "Accent color",
	Default = "#a855f7",
	Callback = function(Color)
		Arena:SetAccent(Color)
	end,
})

Selections:CreateKeybind({
	Name = "Toggle interface",
	Default = Enum.KeyCode.RightShift,
	Callback = function(Name)
		print("Keybind", Name)
	end,
})

local Appearance = Components:CreateSection("Appearance")

Appearance:CreateButton({
	Name = "Cycle theme",
	Icon = "palette",
	Callback = function()
		Arena:CycleTheme()
		Arena:Notify({
			Title = "Theme changed",
			Description = "Active theme: " .. Arena:GetTheme(),
			Kind = "info",
			Duration = 3,
		})
	end,
})

Appearance:CreateButton({
	Name = "Move notifications",
	Icon = "bell",
	Callback = function()
		Arena:SetNotificationPosition("BottomRight")
		Arena:Notify({
			Title = "Notifications moved",
			Description = "New toasts appear in the bottom right corner.",
			Kind = "info",
			Duration = 3,
		})
	end,
})

Window:CreateSettings({
	Name = "Settings",
	Icon = "gear",
	ShowAppearance = true,
	ShowNotifications = true,
	ShowInterface = true,
})

Arena:Notify({
	Title = "Arena Gui",
	Description = "Advanced example loaded with dashboard, components and settings.",
	Kind = "success",
	Duration = 5,
})
