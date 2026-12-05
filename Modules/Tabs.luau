local Theme = require(script.Parent:WaitForChild("Theme"))
local State = require(script.Parent:WaitForChild("State"))
local Utils = require(script.Parent:WaitForChild("Utils"))
local Icons = require(script.Parent:WaitForChild("Icons"))
local Pages = require(script.Parent:WaitForChild("Pages"))
local UserInputService = game:GetService("UserInputService")

local PALETTE = Theme.Palette
local SIZES = Theme.Sizes
local Settings = Theme.Settings
local UI = State.UI
local Groups = State.Groups
local GroupById = State.GroupById
local TabsById = State.TabsById
local PagesByTabId = State.PagesByTabId
local RailById = State.RailById

local Tabs = {}
local DEFAULT_ROW_HEIGHT = SIZES.RowHeight
local CONTROL_TYPES = {
	Toggle = true,
	Slider = true,
	Dropdown = true,
	Button = true,
	Textbox = true,
	ColorPicker = true,
	Keybind = true,
	Label = true,
	Divider = true,
}

local function EffectiveSidebarWidth()
	return State.CompactEffective and 64 or Settings.SidebarWidth
end

local function SidebarRowX()
	return State.CompactEffective and 8 or 12
end

function Tabs.LayoutSidebar(animate, excludeTabId, duration)
	if not UI.SidebarScroll then
		return 0
	end
	local dur = duration or 0.2
	local rowX = SidebarRowX()
	local y = 8

	local function place(obj, target, snap)
		if animate and not snap then
			Utils.TweenObj(obj, { Position = target }, dur)
		else
			Utils.CancelTweenFor(obj, "Position")
			obj.Position = target
		end
	end

	for _, group in ipairs(Groups) do
		if group.HeaderRefs then
			place(group.HeaderRefs.Root, UDim2.new(0, rowX, 0, y), false)
			y = y + SIZES.GroupHeaderHeight + 4
		end

		for _, tabId in ipairs(group.TabIds) do
			local tab = TabsById[tabId]
			if tab and tab.RowRefs then
				local shouldShow = (not group.Collapsed) and (not tab.Filtered)
				local wasVisible = tab.RowRefs.Root.Visible
				tab.RowRefs.Root.Visible = shouldShow
				if shouldShow then
					if tabId ~= excludeTabId then
						place(tab.RowRefs.Root, UDim2.new(0, rowX, 0, y), not wasVisible)
					end
					y = y + SIZES.RowHeight + SIZES.RowGap
				else
					Utils.CancelTweenFor(tab.RowRefs.Root, "Position")
				end
			end
		end

	end

	UI.SidebarScroll.CanvasSize = UDim2.new(0, 0, 0, y + 16)
	return y
end

function Tabs.RefreshRowStyle(tab, isActive)
	local refs = tab.RowRefs
	if not refs then
		return
	end
	if isActive then
		Utils.TweenObj(refs.Root, { BackgroundColor3 = PALETTE.RowActive, BackgroundTransparency = 0 }, 0.18)
		Utils.TweenObj(refs.Icon, { ImageColor3 = PALETTE.PrimaryText }, 0.18)
		Utils.TweenObj(refs.Name, { TextColor3 = PALETTE.PrimaryText }, 0.18)
		Utils.TweenObj(refs.Count, { TextColor3 = PALETTE.TrackText }, 0.18)
	else
		Utils.TweenObj(refs.Root, { BackgroundTransparency = 1 }, 0.18)
		Utils.TweenObj(refs.Icon, { ImageColor3 = PALETTE.SecondaryText }, 0.18)
		Utils.TweenObj(refs.Name, { TextColor3 = PALETTE.TrackText }, 0.18)
		Utils.TweenObj(refs.Count, { TextColor3 = PALETTE.SecondaryText }, 0.18)
	end
end

function Tabs.ApplySidebarWidth()
	if not UI.Sidebar then
		return
	end
	local width = EffectiveSidebarWidth()
	local rowX = SidebarRowX()
	local rowW = width - rowX * 2
	local compact = State.CompactEffective

	UI.Sidebar.Size = UDim2.new(0, width, 1, 0)
	local mainX = SIZES.RailWidth + width + SIZES.MainMargin
	UI.MainPanel.Position = UDim2.new(0, mainX, 0, SIZES.MainMargin)
	UI.MainPanel.Size = UDim2.new(1, -(mainX + SIZES.MainMargin), 1, -(SIZES.MainMargin * 2))

	if UI.CasesLabel then
		UI.CasesLabel.Visible = not compact
	end

	for _, group in ipairs(Groups) do
		if group.HeaderRefs then
			group.HeaderRefs.Root.Size = UDim2.new(0, rowW, 0, SIZES.GroupHeaderHeight)
			group.HeaderRefs.Name.Visible = not compact
			group.HeaderRefs.Name.Size = UDim2.new(0, math.max(40, rowW - 30), 0, SIZES.GroupHeaderHeight)
			if compact then
				group.HeaderRefs.Chevron.Position = UDim2.new(0.5, 0, 0.5, 0)
			else
				group.HeaderRefs.Chevron.Position = UDim2.new(0, 11, 0.5, 0)
			end
		end
	end

	for _, tab in pairs(TabsById) do
		local refs = tab.RowRefs
		if refs then
			refs.Root.Size = UDim2.new(0, rowW, 0, SIZES.RowHeight)
			if compact then
				refs.Icon.Position = UDim2.new(0.5, 0, 0.5, 0)
				refs.Name.Visible = false
				refs.Count.Visible = false
				refs.Delete.Visible = false
			else
				refs.Icon.Position = UDim2.new(0, 21, 0.5, 0)
				refs.Name.Visible = true
				local nameW = rowW - 50
				if Settings.CountsVisible and tab.Count ~= nil then
					nameW = rowW - 94
				end
				refs.Name.Size = UDim2.new(0, math.max(40, nameW), 0, SIZES.RowHeight)
				refs.Count.Visible = Settings.CountsVisible and tab.Count ~= nil
			end
		end
	end
