local Mock = {}

local function class(name, base)
	return {
		__index = base,
		__name = name,
	}
end

local Color3Class = {}
local color3mt

local function newColor(r, g, b)
	return setmetatable({ R = r or 0, G = g or 0, B = b or 0 }, color3mt)
end

color3mt = {
	__index = {
		Lerp = function(self, other, alpha)
			return newColor(
				self.R + (other.R - self.R) * alpha,
				self.G + (other.G - self.G) * alpha,
				self.B + (other.B - self.B) * alpha
			)
		end,
		ToHSV = function(self)
			local max = math.max(self.R, self.G, self.B)
			local min = math.min(self.R, self.G, self.B)
			local delta = max - min
			local h = 0
			if delta > 0 then
				if max == self.R then
					h = ((self.G - self.B) / delta) % 6
				elseif max == self.G then
					h = (self.B - self.R) / delta + 2
				else
					h = (self.R - self.G) / delta + 4
				end
				h = h / 6
			end
			local s = max == 0 and 0 or delta / max
			return h, s, max
		end,
	},
	__tostring = function()
		return "Color3"
	end,
}

Color3Class.new = function(r, g, b)
	return newColor(r, g, b)
end
Color3Class.fromRGB = function(r, g, b)
	return newColor((r or 0) / 255, (g or 0) / 255, (b or 0) / 255)
end
Color3Class.fromHSV = function(h, s, v)
	h = (h or 0) % 1
	local i = math.floor(h * 6)
	local f = h * 6 - i
	local p = v * (1 - s)
	local q = v * (1 - f * s)
	local t = v * (1 - (1 - f) * s)
	i = i % 6
	if i == 0 then
		return newColor(v, t, p)
	elseif i == 1 then
		return newColor(q, v, p)
	elseif i == 2 then
		return newColor(p, v, t)
	elseif i == 3 then
		return newColor(p, q, v)
	elseif i == 4 then
		return newColor(t, p, v)
	end
	return newColor(v, p, q)
end

local Vector2Class = {}
local vector2mt = {
	__index = {
		Magnitude = function(self)
			return math.sqrt(self.X * self.X + self.Y * self.Y)
		end,
	},
	__add = function(a, b)
		return Vector2Class.new(a.X + b.X, a.Y + b.Y)
	end,
	__sub = function(a, b)
		return Vector2Class.new(a.X - b.X, a.Y - b.Y)
	end,
	__tostring = function()
		return "Vector2"
	end,
}
Vector2Class.new = function(x, y)
	return setmetatable({ X = x or 0, Y = y or 0 }, vector2mt)
end

local UDimClass = {}
UDimClass.new = function(scale, offset)
	return { Scale = scale or 0, Offset = offset or 0 }
end

local UDim2Class = {}
UDim2Class.new = function(xs, xo, ys, yo)
	return { X = { Scale = xs or 0, Offset = xo or 0 }, Y = { Scale = ys or 0, Offset = yo or 0 } }
end
UDim2Class.fromOffset = function(x, y)
	return UDim2Class.new(0, x or 0, 0, y or 0)
end
UDim2Class.fromScale = function(x, y)
	return UDim2Class.new(x or 0, 0, y or 0, 0)
end

local function newKeypoint(time, value)
	return { Time = time, Value = value }
end
local ColorSequenceClass = {
	new = function(keypoints)
		return { Keypoints = keypoints }
	end,
}
local NumberSequenceClass = {
	new = function(keypoints)
		return { Keypoints = keypoints }
	end,
}

local EnumItemMeta = {
	__tostring = function(self)
		return self.Name
	end,
}

local function enumItem(enumName, itemName, enumTable)
	return setmetatable({ Name = itemName, EnumType = enumTable or enumName, Value = 1 }, EnumItemMeta)
end

local EnumCache = {}
local Enum = setmetatable({}, {
	__index = function(self, enumName)
		local existing = EnumCache[enumName]
		if existing then
			return existing
		end
		local enum = setmetatable({}, {
			__index = function(enumSelf, itemName)
				local item = enumItem(enumName, itemName, enumSelf)
				rawset(enumSelf, itemName, item)
				return item
			end,
		})
		EnumCache[enumName] = enum
		return enum
	end,
})

