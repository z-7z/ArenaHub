local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Helpers = require("Utilities.Helpers")
local Icons = require("Utilities.Icons")
local Cleanup = require("Utilities.Cleanup")
local Events = require("Utilities.Events")
local Dragging = require("Utilities.Dragging")
local Animations = require("Services.Animations")
local TabsModule = require("Core.Tabs")

local Window = {}
Window.__index = Window

local THEME_LABELS = {
	Dark = "Dark Mode",
	Midnight = "Midnight Mode",
	Amethyst = "Amethyst Mode",
	Light = "Light Mode",
}

local function initialsOf(name)
	local parts = {}
	for part in string.gmatch(name or "Arena", "%S+") do
		table.insert(parts, part)
	end
	local first = parts[1] or "A"
	local second = parts[2] or ""
	return string.upper(string.sub(first, 1, 1) .. string.sub(second, 1, 1))
end

function Window.new(arena, config)
	config = type(config) == "table" and config or {}
	local self = setmetatable({}, Window)
	self.Arena = arena
	self.Theme = arena.Theme
	self.State = arena.State
	self.Tooltips = arena.Tooltips
	self.Notifications = arena.Notifications
	self.Config = config
	self.Tabs = {}
	self.TabCounter = 0
	self.Minimized = false
	self.Opened = true
	self.Cleanup = Cleanup.new()
	self.TabChanged = Events.new()
	self.Closed = Events.new()
	self.MinimizedSignal = Events.new()

	self.Name = Helpers.ToString(config.Name, "Arena Hub")
	self.Subtitle = Helpers.ToString(config.Subtitle, "Premium Interface")
	self.Welcome = Helpers.ToString(config.Welcome, "Welcome back")
	self.PrivateAccess = config.PrivateAccess
	if self.PrivateAccess == nil then
		self.PrivateAccess = "Private Access"
	end
	self.AssistantName = config.Assistant
	if self.AssistantName == nil then
		self.AssistantName = "AI Assistant"
	end

	local viewport = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	self.Compact = viewport.X < 900
	self.GuiInset = 0
	if self.Compact then
		local ok, inset = pcall(function()
			return game:GetService("GuiService"):GetGuiInset()
		end)
		if ok and inset and inset.Y then
			self.GuiInset = inset.Y
		end
	end
	local baseWidth, baseHeight
	if self.Compact then
		baseWidth = math.clamp(viewport.X - 16, 320, 900)
		baseHeight = math.clamp(viewport.Y - self.GuiInset - 16, 420, 920)
	else
		baseWidth = Helpers.Number(config.Width, 940, 680, 1800)
		baseHeight = Helpers.Number(config.Height, 630, 460, 1200)
	end
	self.BaseSize = Vector2.new(baseWidth, baseHeight)
	self.MinSize = Vector2.new(620, 440)
	self.TitlebarHeight = self.Compact and 52 or 56
	self.HeaderHeight = self.Compact and 64 or 76
	self.RailWidth = self.Compact and 50 or 58
	self.RailItemSize = self.Compact and 32 or 36
	self.RailInset = self.Compact and 9 or 11
	self.RailSpacing = self.Compact and 6 or 8
	self.Draggable = Helpers.Boolean(config.Draggable, true)
	self.Minimizable = Helpers.Boolean(config.Minimizable, true)
	self.Closable = Helpers.Boolean(config.Closable, true)
	self.ShowSearch = Helpers.Boolean(config.ShowSearch, true)
	self.ShowNotifications = Helpers.Boolean(config.ShowNotifications, true)
	self.ShowProfile = Helpers.Boolean(config.ShowProfile, true)
	self.ToggleKeybind = config.ToggleKeybind

	local playerGui = Helpers.GetPlayerGui()
	self.Gui = Helpers.Create("ScreenGui", {
		Name = "ArenaGui",
		IgnoreGuiInset = not self.Compact,
		ResetOnSpawn = false,
		DisplayOrder = Helpers.Number(config.DisplayOrder, 50, 1, 9999),
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = playerGui,
	})
	self.Cleanup:Add(self.Gui)

	self:BuildRoot()
	self:BuildTitlebar()
	self:BuildBody()
	self:BuildPopups()
	self:BindTheme()
	self:UpdateResponsive()

	local camera = Workspace.CurrentCamera
	self.Cleanup:Add(camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		self:UpdateResponsive()
	end))

	self.Root.Size = UDim2.fromOffset(self.BaseSize.X * 0.92, self.BaseSize.Y * 0.92)
	Animations.Tween(self.Root, {
		Size = UDim2.fromOffset(self.BaseSize.X, self.BaseSize.Y),
	}, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

	task.defer(function()
		if self.Destroyed or not self.Root then
			return
		end
		if self.Opened and not self.Minimized and self.Root.Size.Y.Offset < self.BaseSize.Y * 0.5 then
			self.Root.Size = UDim2.fromOffset(self.BaseSize.X, self.BaseSize.Y)
		end
		if self.Body then
			self.Body.Visible = true
		end
		if self.Content then
			self.Content.Visible = true
		end
		if self.Header then
			self.Header.Visible = true
		end
		if self.PageHost then
			self.PageHost.Visible = true
		end
	end)

	return self
end

function Window:BuildRoot()
	local theme = self.Theme
	self.Stage = Helpers.Create("Frame", {
		Name = "Stage",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = self.Gui,
	})
	self.Scale = Helpers.Scale(self.Stage)
	self.Root = Helpers.Create("Frame", {
		Name = "Window",
		Active = true,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = theme:Get("Background"),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(self.BaseSize.X, self.BaseSize.Y),
		ClipsDescendants = true,
		Parent = self.Stage,
	})
	Helpers.Corner(self.Root, 20)
	if self.Compact then
		local launcher = Helpers.Create("TextButton", {
			Name = "Launcher",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -18, 1, -18),
			Size = UDim2.fromOffset(52, 52),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			AutoButtonColor = false,
			Text = "",
			Visible = false,
			ZIndex = 90,
			Parent = self.Gui,
		})
		Helpers.Circle(launcher)
		Helpers.Stroke(launcher, theme:Get("BorderStrong"), 1, 0.25)
		local launcherGradient = Helpers.Gradient(launcher, theme:GetSequence(), 35)
		local launcherInner = Helpers.Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(38, 38),
			BackgroundColor3 = theme:Get("Background"),
			Parent = launcher,
		})
		Helpers.Circle(launcherInner)
		local launcherIcon = Icons.Create("sparkle", 18, theme:Get("Text"), 1.6)
		launcherIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		launcherIcon.Position = UDim2.fromScale(0.5, 0.5)
		launcherIcon.Parent = launcherInner
		self.Cleanup:Add(launcher)
		self.Cleanup:Add(theme:Bind(function(colors)
			launcherGradient.Color = self.Theme:GetSequence()
			launcherInner.BackgroundColor3 = colors.Background
			Icons.SetColor(launcherIcon, colors.Text)
		end))
		launcher.MouseButton1Click:Connect(function()
			self:Open()
		end)
		self.Launcher = launcher
	end
	self.Stroke = Helpers.Stroke(self.Root, theme:Get("BorderStrong"), 1, 0.35)
	self.BackgroundGradient = Helpers.Gradient(
		self.Root,
		Helpers.Sequence(Helpers.Lighten(theme:Get("Background"), 0.035), theme:Get("Background")),
		90
	)
