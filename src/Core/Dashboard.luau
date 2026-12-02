local UserInputService = game:GetService("UserInputService")

local Helpers = require("Utilities.Helpers")
local Icons = require("Utilities.Icons")
local Animations = require("Services.Animations")

local Dashboard = {}

local MONTHS = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep" }
local VALUES = { 2380, 2510, 3049, 2870, 2600, 2910, 2760, 2984, 2895 }
local MONTH_NAMES = {
	"January 2024",
	"February 2024",
	"March 2024",
	"April 2024",
	"May 2024",
	"June 2024",
	"July 2024",
	"August 2024",
	"September 2024",
}

local ROWS = {
	{ Name = "Darlene Stefey", Role = "Marketing", Salary = 478.5, Status = "Paid" },
	{ Name = "Darrell Steward", Role = "Customer Service", Salary = 393.2, Status = "Pending" },
	{ Name = "Bessie Cooper", Role = "Reports", Salary = 252.5, Status = "Paid" },
	{ Name = "Marvin McKinney", Role = "Software Engineer", Salary = 653.1, Status = "Paid" },
	{ Name = "Kristin Watson", Role = "Software Engineer", Salary = 712.4, Status = "Pending" },
	{ Name = "Cody Fisher", Role = "Marketing", Salary = 486.0, Status = "Paid" },
	{ Name = "Esther Howard", Role = "Customer Service", Salary = 331.8, Status = "Paid" },
	{ Name = "Jenny Wilson", Role = "Reports", Salary = 288.3, Status = "Hold" },
}

local AVATAR_COLOURS = {
	Color3.fromRGB(124, 58, 237),
	Color3.fromRGB(219, 39, 119),
	Color3.fromRGB(8, 145, 178),
	Color3.fromRGB(234, 88, 12),
	Color3.fromRGB(67, 56, 202),
	Color3.fromRGB(21, 128, 61),
}

local function initialsOf(name)
	local initials = ""
	for word in string.gmatch(name, "%S+") do
		initials = initials .. string.upper(string.sub(word, 1, 1))
		if #initials >= 2 then
			break
		end
	end
	return initials
end

local function avatarColour(name)
	local total = 0
	for index = 1, #name do
		total = total + string.byte(name, index)
	end
	return AVATAR_COLOURS[(total % #AVATAR_COLOURS) + 1]
end

local function createCard(parent, theme, size, padding)
	local card = Helpers.Create("Frame", {
		BackgroundColor3 = theme:Get("Surface"),
		Size = size,
		Parent = parent,
	})
	Helpers.Corner(card, 14)
	local stroke = Helpers.Stroke(card, theme:Get("Border"), 1, 0.15)
	Helpers.Padding(card, padding or 14)
	theme:Bind(function(colors)
		card.BackgroundColor3 = colors.Surface
		stroke.Color = colors.Border
	end)
	return card
end

local function cardTitle(parent, theme, text, y)
	return Helpers.Label({
		Font = theme:Font("Medium"),
		Text = text,
		TextSize = 12,
		TextColor3 = theme:Get("Text"),
		Position = UDim2.fromOffset(0, y or 0),
		Size = UDim2.new(1, 0, 0, 16),
		Parent = parent,
	})
end

local function buildStatCard(parent, theme, config)
	local card = createCard(parent, theme, UDim2.new(0.38, -6, 1, 0))
	cardTitle(card, theme, config.Title or "Total Payroll Expenses")

	local pill = Helpers.Create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		BackgroundColor3 = theme:Get("SurfaceAlt"),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(42, 18),
		Parent = card,
	})
	Helpers.Corner(pill, 9)
	local pillStroke = Helpers.Stroke(pill, theme:Get("Border"), 1, 0.15)
	Helpers.Label({
		Font = theme:Font("Medium"),
		Text = config.Tag or "Now",
		TextSize = 8,
		TextColor3 = theme:Get("TextMuted"),
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		Parent = pill,
	})

	local value = Helpers.Label({
		Font = theme:Font("Bold"),
		Text = config.Value or "$0.000K",
		TextSize = 25,
		TextColor3 = theme:Get("Text"),
		Position = UDim2.fromOffset(0, 30),
		Size = UDim2.new(1, 0, 0, 32),
		Parent = card,
	})

	local badge = Helpers.Create("Frame", {
		BackgroundColor3 = theme:Get("Positive"),
		BackgroundTransparency = 0.85,
		Position = UDim2.fromOffset(0, 76),
		Size = UDim2.fromOffset(44, 18),
		Parent = card,
	})
	Helpers.Corner(badge, 5)
	local badgeIcon = Icons.Create("arrow-up", 8, theme:Get("Positive"), 1.6)
	badgeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	badgeIcon.Position = UDim2.new(0, 8, 0.5, 0)
	badgeIcon.Parent = badge
	local badgeLabel = Helpers.Label({
		Font = theme:Font("Medium"),
		Text = config.Delta or "2.3%",
		TextSize = 8,
		TextColor3 = theme:Get("Positive"),
		Position = UDim2.fromOffset(13, 0),
		Size = UDim2.new(1, -14, 1, 0),
		Parent = badge,
	})

	local note = Helpers.Label({
		Font = theme:Font("Regular"),
		Text = config.Note or "This month (May 2024)",
		TextSize = 8,
		TextColor3 = theme:Get("TextDim"),
		Position = UDim2.fromOffset(50, 78),
		Size = UDim2.new(1, -50, 0, 14),
		Parent = card,
	})

	theme:Bind(function(colors)
		value.TextColor3 = colors.Text
		pill.BackgroundColor3 = colors.SurfaceAlt
		pillStroke.Color = colors.Border
		badge.BackgroundColor3 = colors.Positive
		badgeLabel.TextColor3 = colors.Positive
		Icons.SetColor(badgeIcon, colors.Positive)
		note.TextColor3 = colors.TextDim
	end)

	if config.Animate ~= false then
		local target = 3.049
		value.Text = "$0.000K"
		Animations.Count(value, 0, target, 0.9, function(number)
			return "$" .. string.format("%.3f", number) .. "K"
		end)
	end

	return card
