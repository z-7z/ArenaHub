local Helpers = require("Utilities.Helpers")
local Base = require("Components.Base")
local Icons = require("Utilities.Icons")

local Image = setmetatable({}, {
	__index = Base,
})
Image.__index = Image

function Image.new(window, section, config)
	config = type(config) == "table" and config or {}
	local height = Helpers.Number(config.Height, 120, 40, 420)
	local self = Base.Row(window, section, {
		Name = Helpers.ToString(config.Name or config.Caption, "Image"),
		LabelOffset = -8,
	}, height)
	setmetatable(self, Image)

	local theme = self.Theme
	self.Label.Visible = false
	self.Frame.ClipsDescendants = true
	self.Frame.BackgroundColor3 = theme:Get("SurfaceAlt")
	Helpers.Corner(self.Frame, Helpers.Number(config.Radius, 10, 0, 32))
	local stroke = Helpers.Stroke(self.Frame, theme:Get("Border"), 1, 0.2)

	local fallback = Helpers.Create("Frame", {
		Name = "Fallback",
		BackgroundColor3 = theme:Get("Accent"),
		BackgroundTransparency = 0.55,
		Size = UDim2.fromScale(1, 1),
		Parent = self.Frame,
	})
	Helpers.Create("UIGradient", {
		Color = theme:GetSequence(),
		Rotation = 135,
		Parent = fallback,
	})
	local fallbackIcon = Icons.Create("image", 20, Color3.fromRGB(255, 255, 255), 1.4)
	fallbackIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	fallbackIcon.Position = UDim2.fromScale(0.5, 0.5)
	fallbackIcon.Parent = fallback

	local image = Helpers.Create("ImageLabel", {
		Name = "Media",
		BackgroundTransparency = 1,
		Image = Helpers.ToString(config.Image or config.ImageId, ""),
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		Size = UDim2.fromScale(1, 1),
		Parent = self.Frame,
	})
	self.Media = image
	self.Fallback = fallback

	local function applyImage()
		if image.Image ~= "" then
			fallback.Visible = false
			image.ImageTransparency = 0
			if config.FallbackColour ~= false then
				fallback.BackgroundTransparency = 0.55
			end
		else
			fallback.Visible = true
		end
	end

	if config.Caption then
		local shade = Helpers.Create("Frame", {
			Name = "Shade",
			AnchorPoint = Vector2.new(0, 1),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.45,
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 34),
			Parent = self.Frame,
		})
		Helpers.Create("UIGradient", {
			Transparency = Helpers.TransparencySequence(1, 0.15),
			Rotation = 90,
			Parent = shade,
		})
		Helpers.Label({
			Font = theme:Font("Medium"),
			Text = Helpers.ToString(config.Caption, ""),
			TextSize = 10,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -20, 0, 34),
			Parent = self.Frame,
		})
	end

	self.Cleanup:Add(theme:Bind(function(colors)
		self.Frame.BackgroundColor3 = colors.SurfaceAlt
		stroke.Color = colors.Border
		fallback.BackgroundColor3 = colors.Accent
	end))

	function self:SetImage(imageId)
		image.Image = Helpers.ToString(imageId, "")
		applyImage()
		return self
	end

	function self:GetImage()
		return image.Image
	end

	applyImage()
	return self
end

return Image
