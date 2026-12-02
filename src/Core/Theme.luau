local Events = require("Utilities.Events")
local Helpers = require("Utilities.Helpers")

local Theme = {}

local PALETTES = {
	Dark = {
		Background = "#070708",
		BackgroundAlt = "#0B0B0D",
		Surface = "#101012",
		SurfaceAlt = "#151518",
		SurfaceHover = "#1D1D22",
		Border = "#1E1E23",
		BorderStrong = "#2A2A31",
		Text = "#F6F6F8",
		TextMuted = "#8A8A92",
		TextDim = "#5C5C64",
		Accent = "#A855F7",
		AccentSecond = "#EC4899",
		Positive = "#4ADE80",
		Warning = "#FBBF24",
		Danger = "#F87171",
		Inverse = "#FFFFFF",
		InverseText = "#08080A",
	},
	Midnight = {
		Background = "#090B12",
		BackgroundAlt = "#0D1019",
		Surface = "#12161F",
		SurfaceAlt = "#171C28",
		SurfaceHover = "#202736",
		Border = "#1F2633",
		BorderStrong = "#2C3648",
		Text = "#F2F5FF",
		TextMuted = "#8F9AB6",
		TextDim = "#5F6A86",
		Accent = "#6366F1",
		AccentSecond = "#22D3EE",
		Positive = "#4ADE80",
		Warning = "#FBBF24",
		Danger = "#F87171",
		Inverse = "#FFFFFF",
		InverseText = "#0A0D16",
	},
	Amethyst = {
		Background = "#0B0710",
		BackgroundAlt = "#0F0A16",
		Surface = "#171021",
		SurfaceAlt = "#1D1529",
		SurfaceHover = "#291F38",
		Border = "#251B32",
		BorderStrong = "#372844",
		Text = "#FBF5FF",
		TextMuted = "#A495B4",
		TextDim = "#6F617F",
		Accent = "#C084FC",
		AccentSecond = "#F472B6",
		Positive = "#4ADE80",
		Warning = "#FBBF24",
		Danger = "#F87171",
		Inverse = "#FFFFFF",
		InverseText = "#120A1A",
	},
	Light = {
		Background = "#FFFFFF",
		BackgroundAlt = "#F7F7FA",
		Surface = "#F4F4F8",
		SurfaceAlt = "#EFEFF4",
		SurfaceHover = "#E5E5EC",
		Border = "#E3E3EA",
		BorderStrong = "#D2D2DC",
		Text = "#101014",
		TextMuted = "#6C6C78",
		TextDim = "#9A9AA6",
		Accent = "#8B5CF6",
		AccentSecond = "#EC4899",
		Positive = "#16A34A",
		Warning = "#D97706",
		Danger = "#DC2626",
		Inverse = "#101014",
		InverseText = "#FFFFFF",
	},
}

local DEFAULTS = {
	Accent = "#A855F7",
	AccentSecond = "#EC4899",
	Positive = "#4ADE80",
	Warning = "#FBBF24",
	Question = "#60A5FA",
}

local FONTS = {
	Regular = Enum.Font.Gotham,
	Medium = Enum.Font.GothamMedium,
	Bold = Enum.Font.GothamBold,
	Monospace = Enum.Font.Code,
}

local ThemeInstance = {}
ThemeInstance.__index = ThemeInstance

function ThemeInstance:Get(key)
	local value = self.colors[key]
	if value == nil then
		return Color3.fromRGB(255, 255, 255)
	end
	return value
end

function ThemeInstance:Hex(key)
	return Helpers.ToHex(self:Get(key))
end

function ThemeInstance:BuildColours(raw)
	local colors = {}
	for key, value in pairs(raw) do
		if type(value) == "string" and string.sub(value, 1, 1) == "#" then
			colors[key] = Helpers.Hex(value)
		elseif typeof(value) == "Color3" then
			colors[key] = value
		end
	end
	for key, value in pairs(DEFAULTS) do
		if colors[key] == nil then
			colors[key] = Helpers.Hex(value)
		end
	end
	return colors