end

local function buildPeriodCard(parent, theme, config)
	local card = createCard(parent, theme, UDim2.new(0.62, -6, 1, 0))
	local title = cardTitle(card, theme, config.Title or "Payroll Period Breakdown")

	local workingDays = Helpers.Label({
		Font = theme:Font("Medium"),
		Text = tostring(config.WorkingDays or 21),
		TextSize = 14,
		TextColor3 = theme:Get("Text"),
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -86, 0, -1),
		Size = UDim2.fromOffset(30, 16),
		Parent = card,
	})
	Helpers.Label({
		Font = theme:Font("Regular"),
		Text = "Working days",
		TextSize = 8,
		TextColor3 = theme:Get("TextDim"),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -50, 0, 1),
		Size = UDim2.fromOffset(50, 14),
		Parent = card,
	})
	Helpers.Label({
		Font = theme:Font("Regular"),
		Text = "|",
		TextSize = 10,
		TextColor3 = theme:Get("BorderStrong"),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -46, 0, 0),
		Size = UDim2.fromOffset(6, 16),
		Parent = card,
	})
	Helpers.Label({
		Font = theme:Font("Medium"),
		Text = tostring(config.WorkingHours or 168),
		TextSize = 14,
		TextColor3 = theme:Get("Text"),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -36, 0, -1),
		Size = UDim2.fromOffset(32, 16),
		Parent = card,
	})
	Helpers.Label({
		Font = theme:Font("Regular"),
		Text = "Working hours",
		TextSize = 8,
		TextColor3 = theme:Get("TextDim"),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 1),
		Size = UDim2.fromOffset(56, 14),
		Parent = card,
	})

	local todayLabel = Helpers.Label({
		Font = theme:Font("Regular"),
		Text = "Today",
		TextSize = 8,
		TextColor3 = theme:Get("TextMuted"),
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.new(0, 0, 1, -70),
		Size = UDim2.new(0.5, 0, 0, 10),
		Parent = card,
	})

	local track = Helpers.Create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = theme:Get("SurfaceAlt"),
		Position = UDim2.new(0, 0, 1, -30),
		Size = UDim2.new(1, 0, 0, 24),
		Parent = card,
	})
	Helpers.Circle(track)
	local trackStroke = Helpers.Stroke(track, theme:Get("Border"), 1, 0.2)

	local progress = Helpers.Clamp(Helpers.Number(config.Progress, 58, 5, 95), 5, 95)
	local fill = Helpers.Create("Frame", {
		Name = "Fill",
		BackgroundColor3 = theme:Get("Accent"),
		Size = UDim2.new(progress / 100, 0, 1, 0),
		Parent = track,
	})
	Helpers.Circle(fill)
	Helpers.Gradient(fill, theme:GetSequence(), 0)

	local span = Helpers.Label({
		Font = theme:Font("Medium"),
		Text = config.Range or "Jan 1st - 31st",
		TextSize = 8,
		TextColor3 = Color3.fromRGB(43, 19, 56),
		Position = UDim2.fromOffset(11, 0),
		Size = UDim2.new(1, -20, 1, 0),
		Parent = fill,
	})

	local handle = Helpers.Create("Frame", {
		Name = "Handle",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = theme:Get("Background"),
		Position = UDim2.new(progress / 100, 0, 0.5, 0),
		Size = UDim2.fromOffset(20, 20),
		Parent = track,
	})
	Helpers.Circle(handle)
	local handleStroke = Helpers.Stroke(handle, Color3.fromRGB(255, 255, 255), 1.5, 0.25)
	Helpers.Label({
		Font = theme:Font("Medium"),
		Text = config.Marker or "25th",
		TextSize = 7,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		Parent = handle,
	})

	todayLabel.Position = UDim2.new(progress / 100, -18, 1, -70)

	local footerLabels = {
		{ Text = "Pay Period", Active = true },
		{ Text = "Processing", Active = false },
		{ Text = "Payday", Active = false },
	}
	local footer = Helpers.Create("Frame", {
		Name = "Footer",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 2, 1, -18),
		Size = UDim2.new(1, -4, 0, 12),
		Parent = card,
	})
	local footerLayout = Helpers.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = footer,
	})
	footerLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left

	for index, entry in ipairs(footerLabels) do
		local label = Helpers.Label({
			Font = theme:Font(entry.Active and "Medium" or "Regular"),
			Text = entry.Text,
			TextSize = 8,
			TextColor3 = entry.Active and theme:Get("Text") or theme:Get("TextDim"),
			Size = UDim2.new(1 / 3, -4, 1, 0),
			LayoutOrder = index,
			Parent = footer,
		})
		if index > 1 then
			label.TextXAlignment = Enum.TextXAlignment.Center
		end
		if index == 3 then
			label.TextXAlignment = Enum.TextXAlignment.Right
		end
	end

	theme:Bind(function(colors)
		title.TextColor3 = colors.Text
		track.BackgroundColor3 = colors.SurfaceAlt
		trackStroke.Color = colors.Border
		workingDays.TextColor3 = colors.Text
		todayLabel.TextColor3 = colors.TextMuted
		handle.BackgroundColor3 = colors.Background
		handleStroke.Color = colors.Text
	end)

	return card
