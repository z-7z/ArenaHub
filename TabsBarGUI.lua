local __cache = {}
local __chunks = {
["Theme"] = function(script, require)
local Palette = {
	Background = Color3.fromRGB(8, 8, 8),
	Sidebar = Color3.fromRGB(9, 9, 9),
	Rail = Color3.fromRGB(9, 9, 9),
	MainPanel = Color3.fromRGB(17, 17, 17),
	Selected = Color3.fromRGB(48, 48, 48),
	PrimaryText = Color3.fromRGB(242, 242, 242),
	SecondaryText = Color3.fromRGB(133, 133, 133),
	Accent = Color3.fromRGB(255, 181, 46),
	Border = Color3.fromRGB(36, 36, 36),
	OuterBorder = Color3.fromRGB(46, 46, 46),
	Divider = Color3.fromRGB(31, 31, 31),
	BorderSoft = Color3.fromRGB(28, 28, 28),
	Hover = Color3.fromRGB(22, 22, 22),
	RowActive = Color3.fromRGB(30, 30, 30),
	SectionBg = Color3.fromRGB(19, 19, 19),
	TrackText = Color3.fromRGB(189, 189, 189),
	MutedIcon = Color3.fromRGB(85, 85, 85),
	ToggleOff = Color3.fromRGB(42, 42, 42),
	KnobOff = Color3.fromRGB(154, 154, 154),
	InputBg = Color3.fromRGB(26, 26, 26),
	DangerBg = Color3.fromRGB(42, 23, 23),
	DangerText = Color3.fromRGB(255, 122, 122),
	DangerBorder = Color3.fromRGB(74, 35, 35),
	White = Color3.fromRGB(255, 255, 255),
	BadgeText = Color3.fromRGB(32, 21, 3),
}

local Sizes = {
	RootWidth = 1180,
	RootHeight = 740,
	RailWidth = 56,
	SidebarWidth = 230,
	MainMargin = 10,
	RowHeight = 34,
	RowGap = 3,
	GroupHeaderHeight = 30,
	CornerRoot = 18,
	CornerMain = 14,
	CornerCard = 12,
	CornerRow = 8,
}

local Settings = {
	Animations = true,
	CountsVisible = true,
	Compact = false,
	SidebarWidth = 230,
	ToggleKey = nil,
	ScaleOverride = nil,
}

return {
	Palette = Palette,
	Sizes = Sizes,
	Settings = Settings,
	DefaultAccent = Color3.fromRGB(255, 181, 46),
}
end,
["State"] = function(script, require)
local State = {
	UI = {},
	Groups = {},
	GroupById = {},
	TabsById = {},
	PagesByTabId = {},
	SectionById = {},
	RailById = {},
	RailOrder = {},
	RailDefinitions = {},
	ControlRefs = {},
	AccentRegistry = {},
	CornerRegistry = {},
	ActiveTweens = {},
	ActiveTabId = nil,
	SelectedRailId = nil,
	DragState = nil,
	RailDragState = nil,
	SliderDrag = nil,
	ListeningBind = nil,
	OpenPopup = nil,
	HeaderToken = 0,
	CompactEffective = false,
	IdCounter = 0,
	Built = false,
}

return State
end,
["Utils"] = function(script, require)
local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent:WaitForChild("Theme"))
local State = require(script.Parent:WaitForChild("State"))

local Settings = Theme.Settings
local PALETTE = Theme.Palette

local Utils = {}

function Utils.Hex(code)
	local r = tonumber(string.sub(code, 2, 3), 16) or 0
	local g = tonumber(string.sub(code, 4, 5), 16) or 0
	local b = tonumber(string.sub(code, 6, 7), 16) or 0
	return Color3.fromRGB(r, g, b)
end

function Utils.Shade(color, amount)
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

function Utils.NextId(prefix)
	State.IdCounter = State.IdCounter + 1
	return prefix .. "-" .. State.IdCounter
end

function Utils.CancelTweenFor(obj, prop)
	local perObj = State.ActiveTweens[obj]
	if perObj and perObj[prop] then
		perObj[prop]:Cancel()
		perObj[prop] = nil
	end
end

function Utils.TweenObj(obj, props, duration, style, direction)
	local perObj = State.ActiveTweens[obj]
	if not perObj then
		perObj = {}
		State.ActiveTweens[obj] = perObj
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

function Utils.AddCorner(obj, radius, kind)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = obj
	if kind then
		table.insert(State.CornerRegistry, { Corner = corner, Kind = kind })
	end
	return corner
end

function Utils.SetCornerRadius(kind, radius)
	for _, entry in ipairs(State.CornerRegistry) do
		if entry.Kind == kind then
			pcall(function()
				entry.Corner.CornerRadius = UDim.new(0, radius)
			end)
		end
	end
end

function Utils.AddStroke(obj, color, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = obj
	return stroke
end

function Utils.AddPadding(obj, left, top, right, bottom)
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, left)
	padding.PaddingTop = UDim.new(0, top)
	padding.PaddingRight = UDim.new(0, right)
	padding.PaddingBottom = UDim.new(0, bottom)
	padding.Parent = obj
	return padding
end

function Utils.CreateLabel(parent, o)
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

function Utils.CreateButton(parent, o)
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
		Utils.AddCorner(button, o.Corner, o.CornerKind)
	end
	button.Parent = parent
	return button
end

function Utils.RegisterAccent(obj, kind)
	table.insert(State.AccentRegistry, { Obj = obj, Kind = kind })
end

function Utils.SetAccent(color)
	PALETTE.Accent = color
	for _, entry in ipairs(State.AccentRegistry) do
		local obj = entry.Obj
		pcall(function()
			if entry.Kind == "bg" then
				obj.BackgroundColor3 = color
			elseif entry.Kind == "text" then
				obj.TextColor3 = color
			elseif entry.Kind == "stroke" then
				obj.Color = color
			elseif entry.Kind == "tint" then
				obj.ImageColor3 = color
			end
		end)
	end
	for _, refs in pairs(State.ControlRefs) do
		if refs.Type == "Toggle" and refs.Refresh then
			refs.Refresh()
		end
	end
end

return Utils
end,
["Icons"] = function(script, require)
local Icons = {}

