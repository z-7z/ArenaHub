local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local UI = require(script.Parent:WaitForChild("Components"))
local C = Theme.Palette

local Dialogs = {}

function Dialogs.Prompt(parent, title, description, options, callback)
	options = options or {}
	local overlay = Instance.new("Frame")
	overlay.Name = "LunorDialogOverlay"
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundColor3 = Color3.new(0, 0, 0)
	overlay.BackgroundTransparency = 0.36
	overlay.BorderSizePixel = 0
	overlay.ZIndex = 200
	overlay.Parent = parent

	local dialog = UI.Frame(overlay, "Dialog", UDim2.new(0, 480, 0, options.Multiline and 340 or 230), C.Card)
	dialog.AnchorPoint = Vector2.new(0.5, 0.5)
	dialog.Position = UDim2.fromScale(0.5, 0.5)
	dialog.ZIndex = 201
	UI.Corner(dialog, 12)
	UI.Stroke(dialog, C.Border)
	local titleLabel = UI.Label(dialog, title or "", UDim2.new(1, -40, 0, 25), C.Primary, Theme.Fonts.Bold, 16)
	titleLabel.Position = UDim2.new(0, 20, 0, 19)
	titleLabel.ZIndex = 202
	local descriptionLabel = UI.Label(dialog, description or "", UDim2.new(1, -40, 0, 36), C.Secondary, Theme.Fonts.UI, 12)
	descriptionLabel.Position = UDim2.new(0, 20, 0, 49)
	descriptionLabel.TextWrapped = true
	descriptionLabel.TextYAlignment = Enum.TextYAlignment.Top
	descriptionLabel.ZIndex = 202

	local input = UI.Input(dialog, options.Placeholder or "Enter a name", UDim2.new(1, -40, 0, options.Multiline and 194 or 40), options.Multiline)
	input.Position = UDim2.new(0, 20, 0, options.Multiline and 94 or 94)
	input.ZIndex = 202
	input.Text = options.Initial or ""
	if options.Multiline then
		input.TextWrapped = false
	end

	local cancel = UI.Button(dialog, options.CancelText or "Cancel", function()
		overlay:Destroy()
	end, { Size = UDim2.new(0, 92, 0, 36), Background = C.Selected, Border = C.Border })
	cancel.Position = UDim2.new(1, -218, 1, -53)
	cancel.ZIndex = 203
	local confirm = UI.Button(dialog, options.ConfirmText or "Continue", function()
		local value = input.Text
		if callback then
			local shouldClose = callback(value)
			if shouldClose == false then
				return
			end
		end
		overlay:Destroy()
	end, { Size = UDim2.new(0, 108, 0, 36), Background = C.Accent, TextColor = Color3.fromRGB(255, 255, 255), HoverColor = Color3.fromRGB(94, 159, 246) })
	confirm.Position = UDim2.new(1, -116, 1, -53)
	confirm.ZIndex = 203

	if options.Multiline then
		input:CaptureFocus()
	else
		task.defer(function()
			if input.Parent then
				input:CaptureFocus()
			end
		end)
	end
	return overlay, input
end

function Dialogs.Message(parent, title, body, options)
	options = options or {}
	local overlay = Instance.new("Frame")
	overlay.Name = "LunorMessageOverlay"
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundColor3 = Color3.new(0, 0, 0)
	overlay.BackgroundTransparency = 0.36
	overlay.BorderSizePixel = 0
	overlay.ZIndex = 200
	overlay.Parent = parent
	local dialog = UI.Frame(overlay, "MessageDialog", UDim2.new(0, 520, 0, options.Text and 370 or 220), C.Card)
	dialog.AnchorPoint = Vector2.new(0.5, 0.5)
	dialog.Position = UDim2.fromScale(0.5, 0.5)
	dialog.ZIndex = 201
	UI.Corner(dialog, 12)
	UI.Stroke(dialog, C.Border)
	local heading = UI.Label(dialog, title or "", UDim2.new(1, -40, 0, 25), C.Primary, Theme.Fonts.Bold, 16)
	heading.Position = UDim2.new(0, 20, 0, 18)
	heading.ZIndex = 202
	local description = UI.Label(dialog, body or "", UDim2.new(1, -40, 0, options.Text and 40 or 90), C.Secondary, Theme.Fonts.UI, 12)
	description.Position = UDim2.new(0, 20, 0, 52)
	description.TextWrapped = true
	description.TextYAlignment = Enum.TextYAlignment.Top
	description.ZIndex = 202
	if options.Text then
		local exportBox = UI.Input(dialog, "", UDim2.new(1, -40, 0, 215), true)
		exportBox.Position = UDim2.new(0, 20, 0, 96)
		exportBox.ZIndex = 202
		exportBox.Text = options.Text
		exportBox.TextEditable = false
	end
	local close = UI.Button(dialog, options.ConfirmText or "Done", function()
		overlay:Destroy()
		if options.Callback then options.Callback() end
	end, { Size = UDim2.new(0, 108, 0, 36), Background = C.Selected, Border = C.Border })
	close.Position = UDim2.new(1, -128, 1, -53)
	close.ZIndex = 203
	return overlay