end

function Window:CreateIconButton(parent, iconName, tooltip, callback, size)
	local theme = self.Theme
	local button = Helpers.Create("TextButton", {
		Name = iconName,
		BackgroundColor3 = theme:Get("SurfaceAlt"),
		AutoButtonColor = false,
		Text = "",
		Size = UDim2.fromOffset(size or 30, size or 30),
		Parent = parent,
	})
	Helpers.Circle(button)
	local stroke = Helpers.Stroke(button, theme:Get("Border"), 1, 0.2)
	local icon = Icons.Create(iconName, 14, theme:Get("TextMuted"), 1.4)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Parent = button

	self.Cleanup:Add(theme:Bind(function(colors)
		button.BackgroundColor3 = colors.SurfaceAlt
		stroke.Color = colors.Border
		Icons.SetColor(icon, colors.TextMuted)
	end))

	button.MouseEnter:Connect(function()
		Animations.Tween(button, {
			BackgroundColor3 = theme:Get("SurfaceHover"),
		}, 0.16)
		Icons.SetColor(icon, theme:Get("Text"))
	end)
	button.MouseLeave:Connect(function()
		Animations.Tween(button, {
			BackgroundColor3 = theme:Get("SurfaceAlt"),
		}, 0.16)
		Icons.SetColor(icon, theme:Get("TextMuted"))
	end)
	if callback then
		button.MouseButton1Click:Connect(function()
			Helpers.SafeCall(callback)
		end)
	end
	if tooltip and self.Tooltips then
		self.Cleanup:Add(self.Tooltips:Attach(button, tooltip))
	end
	return button, icon
end

