local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local function Hex(code)
	local r = tonumber(string.sub(code, 2, 3), 16) or 0
	local g = tonumber(string.sub(code, 4, 5), 16) or 0
	local b = tonumber(string.sub(code, 6, 7), 16) or 0
	return Color3.fromRGB(r, g, b)
end

local DEFAULT_ACCENT = Hex("#FFB52E")

local PALETTE = {
	Background = Hex("#080808"),
	Sidebar = Hex("#090909"),
	Rail = Hex("#090909"),
	MainPanel = Hex("#111111"),
	Card = Hex("#202020"),
	Selected = Hex("#303030"),
	PrimaryText = Hex("#F2F2F2"),
	SecondaryText = Hex("#858585"),
	Accent = Hex("#FFB52E"),
	Border = Hex("#242424"),
	OuterBorder = Hex("#2E2E2E"),
	CardBorder = Hex("#2A2A2A"),
	Divider = Hex("#1F1F1F"),
	BorderSoft = Hex("#1C1C1C"),
	Hover = Hex("#161616"),
	CardHover = Hex("#262626"),
	CardBorderHover = Hex("#343434"),
	RowActive = Hex("#1E1E1E"),
	ColumnBg = Hex("#0E0E0E"),
	SectionBg = Hex("#131313"),
	SegmentEmpty = Hex("#383838"),
	TrackText = Hex("#BDBDBD"),
	MutedIcon = Hex("#555555"),
	ToggleOff = Hex("#2A2A2A"),
	KnobOff = Hex("#9A9A9A"),
	InputBg = Hex("#1A1A1A"),
	DangerBg = Hex("#2A1717"),
	DangerText = Hex("#FF7A7A"),
	DangerBorder = Hex("#4A2323"),
	White = Color3.fromRGB(255, 255, 255),
	LogoHover = Hex("#E8E8E8"),
	BadgeText = Hex("#201503"),
}

local SIZES = {
	RootWidth = 1180,
	RootHeight = 740,
	RailWidth = 56,
	SidebarWidth = 230,
	MainMargin = 10,
	RowHeight = 34,
	RowGap = 3,
	GroupHeaderHeight = 30,
	ColumnWidth = 300,
	CardHeight = 80,
	CornerRoot = 18,
	CornerMain = 14,
	CornerCard = 12,
	CornerRow = 8,
}

local Settings = {
	Animations = true,
	CountsVisible = true,
	CardHover = true,
	Compact = false,
	SidebarWidth = 230,
	ToggleKey = nil,
	ScaleOverride = nil,
}

local UI = {}
local Groups = {}
local GroupById = {}
local TabsById = {}
local PagesByTabId = {}
local RailById = {}
local ControlRefs = {}
local AccentRegistry = {}
local CornerRegistry = {}
local ActiveTweens = {}

local ActiveTabId = nil
local SelectedRailId = nil
local DragState = nil
local SliderDrag = nil
local ListeningBind = nil
local OpenPopup = nil
local HeaderToken = 0
local CompactEffective = false

local IdCounter = 0
local NewTabCounter = 0

local function NextId(prefix)
	IdCounter = IdCounter + 1
	return prefix .. "-" .. IdCounter
end

local LayoutSidebar, SelectTab, AddTab, RemoveTab, RefreshRowStyle
local UpdateSummaryCounts, CreatePageForTab, SelectRailItem, SetRailBadge
local RefreshResponsive, ApplySidebarWidth, RefreshCountsVisibility
local SetTabFilter, ResetSettings, SetControlById

local function CancelTweenFor(obj, prop)
	local perObj = ActiveTweens[obj]
	if perObj and perObj[prop] then
		perObj[prop]:Cancel()
		perObj[prop] = nil
	end
end

local function TweenObj(obj, props, duration, style, direction)
	local perObj = ActiveTweens[obj]
	if not perObj then
		perObj = {}
		ActiveTweens[obj] = perObj
	end
	for prop in pairs(props) do
		if perObj[prop] then
			perObj[prop]:Cancel()
			perObj[prop] = nil
		end
	end
	if not Settings.Animations then
		for prop, value in pairs(props) do
			obj[prop] = value
		end
		local fake = {}
		fake.Completed = { Connect = function(_, fn) fn(fake) end }
		fake.Play = function() end
		fake.Cancel = function() end
		return fake
	end
	local tween = TweenService:Create(
		obj,
		TweenInfo.new(duration or 0.2, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out),
		props
	)
	for prop in pairs(props) do
		perObj[prop] = tween
	end
	tween.Completed:Connect(function()
		for prop, active in pairs(perObj) do
			if active == tween then
				perObj[prop] = nil
			end
		end
	end)
	tween:Play()
	return tween
end

local function Shade(color, amount)
	if amount >= 0 then
		return Color3.new(
			math.min(1, color.R + (1 - color.R) * amount),
			math.min(1, color.G + (1 - color.G) * amount),
			math.min(1, color.B + (1 - color.B) * amount)
		)
	end
	local f = 1 + amount
	return Color3.new(color.R * f, color.G * f, color.B * f)
end

local function AddCorner(obj, radius, kind)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = obj
	if kind then
		table.insert(CornerRegistry, { Corner = corner, Kind = kind })
	end
	return corner
end

local function SetCornerRadius(kind, radius)
	for _, entry in ipairs(CornerRegistry) do
		if entry.Kind == kind then
			pcall(function()
				entry.Corner.CornerRadius = UDim.new(0, radius)
			end)
		end
	end
end

local function AddStroke(obj, color, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = obj
	return stroke
end

local function AddPadding(obj, left, top, right, bottom)
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, left)
	padding.PaddingTop = UDim.new(0, top)
	padding.PaddingRight = UDim.new(0, right)
	padding.PaddingBottom = UDim.new(0, bottom)
	padding.Parent = obj
	return padding
end

local function CreateLabel(parent, o)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Text = o.Text or ""
	label.TextSize = o.TextSize or 14
	label.Font = o.Font or Enum.Font.Gotham
	label.TextColor3 = o.Color or PALETTE.PrimaryText
	label.TextXAlignment = o.XAlignment or Enum.TextXAlignment.Left
	label.TextYAlignment = o.YAlignment or Enum.TextYAlignment.Center
	if o.Truncate then
		label.TextTruncate = Enum.TextTruncate.AtEnd
	end
	if o.Wrapped then
		label.TextWrapped = true
	end
	if o.Position then
		label.Position = o.Position
	end
	if o.AnchorPoint then
		label.AnchorPoint = o.AnchorPoint
	end
	label.Size = o.Size or UDim2.new(0, 200, 0, 20)
	label.ZIndex = o.ZIndex or 2
	label.Parent = parent
	return label
end

local function CreateButton(parent, o)
	local button = Instance.new("TextButton")
	button.AutoButtonColor = false
	button.BorderSizePixel = 0
	button.BackgroundColor3 = o.Bg or PALETTE.Hover
	button.BackgroundTransparency = o.Transparency or 0
	button.Text = o.Text or ""
	button.TextSize = o.TextSize or 14
	button.Font = o.Font or Enum.Font.Gotham
	button.TextColor3 = o.Color or PALETTE.PrimaryText
	button.TextXAlignment = o.XAlignment or Enum.TextXAlignment.Center
	button.TextYAlignment = o.YAlignment or Enum.TextYAlignment.Center
	if o.Position then
		button.Position = o.Position
	end
	if o.AnchorPoint then
		button.AnchorPoint = o.AnchorPoint
	end
	button.Size = o.Size or UDim2.new(0, 100, 0, 36)
	button.ZIndex = o.ZIndex or 1
	if o.Corner then
		AddCorner(button, o.Corner, o.CornerKind)
	end
	button.Parent = parent
	return button
end

local function FormatTime(totalSeconds)
	local minutes = math.floor(totalSeconds / 60)
	local seconds = totalSeconds % 60
	return string.format("%02d:%02d", minutes, seconds)
end

local function RegisterAccent(obj, kind)
	table.insert(AccentRegistry, { Obj = obj, Kind = kind })
end

local function SetAccent(color)
	PALETTE.Accent = color
	for _, entry in ipairs(AccentRegistry) do
		local obj = entry.Obj
		pcall(function()
			if entry.Kind == "bg" then
				obj.BackgroundColor3 = color
			elseif entry.Kind == "text" then
				obj.TextColor3 = color
			elseif entry.Kind == "stroke" then
				obj.Color = color
			end
		end)
	end
	for _, refs in pairs(ControlRefs) do
		if refs.Type == "Toggle" and refs.Refresh then
			refs.Refresh()
		end
	end
end

local function EffectiveSidebarWidth()
	return CompactEffective and 64 or Settings.SidebarWidth
end

local function SidebarRowX()
	return CompactEffective and 8 or 12
end

function LayoutSidebar(animate, excludeTabId, duration)
	if not UI.SidebarScroll then
		return 0
	end
	local dur = duration or 0.2
	local rowX = SidebarRowX()
	local y = 8

	local function place(obj, target)
		if animate then
			TweenObj(obj, { Position = target }, dur)
		else
			CancelTweenFor(obj, "Position")
			obj.Position = target
		end
	end

	for _, group in ipairs(Groups) do
		if group.HeaderRefs then
			place(group.HeaderRefs.Root, UDim2.new(0, rowX, 0, y))
			y = y + SIZES.GroupHeaderHeight + 4
		end

		if not group.Collapsed then
			for _, tabId in ipairs(group.TabIds) do
				local tab = TabsById[tabId]
				if tab and tab.RowRefs and tabId ~= excludeTabId and not tab.Filtered then
					place(tab.RowRefs.Root, UDim2.new(0, rowX, 0, y))
					y = y + SIZES.RowHeight + SIZES.RowGap
				end
			end
			if group.AddRefs then
				place(group.AddRefs.Root, UDim2.new(0, rowX, 0, y))
				y = y + SIZES.RowHeight + SIZES.RowGap
			end
		end
	end

	UI.SidebarScroll.CanvasSize = UDim2.new(0, 0, 0, y + 16)
	return y
end

function RefreshRowStyle(tab, isActive)
	local refs = tab.RowRefs
	if not refs then
		return
	end
	if isActive then
		TweenObj(refs.Root, { BackgroundColor3 = PALETTE.RowActive, BackgroundTransparency = 0 }, 0.18)
		TweenObj(refs.Icon, { TextColor3 = PALETTE.PrimaryText }, 0.18)
		TweenObj(refs.Name, { TextColor3 = PALETTE.PrimaryText }, 0.18)
		TweenObj(refs.Count, { TextColor3 = PALETTE.TrackText }, 0.18)
	else
		TweenObj(refs.Root, { BackgroundTransparency = 1 }, 0.18)
		TweenObj(refs.Icon, { TextColor3 = PALETTE.SecondaryText }, 0.18)
		TweenObj(refs.Name, { TextColor3 = PALETTE.TrackText }, 0.18)
		TweenObj(refs.Count, { TextColor3 = PALETTE.SecondaryText }, 0.18)
	end
end

function UpdateSummaryCounts()
	local allTab = TabsById["all"]
	local statusGroup = GroupById["status"]
	if allTab and statusGroup and allTab.RowRefs then
		local sum = 0
		for _, id in ipairs(statusGroup.TabIds) do
			local t = TabsById[id]
			if t and t.Count then
				sum = sum + t.Count
			end
		end
		allTab.Count = sum
		allTab.RowRefs.Count.Text = tostring(sum)
	end
