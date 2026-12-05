local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LunorHub = ReplicatedStorage:WaitForChild("LunorHub")
local Init = require(LunorHub:WaitForChild("Core"):WaitForChild("Init"))

Init.Start()