function Window:BuildTitlebar()
	local theme = self.Theme
	local titlebar = Helpers.Create("Frame", {
		Name = "Titlebar",
		Active = true,
		BackgroundColor3 = theme:Get("BackgroundAlt"),
		Size = UDim2.new(1, 0, 0, self.TitlebarHeight),
		Parent = self.Root,
	})
	self.Titlebar = titlebar

	self.Cleanup:Add(theme:Bind(function(colors)
		titlebar.BackgroundColor3 = colors.BackgroundAlt
	end))

	local bottomLine = Helpers.Create("Frame", {
		Name = "Divider",
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = theme:Get("Border"),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 1),
		Parent = titlebar,
	})
	self.Cleanup:Add(theme:Bind(function(colors)
		bottomLine.BackgroundColor3 = colors.Border
	end))

	local brand = Helpers.Create("Frame", {
		Name = "Brand",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(self.Compact and 46 or 58, self.TitlebarHeight),
		Parent = titlebar,
	})
	local brandLine = Helpers.Create("Frame", {
		Name = "Divider",
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = theme:Get("Border"),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 1, 1, 0),
		Parent = brand,
	})
	self.Cleanup:Add(theme:Bind(function(colors)
		brandLine.BackgroundColor3 = colors.Border
	end))

	local logo = Helpers.Create("Frame", {
		Name = "Logo",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(self.Compact and 24 or 26, self.Compact and 24 or 26),
		Parent = brand,
	})
	Helpers.Circle(logo)
	local logoGradient = Helpers.Gradient(logo, theme:GetSequence(), 35)
	local logoInner = Helpers.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = theme:Get("Background"),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(19, 19),
		Parent = logo,
	})
	Helpers.Circle(logoInner)
	local logoCore = Helpers.Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(10, 10),
		Parent = logo,
	})
	Helpers.Circle(logoCore)
	local logoCoreGradient = Helpers.Gradient(logoCore, theme:GetVerticalSequence(), 120)
	self.Cleanup:Add(theme:Bind(function(colors)
		logoGradient.Color = self.Theme:GetSequence()
		logoInner.BackgroundColor3 = colors.Background
		logoCoreGradient.Color = self.Theme:GetVerticalSequence()
	end))

	self.TitleLabel = Helpers.Label({
		Font = theme:Font("Medium"),
		Text = self.Name,
		TextSize = 11,
		TextColor3 = theme:Get("TextMuted"),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(66, 14),
		Size = UDim2.fromOffset(122, 14),
		Parent = titlebar,
	})
	self.SubtitleLabel = Helpers.Label({
		Font = theme:Font("Regular"),
		Text = self.Subtitle,
		TextSize = 9,
		TextColor3 = theme:Get("TextDim"),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(66, 29),
		Size = UDim2.fromOffset(122, 12),
		Parent = titlebar,
	})

	local compactBar = self.Compact or self.BaseSize.X < 880
	if compactBar then
		self.TitleLabel.Visible = false
		self.SubtitleLabel.Visible = false
	end
	local searchX = compactBar and (self.Compact and 54 or 72) or 196
	local searchWidth
	if self.Compact then
		searchWidth = math.max(88, self.BaseSize.X - 54 - 250)
	elseif compactBar then
		searchWidth = 168
	else
		searchWidth = 206
	end
	if not self.ShowSearch then
		searchWidth = 0
	end
	local searchHeight = self.Compact and 28 or 30
	local showAssistant = self.AssistantName ~= false
		and self.AssistantName ~= ""
		and not self.Compact
		and self.BaseSize.X >= 800

	if self.ShowSearch then
		local searchFrame = Helpers.Create("Frame", {
			Name = "Search",
			BackgroundColor3 = theme:Get("SurfaceAlt"),
			Position = UDim2.fromOffset(searchX, math.floor((self.TitlebarHeight - searchHeight) / 2)),
			Size = UDim2.fromOffset(searchWidth, searchHeight),
			Parent = titlebar,
		})
		Helpers.Corner(searchFrame, 15)
		local searchStroke = Helpers.Stroke(searchFrame, theme:Get("Border"), 1, 0.25)
		local searchIcon = Icons.Create("search", 13, theme:Get("TextDim"), 1.4)
		searchIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		searchIcon.Position = UDim2.new(0, 15, 0.5, 0)
		searchIcon.Parent = searchFrame

		self.SearchBox = Helpers.Create("TextBox", {
			Name = "SearchBox",
			BackgroundTransparency = 1,
			ClearTextOnFocus = false,
			Font = theme:Font("Regular"),
			PlaceholderColor3 = theme:Get("TextDim"),
			PlaceholderText = self.Compact and "Search" or "Type to search...",
			Text = "",
			TextColor3 = theme:Get("Text"),
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(27, 0),
			Size = UDim2.new(1, -37, 1, 0),
			Parent = searchFrame,
		})
		self.SearchFrame = searchFrame

		local function applyQuery()
			self.Arena.Search:SetQuery(self.SearchBox.Text)
		end
		self.Cleanup:Add(self.SearchBox:GetPropertyChangedSignal("Text"):Connect(applyQuery))
		self.Cleanup:Add(self.SearchBox.Focused:Connect(function()
			searchStroke.Color = theme:Get("Accent")
			searchStroke.Transparency = 0
			Icons.SetColor(searchIcon, theme:Get("AccentSoft"))
		end))
		self.Cleanup:Add(self.SearchBox.FocusLost:Connect(function()
			searchStroke.Color = theme:Get("Border")
			searchStroke.Transparency = 0.25
			Icons.SetColor(searchIcon, theme:Get("TextDim"))
		end))
		self.Cleanup:Add(theme:Bind(function(colors)
			searchFrame.BackgroundColor3 = colors.SurfaceAlt
			searchStroke.Color = colors.Border
			searchStroke.Transparency = 0.25
			self.SearchBox.TextColor3 = colors.Text
			self.SearchBox.PlaceholderColor3 = colors.TextDim
			Icons.SetColor(searchIcon, colors.TextDim)
		end))
	end

	local right = Helpers.Create("Frame", {
		Name = "Controls",
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, self.Compact and -10 or -14, 0.5, 0),
		Size = UDim2.fromOffset(10, 32),
		AutomaticSize = Enum.AutomaticSize.X,
		Parent = titlebar,
	})
	Helpers.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, self.Compact and 6 or 8),
		Parent = right,
	})
	if showAssistant then
		local assistant = Helpers.Create("TextButton", {
			Name = "Assistant",
			BackgroundColor3 = theme:Get("SurfaceAlt"),
			AutoButtonColor = false,
			Text = "",
			Size = UDim2.fromOffset(118, 30),
			LayoutOrder = 1,
			Parent = titlebar,
		})
		assistant.AnchorPoint = Vector2.new(0, 0.5)
		assistant.Position = UDim2.new(0, searchX + searchWidth + 10, 0.5, 0)
		Helpers.Corner(assistant, 15)
		local assistantStroke = Helpers.Stroke(assistant, theme:Get("Border"), 1, 0.25)
		local assistantIcon = Icons.Create("sparkle", 13, theme:Get("AccentSoft"), 1.4)
		assistantIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		assistantIcon.Position = UDim2.new(0, 15, 0.5, 0)
		assistantIcon.Parent = assistant
		local assistantLabel = Helpers.Label({
			Font = theme:Font("Medium"),
			Text = self.AssistantName,
			TextSize = 11,
			TextColor3 = theme:Get("TextMuted"),
			Position = UDim2.fromOffset(25, 0),
			Size = UDim2.new(1, -34, 1, 0),
			Parent = assistant,
		})
		self.Cleanup:Add(theme:Bind(function(colors)
			assistant.BackgroundColor3 = colors.SurfaceAlt
			assistantStroke.Color = colors.Border
			assistantLabel.TextColor3 = colors.TextMuted
			Icons.SetColor(assistantIcon, colors.AccentSoft)
		end))
		assistant.MouseEnter:Connect(function()
			Animations.Tween(assistant, {
				BackgroundColor3 = theme:Get("SurfaceHover"),
			}, 0.16)
		end)
		assistant.MouseLeave:Connect(function()
			Animations.Tween(assistant, {
				BackgroundColor3 = theme:Get("SurfaceAlt"),
			}, 0.16)
		end)
		assistant.MouseButton1Click:Connect(function()
			if type(self.Config.OnAssistant) == "function" then
				Helpers.SafeCall(self.Config.OnAssistant, self)
			else
				self:FocusSearch()
			end
		end)
		if self.Tooltips then
			self.Cleanup:Add(self.Tooltips:Attach(assistant, self.AssistantName))
		end
	end

	local themeButton = Helpers.Create("TextButton", {
		Name = "Theme",
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Size = UDim2.fromOffset(self.Compact and 30 or 96, 30),
		LayoutOrder = 2,
		Parent = right,
	})
	local themeIcon = Icons.Create("palette", 14, theme:Get("Text"), 1.4)
	themeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	if self.Compact then
		themeIcon.Position = UDim2.fromScale(0.5, 0.5)
	else
		themeIcon.Position = UDim2.new(0, 10, 0.5, 0)
	end
	themeIcon.Parent = themeButton
	local themeLabel
	if not self.Compact then
		themeLabel = Helpers.Label({
			Font = theme:Font("Medium"),
			Text = THEME_LABELS[self.Theme.name] or "Dark Mode",
			TextSize = 11,
			TextColor3 = theme:Get("Text"),
			Position = UDim2.fromOffset(22, 0),
			Size = UDim2.new(1, -22, 1, 0),
			Parent = themeButton,
		})
	end
	self.ThemeButton = themeButton
	self.ThemeLabel = themeLabel
	self.Cleanup:Add(theme:Bind(function(colors)
		Icons.SetColor(themeIcon, colors.Text)
		if themeLabel then
			themeLabel.TextColor3 = colors.Text
			themeLabel.Text = THEME_LABELS[self.Theme.name] or self.Theme.name
		end
	end))
	themeButton.MouseButton1Click:Connect(function()
		self.Arena:CycleTheme()
	end)
	if self.Tooltips then
		self.Cleanup:Add(self.Tooltips:Attach(themeButton, "Cycle interface theme"))
	end

	local bell
	if self.ShowNotifications then
		bell = self:CreateIconButton(right, "bell", "Notifications", function()
			self:ToggleNotifications()
		end, 30)
		bell.LayoutOrder = 3
		self.BellButton = bell
		local dot = Helpers.Create("Frame", {
			Name = "Dot",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = theme:Get("AccentSecond"),
			Position = UDim2.new(1, -8, 0, 8),
			Size = UDim2.fromOffset(6, 6),
			Parent = bell,
		})
		Helpers.Circle(dot)
	end

	if self.ShowProfile then
		local profile = Helpers.Create("TextButton", {
			Name = "Profile",
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			Size = UDim2.fromOffset(32, 32),
			LayoutOrder = 4,
			Parent = right,
		})
		local ring = Helpers.Create("Frame", {
			Name = "Ring",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(32, 32),
			Parent = profile,
		})
		Helpers.Circle(ring)
		local ringGradient = Helpers.Gradient(ring, theme:GetSequence(), 220)
		local inner = Helpers.Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = theme:Get("Background"),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(28, 28),
			Parent = ring,
		})
		Helpers.Circle(inner)
		local avatarFrame = Helpers.Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = theme:Get("SurfaceHover"),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(24, 24),
			ClipsDescendants = true,
			Parent = ring,
		})
		Helpers.Circle(avatarFrame)

		local player = Players.LocalPlayer
		local displayName = "Arena"
		if player then
			displayName = player.DisplayName or player.Name
		end
		local avatarText = Helpers.Label({
			Font = theme:Font("Bold"),
			Text = initialsOf(displayName),
			TextSize = 9,
			TextColor3 = theme:Get("Text"),
			TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.fromScale(1, 1),
			Parent = avatarFrame,
		})
		local avatarImage = Helpers.Create("ImageLabel", {
			BackgroundTransparency = 1,
			ImageTransparency = 1,
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.fromScale(1, 1),
			Parent = avatarFrame,
		})

		if player then
			task.spawn(function()
				local ok, content = pcall(function()
					return Players:GetUserThumbnailAsync(
						player.UserId,
						Enum.ThumbnailType.HeadShot,
						Enum.ThumbnailSize.Size100x100
					)
				end)
				if ok and typeof(content) == "string" and content ~= "" and avatarImage.Parent then
					avatarImage.Image = content
					Animations.Tween(avatarImage, {
						ImageTransparency = 0,
					}, 0.2)
				end
			end)
		end

		local presence = Helpers.Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = theme:Get("Positive"),
			Position = UDim2.fromScale(0.86, 0.86),
			Size = UDim2.fromOffset(7, 7),
			Parent = ring,
		})
		Helpers.Circle(presence)

		self.Cleanup:Add(theme:Bind(function(colors)
			ringGradient.Color = self.Theme:GetSequence()
			inner.BackgroundColor3 = colors.Background
			avatarFrame.BackgroundColor3 = colors.SurfaceHover
			avatarText.TextColor3 = colors.Text
			presence.BackgroundColor3 = colors.Positive
		end))

		self.ProfileButton = profile
		profile.MouseButton1Click:Connect(function()
			self:ToggleProfile()
		end)
		if self.Tooltips then
			self.Cleanup:Add(self.Tooltips:Attach(profile, displayName))
		end
	end

	if self.Minimizable then
		local minimize = self:CreateIconButton(right, "minus", "Minimize", function()
			if self.Minimized then
				self:Restore()
			else
				self:Minimize()
			end
		end, self.Compact and 30 or 26)
		minimize.LayoutOrder = 5
	end

	if self.Closable then
		local close = self:CreateIconButton(right, "close", "Close", function()
			self:Close()
		end, self.Compact and 30 or 26)
		close.LayoutOrder = 6
		close.MouseEnter:Connect(function()
			Animations.Tween(close, {
				BackgroundColor3 = theme:Get("Danger"),
			}, 0.16)
		end)
	end

	titlebar.MouseButton1Click:Connect(function()
		if self.Minimized then
			self:Restore()
		end
	end)

	if self.Draggable then
		self.DragConnection = Dragging.Bind(self.Root, titlebar, {
			Padding = 6,
			Scale = function()
				return self.Scale.Scale
			end,
		})
	end