end

local function buildChartCard(parent, theme, config)
	local card = createCard(parent, theme, UDim2.new(0.46, -6, 1, 0))
	cardTitle(card, theme, config.Title or "Payroll Expenses Breakdown")

	local legends = {
		{ Label = "Base", Colour = theme:Get("AccentSoft") },
		{ Label = "Overtime", Colour = theme:Get("AccentSecond") },
		{ Label = "Bonuses", Colour = theme:Get("Accent") },
	}
	for index, entry in ipairs(legends) do
		local dot = Helpers.Create("Frame", {
			BackgroundColor3 = entry.Colour,
			Position = UDim2.new(1, -(#legends - index + 1) * 56, 0, 5),
			Size = UDim2.fromOffset(5, 5),
			Parent = card,
		})
		Helpers.Circle(dot)
		Helpers.Label({
			Font = theme:Font("Regular"),
			Text = entry.Label,
			TextSize = 8,
			TextColor3 = theme:Get("TextDim"),
			Position = UDim2.new(1, -(#legends - index + 1) * 56 + 8, 0, 0),
			Size = UDim2.fromOffset(46, 14),
			Parent = card,
		})
	end

	local chartArea = Helpers.Create("Frame", {
		Name = "Chart",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, 0, 1, -30),
		Parent = card,
	})

	local tooltip = Helpers.Create("Frame", {
		Name = "Tooltip",
		BackgroundColor3 = theme:Get("SurfaceAlt"),
		Size = UDim2.fromOffset(170, 88),
		Visible = false,
		ZIndex = 5,
		Parent = chartArea,
	})
	Helpers.Corner(tooltip, 10)
	local tooltipStroke = Helpers.Stroke(tooltip, theme:Get("BorderStrong"), 1, 0.1)
	Helpers.Padding(tooltip, 9)
	local tooltipIcon = Helpers.Create("Frame", {
		BackgroundColor3 = theme:Get("Surface"),
		Size = UDim2.fromOffset(20, 20),
		Parent = tooltip,
	})
	Helpers.Corner(tooltipIcon, 6)
	local baseIcon = Icons.Create("pie", 11, theme:Get("TextMuted"), 1.4)
	baseIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	baseIcon.Position = UDim2.fromScale(0.5, 0.5)
	baseIcon.Parent = tooltipIcon

	local tooltipTitle = Helpers.Label({
		Font = theme:Font("Medium"),
		Text = "Expenses Breakdown",
		TextSize = 9,
		TextColor3 = theme:Get("Text"),
		Position = UDim2.fromOffset(27, 2),
		Size = UDim2.new(1, -27, 0, 11),
		Parent = tooltip,
	})
	local tooltipMonth = Helpers.Label({
		Font = theme:Font("Regular"),
		Text = "March 2024",
		TextSize = 8,
		TextColor3 = theme:Get("TextDim"),
		Position = UDim2.fromOffset(27, 13),
		Size = UDim2.new(1, -27, 0, 10),
		Parent = tooltip,
	})

	local tooltipRows = {}
	for index = 1, 3 do
		local dot = Helpers.Create("Frame", {
			BackgroundColor3 = legends[index].Colour,
			Position = UDim2.fromOffset(0, 28 + (index - 1) * 15),
			Size = UDim2.fromOffset(5, 5),
			Parent = tooltip,
		})
		Helpers.Circle(dot)
		local label = Helpers.Label({
			Font = theme:Font("Regular"),
			Text = legends[index].Label,
			TextSize = 8,
			TextColor3 = theme:Get("TextMuted"),
			Position = UDim2.fromOffset(9, 23 + (index - 1) * 15),
			Size = UDim2.new(1, -70, 0, 13),
			Parent = tooltip,
		})
		local value = Helpers.Label({
			Font = theme:Font("Medium"),
			Text = "$0.00",
			TextSize = 8,
			TextColor3 = theme:Get("Text"),
			TextXAlignment = Enum.TextXAlignment.Right,
			Position = UDim2.fromOffset(0, 23 + (index - 1) * 15),
			Size = UDim2.new(1, 0, 0, 13),
			Parent = tooltip,
		})
		table.insert(tooltipRows, {
			Label = label,
			Value = value,
			Dot = dot,
		})
	end

	local barsHost = Helpers.Create("Frame", {
		Name = "Bars",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(2, 22),
		Size = UDim2.new(1, -4, 1, -44),
		Parent = chartArea,
	})
	local barsLayout = Helpers.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = barsHost,
	})
	barsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

	local axis = Helpers.Create("Frame", {
		Name = "Axis",
		AnchorPoint = Vector2.new(0, 1),
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 2, 1, 0),
		Size = UDim2.new(1, -4, 0, 16),
		Parent = chartArea,
	})
	Helpers.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = axis,
	})

	local months = config.Months or MONTHS
	local values = config.Values or VALUES
	local maximum = 0
	for _, value in ipairs(values) do
		maximum = math.max(maximum, value)
	end
	if maximum <= 0 then
		maximum = 1
	end

	local bars = {}
	local activeIndex = math.min(3, #months)

	local function updateTooltip(index)
		local month = months[index] or ""
		local value = values[index] or 0
		tooltipMonth.Text = config.MonthNames and config.MonthNames[index] or MONTH_NAMES[index] or month
		local base = value * 0.78
		local overtime = value * 0.154
		local bonus = value * 0.066
		local numbers = { base, overtime, bonus }
		for rowIndex, row in ipairs(tooltipRows) do
			row.Value.Text = Helpers.FormatMoney(numbers[rowIndex], 2)
		end
	end

	local function focusBar(index, showTooltip)
		local bar = bars[index]
		if not bar then
			return
		end
		for barIndex, entry in ipairs(bars) do
			local isActive = barIndex == index
			Animations.Tween(entry.Fill, {
				BackgroundColor3 = isActive and theme:Get("Accent") or theme:Get("SurfaceHover"),
			}, 0.16)
			entry.Bar.BackgroundTransparency = isActive and 0 or 0
			entry.Label.TextColor3 = isActive and theme:Get("Text") or theme:Get("TextDim")
		end
		if showTooltip then
			tooltip.Visible = true
			updateTooltip(index)
			local chartPosition = chartArea.AbsolutePosition
			local barPosition = bar.Column.AbsolutePosition
			local offsetX = barPosition.X - chartPosition.X + bar.Column.AbsoluteSize.X / 2 - 85
			offsetX = math.clamp(offsetX, 0, math.max(0, chartArea.AbsoluteSize.X - 170))
			tooltip.Position = UDim2.fromOffset(offsetX, 0)
		end
	end

	for index, month in ipairs(months) do
		local column = Helpers.Create("TextButton", {
			Name = month,
			BackgroundColor3 = theme:Get("SurfaceHover"),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			Size = UDim2.new(1 / #months, -6, 1, 0),
			LayoutOrder = index,
			Parent = barsHost,
		})

		local barHeight = math.clamp((values[index] or 0) / maximum, 0.08, 1) * 0.84
		local bar = Helpers.Create("Frame", {
			Name = "Bar",
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = theme:Get("SurfaceHover"),
			Position = UDim2.new(0.5, 0, 1, 0),
			Size = UDim2.new(1, 0, barHeight, 0),
			Parent = column,
		})
		Helpers.Corner(bar, 6)

		local fill = Helpers.Create("Frame", {
			Name = "Tint",
			BackgroundColor3 = theme:Get("SurfaceHover"),
			Size = UDim2.fromScale(1, 1),
			Parent = bar,
		})
		Helpers.Corner(fill, 6)

		local axisLabel = Helpers.Label({
			Font = theme:Font("Regular"),
			Text = month,
			TextSize = 8,
			TextColor3 = theme:Get("TextDim"),
			TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.new(1 / #months, -6, 0, 14),
			LayoutOrder = index,
			Parent = axis,
		})

		column.MouseEnter:Connect(function()
			focusBar(index, true)
		end)
		column.MouseLeave:Connect(function()
			focusBar(activeIndex, true)
		end)

		table.insert(bars, {
			Column = column,
			Bar = bar,
			Fill = fill,
			Label = axisLabel,
		})
	end

	local activeFill = bars[activeIndex] and bars[activeIndex].Fill
	if activeFill then
		Animations.Tween(activeFill, {
			BackgroundColor3 = theme:Get("Accent"),
		}, 0.2)
		bars[activeIndex].Label.TextColor3 = theme:Get("Text")
	end
	focusBar(activeIndex, true)

	task.delay(0.2, function()
		focusBar(activeIndex, true)
	end)

	theme:Bind(function(colors)
		chartArea.BackgroundTransparency = 1
		tooltip.BackgroundColor3 = colors.SurfaceAlt
		tooltipStroke.Color = colors.BorderStrong
		tooltipTitle.TextColor3 = colors.Text
		tooltipMonth.TextColor3 = colors.TextDim
		for _, row in ipairs(tooltipRows) do
			row.Label.TextColor3 = colors.TextMuted
			row.Value.TextColor3 = colors.Text
		end
	end)

	return card
end

local function buildTableCard(parent, theme, config)
	local card = createCard(parent, theme, UDim2.new(0.54, -6, 1, 0))
	local rowsData = config.Rows or ROWS

	local tabsBar = Helpers.Create("Frame", {
		BackgroundColor3 = theme:Get("SurfaceAlt"),
		Size = UDim2.new(1, 0, 0, 26),
		Parent = card,
	})
	Helpers.Corner(tabsBar, 8)
	local tabsLayout = Helpers.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 2),
		Parent = tabsBar,
	})
	Helpers.Padding(tabsBar, 3, 3, 3, 3)

	local tabs = {
		{ Label = "Recent Payroll", Filter = "recent" },
		{ Label = "Employees", Filter = "employees" },
		{ Label = "Attendance", Filter = "attendance" },
	}
	local activeTab = 1

	local search = Helpers.Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = theme:Get("SurfaceAlt"),
		Position = UDim2.new(0, 0, 1, -172),
		Size = UDim2.new(1, -96, 0, 24),
		Parent = card,
	})
	Helpers.Corner(search, 12)
	local searchStroke = Helpers.Stroke(search, theme:Get("Border"), 1, 0.3)
	local searchIcon = Icons.Create("search", 11, theme:Get("TextDim"), 1.4)
	searchIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	searchIcon.Position = UDim2.new(0, 13, 0.5, 0)
	searchIcon.Parent = search
	local searchBox = Helpers.Create("TextBox", {
		Name = "Search",
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Font = theme:Font("Regular"),
		PlaceholderColor3 = theme:Get("TextDim"),
		PlaceholderText = "Search by employee name...",
		Text = "",
		TextColor3 = theme:Get("Text"),
		TextSize = 9,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(24, 0),
		Size = UDim2.new(1, -32, 1, 0),
		Parent = search,
	})

	local sortButton = Helpers.Create("TextButton", {
		Name = "Sort",
		AnchorPoint = Vector2.new(1, 1),
		BackgroundColor3 = theme:Get("SurfaceAlt"),
		AutoButtonColor = false,
		Position = UDim2.new(1, 0, 1, -172),
		Size = UDim2.fromOffset(88, 24),
		Text = "",
		Parent = card,
	})
	Helpers.Corner(sortButton, 12)
	local sortStroke = Helpers.Stroke(sortButton, theme:Get("Border"), 1, 0.3)
	local sortLabel = Helpers.Label({
		Font = theme:Font("Regular"),
		Text = "Sort by Name",
		TextSize = 9,
		TextColor3 = theme:Get("TextMuted"),
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -26, 1, 0),
		Parent = sortButton,
	})
	local sortIcon = Icons.Create("chevron-down", 10, theme:Get("TextDim"), 1.4)
	sortIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	sortIcon.Position = UDim2.new(1, -13, 0.5, 0)
	sortIcon.Parent = sortButton

	local headerFrame = Helpers.Create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 4, 1, -142),
		Size = UDim2.new(1, -8, 0, 14),
		Parent = card,
	})
	local headerLabels = {
		{ Text = "Employee Name", Width = 0.52, Align = Enum.TextXAlignment.Left },
		{ Text = "Salary", Width = 0.26, Align = Enum.TextXAlignment.Left },
		{ Text = "Status", Width = 0.22, Align = Enum.TextXAlignment.Left },
	}
	local offsetScale = 0
	for _, entry in ipairs(headerLabels) do
		Helpers.Label({
			Font = theme:Font("Medium"),
			Text = entry.Text,
			TextSize = 7,
			TextColor3 = theme:Get("TextDim"),
			TextXAlignment = entry.Align,
			Position = UDim2.fromScale(offsetScale, 0),
			Size = UDim2.fromScale(entry.Width, 1),
			Parent = headerFrame,
		})
		offsetScale = offsetScale + entry.Width
	end

	local list = Helpers.Create("ScrollingFrame", {
		Name = "Rows",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = theme:Get("TextDim"),
		ScrollBarImageTransparency = 0.5,
		Position = UDim2.new(0, 0, 1, -124),
		Size = UDim2.new(1, 0, 0, 92),
		Parent = card,
	})
	Helpers.List(list, 4)

	local emptyLabel = Helpers.Label({
		Font = theme:Font("Regular"),
		Text = "No employees match this search.",
		TextSize = 9,
		TextColor3 = theme:Get("TextDim"),
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.new(1, 0, 0, 30),
		Visible = false,
		Parent = list,
	})

	local footer = Helpers.Create("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 32),
		Parent = card,
	})
	local footerTitle = Helpers.Label({
		Font = theme:Font("Medium"),
		Text = "See All Data Here",
		TextSize = 9,
		TextColor3 = theme:Get("Text"),
		Size = UDim2.fromOffset(120, 14),
		Parent = footer,
	})
	local footerNote = Helpers.Label({
		Font = theme:Font("Regular"),
		Text = "8 records in this cycle",
		TextSize = 7,
		TextColor3 = theme:Get("TextDim"),
		Position = UDim2.fromOffset(0, 14),
		Size = UDim2.fromOffset(140, 12),
		Parent = footer,
	})

	local seeMore = Helpers.Create("TextButton", {
		Name = "SeeMore",
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = theme:Get("Inverse"),
		AutoButtonColor = false,
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(72, 24),
		Text = "",
		Parent = footer,
	})
	Helpers.Corner(seeMore, 12)
	local seeMoreLabel = Helpers.Label({
		Font = theme:Font("Medium"),
		Text = "See More",
		TextSize = 9,
		TextColor3 = theme:Get("InverseText"),
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		Parent = seeMore,
	})

	local sortKey = "Name"
	local query = ""
	local expanded = false

	local function filteredRows()
		local output = {}
		for _, row in ipairs(rowsData) do
			local tab = tabs[activeTab]
			local matchesTab = true
			if tab.Filter == "employees" then
				matchesTab = row.Role == "Software Engineer" or row.Role == "Marketing"
			elseif tab.Filter == "attendance" then
				matchesTab = row.Status == "Paid"
			end
			if matchesTab and Helpers.Matches(row.Name, query) then
				table.insert(output, row)
			end
		end
		table.sort(output, function(a, b)
			local left = a[sortKey]
			local right = b[sortKey]
			if type(left) == "number" then
				return left < right
			end
			return tostring(left) < tostring(right)
		end)
		return output
	end

	local function renderRows()
		for _, child in ipairs(list:GetChildren()) do
			if child:IsA("Frame") and child.Name == "Row" then
				child:Destroy()
			end
		end

		local rows = filteredRows()
		local limit = expanded and #rows or math.min(3, #rows)
		emptyLabel.Visible = #rows == 0

		for index = 1, limit do
			local row = rows[index]
			local entry = Helpers.Create("Frame", {
				Name = "Row",
				BackgroundTransparency = 1,
				Size = UDim2.new(1, -4, 0, 28),
				LayoutOrder = index,
				Parent = list,
			})

			local avatar = Helpers.Create("Frame", {
				BackgroundColor3 = avatarColour(row.Name),
				Size = UDim2.fromOffset(24, 24),
				Parent = entry,
			})
			Helpers.Circle(avatar)
			Helpers.Label({
				Font = theme:Font("Medium"),
				Text = initialsOf(row.Name),
				TextSize = 8,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextXAlignment = Enum.TextXAlignment.Center,
				Size = UDim2.fromScale(1, 1),
				Parent = avatar,
			})

			Helpers.Label({
				Font = theme:Font("Medium"),
				Text = row.Name,
				TextSize = 9,
				TextColor3 = theme:Get("Text"),
				TextTruncate = Enum.TextTruncate.AtEnd,
				Position = UDim2.fromOffset(32, 2),
				Size = UDim2.fromScale(0.52, 0.45),
				Parent = entry,
			})
			Helpers.Label({
				Font = theme:Font("Regular"),
				Text = row.Role,
				TextSize = 7,
				TextColor3 = theme:Get("TextDim"),
				TextTruncate = Enum.TextTruncate.AtEnd,
				Position = UDim2.fromOffset(32, 16),
				Size = UDim2.fromScale(0.52, 0.4),
				Parent = entry,
			})

			Helpers.Label({
				Font = theme:Font("Medium"),
				Text = Helpers.FormatMoney(row.Salary, 2),
				TextSize = 8,
				TextColor3 = theme:Get("Text"),
				Position = UDim2.fromScale(0.54, 0),
				Size = UDim2.new(0.24, 0, 1, 0),
				Parent = entry,
			})

			local statusColour = theme:Get("Positive")
			if row.Status == "Pending" then
				statusColour = theme:Get("Warning")
			elseif row.Status == "Hold" then
				statusColour = theme:Get("Danger")
			end
			local status = Helpers.Create("Frame", {
				BackgroundColor3 = statusColour,
				BackgroundTransparency = 0.86,
				Position = UDim2.fromScale(0.78, 0.5),
				AnchorPoint = Vector2.new(0, 0.5),
				Size = UDim2.fromOffset(52, 18),
				Parent = entry,
			})
			Helpers.Corner(status, 5)
			Helpers.Label({
				Font = theme:Font("Medium"),
				Text = row.Status,
				TextSize = 7,
				TextColor3 = statusColour,
				TextXAlignment = Enum.TextXAlignment.Center,
				Size = UDim2.fromScale(1, 1),
				Parent = status,
			})
		end

		footerNote.Text = tostring(#rows) .. " records in this cycle"
		seeMoreLabel.Text = expanded and "Show Less" or "See More"
	end

	local tabButtons = {}
	for index, tab in ipairs(tabs) do
		local button = Helpers.Create("TextButton", {
			Name = tab.Label,
			BackgroundColor3 = theme:Get("SurfaceHover"),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			Size = UDim2.new(1 / #tabs, -2, 1, -6),
			LayoutOrder = index,
			Parent = tabsBar,
		})
		Helpers.Corner(button, 6)
		local label = Helpers.Label({
			Font = theme:Font("Medium"),
			Text = tab.Label,
			TextSize = 7,
			TextColor3 = theme:Get("TextMuted"),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Size = UDim2.fromScale(1, 1),
			Parent = button,
		})
		button.MouseButton1Click:Connect(function()
			activeTab = index
			for buttonIndex, other in ipairs(tabButtons) do
				other.BackgroundTransparency = buttonIndex == index and 0 or 1
				other.Label.TextColor3 = buttonIndex == index and theme:Get("Text") or theme:Get("TextMuted")
			end
			renderRows()
		end)
		button.BackgroundTransparency = index == 1 and 0 or 1
		label.TextColor3 = index == 1 and theme:Get("Text") or theme:Get("TextMuted")
		tabButtons[index] = {
			Button = button,
			Label = label,
		}
	end

	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		query = searchBox.Text
		renderRows()
	end)

	sortButton.MouseButton1Click:Connect(function()
		local order = { "Name", "Salary", "Status" }
		for index, key in ipairs(order) do
			if key == sortKey then
				sortKey = order[(index % #order) + 1]
				break
			end
		end
		sortLabel.Text = "Sort by " .. sortKey
		renderRows()
	end)

	seeMore.MouseButton1Click:Connect(function()
		expanded = not expanded
		renderRows()
	end)

	footerTitle.MouseEnter:Connect(function()
		footerTitle.TextColor3 = theme:Get("AccentSoft")
	end)
	footerTitle.MouseLeave:Connect(function()
		footerTitle.TextColor3 = theme:Get("Text")
	end)

	theme:Bind(function(colors)
		tabsBar.BackgroundColor3 = colors.SurfaceAlt
		search.BackgroundColor3 = colors.SurfaceAlt
		searchStroke.Color = colors.Border
		searchBox.TextColor3 = colors.Text
		searchBox.PlaceholderColor3 = colors.TextDim
		sortButton.BackgroundColor3 = colors.SurfaceAlt
		sortStroke.Color = colors.Border
		sortLabel.TextColor3 = colors.TextMuted
		seeMore.BackgroundColor3 = colors.Inverse
		seeMoreLabel.TextColor3 = colors.InverseText
		footerTitle.TextColor3 = colors.Text
		footerNote.TextColor3 = colors.TextDim
		Icons.SetColor(searchIcon, colors.TextDim)
		Icons.SetColor(sortIcon, colors.TextDim)
		for index, entry in ipairs(tabButtons) do
			entry.Label.TextColor3 = index == activeTab and colors.Text or colors.TextMuted
		end
	end)

	renderRows()
	return card
end

function Dashboard.Build(window, config)
	config = type(config) == "table" and config or {}
	local tab = window:CreateTab({
		Name = Helpers.ToString(config.Name, "Dashboard"),
		Icon = Helpers.ToString(config.Icon, "home"),
	})

	if config.Welcome then
		window.WelcomeLabel.Text = Helpers.ToString(config.Welcome, window.WelcomeLabel.Text)
	end

	if config.Action ~= false then
		tab:AddAction({
			Name = Helpers.ToString(config.ActionName, "Create a Report"),
			Style = "Primary",
			Icon = "arrow-up-right",
			Callback = config.OnCreateReport,
		})
	end

	local theme = window.Theme
	local page = tab.Page
	local compact = window:IsCompactViewport()
	local gap = compact and 10 or 12
	local layout = page:FindFirstChildOfClass("UIListLayout")
	if layout then
		layout.Padding = UDim.new(0, gap)
	end

	local statsRow = Helpers.Create("Frame", {
		Name = "Stats",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, compact and 262 or 126),
		Parent = page,
	})
	Helpers.Create("UIListLayout", {
		FillDirection = compact and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, gap),
		Parent = statsRow,
	})
	local statCard = buildStatCard(statsRow, theme, config.Total or {})
	local periodCard = buildPeriodCard(statsRow, theme, config.Period or {})
	if compact then
		statCard.Size = UDim2.new(1, 0, 0, 126)
		periodCard.Size = UDim2.new(1, 0, 0, 126)
	end

	local bodyRow = Helpers.Create("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, compact and 630 or 310),
		Parent = page,
	})
	Helpers.Create("UIListLayout", {
		FillDirection = compact and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, gap),
		Parent = bodyRow,
	})
	local chartCard = buildChartCard(bodyRow, theme, config.Chart or {})
	local tableCard = buildTableCard(bodyRow, theme, config.Payroll or config.Table or {})
	if compact then
		chartCard.Size = UDim2.new(1, 0, 0, 310)
		tableCard.Size = UDim2.new(1, 0, 0, 310)
	end

	return tab
end

return Dashboard
