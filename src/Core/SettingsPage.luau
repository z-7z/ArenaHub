local Helpers = require("Utilities.Helpers")

local SettingsPage = {}

local POSITION_LABELS = {
	{ label = "Top right", value = "TopRight" },
	{ label = "Top left", value = "TopLeft" },
	{ label = "Bottom right", value = "BottomRight" },
	{ label = "Bottom left", value = "BottomLeft" },
}

local function labelForPosition(position)
	for _, entry in ipairs(POSITION_LABELS) do
		if entry.value == position then
			return entry.label
		end
	end
	return POSITION_LABELS[1].label
end

local function positionForLabel(label)
	for _, entry in ipairs(POSITION_LABELS) do
		if entry.label == label then
			return entry.value
		end
	end
	return POSITION_LABELS[1].value
end

local function positionOptions()
	local labels = {}
	for _, entry in ipairs(POSITION_LABELS) do
		table.insert(labels, entry.label)
	end
	return labels
end

function SettingsPage.Build(window, config)
	config = type(config) == "table" and config or {}
	local arena = window.Arena
	local theme = window.Theme

	local tab = window:CreateTab({
		Name = Helpers.ToString(config.Name, "Settings"),
		Icon = Helpers.ToString(config.Icon, "gear"),
	})

	local themeDropdown
	local accentPicker

	if Helpers.Boolean(config.ShowAppearance, true) then
		local appearance = tab:CreateSection({
			Name = "Appearance",
			Description = "Theme palette, accent colour and interface tone.",
		})

		themeDropdown = appearance:CreateDropdown({
			Name = "Theme",
			Options = arena:GetThemes(),
			Default = arena:GetTheme(),
			Callback = function(value)
				arena:SetTheme(value)
				themeDropdown:Set(arena:GetTheme())
			end,
		})

		accentPicker = appearance:CreateColorPicker({
			Name = "Accent colour",
			Description = "Drives highlights, charts and gradients",
			Default = theme:Hex("Accent"),
			Callback = function(colour)
				arena:SetAccent(colour)
			end,
		})

		appearance:CreateButton({
			Name = "Cycle theme",
			Icon = "refresh",
			Callback = function()
				local nextName = arena:CycleTheme()
				themeDropdown:SetOptions(arena:GetThemes())
				themeDropdown:Set(nextName)
				accentPicker:Set(theme:Hex("Accent"))
				arena:Notify({
					Title = "Theme changed",
					Description = "Interface palette switched to " .. nextName .. ".",
					Kind = "info",
					Duration = 3,
				})
			end,
		})
	end

	if Helpers.Boolean(config.ShowNotifications, true) then
		local alerts = tab:CreateSection({
			Name = "Notifications",
			Description = "Delivery position, default duration and test alerts.",
		})

		alerts:CreateDropdown({
			Name = "Position",
			Options = positionOptions(),
			Default = labelForPosition(arena.Notifications:GetPosition()),
			Callback = function(value)
				arena:SetNotificationPosition(positionForLabel(value))
			end,
		})

		alerts:CreateSlider({
			Name = "Default duration",
			Min = 1,
			Max = 12,
			Default = arena.Notifications:GetDefaultDuration(),
			Suffix = "s",
			Callback = function(value)
				arena.Notifications:SetDefaultDuration(value)
			end,
		})

		alerts:CreateButton({
			Name = "Send test notification",
			Icon = "bell",
			Callback = function()
				arena:Notify({
					Title = "Arena Gui",
					Description = "Notifications use this position and duration.",
					Kind = "success",
					Duration = arena.Notifications:GetDefaultDuration(),
				})
			end,
		})
	end

	if Helpers.Boolean(config.ShowInterface, true) then
		local interface = tab:CreateSection({
			Name = "Interface",
			Description = "Keyboard access and window controls.",
		})

		interface:CreateKeybind({
			Name = "Toggle interface",
			Default = arena:GetToggleKey(),
			Callback = function(_, keyCode)
				arena:SetToggleKey(keyCode)
			end,
		})

		interface:CreateButton({
			Name = "Focus search",
			Icon = "search",
			Callback = function()
				window:FocusSearch()
			end,
		})

		interface:CreateButton({
			Name = "Minimize window",
			Icon = "minus",
			Callback = function()
				window:Minimize()
			end,
		})
	end

	local about = tab:CreateSection({
		Name = "About",
		Description = "Arena Gui — By Arena Team",
	})

	about:CreateLabel({
		Text = "Arena Gui",
		Bold = true,
		TextSize = 14,
	})

	about:CreateParagraph("Version " .. tostring(arena.Version) .. ", a modular interface library by the Arena Team. Every component is rendered with native Roblox instances and reacts to live theme changes.")

	about:CreateDivider()

	about:CreateButton({
		Name = "Restore default appearance",
		Icon = "refresh",
		Callback = function()
			arena:SetTheme("Dark")
			if themeDropdown then
				themeDropdown:SetOptions(arena:GetThemes())
				themeDropdown:Set(arena:GetTheme())
			end
			if accentPicker then
				accentPicker:Set(theme:Hex("Accent"))
			end
			arena:Notify({
				Title = "Appearance restored",
				Description = "The Dark palette and default accent were applied.",
				Kind = "success",
				Duration = 3,
			})
		end,
	})

	return tab
end

return SettingsPage
