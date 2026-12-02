local UserInputService = game:GetService("UserInputService")

local Helpers = require("Utilities.Helpers")
local Base = require("Components.Base")
local Animations = require("Services.Animations")

local Keybind = setmetatable({}, {
	__index = Base,
})
Keybind.__index = Keybind

local function keyName(keyCode)
	if keyCode == nil then
		return "None"
	end
	if typeof(keyCode) == "EnumItem" then
		local name = keyCode.Name
		if name == "RightShift" then
			return "Right Shift"
		elseif name == "LeftShift" then
			return "Left Shift"
		elseif name == "LeftControl" then
			return "Left Ctrl"
		elseif name == "RightControl" then
			return "Right Ctrl"
		elseif name == "LeftAlt" then
			return "Left Alt"
		elseif name == "RightAlt" then
			return "Right Alt"
		end
		return (name:gsub("(%u)", " %1"):gsub("^%s+", ""))
	end
	return tostring(keyCode)
end

Keybind.KeyName = keyName

function Keybind.new(window, section, config)
	config = type(config) == "table" and config or {}
	local self = Base.Row(window, section, {
		Name = Helpers.ToString(config.Name, "Keybind"),
		Description = config.Description,
		LabelOffset = -140,
	}, 32)
	setmetatable(self, Keybind)

	local theme = self.Theme
	self.Callback = Helpers.Callback(config.Callback)
	self.Recording = false

	local button = Helpers.Create("TextButton", {
		Name = "Bind",
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = theme:Get("SurfaceAlt"),
		AutoButtonColor = false,
		Text = "",
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(126, 24),
		Parent = self.Frame,
	})
	Helpers.Corner(button, 7)
	local stroke = Helpers.Stroke(button, theme:Get("Border"), 1, 0.2)
	local label = Helpers.Label({
		Font = theme:Font("Medium"),
		Text = "None",
		TextSize = 9,
		TextColor3 = theme:Get("Text"),
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		Parent = button,
	})
	self.Button = button
	self.ValueLabel = label

	self.KeyCode = nil
	if typeof(config.Default) == "EnumItem" then
		self.KeyCode = config.Default
	elseif type(config.Default) == "string" and config.Default ~= "" then
		local ok, result = pcall(function()
			return Enum.KeyCode[config.Default]
		end)
		if ok then
			self.KeyCode = result
		end
	end

	local function paint()
		label.Text = self.Recording and "Press a key..." or keyName(self.KeyCode)
		label.TextColor3 = self.Recording and theme:Get("AccentSoft") or theme:Get("Text")
		stroke.Color = self.Recording and theme:Get("Accent") or theme:Get("Border")
		button.BackgroundTransparency = 0
	end

	function self:Set(keyCode, silent)
		if typeof(keyCode) == "EnumItem" and keyCode.EnumType == Enum.KeyCode then
			self.KeyCode = keyCode
		elseif keyCode == nil then
			self.KeyCode = nil
		else
			return self
		end
		paint()
		if not silent then
			self.Changed:Fire(keyName(self.KeyCode), self.KeyCode)
			Helpers.SafeCall(self.Callback, keyName(self.KeyCode), self.KeyCode)
		end
		return self
	end

	function self:Get()
		return keyName(self.KeyCode), self.KeyCode
	end

	function self:StartRecording()
		self.Recording = true
		if self.Window and self.Window.Arena then
			self.Window.Arena.ToggleSuspended = true
		end
		paint()
		self.Frame.BackgroundTransparency = 0
		self.Frame.BackgroundColor3 = theme:Get("SurfaceAlt")
		Animations.Tween(button, {
			Size = UDim2.fromOffset(136, 24),
		}, 0.15)
	end

	function self:StopRecording()
		if not self.Recording then
			return
		end
		self.Recording = false
		if self.Window and self.Window.Arena then
			self.Window.Arena.ToggleSuspended = false
		end
		paint()
		Animations.Tween(button, {
			Size = UDim2.fromOffset(126, 24),
		}, 0.15)
		self.Frame.BackgroundTransparency = 1
	end

	button.MouseButton1Click:Connect(function()
		if self.Enabled then
			if self.Recording then
				self:StopRecording()
			else
				self:StartRecording()
			end
		end
	end)

	self.Cleanup:Add(UserInputService.InputBegan:Connect(function(input, processed)
		if not self.Recording then
			return
		end
		if processed then
			return
		end
		if input.KeyCode == Enum.KeyCode.Escape then
			self:StopRecording()
			return
		end
		if input.KeyCode ~= Enum.KeyCode.Unknown then
			self:Set(input.KeyCode)
			self:StopRecording()
		end
	end))

	self.Cleanup:AddFunction(function()
		if self.Recording and self.Window and self.Window.Arena then
			self.Window.Arena.ToggleSuspended = false
		end
	end)

	self.Cleanup:Add(theme:Bind(function(colors)
		button.BackgroundColor3 = colors.SurfaceAlt
		stroke.Color = self.Recording and colors.Accent or colors.Border
		label.TextColor3 = self.Recording and colors.AccentSoft or colors.Text
	end))

	paint()
	return self
end

return Keybind
