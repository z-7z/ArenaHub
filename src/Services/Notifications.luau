local Helpers = require("Utilities.Helpers")
local Cleanup = require("Utilities.Cleanup")
local Animations = require("Services.Animations")
local Icons = require("Utilities.Icons")

local Notifications = {}
Notifications.__index = Notifications

Notifications.MaxVisible = 4
Notifications.DefaultDuration = 5

local POSITIONS = {
	TopRight = {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -20, 0, 20),
		VerticalAlignment = Enum.VerticalAlignment.Top,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
	},
	TopLeft = {
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(0, 20, 0, 20),
		VerticalAlignment = Enum.VerticalAlignment.Top,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
	},
	BottomRight = {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -20, 1, -20),
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
	},
	BottomLeft = {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 20, 1, -20),
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
	},
}

local KIND_ICONS = {
	info = "sparkle",
	success = "check",
	warning = "bell",
	error = "close",
	message = "mail",
}

function Notifications.new(arena)
	local self = setmetatable({
		Arena = arena,
		Position = "TopRight",
		DefaultDuration = Notifications.DefaultDuration,
		History = {},
		Toasts = {},
		Cleanup = Cleanup.new(),
	}, Notifications)

	self.Gui = Helpers.Create("ScreenGui", {
		Name = "ArenaGuiNotifications",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 220,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = Helpers.GetPlayerGui(),
	})

	self.Container = Helpers.Create("Frame", {
		Name = "Stack",
		AnchorPoint = Vector2.new(1, 0),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -20, 0, 20),
		Size = UDim2.fromOffset(324, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = self.Gui,
	})
	Helpers.List(self.Container, 9, false, Enum.HorizontalAlignment.Right)

	self.Cleanup:Add(self.Gui)
	self:SetPosition(self.Position)
	return self
end

function Notifications:GetPosition()
	return self.Position
end

function Notifications:SetDefaultDuration(value)
	self.DefaultDuration = Helpers.Number(value, self.DefaultDuration or Notifications.DefaultDuration, 0, 60)
	return self.DefaultDuration
end

function Notifications:GetDefaultDuration()
	return self.DefaultDuration or Notifications.DefaultDuration
end

function Notifications:SetPosition(name)
	local position = POSITIONS[name] or POSITIONS.TopRight
	self.Position = POSITIONS[name] and name or "TopRight"
	self.Container.AnchorPoint = position.AnchorPoint
	self.Container.Position = position.Position
	local layout = self.Container:FindFirstChildOfClass("UIListLayout")
	if layout then
		layout.VerticalAlignment = position.VerticalAlignment
		layout.HorizontalAlignment = position.HorizontalAlignment
	end
end

