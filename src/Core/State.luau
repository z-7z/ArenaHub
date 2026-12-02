local Events = require("Utilities.Events")

local State = {}
State.__index = State

function State.new()
	return setmetatable({
		values = {},
		flags = {},
		signals = {},
		Changed = Events.new(),
	}, State)
end

function State:Signal(key)
	if not self.signals[key] then
		self.signals[key] = Events.new()
	end
	return self.signals[key]
end

function State:Set(key, value)
	if key == nil then
		return value
	end
	if self.values[key] == value then
		return value
	end
	self.values[key] = value
	self:Signal(key):Fire(value)
	self.Changed:Fire(key, value)
	return value
end

function State:Get(key, default)
	local value = self.values[key]
	if value == nil then
		return default
	end
	return value
end

function State:Bind(key, callback, fireNow)
	local connection = self:Signal(key):Connect(callback)
	if fireNow ~= false then
		local value = self.values[key]
		if value ~= nil then
			task.spawn(callback, value)
		end
	end
	return connection
end

function State:SetFlag(flag, value)
	if flag == nil then
		return
	end
	self.flags[flag] = value
end

function State:GetFlag(flag, default)
	local value = self.flags[flag]
	if value == nil then
		return default
	end
	return value
end

function State:ToggleFlag(flag)
	local value = not self:GetFlag(flag, false)
	self:SetFlag(flag, value)
	return value
end

function State:Clear()
	self.values = {}
	self.flags = {}
	for _, signal in pairs(self.signals) do
		signal:DisconnectAll()
	end
	self.signals = {}
end

function State:Destroy()
	self:Clear()
	self.Changed:DisconnectAll()
end

return State