end

local function LayoutRail(animate, excludeId)
	local y = 68
	for _, id in ipairs(State.RailOrder) do
		local refs = RailById[id]
		if refs then
			if id ~= excludeId then
				local target = UDim2.new(0.5, 0, 0, y)
				if animate then
					Utils.TweenObj(refs.Root, { Position = target }, 0.15)
				else
					Utils.CancelTweenFor(refs.Root, "Position")
					refs.Root.Position = target
				end
				y = y + 52
			end
		end
	end
end

function Tabs.RefreshResponsive()
	local camera = workspace.CurrentCamera
	if not camera or not UI.Scale then
		return
	end
	local viewport = camera.ViewportSize
	local touch = UserInputService.TouchEnabled
	State.TouchEnabled = touch
	State.CompactEffective = Settings.Compact or touch or viewport.X < 700
	SIZES.RowHeight = touch and 42 or DEFAULT_ROW_HEIGHT

	if Settings.ScaleOverride then
		UI.Scale.Scale = math.clamp(Settings.ScaleOverride, touch and 0.72 or 0.28, 1.1)
	elseif touch then
		UI.Scale.Scale = math.clamp(math.min(viewport.X / 430, viewport.Y / 780), 0.72, 1)
	else
		UI.Scale.Scale = math.clamp(math.min(viewport.X / 1240, viewport.Y / 800), 0.28, 1.05)
	end

	local rootWidth = SIZES.RootWidth
	local rootHeight = SIZES.RootHeight
	if touch then
		rootWidth = math.clamp((viewport.X - 16) / UI.Scale.Scale, 320, SIZES.RootWidth)
		rootHeight = math.clamp((viewport.Y - 24) / UI.Scale.Scale, 220, SIZES.RootHeight)
	end
	local rootSize = UDim2.new(0, rootWidth, 0, rootHeight)
	if UI.Container then
		UI.Container.Size = rootSize
	end
	if UI.Root then
		UI.Root.Size = rootSize
	end
	if UI.Shadow then
		UI.Shadow.Size = rootSize
	end

	Tabs.ApplySidebarWidth()
	Tabs.LayoutSidebar(false)
	LayoutRail(false)

	if UI.MainPanel and UI.Title and UI.Subtitle then
		local panelWidth = rootWidth - SIZES.RailWidth - EffectiveSidebarWidth() - SIZES.MainMargin * 2
		if touch then
			if UI.Breadcrumb1 then
				UI.Breadcrumb1.Visible = false
			end
			if UI.BreadcrumbSlash then
				UI.BreadcrumbSlash.Visible = false
			end
			if UI.Breadcrumb2 then
				UI.Breadcrumb2.Position = UDim2.new(0, 20, 0, 2)
				UI.Breadcrumb2.Size = UDim2.new(0, math.max(80, panelWidth - 76), 0, 42)
				UI.Breadcrumb2.TextSize = 12
			end
			UI.Title.TextSize = 24
			UI.Title.Size = UDim2.new(1, -40, 0, 34)
			UI.Subtitle.TextSize = 12
			UI.Subtitle.Position = UDim2.new(0, 20, 0, 96)
			UI.Subtitle.Size = UDim2.new(1, -40, 0, 28)
			UI.Subtitle.TextWrapped = true
		else
			if UI.Breadcrumb1 then
				UI.Breadcrumb1.Visible = true
			end
			if UI.BreadcrumbSlash then
				UI.BreadcrumbSlash.Visible = true
			end
			if UI.Breadcrumb2 then
				UI.Breadcrumb2.Position = UDim2.new(0, 212, 0, 2)
				UI.Breadcrumb2.Size = UDim2.new(0, 320, 0, 42)
				UI.Breadcrumb2.TextSize = 13
			end
			UI.Title.TextSize = 30
			UI.Title.Size = UDim2.new(0, 640, 0, 38)
			UI.Subtitle.TextSize = 14
			UI.Subtitle.Position = UDim2.new(0, 20, 0, 100)
			UI.Subtitle.Size = UDim2.new(0, 760, 0, 20)
			UI.Subtitle.TextWrapped = false
		end
	end
end

