local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Dragging = {}

local function getViewport()
	local camera = Workspace.CurrentCamera
	if camera then
		return camera.ViewportSize
	end
	return Vector2.new(1280, 720)
end

local function clampToViewport(gui, padding, scale)
	local viewport = getViewport()
	local position = gui.AbsolutePosition
	local size = gui.AbsoluteSize
	local maxX = math.max(padding, viewport.X - size.X - padding)
	local maxY = math.max(padding, viewport.Y - size.Y - padding)
	local targetX = math.clamp(position.X, padding, maxX)
	local targetY = math.clamp(position.Y, padding, maxY)
	if targetX == position.X and targetY == position.Y then
		return
	end
	local deltaX = (targetX - position.X) / (scale or 1)
	local deltaY = (targetY - position.Y) / (scale or 1)
	gui.Position = UDim2.new(
		gui.Position.X.Scale,
		gui.Position.X.Offset + deltaX,
		gui.Position.Y.Scale,
		gui.Position.Y.Offset + deltaY
	)
end

function Dragging.Bind(gui, dragArea, options)
	options = options or {}
	local padding = options.Padding or 8
	local dragging = false
	local dragStart
	local startPosition
	local connections = {}

	local function currentScale()
		if type(options.Scale) == "function" then
			return options.Scale() or 1
		end
		return options.Scale or 1
	end

	local function stop()
		if not dragging then
			return
		end
		dragging = false
		if options.OnEnd then
			options.OnEnd(gui.Position)
		end
	end

	table.insert(connections, dragArea.InputBegan:Connect(function(input)
		if options.Enabled ~= false then
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPosition = gui.Position
				if options.OnStart then
					options.OnStart()
				end
			end
		end
	end))

	table.insert(connections, UserInputService.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local delta = input.Position - dragStart
		local scale = currentScale()
		gui.Position = UDim2.new(
			startPosition.X.Scale,
			startPosition.X.Offset + delta.X / scale,
			startPosition.Y.Scale,
			startPosition.Y.Offset + delta.Y / scale
		)
		clampToViewport(gui, padding, scale)
	end))

	table.insert(connections, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			stop()
		end
	end))

	return {
		Disconnect = function()
			for _, connection in ipairs(connections) do
				connection:Disconnect()
			end
			connections = {}
		end,
		Clamp = function()
			clampToViewport(gui, padding, currentScale())
		end,
	}
end

Dragging.Clamp = clampToViewport

return Dragging
