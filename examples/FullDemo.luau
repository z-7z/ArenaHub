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
	PrivateAccess = "HRID Private Access",
	Assistant = "AI Assistant",
	Theme = "Dark",
	ToggleKeybind = Enum.KeyCode.RightShift,
	OnAssistant = function(Target)
		Target:Notify({
			Title = "Arena Assistant",
			Description = "The assistant can summarise payroll, attendance and pending reviews.",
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
			Description = "Payroll summary for May 2024 is ready in the reports folder.",
			Kind = "success",
			Duration = 5,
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
	Description = "Every control in one place.",
})

Components:AddAction({
	Name = "Export",
	Icon = "download",
	Callback = function()
		Arena:Notify({
			Title = "Export started",
			Description = "The current view will be exported as a report.",
			Kind = "info",
			Duration = 4,
		})
	end,
})

local Actions = Components:CreateSection({
	Name = "Actions",
	Description = "Buttons with callbacks, icons and styles.",
})

Actions:CreateButton({
	Name = "Primary action",
	Icon = "sparkle",
	Style = "Primary",
	Callback = function()
		Arena:Notify({
			Title = "Primary action",
			Description = "The callback fired from a primary button.",
			Kind = "success",
			Duration = 3,
		})
	end,
})

Actions:CreateButton({
	Name = "Secondary action",
	Icon = "download",
	Callback = function()
		print("Secondary action")
	end,
})

Actions:CreateButton({
	Name = "Destructive action",
	Style = "Danger",
	Callback = function()
		Arena:Notify({
			Title = "Destructive action",
			Description = "This style is used for destructive operations.",
			Kind = "warning",
			Duration = 3,
		})
	end,
})

local Values = Components:CreateSection("Values")

Values:CreateToggle({
	Name = "Enable animations",
	Default = true,
	Callback = function(Value)
		print("Animations", Value)
	end,
})

Values:CreateSlider({
	Name = "Refresh interval",
	Min = 1,
	Max = 60,
	Default = 15,
	Suffix = "s",
	Callback = function(Value)
		print("Interval", Value)
	end,
})

Values:CreateDropdown({
	Name = "Department",
	Options = { "All departments", "Software Engineer", "Marketing", "Reports", "Customer Service" },
	Default = "All departments",
	Searchable = true,
	Callback = function(Value)
		print("Department", Value)
	end,
})

Values:CreateMultiDropdown({
	Name = "Visible columns",
	Options = { "Employee name", "Salary", "Status", "Department" },
	Default = { "Employee name", "Salary" },
	Callback = function(Selected)
		print("Columns", table.concat(Selected, ", "))
	end,
})

local Data = Components:CreateSection("Data")

Data:CreateInput({
	Name = "Employee name",
	Default = "Athan Reeves",
	Callback = function(Value)
		print("Name", Value)
	end,
})

Data:CreateTextbox({
	Name = "Report notes",
	Placeholder = "Add a note to the next report",
	Callback = function(Value)
		print("Notes", Value)
	end,
})

Data:CreateKeybind({
	Name = "Toggle interface",
	Default = Enum.KeyCode.RightShift,
	Callback = function(Name)
		print("Keybind", Name)
	end,
})

Data:CreateColorPicker({
	Name = "Accent color",
	Default = "#a855f7",
	Callback = function(Color)
		Arena:SetAccent(Color)
	end,
})

local Alerts = Components:CreateSection("Alerts")

Alerts:CreateButton({
	Name = "Success notification",
	Icon = "check",
	Callback = function()
		Arena:Notify({
			Title = "Payroll processed",
			Description = "All approved records were paid for this cycle.",
			Kind = "success",
			Duration = 4,
		})
	end,
})

Alerts:CreateButton({
	Name = "Warning notification",
	Icon = "bell",
	Callback = function()
		Arena:Notify({
			Title = "Pending reviews",
			Description = "Two employees still need payroll approval.",
			Kind = "warning",
			Duration = 4,
		})
	end,
})

Alerts:CreateButton({
	Name = "Error notification",
	Icon = "close",
	Callback = function()
		Arena:Notify({
			Title = "Request failed",
			Description = "The payroll service is temporarily unavailable.",
			Kind = "error",
			Duration = 4,
		})
	end,
})

Alerts:CreateDivider()

Alerts:CreateParagraph("Notifications stack in the selected corner, pause while hovered and can be dismissed from the close icon.")

Window:CreateSettings({
	Name = "Settings",
	Icon = "gear",
	ShowAppearance = true,
	ShowNotifications = true,
	ShowInterface = true,
})

Arena:Notify({
	Title = "Arena Gui",
	Description = "Full demo loaded with dashboard, components and settings.",
	Kind = "success",
	Duration = 5,
})