function Tabs.RefreshCountsVisibility()
	if State.CompactEffective then
		return
	end
	for _, tab in pairs(TabsById) do
		if tab.RowRefs then
			tab.RowRefs.Count.Visible = Settings.CountsVisible and tab.Count ~= nil
		end
	end
end

function Tabs.SetTabFilter(text)
	local query = string.lower(text or "")
	for _, tab in pairs(TabsById) do
		if query == "" then
			tab.Filtered = false
		else
			tab.Filtered = string.find(string.lower(tab.Name), query, 1, true) == nil
		end
	end
	Tabs.LayoutSidebar(false)
end

local function SetRowZIndex(tab, base)
	local refs = tab.RowRefs
	if not refs then
		return
	end
	refs.Root.ZIndex = base
	refs.Icon.ZIndex = base + 1
	refs.Name.ZIndex = base + 1
	refs.Count.ZIndex = base + 1
	refs.Delete.ZIndex = base + 2
	refs.DeleteIcon.ZIndex = base + 3
end

local function CreateGroupHeader(group)
	local rowW = EffectiveSidebarWidth() - SidebarRowX() * 2
	local root = Utils.CreateButton(UI.SidebarScroll, {
		Size = UDim2.new(0, rowW, 0, SIZES.GroupHeaderHeight),
		Position = UDim2.new(0, 12, 0, -400),
		Transparency = 1,
		ZIndex = 1,
	})

	local chevron = Icons.Make(root, "chevron-down", 14, PALETTE.SecondaryText, UDim2.new(0, 11, 0.5, 0), Vector2.new(0.5, 0.5), 2)

	local name = Utils.CreateLabel(root, {
		Text = group.Name,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		Color = PALETTE.SecondaryText,
		Size = UDim2.new(0, math.max(40, rowW - 30), 0, SIZES.GroupHeaderHeight),
		Position = UDim2.new(0, 22, 0, 0),
		ZIndex = 2,
	})

	root.MouseEnter:Connect(function()
		Utils.TweenObj(name, { TextColor3 = PALETTE.PrimaryText }, 0.15)
	end)
	root.MouseLeave:Connect(function()
		Utils.TweenObj(name, { TextColor3 = PALETTE.SecondaryText }, 0.15)
	end)
	root.Activated:Connect(function()
		group.Collapsed = not group.Collapsed
		Utils.TweenObj(chevron, { Rotation = group.Collapsed and -90 or 0 }, 0.18)
		Tabs.LayoutSidebar(true)
	end)

	group.HeaderRefs = { Root = root, Chevron = chevron, Name = name }
end

local function CreateTabRow(tab)
	local rowW = EffectiveSidebarWidth() - SidebarRowX() * 2
	local root = Utils.CreateButton(UI.SidebarScroll, {
		Size = UDim2.new(0, rowW, 0, SIZES.RowHeight),
		Position = UDim2.new(0, 12, 0, -400),
		Bg = PALETTE.RowActive,
		Transparency = 1,
		Corner = SIZES.CornerRow,
		CornerKind = "row",
		ZIndex = 1,
	})

	local icon = Icons.Make(root, tab.Icon, 18, PALETTE.SecondaryText, UDim2.new(0, 21, 0.5, 0), Vector2.new(0.5, 0.5), 2)

	local name = Utils.CreateLabel(root, {
		Text = tab.Name,
		Font = Enum.Font.Gotham,
		TextSize = 14,
		Color = PALETTE.TrackText,
		Size = UDim2.new(0, math.max(40, rowW - 94), 0, SIZES.RowHeight),
		Position = UDim2.new(0, 38, 0, 0),
		Truncate = true,
		ZIndex = 2,
	})

	local count = Utils.CreateLabel(root, {
		Text = tab.Count ~= nil and tostring(tab.Count) or "",
		Font = Enum.Font.Code,
		TextSize = 13,
		Color = PALETTE.SecondaryText,
		Size = UDim2.new(0, 44, 0, SIZES.RowHeight),
		Position = UDim2.new(1, -12, 0, 0),
		AnchorPoint = Vector2.new(1, 0),
		XAlignment = Enum.TextXAlignment.Right,
		ZIndex = 2,
	})
	count.Visible = tab.Count ~= nil

	local deleteBtn = Utils.CreateButton(root, {
		Size = UDim2.new(0, 24, 0, 24),
		Position = UDim2.new(1, -8, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Transparency = 1,
		Corner = 6,
		ZIndex = 3,
	})
	local deleteIcon = Icons.Make(deleteBtn, "x", 13, PALETTE.SecondaryText, UDim2.new(0.5, 0, 0.5, 0), Vector2.new(0.5, 0.5), 4)
	deleteBtn.Visible = false

	tab.RowRefs = { Root = root, Icon = icon, Name = name, Count = count, Delete = deleteBtn, DeleteIcon = deleteIcon }
	root.Activated:Connect(function()
		if State.DragState and State.DragState.TabId == tab.Id and State.DragState.Dragging then
			return
		end
		if State.ActiveTabId ~= tab.Id then
			Tabs.SelectTab(tab.Id)
		end
	end)

	local function isActive()
		return State.ActiveTabId == tab.Id
	end
	local function isDraggingThis()
		return State.DragState ~= nil and State.DragState.TabId == tab.Id and State.DragState.Dragging
	end

	root.MouseEnter:Connect(function()
		if isDraggingThis() then
			return
		end
		if not State.CompactEffective then
			deleteBtn.Visible = true
			count.Visible = false
		end
		if not isActive() then
			Utils.TweenObj(root, { BackgroundColor3 = PALETTE.Hover, BackgroundTransparency = 0 }, 0.15)
			Utils.TweenObj(icon, { ImageColor3 = PALETTE.PrimaryText }, 0.15)
			Utils.TweenObj(name, { TextColor3 = PALETTE.PrimaryText }, 0.15)
		end
	end)

	root.MouseLeave:Connect(function()
		if isDraggingThis() then
			return
		end
		if not State.CompactEffective then
			deleteBtn.Visible = false
			count.Visible = Settings.CountsVisible and tab.Count ~= nil
		end
		if not isActive() then
			Utils.TweenObj(root, { BackgroundTransparency = 1 }, 0.15)
			Utils.TweenObj(icon, { ImageColor3 = PALETTE.SecondaryText }, 0.15)
			Utils.TweenObj(name, { TextColor3 = PALETTE.TrackText }, 0.15)
		end
	end)

	deleteBtn.MouseEnter:Connect(function()
		Utils.TweenObj(deleteBtn, { BackgroundColor3 = Utils.Hex("#2A2A2A"), BackgroundTransparency = 0 }, 0.12)
		Utils.TweenObj(deleteIcon, { ImageColor3 = PALETTE.PrimaryText }, 0.12)
	end)
	deleteBtn.MouseLeave:Connect(function()
		Utils.TweenObj(deleteBtn, { BackgroundTransparency = 1 }, 0.12)
		Utils.TweenObj(deleteIcon, { ImageColor3 = PALETTE.SecondaryText }, 0.12)
	end)
	deleteBtn.Activated:Connect(function()
		Tabs.RemoveTab(tab.Id)
	end)

	root.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if not UI.SidebarScroll then
			return
		end
		local scale = UI.Scale and UI.Scale.Scale or 1
		local canvasY = ((input.Position.Y - UI.SidebarScroll.AbsolutePosition.Y) / scale)
			+ UI.SidebarScroll.CanvasPosition.Y
		State.DragState = {
			TabId = tab.Id,
			Dragging = false,
			StartMouseY = input.Position.Y,
			GrabOffset = canvasY - root.Position.Y.Offset,
			CurrentY = root.Position.Y.Offset,
		}
	end)