end

function ThemeInstance:DeriveAccent(base)
	local accent = base or self.baseAccent or self:Get("Accent")
	local hue, saturation, value = accent:ToHSV()
	local soft = Color3.fromHSV(hue, math.clamp(saturation * 0.72, 0, 1), math.clamp(value * 1.12, 0, 1))
	local second = self.baseAccentSecond
	if second == nil then
		second = Color3.fromHSV((hue + 0.93) % 1, math.clamp(saturation * 0.95, 0, 1), value)
	end
	return accent, soft, second
end

function ThemeInstance:ApplyAccent(accent, second)
	self.baseAccent = accent
	self.baseAccentSecond = second
	local main, soft, derivedSecond = self:DeriveAccent(accent)
	self.colors.Accent = main
	self.colors.AccentSoft = soft
	self.colors.AccentSecond = second or derivedSecond
	self.gradient = ColorSequence.new({
		ColorSequenceKeypoint.new(0, self.colors.Accent),
		ColorSequenceKeypoint.new(0.55, self.colors.AccentSoft),
		ColorSequenceKeypoint.new(1, self.colors.AccentSecond),
	})
	self.verticalGradient = ColorSequence.new({
		ColorSequenceKeypoint.new(0, self.colors.AccentSecond),
		ColorSequenceKeypoint.new(1, self.colors.Accent),
	})
end

function ThemeInstance:Set(name)
	local palette = PALETTES[name] or PALETTES[self.name] or PALETTES.Dark
	if type(name) == "string" and PALETTES[name] then
		self.name = name
	end
	self.colors = self:BuildColours(palette)
	self.accentOverride = nil
	self.accentSecondOverride = nil
	self.baseAccent = self.colors.Accent
	self.baseAccentSecond = self.colors.AccentSecond
	self:ApplyAccent(self.colors.Accent, self.colors.AccentSecond)
	self:Refresh()
end

function ThemeInstance:SetAccent(accent, second)
	self.accentOverride = accent
	self.accentSecondOverride = second
	self:ApplyAccent(accent, second)
	self:Refresh()
end

function ThemeInstance:Refresh()
	local colors = self.colors
	for _, binder in ipairs(self.bindings) do
		local ok, err = pcall(binder.callback, colors)
		if not ok then
			warn("[Arena Gui] theme binding error: " .. tostring(err))
		end
	end
	self.Changed:Fire(colors)
end

function ThemeInstance:Bind(callback)
	table.insert(self.bindings, {
		callback = callback,
	})
	pcall(callback, self.colors)
	local binding = self.bindings[#self.bindings]
	return {
		Disconnect = function()
			for index, entry in ipairs(self.bindings) do
				if entry == binding then
					table.remove(self.bindings, index)
					break
				end
			end
		end,
	}
end

function ThemeInstance:GetSequence()
	return self.gradient
end

function ThemeInstance:GetVerticalSequence()
	return self.verticalGradient
end

function ThemeInstance:Font(key)
	return FONTS[key] or FONTS.Regular
end

function ThemeInstance:Register(name, palette)
	if type(name) ~= "string" or type(palette) ~= "table" then
		return false
	end
	PALETTES[name] = palette
	return true
end

function ThemeInstance:GetNames()
	local names = {}
	for name in pairs(PALETTES) do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

function ThemeInstance:IsLight()
	return self.name == "Light"
end

function ThemeInstance:Destroy()
	self.bindings = {}
	self.Changed:DisconnectAll()
end

function Theme.new(name)
	local self = setmetatable({
		name = PALETTES[name] and name or "Dark",
		colors = {},
		bindings = {},
		accentOverride = nil,
		accentSecondOverride = nil,
		Changed = Events.new(),
	}, ThemeInstance)
	self:Set(self.name)
	return self
end

Theme.Palettes = PALETTES
Theme.Fonts = FONTS
Theme.New = Theme.new

return Theme
