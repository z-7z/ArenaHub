local State = require(script.Parent:WaitForChild("State"))
local Utils = require(script.Parent:WaitForChild("Utils"))
local Widgets = require(script.Parent:WaitForChild("Widgets"))

local Pages = {}

function Pages.BuildControlsPage(tab)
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

	scroll.Parent = page
	page.Parent = State.UI.Content
	tab.SectionRecords = {}
	tab.PageRefs = { List = scroll, Type = "controls" }
	State.PagesByTabId[tab.Id] = page
	return page
end

local function UpdateSectionSize(section)
	local startY = section.Def.Subtitle and 56 or 44
	local total = startY + 14
	for i, entry in ipairs(section.Controls) do
		total = total + Widgets.ControlHeight(entry.Def)
		if i > 1 then
			total = total + 8
		end
	end
	section.Root.Size = UDim2.new(1, 0, 0, total)
end

function Pages.AddSection(tab, definition)
	local sectionId = definition.Id or Utils.NextId("section")
	if State.SectionById[sectionId] then
		return nil
	end

	local storedDefinition = {
		Id = sectionId,
		Title = definition.Title or "",
		Subtitle = definition.Subtitle,
		Controls = {},
	}
	definition.Id = sectionId
	definition.Controls = storedDefinition.Controls
	local root, container = Widgets.BuildSection(tab.PageRefs.List, storedDefinition, tab, #tab.SectionRecords + 1)
	local record = {
		Id = sectionId,
		Tab = tab,
		Def = storedDefinition,
		Root = root,
		Container = container,
		Controls = {},
	}
	table.insert(tab.SectionRecords, record)
	State.SectionById[sectionId] = record
	return record
end

function Pages.AddControl(section, definition)
	local refs = Widgets.BuildControl(section.Container, definition, section.Tab, #section.Controls + 1)
	if not refs then
		return nil
	end
	local entry = { Def = definition, Refs = refs }
	table.insert(section.Controls, entry)
	table.insert(section.Def.Controls, definition)
	UpdateSectionSize(section)
	return refs
end

function Pages.RemoveControl(section, controlId)
	for index, entry in ipairs(section.Controls) do
		if entry.Def.Id == controlId then
			if entry.Def.Id then
				State.ControlRefs[entry.Def.Id] = nil
				section.Tab.ControlRefs[entry.Def.Id] = nil
			end
			entry.Refs.Root:Destroy()
			table.remove(section.Controls, index)
			table.remove(section.Def.Controls, index)
			for order, remaining in ipairs(section.Controls) do
				remaining.Refs.Root.LayoutOrder = order
			end
			UpdateSectionSize(section)
			return true
		end
	end
	return false
end

function Pages.RemoveSection(tab, sectionId)
	for index, section in ipairs(tab.SectionRecords) do
		if section.Id == sectionId then
			for _, entry in ipairs(section.Controls) do
				local controlId = entry.Def.Id
				if controlId then
					State.ControlRefs[controlId] = nil
					tab.ControlRefs[controlId] = nil
				end
			end
			section.Root:Destroy()
			State.SectionById[sectionId] = nil
			table.remove(tab.SectionRecords, index)
			for order, remaining in ipairs(tab.SectionRecords) do
				remaining.Root.LayoutOrder = order
			end
			return true
		end
	end
	return false
end

function Pages.CreatePageForTab(tab)
	local page = Pages.BuildControlsPage(tab)
	for _, definition in ipairs(tab.SectionsData or {}) do
		local controls = definition.Controls or {}
		local section = Pages.AddSection(tab, definition)
		if section then
			for _, control in ipairs(controls) do
				Pages.AddControl(section, control)
			end
		end
	end
	return page
end

return Pages