local DATA = {
	home = { 16898613509, 820, 147 },
	calendar = { 16898612819, 355, 918 },
	["calendar-days"] = { 16898612819, 869, 147 },
	["file-text"] = { 16898613353, 869, 355 },
	file = { 16898613353, 820, 661 },
	folder = { 16898613353, 404, 967 },
	bed = { 16898612819, 771, 0 },
	["bed-double"] = { 16898612629, 918, 955 },
	["clipboard-check"] = { 16898613044, 869, 514 },
	["clipboard-list"] = { 16898613044, 612, 771 },
	["log-out"] = { 16898613509, 820, 955 },
	history = { 16898613509, 869, 98 },
	["book-open"] = { 16898612819, 820, 355 },
	users = { 16898613869, 967, 98 },
	["users-round"] = { 16898613869, 563, 967 },
	user = { 16898613869, 661, 869 },
	["layout-grid"] = { 16898613509, 918, 404 },
	list = { 16898613509, 869, 808 },
	archive = { 16898612629, 918, 49 },
	["archive-restore"] = { 16898612629, 514, 918 },
	inbox = { 16898613509, 918, 563 },
	sparkles = { 16898613777, 918, 49 },
	["circle-dot"] = { 16898613044, 514, 771 },
	["circle-alert"] = { 16898612819, 918, 808 },
	["circle-check"] = { 16898612819, 869, 955 },
	["triangle-alert"] = { 16898613869, 967, 0 },
	siren = { 16898613777, 771, 147 },
	["heart-pulse"] = { 16898613509, 771, 661 },
	heart = { 16898613509, 661, 771 },
	scissors = { 16898613699, 820, 857 },
	smile = { 16898613777, 869, 563 },
	baby = { 16898612629, 771, 808 },
	pill = { 16898613699, 563, 820 },
	cross = { 16898613044, 869, 453 },
	stethoscope = { 16898613777, 147, 967 },
	syringe = { 16898613777, 918, 808 },
	ambulance = { 16898612629, 771, 404 },
	activity = { 16898612629, 514, 771 },
	hospital = { 16898613509, 147, 820 },
	["shield-plus"] = { 16898613777, 771, 563 },
	["briefcase-medical"] = { 16898612819, 820, 404 },
	settings = { 16898613777, 771, 257 },
	["chevron-down"] = { 16898612819, 196, 918 },
	check = { 16898612819, 710, 869 },
	x = { 16898613869, 869, 906 },
	plus = { 16898613699, 257, 918 },
	["circle-plus"] = { 16898613044, 869, 0 },
	["sliders-horizontal"] = { 16898613777, 820, 355 },
	palette = { 16898613613, 453, 918 },
	keyboard = { 16898613509, 453, 820 },
	search = { 16898613699, 918, 857 },
	eye = { 16898613353, 771, 563 },
	bell = { 16898612819, 820, 257 },
	star = { 16898613777, 967, 147 },
	clock = { 16898613044, 771, 661 },
	timer = { 16898613869, 918, 0 },
	info = { 16898613509, 612, 869 },
	menu = { 16898613613, 49, 820 },
	["grip-vertical"] = { 16898613509, 0, 869 },
	["rotate-ccw"] = { 16898613699, 967, 355 },
	["refresh-ccw"] = { 16898613699, 820, 453 },
	["badge-check"] = { 16898612629, 967, 147 },
	["door-open"] = { 16898613044, 967, 759 },
	flag = { 16898613353, 98, 918 },
	bookmark = { 16898612819, 514, 918 },
	tag = { 16898613777, 967, 906 },
	send = { 16898613699, 967, 857 },
}

function Icons.Get(name)
	if type(name) == "number" then
		return {
			Image = "rbxassetid://" .. name,
			ImageRectOffset = Vector2.new(0, 0),
			ImageRectSize = Vector2.new(0, 0),
		}
	end
	if type(name) == "string" and string.sub(name, 1, 11) == "rbxassetid://" then
		return {
			Image = name,
			ImageRectOffset = Vector2.new(0, 0),
			ImageRectSize = Vector2.new(0, 0),
		}
	end
	local entry = DATA[name]
	if entry then
		return {
			Image = "rbxassetid://" .. entry[1],
			ImageRectOffset = Vector2.new(entry[2], entry[3]),
			ImageRectSize = Vector2.new(entry[4] or 48, entry[5] or 48),
		}
	end
	return nil
end

function Icons.Register(name, assetId, offsetX, offsetY, rectW, rectH)
	DATA[name] = { assetId, offsetX or 0, offsetY or 0, rectW, rectH }
end

function Icons.Make(parent, name, size, color, position, anchorPoint, zIndex)
	local img = Instance.new("ImageLabel")
	img.Name = "Icon"
	img.BackgroundTransparency = 1
	img.BorderSizePixel = 0
	img.Size = UDim2.new(0, size, 0, size)
	img.ScaleType = Enum.ScaleType.Fit
	img.ZIndex = zIndex or 2
	local data = Icons.Get(name)
	if data then
		img.Image = data.Image
		img.ImageRectOffset = data.ImageRectOffset
		img.ImageRectSize = data.ImageRectSize
	end
	if color then
		img.ImageColor3 = color
	end
	if position then
		img.Position = position
	end
	if anchorPoint then
		img.AnchorPoint = anchorPoint
	end
	img.Parent = parent
	return img
end

Icons.Data = DATA

return Icons
end,
["Widgets"] = function(script, require)
local UserInputService = game:GetService("UserInputService")
local TouchLayout = UserInputService.TouchEnabled

local Theme = require(script.Parent:WaitForChild("Theme"))
local State = require(script.Parent:WaitForChild("State"))
local Utils = require(script.Parent:WaitForChild("Utils"))
local Icons = require(script.Parent:WaitForChild("Icons"))

local PALETTE = Theme.Palette
local Hex = Utils.Hex

local Widgets = {}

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

function Widgets.ControlHeight(def)
	if def.Type == "Toggle" then
		return def.Desc and 56 or 46
	end
	if def.Type == "Slider" then
		return TouchLayout and 72 or 64
	end
	if TouchLayout and (def.Type == "Dropdown" or def.Type == "Textbox" or def.Type == "ColorPicker" or def.Type == "Keybind") then
		return 78
	end
	if def.Type == "Label" then
		return def.Height or 36
	end
	if def.Type == "Divider" then
		return 13
	end
	if def.Type == "Button" then
		return def.Desc and 60 or 48
	end
	return 48
end