local function newEvent()
	local handlers = {}
	local event = {}
	function event:Connect(callback)
		table.insert(handlers, callback)
		return {
			Connected = true,
			Disconnect = function()
				for index, entry in ipairs(handlers) do
					if entry == callback then
						table.remove(handlers, index)
						break
					end
				end
			end,
		}
	end
	function event:Once(callback)
		return self:Connect(callback)
	end
	function event:Wait()
		return nil
	end
	function event:Fire(...)
		for _, callback in ipairs(handlers) do
			local ok, err = pcall(callback, ...)
			if not ok then
				error(err, 0)
			end
		end
	end
	function event:DisconnectAll()
		handlers = {}
	end
	return event
end

Mock.events = {}

local VALID_PROPERTIES = {}
for name in string.gmatch([[
	Name Parent Archivable ClassName ViewportSize DisplayName UserId PlayerGui Active AnchorPoint AutoButtonColor AutomaticCanvasSize AutomaticSize
	BackgroundColor3 BackgroundTransparency BorderColor3 BorderMode BorderSizePixel CanvasPosition CanvasSize
	ClipsDescendants ClearTextOnFocus CornerRadius DisplayOrder Enabled FillDirection Font GroupColor3
	GroupTransparency HorizontalAlignment IgnoreGuiInset Image ImageColor3 ImageRectOffset ImageRectSize
	ImageTransparency Interactable LayoutOrder LineHeight MaxTextSize MinTextSize Modal MultiLine PaddingBottom
	PaddingLeft PaddingRight PaddingTop PlaceholderColor3 PlaceholderText Position ResetOnSpawn RichText
	Rotation Scale ScaleType ScrollBarImageColor3 ScrollBarImageTransparency ScrollBarThickness ScrollingDirection
	ScrollingEnabled Selectable Size SortOrder Text TextColor3 TextDirection TextEditable TextScaled TextSize
	TextStrokeColor3 TextStrokeTransparency TextTransparency TextTruncate TextWrapped TextXAlignment
	TextYAlignment Thickness Transparency VerticalAlignment Visible ZIndex ZIndexBehavior ApplyStrokeMode Color
	Offset CellPadding CellSize AspectRatio AspectType DominantAxis LineJoinMode
	Padding Value
]], "%S+") do
	VALID_PROPERTIES[name] = true
end

