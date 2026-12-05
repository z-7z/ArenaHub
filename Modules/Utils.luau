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

function Utils.FormatTime(totalSeconds)
	local minutes = math.floor(totalSeconds / 60)
	local seconds = totalSeconds % 60
	return string.format("%02d:%02d", minutes, seconds)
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