end

function Window:BuildBody()
	local theme = self.Theme
	local body = Helpers.Create("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, self.TitlebarHeight),
		Size = UDim2.new(1, 0, 1, -self.TitlebarHeight),
		Parent = self.Root,
	})
	self.Body = body

	local rail = Helpers.Create("Frame", {
		Name = "Rail",
		BackgroundTransparency = 1,
		Size = UDim2.new(0, self.RailWidth, 1, 0),
		Parent = body,
	})
	local railLine = Helpers.Create("Frame", {
		Name = "Divider",
		AnchorPoint = Vector2.new(1, 0),
		BackgroundColor3 = theme:Get("Border"),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		Parent = rail,
	})
	self.Cleanup:Add(theme:Bind(function(colors)
		railLine.BackgroundColor3 = colors.Border
	end))

	self.RailList = Helpers.Create("Frame", {
		Name = "Items",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(self.RailInset, self.Compact and 12 or 16),
		Size = UDim2.new(0, self.RailItemSize, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = rail,
	})
	Helpers.List(self.RailList, self.RailSpacing, false, Enum.HorizontalAlignment.Center)

	local content = Helpers.Create("Frame", {
		Name = "Content",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(self.RailWidth, 0),
		Size = UDim2.new(1, -self.RailWidth, 1, 0),
		Parent = body,
	})
	self.Content = content

	local header = Helpers.Create("Frame", {
		Name = "Header",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, self.HeaderHeight),
		Parent = content,
	})
	self.Header = header

	local welcome = Helpers.Create("TextLabel", {
		BackgroundTransparency = 1,
		Font = theme:Font("Regular"),
		Text = self.Welcome,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = theme:Get("TextMuted"),
		Position = UDim2.fromOffset(self.Compact and 14 or 20, self.Compact and 8 or 12),
		Size = UDim2.new(1, self.Compact and -28 or -160, 0, 14),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = header,
	})
	self.WelcomeLabel = welcome

	local titleRow = Helpers.Create("Frame", {
		Name = "TitleRow",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(self.Compact and 14 or 20, self.Compact and 25 or 30),
		Size = UDim2.new(1, self.Compact and -28 or -180, 0, self.Compact and 27 or 30),
		Parent = header,
	})
	Helpers.List(titleRow, 10, true, Enum.HorizontalAlignment.Left)
	local titleLayout = titleRow:FindFirstChildOfClass("UIListLayout")
	if titleLayout then
		titleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	end

	self.HeaderTitle = Helpers.Create("TextLabel", {
		BackgroundTransparency = 1,
		Font = theme:Font("Bold"),
		Text = self.Name,
		TextSize = self.Compact and 20 or 24,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = theme:Get("Text"),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 30),
		Parent = titleRow,
	})
	Helpers.Create("UITextSizeConstraint", {
		MaxTextSize = self.Compact and 20 or 24,
		MinTextSize = 10,
		Parent = self.HeaderTitle,
	})

	if self.PrivateAccess and self.PrivateAccess ~= "" and not self.Compact then
		local pill = Helpers.Create("Frame", {
			Name = "Access",
			BackgroundColor3 = theme:Get("SurfaceAlt"),
			Size = UDim2.fromOffset(0, 21),
			AutomaticSize = Enum.AutomaticSize.X,
			Parent = titleRow,
		})
		Helpers.Corner(pill, 11)
		local pillStroke = Helpers.Stroke(pill, theme:Get("Border"), 1, 0.15)
		Helpers.Padding(pill, 0, 9, 0, 7)
		Helpers.Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 5),
			Parent = pill,
		})
		local lock = Icons.Create("lock", 10, theme:Get("TextMuted"), 1.4)
		lock.LayoutOrder = 1
		lock.Parent = pill
		local accessLabel = Helpers.Label({
			Font = theme:Font("Medium"),
			Text = Helpers.ToString(self.PrivateAccess, ""),
			TextSize = 9,
			TextColor3 = theme:Get("TextMuted"),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 21),
			LayoutOrder = 2,
			Parent = pill,
		})
		self.Cleanup:Add(theme:Bind(function(colors)
			pill.BackgroundColor3 = colors.SurfaceAlt
			pillStroke.Color = colors.Border
			accessLabel.TextColor3 = colors.TextMuted
			Icons.SetColor(lock, colors.TextMuted)
		end))
		self.AccessPill = pill
	end

	self.ActionHost = Helpers.Create("Frame", {
		Name = "Actions",
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -20, 0, 46),
		Size = UDim2.fromOffset(0, 34),
		AutomaticSize = Enum.AutomaticSize.X,
		Visible = not self.Compact,
		Parent = header,
	})
	local actionLayout = Helpers.Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = self.ActionHost,
	})
	actionLayout.Name = "ActionLayout"

	self.PageHost = Helpers.Create("Frame", {
		Name = "Pages",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, self.HeaderHeight),
		Size = UDim2.new(1, 0, 1, -self.HeaderHeight),
		ClipsDescendants = true,
		Parent = content,
	})

	self.Cleanup:Add(theme:Bind(function(colors)
		welcome.TextColor3 = colors.TextMuted
		self.HeaderTitle.TextColor3 = colors.Text
	end))