end

function ApplySidebarWidth()
	if not UI.Sidebar then
		return
	end
	local width = EffectiveSidebarWidth()
	local rowX = SidebarRowX()
	local rowW = width - rowX * 2

	UI.Sidebar.Size = UDim2.new(0, width, 1, 0)
	local mainX = SIZES.RailWidth + width + SIZES.MainMargin
	UI.MainPanel.Position = UDim2.new(0, mainX, 0, SIZES.MainMargin)
	UI.MainPanel.Size = UDim2.new(1, -(mainX + SIZES.MainMargin), 1, -(SIZES.MainMargin * 2))

	if UI.CasesLabel then
		UI.CasesLabel.Visible = not CompactEffective
	end

	for _, group in ipairs(Groups) do
		if group.HeaderRefs then
			group.HeaderRefs.Root.Size = UDim2.new(0, rowW, 0, SIZES.GroupHeaderHeight)
			group.HeaderRefs.Name.Visible = not CompactEffective
			if CompactEffective then
				group.HeaderRefs.Chevron.Position = UDim2.new(0.5, -9, 0, 0)
			else
				group.HeaderRefs.Chevron.Position = UDim2.new(0, 2, 0, 0)
			end
		end
		if group.AddRefs then
			group.AddRefs.Root.Size = UDim2.new(0, rowW, 0, SIZES.RowHeight)
			group.AddRefs.Name.Visible = not CompactEffective
			if CompactEffective then
				group.AddRefs.Icon.Position = UDim2.new(0.5, -11, 0, 0)
			else
				group.AddRefs.Icon.Position = UDim2.new(0, 10, 0, 0)
			end
		end
	end

	for _, tab in pairs(TabsById) do
		local refs = tab.RowRefs
		if refs then
			refs.Root.Size = UDim2.new(0, rowW, 0, SIZES.RowHeight)
			if CompactEffective then
				refs.Icon.Position = UDim2.new(0.5, -11, 0, 0)
				refs.Name.Visible = false
				refs.Count.Visible = false
				refs.Delete.Visible = false
			else
				refs.Icon.Position = UDim2.new(0, 10, 0, 0)
				refs.Name.Visible = true
				refs.Count.Visible = Settings.CountsVisible and tab.Count ~= nil
			end
		end
	end
end

function RefreshResponsive()
	local camera = workspace.CurrentCamera
	if not camera or not UI.Scale then
		return
	end
	local viewport = camera.ViewportSize
	CompactEffective = Settings.Compact or viewport.X < 700
	if not Settings.ScaleOverride then
		UI.Scale.Scale = math.clamp(math.min(viewport.X / 1240, viewport.Y / 800), 0.28, 1.05)
	end
	ApplySidebarWidth()
	LayoutSidebar(false)
end

function RefreshCountsVisibility()
	if CompactEffective then
		return
	end
	for _, tab in pairs(TabsById) do
		if tab.RowRefs then
			tab.RowRefs.Count.Visible = Settings.CountsVisible and tab.Count ~= nil
		end
	end
end

function SetTabFilter(text)
	local query = string.lower(text or "")
	for _, tab in pairs(TabsById) do
		if query == "" then
			tab.Filtered = false
		else
			tab.Filtered = string.find(string.lower(tab.Name), query, 1, true) == nil
		end
		if tab.RowRefs then
			tab.RowRefs.Root.Visible = not tab.Filtered
		end
	end
	LayoutSidebar(false)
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
end

local function CreateGroupHeader(group)
	local rowW = EffectiveSidebarWidth() - SidebarRowX() * 2
	local root = CreateButton(UI.SidebarScroll, {
		Size = UDim2.new(0, rowW, 0, SIZES.GroupHeaderHeight),
		Position = UDim2.new(0, 12, 0, -400),
		Transparency = 1,
		ZIndex = 1,
	})

	local chevron = CreateLabel(root, {
		Text = "▾",
		Font = Enum.Font.Arial,
		TextSize = 11,
		Color = PALETTE.SecondaryText,
		Size = UDim2.new(0, 18, 0, SIZES.GroupHeaderHeight),
		Position = UDim2.new(0, 2, 0, 0),
		XAlignment = Enum.TextXAlignment.Center,
		ZIndex = 2,
	})

	local name = CreateLabel(root, {
		Text = group.Name,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		Color = PALETTE.SecondaryText,
		Size = UDim2.new(0, 170, 0, SIZES.GroupHeaderHeight),
		Position = UDim2.new(0, 22, 0, 0),
		ZIndex = 2,
	})

	root.MouseEnter:Connect(function()
		TweenObj(name, { TextColor3 = PALETTE.PrimaryText }, 0.15)
	end)
	root.MouseLeave:Connect(function()
		TweenObj(name, { TextColor3 = PALETTE.SecondaryText }, 0.15)
	end)
	root.Activated:Connect(function()
		group.Collapsed = not group.Collapsed
		TweenObj(chevron, { Rotation = group.Collapsed and -90 or 0 }, 0.18)
		LayoutSidebar(true)
	end)

	group.HeaderRefs = { Root = root, Chevron = chevron, Name = name }
end

local function CreateAddRow(group)
	local rowW = EffectiveSidebarWidth() - SidebarRowX() * 2
	local root = CreateButton(UI.SidebarScroll, {
		Size = UDim2.new(0, rowW, 0, SIZES.RowHeight),
		Position = UDim2.new(0, 12, 0, -400),
		Transparency = 1,
		Corner = SIZES.CornerRow,
		CornerKind = "row",
		ZIndex = 1,
	})

	local icon = CreateLabel(root, {
		Text = "+",
		Font = Enum.Font.Arial,
		TextSize = 16,
		Color = PALETTE.SecondaryText,
		Size = UDim2.new(0, 22, 0, SIZES.RowHeight),
		Position = UDim2.new(0, 10, 0, 0),
		XAlignment = Enum.TextXAlignment.Center,
		ZIndex = 2,
	})

	local name = CreateLabel(root, {
		Text = "Add " .. group.Name,
		Font = Enum.Font.Gotham,
		TextSize = 14,
		Color = PALETTE.SecondaryText,
		Size = UDim2.new(0, 150, 0, SIZES.RowHeight),
		Position = UDim2.new(0, 38, 0, 0),
		ZIndex = 2,
	})

	root.MouseEnter:Connect(function()
		TweenObj(root, { BackgroundColor3 = PALETTE.Hover, BackgroundTransparency = 0 }, 0.15)
		TweenObj(icon, { TextColor3 = PALETTE.PrimaryText }, 0.15)
		TweenObj(name, { TextColor3 = PALETTE.TrackText }, 0.15)
	end)
	root.MouseLeave:Connect(function()
		TweenObj(root, { BackgroundTransparency = 1 }, 0.15)
		TweenObj(icon, { TextColor3 = PALETTE.SecondaryText }, 0.15)
		TweenObj(name, { TextColor3 = PALETTE.SecondaryText }, 0.15)
	end)
	root.Activated:Connect(function()
		NewTabCounter = NewTabCounter + 1
		local newId = AddTab(group.Id, {
			Name = "New Tab " .. NewTabCounter,
			Icon = "◆",
			Count = 0,
		})
		if newId then
			SelectTab(newId)
		end
	end)

	group.AddRefs = { Root = root, Icon = icon, Name = name }
end