local function StyleControlSurface(root)
	root.BackgroundColor3 = Hex("#151515")
	root.BackgroundTransparency = 0
	Utils.AddCorner(root, 9, "row")
	local stroke = Utils.AddStroke(root, PALETTE.BorderSoft, 1)
	root.MouseEnter:Connect(function()
		Utils.TweenObj(root, { BackgroundColor3 = Hex("#1B1B1B") }, 0.14)
		Utils.TweenObj(stroke, { Color = PALETTE.Border }, 0.14)
	end)
	root.MouseLeave:Connect(function()
		Utils.TweenObj(root, { BackgroundColor3 = Hex("#151515") }, 0.14)
		Utils.TweenObj(stroke, { Color = PALETTE.BorderSoft }, 0.14)
	end)
	return stroke
end

function Widgets.ClosePopup()
	if State.OpenPopup then
		local refs = State.OpenPopup
		State.OpenPopup = nil
		refs.Close()
	end
end

local function BuildToggle(parent, def)
	local root = Instance.new("Frame")
	root.Name = "Toggle"
	root.Size = UDim2.new(1, 0, 0, Widgets.ControlHeight(def))
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1
	StyleControlSurface(root)

	if def.Desc then
		Utils.CreateLabel(root, {
			Text = def.Text or "",
			TextSize = 14,
			Color = PALETTE.PrimaryText,
			Size = UDim2.new(1, -82, 0, 18),
			Position = UDim2.new(0, 12, 0, 3),
			ZIndex = 2,
		})
		Utils.CreateLabel(root, {
			Text = def.Desc,
			TextSize = 12,
			Color = PALETTE.SecondaryText,
			Size = UDim2.new(1, -82, 0, 16),
			Position = UDim2.new(0, 12, 0, 25),
			ZIndex = 2,
		})
	else
		Utils.CreateLabel(root, {
			Text = def.Text or "",
			TextSize = 14,
			Color = PALETTE.PrimaryText,
			Position = UDim2.new(0, 12, 0, 0),
			Size = UDim2.new(1, -82, 1, 0),
			ZIndex = 2,
		})
	end

	local pill = Utils.CreateButton(root, {
		Size = UDim2.new(0, 44, 0, 24),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Bg = PALETTE.ToggleOff,
		Corner = 13,
		ZIndex = 2,
	})

	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.BackgroundColor3 = PALETTE.KnobOff
	knob.BorderSizePixel = 0
	knob.ZIndex = 3
	Utils.AddCorner(knob, 9)
	knob.Parent = pill

	local toggleStroke = Utils.AddStroke(pill, PALETTE.Border, 1)
	local state = def.Default and true or false
	if state then
		pill.BackgroundColor3 = PALETTE.Accent
		toggleStroke.Color = PALETTE.Accent
		knob.BackgroundColor3 = PALETTE.White
		knob.Position = UDim2.new(0, 23, 0, 3)
	else
		knob.Position = UDim2.new(0, 3, 0, 3)
	end

	local refs = { Type = "Toggle", Root = root }

	local function refresh()
		if state then
			Utils.TweenObj(pill, { BackgroundColor3 = PALETTE.Accent }, 0.18)
			Utils.TweenObj(toggleStroke, { Color = PALETTE.Accent }, 0.18)
			Utils.TweenObj(knob, { Position = UDim2.new(0, 23, 0, 3), BackgroundColor3 = PALETTE.White }, 0.18)
		else
			Utils.TweenObj(pill, { BackgroundColor3 = PALETTE.ToggleOff }, 0.18)
			Utils.TweenObj(toggleStroke, { Color = PALETTE.Border }, 0.18)
			Utils.TweenObj(knob, { Position = UDim2.new(0, 3, 0, 3), BackgroundColor3 = PALETTE.KnobOff }, 0.18)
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
	if maxV <= minV then
		maxV = minV + 1
	end
	local inc = def.Increment or 1
	if inc <= 0 then
		inc = 1
	end

	local root = Instance.new("Frame")
	root.Name = "Slider"
	root.Size = UDim2.new(1, 0, 0, Widgets.ControlHeight(def))
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1
	StyleControlSurface(root)

	Utils.CreateLabel(root, {
		Text = def.Text or "",
		TextSize = 14,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(1, -150, 0, 20),
		Position = UDim2.new(0, 12, 0, 2),
		ZIndex = 2,
	})

	local valueLabel = Utils.CreateLabel(root, {
		Font = Enum.Font.Code,
		TextSize = 13,
		Color = PALETTE.TrackText,
		Size = UDim2.new(0, 110, 0, 20),
		Position = UDim2.new(1, -12, 0, 2),
		AnchorPoint = Vector2.new(1, 0),
		XAlignment = Enum.TextXAlignment.Right,
		ZIndex = 2,
	})

	local trackBtn = Utils.CreateButton(root, {
		Size = UDim2.new(1, -24, 0, 24),
		Position = UDim2.new(0, 12, 0, TouchLayout and 42 or 34),
		Transparency = 1,
		ZIndex = 2,
	})

	local trackBg = Instance.new("Frame")
	trackBg.BorderSizePixel = 0
	trackBg.BackgroundColor3 = Hex("#303030")
	trackBg.Size = UDim2.new(1, 0, 0, 5)
	trackBg.Position = UDim2.new(0, 0, 0, 8)
	trackBg.ZIndex = 3
	Utils.AddCorner(trackBg, 3)
	trackBg.Parent = trackBtn

	local fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	fill.BackgroundColor3 = PALETTE.Accent
	fill.Size = UDim2.new(0, 0, 0, 5)
	fill.Position = UDim2.new(0, 0, 0, 8)
	fill.ZIndex = 4
	Utils.AddCorner(fill, 3)
	fill.Parent = trackBtn
	Utils.RegisterAccent(fill, "bg")

	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.Position = UDim2.new(0, 0, 0.5, 0)
	knob.BackgroundColor3 = PALETTE.White
	knob.BorderSizePixel = 0
	knob.ZIndex = 5
	Utils.AddCorner(knob, 9)
	local knobStroke = Utils.AddStroke(knob, PALETTE.Accent, 2)
	Utils.RegisterAccent(knobStroke, "stroke")
	knob.Parent = trackBtn

	local refs = { Type = "Slider", Root = root, Min = minV, Max = maxV, Track = trackBtn }
	local value = def.Value or minV

	local function formatValue(v)
		local decimals = def.Decimals or 0
		return string.format("%." .. decimals .. "f", v) .. (def.Suffix or "")
	end

	local function applyVisual()
		local alpha = (value - minV) / (maxV - minV)
		fill.Size = UDim2.new(alpha, 0, 0, 5)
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

	trackBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			State.SliderDrag = refs
			refs.ApplyFromInput(input)
		end
	end)

	applyVisual()
	root.Parent = parent
	return refs
