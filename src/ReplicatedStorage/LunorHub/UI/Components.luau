local TweenService = game:GetService("TweenService")
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local Icons = require(script.Parent.Parent:WaitForChild("Icons"))
local C = Theme.Palette

local UI = {}

function UI.Corner(object, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or Theme.Sizes.Corner)
	corner.Parent = object
	return corner
end

function UI.Stroke(object, color, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or C.Border
	stroke.Thickness = 1
	stroke.Transparency = transparency or 0
	stroke.Parent = object
	return stroke
end

function UI.Frame(parent, name, size, color, position)
	local frame = Instance.new("Frame")
	frame.Name = name or "Frame"
	frame.Size = size or UDim2.new(1, 0, 0, 40)
	frame.Position = position or UDim2.new()
	frame.BackgroundColor3 = color or C.Main
	frame.BorderSizePixel = 0
	frame.Parent = parent
	return frame
end

function UI.Label(parent, text, size, color, font, textSize)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Text = tostring(text or "")
	label.TextColor3 = color or C.Primary
	label.Font = font or Theme.Fonts.UI
	label.TextSize = textSize or 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.TextWrapped = false
	label.Size = size or UDim2.new(1, 0, 0, 22)
	label.Parent = parent
	return label
end

function UI.Button(parent, text, callback, options)
	options = options or {}
	local button = Instance.new("TextButton")
	button.Name = options.Name or "ActionButton"
	button.AutoButtonColor = false
	button.Text = text or "Action"
	button.Font = options.Font or Theme.Fonts.Medium
	button.TextSize = options.TextSize or 13
	button.TextColor3 = options.TextColor or C.Primary
	button.TextXAlignment = options.TextXAlignment or Enum.TextXAlignment.Center
	button.BackgroundColor3 = options.Background or C.Selected
	button.BorderSizePixel = 0
	button.Size = options.Size or UDim2.new(0, 112, 0, 34)
	button.Parent = parent
	UI.Corner(button, options.Corner or 8)
	if options.Border then
		UI.Stroke(button, options.Border)
	end
	local scale = Instance.new("UIScale")
	scale.Scale = 1
	scale.Parent = button
	button.MouseEnter:Connect(function()
		if options.HoverColor then
			TweenService:Create(button, TweenInfo.new(0.12), { BackgroundColor3 = options.HoverColor }):Play()
		end
	end)
	button.MouseLeave:Connect(function()
		if options.HoverColor then
			TweenService:Create(button, TweenInfo.new(0.12), { BackgroundColor3 = options.Background or C.Selected }):Play()
		end
	end)
	button.Activated:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.07), { Scale = 0.97 }):Play()
		task.delay(0.07, function()
			if button.Parent then
				TweenService:Create(scale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
			end
		end)
		if callback then
			callback()
		end
	end)
	return button
end

function UI.Input(parent, placeholder, size, multiline)
	local input = Instance.new("TextBox")
	input.Name = "TextInput"
	input.ClearTextOnFocus = false
	input.Text = ""
	input.PlaceholderText = placeholder or ""
	input.PlaceholderColor3 = C.Muted
	input.TextColor3 = C.Primary
	input.BackgroundColor3 = C.Editor
	input.BorderSizePixel = 0
	input.Font = multiline and Theme.Fonts.Code or Theme.Fonts.UI
	input.TextSize = multiline and 14 or 13
	input.TextXAlignment = Enum.TextXAlignment.Left
	input.TextYAlignment = Enum.TextYAlignment.Top
	input.TextWrapped = multiline == true
	input.MultiLine = multiline == true
	input.Size = size or UDim2.new(1, 0, 0, 38)
	input.Parent = parent
	UI.Corner(input, 8)
	local stroke = UI.Stroke(input, C.Border)
	input.Focused:Connect(function()
		TweenService:Create(stroke, TweenInfo.new(0.12), { Color = C.Accent }):Play()
	end)
	input.FocusLost:Connect(function()
		TweenService:Create(stroke, TweenInfo.new(0.12), { Color = C.Border }):Play()
	end)
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 11)
	padding.PaddingRight = UDim.new(0, 10)
	padding.PaddingTop = UDim.new(0, multiline and 9 or 0)
	padding.Parent = input
	return input
end

function UI.Card(parent, title, subtitle, size)
	local card = UI.Frame(parent, "Card", size or UDim2.new(1, 0, 0, 160), C.Card)
	UI.Corner(card, Theme.Sizes.CardCorner)
	UI.Stroke(card, C.Border)
	local heading = UI.Label(card, title or "", UDim2.new(1, -36, 0, 22), C.Primary, Theme.Fonts.Medium, 14)
	heading.Position = UDim2.new(0, 18, 0, 14)
	if subtitle and subtitle ~= "" then
		local sub = UI.Label(card, subtitle, UDim2.new(1, -36, 0, 34), C.Secondary, Theme.Fonts.UI, 12)
		sub.Position = UDim2.new(0, 18, 0, 41)
		sub.TextWrapped = true
		sub.TextYAlignment = Enum.TextYAlignment.Top
	end
	return card, heading
end

function UI.Separator(parent, position)
	local line = UI.Frame(parent, "Separator", UDim2.new(1, 0, 0, 1), C.Border, position)
	return line
end

function UI.Scroll(parent, name, size, position)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = name or "Scroll"
	scroll.Size = size or UDim2.new(1, 0, 1, 0)
	scroll.Position = position or UDim2.new()
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 4
	scroll.ScrollBarImageColor3 = C.Muted
	scroll.CanvasSize = UDim2.new()
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.Parent = parent
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 10)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = scroll
	return scroll, layout
end

function UI.ApplyList(parent, padding)
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, padding or 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = parent
	return layout
end

function UI.Clear(parent)
	for _, child in ipairs(parent:GetChildren()) do
		if not child:IsA("UIListLayout") and not child:IsA("UIPadding") and not child:IsA("UIGridLayout") then
			child:Destroy()
		end
	end
end

function UI.Empty(parent, title, description)
	local frame = UI.Frame(parent, "EmptyState", UDim2.new(1, 0, 0, 116), C.Card)
	UI.Corner(frame, 10)
	UI.Stroke(frame, C.Border)
	local titleLabel = UI.Label(frame, title or "Nothing here yet", UDim2.new(1, -28, 0, 24), C.Primary, Theme.Fonts.Medium, 14)
	titleLabel.Position = UDim2.new(0, 14, 0, 25)
	local desc = UI.Label(frame, description or "Create something to get started.", UDim2.new(1, -28, 0, 36), C.Secondary, Theme.Fonts.UI, 12)
	desc.Position = UDim2.new(0, 14, 0, 55)
	desc.TextWrapped = true
	desc.TextYAlignment = Enum.TextYAlignment.Top
	return frame
end

function UI.Icon(parent, iconName, position, size, color)
	local dimension = size and size.X.Offset or 20
	return Icons.Make(parent, iconName, dimension, color or C.Secondary, position, nil, 4)
end

function UI.Grid(parent, cellSize, cellPadding)
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = cellSize
	grid.CellPadding = cellPadding or UDim2.new(0, 12, 0, 12)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = parent
	return grid
end

return UI