end

function Window:BuildPopups()
	self.PopupLayer = Helpers.Create("Frame", {
		Name = "PopupLayer",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 60,
		ClipsDescendants = false,
		Parent = self.Root,
	})
	self.ActivePopup = nil

	self.Cleanup:Add(UserInputService.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if self.ActivePopup and not Helpers.Within(self.ActivePopup.frame, input.Position) then
			if self.PopupAnchor and Helpers.Within(self.PopupAnchor, input.Position) then
				return
			end
			local popup = self.ActivePopup
			task.delay(0.05, function()
				if self.ActivePopup == popup then
					self:ClosePopup()
				end
			end)
		end
	end))
end

function Window:ClosePopup()
	if not self.ActivePopup then
		return
	end
	local popup = self.ActivePopup
	self.ActivePopup = nil
	self.PopupHovered = false
	self.PopupAnchor = nil
	if popup.destroy then
		popup.destroy()
	end
end

function Window:OpenPopup(identifier, width, height, build)
	if self.ActivePopup and self.ActivePopup.identifier == identifier then
		self:ClosePopup()
		return nil
	end
	self:ClosePopup()
	self.PopupAnchor = nil

	local frame = Helpers.Create("Frame", {
		Name = identifier,
		AnchorPoint = Vector2.new(1, 0),
		BackgroundColor3 = self.Theme:Get("Surface"),
		Position = UDim2.new(1, -14, 0, 50),
		Size = UDim2.fromOffset(width, height),
		Parent = self.PopupLayer,
	})
	Helpers.Corner(frame, 13)
	local stroke = Helpers.Stroke(frame, self.Theme:Get("BorderStrong"), 1, 0.2)
	local frameScale = Helpers.Scale(frame)
	frameScale.Scale = 0.92
	Animations.Tween(frameScale, {
		Scale = 1,
	}, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

	local painter = self.Theme:Bind(function(colors)
		frame.BackgroundColor3 = colors.Surface
		stroke.Color = colors.BorderStrong
	end)

	local popup = {
		identifier = identifier,
		frame = frame,
		destroy = function()
			painter:Disconnect()
			frame:Destroy()
		end,
	}
	self.ActivePopup = popup
	self.PopupHovered = false

	frame.MouseEnter:Connect(function()
		self.PopupHovered = true
	end)
	frame.MouseLeave:Connect(function()
		self.PopupHovered = false
	end)

	if build then
		build(frame)
	end
	return popup
end

function Window:ToggleNotifications()
	if self.ActivePopup and self.ActivePopup.identifier == "Notifications" then
		self:ClosePopup()
		return
	end
	local theme = self.Theme
	self:OpenPopup("Notifications", 264, 316, function(frame)
		self.PopupAnchor = self.BellButton
		Helpers.Padding(frame, 14, 14, 14, 14)
		Helpers.List(frame, 8)

		local header = Helpers.Create("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 18),
			Parent = frame,
		})
		Helpers.Label({
			Font = theme:Font("Medium"),
			Text = "Notifications",
			TextSize = 12,
			TextColor3 = theme:Get("Text"),
			Size = UDim2.fromScale(1, 1),
			Parent = header,
		})

		local history = self.Notifications:GetHistory()
		if #history == 0 then
			Helpers.Label({
				Font = theme:Font("Regular"),
				Text = "Nothing here yet. New alerts will appear as they arrive.",
				TextSize = 11,
				TextColor3 = theme:Get("TextMuted"),
				TextWrapped = true,
				TextYAlignment = Enum.TextYAlignment.Top,
				Size = UDim2.new(1, 0, 0, 48),
				Parent = frame,
			})
			return
		end

		for index = 1, math.min(#history, 4) do
			local item = history[index]
			local row = Helpers.Create("Frame", {
				BackgroundColor3 = theme:Get("SurfaceAlt"),
				Size = UDim2.new(1, 0, 0, 54),
				Parent = frame,
			})
			Helpers.Corner(row, 9)
			Helpers.Label({
				Font = theme:Font("Medium"),
				Text = item.Title,
				TextSize = 11,
				TextColor3 = theme:Get("Text"),
				Position = UDim2.fromOffset(10, 8),
				Size = UDim2.new(1, -20, 0, 14),
				Parent = row,
			})
			Helpers.Label({
				Font = theme:Font("Regular"),
				Text = item.Description ~= "" and item.Description or "New activity",
				TextSize = 10,
				TextColor3 = theme:Get("TextMuted"),
				TextWrapped = true,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Position = UDim2.fromOffset(10, 23),
				Size = UDim2.new(1, -20, 0, 22),
				Parent = row,
			})
		end
	end)
end

function Window:ToggleProfile()
	if self.ActivePopup and self.ActivePopup.identifier == "Profile" then
		self:ClosePopup()
		return
	end
	local theme = self.Theme
	local player = Players.LocalPlayer
	local displayName = player and (player.DisplayName or player.Name) or "Arena User"
	self:OpenPopup("Profile", 226, 96, function(frame)
		self.PopupAnchor = self.ProfileButton
		Helpers.Padding(frame, 14, 14, 14, 14)
		Helpers.Label({
			Font = theme:Font("Medium"),
			Text = displayName,
			TextSize = 12,
			TextColor3 = theme:Get("Text"),
			Size = UDim2.new(1, 0, 0, 15),
			Parent = frame,
		})
		Helpers.Label({
			Font = theme:Font("Regular"),
			Text = "Arena private access",
			TextSize = 10,
			TextColor3 = theme:Get("TextMuted"),
			Position = UDim2.fromOffset(0, 18),
			Size = UDim2.new(1, 0, 0, 13),
			Parent = frame,
		})
		local badge = Helpers.Create("Frame", {
			BackgroundColor3 = theme:Get("SurfaceAlt"),
			Position = UDim2.fromOffset(0, 38),
			Size = UDim2.fromOffset(112, 20),
			Parent = frame,
		})
		Helpers.Corner(badge, 10)
		Helpers.Label({
			Font = theme:Font("Medium"),
			Text = "Session verified",
			TextSize = 9,
			TextColor3 = theme:Get("Positive"),
			TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.fromScale(1, 1),
			Parent = badge,
		})
	end)
end

function Window:BindTheme()
	local theme = self.Theme
	self.Cleanup:Add(theme:Bind(function(colors)
		self.Root.BackgroundColor3 = colors.Background
		self.Stroke.Color = colors.BorderStrong
		self.BackgroundGradient.Color = Helpers.Sequence(Helpers.Lighten(colors.Background, 0.035), colors.Background)
		self.TitleLabel.TextColor3 = colors.TextMuted
		self.SubtitleLabel.TextColor3 = colors.TextDim
		self.WelcomeLabel.TextColor3 = colors.TextMuted
		self.HeaderTitle.TextColor3 = colors.Text
		if self.ThemeLabel then
			self.ThemeLabel.TextColor3 = colors.Text
		end
	end))
end

function Window:NextTabId()
	self.TabCounter = self.TabCounter + 1
	return self.TabCounter
end

function Window:CreateTab(config)
	local tab = TabsModule.new(self, config)
	table.insert(self.Tabs, tab)
	if #self.Tabs == 1 then
		self:SelectTab(tab)
	end
	return tab
end

function Window:GetTabs()
	return self.Tabs
end

function Window:CreateDashboard(config)
	local Dashboard = require("Core.Dashboard")
	return Dashboard.Build(self, config)
end

function Window:CreateSettings(config)
	local SettingsPage = require("Core.SettingsPage")
	return SettingsPage.Build(self, config)
end

function Window:GetActiveTab()
	return self.ActiveTab
end

function Window:GetGui()
	return self.Gui
end

function Window:SelectTab(tab)
	if type(tab) == "string" then
		for _, candidate in ipairs(self.Tabs) do
			if candidate.Name == tab then
				tab = candidate
				break
			end
		end
	end
	if type(tab) ~= "table" or tab.Window ~= self then
		return
	end

	self.ActiveTab = tab
	for _, candidate in ipairs(self.Tabs) do
		candidate:SetSelected(candidate == tab)
	end

	self.HeaderTitle.Text = tab.Name
	if self.WelcomeLabel then
		self.WelcomeLabel.Text = tab.Description ~= "" and tab.Description or self.Welcome
	end
	for _, candidate in ipairs(self.Tabs) do
		for _, action in ipairs(candidate.Actions) do
			action:SetVisible(candidate == tab)
		end
	end

	tab.Page.CanvasPosition = Vector2.new(0, 0)
	self.TabChanged:Fire(tab)
end

function Window:SetTitle(title)
	self.Name = Helpers.ToString(title, self.Name)
	self.TitleLabel.Text = self.Name
end

function Window:SetSubtitle(subtitle)
	self.Subtitle = Helpers.ToString(subtitle, self.Subtitle)
	if self.SubtitleLabel then
		self.SubtitleLabel.Text = self.Subtitle
	end
end

function Window:Notify(config)
	return self.Arena:Notify(config)
end

function Window:SetTheme(name)
	self.Arena:SetTheme(name)
	return self
end

function Window:SetAccent(colour, second)
	self.Arena:SetAccent(colour, second)
	return self
end

function Window:FocusSearch()
	if self.SearchBox then
		self.SearchBox:CaptureFocus()
	end
end

function Window:SetDraggable(enabled)
	self.Draggable = Helpers.Boolean(enabled, self.Draggable)
	if self.DragConnection then
		if self.Draggable then
			self.DragConnection.Clamp()
		else
			self.DragConnection:Disconnect()
			self.DragConnection = nil
		end
	end
end

function Window:UpdateResponsive()
	local camera = Workspace.CurrentCamera
	local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
	local padding = self.Compact and 8 or 28
	local scale = math.min(1, (viewport.X - padding) / self.BaseSize.X, (viewport.Y - padding) / self.BaseSize.Y)
	local clamped = math.clamp(scale, 0.3, 1)
	self.Scale.Scale = clamped
	self.Stage.Size = UDim2.fromScale(1, 1)
	self.Root.Position = UDim2.fromScale(0.5, 0.5)
	self.IsCompact = viewport.X < 900
	self.Root.Size = UDim2.fromOffset(self.BaseSize.X, self.Minimized and self.TitlebarHeight or self.BaseSize.Y)
	if self.DragConnection then
		self.DragConnection:Clamp()
	end
end

function Window:IsCompactViewport()
	return self.IsCompact == true
end

function Window:Open()
	if self.Opened then
		return
	end
	self.Opened = true
	self.Root.Visible = true
	if self.Launcher then
		self.Launcher.Visible = false
	end
	local openHeight = self.Minimized and self.TitlebarHeight or self.BaseSize.Y
	self.Root.Size = UDim2.fromOffset(self.BaseSize.X * 0.92, openHeight * 0.92)
	Animations.Tween(self.Root, {
		Size = UDim2.fromOffset(self.BaseSize.X, openHeight),
	}, 0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
end

function Window:Close()
	if not self.Opened then
		return
	end
	self.Opened = false
	self:ClosePopup()
	local closedHeight = self.Minimized and self.TitlebarHeight or self.BaseSize.Y
	Animations.Tween(self.Root, {
		Size = UDim2.fromOffset(self.BaseSize.X * 0.9, closedHeight * 0.9),
	}, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	if self.Launcher then
		self.Launcher.Visible = true
	end
	task.delay(0.22, function()
		if not self.Opened and self.Root then
			self.Root.Visible = false
		end
	end)
	self.Closed:Fire()
end

function Window:Toggle()
	if self.Opened then
		self:Close()
	else
		self:Open()
	end
end

function Window:Minimize()
	if not self.Minimizable then
		return
	end
	self.Minimized = true
	self.MinimizedSignal:Fire(true)
	self:ClosePopup()
	Animations.Tween(self.Root, {
		Size = UDim2.fromOffset(self.BaseSize.X, self.TitlebarHeight),
	}, 0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
end

function Window:Restore()
	if not self.Minimized then
		return
	end
	self.Minimized = false
	self.MinimizedSignal:Fire(false)
	Animations.Tween(self.Root, {
		Size = UDim2.fromOffset(self.BaseSize.X, self.BaseSize.Y),
	}, 0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
end

function Window:Destroy()
	if self.Destroyed then
		return
	end
	self.Destroyed = true
	if self.Arena then
		for index, candidate in ipairs(self.Arena.Windows) do
			if candidate == self then
				table.remove(self.Arena.Windows, index)
				break
			end
		end
	end
	self:ClosePopup()
	if self.DragConnection then
		self.DragConnection:Disconnect()
	end
	for index = #self.Tabs, 1, -1 do
		self.Tabs[index]:Destroy()
	end
	self.Tabs = {}
	self.Cleanup:Destroy()
	if self.Gui then
		self.Gui:Destroy()
		self.Gui = nil
	end
end

return Window