local function newInstance(className, parent)
	local instance = {
		ClassName = className,
		_props = {
			Name = className,
			Visible = true,
			Active = true,
			BackgroundTransparency = 0,
			TextTransparency = 0,
			ImageTransparency = 0,
			GroupTransparency = 0,
			Text = "",
			Transparency = 0,
			Size = UDim2Class.fromOffset(100, 20),
			Position = UDim2Class.fromOffset(0, 0),
			AbsoluteSize = Vector2Class.new(100, 20),
			AbsolutePosition = Vector2Class.new(0, 0),
			Children = {},
			Attributes = {},
		},
		_events = {},
		_children = {},
	}
	instance._props.Parent = parent

	local methods = {}

	function methods:IsA(name)
		local class = self.ClassName
		if class == name then
			return true
		end
		local bases = {
			Instance = true,
			Frame = { "GuiObject", "GuiBase2d", "Instance" },
			TextButton = { "GuiButton", "GuiObject", "Instance" },
			ImageButton = { "GuiButton", "GuiObject", "Instance" },
			TextLabel = { "GuiObject", "Instance" },
			TextBox = { "GuiObject", "Instance", "GuiObject" },
			ImageLabel = { "GuiObject", "Instance" },
			ScrollingFrame = { "GuiObject", "Instance" },
			ScreenGui = { "LayerCollector", "Instance" },
			UIStroke = { "UIComponent", "Instance" },
			UICorner = { "UIComponent", "Instance" },
			UIGradient = { "UIComponent", "Instance" },
			UIPadding = { "UIComponent", "Instance" },
			UIListLayout = { "UILayout", "Instance" },
			UIScale = { "UIComponent", "Instance" },
		}
		local list = bases[class]
		if list then
			for _, base in ipairs(list) do
				if base == name then
					return true
				end
			end
		end
		return false
	end

	function methods:GetChildren()
		local out = {}
		for _, child in ipairs(self._children) do
			table.insert(out, child)
		end
		return out
	end

	function methods:GetDescendants()
		local out = {}
		local function walk(node)
			for _, child in ipairs(node._children) do
				table.insert(out, child)
				walk(child)
			end
		end
		walk(self)
		return out
	end

	function methods:FindFirstChild(name, recursive)
		for _, child in ipairs(self._children) do
			if child._props.Name == name then
				return child
			end
		end
		if recursive then
			for _, child in ipairs(self._children) do
				local found = child:FindFirstChild(name, true)
				if found then
					return found
				end
			end
		end
		return nil
	end

	function methods:FindFirstChildOfClass(className)
		for _, child in ipairs(self._children) do
			if child.ClassName == className then
				return child
			end
		end
		return nil
	end

	function methods:WaitForChild(name)
		return self:FindFirstChild(name) or newInstance("Folder", self)
	end

	function methods:SetAttribute(key, value)
		self._props.Attributes[key] = value
	end

	function methods:GetAttribute(key)
		return self._props.Attributes[key]
	end

	function methods:Destroy()
		self._destroyed = true
		self._props.Parent = nil
		local parent = self._mockParent
		if parent then
			for index, child in ipairs(parent._children) do
				if child == self then
					table.remove(parent._children, index)
					break
				end
			end
		end
		for _, child in ipairs(self._children) do
			child:Destroy()
		end
		self._children = {}
	end

	function methods:GetPropertyChangedSignal(property)
		local key = "Changed:" .. property
		self._events[key] = self._events[key] or newEvent()
		return self._events[key]
	end

	function methods:CaptureFocus()
		local focused = self._events.Focused
		if focused then
			focused:Fire()
		end
	end

	function methods:TweenSize()
		return nil
	end

	local function access(key)
		if methods[key] then
			return methods[key]
		end
		local value = instance._props[key]
		if value ~= nil then
			return value
		end
		local event = instance._events[key]
		if not event then
			event = newEvent()
			instance._events[key] = event
		end
		return event
	end

	setmetatable(instance, {
		__index = function(_, key)
			return access(key)
		end,
		__newindex = function(_, key, value)
			if key == "Parent" then
				local previous = instance._props.Parent
				if previous then
					for index, child in ipairs(previous._children) do
						if child == instance then
							table.remove(previous._children, index)
							break
						end
					end
				end
				instance._props.Parent = value
				instance._mockParent = value
				if value then
					table.insert(value._children, instance)
				end
				return
			end
			if not VALID_PROPERTIES[key] and string.sub(key, 1, 1) ~= "_" then
				error(string.format("%s is not a valid member of %s \"%s\"", key, className, instance._props.Name), 2)
			end
			instance._props[key] = value
			local event = instance._events["Changed:" .. key]
			if event then
				event:Fire(value)
			end
		end,
	})

	if parent then
		table.insert(parent._children, instance)
	end
	Mock.events[#Mock.events + 1] = instance
	return instance
end

local InstanceClass = {}
InstanceClass.new = function(className, parent)
	return newInstance(className, parent)
end

local tweenHandles = {}

local TweenServiceClass = {}
TweenServiceClass.Create = function(_, instance, info, properties)
	local handle = {
		Playing = false,
	}
	function handle:Play()
		self.Playing = true
		for key, value in pairs(properties) do
			instance[key] = value
		end
	end
	function handle:Pause()
		self.Playing = false
	end
	function handle:Cancel()
		self.Playing = false
	end
	handle:Play()
	table.insert(tweenHandles, handle)
	return handle
end

local PlayersClass = {}
local function makePlayer()
	local player = newInstance("Player")
	player._props.Name = "ArenaTester"
	player._props.DisplayName = "Arena Tester"
	player._props.UserId = 1
	local playerGui = newInstance("PlayerGui")
	playerGui._props.Name = "PlayerGui"
	playerGui.Parent = player
	player._props.PlayerGui = playerGui
	return player, playerGui
end

local playerInstance, playerGuiInstance = makePlayer()

local function getUserThumbnail()
	return "rbxassetid://0"
end

local camera = newInstance("Camera")
camera._props.ViewportSize = Vector2Class.new(1280, 720)

local UserInputServiceClass = {
	InputBegan = newEvent(),
	InputChanged = newEvent(),
	InputEnded = newEvent(),
}

local TextServiceClass = {}
TextServiceClass.GetTextSize = function(_, text, size)
	return Vector2Class.new(#tostring(text) * size * 0.55, size)
end

local services = {
	Players = setmetatable({
		LocalPlayer = playerInstance,
		GetUserThumbnailAsync = getUserThumbnail,
	}, {
		__index = function(self, key)
			if key == "LocalPlayer" then
				return playerInstance
			end
			local event = newEvent()
			rawset(self, key, event)
			return event
		end,
	}),
	TweenService = TweenServiceClass,
	UserInputService = setmetatable(UserInputServiceClass, {
		__index = function(self, key)
			local event = newEvent()
			rawset(self, key, event)
			return event
		end,
	}),
	Workspace = setmetatable({
		CurrentCamera = camera,
	}, {
		__index = function(self, key)
			local event = newEvent()
			rawset(self, key, event)
			return event
		end,
	}),
	TextService = TextServiceClass,
	RunService = setmetatable({
		Heartbeat = newEvent(),
		RenderStepped = newEvent(),
	}, {
		__index = function(self, key)
			local event = newEvent()
			rawset(self, key, event)
			return event
		end,
	}),
}

local gameMock = {
	HttpGet = function()
		return ""
	end,
	GetService = function(_, name)
		return services[name] or setmetatable({}, {
			__index = function(self, key)
				local event = newEvent()
				rawset(self, key, event)
				return event
			end,
		})
	end,
}

local realTask = {
	delay = function(duration, callback)
		return callback
	end,
	spawn = function(callback, ...)
		local ok, err = pcall(callback, ...)
		if not ok then
			error(err, 0)
		end
	end,
	wait = function()
		return 0
	end,
	defer = function(callback)
		local ok, err = pcall(callback)
		if not ok then
			error(err, 0)
		end
	end,
	cancel = function() end,
}

local function typeofMock(value)
	if type(value) == "table" then
		if value.ClassName then
			return "Instance"
		end
		if value.R ~= nil and value.G ~= nil and value.B ~= nil then
			return "Color3"
		end
		if value.X ~= nil and value.Y ~= nil and value.Scale == nil then
			return "Vector2"
		end
		if value.EnumType then
			return "EnumItem"
		end
		if value.Keypoints then
			return "Sequence"
		end
		return "table"
	end
	return type(value)
end

function Mock.install()
	math.clamp = function(value, minimum, maximum)
		return math.max(minimum, math.min(maximum, value))
	end
	_G.game = gameMock
	_G.Instance = InstanceClass
	_G.Enum = Enum
	_G.UDim = UDimClass
	_G.UDim2 = UDim2Class
	_G.Vector2 = Vector2Class
	_G.Color3 = Color3Class
	_G.ColorSequence = ColorSequenceClass
	_G.ColorSequenceKeypoint = { new = newKeypoint }
	_G.NumberSequence = NumberSequenceClass
	_G.NumberSequenceKeypoint = { new = newKeypoint }
	_G.TweenInfo = { new = function() return {} end }
	_G.task = realTask
	_G.warn = function(...)
		local parts = {}
		for _, value in ipairs({ ... }) do
			table.insert(parts, tostring(value))
		end
		io.stderr:write("[warn] " .. table.concat(parts, " ") .. "\n")
	end
	_G.typeof = typeofMock
	_G.wait = function() end
	_G.spawn = realTask.spawn
	_G.delay = realTask.delay
	_G.tick = os.clock
	_G.PlayerGui = playerGuiInstance
	_G.Player = playerInstance
	_G.Camera = camera
end

function Mock.getService(name)
	return services[name]
end

function Mock.findByName(name)
	for _, instance in ipairs(Mock.events) do
		if instance._props.Name == name and instance._destroyed ~= true then
			return instance
		end
	end
	return nil
end

function Mock.findAllByName(name)
	local found = {}
	for _, instance in ipairs(Mock.events) do
		if instance._props.Name == name and instance._destroyed ~= true then
			table.insert(found, instance)
		end
	end
	return found
end

function Mock.findAllOfClass(className, root)
	local found = {}
	local source = root and root:GetDescendants() or Mock.events
	for _, instance in ipairs(source) do
		if instance.ClassName == className and instance._destroyed ~= true then
			table.insert(found, instance)
		end
	end
	return found
end

return Mock
