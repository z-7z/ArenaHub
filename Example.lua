local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Main
local libraryFolder = ReplicatedStorage:FindFirstChild("TabsBarGUI")

if libraryFolder then
	Main = require(libraryFolder:WaitForChild("Main"))
else
	Main = loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/ArenaHub/refs/heads/arena/92cfcde8-arenahub/TabsBarGUI.lua"))()
end

Main.Create()

print("TabsBarGUI is ready. Build your groups, tabs, sections, and controls with the Main API.")
