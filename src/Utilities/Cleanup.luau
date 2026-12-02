local Cleanup = {}
Cleanup.__index = Cleanup

function Cleanup.new()
	return setmetatable({
		items = {},
		destroyed = false,
	}, Cleanup)
end

function Cleanup:Add(item)
	if item == nil then
		return item
	end
	if self.destroyed then
		if type(item) == "function" then
			pcall(item)
		elseif type(item) == "table" and type(item.Disconnect) == "function" then
			pcall(function()
				item:Disconnect()
			end)
		elseif typeof(item) == "Instance" then
			item:Destroy()
		end
		return item
	end
	table.insert(self.items, item)
	return item
end

function Cleanup:AddFunction(callback)
	if type(callback) == "function" then
		table.insert(self.items, callback)
	end
	return callback
end

function Cleanup:Destroy()
	if self.destroyed then
		return
	end
	self.destroyed = true
	for index = #self.items, 1, -1 do
		local item = self.items[index]
		self.items[index] = nil
		local itemType = type(item)
		if itemType == "function" then
			pcall(item)
		elseif itemType == "table" and type(item.Disconnect) == "function" then
			pcall(function()
				item:Disconnect()
			end)
		elseif itemType == "table" and type(item.Destroy) == "function" then
			pcall(function()
				item:Destroy()
			end)
		elseif typeof(item) == "Instance" then
			pcall(function()
				item:Destroy()
			end)
		end
	end
	self.items = {}
end

return Cleanup
