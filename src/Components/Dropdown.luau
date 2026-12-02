local UserInputService = game:GetService("UserInputService")

local Helpers = require("Utilities.Helpers")
local Base = require("Components.Base")
local Icons = require("Utilities.Icons")
local Animations = require("Services.Animations")

local Dropdown = setmetatable({}, {
	__index = Base,
})
Dropdown.__index = Dropdown

local function createShell(self)
	local theme = self.Theme
	local labelHeight = self.Description and 30 or 14

	self.Frame.Size = UDim2.new(1, 0, 0, 62 + (self.Description and 12 or 0))
	if self.Description then
		self.Label.Position = UDim2.fromOffset(0, 1)
		self.Label.Size = UDim2.new(1, -70, 0, 15)
		self.Description.Size = UDim2.new(1, -70, 0, 13)
	end

	local selectFrame = Helpers.Create("TextButton", {
		Name = "Select",
		AutoButtonColor = false,
		BackgroundColor3 = theme:Get("SurfaceAlt"),
		Text = "",
		Position = UDim2.fromOffset(0, labelHeight + 4),
		Size = UDim2.new(1, 0, 0, 30),
		Parent = self.Frame,
	})
	Helpers.Corner(selectFrame, 8)
	local stroke = Helpers.Stroke(selectFrame, theme:Get("Border"), 1, 0.2)

	local valueLabel = Helpers.Label({
		Font = theme:Font("Regular"),
		Text = "",
		TextSize = 11,
		TextColor3 = theme:Get("Text"),
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -34, 1, 0),
		Parent = selectFrame,
	})

	local chevron = Icons.Create("chevron-down", 12, theme:Get("TextDim"), 1.4)
	chevron.AnchorPoint = Vector2.new(0.5, 0.5)
	chevron.Position = UDim2.new(1, -14, 0.5, 0)
	chevron.Parent = selectFrame

	self.Select = selectFrame
	self.ValueLabel = valueLabel
	self.Chevron = chevron

	self.Cleanup:Add(theme:Bind(function(colors)
		selectFrame.BackgroundColor3 = colors.SurfaceAlt
		stroke.Color = colors.Border
		valueLabel.TextColor3 = colors.Text
		Icons.SetColor(chevron, colors.TextDim)
	end))

	selectFrame.MouseEnter:Connect(function()
		self.SelectHovered = true
		Animations.Tween(selectFrame, {
			BackgroundColor3 = theme:Get("SurfaceHover"),
		}, 0.14)
	end)
	selectFrame.MouseLeave:Connect(function()
		self.SelectHovered = false
		Animations.Tween(selectFrame, {
			BackgroundColor3 = theme:Get("SurfaceAlt"),
		}, 0.14)
	end)

	return selectFrame
end

local function closeMenu(self)
	if self.Menu then
		local menu = self.Menu
		self.Menu = nil
		self.MenuHovered = false
		menu:Destroy()
	end
end

local function positionMenu(self)
	if not self.Menu then
		return
	end
	local window = self.Window
	local scale = window.Scale and window.Scale.Scale or 1
	local layer = window.PopupLayer
	if not layer then
		return
	end
	local layerPosition = layer.AbsolutePosition
	local selectPosition = self.Select.AbsolutePosition
	local selectSize = self.Select.AbsoluteSize
	local menuWidth = self.Menu.Size.X.Offset
	local menuHeight = self.Menu.Size.Y.Offset
	local layerWidth = layer.AbsoluteSize.X / scale
	local layerHeight = layer.AbsoluteSize.Y / scale
	local x = (selectPosition.X - layerPosition.X) / scale
	local y = (selectPosition.Y - layerPosition.Y + selectSize.Y + 6) / scale
	x = math.clamp(x, 8, math.max(8, layerWidth - menuWidth - 8))
	if y + menuHeight > layerHeight - 8 then
		y = math.max(8, (selectPosition.Y - layerPosition.Y) / scale - menuHeight - 6)
	end
	self.Menu.Position = UDim2.fromOffset(x, y)
end

function Dropdown:Close()
	closeMenu(self)
