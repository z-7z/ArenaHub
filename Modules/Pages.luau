local Theme = require(script.Parent:WaitForChild("Theme"))
local State = require(script.Parent:WaitForChild("State"))
local Utils = require(script.Parent:WaitForChild("Utils"))
local Widgets = require(script.Parent:WaitForChild("Widgets"))

local PALETTE = Theme.Palette
local SIZES = Theme.Sizes

local Pages = {}

local SAMPLE_NAMES = {
	"Liam Carter", "Sofia Mendes", "Noah Kim", "Ava Novak",
	"Omar Haddad", "Mia Rossi", "Lucas Meyer", "Yuki Tanaka",
	"Ethan Brooks", "Lena Fischer", "Hugo Santos", "Priya Nair",
	"Mateo Ruiz", "Ines Duarte", "Jonas Weber", "Sara Lindqvist",
}

function Pages.BuildCard(listFrame, cardDef, tab, columnIndex)
	local card = Utils.CreateButton(listFrame, {
		Size = UDim2.new(1, 0, 0, SIZES.CardHeight),
		Bg = PALETTE.Card,
		Corner = SIZES.CornerCard,
		CornerKind = "card",
		ZIndex = 1,
	})
	card.Name = "Card"
	local stroke = Utils.AddStroke(card, PALETTE.CardBorder, 1)

	Utils.CreateLabel(card, {
		Text = cardDef.Name or "Untitled",
		Font = Enum.Font.GothamSemibold,
		TextSize = 15,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(0, 220, 0, 20),
		Position = UDim2.new(0, 14, 0, 10),
		ZIndex = 2,
	})

	Utils.CreateLabel(card, {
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
		Utils.AddCorner(segment, 2)
		segment.Parent = card
		Utils.RegisterAccent(segment, "bg")
		table.insert(segments, segment)
	end

	local function refreshSegments()
		for i, segment in ipairs(segments) do
			segment.BackgroundColor3 = i <= (cardDef.Progress or 0) and PALETTE.Accent or PALETTE.SegmentEmpty
		end
	end

	Utils.CreateLabel(card, {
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
		if not Theme.Settings.CardHover then
			return
		end
		Utils.TweenObj(card, { BackgroundColor3 = PALETTE.CardHover }, 0.15)
		Utils.TweenObj(stroke, { Color = PALETTE.CardBorderHover }, 0.15)
	end)
	card.MouseLeave:Connect(function()
		Utils.TweenObj(card, { BackgroundColor3 = PALETTE.Card }, 0.15)
		Utils.TweenObj(stroke, { Color = PALETTE.CardBorder }, 0.15)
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
			Pages.BuildCard(nextRefs.List, cardDef, tab, columnIndex + 1)
			card:Destroy()
		else
			cardDef.Progress = 1
			refreshSegments()
		end
	end)

	return card
end

function Pages.BuildColumn(scrollFrame, tab, colDef, order)
	colDef.Cards = colDef.Cards or {}

	local column = Instance.new("Frame")
	column.Name = "Column"
	column.Size = UDim2.new(0, SIZES.ColumnWidth, 1, 0)
	column.LayoutOrder = order
	column.BackgroundColor3 = PALETTE.ColumnBg
	column.BorderSizePixel = 0
	Utils.AddCorner(column, SIZES.CornerCard, "card")
	Utils.AddStroke(column, PALETTE.Divider, 1)

	Utils.CreateLabel(column, {
		Text = colDef.Title or "Column",
		Font = Enum.Font.GothamSemibold,
		TextSize = 13,
		Color = PALETTE.TrackText,
		Size = UDim2.new(0, 200, 0, 20),
		Position = UDim2.new(0, 16, 0, 12),
		ZIndex = 2,
	})

	local countLabel = Utils.CreateLabel(column, {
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
		Pages.BuildCard(list, cardDef, tab, order)
	end

	list.Parent = column
	column.Parent = scrollFrame

	return { Frame = column, List = list, CountLabel = countLabel, Def = colDef }
end

function Pages.BuildKanbanPage(tab, columns)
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
		tab.ColumnRefs[i] = Pages.BuildColumn(scroll, tab, colDef, i)
	end

	scroll.Parent = page
	page.Parent = State.UI.Content
	tab.PageRefs = { List = scroll, Type = "kanban" }

	return page
end

function Pages.GenerateGenericColumns(tab)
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
			Time = Utils.FormatTime(seconds),
		}
	end

	return {
		{ Title = "Queue", Cards = { makeCard(1), makeCard(2), makeCard(3) } },
		{ Title = "In progress", Cards = { makeCard(4), makeCard(5) } },
	}
end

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
	if tab.Def.Sections then
		tab.SectionsData = tab.Def.Sections
		local page = Pages.BuildControlsPage(tab, tab.Def.Sections)
		State.PagesByTabId[tab.Id] = page
		return
	end
	local columns = tab.Def.Columns
	if not columns then
		columns = Pages.GenerateGenericColumns(tab)
	end
	tab.ColumnsData = columns
	local page = Pages.BuildKanbanPage(tab, columns)
	State.PagesByTabId[tab.Id] = page
end

return Pages
