local Helpers = require("Utilities.Helpers")
local Events = require("Utilities.Events")

local Search = {}
Search.__index = Search

function Search.new(arena)
	return setmetatable({
		Arena = arena,
		Window = nil,
		Query = "",
		Changed = Events.new(),
	}, Search)
end

function Search:SetQuery(text)
	self.Query = Helpers.Trim(text)
	local windows = {}
	if self.Arena and self.Arena.Windows then
		windows = self.Arena.Windows
	elseif self.Window then
		windows = { self.Window }
	end
	for _, window in ipairs(windows) do
		for _, tab in ipairs(window:GetTabs()) do
			tab:Filter(self.Query)
		end
	end
	self.Changed:Fire(self.Query)
end

function Search:GetQuery()
	return self.Query
end

function Search:Clear()
	self:SetQuery("")
end

function Search:Focus()
	if self.Window then
		self.Window:FocusSearch()
	end
end

function Search:Apply()
	self:SetQuery(self.Query)
end

function Search:Destroy()
	self.Changed:DisconnectAll()
	self.Query = ""
end

return Search
