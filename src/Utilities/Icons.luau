local Helpers = require("Utilities.Helpers")

local Icons = {}

local function line(fromX, fromY, toX, toY, thickness)
	return {
		kind = "line",
		from = { fromX, fromY },
		to = { toX, toY },
		thickness = thickness,
	}
end

local function ring(x, y, width, height, radius)
	return {
		kind = "ring",
		x = x,
		y = y,
		w = width,
		h = height,
		radius = radius,
	}
end

local function fill(x, y, width, height, radius, rotation)
	return {
		kind = "fill",
		x = x,
		y = y,
		w = width,
		h = height,
		radius = radius,
		rotation = rotation,
	}
end

local function dot(x, y, size)
	return {
		kind = "dot",
		x = x,
		y = y,
		size = size,
	}
end

local SHAPES = {
	search = { ring(0.44, 0.42, 0.52, 0.52), line(0.68, 0.68, 0.9, 0.9) },
	home = { line(0.1, 0.5, 0.5, 0.16), line(0.5, 0.16, 0.9, 0.5), ring(0.5, 0.63, 0.62, 0.46, 0.08) },
	chart = {
		fill(0.13, 0.52, 0.16, 0.36, 0.1),
		fill(0.42, 0.32, 0.16, 0.56, 0.1),
		fill(0.71, 0.16, 0.16, 0.72, 0.1),
	},
	users = {
		ring(0.34, 0.34, 0.32, 0.32),
		fill(0.12, 0.58, 0.44, 0.32, 0.14),
		ring(0.7, 0.4, 0.22, 0.22),
	},
	grid = {
		fill(0.12, 0.12, 0.28, 0.28, 0.1),
		fill(0.6, 0.12, 0.28, 0.28, 0.1),
		fill(0.12, 0.6, 0.28, 0.28, 0.1),
		fill(0.6, 0.6, 0.28, 0.28, 0.1),
	},
	gear = {
		ring(0.5, 0.5, 0.62, 0.62),
		ring(0.5, 0.5, 0.22, 0.22),
		dot(0.5, 0.06, 0.1),
		dot(0.5, 0.94, 0.1),
		dot(0.06, 0.5, 0.1),
		dot(0.94, 0.5, 0.1),
	},
	help = {
		ring(0.5, 0.5, 0.84, 0.84),
		dot(0.5, 0.33, 0.11),
		line(0.5, 0.46, 0.5, 0.58),
		dot(0.5, 0.74, 0.1),
	},
	bell = {
		ring(0.5, 0.46, 0.56, 0.5, 0.22),
		line(0.16, 0.74, 0.84, 0.74),
		dot(0.5, 0.86, 0.1),
	},
	lock = {
		ring(0.5, 0.36, 0.34, 0.4),
		fill(0.14, 0.44, 0.72, 0.46, 0.12),
		dot(0.5, 0.66, 0.08),
	},
	dots = { dot(0.22, 0.5, 0.12), dot(0.5, 0.5, 0.12), dot(0.78, 0.5, 0.12) },
	minus = { line(0.16, 0.5, 0.84, 0.5) },
	plus = { line(0.16, 0.5, 0.84, 0.5), line(0.5, 0.16, 0.5, 0.84) },
	close = { line(0.2, 0.2, 0.8, 0.8), line(0.8, 0.2, 0.2, 0.8) },
	check = { line(0.16, 0.52, 0.42, 0.76), line(0.42, 0.76, 0.86, 0.26) },
	["chevron-down"] = { line(0.2, 0.38, 0.5, 0.66), line(0.5, 0.66, 0.8, 0.38) },
	["chevron-left"] = { line(0.62, 0.18, 0.36, 0.5), line(0.36, 0.5, 0.62, 0.82) },
	["chevron-right"] = { line(0.38, 0.18, 0.64, 0.5), line(0.64, 0.5, 0.38, 0.82) },
	["arrow-up"] = { line(0.5, 0.84, 0.5, 0.18), line(0.22, 0.44, 0.5, 0.16), line(0.5, 0.16, 0.78, 0.44) },
	["arrow-down"] = { line(0.5, 0.16, 0.5, 0.82), line(0.22, 0.56, 0.5, 0.84), line(0.5, 0.84, 0.78, 0.56) },
	["arrow-up-right"] = { line(0.2, 0.8, 0.8, 0.2), line(0.34, 0.2, 0.8, 0.2), line(0.8, 0.2, 0.8, 0.66) },
	sparkle = { fill(0.26, 0.26, 0.3, 0.3, 0.05, 45), fill(0.6, 0.58, 0.2, 0.2, 0.05, 45) },
	pie = { ring(0.44, 0.56, 0.72, 0.72), line(0.44, 0.56, 0.44, 0.18), line(0.44, 0.56, 0.9, 0.56) },
	download = {
		line(0.5, 0.14, 0.5, 0.62),
		line(0.26, 0.42, 0.5, 0.68),
		line(0.5, 0.68, 0.74, 0.42),
		line(0.18, 0.86, 0.82, 0.86),
	},
	refresh = {
		ring(0.5, 0.52, 0.68, 0.68),
		line(0.68, 0.14, 0.86, 0.14),
		line(0.86, 0.14, 0.86, 0.32),
	},
	play = { line(0.34, 0.2, 0.34, 0.8), line(0.34, 0.8, 0.78, 0.5), line(0.78, 0.5, 0.34, 0.2) },
	shield = {
		line(0.5, 0.12, 0.84, 0.28),
		line(0.84, 0.28, 0.76, 0.64),
		line(0.76, 0.64, 0.5, 0.88),
		line(0.5, 0.88, 0.24, 0.64),
		line(0.24, 0.64, 0.16, 0.28),
		line(0.16, 0.28, 0.5, 0.12),
	},
	mail = { ring(0.5, 0.5, 0.84, 0.64, 0.08), line(0.14, 0.28, 0.5, 0.56), line(0.86, 0.28, 0.5, 0.56) },
	image = {
		ring(0.5, 0.5, 0.84, 0.72, 0.1),
		dot(0.32, 0.34, 0.1),
		line(0.16, 0.78, 0.42, 0.5),
		line(0.42, 0.5, 0.62, 0.66),
		line(0.62, 0.66, 0.74, 0.54),
		line(0.74, 0.54, 0.86, 0.68),
	},
	palette = { ring(0.5, 0.5, 0.84, 0.84), dot(0.34, 0.38, 0.1), dot(0.62, 0.32, 0.1), dot(0.7, 0.62, 0.1) },
	key = { ring(0.32, 0.5, 0.34, 0.34), line(0.49, 0.5, 0.9, 0.5), line(0.74, 0.5, 0.74, 0.68) },
	code = {
		line(0.36, 0.28, 0.16, 0.5),
		line(0.16, 0.5, 0.36, 0.72),
		line(0.64, 0.28, 0.84, 0.5),
		line(0.84, 0.5, 0.64, 0.72),
	},
	user = { ring(0.5, 0.32, 0.34, 0.34), fill(0.18, 0.58, 0.64, 0.32, 0.16) },
	clock = { ring(0.5, 0.5, 0.82, 0.82), line(0.5, 0.5, 0.5, 0.26), line(0.5, 0.5, 0.68, 0.6) },
}

