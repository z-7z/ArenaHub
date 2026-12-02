local Helpers = require("Utilities.Helpers")
local Icons = require("Utilities.Icons")
local Cleanup = require("Utilities.Cleanup")
local Animations = require("Services.Animations")
local Section = require("Components.Section")

local Tabs = {}
Tabs.__index = Tabs

function Tabs.new(window, config)
	config = type(config) == "table" and config or {}
	local self = setmetatable({}, Tabs)
	self.Window = window
	self.Theme = window.Theme
	self.Name = Helpers.ToString(config.Name, "Tab")
	self.Icon = Helpers.ToString(config.Icon, "grid")
	self.Description = Helpers.ToString(config.Description, "")
	self.Sections = {}
	self.Actions = {}
	self.Cleanup = Cleanup.new()
	self.Id = window:NextTabId()

	self.Page = Helpers.Create("ScrollingFrame", {
		Name = self.Name .. "Page",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = self.Theme:Get("TextDim"),
		ScrollBarImageTransparency = 0.3,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		Parent = window.PageHost,
	})
	local pagePadding = window.Compact and 12 or 20
	Helpers.Padding(self.Page, pagePadding, pagePadding, pagePadding, pagePadding)
	Helpers.List(self.Page, window.Compact and 10 or 12)

	local layout = self.Page:FindFirstChildOfClass("UIListLayout")
	if layout then
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	end

	self.Cleanup:Add(self.Page)
	self:CreateRailItem()
	return self
end

