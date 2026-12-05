--[[
	===========================================================================
	TabsBarGUI — Roblox Tabs Bar GUI (Luau only, Instance API only)
	===========================================================================

	طريقة التشغيل:
	  1) في Roblox Studio أنشئ LocalScript داخل StarterPlayerScripts
	  2) الصق هذا الملف كاملاً داخله
	  3) اضغط Play — ستظهر الواجهة مباشرة (Demo مطابق للصورة المرجعية)

	الواجهة مبنية بالكامل بـ Instance.new بدون أي صور أو مكتبات خارجية.
	الأيقونات رموز نصية (Unicode) مضمّنة في الخطوط، ويمكنك تغيير أي أيقونة
	من مكان تعريف كل Tab / Rail Item (حقل Icon).

	أهم الأجزاء في الملف:
	  - CONFIG (PALETTE + SIZES) في الأعلى: كل الألوان والأبعاد من مكان واحد.
	  - BuildInterface : بناء الهيكل (Rail + Sidebar + Main Panel)
	  - LayoutSidebar  : محرك ترتيب صفوف الـ Sidebar (مجموعات + سحب وإفلات)
	  - TabsBarGUI API : واجهات عامة (AddTab / RemoveTab / MoveTab ...)
	  - BuildDemo      : بيانات الـ Demo المطابقة للصورة (في نهاية الملف)
	===========================================================================
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ===========================================================================
-- CONFIG — Color Palette (مطابقة للتصميم المرجعي)
-- ===========================================================================

local function Hex(code)
	local r = tonumber(string.sub(code, 2, 3), 16) or 0
	local g = tonumber(string.sub(code, 4, 5), 16) or 0
	local b = tonumber(string.sub(code, 6, 7), 16) or 0
	return Color3.fromRGB(r, g, b)
end