end

function Dialogs.Confirm(parent, title, description, confirmText, callback, danger)
	local overlay = Instance.new("Frame")
	overlay.Name = "LunorConfirmOverlay"
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundColor3 = Color3.new(0, 0, 0)
	overlay.BackgroundTransparency = 0.36
	overlay.BorderSizePixel = 0
	overlay.ZIndex = 200
	overlay.Parent = parent
	local dialog = UI.Frame(overlay, "ConfirmDialog", UDim2.new(0, 440, 0, 190), C.Card)
	dialog.AnchorPoint = Vector2.new(0.5, 0.5)
	dialog.Position = UDim2.fromScale(0.5, 0.5)
	dialog.ZIndex = 201
	UI.Corner(dialog, 12)
	UI.Stroke(dialog, C.Border)
	local heading = UI.Label(dialog, title or "Confirm", UDim2.new(1, -40, 0, 24), C.Primary, Theme.Fonts.Bold, 16)
	heading.Position = UDim2.new(0, 20, 0, 18)
	heading.ZIndex = 202
	local body = UI.Label(dialog, description or "", UDim2.new(1, -40, 0, 54), C.Secondary, Theme.Fonts.UI, 12)
	body.Position = UDim2.new(0, 20, 0, 52)
	body.TextWrapped = true
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.ZIndex = 202
	local cancel = UI.Button(dialog, "Cancel", function() overlay:Destroy() end, { Size = UDim2.new(0, 92, 0, 36), Background = C.Selected, Border = C.Border })
	cancel.Position = UDim2.new(1, -214, 1, -53)
	cancel.ZIndex = 203
	local confirm = UI.Button(dialog, confirmText or "Confirm", function()
		overlay:Destroy()
		if callback then callback() end
	end, { Size = UDim2.new(0, 108, 0, 36), Background = danger and C.Danger or C.Accent, TextColor = Color3.new(1, 1, 1) })
	confirm.Position = UDim2.new(1, -116, 1, -53)
	confirm.ZIndex = 203
	return overlay
end

function Dialogs.Choose(parent, title, description, choices, callback)
	local overlay = Instance.new("Frame")
	overlay.Name = "LunorChooseOverlay"
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundColor3 = Color3.new(0, 0, 0)
	overlay.BackgroundTransparency = 0.36
	overlay.BorderSizePixel = 0
	overlay.ZIndex = 200
	overlay.Parent = parent
	local height = math.min(460, 140 + #choices * 42)
	local dialog = UI.Frame(overlay, "ChooseDialog", UDim2.new(0, 460, 0, height), C.Card)
	dialog.AnchorPoint = Vector2.new(0.5, 0.5)
	dialog.Position = UDim2.fromScale(0.5, 0.5)
	dialog.ZIndex = 201
	UI.Corner(dialog, 12)
	UI.Stroke(dialog, C.Border)
	local heading = UI.Label(dialog, title or "Choose", UDim2.new(1, -40, 0, 24), C.Primary, Theme.Fonts.Bold, 16)
	heading.Position = UDim2.new(0, 20, 0, 16)
	heading.ZIndex = 202
	local desc = UI.Label(dialog, description or "", UDim2.new(1, -40, 0, 32), C.Secondary, Theme.Fonts.UI, 12)
	desc.Position = UDim2.new(0, 20, 0, 46)
	desc.TextWrapped = true
	desc.ZIndex = 202
	local list = Instance.new("ScrollingFrame")
	list.Size = UDim2.new(1, -40, 1, -130)
	list.Position = UDim2.new(0, 20, 0, 84)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 3
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	list.ZIndex = 202
	list.Parent = dialog
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.Parent = list
	for _, choice in ipairs(choices) do
		local row = UI.Button(list, choice.label, function()
			overlay:Destroy()
			if callback then callback(choice.value) end
		end, { Size = UDim2.new(1, -4, 0, 34), Background = C.Selected, TextXAlignment = Enum.TextXAlignment.Left, TextSize = 12, HoverColor = C.CardRaised })
		row.ZIndex = 203
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 10)
		pad.Parent = row
	end
	local cancel = UI.Button(dialog, "Cancel", function() overlay:Destroy() end, { Size = UDim2.new(0, 90, 0, 32), Background = C.Selected, Border = C.Border })
	cancel.Position = UDim2.new(1, -110, 1, -42)
	cancel.ZIndex = 203
	return overlay
end

return Dialogs
