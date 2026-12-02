local Events = {}

local Signal = {}
Signal.__index = Signal

local function newSignal()
	return setmetatable({
		handlers = {},
		counter = 0,
	}, Signal)
end

function Signal:Connect(callback)
	if type(callback) ~= "function" then
		return {
			Disconnect = function() end,
		}
	end
	self.counter = self.counter + 1
	local id = self.counter
	self.handlers[id] = callback
	local connection = {}
	function connection:Disconnect()
		self.Connected = false
		self.handlers[id] = nil
	end
	connection.Connected = true
	connection.handlers = self.handlers
	return connection
end

function Signal:Once(callback)
	local connection
	connection = self:Connect(function(...)
		connection:Disconnect()
		callback(...)
	end)
	return connection
end

function Signal:Fire(...)
	local snapshot = {}
	for id, callback in pairs(self.handlers) do
		snapshot[id] = callback
	end
	for _, callback in pairs(snapshot) do
		local ok, err = pcall(callback, ...)
		if not ok then
			warn("[Arena Gui] signal handler error: " .. tostring(err))
		end
	end
end

function Signal:DisconnectAll()
	self.handlers = {}
end

function Signal:Destroy()
	self:DisconnectAll()
end

function Events.new()
	return newSignal()
end

Events.Signal = Signal

return Events