end

function Dropdown:Open()
	closeMenu(self)
	local theme = self.Theme
	local window = self.Window
	local options = self.Options
	local scale = window.Scale and window.Scale.Scale or 1
	local layer = window.PopupLayer

	local width = math.max(self.Select.AbsoluteSize.X / scale, 180)
	local searchable = self.Searchable or #options > 7
	local visibleCount = math.min(#options, 6)
	local height = visibleCount * 26 + 10 + (searchable and 32 or 0)
	if #options == 0 then
		height = 40
	end

	local menu = Helpers.Create("ScrollingFrame", {
		Name = "Menu",
		BackgroundColor3 = theme:Get("SurfaceAlt"),
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = theme:Get("TextDim"),
		ScrollBarImageTransparency = 0.4,
		Size = UDim2.fromOffset(width, height),
		ZIndex = 70,
		Parent = layer,
	})
	Helpers.Corner(menu, 10)
	local menuStroke = Helpers.Stroke(menu, theme:Get("BorderStrong"), 1, 0.15)
	Helpers.Padding(menu, 5, 5, 5, 5)
	self.Menu = menu

	local menuScale = Helpers.Scale(menu)
	menuScale.Scale = 0.94
	Animations.Tween(menuScale, {
		Scale = 1,
	}, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

	menu.MouseEnter:Connect(function()
		self.MenuHovered = true
	end)
	menu.MouseLeave:Connect(function()
		self.MenuHovered = false
	end)

	local content = Helpers.Create("Frame", {
		Name = "Content",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -2, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = menu,
	})
	Helpers.List(content, 2)

	local itemHeight = 26
	local searchBox

	if searchable then
		local searchFrame = Helpers.Create("Frame", {
			Name = "Search",
			BackgroundColor3 = theme:Get("Surface"),
			Size = UDim2.new(1, 0, 0, 26),
			Parent = content,
		})
		Helpers.Corner(searchFrame, 6)
		local searchIcon = Icons.Create("search", 11, theme:Get("TextDim"), 1.4)
		searchIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		searchIcon.Position = UDim2.new(0, 13, 0.5, 0)
		searchIcon.Parent = searchFrame
		searchBox = Helpers.Create("TextBox", {
			BackgroundTransparency = 1,
			ClearTextOnFocus = false,
			Font = theme:Font("Regular"),
			PlaceholderColor3 = theme:Get("TextDim"),
			PlaceholderText = "Search...",
			Text = "",
			TextColor3 = theme:Get("Text"),
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(24, 0),
			Size = UDim2.new(1, -32, 1, 0),
			Parent = searchFrame,
		})
	end

	local itemFrames = {}

	local function refreshItems()
		for _, item in ipairs(itemFrames) do
			if self.Multi then
				local active = self.ValueSet[item.Value] == true
				item.Check.BackgroundTransparency = active and 0 or 1
				item.CheckStroke.Transparency = active and 1 or 0.4
				item.Dot.Visible = active
				item.Label.TextColor3 = active and self.Theme:Get("Text") or self.Theme:Get("TextMuted")
				item.Frame.BackgroundColor3 = active and self.Theme:Get("SurfaceHover") or self.Theme:Get("SurfaceAlt")
			else
				local active = item.Value == self.Value
				item.Frame.BackgroundColor3 = active and self.Theme:Get("SurfaceHover") or self.Theme:Get("SurfaceAlt")
				item.Label.TextColor3 = active and self.Theme:Get("Text") or self.Theme:Get("TextMuted")
				item.Active.Visible = active
			end
		end
	end

	local function applySearch(query)
		for _, item in ipairs(itemFrames) do
			item.Frame.Visible = Helpers.Matches(item.Value, query)
		end
	end

	if #options == 0 then
		Helpers.Label({
			Font = theme:Font("Regular"),
			Text = "No options available",
			TextSize = 10,
			TextColor3 = theme:Get("TextDim"),
			TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.new(1, 0, 0, 28),
			Parent = content,
		})
	end

	for _, option in ipairs(options) do
		local item = Helpers.Create("TextButton", {
			Name = option,
			AutoButtonColor = false,
			BackgroundColor3 = theme:Get("SurfaceAlt"),
			Text = "",
			Size = UDim2.new(1, 0, 0, itemHeight),
			Parent = content,
		})
		Helpers.Corner(item, 6)

		local itemLabel = Helpers.Label({
			Font = theme:Font("Regular"),
			Text = option,
			TextSize = 10,
			TextColor3 = theme:Get("TextMuted"),
			Position = UDim2.fromOffset(8, 0),
			Size = UDim2.new(1, -30, 1, 0),
			Parent = item,
		})

		local entry = {
			Frame = item,
			Label = itemLabel,
			Value = option,
		}

		if self.Multi then
			local check = Helpers.Create("Frame", {
				Name = "Check",
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundColor3 = theme:Get("Accent"),
				BackgroundTransparency = 1,
				Position = UDim2.new(1, -8, 0.5, 0),
				Size = UDim2.fromOffset(13, 13),
				Parent = item,
			})
			Helpers.Corner(check, 4)
			local checkStroke = Helpers.Stroke(check, theme:Get("BorderStrong"), 1, 0.4)
			local dot = Helpers.Create("Frame", {
				Name = "Dot",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = theme:Get("Inverse"),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(5, 5),
				Parent = check,
			})
			Helpers.Circle(dot)
			entry.Check = check
			entry.CheckStroke = checkStroke
			entry.Dot = dot
		else
			local active = Helpers.Create("Frame", {
				Name = "Active",
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundColor3 = theme:Get("Accent"),
				Position = UDim2.new(1, -9, 0.5, 0),
				Size = UDim2.fromOffset(5, 5),
				Visible = false,
				Parent = item,
			})
			Helpers.Circle(active)
			entry.Active = active
		end

		item.MouseEnter:Connect(function()
			if not (self.Multi and self.ValueSet[option]) then
				item.BackgroundColor3 = theme:Get("SurfaceHover")
			end
			itemLabel.TextColor3 = theme:Get("Text")
		end)
		item.MouseLeave:Connect(function()
			refreshItems()
		end)
		item.MouseButton1Click:Connect(function()
			if self.Multi then
				self:ToggleValue(option)
				refreshItems()
			else
				self:Set(option)
				closeMenu(self)
			end
		end)

		table.insert(itemFrames, entry)
	end

	if searchBox then
		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			applySearch(searchBox.Text)
		end)
	end

	refreshItems()
	positionMenu(self)
end

function Dropdown:ToggleVisible()
	if self.Menu then
		closeMenu(self)
	else
		self:Open()
	end
end

function Dropdown:SetOptions(options, keepValue)
	self.Options = Helpers.Options(options)
	local exists = false
	for _, option in ipairs(self.Options) do
		if option == self.Value then
			exists = true
			break
		end
	end
	if not exists and #self.Options > 0 then
		self:Set(self.Options[1], true)
	elseif #self.Options == 0 then
		self.Value = ""
		self.ValueLabel.Text = "No options"
	end
	if self.Menu then
		closeMenu(self)
	end
	return self
end

function Dropdown:Set(value, silent)
	local text = Helpers.ToString(value, "")
	local exists = false
	for _, option in ipairs(self.Options) do
		if option == text then
			exists = true
			break
		end
	end
	if not exists then
		return self
	end
	self.Value = text
	self.ValueLabel.Text = text
	if not silent then
		self.Changed:Fire(self.Value)
		Helpers.SafeCall(self.Callback, self.Value)
	end
	return self
end

function Dropdown:Get()
	return self.Value
end

function Dropdown:Destroy()
	closeMenu(self)
	Base.Destroy(self)
	self.Changed:DisconnectAll()
end

function Dropdown.new(window, section, config)
	config = type(config) == "table" and config or {}
	local self = Base.Row(window, section, {
		Name = Helpers.ToString(config.Name, "Dropdown"),
		Description = config.Description,
		LabelOffset = -70,
	}, 62)
	setmetatable(self, Dropdown)

	self.Callback = Helpers.Callback(config.Callback)
	self.Options = Helpers.Options(config.Options)
	self.Searchable = Helpers.Boolean(config.Searchable, false)
	self.Value = ""

	createShell(self, config, false)

	local default = Helpers.ToString(config.Default, #self.Options > 0 and self.Options[1] or "")
	local matched = false
	for _, option in ipairs(self.Options) do
		if option == default then
			matched = true
			break
		end
	end
	self.Value = matched and default or (#self.Options > 0 and self.Options[1] or "")
	self.ValueLabel.Text = self.Value ~= "" and self.Value or "No options"

	self.Select.MouseButton1Click:Connect(function()
		self:ToggleVisible()
	end)

	self.Cleanup:Add(UserInputService.InputBegan:Connect(function(input)
		if not self.Menu then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if not Helpers.Within(self.Menu, input.Position) and not Helpers.Within(self.Select, input.Position) then
			closeMenu(self)
		end
	end))

	self.Cleanup:Add(section.Tab.Page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		closeMenu(self)
	end))
	self.Cleanup:Add(window.TabChanged:Connect(function()
		closeMenu(self)
	end))

	return self
end

function Dropdown.newMulti(window, section, config)
	config = type(config) == "table" and config or {}
	local self = Base.Row(window, section, {
		Name = Helpers.ToString(config.Name, "Multi Dropdown"),
		Description = config.Description,
		LabelOffset = -70,
	}, 62)
	setmetatable(self, Dropdown)

	self.Callback = Helpers.Callback(config.Callback)
	self.Options = Helpers.Options(config.Options)
	self.Searchable = Helpers.Boolean(config.Searchable, true)
	self.Multi = true
	self.ValueSet = {}
	self.Order = {}

	createShell(self, config, true)

	local function labelText()
		if #self.Order == 0 then
			return Helpers.ToString(config.DefaultText, "None selected")
		end
		if #self.Order <= 2 then
			return table.concat(self.Order, ", ")
		end
		return tostring(#self.Order) .. " selected"
	end

	function self:RefreshLabel()
		self.ValueLabel.Text = labelText()
	end

	function self:Set(values, silent)
		self.ValueSet = {}
		self.Order = {}
		if type(values) == "table" then
			for _, value in ipairs(values) do
				local text = Helpers.ToString(value, "")
				if self.ValueSet[text] == nil then
					local exists = false
					for _, option in ipairs(self.Options) do
						if option == text then
							exists = true
							break
						end
					end
					if exists then
						self.ValueSet[text] = true
						table.insert(self.Order, text)
					end
				end
			end
		end
		self:RefreshLabel()
		if not silent then
			self.Changed:Fire({ table.unpack(self.Order) })
			Helpers.SafeCall(self.Callback, { table.unpack(self.Order) })
		end
		return self
	end

	function self:ToggleValue(option)
		if self.ValueSet[option] then
			self.ValueSet[option] = nil
			for index, value in ipairs(self.Order) do
				if value == option then
					table.remove(self.Order, index)
					break
				end
			end
		else
			self.ValueSet[option] = true
			table.insert(self.Order, option)
		end
		self:RefreshLabel()
		local copy = { table.unpack(self.Order) }
		self.Changed:Fire(copy)
		Helpers.SafeCall(self.Callback, copy)
		return self
	end

	function self:Get()
		return { table.unpack(self.Order) }
	end

	local default = config.Default
	if default == nil then
		default = config.Defaults
	end
	self:Set(default or {}, true)

	self.Select.MouseButton1Click:Connect(function()
		self:ToggleVisible()
	end)

	self.Cleanup:Add(UserInputService.InputBegan:Connect(function(input)
		if not self.Menu then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if not Helpers.Within(self.Menu, input.Position) and not Helpers.Within(self.Select, input.Position) then
			closeMenu(self)
		end
	end))

	self.Cleanup:Add(section.Tab.Page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		closeMenu(self)
	end))
	self.Cleanup:Add(window.TabChanged:Connect(function()
		closeMenu(self)
	end))

	return self
end

return Dropdown
