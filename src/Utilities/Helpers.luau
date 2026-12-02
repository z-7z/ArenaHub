local Helpers = {}

function Helpers.Create(className, properties, children)
	local instance = Instance.new(className)
	if properties then
		local parent = properties.Parent
		for key, value in pairs(properties) do
			if key ~= "Parent" and value ~= nil then
				instance[key] = value
			end
		end
		if parent then
			instance.Parent = parent
		end
	end
	if children then
		for _, child in ipairs(children) do
			child.Parent = instance
		end
	end
	return instance
end

function Helpers.Corner(parent, radius)
	return Helpers.Create("UICorner", {
		CornerRadius = UDim.new(0, radius or 10),
		Parent = parent,
	})
end

function Helpers.Circle(parent)
	return Helpers.Create("UICorner", {
		CornerRadius = UDim.new(1, 0),
		Parent = parent,
	})
end

function Helpers.Stroke(parent, color, thickness, transparency)
	return Helpers.Create("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = color or Color3.fromRGB(255, 255, 255),
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		Parent = parent,
	})
end

function Helpers.Gradient(parent, colorSequence, rotation, transparencySequence)
	return Helpers.Create("UIGradient", {
		Color = colorSequence,
		Rotation = rotation or 0,
		Transparency = transparencySequence,
		Parent = parent,
	})
end

function Helpers.Padding(parent, top, right, bottom, left)
	return Helpers.Create("UIPadding", {
		PaddingTop = UDim.new(0, top or 0),
		PaddingRight = UDim.new(0, right or top or 0),
		PaddingBottom = UDim.new(0, bottom or top or 0),
		PaddingLeft = UDim.new(0, left or right or top or 0),
		Parent = parent,
	})
end

function Helpers.List(parent, padding, horizontal, alignment)
	return Helpers.Create("UIListLayout", {
		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
		HorizontalAlignment = alignment or Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, padding or 0),
		Parent = parent,
	})
end

function Helpers.Scale(parent)
	return Helpers.Create("UIScale", {
		Scale = 1,
		Parent = parent,
	})
end

function Helpers.Text(properties, parent)
	if parent then
		properties.Parent = parent
	end
	if properties.BackgroundTransparency == nil then
		properties.BackgroundTransparency = 1
	end
	if properties.Font == nil then
		properties.Font = Enum.Font.Gotham
	end
	if properties.TextSize == nil then
		properties.TextSize = 12
	end
	return Helpers.Create("TextLabel", properties)
end

function Helpers.Label(properties, parent)
	if properties.BackgroundTransparency == nil then
		properties.BackgroundTransparency = 1
	end
	if properties.Font == nil then
		properties.Font = Enum.Font.Gotham
	end
	if properties.TextXAlignment == nil then
		properties.TextXAlignment = Enum.TextXAlignment.Left
	end
	if properties.TextSize == nil then
		properties.TextSize = 12
	end
	return Helpers.Create("TextLabel", properties, parent and { parent } or nil)
end

function Helpers.Hex(value)

	local hex = tostring(value or "#ffffff"):gsub("#", "")
	if #hex == 3 then
		hex = hex:sub(1, 1):rep(2) .. hex:sub(2, 2):rep(2) .. hex:sub(3, 3):rep(2)
	end
	if #hex ~= 6 then
		return Color3.fromRGB(255, 255, 255)
	end
	local r = tonumber(hex:sub(1, 2), 16) or 255
	local g = tonumber(hex:sub(3, 4), 16) or 255
	local b = tonumber(hex:sub(5, 6), 16) or 255
	return Color3.fromRGB(r, g, b)
end

function Helpers.ToHex(color)
	local r = math.floor(color.R * 255 + 0.5)
	local g = math.floor(color.G * 255 + 0.5)
	local b = math.floor(color.B * 255 + 0.5)
	return string.format("#%02x%02x%02x", r, g, b)
end

function Helpers.WithAlpha(color, alpha)
	return Color3.new(color.R * alpha, color.G * alpha, color.B * alpha)
end

function Helpers.LerpColor(a, b, t)
	return a:Lerp(b, math.clamp(t, 0, 1))
end

function Helpers.Sequence(a, b)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, a),
		ColorSequenceKeypoint.new(1, b),
	})
end

function Helpers.TransparencySequence(a, b)
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, a or 0),
		NumberSequenceKeypoint.new(1, b or 0),
	})
end

function Helpers.Clamp(value, minimum, maximum)
	return math.clamp(value, minimum, maximum)
end

function Helpers.Round(value, decimals)
	local factor = 10 ^ (decimals or 0)
	return math.floor(value * factor + 0.5) / factor
