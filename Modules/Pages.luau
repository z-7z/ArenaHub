local State = require(script.Parent:WaitForChild("State"))
local Utils = require(script.Parent:WaitForChild("Utils"))
local Widgets = require(script.Parent:WaitForChild("Widgets"))

local Pages = {}

function Pages.BuildControlsPage(tab, sections)
	local page = Instance.new("Frame")
	page.Name = "Page_" .. tab.Id
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.Visible = false
	page.ZIndex = 1

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Sections"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.Position = UDim2.new(0, 0, 0, 0)
	scroll.Size = UDim2.new(1, 0, 1, 0)
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.ScrollBarThickness = 4
	scroll.ScrollBarImageColor3 = Utils.Hex("#2E2E2E")
	scroll.ZIndex = 1
	Utils.AddPadding(scroll, 20, 16, 20, 16)

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	layout.VerticalAlignment = Enum.VerticalAlignment.Top
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 14)
	layout.Parent = scroll

	for i, secDef in ipairs(sections) do
		Widgets.BuildSection(scroll, secDef, tab, i)
	end

	scroll.Parent = page
	page.Parent = State.UI.Content
	tab.PageRefs = { List = scroll, Type = "controls" }

	return page
end

function Pages.CreatePageForTab(tab)
	tab.SectionsData = tab.Sections or {}
	local page = Pages.BuildControlsPage(tab, tab.SectionsData)
	State.PagesByTabId[tab.Id] = page
end

return Pages