end

function Tabs.CreateGroup(id, name)
	if not State.Built or not id or GroupById[id] then
		warn("TabsBarGUI: call Main.Create first and use a unique group ID")
		return nil
	end
	local group = {
		Id = id,
		Name = name,
		Collapsed = false,
		TabIds = {},
		HeaderRefs = nil,
	}
	GroupById[id] = group
	table.insert(Groups, group)
	if name then
		CreateGroupHeader(group)
	end
	return id
end

local function ValidateControl(control, localIds)
	if type(control) ~= "table" or not CONTROL_TYPES[control.Type] then
		return false, "unsupported control type"
	end
	if control.Type ~= "Label" and control.Type ~= "Divider" then
		local hasCallback = type(control.Callback) == "function"
		if control.Type == "Textbox" then
			hasCallback = hasCallback or type(control.OnChanged) == "function"
		end
		if not hasCallback then
			return false, "interactive controls require Callback or OnChanged"
		end
	end
	if control.Id then
		if localIds[control.Id] or State.ControlRefs[control.Id] then
			return false, "control IDs must be unique"
		end
		localIds[control.Id] = true
	end
	return true
end

local function ValidateSectionDefinitions(sections, knownIds)
	if sections == nil then
		return true
	end
	if type(sections) ~= "table" then
		return false, "Sections must be an array"
	end
	local localIds = knownIds or {}
	local localSectionIds = {}
	for _, section in ipairs(sections) do
		if type(section) ~= "table" or type(section.Title) ~= "string" or section.Title == "" then
			return false, "each Section requires a title"
		end
		if section.Id then
			if State.SectionById[section.Id] or localSectionIds[section.Id] then
				return false, "section IDs must be unique"
			end
			localSectionIds[section.Id] = true
		end
		if section.Controls ~= nil and type(section.Controls) ~= "table" then
			return false, "Section.Controls must be an array"
		end
		for _, control in ipairs(section.Controls or {}) do
			local valid, reason = ValidateControl(control, localIds)
			if not valid then
				return false, reason
			end
		end
	end
	return true
end