end

function Helpers.FormatNumber(value, decimals)
	decimals = math.max(0, math.floor(decimals or 0))
	local rounded = Helpers.Round(value, decimals)
	local negative = rounded < 0
	local absolute = math.abs(rounded)
	local whole = math.floor(absolute)
	local fraction = math.floor((absolute - whole) * (10 ^ decimals) + 0.5)
	if fraction >= 10 ^ decimals then
		whole = whole + 1
		fraction = 0
	end
	local text = Helpers.CommaNumber(whole)
	if decimals > 0 then
		text = text .. "." .. string.format("%0" .. decimals .. "d", fraction)
	end
	return (negative and "-" or "") .. text
end

function Helpers.FormatMoney(value, decimals)
	return "$" .. Helpers.FormatNumber(value, decimals == nil and 2 or decimals)
end

function Helpers.CommaNumber(value)
	local text = tostring(math.floor(value + 0.5))
	local reversed = text:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return reversed
end

function Helpers.SafeCall(callback, ...)
	if type(callback) ~= "function" then
		return
	end
	local ok, err = pcall(callback, ...)
	if not ok then
		warn("[Arena Gui] callback error: " .. tostring(err))
	end
end

function Helpers.Number(value, default, minimum, maximum)
	local number = tonumber(value)
	if number == nil then
		number = default
	end
	if minimum ~= nil then
		number = math.max(minimum, number)
	end
	if maximum ~= nil then
		number = math.min(maximum, number)
	end
	return number
end

function Helpers.Boolean(value, default)
	if value == nil then
		return default
	end
	return value and true or false
end

function Helpers.ToString(value, default)
	if type(value) == "string" then
		return value
	end
	if type(value) == "number" then
		return tostring(value)
	end
	return default or ""
end

function Helpers.Table(value, default)
	if type(value) ~= "table" then
		return default or {}
	end
	return value
end

function Helpers.Within(gui, position)
	if not gui or not position then
		return false
	end
	local absolute = gui.AbsolutePosition
	local size = gui.AbsoluteSize
	return position.X >= absolute.X
		and position.X <= absolute.X + size.X
		and position.Y >= absolute.Y
		and position.Y <= absolute.Y + size.Y
end

function Helpers.Callback(value)
	if type(value) == "function" then
		return value
	end
	return nil
end

function Helpers.Options(value)
	local options = {}
	for _, option in ipairs(Helpers.Table(value)) do
		local text = Helpers.ToString(option, nil)
		if text ~= "" then
			table.insert(options, text)
		end
	end
	return options
end

function Helpers.Lower(value)
	return string.lower(Helpers.ToString(value, ""))
end

function Helpers.Matches(text, query)
	if query == nil or query == "" then
		return true
	end
	return string.find(Helpers.Lower(text), Helpers.Lower(query), 1, true) ~= nil
end

function Helpers.Trim(text)
	return (Helpers.ToString(text, ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

function Helpers.Debounce(callback, delay)
	local scheduled = 0
	return function(...)
		local args = table.pack(...)
		scheduled = scheduled + 1
		local current = scheduled
		task.delay(delay or 0.1, function()
			if current == scheduled then
				callback(table.unpack(args, 1, args.n))
			end
		end)
	end
end

function Helpers.AbsoluteToLocal(parent, object)
	local parentPosition = parent.AbsolutePosition
	local objectPosition = object.AbsolutePosition
	return objectPosition.X - parentPosition.X, objectPosition.Y - parentPosition.Y
end

function Helpers.GetPlayerGui()
	local players = game:GetService("Players")
	local localPlayer = players.LocalPlayer
	if localPlayer then
		local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
		if playerGui then
			return playerGui
		end
		local ok, result = pcall(function()
			return localPlayer:WaitForChild("PlayerGui", 5)
		end)
		if ok then
			return result
		end
	end
	return nil
end

function Helpers.Lighten(color, amount)
	local hue, saturation, value = color:ToHSV()
	return Color3.fromHSV(hue, math.clamp(saturation * (1 - amount * 0.35), 0, 1), math.clamp(value + amount, 0, 1))
end

function Helpers.Darken(color, amount)
	local hue, saturation, value = color:ToHSV()
	return Color3.fromHSV(hue, saturation, math.clamp(value - amount, 0, 1))
end

function Helpers.ShiftHue(color, amount)
	local hue, saturation, value = color:ToHSV()
	return Color3.fromHSV((hue + amount) % 1, saturation, value)
end

function Helpers.Destroy(instance)
	if instance and typeof(instance) == "Instance" then
		instance:Destroy()
	end
end

return Helpers
