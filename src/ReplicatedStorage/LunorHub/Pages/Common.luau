local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local UI = require(script.Parent.Parent.UI:WaitForChild("Components"))
local C = Theme.Palette

local Common = {}

function Common.Begin(parent, title, subtitle)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "PageScroll"
	scroll.Size = UDim2.fromScale(1, 1)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 4
	scroll.ScrollBarImageColor3 = C.Muted
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new()
	scroll.Parent = parent
	local content = Instance.new("Frame")
	content.Name = "PageContent"
	content.Size = UDim2.new(1, -2, 0, 0)
	content.AutomaticSize = Enum.AutomaticSize.Y
	content.BackgroundTransparency = 1
	content.Parent = scroll
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 20)
	padding.PaddingRight = UDim.new(0, 20)
	padding.PaddingTop = UDim.new(0, 20)
	padding.PaddingBottom = UDim.new(0, 28)
	padding.Parent = content
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 16)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = content
	local titleLabel = UI.Label(content, title or "", UDim2.new(1, 0, 0, 30), C.Primary, Theme.Fonts.Bold, 20)
	titleLabel.LayoutOrder = 1
	if subtitle and subtitle ~= "" then
		local sub = UI.Label(content, subtitle, UDim2.new(1, 0, 0, 20), C.Secondary, Theme.Fonts.UI, 12)
		sub.LayoutOrder = 2
	end
	return content, scroll
end

function Common.Section(parent, title, subtitle)
	local section = UI.Frame(parent, "Section", UDim2.new(1, 0, 0, 24), C.Main)
	section.AutomaticSize = Enum.AutomaticSize.Y
	section.BackgroundTransparency = 1
	local titleLabel = UI.Label(section, title or "", UDim2.new(1, 0, 0, 22), C.Primary, Theme.Fonts.Medium, 14)
	if subtitle then
		local desc = UI.Label(section, subtitle, UDim2.new(1, 0, 0, 28), C.Secondary, Theme.Fonts.UI, 12)
		desc.Position = UDim2.new(0, 0, 0, 25)
		desc.TextWrapped = true
	end
	return section, titleLabel
end

function Common.StatCard(parent, title, value, caption, position, width)
	local card = UI.Frame(parent, "StatCard", UDim2.new(width or 0.24, -10, 0, 108), C.Card, position)
	UI.Corner(card, Theme.Sizes.CardCorner)
	UI.Stroke(card, C.Border)
	local label = UI.Label(card, title, UDim2.new(1, -28, 0, 18), C.Secondary, Theme.Fonts.UI, 12)
	label.Position = UDim2.new(0, 14, 0, 11)
	local metric = UI.Label(card, tostring(value), UDim2.new(1, -28, 0, 30), C.Primary, Theme.Fonts.Medium, 23)
	metric.Position = UDim2.new(0, 14, 0, 31)
	local note = UI.Label(card, caption or "In this workspace", UDim2.new(1, -28, 0, 16), C.Muted, Theme.Fonts.UI, 10)
	note.Position = UDim2.new(0, 14, 0, 66)
	return card
end

function Common.CardRow(parent, title, subtitle, rightText, callback, options)
	options = options or {}
	local row = UI.Frame(parent, "RowCard", UDim2.new(1, 0, 0, options.Height or 54), options.Background or C.Card)
	UI.Corner(row, 8)
	UI.Stroke(row, C.Border)
	local name = UI.Label(row, title, UDim2.new(1, -145, 0, 20), C.Primary, Theme.Fonts.Medium, 12)
	name.Position = UDim2.new(0, 12, 0, subtitle and 8 or 17)
	if subtitle then
		local desc = UI.Label(row, subtitle, UDim2.new(1, -145, 0, 17), C.Secondary, Theme.Fonts.UI, 10)
		desc.Position = UDim2.new(0, 12, 0, 29)
	end
	if rightText then
		if callback then
			local action = UI.Button(row, rightText, callback, {
				Size = UDim2.new(0, 100, 0, 30),
				Background = C.Selected,
				Border = C.Border,
				TextSize = 11,
				HoverColor = C.CardRaised,
			})
			action.Position = UDim2.new(1, -112, 0.5, -15)
		else
			local value = UI.Label(row, rightText, UDim2.new(0, 86, 0, 22), C.Accent, Theme.Fonts.Medium, 11)
			value.Position = UDim2.new(1, -100, 0.5, -11)
			value.TextXAlignment = Enum.TextXAlignment.Right
		end
	end
	return row
end

function Common.Grid(parent, columns, cellHeight)
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(1 / columns, -12, 0, cellHeight)
	grid.CellPadding = UDim2.new(0, 12, 0, 12)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = parent
	return grid
end

function Common.Project(workspace, projectId)
	for _, project in ipairs(workspace.projects or {}) do
		if project.id == projectId then
			return project
		end
	end
	return nil
end

function Common.FormatTime(timestamp)
	if not timestamp or timestamp <= 0 then return "Not edited yet" end
	local age = math.max(0, os.time() - timestamp)
	if age < 60 then return "Just now" end
	if age < 3600 then return math.floor(age / 60) .. " min ago" end
	if age < 86400 then return math.floor(age / 3600) .. " hr ago" end
	return os.date("%b %d, %Y", timestamp)
end

return Common