local PALETTE = {
	Background = Hex("#080808"), -- خلفية الواجهة الرئيسية
	Sidebar = Hex("#090909"), -- خلفية الشريط الجانبي
	Rail = Hex("#090909"), -- خلفية شريط الأيقونات الأيسر
	MainPanel = Hex("#111111"), -- خلفية اللوحة الرئيسية
	Card = Hex("#202020"), -- خلفية البطاقات
	Selected = Hex("#303030"), -- خلفية العنصر المحدد (Rail)
	PrimaryText = Hex("#F2F2F2"), -- النص الأساسي
	SecondaryText = Hex("#858585"), -- النص الثانوي
	Accent = Hex("#FFB52E"), -- البرتقالي (تقدم / شارة)
	Border = Hex("#242424"), -- الحدود الأساسية

	-- درجات مشتقة مستخدمة داخلياً
	OuterBorder = Hex("#2E2E2E"),
	CardBorder = Hex("#2A2A2A"),
	Divider = Hex("#1F1F1F"),
	BorderSoft = Hex("#1C1C1C"),
	Hover = Hex("#161616"),
	CardHover = Hex("#262626"),
	CardBorderHover = Hex("#343434"),
	RowActive = Hex("#1E1E1E"),
	ColumnBg = Hex("#0E0E0E"),
	SegmentEmpty = Hex("#383838"),
	TrackText = Hex("#BDBDBD"),
	MutedIcon = Hex("#555555"),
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

-- ===========================================================================
-- Helpers
-- ===========================================================================

local function AddCorner(obj, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = obj
	return corner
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

local function TweenObj(obj, props, duration, style, direction)
	local tween = TweenService:Create(
		obj,
		TweenInfo.new(duration or 0.2, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out),
		props
	)
	tween:Play()
	return tween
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
		AddCorner(button, o.Corner)
	end
	button.Parent = parent
	return button
end

local function FormatTime(totalSeconds)
	local minutes = math.floor(totalSeconds / 60)
	local seconds = totalSeconds % 60
	return string.format("%02d:%02d", minutes, seconds)
end

-- ===========================================================================
-- State
-- ===========================================================================

local UI = {} -- مراجع عناصر الواجهة (ScreenGui, Root, Title, ...)
local Groups = {} -- قائمة المجموعات بالترتيب: {Id, Name, Collapsed, TabIds, HeaderRefs, AddRefs}
local GroupById = {}
local TabsById = {} -- {Id, Name, Icon, Count, GroupId, Def, RowRefs, PageTitle, PageSubtitle, ColumnsData, ColumnRefs, PageRefs}
local PagesByTabId = {}
local RailById = {} -- {Id, Root, Icon, Badge, BadgeLabel}

local ActiveTabId = nil
local SelectedRailId = nil
local DragState = nil -- {TabId, Dragging, StartMouseY, GrabOffset, CurrentY}
local HeaderToken = 0

local IdCounter = 0
local NewTabCounter = 0

local function NextId(prefix)
	IdCounter = IdCounter + 1
	return prefix .. "-" .. IdCounter
end

-- تعريفات أمامية للدوال المتبادلة الاستدعاء
local LayoutSidebar, SelectTab, AddTab, RemoveTab, RefreshRowStyle
local UpdateSummaryCounts, CreatePageForTab, SelectRailItem, SetRailBadge

-- ===========================================================================
-- Demo Data (مطابق للصورة المرجعية)
-- ===========================================================================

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

-- ===========================================================================
-- Sidebar Layout Engine
-- يرتب صفوف المجموعات والتبويبات يدوياً (absolute) مع Tween ناعم،
-- ويدعم استثناء صف أثناء السحب لإعادة الترتيب الحية.
-- ===========================================================================

function LayoutSidebar(animate, excludeTabId, duration)
	if not UI.SidebarScroll then
		return 0
	end
	local dur = duration or 0.2
	local y = 8

	local function place(obj, target)
		if animate then
			TweenObj(obj, { Position = target }, dur)
		else
			obj.Position = target
		end
	end

	for _, group in ipairs(Groups) do
		if group.HeaderRefs then
			place(group.HeaderRefs.Root, UDim2.new(0, 12, 0, y))
			y = y + SIZES.GroupHeaderHeight + 4
		end

		if not group.Collapsed then
			for _, tabId in ipairs(group.TabIds) do
				local tab = TabsById[tabId]
				if tab and tab.RowRefs and tabId ~= excludeTabId then
					place(tab.RowRefs.Root, UDim2.new(0, 12, 0, y))
					y = y + SIZES.RowHeight + SIZES.RowGap
				end
			end
			if group.AddRefs then
				place(group.AddRefs.Root, UDim2.new(0, 12, 0, y))
				y = y + SIZES.RowHeight + SIZES.RowGap
			end
		end
	end

	UI.SidebarScroll.CanvasSize = UDim2.new(0, 0, 0, y + 16)
	return y
end

-- ===========================================================================
-- Row Styles
-- ===========================================================================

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
	-- عداد تبويب "All" = مجموع تبويبات مجموعة Status (كما في الصورة: 60)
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

-- ===========================================================================
-- Sidebar: Group Headers / Add Rows / Tab Rows
-- ===========================================================================

local function CreateGroupHeader(group)
	local root = CreateButton(UI.SidebarScroll, {
		Size = UDim2.new(0, SIZES.SidebarWidth - 24, 0, SIZES.GroupHeaderHeight),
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
	local root = CreateButton(UI.SidebarScroll, {
		Size = UDim2.new(0, SIZES.SidebarWidth - 24, 0, SIZES.RowHeight),
		Position = UDim2.new(0, 12, 0, -400),
		Transparency = 1,
		Corner = SIZES.CornerRow,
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
	local root = CreateButton(UI.SidebarScroll, {
		Size = UDim2.new(0, SIZES.SidebarWidth - 24, 0, SIZES.RowHeight),
		Position = UDim2.new(0, 12, 0, -400),
		Bg = PALETTE.RowActive,
		Transparency = 1,
		Corner = SIZES.CornerRow,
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
		deleteBtn.Visible = true
		count.Visible = false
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
		deleteBtn.Visible = false
		count.Visible = tab.Count ~= nil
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

	-- بداية السحب (الاختيار يتم عند الإفلات بدون سحب — انظر OnDragInputEnded)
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

-- ===========================================================================
-- Tabs API (داخلية) — Add / Remove / Rename / Count / Move
-- ===========================================================================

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
		RowRefs = nil,
		ColumnsData = nil,
		ColumnRefs = {},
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

	if def.Instant then
		LayoutSidebar(false)
	else
		LayoutSidebar(false)
		local y = tab.RowRefs.Root.Position.Y.Offset
		tab.RowRefs.Root.Position = UDim2.new(0, -6, 0, y)
		TweenObj(tab.RowRefs.Root, { Position = UDim2.new(0, 12, 0, y) }, 0.25)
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
	tab.RowRefs.Count.Visible = count ~= nil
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

-- ===========================================================================
-- Pages & Cards
-- ===========================================================================

local function BuildCard(listFrame, cardDef)
	local card = Instance.new("Frame")
	card.Name = "Card"
	card.Size = UDim2.new(1, 0, 0, SIZES.CardHeight)
	card.BackgroundColor3 = PALETTE.Card
	card.BorderSizePixel = 0
	AddCorner(card, SIZES.CornerCard)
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

	-- مؤشر التقدم: مقاطع صغيرة برتقالية (كما في الصورة)
	local progress = math.clamp(cardDef.Progress or 0, 0, 5)
	for i = 1, 5 do
		local segment = Instance.new("Frame")
		segment.BorderSizePixel = 0
		segment.BackgroundColor3 = i <= progress and PALETTE.Accent or PALETTE.SegmentEmpty
		segment.Size = UDim2.new(0, 18, 0, 4)
		segment.Position = UDim2.new(0, 14 + (i - 1) * 22, 0, 62)
		segment.ZIndex = 2
		AddCorner(segment, 2)
		segment.Parent = card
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
		TweenObj(card, { BackgroundColor3 = PALETTE.CardHover }, 0.15)
		TweenObj(stroke, { Color = PALETTE.CardBorderHover }, 0.15)
	end)
	card.MouseLeave:Connect(function()
		TweenObj(card, { BackgroundColor3 = PALETTE.Card }, 0.15)
		TweenObj(stroke, { Color = PALETTE.CardBorder }, 0.15)
	end)

	card.Parent = listFrame
	return card
end

local function BuildColumn(scrollFrame, colDef, order)
	colDef.Cards = colDef.Cards or {}

	local column = Instance.new("Frame")
	column.Name = "Column"
	column.Size = UDim2.new(0, SIZES.ColumnWidth, 1, 0)
	column.LayoutOrder = order
	column.BackgroundColor3 = PALETTE.ColumnBg
	column.BorderSizePixel = 0
	AddCorner(column, SIZES.CornerCard)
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
		BuildCard(list, cardDef)
	end

	list.Parent = column
	column.Parent = scrollFrame

	return { Frame = column, List = list, CountLabel = countLabel, Def = colDef }
end

function BuildKanbanPage(tab, columns)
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
		tab.ColumnRefs[i] = BuildColumn(scroll, colDef, i)
	end

	scroll.Parent = page
	page.Parent = UI.Content
	tab.PageRefs = { List = scroll }

	return page
end

function GenerateGenericColumns(tab)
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

function CreatePageForTab(tab)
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
	if not tab or not tab.PageRefs then
		return
	end
	colDef.Cards = colDef.Cards or {}
	table.insert(tab.ColumnsData, colDef)
	local refs = BuildColumn(tab.PageRefs.List, colDef, #tab.ColumnsData)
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
	BuildCard(refs.List, cardDef)
	refs.CountLabel.Text = tostring(#refs.Def.Cards)
end

-- ===========================================================================
-- Tab Selection + Header
-- ===========================================================================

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

-- ===========================================================================
-- Left Rail (Navigation Bar)
-- ===========================================================================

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

-- ===========================================================================
-- Drag & Drop Reordering (Sidebar)
-- ===========================================================================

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

	-- حساب نقطة بداية صفوف هذه المجموعة في التخطيط الحالي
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
				y = y + (#g.TabIds * (SIZES.RowHeight + SIZES.RowGap))
				if g.AddRefs then
					y = y + SIZES.RowHeight + SIZES.RowGap
				end
			end
		end
	end

	local insertIndex = 1
	for i, _ in ipairs(group.TabIds) do
		local center = y + (i - 1) * (SIZES.RowHeight + SIZES.RowGap) + SIZES.RowHeight / 2
		if draggedCenterY > center then
			insertIndex = i + 1
		else
			break
		end
	end

	table.insert(group.TabIds, insertIndex, tab.Id)
end

local function OnDragInputChanged(input)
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

	tab.RowRefs.Root.Position = UDim2.new(0, 12, 0, newY)
	DragState.CurrentY = newY

	-- الصفوف الأخرى تتحرك بسلاسة لتفسح مكاناً للصف المسحوب
	LayoutSidebar(true, tab.Id, 0.12)
end

local function OnDragInputEnded(input)
	if not DragState then
		return
	end
	if input.UserInputType ~= Enum.UserInputType.MouseButton1
		and input.UserInputType ~= Enum.UserInputType.Touch then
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

-- ===========================================================================
-- Build Interface (الهيكل الكامل)
-- ===========================================================================

local function UpdateResponsiveScale()
	local camera = workspace.CurrentCamera
	if not camera or not UI.Scale then
		return
	end
	local viewport = camera.ViewportSize
	local scale = math.min(viewport.X / 1240, viewport.Y / 800)
	scale = math.clamp(scale, 0.45, 1.05)
	TweenObj(UI.Scale, { Scale = scale }, 0.2)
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

	-- حاوية قابلة للتصغير عبر UIScale حسب حجم الشاشة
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

	-- ظل خفيف خلف اللوحة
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

	-- اللوحة الرئيسية الخارجية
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

	-- ------------------------------------------------------------------
	-- 1) Left Navigation Rail
	-- ------------------------------------------------------------------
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

	-- شعار أعلى الـ Rail (مربع أبيض كما في الصورة)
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

	-- ------------------------------------------------------------------
	-- 2) Tabs Sidebar
	-- ------------------------------------------------------------------
	local sidebar = Instance.new("Frame")
	sidebar.Name = "Sidebar"
	sidebar.Position = UDim2.new(0, SIZES.RailWidth, 0, 0)
	sidebar.Size = UDim2.new(0, SIZES.SidebarWidth, 1, 0)
	sidebar.BackgroundColor3 = PALETTE.Sidebar
	sidebar.BorderSizePixel = 0
	sidebar.ZIndex = 1
	sidebar.Parent = root
	UI.Sidebar = sidebar

	CreateLabel(sidebar, {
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

	-- ------------------------------------------------------------------
	-- 3) Main Panel
	-- ------------------------------------------------------------------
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

	-- Breadcrumb: St. Aurelia General / Discharge Planner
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

	-- أحداث السحب وإعادة الترتيب + تجاوب الشاشة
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

	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateResponsiveScale)
	end
	UpdateResponsiveScale()
end

-- ===========================================================================
-- Demo (مطابق للصورة المرجعية)
-- ===========================================================================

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

	UpdateSummaryCounts()
end

-- ===========================================================================
-- Public API
-- ملاحظة: هذا الملف LocalScript واحد جاهز للتشغيل. الدوال التالية متاحة
-- داخل نفس الملف (يمكنك استدعاؤها من قسم Demo أو أي مكان بعده).
-- ===========================================================================

local TabsBarGUI = {
	Palette = PALETTE,
	Sizes = SIZES,

	-- إنشاء مجموعة جديدة في الـ Sidebar (name=nil تعني مجموعة بدون عنوان)
	AddGroup = function(name)
		return CreateGroup(NextId("group"), name)
	end,

	-- إضافة Tab لمجموعة موجودة. def: {Name, Icon, Count, Title, Subtitle, Columns, CodePrefix}
	-- Columns اختياري: { {Title="...", Cards={{Name,Code,Progress,Time}, ...}}, ... }
	-- بدون Columns تُبنى صفحة تلقائية ببطاقات تجريبية.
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

-- ===========================================================================
-- تشغيل تلقائي (Demo) — احذف أو عدّل هذا القسم لواجهتك الخاصة
-- ===========================================================================

BuildInterface()
BuildDemo()
SelectRailItem("discharge", true)
SelectTab("all", true)
LayoutSidebar(false)

return TabsBarGUI
