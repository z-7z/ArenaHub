local TweenService = game:GetService("TweenService")

local Animations = {}

Animations.DefaultDuration = 0.22
Animations.DefaultStyle = Enum.EasingStyle.Quint
Animations.DefaultDirection = Enum.EasingDirection.Out

function Animations.Tween(instance, properties, duration, style, direction)
	if not instance then
		return nil
	end
	local info = TweenInfo.new(
		duration or Animations.DefaultDuration,
		style or Animations.DefaultStyle,
		direction or Animations.DefaultDirection,
		0,
		false,
		0
	)
	local tween = TweenService:Create(instance, info, properties)
	tween:Play()
	return tween
end

function Animations.Cancel(tween)
	if tween then
		pcall(function()
			tween:Cancel()
		end)
	end
end

function Animations.Fade(instance, target, duration)
	if not instance then
		return nil
	end
	local properties = {}
	if instance:IsA("GuiObject") then
		properties.BackgroundTransparency = target
	end
	if instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox") then
		properties.TextTransparency = target
	end
	if instance:IsA("ImageLabel") or instance:IsA("ImageButton") then
		properties.ImageTransparency = target
	end
	if instance:IsA("UIStroke") then
		properties.Transparency = target
	end
	return Animations.Tween(instance, properties, duration)
end

function Animations.Ripple(parent, x, y, color)
	if not parent then
		return
	end
	local size = math.max(parent.AbsoluteSize.X, parent.AbsoluteSize.Y) * 1.8
	local ripple = Instance.new("Frame")
	ripple.Name = "Ripple"
	ripple.AnchorPoint = Vector2.new(0.5, 0.5)
	ripple.BackgroundColor3 = color or Color3.fromRGB(255, 255, 255)
	ripple.BackgroundTransparency = 0.78
	ripple.BorderSizePixel = 0
	ripple.Position = UDim2.fromOffset(x, y)
	ripple.Size = UDim2.fromOffset(0, 0)
	ripple.ZIndex = (parent.ZIndex or 1) + 2
	ripple.Parent = parent
	Instance.new("UICorner", ripple).CornerRadius = UDim.new(1, 0)

	Animations.Tween(ripple, {
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
	}, 0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	task.delay(0.5, function()
		if ripple and ripple.Parent then
			ripple:Destroy()
		end
	end)
end

function Animations.Pulse(instance)
	if not instance then
		return
	end
	Animations.Tween(instance, {
		BackgroundTransparency = 0.35,
	}, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	task.delay(0.12, function()
		Animations.Tween(instance, {
			BackgroundTransparency = 1,
		}, 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	end)
end

function Animations.Hover(gui, callbacks)
	if not gui or not callbacks then
		return
	end
	local enter = gui.MouseEnter:Connect(function()
		callbacks.OnEnter()
	end)
	local leave = gui.MouseLeave:Connect(function()
		callbacks.OnLeave()
	end)
	return {
		Disconnect = function()
			enter:Disconnect()
			leave:Disconnect()
		end,
	}
end

function Animations.SlideIn(gui, offsetX, offsetY, duration)
	if not gui then
		return
	end
	local target = gui.Position
	gui.Position = UDim2.new(
		target.X.Scale,
		target.X.Offset + (offsetX or 0),
		target.Y.Scale,
		target.Y.Offset + (offsetY or 24)
	)
	gui.Visible = true
	Animations.Tween(gui, {
		Position = target,
	}, duration or 0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
end

function Animations.Count(label, from, to, duration, format)
	if not label then
		return
	end
	local start = os.clock()
	local render = format or function(value)
		return tostring(math.floor(value + 0.5))
	end
	task.spawn(function()
		while true do
			local alpha = math.clamp((os.clock() - start) / (duration or 0.8), 0, 1)
			local eased = 1 - (1 - alpha) ^ 3
			label.Text = render(from + (to - from) * eased)
			if alpha >= 1 then
				break
			end
			task.wait()
		end
	end)
end

function Animations.GradientOffset(gradient, from, to, duration)
	if not gradient then
		return
	end
	gradient.Offset = Vector2.new(from, 0)
	Animations.Tween(gradient, {
		Offset = Vector2.new(to, 0),
	}, duration or 4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
end

return Animations