local DEFAULT_SHAPE = SHAPES.dots

local function lineAngle(deltaX, deltaY)
	if deltaX == 0 then
		return deltaY >= 0 and 90 or -90
	end
	local angle = math.atan(deltaY / deltaX)
	if deltaX < 0 then
		angle = angle + math.pi
	end
	return math.deg(angle)
end

local function buildShape(parent, shape, size, color, thickness)
	local frame = Instance.new("Frame")
	frame.BorderSizePixel = 0
	frame.ZIndex = parent.ZIndex

	if shape.kind == "line" then
		local fromX, fromY = shape.from[1] * size, shape.from[2] * size
		local toX, toY = shape.to[1] * size, shape.to[2] * size
		local deltaX, deltaY = toX - fromX, toY - fromY
		local length = math.sqrt(deltaX * deltaX + deltaY * deltaY)
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromOffset((fromX + toX) / 2, (fromY + toY) / 2)
		frame.Size = UDim2.fromOffset(length, shape.thickness or thickness)
		frame.Rotation = lineAngle(deltaX, deltaY)
		frame.BackgroundColor3 = color
		Helpers.Circle(frame)
		frame:SetAttribute("ArenaIconMode", "fill")
	elseif shape.kind == "ring" then
		local width, height = shape.w * size, shape.h * size
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromScale(shape.x, shape.y)
		frame.Size = UDim2.fromOffset(width, height)
		frame.BackgroundTransparency = 1
		local stroke = Helpers.Stroke(frame, color, thickness, 0)
		stroke.Parent = frame
		Helpers.Create("UICorner", {
			CornerRadius = UDim.new(shape.radius or 1, 0),
			Parent = frame,
		})
		frame:SetAttribute("ArenaIconMode", "stroke")
	elseif shape.kind == "fill" then
		frame.Position = UDim2.fromScale(shape.x, shape.y)
		frame.Size = UDim2.fromScale(shape.w, shape.h)
		frame.BackgroundColor3 = color
		frame.Rotation = shape.rotation or 0
		Helpers.Create("UICorner", {
			CornerRadius = UDim.new(0, math.max(1, (shape.radius or 0.08) * size)),
			Parent = frame,
		})
		frame:SetAttribute("ArenaIconMode", "fill")
	else
		local dotSize = (shape.size or 0.12) * size
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromScale(shape.x, shape.y)
		frame.Size = UDim2.fromOffset(dotSize, dotSize)
		frame.BackgroundColor3 = color
		Helpers.Circle(frame)
		frame:SetAttribute("ArenaIconMode", "fill")
	end

	return frame
end

function Icons.Create(name, size, color, thickness)
	size = size or 16
	color = color or Color3.fromRGB(255, 255, 255)
	thickness = thickness or math.max(1.2, size * 0.095)
	local container = Instance.new("Frame")
	container.Name = "Icon"
	container.BackgroundTransparency = 1
	container.Size = UDim2.fromOffset(size, size)
	container.ZIndex = 2
	container:SetAttribute("ArenaIcon", name or "dots")

	local shapes = SHAPES[name] or DEFAULT_SHAPE
	for _, shape in ipairs(shapes) do
		local part = buildShape(container, shape, size, color, thickness)
		part.Parent = container
	end
	return container
end

function Icons.SetColor(container, color)
	if not container then
		return
	end
	for _, part in ipairs(container:GetDescendants()) do
		local mode = part:GetAttribute("ArenaIconMode")
		if mode == "fill" and part:IsA("Frame") then
			part.BackgroundColor3 = color
		elseif mode == "stroke" then
			local stroke = part:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Color = color
			end
		end
	end
end

function Icons.Names()
	local names = {}
	for name in pairs(SHAPES) do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

return Icons
