local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalRuntime = require(script.Parent.Parent.Systems:WaitForChild("LocalRuntime"))

local Bridge = {}
local request
local changed
local localMode = false

function Bridge.Init()
	local network = ReplicatedStorage:FindFirstChild("LunorHubNetwork")
	if network then
		request = network:FindFirstChild("Request")
		changed = network:FindFirstChild("Changed")
	end
	if request and request:IsA("RemoteFunction") then
		localMode = false
		return true
	end
	localMode = true
	LocalRuntime.Init()
	return true
end

function Bridge.Subscribe(callback)
	if not localMode and changed and changed:IsA("RemoteEvent") then
		return changed.OnClientEvent:Connect(callback)
	end
	return nil
end

function Bridge.Invoke(action, payload)
	if localMode or not request then
		return LocalRuntime.Invoke(action, payload or {})
	end
	local ok, response = pcall(function()
		return request:InvokeServer(action, payload or {})
	end)
	if not ok or type(response) ~= "table" then
		localMode = true
		LocalRuntime.Init()
		return LocalRuntime.Invoke(action, payload or {})
	end
	return response
end

function Bridge.IsLocal()
	return localMode
end

return Bridge
