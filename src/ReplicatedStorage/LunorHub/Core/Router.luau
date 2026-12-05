local Router = {}
Router.__index = Router

function Router.new(container, pages, context)
	return setmetatable({ Container = container, Pages = pages, Context = context, Current = nil }, Router)
end

function Router:Navigate(route)
	local page = self.Pages[route]
	if not page then
		return false
	end
	self.Current = route
	self.Context.route = route
	for _, child in ipairs(self.Container:GetChildren()) do
		child:Destroy()
	end
	local ok, err = pcall(function()
		page.Render(self.Container, self.Context)
	end)
	if not ok then
		warn("[Lunor Hub] A page failed to render safely: " .. tostring(err))
		self.Context.toast("This page could not be opened. Your workspace data is unchanged.", "error")
	end
	return true
end

function Router:Refresh()
	if self.Current then
		self:Navigate(self.Current)
	end
end

return Router