local function CreateTabRow(tab)
	local rowW = EffectiveSidebarWidth() - SidebarRowX() * 2
	local root = CreateButton(UI.SidebarScroll, {
		Size = UDim2.new(0, rowW, 0, SIZES.RowHeight),
		Position = UDim2.new(0, 12, 0, -400),
		Bg = PALETTE.RowActive,
		Transparency = 1,
		Corner = SIZES.CornerRow,
		CornerKind = "row",
		ZIndex = 1,
	})

	local icon = CreateLabel(root, {
		Text = tab.Icon,
		Font = Enum.Font.Arial,
		TextSize = 17,
		Color = PALETTE.SecondaryText,
		Size = UDim2.new(0, 22, 0, SIZES.RowHeight),
		Position = UDim2.new(0, 10, 0, 0),
		XAlignment = Enum.TextXAlignment.Center,
		ZIndex = 2,
	})

	local name = CreateLabel(root, {
		Text = tab.Name,
		Font = Enum.Font.Gotham,
		TextSize = 14,
		Color = PALETTE.TrackText,
		Size = UDim2.new(0, 118, 0, SIZES.RowHeight),
		Position = UDim2.new(0, 38, 0, 0),
		Truncate = true,
		ZIndex = 2,
	})

	local count = CreateLabel(root, {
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

	local deleteBtn = CreateButton(root, {
		Text = "✕",
		Font = Enum.Font.Arial,
		TextSize = 11,
		Color = PALETTE.SecondaryText,
		Size = UDim2.new(0, 24, 0, 24),
		Position = UDim2.new(1, -8, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Transparency = 1,
		Corner = 6,
		ZIndex = 3,
	})
	deleteBtn.Visible = false

	tab.RowRefs = { Root = root, Icon = icon, Name = name, Count = count, Delete = deleteBtn }

	local function isActive()
		return ActiveTabId == tab.Id
	end
	local function isDraggingThis()
		return DragState ~= nil and DragState.TabId == tab.Id and DragState.Dragging
	end

	root.MouseEnter:Connect(function()
		if isDraggingThis() then
			return
		end
		if not CompactEffective then
			deleteBtn.Visible = true
			count.Visible = false
		end
		if not isActive() then
			TweenObj(root, { BackgroundColor3 = PALETTE.Hover, BackgroundTransparency = 0 }, 0.15)
			TweenObj(icon, { TextColor3 = PALETTE.PrimaryText }, 0.15)
			TweenObj(name, { TextColor3 = PALETTE.PrimaryText }, 0.15)
		end
	end)

	root.MouseLeave:Connect(function()
		if isDraggingThis() then
			return
		end
		if not CompactEffective then
			deleteBtn.Visible = false
			count.Visible = Settings.CountsVisible and tab.Count ~= nil
		end
		if not isActive() then
			TweenObj(root, { BackgroundTransparency = 1 }, 0.15)
			TweenObj(icon, { TextColor3 = PALETTE.SecondaryText }, 0.15)
			TweenObj(name, { TextColor3 = PALETTE.TrackText }, 0.15)
		end
	end)

	deleteBtn.MouseEnter:Connect(function()
		TweenObj(deleteBtn, { BackgroundColor3 = Hex("#2A2A2A"), BackgroundTransparency = 0 }, 0.12)
		TweenObj(deleteBtn, { TextColor3 = PALETTE.PrimaryText }, 0.12)
	end)
	deleteBtn.MouseLeave:Connect(function()
		TweenObj(deleteBtn, { BackgroundTransparency = 1 }, 0.12)
		TweenObj(deleteBtn, { TextColor3 = PALETTE.SecondaryText }, 0.12)
	end)
	deleteBtn.Activated:Connect(function()
		RemoveTab(tab.Id)
	end)

	root.MouseButton1Down:Connect(function(input)
		if not UI.SidebarScroll then
			return
		end
		local scale = UI.Scale and UI.Scale.Scale or 1
		local canvasY = ((input.Position.Y - UI.SidebarScroll.AbsolutePosition.Y) / scale)
			+ UI.SidebarScroll.CanvasPosition.Y
		DragState = {
			TabId = tab.Id,
			Dragging = false,
			StartMouseY = input.Position.Y,
			GrabOffset = canvasY - root.Position.Y.Offset,
			CurrentY = root.Position.Y.Offset,
		}
	end)
end

local function CreateGroup(id, name)
	local group = {
		Id = id,
		Name = name,
		Collapsed = false,
		TabIds = {},
		HeaderRefs = nil,
		AddRefs = nil,
	}
	GroupById[id] = group
	table.insert(Groups, group)
	if name then
		CreateGroupHeader(group)
		CreateAddRow(group)
	end
	return id
end

function AddTab(groupId, def)
	local group = GroupById[groupId]
	if not group then
		return nil
	end
	def = def or {}

	local id = def.Id or NextId("tab")
	if TabsById[id] then
		id = NextId("tab")
	end

	local tab = {
		Id = id,
		Name = def.Name or "Untitled",
		Icon = def.Icon or "◆",
		Count = def.Count,
		GroupId = groupId,
		Def = def,
		CodePrefix = def.CodePrefix,
		PageTitle = def.Title,
		PageSubtitle = def.Subtitle,
		Filtered = false,
		RowRefs = nil,
		ColumnsData = nil,
		ColumnRefs = {},
		ControlRefs = {},
		PageRefs = nil,
	}

	if not tab.PageSubtitle then
		if group.Name then
			tab.PageSubtitle = string.format("Cases in %s · %s total", group.Name, tostring(tab.Count or 0))
		else
			tab.PageSubtitle = "Everything in one place."
		end
	end

	TabsById[id] = tab
	table.insert(group.TabIds, id)

	CreateTabRow(tab)
	CreatePageForTab(tab)
	ApplySidebarWidth()

	if def.Instant then
		LayoutSidebar(false)
	else
		LayoutSidebar(false)
		local y = tab.RowRefs.Root.Position.Y.Offset
		tab.RowRefs.Root.Position = UDim2.new(0, SidebarRowX() - 18, 0, y)
		TweenObj(tab.RowRefs.Root, { Position = UDim2.new(0, SidebarRowX(), 0, y) }, 0.25)
	end

	UpdateSummaryCounts()
	return id
end

local function FadeAndDestroy(obj)
	local targetPos = obj.Position + UDim2.new(0, 12, 0, 0)
	local mainTween = TweenObj(obj, { BackgroundTransparency = 1, Position = targetPos }, 0.18)
	for _, descendant in ipairs(obj:GetDescendants()) do
		if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
			TweenObj(descendant, { TextTransparency = 1 }, 0.18)
		end
	end
	mainTween.Completed:Connect(function()
		obj:Destroy()
	end)
end

function RemoveTab(tabId)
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

	local wasActive = ActiveTabId == tabId

	if tab.RowRefs then
		FadeAndDestroy(tab.RowRefs.Root)
	end
	if PagesByTabId[tabId] then
		PagesByTabId[tabId]:Destroy()
		PagesByTabId[tabId] = nil
	end
	if tab.ControlRefs then
		for controlId in pairs(tab.ControlRefs) do
			ControlRefs[controlId] = nil
		end
	end
	TabsById[tabId] = nil

	LayoutSidebar(true)
	UpdateSummaryCounts()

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
			SelectTab(replacement)
		else
			ActiveTabId = nil
			UI.Breadcrumb2.Text = "—"
			UI.Title.Text = "No tabs"
			UI.Subtitle.Text = "Add a tab to get started."
		end
	end
end

local function RenameTab(tabId, newName)
	local tab = TabsById[tabId]
	if not tab then
		return
	end
	tab.Name = newName
	if tab.RowRefs then
		tab.RowRefs.Name.Text = newName
	end
	if not tab.Def.Title then
		tab.PageTitle = newName
	end
	if ActiveTabId == tabId then
		UI.Breadcrumb2.Text = tab.PageTitle or newName
		UI.Title.Text = tab.PageTitle or newName
	end
end

local function SetTabCount(tabId, count)
	local tab = TabsById[tabId]
	if not tab or not tab.RowRefs then
		return
	end
	tab.Count = count
	tab.RowRefs.Count.Text = count ~= nil and tostring(count) or ""
	tab.RowRefs.Count.Visible = count ~= nil and Settings.CountsVisible and not CompactEffective
	UpdateSummaryCounts()
end

local function MoveTab(tabId, newIndex)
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
	LayoutSidebar(true)
end

local RAIL_ITEMS = {
	{ Id = "home", Icon = "⌂" },
	{ Id = "calendar", Icon = "▦" },
	{ Id = "documents", Icon = "▤" },
	{ Id = "beds", Icon = "▭" },
	{ Id = "clipboard", Icon = "☑", Badge = "8" },
	{ Id = "discharge", Icon = "➜" },
	{ Id = "history", Icon = "↺" },
	{ Id = "library", Icon = "▥" },
	{ Id = "team", Icon = "☺", Bottom = true },
}

local SAMPLE_NAMES = {
	"Liam Carter", "Sofia Mendes", "Noah Kim", "Ava Novak",
	"Omar Haddad", "Mia Rossi", "Lucas Meyer", "Yuki Tanaka",
	"Ethan Brooks", "Lena Fischer", "Hugo Santos", "Priya Nair",
	"Mateo Ruiz", "Ines Duarte", "Jonas Weber", "Sara Lindqvist",
}

local DEMO_COLUMNS_ALL = {
	{
		Title = "Ready",
		Cards = {
			{ Name = "Arjun Sato", Code = "SURG-01", Progress = 4, Time = "01:06" },
			{ Name = "Ibrahim Tanaka", Code = "SURG-13", Progress = 4, Time = "07:16" },
		},
	},
	{
		Title = "Pending labs",
		Cards = {
			{ Name = "Emeka Fischer", Code = "SURG-02", Progress = 1, Time = "03:42" },
			{ Name = "Leila Duarte", Code = "SURG-04", Progress = 1, Time = "05:19" },
		},
	},
	{
		Title = "Sign-off",
		Cards = {
			{ Name = "Tomas Berg", Code = "SURG-07", Progress = 5, Time = "00:48" },
			{ Name = "Nadia Rahman", Code = "SURG-09", Progress = 5, Time = "02:15" },
		},
	},
}

local function BuildCard(listFrame, cardDef, tab, columnIndex)
	local card = CreateButton(listFrame, {
		Size = UDim2.new(1, 0, 0, SIZES.CardHeight),
		Bg = PALETTE.Card,
		Corner = SIZES.CornerCard,
		CornerKind = "card",
		ZIndex = 1,
	})
	card.Name = "Card"
	local stroke = AddStroke(card, PALETTE.CardBorder, 1)

	CreateLabel(card, {
		Text = cardDef.Name or "Untitled",
		Font = Enum.Font.GothamSemibold,
		TextSize = 15,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(0, 220, 0, 20),
		Position = UDim2.new(0, 14, 0, 10),
		ZIndex = 2,
	})

	CreateLabel(card, {
		Text = cardDef.Code or "",
		Font = Enum.Font.Code,
		TextSize = 12,
		Color = PALETTE.SecondaryText,
		Size = UDim2.new(0, 160, 0, 16),
		Position = UDim2.new(0, 14, 0, 32),
		ZIndex = 2,
	})

	local progress = math.clamp(cardDef.Progress or 0, 0, 5)
	local segments = {}
	for i = 1, 5 do
		local segment = Instance.new("Frame")
		segment.BorderSizePixel = 0
		segment.BackgroundColor3 = i <= progress and PALETTE.Accent or PALETTE.SegmentEmpty
		segment.Size = UDim2.new(0, 18, 0, 4)
		segment.Position = UDim2.new(0, 14 + (i - 1) * 22, 0, 62)
		segment.ZIndex = 2
		AddCorner(segment, 2)
		segment.Parent = card
		RegisterAccent(segment, "bg")
		table.insert(segments, segment)
	end

	local function refreshSegments()
		for i, segment in ipairs(segments) do
			segment.BackgroundColor3 = i <= (cardDef.Progress or 0) and PALETTE.Accent or PALETTE.SegmentEmpty
		end
	end

	CreateLabel(card, {
		Text = cardDef.Time or "00:00",
		Font = Enum.Font.Code,
		TextSize = 13,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(0, 64, 0, 20),
		Position = UDim2.new(1, -14, 0, 54),
		AnchorPoint = Vector2.new(1, 0),
		XAlignment = Enum.TextXAlignment.Right,
		ZIndex = 2,
	})

	card.MouseEnter:Connect(function()
		if not Settings.CardHover then
			return
		end
		TweenObj(card, { BackgroundColor3 = PALETTE.CardHover }, 0.15)
		TweenObj(stroke, { Color = PALETTE.CardBorderHover }, 0.15)
	end)
	card.MouseLeave:Connect(function()
		TweenObj(card, { BackgroundColor3 = PALETTE.Card }, 0.15)
		TweenObj(stroke, { Color = PALETTE.CardBorder }, 0.15)
	end)

	card.Activated:Connect(function()
		if not tab then
			return
		end
		if (cardDef.Progress or 0) < 5 then
			cardDef.Progress = (cardDef.Progress or 0) + 1
			refreshSegments()
			return
		end
		local nextRefs = tab.ColumnRefs and tab.ColumnRefs[columnIndex + 1]
		local currentRefs = tab.ColumnRefs and tab.ColumnRefs[columnIndex]
		if nextRefs and currentRefs then
			for i, existing in ipairs(currentRefs.Def.Cards) do
				if existing == cardDef then
					table.remove(currentRefs.Def.Cards, i)
					break
				end
			end
			table.insert(nextRefs.Def.Cards, cardDef)
			currentRefs.CountLabel.Text = tostring(#currentRefs.Def.Cards)
			nextRefs.CountLabel.Text = tostring(#nextRefs.Def.Cards)
			BuildCard(nextRefs.List, cardDef, tab, columnIndex + 1)
			card:Destroy()
		else
			cardDef.Progress = 1
			refreshSegments()
		end
	end)

	return card
end

local function BuildColumn(scrollFrame, tab, colDef, order)
	colDef.Cards = colDef.Cards or {}

	local column = Instance.new("Frame")
	column.Name = "Column"
	column.Size = UDim2.new(0, SIZES.ColumnWidth, 1, 0)
	column.LayoutOrder = order
	column.BackgroundColor3 = PALETTE.ColumnBg
	column.BorderSizePixel = 0
	AddCorner(column, SIZES.CornerCard, "card")
	AddStroke(column, PALETTE.Divider, 1)

	CreateLabel(column, {
		Text = colDef.Title or "Column",
		Font = Enum.Font.GothamSemibold,
		TextSize = 13,
		Color = PALETTE.TrackText,
		Size = UDim2.new(0, 200, 0, 20),
		Position = UDim2.new(0, 16, 0, 12),
		ZIndex = 2,
	})

	local countLabel = CreateLabel(column, {
		Text = tostring(#colDef.Cards),
		Font = Enum.Font.Code,
		TextSize = 12,
		Color = PALETTE.SecondaryText,
		Size = UDim2.new(0, 40, 0, 20),
		Position = UDim2.new(1, -16, 0, 12),
		AnchorPoint = Vector2.new(1, 0),
		XAlignment = Enum.TextXAlignment.Right,
		ZIndex = 2,
	})

	local list = Instance.new("ScrollingFrame")
	list.Name = "Cards"
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Position = UDim2.new(0, 10, 0, 42)
	list.Size = UDim2.new(1, -20, 1, -54)
	list.CanvasSize = UDim2.new(0, 0, 0, 0)
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.ScrollBarThickness = 0
	list.ZIndex = 1

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	layout.VerticalAlignment = Enum.VerticalAlignment.Top
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 10)
	layout.Parent = list

	for _, cardDef in ipairs(colDef.Cards) do
		BuildCard(list, cardDef, tab, order)
	end

	list.Parent = column
	column.Parent = scrollFrame

	return { Frame = column, List = list, CountLabel = countLabel, Def = colDef }
end

local function BuildKanbanPage(tab, columns)
	local page = Instance.new("Frame")
	page.Name = "Page_" .. tab.Id
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.Visible = false
	page.ZIndex = 1

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Columns"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.Position = UDim2.new(0, 20, 0, 0)
	scroll.Size = UDim2.new(1, -40, 1, 0)
	scroll.CanvasSize = UDim2.new(0, 0, 1, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.X
	scroll.ScrollingDirection = Enum.ScrollingDirection.X
	scroll.ScrollBarThickness = 0
	scroll.ZIndex = 1

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	layout.VerticalAlignment = Enum.VerticalAlignment.Top
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 14)
	layout.Parent = scroll

	tab.ColumnRefs = {}
	for i, colDef in ipairs(columns) do
		tab.ColumnRefs[i] = BuildColumn(scroll, tab, colDef, i)
	end

	scroll.Parent = page
	page.Parent = UI.Content
	tab.PageRefs = { List = scroll, Type = "kanban" }

	return page
end

local function GenerateGenericColumns(tab)
	local seed = #tab.Name * 7
	local prefix = tab.CodePrefix or "CASE"

	local function makeCard(i)
		local name = SAMPLE_NAMES[((i + seed) % #SAMPLE_NAMES) + 1]
		local progress = ((i * 2 + seed) % 5) + 1
		local seconds = 45 + ((i * 97 + seed * 31) % 420)
		return {
			Name = name,
			Code = string.format("%s-%02d", prefix, i + (seed % 40)),
			Progress = progress,
			Time = FormatTime(seconds),
		}
	end

	return {
		{ Title = "Queue", Cards = { makeCard(1), makeCard(2), makeCard(3) } },
		{ Title = "In progress", Cards = { makeCard(4), makeCard(5) } },
	}
end

local function ControlHeight(def)
	if def.Type == "Toggle" then
		return def.Desc and 52 or 40
	end
	if def.Type == "Slider" then
		return 58
	end
	if def.Type == "Label" then
		return def.Height or 36
	end
	if def.Type == "Divider" then
		return 13
	end
	return 40
end

local function ClosePopup()
	if OpenPopup then
		local refs = OpenPopup
		OpenPopup = nil
		refs.Close()
	end
end

local function BuildToggle(parent, def)
	local root = Instance.new("Frame")
	root.Name = "Toggle"
	root.Size = UDim2.new(1, 0, 0, ControlHeight(def))
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1

	if def.Desc then
		CreateLabel(root, {
			Text = def.Text or "",
			TextSize = 14,
			Color = PALETTE.PrimaryText,
			Size = UDim2.new(1, -64, 0, 18),
			Position = UDim2.new(0, 0, 0, 2),
			ZIndex = 2,
		})
		CreateLabel(root, {
			Text = def.Desc,
			TextSize = 12,
			Color = PALETTE.SecondaryText,
			Size = UDim2.new(1, -64, 0, 16),
			Position = UDim2.new(0, 0, 0, 22),
			ZIndex = 2,
		})
	else
		CreateLabel(root, {
			Text = def.Text or "",
			TextSize = 14,
			Color = PALETTE.PrimaryText,
			Size = UDim2.new(1, -64, 1, 0),
			ZIndex = 2,
		})
	end

	local pill = CreateButton(root, {
		Size = UDim2.new(0, 46, 0, 26),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Bg = PALETTE.ToggleOff,
		Corner = 13,
		ZIndex = 2,
	})

	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.Size = UDim2.new(0, 20, 0, 20)
	knob.BackgroundColor3 = PALETTE.KnobOff
	knob.BorderSizePixel = 0
	knob.ZIndex = 3
	AddCorner(knob, 10)
	knob.Parent = pill

	local state = def.Default and true or false
	if state then
		pill.BackgroundColor3 = PALETTE.Accent
		knob.BackgroundColor3 = PALETTE.White
		knob.Position = UDim2.new(0, 23, 0, 3)
	else
		knob.Position = UDim2.new(0, 3, 0, 3)
	end

	local refs = { Type = "Toggle", Root = root }

	local function refresh()
		if state then
			TweenObj(pill, { BackgroundColor3 = PALETTE.Accent }, 0.18)
			TweenObj(knob, { Position = UDim2.new(0, 23, 0, 3), BackgroundColor3 = PALETTE.White }, 0.18)
		else
			TweenObj(pill, { BackgroundColor3 = PALETTE.ToggleOff }, 0.18)
			TweenObj(knob, { Position = UDim2.new(0, 3, 0, 3), BackgroundColor3 = PALETTE.KnobOff }, 0.18)
		end
	end

	function refs.Refresh()
		refresh()
	end

	function refs.Set(value, fire)
		state = value and true or false
		refresh()
		if fire ~= false and def.Callback then
			def.Callback(state)
		end
	end

	function refs.Get()
		return state
	end

	pill.Activated:Connect(function()
		refs.Set(not state, true)
	end)

	root.Parent = parent
	return refs
end

local function BuildSlider(parent, def)
	local minV = def.Min or 0
	local maxV = def.Max or 100
	local inc = def.Increment or 1

	local root = Instance.new("Frame")
	root.Name = "Slider"
	root.Size = UDim2.new(1, 0, 0, 58)
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1

	CreateLabel(root, {
		Text = def.Text or "",
		TextSize = 14,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(0, 240, 0, 20),
		Position = UDim2.new(0, 0, 0, 0),
		ZIndex = 2,
	})

	local valueLabel = CreateLabel(root, {
		Font = Enum.Font.Code,
		TextSize = 13,
		Color = PALETTE.TrackText,
		Size = UDim2.new(0, 110, 0, 20),
		Position = UDim2.new(1, 0, 0, 0),
		AnchorPoint = Vector2.new(1, 0),
		XAlignment = Enum.TextXAlignment.Right,
		ZIndex = 2,
	})

	local trackBtn = CreateButton(root, {
		Size = UDim2.new(1, 0, 0, 20),
		Position = UDim2.new(0, 0, 0, 30),
		Transparency = 1,
		ZIndex = 2,
	})

	local trackBg = Instance.new("Frame")
	trackBg.BorderSizePixel = 0
	trackBg.BackgroundColor3 = Hex("#2A2A2A")
	trackBg.Size = UDim2.new(1, 0, 0, 6)
	trackBg.Position = UDim2.new(0, 0, 0, 7)
	trackBg.ZIndex = 3
	AddCorner(trackBg, 3)
	trackBg.Parent = trackBtn

	local fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	fill.BackgroundColor3 = PALETTE.Accent
	fill.Size = UDim2.new(0, 0, 0, 6)
	fill.Position = UDim2.new(0, 0, 0, 7)
	fill.ZIndex = 4
	AddCorner(fill, 3)
	fill.Parent = trackBtn
	RegisterAccent(fill, "bg")

	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Size = UDim2.new(0, 16, 0, 16)
	knob.Position = UDim2.new(0, 0, 0.5, 0)
	knob.BackgroundColor3 = PALETTE.White
	knob.BorderSizePixel = 0
	knob.ZIndex = 5
	AddCorner(knob, 8)
	local knobStroke = AddStroke(knob, PALETTE.Accent, 2)
	RegisterAccent(knobStroke, "stroke")
	knob.Parent = trackBtn

	local refs = { Type = "Slider", Root = root, Min = minV, Max = maxV, Track = trackBtn }
	local value = def.Value or minV

	local function formatValue(v)
		local decimals = def.Decimals or 0
		return string.format("%." .. decimals .. "f", v) .. (def.Suffix or "")
	end

	local function applyVisual()
		local alpha = (value - minV) / (maxV - minV)
		fill.Size = UDim2.new(alpha, 0, 0, 6)
		knob.Position = UDim2.new(alpha, 0, 0.5, 0)
		valueLabel.Text = formatValue(value)
	end

	function refs.Set(newValue, fire)
		local v = math.clamp(newValue, minV, maxV)
		v = minV + math.floor((v - minV) / inc + 0.5) * inc
		v = math.clamp(v, minV, maxV)
		value = v
		applyVisual()
		if fire ~= false and def.Callback then
			def.Callback(value)
		end
	end

	function refs.Get()
		return value
	end

	function refs.ApplyFromInput(input)
		local absPos = trackBtn.AbsolutePosition
		local absSize = trackBtn.AbsoluteSize
		if absSize.X <= 0 then
			return
		end
		local alpha = math.clamp((input.Position.X - absPos.X) / absSize.X, 0, 1)
		refs.Set(minV + alpha * (maxV - minV), true)
	end

	trackBtn.MouseButton1Down:Connect(function(input)
		SliderDrag = refs
		refs.ApplyFromInput(input)
	end)

	applyVisual()
	root.Parent = parent
	return refs
end

local function BuildDropdown(parent, def)
	local options = def.Options or {}

	local root = Instance.new("Frame")
	root.Name = "Dropdown"
	root.Size = UDim2.new(1, 0, 0, 40)
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1

	local section = parent.Parent

	CreateLabel(root, {
		Text = def.Text or "",
		TextSize = 14,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(1, -204, 1, 0),
		ZIndex = 2,
	})

	local face = CreateButton(root, {
		Size = UDim2.new(0, 190, 0, 36),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Bg = Hex("#1A1A1A"),
		Corner = 9,
		ZIndex = 2,
	})
	AddStroke(face, PALETTE.Border, 1)

	local faceLabel = CreateLabel(face, {
		Text = def.Value or options[1] or "",
		TextSize = 13,
		Color = PALETTE.TrackText,
		Size = UDim2.new(1, -34, 1, 0),
		Position = UDim2.new(0, 12, 0, 0),
		Truncate = true,
		ZIndex = 3,
	})

	CreateLabel(face, {
		Text = "▾",
		Font = Enum.Font.Arial,
		TextSize = 12,
		Color = PALETTE.SecondaryText,
		Size = UDim2.new(0, 24, 1, 0),
		Position = UDim2.new(1, -26, 0, 0),
		XAlignment = Enum.TextXAlignment.Center,
		ZIndex = 3,
	})

	local popupHeight = #options * 38 + 8
	local popup = Instance.new("Frame")
	popup.Name = "DropdownPopup"
	popup.AnchorPoint = Vector2.new(1, 0)
	popup.Position = UDim2.new(1, 0, 1, 4)
	popup.Size = UDim2.new(0, 190, 0, popupHeight)
	popup.BackgroundColor3 = Hex("#1B1B1B")
	popup.BorderSizePixel = 0
	popup.ClipsDescendants = true
	popup.Visible = false
	popup.ZIndex = 60
	AddCorner(popup, 10)
	AddStroke(popup, PALETTE.Border, 1)
	popup.Parent = root

	local value = def.Value or options[1]
	local refs = { Type = "Dropdown", Root = root }
	local checks = {}

	local function refreshChecks()
		for i, option in ipairs(options) do
			checks[i].Visible = option == value
		end
	end

	for i, option in ipairs(options) do
		local btn = CreateButton(popup, {
			Size = UDim2.new(1, -8, 0, 36),
			Position = UDim2.new(0, 4, 0, 4 + (i - 1) * 38),
			Transparency = 1,
			Corner = 8,
			ZIndex = 61,
		})
		CreateLabel(btn, {
			Text = option,
			TextSize = 13,
			Color = PALETTE.TrackText,
			Size = UDim2.new(1, -36, 1, 0),
			Position = UDim2.new(0, 12, 0, 0),
			Truncate = true,
			ZIndex = 62,
		})
		local check = CreateLabel(btn, {
			Text = "✓",
			Font = Enum.Font.Arial,
			TextSize = 13,
			Color = PALETTE.Accent,
			Size = UDim2.new(0, 22, 1, 0),
			Position = UDim2.new(1, -24, 0, 0),
			XAlignment = Enum.TextXAlignment.Center,
			ZIndex = 62,
		})
		RegisterAccent(check, "text")
		check.Visible = option == value
		checks[i] = check

		btn.MouseEnter:Connect(function()
			TweenObj(btn, { BackgroundColor3 = Hex("#242424"), BackgroundTransparency = 0 }, 0.12)
		end)
		btn.MouseLeave:Connect(function()
			TweenObj(btn, { BackgroundTransparency = 1 }, 0.12)
		end)
		btn.Activated:Connect(function()
			refs.Set(option, true)
			ClosePopup()
		end)
	end

	function refs.Set(newValue, fire)
		value = newValue
		faceLabel.Text = tostring(newValue)
		refreshChecks()
		if fire ~= false and def.Callback then
			def.Callback(value)
		end
	end

	function refs.Get()
		return value
	end

	function refs.Close()
		if OpenPopup == refs then
			OpenPopup = nil
		end
		if section then
			section.ZIndex = 1
		end
		root.ZIndex = 1
		local tw = TweenObj(popup, { Size = UDim2.new(0, 190, 0, 0) }, 0.16)
		tw.Completed:Connect(function()
			popup.Visible = false
		end)
	end

	local function open()
		ClosePopup()
		OpenPopup = refs
		if section then
			section.ZIndex = 60
		end
		root.ZIndex = 60
		popup.Visible = true
		popup.Size = UDim2.new(0, 190, 0, 0)
		TweenObj(popup, { Size = UDim2.new(0, 190, 0, popupHeight) }, 0.18)
	end

	face.Activated:Connect(function()
		if OpenPopup == refs then
			ClosePopup()
		else
			open()
		end
	end)
	face.MouseEnter:Connect(function()
		TweenObj(face, { BackgroundColor3 = Hex("#222222") }, 0.15)
	end)
	face.MouseLeave:Connect(function()
		TweenObj(face, { BackgroundColor3 = Hex("#1A1A1A") }, 0.15)
	end)

	root.Parent = parent
	return refs
end

local function BuildButton(parent, def)
	local root = Instance.new("Frame")
	root.Name = "Button"
	root.Size = UDim2.new(1, 0, 0, 42)
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1

	local style = def.Style or "Secondary"
	local baseColor = Hex("#1E1E1E")
	local textColor = PALETTE.PrimaryText
	if style == "Primary" then
		baseColor = PALETTE.Accent
		textColor = Hex("#201503")
	elseif style == "Danger" then
		baseColor = PALETTE.DangerBg
		textColor = PALETTE.DangerText
	end

	local btn = CreateButton(root, {
		Text = def.Text or "Button",
		Font = Enum.Font.GothamSemibold,
		TextSize = 14,
		Color = textColor,
		Size = UDim2.new(1, 0, 0, 40),
		Bg = baseColor,
		Corner = 10,
		CornerKind = "row",
		ZIndex = 2,
	})

	if style == "Primary" then
		RegisterAccent(btn, "bg")
	elseif style == "Danger" then
		AddStroke(btn, PALETTE.DangerBorder, 1)
	else
		AddStroke(btn, PALETTE.Border, 1)
	end

	local function currentBase()
		if style == "Primary" then
			return PALETTE.Accent
		end
		return baseColor
	end

	btn.MouseEnter:Connect(function()
		if style == "Primary" then
			TweenObj(btn, { BackgroundColor3 = Shade(currentBase(), 0.18) }, 0.15)
		elseif style == "Danger" then
			TweenObj(btn, { BackgroundColor3 = Hex("#3A1E1E") }, 0.15)
		else
			TweenObj(btn, { BackgroundColor3 = Hex("#262626") }, 0.15)
		end
	end)
	btn.MouseLeave:Connect(function()
		TweenObj(btn, { BackgroundColor3 = currentBase() }, 0.15)
	end)
	btn.Activated:Connect(function()
		TweenObj(btn, { BackgroundColor3 = Shade(currentBase(), -0.15) }, 0.07)
		task.delay(0.09, function()
			TweenObj(btn, { BackgroundColor3 = currentBase() }, 0.15)
		end)
		if def.Callback then
			def.Callback()
		end
	end)

	local refs = { Type = "Button", Root = root }
	function refs.Set() end
	function refs.Get()
		return nil
	end

	root.Parent = parent
	return refs
end

local function BuildTextbox(parent, def)
	local root = Instance.new("Frame")
	root.Name = "Textbox"
	root.Size = UDim2.new(1, 0, 0, 40)
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1

	if def.Text then
		CreateLabel(root, {
			Text = def.Text,
			TextSize = 14,
			Color = PALETTE.PrimaryText,
			Size = UDim2.new(1, -214, 1, 0),
			ZIndex = 2,
		})
	end

	local box = Instance.new("TextBox")
	box.AnchorPoint = Vector2.new(1, 0.5)
	box.Position = UDim2.new(1, 0, 0.5, 0)
	box.Size = UDim2.new(0, 200, 0, 36)
	box.BackgroundColor3 = PALETTE.InputBg
	box.BorderSizePixel = 0
	box.Font = Enum.Font.Gotham
	box.TextSize = 13
	box.TextColor3 = PALETTE.PrimaryText
	box.PlaceholderColor3 = PALETTE.SecondaryText
	box.PlaceholderText = def.Placeholder or ""
	box.Text = def.Default or ""
	box.ClearTextOnFocus = false
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.ZIndex = 2
	AddCorner(box, 9)
	AddStroke(box, PALETTE.Border, 1)
	AddPadding(box, 10, 0, 10, 0)
	box.Parent = root

	local refs = { Type = "Textbox", Root = root, Box = box }
	function refs.Set(v)
		box.Text = tostring(v or "")
	end
	function refs.Get()
		return box.Text
	end

	box.FocusLost:Connect(function(enterPressed)
		if enterPressed and def.Callback then
			def.Callback(box.Text)
		end
	end)

	if def.OnChanged then
		box:GetPropertyChangedSignal("Text"):Connect(function()
			def.OnChanged(box.Text)
		end)
	end

	root.Parent = parent
	return refs
end

local COLOR_PRESETS = {
	Hex("#FFB52E"), Hex("#FF5A5A"), Hex("#FF7AB8"), Hex("#A78BFA"),
	Hex("#4DA3FF"), Hex("#38E1D4"), Hex("#4ADE80"), Hex("#A3E635"),
	Hex("#FDE047"), Hex("#F2F2F2"), Hex("#9A9A9A"), Hex("#2B2B2B"),
}

local function Luminance(c)
	return 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
end

local function HexString(c)
	return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

local function BuildColorPicker(parent, def)
	local root = Instance.new("Frame")
	root.Name = "ColorPicker"
	root.Size = UDim2.new(1, 0, 0, 40)
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1

	local section = parent.Parent

	CreateLabel(root, {
		Text = def.Text or "",
		TextSize = 14,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(1, -174, 1, 0),
		ZIndex = 2,
	})

	local current = def.Value or Hex("#FFB52E")

	local swatch = CreateButton(root, {
		Size = UDim2.new(0, 160, 0, 34),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Bg = current,
		Corner = 9,
		ZIndex = 2,
	})
	AddStroke(swatch, PALETTE.Border, 1)

	local hexLabel = CreateLabel(swatch, {
		Font = Enum.Font.Code,
		TextSize = 12,
		Size = UDim2.new(1, 0, 1, 0),
		XAlignment = Enum.TextXAlignment.Center,
		ZIndex = 3,
	})

	local cols = 4
	local rows = math.ceil(#COLOR_PRESETS / cols)
	local popupW = 8 + cols * 52 + (cols - 1) * 6 + 8
	local popupH = 8 + rows * 26 + (rows - 1) * 6 + 8

	local popup = Instance.new("Frame")
	popup.Name = "ColorPopup"
	popup.AnchorPoint = Vector2.new(1, 0)
	popup.Position = UDim2.new(1, 0, 1, 4)
	popup.Size = UDim2.new(0, popupW, 0, popupH)
	popup.BackgroundColor3 = Hex("#1B1B1B")
	popup.BorderSizePixel = 0
	popup.ClipsDescendants = true
	popup.Visible = false
	popup.ZIndex = 60
	AddCorner(popup, 10)
	AddStroke(popup, PALETTE.Border, 1)
	popup.Parent = root

	local refs = { Type = "ColorPicker", Root = root }

	local function refreshSwatch()
		swatch.BackgroundColor3 = current
		hexLabel.Text = HexString(current)
		if Luminance(current) > 0.6 then
			hexLabel.TextColor3 = Hex("#151515")
		else
			hexLabel.TextColor3 = PALETTE.White
		end
	end

	for i, preset in ipairs(COLOR_PRESETS) do
		local col = (i - 1) % cols
		local row = math.floor((i - 1) / cols)
		local btn = CreateButton(popup, {
			Size = UDim2.new(0, 52, 0, 26),
			Position = UDim2.new(0, 8 + col * 58, 0, 8 + row * 32),
			Bg = preset,
			Corner = 7,
			ZIndex = 61,
		})
		local presetColor = preset
		btn.Activated:Connect(function()
			refs.Set(presetColor, true)
			ClosePopup()
		end)
	end

	function refs.Set(v, fire)
		current = v
		refreshSwatch()
		if fire ~= false and def.Callback then
			def.Callback(current)
		end
	end

	function refs.Get()
		return current
	end

	function refs.Close()
		if OpenPopup == refs then
			OpenPopup = nil
		end
		if section then
			section.ZIndex = 1
		end
		root.ZIndex = 1
		local tw = TweenObj(popup, { Size = UDim2.new(0, popupW, 0, 0) }, 0.16)
		tw.Completed:Connect(function()
			popup.Visible = false
		end)
	end

	local function open()
		ClosePopup()
		OpenPopup = refs
		if section then
			section.ZIndex = 60
		end
		root.ZIndex = 60
		popup.Visible = true
		popup.Size = UDim2.new(0, popupW, 0, 0)
		TweenObj(popup, { Size = UDim2.new(0, popupW, 0, popupH) }, 0.18)
	end

	swatch.Activated:Connect(function()
		if OpenPopup == refs then
			ClosePopup()
		else
			open()
		end
	end)

	refreshSwatch()
	root.Parent = parent
	return refs
end

local function BuildKeybind(parent, def)
	local root = Instance.new("Frame")
	root.Name = "Keybind"
	root.Size = UDim2.new(1, 0, 0, 40)
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1

	CreateLabel(root, {
		Text = def.Text or "",
		TextSize = 14,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(1, -164, 1, 0),
		ZIndex = 2,
	})

	local btn = CreateButton(root, {
		Size = UDim2.new(0, 150, 0, 36),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Bg = PALETTE.InputBg,
		Corner = 9,
		ZIndex = 2,
	})
	AddStroke(btn, PALETTE.Border, 1)

	local keyLabel = CreateLabel(btn, {
		Font = Enum.Font.Code,
		TextSize = 13,
		Color = PALETTE.TrackText,
		Size = UDim2.new(1, 0, 1, 0),
		XAlignment = Enum.TextXAlignment.Center,
		ZIndex = 3,
	})

	local current = def.Key

	local function displayName()
		if current then
			return current.Name
		end
		return "None"
	end

	keyLabel.Text = displayName()

	local refs = { Type = "Keybind", Root = root }
	function refs.Set(v, fire)
		current = v
		keyLabel.Text = displayName()
		if fire ~= false and def.Callback then
			def.Callback(current)
		end
	end
	function refs.Get()
		return current
	end

	btn.Activated:Connect(function()
		ListeningBind = refs
		keyLabel.Text = "..."
	end)
	btn.MouseEnter:Connect(function()
		TweenObj(btn, { BackgroundColor3 = Hex("#222222") }, 0.15)
	end)
	btn.MouseLeave:Connect(function()
		TweenObj(btn, { BackgroundColor3 = PALETTE.InputBg }, 0.15)
	end)

	root.Parent = parent
	return refs
end

local function BuildLabelControl(parent, def)
	local root = Instance.new("Frame")
	root.Name = "Label"
	root.Size = UDim2.new(1, 0, 0, ControlHeight(def))
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1

	local label = CreateLabel(root, {
		Text = def.Text or "",
		TextSize = def.TextSize or 13,
		Color = PALETTE.SecondaryText,
		Size = UDim2.new(1, 0, 1, 0),
		YAlignment = Enum.TextYAlignment.Top,
		Wrapped = true,
		ZIndex = 2,
	})

	local refs = { Type = "Label", Root = root }
	function refs.Set(v)
		label.Text = tostring(v or "")
	end
	function refs.Get()
		return label.Text
	end

	root.Parent = parent
	return refs
end

local function BuildDivider(parent, def)
	local root = Instance.new("Frame")
	root.Name = "Divider"
	root.Size = UDim2.new(1, 0, 0, 13)
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1

	local line = Instance.new("Frame")
	line.BorderSizePixel = 0
	line.BackgroundColor3 = PALETTE.Border
	line.Size = UDim2.new(1, 0, 0, 1)
	line.Position = UDim2.new(0, 0, 0, 6)
	line.ZIndex = 2
	line.Parent = root

	local refs = { Type = "Divider", Root = root }
	function refs.Set() end
	function refs.Get()
		return nil
	end

	root.Parent = parent
	return refs
end

local ControlBuilders = {
	Toggle = BuildToggle,
	Slider = BuildSlider,
	Dropdown = BuildDropdown,
	Button = BuildButton,
	Textbox = BuildTextbox,
	ColorPicker = BuildColorPicker,
	Keybind = BuildKeybind,
	Label = BuildLabelControl,
	Divider = BuildDivider,
}

local function BuildSection(scroll, def, tab, order)
	local startY = def.Subtitle and 56 or 44
	local total = startY + 14
	local controls = def.Controls or {}
	for i, ctrl in ipairs(controls) do
		total = total + ControlHeight(ctrl)
		if i > 1 then
			total = total + 8
		end
	end

	local section = Instance.new("Frame")
	section.Name = "Section"
	section.Size = UDim2.new(1, 0, 0, total)
	section.LayoutOrder = order
	section.BackgroundColor3 = PALETTE.SectionBg
	section.BorderSizePixel = 0
	section.ZIndex = 1
	AddCorner(section, SIZES.CornerCard, "card")
	AddStroke(section, PALETTE.Border, 1)

	CreateLabel(section, {
		Text = def.Title or "",
		Font = Enum.Font.GothamSemibold,
		TextSize = 14,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(0, 340, 0, 20),
		Position = UDim2.new(0, 16, 0, 12),
		ZIndex = 2,
	})

	if def.Subtitle then
		CreateLabel(section, {
			Text = def.Subtitle,
			TextSize = 12,
			Color = PALETTE.SecondaryText,
			Size = UDim2.new(1, -32, 0, 16),
			Position = UDim2.new(0, 16, 0, 34),
			ZIndex = 2,
		})
	end

	local container = Instance.new("Frame")
	container.Name = "Controls"
	container.Position = UDim2.new(0, 16, 0, startY)
	container.Size = UDim2.new(1, -32, 1, -(startY + 14))
	container.BackgroundTransparency = 1
	container.BorderSizePixel = 0
	container.ZIndex = 1

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	layout.VerticalAlignment = Enum.VerticalAlignment.Top
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 8)
	layout.Parent = container

	container.Parent = section

	for i, ctrlDef in ipairs(controls) do
		local builder = ControlBuilders[ctrlDef.Type]
		if builder then
			local refs = builder(container, ctrlDef, tab)
			refs.Root.LayoutOrder = i
			refs.Type = ctrlDef.Type
			if ctrlDef.Id then
				ControlRefs[ctrlDef.Id] = refs
				tab.ControlRefs[ctrlDef.Id] = refs
			end
		end
	end

	section.Parent = scroll
	return section
end

local function BuildControlsPage(tab, sections)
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
	scroll.ScrollBarImageColor3 = Hex("#2E2E2E")
	scroll.ZIndex = 1
	AddPadding(scroll, 20, 16, 20, 16)

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	layout.VerticalAlignment = Enum.VerticalAlignment.Top
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 14)
	layout.Parent = scroll

	for i, secDef in ipairs(sections) do
		BuildSection(scroll, secDef, tab, i)
	end

	scroll.Parent = page
	page.Parent = UI.Content
	tab.PageRefs = { List = scroll, Type = "controls" }

	return page
end

function CreatePageForTab(tab)
	if tab.Def.Sections then
		tab.SectionsData = tab.Def.Sections
		local page = BuildControlsPage(tab, tab.Def.Sections)
		PagesByTabId[tab.Id] = page
		return
	end
	local columns = tab.Def.Columns
	if not columns then
		columns = GenerateGenericColumns(tab)
	end
	tab.ColumnsData = columns
	local page = BuildKanbanPage(tab, columns)
	PagesByTabId[tab.Id] = page
end

local function AddColumn(tabId, colDef)
	local tab = TabsById[tabId]
	if not tab or not tab.PageRefs or tab.PageRefs.Type ~= "kanban" then
		return
	end
	colDef.Cards = colDef.Cards or {}
	table.insert(tab.ColumnsData, colDef)
	local refs = BuildColumn(tab.PageRefs.List, tab, colDef, #tab.ColumnsData)
	tab.ColumnRefs[#tab.ColumnRefs + 1] = refs
end

local function AddCardToColumn(tabId, columnIndex, cardDef)
	local tab = TabsById[tabId]
	if not tab then
		return
	end
	local refs = tab.ColumnRefs[columnIndex]
	if not refs then
		return
	end
	table.insert(refs.Def.Cards, cardDef)
	BuildCard(refs.List, cardDef, tab, columnIndex)
	refs.CountLabel.Text = tostring(#refs.Def.Cards)
end

function SetControlById(id, value, fire)
	local refs = ControlRefs[id]
	if refs and refs.Set then
		refs.Set(value, fire)
	end
end

function ResetSettings()
	Settings.Animations = true
	Settings.CountsVisible = true
	Settings.CardHover = true
	Settings.Compact = false
	Settings.SidebarWidth = 230
	Settings.ScaleOverride = nil
	Settings.ToggleKey = Enum.KeyCode.G

	SetAccent(DEFAULT_ACCENT)
	SetCornerRadius("card", 12)
	SetCornerRadius("row", 12)

	SetControlById("anim-toggle", true, false)
	SetControlById("counts-toggle", true, false)
	SetControlById("compact-toggle", false, false)
	SetControlById("width-slider", 230, false)
	SetControlById("scale-slider", 100, false)
	SetControlById("corner-slider", 12, false)
	SetControlById("cardhover-toggle", true, false)
	SetControlById("accent-dropdown", "Orange", false)
	SetControlById("accent-picker", DEFAULT_ACCENT, false)
	SetControlById("search-box", "", false)
	SetControlById("rename-box", "", false)
	SetControlById("visibility-key", Enum.KeyCode.G, false)

	SetTabFilter("")
	RefreshResponsive()
	RefreshCountsVisibility()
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

	HeaderToken = HeaderToken + 1
	local token = HeaderToken
	local labels = { UI.Breadcrumb2, UI.Title, UI.Subtitle }
	for _, label in ipairs(labels) do
		TweenObj(label, { TextTransparency = 1 }, 0.12)
	end
	task.delay(0.12, function()
		if token ~= HeaderToken then
			return
		end
		apply()
		for _, label in ipairs(labels) do
			TweenObj(label, { TextTransparency = 0 }, 0.18)
		end
	end)
end

function SelectTab(tabId, instant)
	local tab = TabsById[tabId]
	if not tab then
		return
	end
	ActiveTabId = tabId

	for id, t in pairs(TabsById) do
		if t.RowRefs then
			RefreshRowStyle(t, id == tabId)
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
			TweenObj(page, { Position = UDim2.new(0, 0, 0, 0) }, 0.28)
		end
	end
end

function SelectRailItem(railId, instant)
	if not RailById[railId] then
		return
	end
	SelectedRailId = railId

	for id, refs in pairs(RailById) do
		local selected = id == railId
		if instant then
			if selected then
				refs.Root.BackgroundColor3 = PALETTE.Selected
				refs.Root.BackgroundTransparency = 0
				refs.Icon.TextColor3 = PALETTE.PrimaryText
			else
				refs.Root.BackgroundTransparency = 1
				refs.Icon.TextColor3 = PALETTE.SecondaryText
			end
		else
			if selected then
				TweenObj(refs.Root, { BackgroundColor3 = PALETTE.Selected, BackgroundTransparency = 0 }, 0.18)
				TweenObj(refs.Icon, { TextColor3 = PALETTE.PrimaryText }, 0.18)
			else
				TweenObj(refs.Root, { BackgroundTransparency = 1 }, 0.18)
				TweenObj(refs.Icon, { TextColor3 = PALETTE.SecondaryText }, 0.18)
			end
		end
	end

	if railId == "clipboard" then
		SetRailBadge("clipboard", nil)
	end
end

function SetRailBadge(railId, text)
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

local function BuildRailItems()
	local y = 68
	for _, itemDef in ipairs(RAIL_ITEMS) do
		local button = CreateButton(UI.Rail, {
			Size = UDim2.new(0, 44, 0, 44),
			Transparency = 1,
			Corner = 12,
			CornerKind = "row",
			ZIndex = 1,
		})

		if itemDef.Bottom then
			button.AnchorPoint = Vector2.new(0.5, 1)
			button.Position = UDim2.new(0.5, 0, 1, -16)
		else
			button.AnchorPoint = Vector2.new(0.5, 0)
			button.Position = UDim2.new(0.5, 0, 0, y)
			y = y + 52
		end

		local icon = CreateLabel(button, {
			Text = itemDef.Icon,
			Font = Enum.Font.Arial,
			TextSize = 21,
			Color = PALETTE.SecondaryText,
			Size = UDim2.new(1, 0, 1, 0),
			XAlignment = Enum.TextXAlignment.Center,
			ZIndex = 2,
		})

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
			AddCorner(badge, 9)
			RegisterAccent(badge, "bg")

			badgeLabel = CreateLabel(badge, {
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

		RailById[itemDef.Id] = { Root = button, Icon = icon, Badge = badge, BadgeLabel = badgeLabel }

		local railId = itemDef.Id
		button.MouseEnter:Connect(function()
			if SelectedRailId ~= railId then
				TweenObj(button, { BackgroundColor3 = PALETTE.Hover, BackgroundTransparency = 0 }, 0.15)
			end
		end)
		button.MouseLeave:Connect(function()
			if SelectedRailId ~= railId then
				TweenObj(button, { BackgroundTransparency = 1 }, 0.15)
			end
		end)
		button.Activated:Connect(function()
			SelectRailItem(railId)
		end)
	end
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
				if g.AddRefs then
					y = y + SIZES.RowHeight + SIZES.RowGap
				end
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

local function OnDragInputChanged(input)
	if SliderDrag then
		SliderDrag.ApplyFromInput(input)
		return
	end
	if not DragState then
		return
	end
	local tab = TabsById[DragState.TabId]
	if not tab or not tab.RowRefs or not UI.SidebarScroll then
		DragState = nil
		return
	end

	local mouseY = input.Position.Y

	if not DragState.Dragging then
		if math.abs(mouseY - DragState.StartMouseY) < 6 then
			return
		end
		DragState.Dragging = true
		SetRowZIndex(tab, 10)
		TweenObj(tab.RowRefs.Root, { BackgroundColor3 = PALETTE.Selected, BackgroundTransparency = 0 }, 0.15)
	end

	local scale = UI.Scale and UI.Scale.Scale or 1
	local canvasY = ((mouseY - UI.SidebarScroll.AbsolutePosition.Y) / scale)
		+ UI.SidebarScroll.CanvasPosition.Y
	local newY = canvasY - DragState.GrabOffset

	tab.RowRefs.Root.Position = UDim2.new(0, SidebarRowX(), 0, newY)
	DragState.CurrentY = newY

	LayoutSidebar(true, tab.Id, 0.12)
end

local function OnDragInputEnded(input)
	if input.UserInputType ~= Enum.UserInputType.MouseButton1
		and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end

	if SliderDrag then
		SliderDrag = nil
	end

	if not DragState then
		return
	end

	local state = DragState
	DragState = nil

	local tab = TabsById[state.TabId]
	if not tab or not tab.RowRefs then
		return
	end

	if state.Dragging then
		SetRowZIndex(tab, 1)
		local centerY = (state.CurrentY or tab.RowRefs.Root.Position.Y.Offset) + SIZES.RowHeight / 2
		FinishDrag(tab, centerY)
		LayoutSidebar(true)
		RefreshRowStyle(tab, ActiveTabId == tab.Id)
	else
		SelectTab(tab.Id)
	end
end

local function BuildInterface()
	local existing = playerGui:FindFirstChild("TabsBarGUI")
	if existing then
		existing:Destroy()
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "TabsBarGUI"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.DisplayOrder = 20
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = playerGui
	UI.ScreenGui = screenGui

	local container = Instance.new("Frame")
	container.Name = "ScaleContainer"
	container.AnchorPoint = Vector2.new(0.5, 0.5)
	container.Position = UDim2.new(0.5, 0, 0.5, 0)
	container.Size = UDim2.new(0, SIZES.RootWidth, 0, SIZES.RootHeight)
	container.BackgroundTransparency = 1
	container.BorderSizePixel = 0
	container.ZIndex = 1
	container.Parent = screenGui

	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 1
	uiScale.Parent = container
	UI.Scale = uiScale
	UI.Container = container

	local shadow = Instance.new("Frame")
	shadow.Name = "Shadow"
	shadow.AnchorPoint = Vector2.new(0.5, 0.5)
	shadow.Position = UDim2.new(0.5, 0, 0.5, 12)
	shadow.Size = UDim2.new(0, SIZES.RootWidth, 0, SIZES.RootHeight)
	shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	shadow.BackgroundTransparency = 0.45
	shadow.BorderSizePixel = 0
	shadow.ZIndex = 1
	AddCorner(shadow, SIZES.CornerRoot)
	shadow.Parent = container

	local root = Instance.new("Frame")
	root.Name = "Root"
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.new(0.5, 0, 0.5, 0)
	root.Size = UDim2.new(0, SIZES.RootWidth, 0, SIZES.RootHeight)
	root.BackgroundColor3 = PALETTE.Background
	root.BorderSizePixel = 0
	root.ClipsDescendants = true
	root.ZIndex = 2
	AddCorner(root, SIZES.CornerRoot)
	AddStroke(root, PALETTE.OuterBorder, 1)
	root.Parent = container
	UI.Root = root

	local rail = Instance.new("Frame")
	rail.Name = "Rail"
	rail.Position = UDim2.new(0, 0, 0, 0)
	rail.Size = UDim2.new(0, SIZES.RailWidth, 1, 0)
	rail.BackgroundColor3 = PALETTE.Rail
	rail.BorderSizePixel = 0
	rail.ZIndex = 1
	rail.Parent = root
	UI.Rail = rail

	local railDivider = Instance.new("Frame")
	railDivider.Name = "RailDivider"
	railDivider.Position = UDim2.new(0, SIZES.RailWidth, 0, 0)
	railDivider.Size = UDim2.new(0, 1, 1, 0)
	railDivider.BackgroundColor3 = PALETTE.BorderSoft
	railDivider.BorderSizePixel = 0
	railDivider.ZIndex = 2
	railDivider.Parent = root

	local logo = CreateButton(rail, {
		Text = "⚙",
		Font = Enum.Font.ArialBold,
		TextSize = 24,
		Color = Hex("#151515"),
		Bg = PALETTE.White,
		Size = UDim2.new(0, 38, 0, 38),
		Position = UDim2.new(0, (SIZES.RailWidth - 38) / 2, 0, 14),
		Corner = 11,
		ZIndex = 2,
	})
	logo.MouseEnter:Connect(function()
		TweenObj(logo, { BackgroundColor3 = PALETTE.LogoHover }, 0.15)
	end)
	logo.MouseLeave:Connect(function()
		TweenObj(logo, { BackgroundColor3 = PALETTE.White }, 0.15)
	end)
	logo.Activated:Connect(function()
		TweenObj(logo, { BackgroundColor3 = Hex("#DADADA") }, 0.08)
		task.delay(0.1, function()
			TweenObj(logo, { BackgroundColor3 = PALETTE.White }, 0.15)
		end)
	end)
	UI.Logo = logo

	BuildRailItems()

	local sidebar = Instance.new("Frame")
	sidebar.Name = "Sidebar"
	sidebar.Position = UDim2.new(0, SIZES.RailWidth, 0, 0)
	sidebar.Size = UDim2.new(0, SIZES.SidebarWidth, 1, 0)
	sidebar.BackgroundColor3 = PALETTE.Sidebar
	sidebar.BorderSizePixel = 0
	sidebar.ZIndex = 1
	sidebar.Parent = root
	UI.Sidebar = sidebar

	UI.CasesLabel = CreateLabel(sidebar, {
		Text = "Cases",
		Font = Enum.Font.GothamBold,
		TextSize = 17,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(0, 160, 0, 30),
		Position = UDim2.new(0, 16, 0, 12),
		ZIndex = 2,
	})

	local sidebarScroll = Instance.new("ScrollingFrame")
	sidebarScroll.Name = "SidebarScroll"
	sidebarScroll.BackgroundTransparency = 1
	sidebarScroll.BorderSizePixel = 0
	sidebarScroll.Position = UDim2.new(0, 0, 0, 54)
	sidebarScroll.Size = UDim2.new(1, 0, 1, -54)
	sidebarScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	sidebarScroll.ScrollBarThickness = 0
	sidebarScroll.ZIndex = 1
	sidebarScroll.Parent = sidebar
	UI.SidebarScroll = sidebarScroll

	local mainX = SIZES.RailWidth + SIZES.SidebarWidth + SIZES.MainMargin
	local mainPanel = Instance.new("Frame")
	mainPanel.Name = "MainPanel"
	mainPanel.Position = UDim2.new(0, mainX, 0, SIZES.MainMargin)
	mainPanel.Size = UDim2.new(1, -(mainX + SIZES.MainMargin), 1, -(SIZES.MainMargin * 2))
	mainPanel.BackgroundColor3 = PALETTE.MainPanel
	mainPanel.BorderSizePixel = 0
	mainPanel.ClipsDescendants = true
	mainPanel.ZIndex = 1
	AddCorner(mainPanel, SIZES.CornerMain)
	AddStroke(mainPanel, PALETTE.Border, 1)
	mainPanel.Parent = root
	UI.MainPanel = mainPanel

	CreateLabel(mainPanel, {
		Text = "St. Aurelia General",
		Font = Enum.Font.Gotham,
		TextSize = 13,
		Color = PALETTE.SecondaryText,
		Size = UDim2.new(0, 170, 0, 42),
		Position = UDim2.new(0, 20, 0, 2),
		ZIndex = 2,
	})
	CreateLabel(mainPanel, {
		Text = "/",
		Font = Enum.Font.Gotham,
		TextSize = 13,
		Color = PALETTE.MutedIcon,
		Size = UDim2.new(0, 14, 0, 42),
		Position = UDim2.new(0, 194, 0, 2),
		ZIndex = 2,
	})
	UI.Breadcrumb2 = CreateLabel(mainPanel, {
		Text = "Discharge Planner",
		Font = Enum.Font.GothamSemibold,
		TextSize = 13,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(0, 320, 0, 42),
		Position = UDim2.new(0, 212, 0, 2),
		ZIndex = 2,
	})

	local headerDivider = Instance.new("Frame")
	headerDivider.Name = "HeaderDivider"
	headerDivider.Position = UDim2.new(0, 20, 0, 46)
	headerDivider.Size = UDim2.new(1, -40, 0, 1)
	headerDivider.BackgroundColor3 = PALETTE.Divider
	headerDivider.BorderSizePixel = 0
	headerDivider.ZIndex = 1
	headerDivider.Parent = mainPanel

	UI.Title = CreateLabel(mainPanel, {
		Text = "Discharge Planner",
		Font = Enum.Font.GothamBold,
		TextSize = 30,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(0, 640, 0, 38),
		Position = UDim2.new(0, 20, 0, 58),
		ZIndex = 2,
	})

	UI.Subtitle = CreateLabel(mainPanel, {
		Text = "Agents prepare each discharge. A clinician signs off before the patient leaves.",
		Font = Enum.Font.Gotham,
		TextSize = 14,
		Color = PALETTE.SecondaryText,
		Size = UDim2.new(0, 760, 0, 20),
		Position = UDim2.new(0, 20, 0, 100),
		ZIndex = 2,
	})

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Position = UDim2.new(0, 0, 0, 126)
	content.Size = UDim2.new(1, 0, 1, -126)
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.ZIndex = 1
	content.Parent = mainPanel
	UI.Content = content

	UserInputService.InputChanged:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			OnDragInputChanged(input)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		OnDragInputEnded(input)
	end)
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if ListeningBind then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				local refs = ListeningBind
				ListeningBind = nil
				refs.Set(input.KeyCode, true)
			end
			return
		end
		if gameProcessed then
			return
		end
		if Settings.ToggleKey and input.KeyCode == Settings.ToggleKey and not UserInputService:GetFocusedTextBox() then
			if UI.Container then
				UI.Container.Visible = not UI.Container.Visible
			end
		end
	end)

	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(RefreshResponsive)
	end
	RefreshResponsive()
end

local function BuildDemo()
	local rootGroupId = CreateGroup("root", nil)

	AddTab(rootGroupId, {
		Id = "all",
		Name = "All",
		Icon = "☰",
		Count = 60,
		Instant = true,
		Title = "Discharge Planner",
		Subtitle = "Agents prepare each discharge. A clinician signs off before the patient leaves.",
		Columns = DEMO_COLUMNS_ALL,
	})
	AddTab(rootGroupId, {
		Id = "archived",
		Name = "Archived",
		Icon = "▣",
		Count = 0,
		Instant = true,
		Title = "Archived",
		Subtitle = "Cases you archived. Restore one any time.",
		Columns = {
			{ Title = "Archived", Cards = {} },
		},
	})

	local statusGroupId = CreateGroup("status", "Status")
	AddTab(statusGroupId, { Id = "status-new", Name = "New", Icon = "✦", Count = 11, Instant = true, CodePrefix = "NEW" })
	AddTab(statusGroupId, { Id = "status-open", Name = "Open", Icon = "○", Count = 31, Instant = true, CodePrefix = "OPEN" })
	AddTab(statusGroupId, { Id = "status-needs", Name = "Needs approval", Icon = "◉", Count = 7, Instant = true, CodePrefix = "REV" })
	AddTab(statusGroupId, { Id = "status-solved", Name = "Solved", Icon = "✓", Count = 11, Instant = true, CodePrefix = "DONE" })

	local departmentGroupId = CreateGroup("department", "Department")
	AddTab(departmentGroupId, { Id = "dept-ed", Name = "ED", Icon = "✚", Count = 12, Instant = true, CodePrefix = "ED" })
	AddTab(departmentGroupId, { Id = "dept-icu", Name = "ICU", Icon = "♥", Count = 17, Instant = true, CodePrefix = "ICU" })
	AddTab(departmentGroupId, { Id = "dept-surgery", Name = "Surgery", Icon = "✂", Count = 17, Instant = true, CodePrefix = "SURG" })
	AddTab(departmentGroupId, { Id = "dept-peds", Name = "Pediatrics", Icon = "☺", Count = 14, Instant = true, CodePrefix = "PEDS" })
	AddTab(departmentGroupId, { Id = "dept-pharmacy", Name = "Pharmacy", Icon = "⚕", Count = 2, Instant = true, CodePrefix = "PHARM" })

	Settings.ToggleKey = Enum.KeyCode.G

	local libraryGroupId = CreateGroup("library", "Library")

	AddTab(libraryGroupId, {
		Id = "library-controls",
		Name = "Controls",
		Icon = "⚙",
		Instant = true,
		Title = "Controls",
		Subtitle = "Every control here is live and wired to the interface.",
		Sections = {
			{
				Title = "Interface",
				Subtitle = "These settings change the real UI right now",
				Controls = {
					{
						Type = "Toggle",
						Id = "anim-toggle",
						Text = "Animations",
						Desc = "Smooth transitions across the whole GUI",
						Default = true,
						Callback = function(v)
							Settings.Animations = v
						end,
					},
					{
						Type = "Toggle",
						Id = "counts-toggle",
						Text = "Sidebar counts",
						Default = true,
						Callback = function(v)
							Settings.CountsVisible = v
							RefreshCountsVisibility()
						end,
					},
					{
						Type = "Toggle",
						Id = "compact-toggle",
						Text = "Compact sidebar",
						Desc = "Icon only sidebar, auto enables on small screens",
						Default = false,
						Callback = function(v)
							Settings.Compact = v
							RefreshResponsive()
						end,
					},
					{
						Type = "Slider",
						Id = "width-slider",
						Text = "Sidebar width",
						Min = 160,
						Max = 300,
						Value = 230,
						Increment = 2,
						Suffix = "px",
						Callback = function(v)
							Settings.SidebarWidth = v
							ApplySidebarWidth()
							LayoutSidebar(false)
						end,
					},
					{
						Type = "Slider",
						Id = "scale-slider",
						Text = "UI scale override",
						Min = 50,
						Max = 110,
						Value = 100,
						Increment = 1,
						Suffix = "%",
						Callback = function(v)
							Settings.ScaleOverride = v / 100
							if UI.Scale then
								UI.Scale.Scale = v / 100
							end
						end,
					},
				},
			},
			{
				Title = "Actions",
				Controls = {
					{
						Type = "Button",
						Text = "Open a random tab",
						Style = "Primary",
						Callback = function()
							local ids = {}
							for id in pairs(TabsById) do
								table.insert(ids, id)
							end
							if #ids > 0 then
								SelectTab(ids[math.random(#ids)])
							end
						end,
					},
					{
						Type = "Button",
						Text = "Clear clipboard badge",
						Style = "Secondary",
						Callback = function()
							SetRailBadge("clipboard", nil)
						end,
					},
					{
						Type = "Button",
						Text = "Restore badge",
						Style = "Secondary",
						Callback = function()
							SetRailBadge("clipboard", "8")
						end,
					},
					{
						Type = "Button",
						Text = "Reset all settings",
						Style = "Danger",
						Callback = function()
							ResetSettings()
						end,
					},
				},
			},
		},
	})

	AddTab(libraryGroupId, {
		Id = "library-appearance",
		Name = "Appearance",
		Icon = "●",
		Instant = true,
		Title = "Appearance",
		Subtitle = "Theme changes apply instantly everywhere.",
		Sections = {
			{
				Title = "Accent color",
				Subtitle = "Updates cards, toggles, sliders, badge and buttons",
				Controls = {
					{
						Type = "Dropdown",
						Id = "accent-dropdown",
						Text = "Accent theme",
						Options = { "Orange", "Red", "Pink", "Purple", "Blue", "Teal", "Green", "Yellow" },
						Value = "Orange",
						Callback = function(theme)
							local themes = {
								Orange = Hex("#FFB52E"),
								Red = Hex("#FF5A5A"),
								Pink = Hex("#FF7AB8"),
								Purple = Hex("#A78BFA"),
								Blue = Hex("#4DA3FF"),
								Teal = Hex("#38E1D4"),
								Green = Hex("#4ADE80"),
								Yellow = Hex("#FDE047"),
							}
							if themes[theme] then
								SetAccent(themes[theme])
							end
						end,
					},
					{
						Type = "ColorPicker",
						Id = "accent-picker",
						Text = "Custom accent",
						Value = Hex("#FFB52E"),
						Callback = function(color)
							SetAccent(color)
						end,
					},
				},
			},
			{
				Title = "Shape",
				Controls = {
					{
						Type = "Slider",
						Id = "corner-slider",
						Text = "Corner radius",
						Min = 0,
						Max = 20,
						Value = 12,
						Increment = 1,
						Suffix = "px",
						Callback = function(v)
							SetCornerRadius("card", v)
							SetCornerRadius("row", v)
						end,
					},
					{
						Type = "Toggle",
						Id = "cardhover-toggle",
						Text = "Card hover effect",
						Default = true,
						Callback = function(v)
							Settings.CardHover = v
						end,
					},
					{ Type = "Divider" },
					{
						Type = "Label",
						Text = "Tip: click any patient card on the All tab to advance its progress. Click a full card to move it to the next column.",
						Height = 40,
					},
				},
			},
		},
	})

	AddTab(libraryGroupId, {
		Id = "library-input",
		Name = "Input",
		Icon = "✎",
		Instant = true,
		Title = "Input & keys",
		Subtitle = "Text fields and keybinds are fully functional.",
		Sections = {
			{
				Title = "Search",
				Subtitle = "Filters the sidebar tabs as you type",
				Controls = {
					{
						Type = "Textbox",
						Id = "search-box",
						Text = "Filter tabs",
						Placeholder = "Type to filter...",
						OnChanged = function(text)
							SetTabFilter(text)
						end,
					},
					{
						Type = "Button",
						Text = "Clear filter",
						Style = "Secondary",
						Callback = function()
							SetControlById("search-box", "", false)
							SetTabFilter("")
						end,
					},
				},
			},
			{
				Title = "Keybinds",
				Controls = {
					{
						Type = "Keybind",
						Id = "visibility-key",
						Text = "Toggle interface",
						Key = Enum.KeyCode.G,
						Callback = function(key)
							Settings.ToggleKey = key
						end,
					},
					{
						Type = "Label",
						Text = "Click the bind, then press any key. Press your bind anywhere outside a text field to hide or show the whole interface.",
						Height = 40,
					},
				},
			},
			{
				Title = "Rename",
				Controls = {
					{
						Type = "Textbox",
						Id = "rename-box",
						Text = "Rename active tab",
						Placeholder = "New name + Enter",
						Callback = function(text)
							if text ~= "" and ActiveTabId then
								RenameTab(ActiveTabId, text)
							end
						end,
					},
				},
			},
		},
	})

	UpdateSummaryCounts()
	RefreshResponsive()
end

local TabsBarGUI = {
	Palette = PALETTE,
	Sizes = SIZES,
	Settings = Settings,

	AddGroup = function(name)
		return CreateGroup(NextId("group"), name)
	end,

	AddTab = AddTab,
	RemoveTab = RemoveTab,
	RenameTab = RenameTab,
	SetTabCount = SetTabCount,
	MoveTab = MoveTab,

	SelectTab = function(tabId)
		SelectTab(tabId, false)
	end,
	GetActiveTab = function()
		return ActiveTabId
	end,

	AddColumn = AddColumn,
	AddCard = AddCardToColumn,

	SetControl = SetControlById,
	GetControl = function(id)
		return ControlRefs[id]
	end,

	SetAccent = function(color)
		if type(color) == "string" then
			SetAccent(Hex(color))
		else
			SetAccent(color)
		end
	end,

	SetCompact = function(v)
		Settings.Compact = v and true or false
		RefreshResponsive()
	end,

	SetSidebarWidth = function(v)
		Settings.SidebarWidth = v
		ApplySidebarWidth()
		LayoutSidebar(false)
	end,

	SetTabFilter = SetTabFilter,
	ResetSettings = ResetSettings,

	ToggleInterface = function()
		if UI.Container then
			UI.Container.Visible = not UI.Container.Visible
		end
	end,

	SelectRailItem = function(railId)
		SelectRailItem(railId, false)
	end,
	SetRailBadge = SetRailBadge,

	Destroy = function()
		if UI.ScreenGui then
			UI.ScreenGui:Destroy()
			UI.ScreenGui = nil
		end
	end,
}

BuildInterface()
BuildDemo()
SelectRailItem("discharge", true)
SelectTab("all", true)
RefreshResponsive()

return TabsBarGUI