end

local function BuildDropdown(parent, def)
	local options = def.Options or {}

	local root = Instance.new("Frame")
	root.Name = "Dropdown"
	root.Size = UDim2.new(1, 0, 0, Widgets.ControlHeight(def))
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1
	StyleControlSurface(root)

	local section = parent.Parent

	Utils.CreateLabel(root, {
		Text = def.Text or "",
		TextSize = 14,
		Color = PALETTE.PrimaryText,
		Position = UDim2.new(0, 12, 0, TouchLayout and 4 or 0),
		Size = TouchLayout and UDim2.new(1, -24, 0, 20) or UDim2.new(1, -226, 1, 0),
		ZIndex = 2,
	})

	local face = Utils.CreateButton(root, {
		Size = TouchLayout and UDim2.new(1, -24, 0, 38) or UDim2.new(0, 190, 0, 36),
		AnchorPoint = TouchLayout and Vector2.new(0, 0) or Vector2.new(1, 0.5),
		Position = TouchLayout and UDim2.new(0, 12, 0, 34) or UDim2.new(1, -12, 0.5, 0),
		Bg = Hex("#191919"),
		Corner = 9,
		ZIndex = 2,
	})
	Utils.AddStroke(face, PALETTE.Border, 1)

	local faceLabel = Utils.CreateLabel(face, {
		Text = def.Value or options[1] or "",
		TextSize = 13,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(1, -34, 1, 0),
		Position = UDim2.new(0, 12, 0, 0),
		Truncate = true,
		ZIndex = 3,
	})

	Icons.Make(face, "chevron-down", 16, PALETTE.SecondaryText, UDim2.new(1, -20, 0.5, 0), Vector2.new(0.5, 0.5), 3)

	local popupWidth = TouchLayout and 190 or 190
	local popupHeight = #options * 42 + 8
	local popup = Instance.new("Frame")
	popup.Name = "DropdownPopup"
	popup.AnchorPoint = Vector2.new(1, 0)
	popup.Position = UDim2.new(1, -12, 1, 4)
	popup.Size = UDim2.new(0, popupWidth, 0, popupHeight)
	popup.BackgroundColor3 = Hex("#1B1B1B")
	popup.BorderSizePixel = 0
	popup.ClipsDescendants = true
	popup.Visible = false
	popup.ZIndex = 60
	Utils.AddCorner(popup, 10)
	Utils.AddStroke(popup, PALETTE.Border, 1)
	popup.Parent = root

	local value = def.Value or options[1]
	local refs = { Type = "Dropdown", Root = root }
	local checks = {}
	local optionRows = {}
	local optionLabels = {}

	local function refreshChecks()
		for i, option in ipairs(options) do
			local selected = option == value
			checks[i].Visible = selected
			optionRows[i].BackgroundTransparency = selected and 0 or 1
			optionRows[i].BackgroundColor3 = PALETTE.RowActive
			optionLabels[i].TextColor3 = selected and PALETTE.PrimaryText or PALETTE.TrackText
		end
	end

	for i, option in ipairs(options) do
		local btn = Utils.CreateButton(popup, {
			Size = UDim2.new(1, -8, 0, 40),
			Position = UDim2.new(0, 4, 0, 4 + (i - 1) * 42),
			Transparency = 1,
			Corner = 8,
			ZIndex = 61,
		})
		local optionLabel = Utils.CreateLabel(btn, {
			Text = option,
			TextSize = 13,
			Color = PALETTE.TrackText,
			Size = UDim2.new(1, -36, 1, 0),
			Position = UDim2.new(0, 12, 0, 0),
			Truncate = true,
			ZIndex = 62,
		})
		optionRows[i] = btn
		optionLabels[i] = optionLabel
		local check = Icons.Make(btn, "check", 16, PALETTE.Accent, UDim2.new(1, -20, 0.5, 0), Vector2.new(0.5, 0.5), 62)
		Utils.RegisterAccent(check, "tint")
		check.Visible = option == value
		checks[i] = check

		btn.MouseEnter:Connect(function()
			Utils.TweenObj(btn, { BackgroundColor3 = Hex("#242424"), BackgroundTransparency = 0 }, 0.12)
		end)
		btn.MouseLeave:Connect(function()
			Utils.TweenObj(btn, { BackgroundTransparency = 1 }, 0.12)
		end)
		btn.Activated:Connect(function()
			refs.Set(option, true)
			Widgets.ClosePopup()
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
		if State.OpenPopup == refs then
			State.OpenPopup = nil
		end
		if section then
			section.ZIndex = 1
		end
		root.ZIndex = 1
		local tw = Utils.TweenObj(popup, { Size = UDim2.new(0, popupWidth, 0, 0) }, 0.16)
		tw.Completed:Connect(function()
			popup.Visible = false
		end)
	end

	local function open()
		Widgets.ClosePopup()
		State.OpenPopup = refs
		if section then
			section.ZIndex = 60
		end
		root.ZIndex = 60
		popup.Visible = true
		popup.Size = UDim2.new(0, popupWidth, 0, 0)
		Utils.TweenObj(popup, { Size = UDim2.new(0, popupWidth, 0, popupHeight) }, 0.18)
	end

	face.Activated:Connect(function()
		if State.OpenPopup == refs then
			Widgets.ClosePopup()
		else
			open()
		end
	end)
	face.MouseEnter:Connect(function()
		Utils.TweenObj(face, { BackgroundColor3 = Hex("#252525") }, 0.15)
	end)
	face.MouseLeave:Connect(function()
		Utils.TweenObj(face, { BackgroundColor3 = Hex("#191919") }, 0.15)
	end)

	root.Parent = parent
	return refs
end

local function BuildButton(parent, def)
	local root = Instance.new("Frame")
	root.Name = "Button"
	root.Size = UDim2.new(1, 0, 0, Widgets.ControlHeight(def))
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1

	local style = def.Style or "Secondary"
	local baseColor = Hex("#242424")
	local textColor = PALETTE.PrimaryText
	local outlineColor = PALETTE.Border
	if style == "Primary" then
		baseColor = PALETTE.Accent
		textColor = Hex("#201503")
		outlineColor = Utils.Shade(PALETTE.Accent, -0.2)
	elseif style == "Danger" then
		baseColor = PALETTE.DangerBg
		textColor = PALETTE.DangerText
		outlineColor = PALETTE.DangerBorder
	end

	local btn = Utils.CreateButton(root, {
		Text = def.Text or "Button",
		Font = Enum.Font.GothamSemibold,
		TextSize = 14,
		Color = textColor,
		Size = UDim2.new(1, 0, 0, 42),
		Position = UDim2.new(0, 0, 0, 3),
		Bg = baseColor,
		Corner = 9,
		CornerKind = "row",
		XAlignment = def.Icon and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
		ZIndex = 2,
	})
	local buttonStroke = Utils.AddStroke(btn, outlineColor, 1)
	if style == "Primary" then
		Utils.RegisterAccent(btn, "bg")
	end

	if def.Icon then
		Utils.AddPadding(btn, 42, 0, 14, 0)
		Icons.Make(btn, def.Icon, 17, textColor, UDim2.new(0, 21, 0.5, 0), Vector2.new(0.5, 0.5), 3)
	else
		Utils.AddPadding(btn, 14, 0, 14, 0)
	end

	local function currentBase()
		if style == "Primary" then
			return PALETTE.Accent
		end
		return baseColor
	end

	btn.MouseEnter:Connect(function()
		local hoverColor
		if style == "Primary" then
			hoverColor = Utils.Shade(currentBase(), 0.12)
		elseif style == "Danger" then
			hoverColor = Hex("#3A2020")
		else
			hoverColor = Hex("#303030")
		end
		Utils.TweenObj(btn, { BackgroundColor3 = hoverColor }, 0.14)
		Utils.TweenObj(buttonStroke, { Color = style == "Primary" and PALETTE.Accent or PALETTE.OuterBorder }, 0.14)
	end)
	btn.MouseLeave:Connect(function()
		Utils.TweenObj(btn, { BackgroundColor3 = currentBase() }, 0.14)
		Utils.TweenObj(buttonStroke, { Color = outlineColor }, 0.14)
	end)
	btn.Activated:Connect(function()
		Utils.TweenObj(btn, { BackgroundColor3 = Utils.Shade(currentBase(), -0.1) }, 0.06)
		task.delay(0.08, function()
			Utils.TweenObj(btn, { BackgroundColor3 = currentBase() }, 0.13)
		end)
		if def.Callback then
			def.Callback()
		end
	end)

	if def.Desc then
		Utils.CreateLabel(root, {
			Text = def.Desc,
			TextSize = 11,
			Color = PALETTE.SecondaryText,
			Size = UDim2.new(1, -8, 0, 14),
			Position = UDim2.new(0, 4, 0, 45),
			ZIndex = 2,
		})
	end

	local refs = { Type = "Button", Root = root, Button = btn }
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
	root.Size = UDim2.new(1, 0, 0, Widgets.ControlHeight(def))
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1
	StyleControlSurface(root)

	if def.Text then
		Utils.CreateLabel(root, {
			Text = def.Text,
			TextSize = 14,
			Color = PALETTE.PrimaryText,
			Position = UDim2.new(0, 12, 0, TouchLayout and 4 or 0),
			Size = TouchLayout and UDim2.new(1, -24, 0, 20) or UDim2.new(1, -238, 1, 0),
			ZIndex = 2,
		})
	end

	local box = Instance.new("TextBox")
	box.AnchorPoint = TouchLayout and Vector2.new(0, 0) or Vector2.new(1, 0.5)
	box.Position = TouchLayout and UDim2.new(0, 12, 0, 34) or UDim2.new(1, -12, 0.5, 0)
	box.Size = TouchLayout and UDim2.new(1, -24, 0, 38) or UDim2.new(0, 200, 0, 36)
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
	Utils.AddCorner(box, 9)
	local inputStroke = Utils.AddStroke(box, PALETTE.Border, 1)
	if def.Icon then
		Utils.AddPadding(box, 34, 0, 10, 0)
		Icons.Make(box, def.Icon, 16, PALETTE.SecondaryText, UDim2.new(0, 18, 0.5, 0), Vector2.new(0.5, 0.5), 3)
	else
		Utils.AddPadding(box, 10, 0, 10, 0)
	end
	box.Parent = root

	local refs = { Type = "Textbox", Root = root, Box = box }
	function refs.Set(v)
		box.Text = tostring(v or "")
	end
	function refs.Get()
		return box.Text
	end

	box.Focused:Connect(function()
		Utils.TweenObj(inputStroke, { Color = PALETTE.Accent }, 0.14)
	end)
	box.FocusLost:Connect(function(enterPressed)
		Utils.TweenObj(inputStroke, { Color = PALETTE.Border }, 0.14)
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

local function BuildColorPicker(parent, def)
	local root = Instance.new("Frame")
	root.Name = "ColorPicker"
	root.Size = UDim2.new(1, 0, 0, Widgets.ControlHeight(def))
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1
	StyleControlSurface(root)

	local section = parent.Parent

	Utils.CreateLabel(root, {
		Text = def.Text or "",
		TextSize = 14,
		Color = PALETTE.PrimaryText,
		Position = UDim2.new(0, 12, 0, TouchLayout and 4 or 0),
		Size = TouchLayout and UDim2.new(1, -24, 0, 20) or UDim2.new(1, -194, 1, 0),
		ZIndex = 2,
	})

	local current = def.Value or Hex("#FFB52E")

	local swatch = Utils.CreateButton(root, {
		Size = TouchLayout and UDim2.new(1, -24, 0, 38) or UDim2.new(0, 148, 0, 34),
		AnchorPoint = TouchLayout and Vector2.new(0, 0) or Vector2.new(1, 0.5),
		Position = TouchLayout and UDim2.new(0, 12, 0, 34) or UDim2.new(1, -12, 0.5, 0),
		Bg = current,
		Corner = 9,
		ZIndex = 2,
	})
	Utils.AddStroke(swatch, PALETTE.Border, 1)

	local hexLabel = Utils.CreateLabel(swatch, {
		Font = Enum.Font.Code,
		TextSize = 12,
		Size = UDim2.new(1, 0, 1, 0),
		XAlignment = Enum.TextXAlignment.Center,
		ZIndex = 3,
	})

	local cols = TouchLayout and 3 or 4
	local rows = math.ceil(#COLOR_PRESETS / cols)
	local popupW = 8 + cols * 52 + (cols - 1) * 6 + 8
	local popupH = 8 + rows * 26 + (rows - 1) * 6 + 8

	local popup = Instance.new("Frame")
	popup.Name = "ColorPopup"
	popup.AnchorPoint = Vector2.new(1, 0)
	popup.Position = UDim2.new(1, -12, 1, 4)
	popup.Size = UDim2.new(0, popupW, 0, popupH)
	popup.BackgroundColor3 = Hex("#1B1B1B")
	popup.BorderSizePixel = 0
	popup.ClipsDescendants = true
	popup.Visible = false
	popup.ZIndex = 60
	Utils.AddCorner(popup, 10)
	Utils.AddStroke(popup, PALETTE.Border, 1)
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
		local btn = Utils.CreateButton(popup, {
			Size = UDim2.new(0, 52, 0, 26),
			Position = UDim2.new(0, 8 + col * 58, 0, 8 + row * 32),
			Bg = preset,
			Corner = 7,
			ZIndex = 61,
		})
		local presetColor = preset
		btn.Activated:Connect(function()
			refs.Set(presetColor, true)
			Widgets.ClosePopup()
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
		if State.OpenPopup == refs then
			State.OpenPopup = nil
		end
		if section then
			section.ZIndex = 1
		end
		root.ZIndex = 1
		local tw = Utils.TweenObj(popup, { Size = UDim2.new(0, popupW, 0, 0) }, 0.16)
		tw.Completed:Connect(function()
			popup.Visible = false
		end)
	end

	local function open()
		Widgets.ClosePopup()
		State.OpenPopup = refs
		if section then
			section.ZIndex = 60
		end
		root.ZIndex = 60
		popup.Visible = true
		popup.Size = UDim2.new(0, popupW, 0, 0)
		Utils.TweenObj(popup, { Size = UDim2.new(0, popupW, 0, popupH) }, 0.18)
	end

	swatch.Activated:Connect(function()
		if State.OpenPopup == refs then
			Widgets.ClosePopup()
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
	root.Size = UDim2.new(1, 0, 0, Widgets.ControlHeight(def))
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1
	StyleControlSurface(root)

	Utils.CreateLabel(root, {
		Text = def.Text or "",
		TextSize = 14,
		Color = PALETTE.PrimaryText,
		Position = UDim2.new(0, 12, 0, TouchLayout and 4 or 0),
		Size = TouchLayout and UDim2.new(1, -24, 0, 20) or UDim2.new(1, -190, 1, 0),
		ZIndex = 2,
	})

	local btn = Utils.CreateButton(root, {
		Size = TouchLayout and UDim2.new(1, -24, 0, 38) or UDim2.new(0, 150, 0, 36),
		AnchorPoint = TouchLayout and Vector2.new(0, 0) or Vector2.new(1, 0.5),
		Position = TouchLayout and UDim2.new(0, 12, 0, 34) or UDim2.new(1, -12, 0.5, 0),
		Bg = PALETTE.InputBg,
		Corner = 8,
		ZIndex = 2,
	})
	local keyStroke = Utils.AddStroke(btn, PALETTE.Border, 1)

	local keyLabel = Utils.CreateLabel(btn, {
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
		Utils.TweenObj(keyStroke, { Color = PALETTE.Border }, 0.12)
		if fire ~= false and def.Callback then
			def.Callback(current)
		end
	end
	function refs.Get()
		return current
	end

	btn.Activated:Connect(function()
		if TouchLayout then
			keyLabel.Text = "Keyboard only"
			return
		end
		State.ListeningBind = refs
		keyLabel.Text = "Press a key"
		Utils.TweenObj(keyStroke, { Color = PALETTE.Accent }, 0.12)
	end)
	btn.MouseEnter:Connect(function()
		Utils.TweenObj(btn, { BackgroundColor3 = Hex("#222222") }, 0.15)
	end)
	btn.MouseLeave:Connect(function()
		Utils.TweenObj(btn, { BackgroundColor3 = PALETTE.InputBg }, 0.15)
	end)

	root.Parent = parent
	return refs
end

local function BuildLabelControl(parent, def)
	local root = Instance.new("Frame")
	root.Name = "Label"
	root.Size = UDim2.new(1, 0, 0, Widgets.ControlHeight(def))
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1

	local label = Utils.CreateLabel(root, {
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

function Widgets.BuildControl(parent, ctrlDef, tab, order)
	local builder = ControlBuilders[ctrlDef.Type]
	if not builder then
		return nil
	end
	local refs = builder(parent, ctrlDef, tab)
	refs.Root.LayoutOrder = order
	refs.Type = ctrlDef.Type
	if ctrlDef.Id then
		State.ControlRefs[ctrlDef.Id] = refs
		tab.ControlRefs[ctrlDef.Id] = refs
	end
	return refs
end

function Widgets.BuildSection(scroll, def, tab, order)
	local startY = def.Subtitle and 56 or 44
	local total = startY + 14
	local controls = def.Controls or {}
	for i, ctrl in ipairs(controls) do
		total = total + Widgets.ControlHeight(ctrl)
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
	Utils.AddCorner(section, Theme.Sizes.CornerCard, "card")
	Utils.AddStroke(section, PALETTE.Border, 1)

	Utils.CreateLabel(section, {
		Text = def.Title or "",
		Font = Enum.Font.GothamSemibold,
		TextSize = 14,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(0, 340, 0, 20),
		Position = UDim2.new(0, 16, 0, 12),
		ZIndex = 2,
	})

	if def.Subtitle then
		Utils.CreateLabel(section, {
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
		Widgets.BuildControl(container, ctrlDef, tab, i)
	end

	section.Parent = scroll
	return section, container
end

function Widgets.SetControlById(id, value, fire)
	local refs = State.ControlRefs[id]
	if refs and refs.Set then
		refs.Set(value, fire)
	end
end

function Widgets.HandleInputChanged(input)
	if State.SliderDrag then
		State.SliderDrag.ApplyFromInput(input)
		return true
	end
	return false
end

function Widgets.HandleInputEnded(input)
	if input.UserInputType ~= Enum.UserInputType.MouseButton1
		and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	if State.SliderDrag then
		State.SliderDrag = nil
	end
end

function Widgets.HandleInputBegan(input, gameProcessed)
	if State.ListeningBind then
		if input.UserInputType == Enum.UserInputType.Keyboard then
			local refs = State.ListeningBind
			State.ListeningBind = nil
			refs.Set(input.KeyCode, true)
		end
		return
	end
	if gameProcessed then
		return
	end
	if Theme.Settings.ToggleKey and input.KeyCode == Theme.Settings.ToggleKey and not UserInputService:GetFocusedTextBox() then
		if State.UI.ToggleVisibility then
			State.UI.ToggleVisibility()
		elseif State.UI.Container then
			State.UI.Container.Visible = not State.UI.Container.Visible
		end
	end
end

return Widgets
end,
["Pages"] = function(script, require)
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
end,
["Tabs"] = function(script, require)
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
end,
["Window"] = function(script, require)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Theme = require(script.Parent:WaitForChild("Theme"))
local State = require(script.Parent:WaitForChild("State"))
local Utils = require(script.Parent:WaitForChild("Utils"))
local Icons = require(script.Parent:WaitForChild("Icons"))
local Tabs = require(script.Parent:WaitForChild("Tabs"))
local Widgets = require(script.Parent:WaitForChild("Widgets"))

local PALETTE = Theme.Palette
local SIZES = Theme.Sizes
local UI = State.UI

local Window = {}

function Window.SetVisible(visible)
	if UI.Container then
		UI.Container.Visible = visible and true or false
	end
	if UI.ReopenButton then
		UI.ReopenButton.Visible = not visible
	end
end

function Window.ToggleInterface()
	Window.SetVisible(not (UI.Container and UI.Container.Visible))
end

function Window.BuildInterface()
	if State.Built then
		return
	end
	State.Built = true

	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")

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
	UI.SetVisible = Window.SetVisible
	UI.ToggleVisibility = Window.ToggleInterface

	local reopenButton = Utils.CreateButton(screenGui, {
		Size = UDim2.new(0, 46, 0, 46),
		Position = UDim2.new(1, -18, 1, -18),
		AnchorPoint = Vector2.new(1, 1),
		Bg = PALETTE.MainPanel,
		Corner = 12,
		ZIndex = 50,
	})
	reopenButton.Name = "ReopenInterfaceButton"
	reopenButton.Visible = false
	Utils.AddStroke(reopenButton, PALETTE.OuterBorder, 1)
	Icons.Make(reopenButton, "eye", 19, PALETTE.PrimaryText, UDim2.new(0.5, 0, 0.5, 0), Vector2.new(0.5, 0.5), 51)
	reopenButton.MouseEnter:Connect(function()
		Utils.TweenObj(reopenButton, { BackgroundColor3 = PALETTE.Selected }, 0.14)
	end)
	reopenButton.MouseLeave:Connect(function()
		Utils.TweenObj(reopenButton, { BackgroundColor3 = PALETTE.MainPanel }, 0.14)
	end)
	reopenButton.Activated:Connect(Window.ToggleInterface)
	UI.ReopenButton = reopenButton

	local shadow = Instance.new("Frame")
	shadow.Name = "Shadow"
	shadow.AnchorPoint = Vector2.new(0.5, 0.5)
	shadow.Position = UDim2.new(0.5, 0, 0.5, 12)
	shadow.Size = UDim2.new(0, SIZES.RootWidth, 0, SIZES.RootHeight)
	shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	shadow.BackgroundTransparency = 0.45
	shadow.BorderSizePixel = 0
	shadow.ZIndex = 1
	Utils.AddCorner(shadow, SIZES.CornerRoot)
	shadow.Parent = container
	UI.Shadow = shadow

	local root = Instance.new("Frame")
	root.Name = "Root"
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.new(0.5, 0, 0.5, 0)
	root.Size = UDim2.new(0, SIZES.RootWidth, 0, SIZES.RootHeight)
	root.BackgroundColor3 = PALETTE.Background
	root.BorderSizePixel = 0
	root.ClipsDescendants = true
	root.ZIndex = 2
	Utils.AddCorner(root, SIZES.CornerRoot)
	Utils.AddStroke(root, PALETTE.OuterBorder, 1)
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

	local logo = Instance.new("Frame")
	logo.Name = "Logo"
	logo.Size = UDim2.new(0, 38, 0, 38)
	logo.Position = UDim2.new(0, (SIZES.RailWidth - 38) / 2, 0, 14)
	logo.BackgroundColor3 = PALETTE.White
	logo.BorderSizePixel = 0
	logo.ZIndex = 2
	Utils.AddCorner(logo, 11)
	logo.Parent = rail
	Icons.Make(logo, "settings", 24, Utils.Hex("#151515"), UDim2.new(0.5, 0, 0.5, 0), Vector2.new(0.5, 0.5), 3)
	UI.Logo = logo

	Tabs.BuildRailItems(State.RailDefinitions)

	local sidebar = Instance.new("Frame")
	sidebar.Name = "Sidebar"
	sidebar.Position = UDim2.new(0, SIZES.RailWidth, 0, 0)
	sidebar.Size = UDim2.new(0, SIZES.SidebarWidth, 1, 0)
	sidebar.BackgroundColor3 = PALETTE.Sidebar
	sidebar.BorderSizePixel = 0
	sidebar.ZIndex = 1
	sidebar.Parent = root
	UI.Sidebar = sidebar

	UI.CasesLabel = Utils.CreateLabel(sidebar, {
		Text = "Navigation",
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
	Utils.AddCorner(mainPanel, SIZES.CornerMain)
	Utils.AddStroke(mainPanel, PALETTE.Border, 1)
	mainPanel.Parent = root
	UI.MainPanel = mainPanel

	UI.Breadcrumb1 = Utils.CreateLabel(mainPanel, {
		Text = "Workspace",
		Font = Enum.Font.Gotham,
		TextSize = 13,
		Color = PALETTE.SecondaryText,
		Size = UDim2.new(0, 170, 0, 42),
		Position = UDim2.new(0, 20, 0, 2),
		ZIndex = 2,
	})
	UI.BreadcrumbSlash = Utils.CreateLabel(mainPanel, {
		Text = "/",
		Font = Enum.Font.Gotham,
		TextSize = 13,
		Color = PALETTE.MutedIcon,
		Size = UDim2.new(0, 14, 0, 42),
		Position = UDim2.new(0, 194, 0, 2),
		ZIndex = 2,
	})
	UI.Breadcrumb2 = Utils.CreateLabel(mainPanel, {
		Text = "Select a tab",
		Font = Enum.Font.GothamSemibold,
		TextSize = 13,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(0, 320, 0, 42),
		Position = UDim2.new(0, 212, 0, 2),
		ZIndex = 2,
	})

	local hideButton = Utils.CreateButton(mainPanel, {
		Size = UDim2.new(0, 34, 0, 34),
		Position = UDim2.new(1, -16, 0, 6),
		AnchorPoint = Vector2.new(1, 0),
		Bg = PALETTE.InputBg,
		Corner = 9,
		ZIndex = 10,
	})
	hideButton.Name = "HideInterfaceButton"
	Utils.AddStroke(hideButton, PALETTE.Border, 1)
	Icons.Make(hideButton, "eye", 16, PALETTE.SecondaryText, UDim2.new(0.5, 0, 0.5, 0), Vector2.new(0.5, 0.5), 11)
	hideButton.MouseEnter:Connect(function()
		Utils.TweenObj(hideButton, { BackgroundColor3 = PALETTE.Selected }, 0.14)
	end)
	hideButton.MouseLeave:Connect(function()
		Utils.TweenObj(hideButton, { BackgroundColor3 = PALETTE.InputBg }, 0.14)
	end)
	hideButton.Activated:Connect(function()
		Window.SetVisible(false)
	end)
	UI.HideButton = hideButton

	local headerDivider = Instance.new("Frame")
	headerDivider.Name = "HeaderDivider"
	headerDivider.Position = UDim2.new(0, 20, 0, 46)
	headerDivider.Size = UDim2.new(1, -40, 0, 1)
	headerDivider.BackgroundColor3 = PALETTE.Divider
	headerDivider.BorderSizePixel = 0
	headerDivider.ZIndex = 1
	headerDivider.Parent = mainPanel

	UI.Title = Utils.CreateLabel(mainPanel, {
		Text = "Select a tab",
		Font = Enum.Font.GothamBold,
		TextSize = 30,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(0, 640, 0, 38),
		Position = UDim2.new(0, 20, 0, 58),
		ZIndex = 2,
	})

	UI.Subtitle = Utils.CreateLabel(mainPanel, {
		Text = "Create groups, tabs, sections and controls through the library API.",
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

	UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseMovement
			and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if Widgets.HandleInputChanged(input) then
			return
		end
		Tabs.HandleInputChanged(input)
	end)
	UserInputService.InputEnded:Connect(function(input)
		Widgets.HandleInputEnded(input)
		Tabs.HandleInputEnded(input)
	end)
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		Widgets.HandleInputBegan(input, gameProcessed)
	end)

	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			Tabs.RefreshResponsive()
		end)
	end
	Tabs.RefreshResponsive()
end

return Window
end,
["Main"] = function(script, require)
local Modules = script.Parent:WaitForChild("Modules")

local Theme = require(Modules:WaitForChild("Theme"))
local State = require(Modules:WaitForChild("State"))
local Utils = require(Modules:WaitForChild("Utils"))
local Icons = require(Modules:WaitForChild("Icons"))
local Tabs = require(Modules:WaitForChild("Tabs"))
local Widgets = require(Modules:WaitForChild("Widgets"))
local Window = require(Modules:WaitForChild("Window"))

local Settings = Theme.Settings

local function ResetSettings()
	Settings.Animations = true
	Settings.CountsVisible = true
	Settings.Compact = false
	Settings.SidebarWidth = 230
	Settings.ScaleOverride = nil

	Utils.SetAccent(Theme.DefaultAccent)
	Utils.SetCornerRadius("card", 12)
	Utils.SetCornerRadius("row", Theme.Sizes.CornerRow)

	Tabs.SetTabFilter("")
	Tabs.RefreshResponsive()
	Tabs.RefreshCountsVisibility()
end

local Main = {
	Palette = Theme.Palette,
	Sizes = Theme.Sizes,
	Settings = Settings,
	Icons = Icons,

	Create = function()
		Window.BuildInterface()
	end,

	AddGroup = function(name, id)
		return Tabs.CreateGroup(id or Utils.NextId("group"), name)
	end,

	AddTab = Tabs.AddTab,
	AddSection = Tabs.AddSection,
	AddControl = Tabs.AddControl,
	RemoveSection = Tabs.RemoveSection,
	RemoveControl = Tabs.RemoveControl,
	RemoveTab = Tabs.RemoveTab,
	RenameTab = Tabs.RenameTab,
	SetTabCount = Tabs.SetTabCount,
	MoveTab = Tabs.MoveTab,

	SelectTab = function(tabId, instant)
		Tabs.SelectTab(tabId, instant)
	end,
	GetActiveTab = function()
		return State.ActiveTabId
	end,

	SetControl = Widgets.SetControlById,
	GetControl = function(id)
		return State.ControlRefs[id]
	end,

	SetAccent = function(color)
		if type(color) == "string" then
			Utils.SetAccent(Utils.Hex(color))
		else
			Utils.SetAccent(color)
		end
	end,
	SetCornerRadius = Utils.SetCornerRadius,

	SetCompact = function(v)
		Settings.Compact = v and true or false
		Tabs.RefreshResponsive()
	end,

	SetScale = function(value)
		Settings.ScaleOverride = value
		Tabs.RefreshResponsive()
	end,

	SetCountsVisible = function(value)
		Settings.CountsVisible = value and true or false
		Tabs.RefreshCountsVisibility()
	end,

	AddRailItem = Tabs.AddRailItem,

	SetSidebarWidth = function(v)
		Settings.SidebarWidth = v
		Tabs.ApplySidebarWidth()
		Tabs.LayoutSidebar(false)
	end,

	SetTabFilter = Tabs.SetTabFilter,
	ResetSettings = ResetSettings,

	ToggleInterface = Window.ToggleInterface,
	SetInterfaceVisible = Window.SetVisible,
	HideInterface = function()
		Window.SetVisible(false)
	end,
	ShowInterface = function()
		Window.SetVisible(true)
	end,

	SelectRailItem = function(railId, instant)
		Tabs.SelectRailItem(railId, instant)
	end,
	SetRailBadge = Tabs.SetRailBadge,

	Destroy = function()
		if State.UI.ScreenGui then
			State.UI.ScreenGui:Destroy()
			State.UI.ScreenGui = nil
		end
	end,
}

return Main
end,
}
local function __folder(name, children)
	local f = { Name = name, _children = children }
	function f.WaitForChild(self, childName)
		return self._children[childName]
	end
	return f
end
local __modulesFolder = __folder("Modules", {})
local __libFolder = __folder("TabsBarGUI", { Modules = __modulesFolder })
local __instances = { Main = { Name = "Main", Parent = __libFolder } }
__libFolder._children.Main = __instances.Main
for _, name in ipairs({ "Theme", "State", "Utils", "Icons", "Widgets", "Pages", "Tabs", "Window" }) do
	local inst = { Name = name, Parent = __modulesFolder }
	__instances[name] = inst
	__modulesFolder._children[name] = inst
end
local function __require(inst)
	local name = inst.Name
	if __cache[name] then
		return __cache[name]
	end
	local result = __chunks[name](inst, __require)
	__cache[name] = result
	return result
end
return __require(__instances.Main)
