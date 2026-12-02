local TextService = game:GetService("TextService")
local Workspace = game:GetService("Workspace")

local Helpers = require("Utilities.Helpers")
local Cleanup = require("Utilities.Cleanup")
local Animations = require("Services.Animations")

local Tooltips = {}
Tooltips.__index = Tooltips

local MAX_WIDTH = 260

function Tooltips.new(arena)
	local self = setmetatable({
		Arena = arena,
		Cleanup = Cleanup.new(),
		Bindings = {},
	}, Tooltips)

	local playerGui = Helpers.GetPlayerGui()
	self.Gui = Helpers.Create("ScreenGui", {
		Name = "ArenaGuiTooltips",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 250,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = playerGui,
	})

	self.Frame = Helpers.Create("Frame", {
		Name = "Tooltip",
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = arena.Theme:Get("SurfaceAlt"),
		Size = UDim2.fromOffset(0, 24),
		Visible = false,
		ZIndex = 4,
		Parent = self.Gui,
	})
	Helpers.Corner(self.Frame, 7)
	local stroke = Helpers.Stroke(self.Frame, arena.Theme:Get("BorderStrong"), 1, 0.15)

	self.Label = Helpers.Label({
		Font = arena.Theme:Font("Medium"),
		Text = "",
		TextSize = 11,
		TextColor3 = arena.Theme:Get("Text"),
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.new(1, 0, 1, 0),
		Parent = self.Frame,
	})
	Helpers.Padding(self.Frame, 0, 9, 0, 9)

	self.Cleanup:Add(arena.Theme:Bind(function(colors)
		self.Frame.BackgroundColor3 = colors.SurfaceAlt
		self.Label.TextColor3 = colors.Text
		if stroke then
			stroke.Color = colors.BorderStrong
		end
	end))

	self.Cleanup:Add(self.Frame)
	return self
end

function Tooltips:Show(text, position)
	if not text or text == "" then
		return
	end
	self.Label.Text = text
	local textSize = TextService:GetTextSize(text, 11, self.Arena.Theme:Font("Medium"), Vector2.new(MAX_WIDTH, 40))
	self.Frame.Size = UDim2.fromOffset(math.ceil(textSize.X) + 18, 24)

	local viewport = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local x = math.clamp(position.X, 6, math.max(6, viewport.X - self.Frame.AbsoluteSize.X - 6))
	local y = math.clamp(position.Y, self.Frame.AbsoluteSize.Y + 6, viewport.Y - 6)
	self.Frame.Position = UDim2.fromOffset(x, y)
	self.Frame.Visible = true
	self.Frame.BackgroundTransparency = 1
	self.Label.TextTransparency = 1
	Animations.Tween(self.Frame, {
		BackgroundTransparency = 0,
	}, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	Animations.Tween(self.Label, {
		TextTransparency = 0,
	}, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
end

function Tooltips:Hide()
	if not self.Frame then
		return
	end
	Animations.Tween(self.Frame, {
		BackgroundTransparency = 1,
	}, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	Animations.Tween(self.Label, {
		TextTransparency = 1,
	}, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	task.delay(0.14, function()
		if self.Frame then
			self.Frame.Visible = false
		end
	end)
end

function Tooltips:Attach(object, text)
	if not object or not text or text == "" then
		return {
			Disconnect = function() end,
		}
	end

	local active = true
	local showToken = 0
	local connectionEnter = object.MouseEnter:Connect(function()
		showToken = showToken + 1
		local token = showToken
		local position = object.AbsolutePosition
		task.delay(0.32, function()
			if not active or token ~= showToken then
				return
			end
			if not object.Parent then
				return
			end
			self:Show(text, Vector2.new(position.X + object.AbsoluteSize.X / 2, position.Y - 6))
		end)
	end)
	local connectionLeave = object.MouseLeave:Connect(function()
		showToken = showToken + 1
		self:Hide()
	end)

	local binding = {
		Disconnect = function()
			active = false
			connectionEnter:Disconnect()
			connectionLeave:Disconnect()
			self:Hide()
		end,
	}
	table.insert(self.Bindings, binding)
	return binding
end

function Tooltips:Destroy()
	for _, binding in ipairs(self.Bindings) do
		binding:Disconnect()
	end
	self.Bindings = {}
	if self.Cleanup then
		self.Cleanup:Destroy()
	end
	if self.Gui then
		self.Gui:Destroy()
		self.Gui = nil
	end
end

return Tooltips
