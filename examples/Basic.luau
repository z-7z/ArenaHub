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
	Theme = "Dark",
	ToggleKeybind = Enum.KeyCode.RightShift,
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

local Tab = Window:CreateTab({
	Name = "Main",
	Icon = "home",
})

local Section = Tab:CreateSection("General")

Section:CreateButton({
	Name = "Example Button",
	Icon = "sparkle",
	Style = "Primary",
	Callback = function()
		Arena:Notify({
			Title = "Button clicked",
			Description = "The button callback fired successfully.",
			Kind = "success",
			Duration = 4,
		})
	end,
})

Section:CreateToggle({
	Name = "Example Toggle",
	Default = false,
	Callback = function(Value)
		print("Toggle", Value)
	end,
})

Section:CreateSlider({
	Name = "Example Slider",
	Min = 0,
	Max = 100,
	Default = 50,
	Suffix = "%",
	Callback = function(Value)
		print("Slider", Value)
	end,
})

Section:CreateDropdown({
	Name = "Example Dropdown",
	Options = { "Option 1", "Option 2", "Option 3" },
	Default = "Option 1",
	Callback = function(Value)
		print("Dropdown", Value)
	end,
})

Arena:Notify({
	Title = "Arena Gui",
	Description = "Library successfully loaded.",
	Kind = "success",
	Duration = 5,
})