function Notifications:Notify(config)
	config = type(config) == "table" and config or {}
	local title = Helpers.ToString(config.Title, "Notification")
	local description = Helpers.ToString(config.Description, "")
	local kind = Helpers.ToString(config.Kind, "info")
	if not KIND_ICONS[kind] then
		kind = "info"
	end
	local duration = Helpers.Number(config.Duration, self.DefaultDuration or Notifications.DefaultDuration, 0, 60)
	local theme = self.Arena.Theme
	local height = description ~= "" and 74 or 54

	while #self.Toasts >= Notifications.MaxVisible do
		local oldest = table.remove(self.Toasts, 1)
		if oldest then
			oldest.remove()
		end
	end

	local card = Helpers.Create("CanvasGroup", {
		Name = "Toast",
		BackgroundColor3 = theme:Get("Surface"),
		Size = UDim2.fromOffset(324, height),
		Parent = self.Container,
	})
	Helpers.Corner(card, 13)
	local stroke = Helpers.Stroke(card, theme:Get("BorderStrong"), 1, 0.25)
	local cardScale = Helpers.Scale(card)
	cardScale.Scale = 0.96

	local iconWrap = Helpers.Create("Frame", {
		Name = "Icon",
		BackgroundColor3 = theme:Get("Accent"),
		BackgroundTransparency = 0.86,
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.fromOffset(28, 28),
		Parent = card,
	})
	Helpers.Corner(iconWrap, 9)
	local icon = Icons.Create(KIND_ICONS[kind], 14, theme:Get("Accent"), 1.6)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Parent = iconWrap

	local titleLabel = Helpers.Label({
		Font = theme:Font("Medium"),
		Text = title,
		TextSize = 12,
		TextColor3 = theme:Get("Text"),
		Position = UDim2.fromOffset(50, 12),
		Size = UDim2.new(1, -78, 0, 15),
		Parent = card,
	})

	local descriptionLabel
	if description ~= "" then
		descriptionLabel = Helpers.Create("TextLabel", {
			BackgroundTransparency = 1,
			Font = theme:Font("Regular"),
			Text = description,
			TextSize = 11,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextColor3 = theme:Get("TextMuted"),
			Position = UDim2.fromOffset(50, 30),
			Size = UDim2.new(1, -72, 0, 32),
			Parent = card,
		})
	end

	local closeButton = Helpers.Create("TextButton", {
		Name = "Close",
		BackgroundTransparency = 1,
		Text = "",
		Position = UDim2.new(1, -30, 0, 10),
		Size = UDim2.fromOffset(20, 20),
		Parent = card,
	})
	local closeIcon = Icons.Create("close", 10, theme:Get("TextDim"), 1.3)
	closeIcon.Position = UDim2.fromScale(0.5, 0.5)
	closeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	closeIcon.Parent = closeButton

	local progress = Helpers.Create("Frame", {
		Name = "Progress",
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = theme:Get("Accent"),
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 2),
		Parent = card,
	})
	Helpers.Corner(progress, 2)
	local progressGradient = Helpers.Gradient(progress, theme:GetSequence(), 90)

	local dismissed = false
	local dismissToken = 0
	local progressTween
	local painter

	local function accentFor(colors)
		if kind == "success" then
			return colors.Positive
		elseif kind == "warning" then
			return colors.Warning
		elseif kind == "error" then
			return colors.Danger
		end
		return colors.Accent
	end

	local function remove()
		if dismissed then
			return
		end
		dismissed = true
		dismissToken = dismissToken + 1
		if progressTween then
			progressTween:Cancel()
		end
		if painter then
			painter:Disconnect()
		end
		for index, entry in ipairs(self.Toasts) do
			if entry.Frame == card then
				table.remove(self.Toasts, index)
				break
			end
		end
		Animations.Tween(card, {
			GroupTransparency = 1,
		}, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		Animations.Tween(cardScale, {
			Scale = 0.94,
		}, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		task.delay(0.22, function()
			if card then
				card:Destroy()
			end
		end)
	end

	painter = theme:Bind(function(colors)
		local accent = accentFor(colors)
		card.BackgroundColor3 = colors.Surface
		stroke.Color = colors.BorderStrong
		titleLabel.TextColor3 = colors.Text
		if descriptionLabel then
			descriptionLabel.TextColor3 = colors.TextMuted
		end
		iconWrap.BackgroundColor3 = accent
		iconWrap.BackgroundTransparency = 0.86
		Icons.SetColor(icon, accent)
		Icons.SetColor(closeIcon, colors.TextDim)
		progress.BackgroundColor3 = accent
		progressGradient.Color = theme:GetSequence()
	end)

	local function schedule(seconds)
		dismissToken = dismissToken + 1
		local token = dismissToken
		task.delay(seconds, function()
			if token == dismissToken and not dismissed then
				remove()
			end
		end)
	end

	if duration > 0 then
		progressTween = Animations.Tween(progress, {
			Size = UDim2.new(0, 0, 0, 2),
		}, duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
		schedule(duration)
	end

	card.MouseEnter:Connect(function()
		dismissToken = dismissToken + 1
		if progressTween then
			progressTween:Pause()
		end
	end)

	card.MouseLeave:Connect(function()
		if duration <= 0 or dismissed then
			return
		end
		if progressTween then
			progressTween:Play()
		end
		schedule(1.4)
	end)

	closeButton.MouseButton1Click:Connect(remove)
	closeButton.MouseEnter:Connect(function()
		Icons.SetColor(closeIcon, theme:Get("Text"))
	end)
	closeButton.MouseLeave:Connect(function()
		Icons.SetColor(closeIcon, theme:Get("TextDim"))
	end)

	card.GroupTransparency = 1
	Animations.Tween(card, {
		GroupTransparency = 0,
	}, 0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	Animations.Tween(cardScale, {
		Scale = 1,
	}, 0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

	table.insert(self.Toasts, {
		Frame = card,
		remove = remove,
	})

	table.insert(self.History, 1, {
		Title = title,
		Description = description,
		Kind = kind,
		Time = os.time(),
	})
	while #self.History > 30 do
		table.remove(self.History)
	end

	return {
		Dismiss = remove,
		Frame = card,
	}
end

function Notifications:GetHistory()
	return self.History
end

function Notifications:Clear()
	local entries = self.Toasts
	self.Toasts = {}
	for _, entry in ipairs(entries) do
		if entry.remove then
			entry.remove()
		end
	end
end

function Notifications:Destroy()
	self:Clear()
	if self.Cleanup then
		self.Cleanup:Destroy()
	end
	if self.Gui then
		self.Gui:Destroy()
		self.Gui = nil
	end
end

return Notifications