function Tabs.AddTab(groupId, def)
	local group = GroupById[groupId]
	if not group then
		return nil
	end
	def = def or {}

	local id = def.Id or Utils.NextId("tab")
	if TabsById[id] then
		return nil
	end

	local tab = {
		Id = id,
		Name = def.Name or "Untitled",
		Icon = def.Icon,
		Count = def.Count,
		GroupId = groupId,
		SectionsData = def.Sections or {},
		PageTitle = def.Title,
		PageSubtitle = def.Subtitle or "",
		Filtered = false,
		RowRefs = nil,
		ControlRefs = {},
		PageRefs = nil,
		SectionRecords = {},
	}

	if type(tab.Name) ~= "string" or tab.Name == "" or tab.Icon == nil then
		warn("TabsBarGUI: AddTab requires a name and icon")
		return nil
	end
	local valid, reason = ValidateSectionDefinitions(tab.SectionsData)
	if not valid then
		warn("TabsBarGUI: " .. reason)
		return nil
	end

	TabsById[id] = tab
	table.insert(group.TabIds, id)

	CreateTabRow(tab)
	Pages.CreatePageForTab(tab)
	Tabs.ApplySidebarWidth()
	Tabs.LayoutSidebar(false)

	if not def.Instant then
		local y = tab.RowRefs.Root.Position.Y.Offset
		tab.RowRefs.Root.Position = UDim2.new(0, SidebarRowX() - 18, 0, y)
		Utils.TweenObj(tab.RowRefs.Root, { Position = UDim2.new(0, SidebarRowX(), 0, y) }, 0.25)
	end
	if not State.ActiveTabId then
		Tabs.SelectTab(id, true)
	end

	return id
end

