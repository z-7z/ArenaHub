local Arena = loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/ArenaHub/main/dist/ArenaGui.luau"))()

local Window = Arena:CreateWindow({
	Name = "Arena Hub",
	Subtitle = "Premium Interface",
	Theme = "Dark",
	ToggleKeybind = Enum.KeyCode.RightShift,
})

local Tab = Window:CreateTab({
	Name = "Main",
	Icon = "home",
})

local Section = Tab:CreateSection("General")

Section:CreateButton({
	Name = "Example Button",
	Callback = function()
		print("Button Clicked")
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
	Duration = 5,
})