function Tabs:CreateRailItem()
	local theme = self.Theme
	local window = self.Window

	local item = Helpers.Create("TextButton", {
		Name = self.Name,
		BackgroundTransparency = 1,
		Text = "",
		Size = UDim2.fromOffset(window.RailItemSize or 36, window.RailItemSize or 36),
		Parent = window.RailList,
	})
	local highlight = Helpers.Create("Frame", {
		Name = "Highlight",
		BackgroundColor3 = theme:Get("Inverse"),
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = item,
	})
	Helpers.Circle(highlight)
	local indicator = Helpers.Create("Frame", {
		Name = "Indicator",
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = theme:Get("Accent"),
		BackgroundTransparency = 1,
		Position = UDim2.new(0, window.Compact and -6 or -9, 0.5, 0),
		Size = UDim2.fromOffset(3, window.Compact and 12 or 14),
		Parent = item,
	})
	Helpers.Corner(indicator, 2)
	local gradient = Helpers.Gradient(indicator, theme:GetVerticalSequence(), 90)

	local icon = Icons.Create(self.Icon, window.Compact and 14 or 16, theme:Get("TextDim"), 1.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Parent = item

	self.RailItem = item
	self.RailHighlight = highlight
	self.Cleanup:Add(item)
	self.RailIndicator = indicator
	self.RailIcon = icon

	self.Cleanup:Add(theme:Bind(function(colors)
		highlight.BackgroundColor3 = colors.Inverse
		indicator.BackgroundColor3 = colors.Accent
		gradient.Color = self.Theme:GetVerticalSequence()
		if self.Selected then
			Icons.SetColor(icon, colors.InverseText)
		else
			Icons.SetColor(icon, colors.TextDim)
		end
	end))

	item.MouseEnter:Connect(function()
		if not self.Selected then
			Icons.SetColor(icon, theme:Get("Text"))
			Animations.Tween(highlight, {
				BackgroundTransparency = 0.92,
			}, 0.16)
		end
	end)

	item.MouseLeave:Connect(function()
		if not self.Selected then
			Icons.SetColor(icon, theme:Get("TextDim"))
			Animations.Tween(highlight, {
				BackgroundTransparency = 1,
			}, 0.16)
		end
	end)

	item.MouseButton1Click:Connect(function()
		window:SelectTab(self)
	end)

	self.Cleanup:Add(window.Tooltips:Attach(item, self.Name))
	self.Cleanup:AddFunction(function()
		window.Tooltips:Hide()
	end)
end

function Tabs:SetSelected(selected)
	self.Selected = selected
	self.Page.Visible = selected
	if not self.RailItem or not self.RailItem.Parent then
		return
	end
	Animations.Tween(self.RailHighlight, {
		BackgroundTransparency = selected and 0 or 1,
	}, 0.18)
	Icons.SetColor(self.RailIcon, self.Theme:Get(selected and "InverseText" or "TextDim"))
	Animations.Tween(self.RailIndicator, {
		BackgroundTransparency = selected and 0 or 1,
	}, 0.18)
end

function Tabs:CreateSection(name)
	local section = Section.new(self.Window, self, name)
	table.insert(self.Sections, section)
	return section
end

function Tabs:AddAction(config)
	config = type(config) == "table" and config or {}
	local theme = self.Theme
	local name = Helpers.ToString(config.Name, "Action")
	local style = Helpers.ToString(config.Style, "Secondary")
	local isPrimary = style == "Primary"

	local button = Helpers.Create("TextButton", {
		Name = name,
		AutoButtonColor = false,
		BackgroundColor3 = isPrimary and theme:Get("Inverse") or theme:Get("SurfaceAlt"),
		Size = UDim2.fromOffset(0, 32),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = "",
		Visible = self.Selected == true,
		LayoutOrder = #self.Actions + 1,
		Parent = self.Window.ActionHost,
	})
	Helpers.Corner(button, 16)
	local stroke = Helpers.Stroke(button, theme:Get("Border"), 1, isPrimary and 1 or 0)
	Helpers.Padding(button, 0, 14, 0, 14)

	local label = Helpers.Label({
		Font = theme:Font("Medium"),
		Text = name,
		TextSize = 12,
		TextColor3 = isPrimary and theme:Get("InverseText") or theme:Get("Text"),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 32),
		Parent = button,
	})

	local icon
	if config.Icon then
		local layout = Helpers.Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 7),
			Parent = button,
		})
		layout.Name = "ActionLayout"

		icon = Icons.Create(config.Icon, 13, isPrimary and theme:Get("InverseText") or theme:Get("TextDim"), 1.4)
		icon.LayoutOrder = 2
		icon.Parent = button
		label.LayoutOrder = 1
		Helpers.Padding(button, 0, 14, 0, 14)
	end

	local action = {
		Button = button,
		Name = name,
		Tab = self,
		Visible = self.Selected == true,
	}

	function action:SetVisible(visible)
		self.Visible = visible and true or false
		self.Button.Visible = self.Visible
	end

	function action:Destroy()
		button:Destroy()
	end

	self.Cleanup:Add(theme:Bind(function(colors)
		button.BackgroundColor3 = isPrimary and colors.Inverse or colors.SurfaceAlt
		label.TextColor3 = isPrimary and colors.InverseText or colors.Text
		if isPrimary then
			stroke.Transparency = 1
		else
			stroke.Color = colors.Border
			stroke.Transparency = 0
		end
		if icon then
			Icons.SetColor(icon, isPrimary and colors.InverseText or colors.TextDim)
		end
	end))

	button.MouseEnter:Connect(function()
		Animations.Tween(button, {
			BackgroundColor3 = isPrimary and theme:Get("Inverse") or theme:Get("SurfaceHover"),
		}, 0.16)
	end)
	button.MouseLeave:Connect(function()
		Animations.Tween(button, {
			BackgroundColor3 = isPrimary and theme:Get("Inverse") or theme:Get("SurfaceAlt"),
		}, 0.16)
	end)
	button.MouseButton1Click:Connect(function()
		if config.Callback then
			Helpers.SafeCall(config.Callback)
		end
	end)

	self.Cleanup:Add(button)
	table.insert(self.Actions, action)
	return action
end

function Tabs:Filter(query)
	for _, section in ipairs(self.Sections) do
		section:Filter(query)
	end
end

function Tabs:SetVisible(visible)
	if self.Page then
		self.Page.Visible = visible
	end
	if self.RailItem then
		self.RailItem.Visible = visible
	end
end

function Tabs:Destroy()
	local window = self.Window
	if window and not window.Destroyed then
		for index, candidate in ipairs(window.Tabs) do
			if candidate == self then
				table.remove(window.Tabs, index)
				break
			end
		end
		if window.ActiveTab == self then
			window.ActiveTab = nil
			if window.Tabs[1] then
				window:SelectTab(window.Tabs[1])
			end
		end
	end
	self.Cleanup:Destroy()
	self.Sections = {}
end

return Tabs