function Tabs.AddSection(tabId, definition)
	local tab = TabsById[tabId]
	if not tab or type(definition) ~= "table" then
		return nil
	end
	local valid, reason = ValidateSectionDefinitions({ definition })
	if not valid then
		warn("TabsBarGUI: " .. reason)
		return nil
	end
	local controls = definition.Controls or {}
	local section = Pages.AddSection(tab, definition)
	if not section then
		return nil
	end
	table.insert(tab.SectionsData, definition)
	for _, control in ipairs(controls) do
		local refs = Pages.AddControl(section, control)
		if not refs then
			Pages.RemoveSection(tab, section.Id)
			table.remove(tab.SectionsData, #tab.SectionsData)
			return nil
		end
	end
	return section.Id
end

function Tabs.AddControl(tabId, sectionId, definition)
	local tab = TabsById[tabId]
	local section = State.SectionById[sectionId]
	if not tab or not section or section.Tab ~= tab then
		return nil
	end
	local valid, reason = ValidateControl(definition, {})
	if not valid then
		warn("TabsBarGUI: " .. reason)
		return nil
	end
	return Pages.AddControl(section, definition)
end

function Tabs.RemoveControl(tabId, sectionId, controlId)
	local tab = TabsById[tabId]
	local section = State.SectionById[sectionId]
	if not tab or not section or section.Tab ~= tab then
		return false
	end
	return Pages.RemoveControl(section, controlId)
end

function Tabs.RemoveSection(tabId, sectionId)
	local tab = TabsById[tabId]
	local section = State.SectionById[sectionId]
	if not tab or not section or section.Tab ~= tab then
		return false
	end
	local removed = Pages.RemoveSection(tab, sectionId)
	if removed then
		for index, definition in ipairs(tab.SectionsData) do
			if definition.Id == sectionId then
				table.remove(tab.SectionsData, index)
				break
			end
		end
	end
	return removed
end

local function FadeAndDestroy(obj)
	local targetPos = obj.Position + UDim2.new(0, 12, 0, 0)
	local mainTween = Utils.TweenObj(obj, { BackgroundTransparency = 1, Position = targetPos }, 0.18)
	for _, descendant in ipairs(obj:GetDescendants()) do
		if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
			Utils.TweenObj(descendant, { TextTransparency = 1 }, 0.18)
		end
		if descendant:IsA("ImageLabel") then
			Utils.TweenObj(descendant, { ImageTransparency = 1 }, 0.18)
		end
	end
	mainTween.Completed:Connect(function()
		obj:Destroy()
	end)
end

function Tabs.RemoveTab(tabId)
	local tab = TabsById[tabId]
	if not tab then
		return
	end
	local group = GroupById[tab.GroupId]

	if group then
		for i, id in ipairs(group.TabIds) do
			if id == tabId then
				table.remove(group.TabIds, i)
				break
			end
		end
	end

	local wasActive = State.ActiveTabId == tabId

	if tab.RowRefs then
		FadeAndDestroy(tab.RowRefs.Root)
	end
	for index = #tab.SectionRecords, 1, -1 do
		Pages.RemoveSection(tab, tab.SectionRecords[index].Id)
	end
	if PagesByTabId[tabId] then
		PagesByTabId[tabId]:Destroy()
		PagesByTabId[tabId] = nil
	end
	if tab.ControlRefs then
		for controlId in pairs(tab.ControlRefs) do
			State.ControlRefs[controlId] = nil
		end
	end
	TabsById[tabId] = nil
	for railId, refs in pairs(RailById) do
		if refs.TabId == tabId then
			refs.Root:Destroy()
			RailById[railId] = nil
			for index, registeredId in ipairs(State.RailOrder) do
				if registeredId == railId then
					table.remove(State.RailOrder, index)
					break
				end
			end
			for index, def in ipairs(State.RailDefinitions) do
				if def.Id == railId then
					table.remove(State.RailDefinitions, index)
					break
				end
			end
			if State.SelectedRailId == railId then
				State.SelectedRailId = nil
			end
		end
	end
	LayoutRail(false)

	Tabs.LayoutSidebar(true)

	if wasActive then
		local replacement = nil
		if group and #group.TabIds > 0 then
			replacement = group.TabIds[1]
		else
			for _, g in ipairs(Groups) do
				if #g.TabIds > 0 then
					replacement = g.TabIds[1]
					break
				end
			end
		end
		if replacement then
			Tabs.SelectTab(replacement)
		else
			State.ActiveTabId = nil
			UI.Breadcrumb2.Text = "—"
			UI.Title.Text = "No tabs"
			UI.Subtitle.Text = "This group is empty."
		end
	end
end

function Tabs.RenameTab(tabId, newName)
	local tab = TabsById[tabId]
	if not tab then
		return
	end
	tab.Name = newName
	if tab.RowRefs then
		tab.RowRefs.Name.Text = newName
	end
	tab.PageTitle = newName
	if State.ActiveTabId == tabId then
		UI.Breadcrumb2.Text = tab.PageTitle or newName
		UI.Title.Text = tab.PageTitle or newName
	end
end

function Tabs.SetTabCount(tabId, count)
	local tab = TabsById[tabId]
	if not tab or not tab.RowRefs then
		return
	end
	tab.Count = count
	tab.RowRefs.Count.Text = count ~= nil and tostring(count) or ""
	tab.RowRefs.Count.Visible = count ~= nil and Settings.CountsVisible and not State.CompactEffective
end

function Tabs.MoveTab(tabId, newIndex)
	local tab = TabsById[tabId]
	local group = tab and GroupById[tab.GroupId]
	if not group then
		return
	end
	local currentIndex = nil
	for i, id in ipairs(group.TabIds) do
		if id == tabId then
			currentIndex = i
			break
		end
	end
	if not currentIndex then
		return
	end
	newIndex = math.clamp(newIndex, 1, #group.TabIds)
	table.remove(group.TabIds, currentIndex)
	table.insert(group.TabIds, newIndex, tabId)
	Tabs.LayoutSidebar(true)
end

local function SetHeaderForTab(tab, instant)
	local title = tab.PageTitle or tab.Name
	local subtitle = tab.PageSubtitle or ""

	local function apply()
		UI.Breadcrumb2.Text = title
		UI.Title.Text = title
		UI.Subtitle.Text = subtitle
	end

	if instant then
		apply()
		return
	end

	State.HeaderToken = State.HeaderToken + 1
	local token = State.HeaderToken
	local labels = { UI.Breadcrumb2, UI.Title, UI.Subtitle }
	for _, label in ipairs(labels) do
		Utils.TweenObj(label, { TextTransparency = 1 }, 0.12)
	end
	task.delay(0.12, function()
		if token ~= State.HeaderToken then
			return
		end
		apply()
		for _, label in ipairs(labels) do
			Utils.TweenObj(label, { TextTransparency = 0 }, 0.18)
		end
	end)
end

local function RefreshRailStyles(instant)
	for id, refs in pairs(RailById) do
		local selected = State.SelectedRailId == id
		if instant then
			if selected then
				refs.Root.BackgroundColor3 = PALETTE.Selected
				refs.Root.BackgroundTransparency = 0
				refs.Icon.ImageColor3 = PALETTE.PrimaryText
			else
				refs.Root.BackgroundTransparency = 1
				refs.Icon.ImageColor3 = PALETTE.SecondaryText
			end
		else
			if selected then
				Utils.TweenObj(refs.Root, { BackgroundColor3 = PALETTE.Selected, BackgroundTransparency = 0 }, 0.18)
				Utils.TweenObj(refs.Icon, { ImageColor3 = PALETTE.PrimaryText }, 0.18)
			else
				Utils.TweenObj(refs.Root, { BackgroundTransparency = 1 }, 0.18)
				Utils.TweenObj(refs.Icon, { ImageColor3 = PALETTE.SecondaryText }, 0.18)
			end
		end
	end
end

function Tabs.SelectTab(tabId, instant)
	local tab = TabsById[tabId]
	if not tab then
		return
	end
	State.ActiveTabId = tabId
	State.SelectedRailId = nil
	if tab.Filtered then
		Tabs.SetTabFilter("")
	end
	local group = GroupById[tab.GroupId]
	if group and group.Collapsed then
		group.Collapsed = false
		if group.HeaderRefs then
			Utils.TweenObj(group.HeaderRefs.Chevron, { Rotation = 0 }, 0.18)
		end
		Tabs.LayoutSidebar(true)
	end

	for railId, refs in pairs(RailById) do
		if refs.TabId == tabId then
			State.SelectedRailId = railId
			break
		end
	end
	RefreshRailStyles(instant)

	for id, t in pairs(TabsById) do
		if t.RowRefs then
			Tabs.RefreshRowStyle(t, id == tabId)
		end
	end

	SetHeaderForTab(tab, instant)

	for id, page in pairs(PagesByTabId) do
		page.Visible = id == tabId
	end

	local page = PagesByTabId[tabId]
	if page then
		if instant then
			page.Position = UDim2.new(0, 0, 0, 0)
		else
			page.Position = UDim2.new(0, 0, 0, 12)
			Utils.TweenObj(page, { Position = UDim2.new(0, 0, 0, 0) }, 0.28)
		end
	end
end

function Tabs.SelectRailItem(railId, instant)
	local refs = RailById[railId]
	if not refs then
		return
	end
	State.SelectedRailId = railId
	RefreshRailStyles(instant)
	Tabs.SetRailBadge(railId, nil)
	if refs.TabId and State.ActiveTabId ~= refs.TabId then
		Tabs.SelectTab(refs.TabId, instant)
	end
end

function Tabs.SetRailBadge(railId, text)
	local refs = RailById[railId]
	if not refs or not refs.Badge then
		return
	end
	if text == nil or text == "" then
		refs.Badge.Visible = false
	else
		refs.BadgeLabel.Text = tostring(text)
		refs.Badge.Visible = true
	end
end

function Tabs.AddRailItem(def)
	if type(def) ~= "table" or not def.Id or not def.Icon or not def.TabId or not TabsById[def.TabId] then
		return false
	end
	if RailById[def.Id] then
		return false
	end
	State.RailDefinitions = State.RailDefinitions or {}
	for _, registered in ipairs(State.RailDefinitions) do
		if registered.Id == def.Id then
			return false
		end
	end
	table.insert(State.RailDefinitions, def)
	if State.Built then
		Tabs.BuildRailItems({ def })
	end
	return true
end

function Tabs.BuildRailItems(items)
	items = items or {}
	for _, itemDef in ipairs(items) do
		if not itemDef.Bottom and not table.find(State.RailOrder, itemDef.Id) then
			table.insert(State.RailOrder, itemDef.Id)
		end
	end

	for _, itemDef in ipairs(items) do
		if not RailById[itemDef.Id] then
		local button = Utils.CreateButton(UI.Rail, {
			Size = UDim2.new(0, 44, 0, 44),
			Transparency = 1,
			Corner = 12,
			CornerKind = "row",
			ZIndex = 1,
		})
		button.AnchorPoint = Vector2.new(0.5, 0)

		local icon = Icons.Make(button, itemDef.Icon, 22, PALETTE.SecondaryText, UDim2.new(0.5, 0, 0.5, 0), Vector2.new(0.5, 0.5), 2)

		local badge = nil
		local badgeLabel = nil
		if itemDef.Badge then
			badge = Instance.new("Frame")
			badge.Name = "Badge"
			badge.AnchorPoint = Vector2.new(1, 0)
			badge.Position = UDim2.new(1, -3, 0, -3)
			badge.Size = UDim2.new(0, 18, 0, 18)
			badge.BackgroundColor3 = PALETTE.Accent
			badge.BorderSizePixel = 0
			badge.ZIndex = 3
			Utils.AddCorner(badge, 9)
			Utils.RegisterAccent(badge, "bg")

			badgeLabel = Utils.CreateLabel(badge, {
				Text = itemDef.Badge,
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				Color = PALETTE.BadgeText,
				Size = UDim2.new(1, 0, 1, 0),
				XAlignment = Enum.TextXAlignment.Center,
				ZIndex = 4,
			})
			badge.Parent = button
		end

		if itemDef.Bottom then
			button.AnchorPoint = Vector2.new(0.5, 1)
			button.Position = UDim2.new(0.5, 0, 1, -16)
		end

		RailById[itemDef.Id] = { Root = button, Icon = icon, Badge = badge, BadgeLabel = badgeLabel, TabId = itemDef.TabId }

		local railId = itemDef.Id
		local isBottom = itemDef.Bottom and true or false

		button.MouseEnter:Connect(function()
			if State.SelectedRailId ~= railId then
				Utils.TweenObj(button, { BackgroundColor3 = PALETTE.Hover, BackgroundTransparency = 0 }, 0.15)
			end
		end)
		button.MouseLeave:Connect(function()
			if State.SelectedRailId ~= railId then
				Utils.TweenObj(button, { BackgroundTransparency = 1 }, 0.15)
			end
		end)
		button.Activated:Connect(function()
			if State.LastRailDragEnd and os.clock() - State.LastRailDragEnd < 0.15 then
				return
			end
			Tabs.SelectRailItem(railId)
		end)

		if not isBottom then
			button.InputBegan:Connect(function(input)
				if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
					return
				end
				State.RailDragState = {
					Id = railId,
					Dragging = false,
					StartMouseY = input.Position.Y,
					StartTopY = button.Position.Y.Offset,
					CurrentY = button.Position.Y.Offset,
				}
			end)
		end
		end
	end

	LayoutRail(false)
end

local function FinishRailDrag(drag)
	local refs = RailById[drag.Id]
	if not refs then
		return
	end
	local centerY = (drag.CurrentY or refs.Root.Position.Y.Offset) + 22

	for i, id in ipairs(State.RailOrder) do
		if id == drag.Id then
			table.remove(State.RailOrder, i)
			break
		end
	end

	local insertPos = 1
	for i in ipairs(State.RailOrder) do
		local center = 68 + (i - 1) * 52 + 22
		if centerY > center then
			insertPos = i + 1
		else
			break
		end
	end

	table.insert(State.RailOrder, insertPos, drag.Id)
	refs.Root.ZIndex = 1
	refs.Icon.ZIndex = 2
	LayoutRail(true)
	State.LastRailDragEnd = os.clock()
end

local function FinishDrag(tab, draggedCenterY)
	local group = GroupById[tab.GroupId]
	if not group then
		return
	end

	for i, id in ipairs(group.TabIds) do
		if id == tab.Id then
			table.remove(group.TabIds, i)
			break
		end
	end

	local y = 8
	for _, g in ipairs(Groups) do
		if g.Id == group.Id then
			if g.HeaderRefs then
				y = y + SIZES.GroupHeaderHeight + 4
			end
			break
		else
			if g.HeaderRefs then
				y = y + SIZES.GroupHeaderHeight + 4
			end
			if not g.Collapsed then
				local visibleCount = 0
				for _, tid in ipairs(g.TabIds) do
					local t = TabsById[tid]
					if t and not t.Filtered then
						visibleCount = visibleCount + 1
					end
				end
				y = y + (visibleCount * (SIZES.RowHeight + SIZES.RowGap))
			end
		end
	end

	local visible = {}
	for _, id in ipairs(group.TabIds) do
		local t = TabsById[id]
		if t and not t.Filtered then
			table.insert(visible, id)
		end
	end

	local insertPos = 1
	for i in ipairs(visible) do
		local center = y + (i - 1) * (SIZES.RowHeight + SIZES.RowGap) + SIZES.RowHeight / 2
		if draggedCenterY > center then
			insertPos = i + 1
		else
			break
		end
	end

	if insertPos > #visible then
		table.insert(group.TabIds, tab.Id)
	else
		local targetId = visible[insertPos]
		for i, id in ipairs(group.TabIds) do
			if id == targetId then
				table.insert(group.TabIds, i, tab.Id)
				break
			end
		end
	end
end

function Tabs.HandleInputChanged(input)
	if State.RailDragState then
		local drag = State.RailDragState
		local refs = RailById[drag.Id]
		if not refs then
			State.RailDragState = nil
			return true
		end
		local mouseY = input.Position.Y
		if not drag.Dragging then
			if math.abs(mouseY - drag.StartMouseY) < 6 then
				return true
			end
			drag.Dragging = true
			refs.Root.ZIndex = 10
			refs.Icon.ZIndex = 11
			Utils.TweenObj(refs.Root, { BackgroundColor3 = PALETTE.Selected, BackgroundTransparency = 0 }, 0.15)
		end
		local scale = UI.Scale and UI.Scale.Scale or 1
		local minY = 68
		local maxY = 68 + (#State.RailOrder - 1) * 52
		local newY = math.clamp(drag.StartTopY + (mouseY - drag.StartMouseY) / scale, minY, maxY)
		refs.Root.Position = UDim2.new(0.5, 0, 0, newY)
		drag.CurrentY = newY
		LayoutRail(true, drag.Id)
		return true
	end

	if not State.DragState then
		return false
	end
	local tab = TabsById[State.DragState.TabId]
	if not tab or not tab.RowRefs or not UI.SidebarScroll then
		State.DragState = nil
		return false
	end

	local mouseY = input.Position.Y

	if not State.DragState.Dragging then
		if math.abs(mouseY - State.DragState.StartMouseY) < 6 then
			return false
		end
		State.DragState.Dragging = true
		SetRowZIndex(tab, 10)
		Utils.TweenObj(tab.RowRefs.Root, { BackgroundColor3 = PALETTE.Selected, BackgroundTransparency = 0 }, 0.15)
	end

	local scale = UI.Scale and UI.Scale.Scale or 1
	local canvasY = ((mouseY - UI.SidebarScroll.AbsolutePosition.Y) / scale)
		+ UI.SidebarScroll.CanvasPosition.Y
	local newY = canvasY - State.DragState.GrabOffset

	tab.RowRefs.Root.Position = UDim2.new(0, SidebarRowX(), 0, newY)
	State.DragState.CurrentY = newY

	Tabs.LayoutSidebar(true, tab.Id, 0.12)
	return true
end

function Tabs.HandleInputEnded(input)
	if input.UserInputType ~= Enum.UserInputType.MouseButton1
		and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end

	if State.RailDragState then
		local drag = State.RailDragState
		State.RailDragState = nil
		if drag.Dragging then
			FinishRailDrag(drag)
		end
		return
	end

	if not State.DragState then
		return
	end

	local state = State.DragState
	State.DragState = nil

	local tab = TabsById[state.TabId]
	if not tab or not tab.RowRefs then
		return
	end

	if state.Dragging then
		SetRowZIndex(tab, 1)
		local centerY = (state.CurrentY or tab.RowRefs.Root.Position.Y.Offset) + SIZES.RowHeight / 2
		FinishDrag(tab, centerY)
		Tabs.LayoutSidebar(true)
		Tabs.RefreshRowStyle(tab, State.ActiveTabId == tab.Id)
	else
		Tabs.SelectTab(tab.Id)
	end
end

return Tabs
