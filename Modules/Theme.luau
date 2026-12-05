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
