local Icons = {}

local DATA = {
	home = { 16898613509, 820, 147 },
	calendar = { 16898612819, 355, 918 },
	["calendar-days"] = { 16898612819, 869, 147 },
	["file-text"] = { 16898613353, 869, 355 },
	file = { 16898613353, 820, 661 },
	folder = { 16898613353, 404, 967 },
	bed = { 16898612819, 771, 0 },
	["bed-double"] = { 16898612629, 918, 955 },
	["clipboard-check"] = { 16898613044, 869, 514 },
	["clipboard-list"] = { 16898613044, 612, 771 },
	["log-out"] = { 16898613509, 820, 955 },
	history = { 16898613509, 869, 98 },
	["book-open"] = { 16898612819, 820, 355 },
	users = { 16898613869, 967, 98 },
	["users-round"] = { 16898613869, 563, 967 },
	user = { 16898613869, 661, 869 },
	["layout-grid"] = { 16898613509, 918, 404 },
	list = { 16898613509, 869, 808 },
	archive = { 16898612629, 918, 49 },
	["archive-restore"] = { 16898612629, 514, 918 },
	inbox = { 16898613509, 918, 563 },
	sparkles = { 16898613777, 918, 49 },
	["circle-dot"] = { 16898613044, 514, 771 },
	["circle-alert"] = { 16898612819, 918, 808 },
	["circle-check"] = { 16898612819, 869, 955 },
	["triangle-alert"] = { 16898613869, 967, 0 },
	siren = { 16898613777, 771, 147 },
	["heart-pulse"] = { 16898613509, 771, 661 },
	heart = { 16898613509, 661, 771 },
	scissors = { 16898613699, 820, 857 },
	smile = { 16898613777, 869, 563 },
	baby = { 16898612629, 771, 808 },
	pill = { 16898613699, 563, 820 },
	cross = { 16898613044, 869, 453 },
	stethoscope = { 16898613777, 147, 967 },
	syringe = { 16898613777, 918, 808 },
	ambulance = { 16898612629, 771, 404 },
	activity = { 16898612629, 514, 771 },
	hospital = { 16898613509, 147, 820 },
	["shield-plus"] = { 16898613777, 771, 563 },
	["briefcase-medical"] = { 16898612819, 820, 404 },
	settings = { 16898613777, 771, 257 },
	["chevron-down"] = { 16898612819, 196, 918 },
	check = { 16898612819, 710, 869 },
	x = { 16898613869, 869, 906 },
	plus = { 16898613699, 257, 918 },
	["circle-plus"] = { 16898613044, 869, 0 },
	["sliders-horizontal"] = { 16898613777, 820, 355 },
	palette = { 16898613613, 453, 918 },
	keyboard = { 16898613509, 453, 820 },
	search = { 16898613699, 918, 857 },
	eye = { 16898613353, 771, 563 },
	bell = { 16898612819, 820, 257 },
	star = { 16898613777, 967, 147 },
	clock = { 16898613044, 771, 661 },
	timer = { 16898613869, 918, 0 },
	info = { 16898613509, 612, 869 },
	menu = { 16898613613, 49, 820 },
	["grip-vertical"] = { 16898613509, 0, 869 },
	["rotate-ccw"] = { 16898613699, 967, 355 },
	["refresh-ccw"] = { 16898613699, 820, 453 },
	["badge-check"] = { 16898612629, 967, 147 },
	["door-open"] = { 16898613044, 967, 759 },
	flag = { 16898613353, 98, 918 },
	bookmark = { 16898612819, 514, 918 },
	tag = { 16898613777, 967, 906 },
	send = { 16898613699, 967, 857 },
}

function Icons.Get(name)
	if type(name) == "number" then
		return {
			Image = "rbxassetid://" .. name,
			ImageRectOffset = Vector2.new(0, 0),
			ImageRectSize = Vector2.new(0, 0),
		}
	end
	if type(name) == "string" and string.sub(name, 1, 11) == "rbxassetid://" then
		return {
			Image = name,
			ImageRectOffset = Vector2.new(0, 0),
			ImageRectSize = Vector2.new(0, 0),
		}
	end
	local entry = DATA[name]
	if entry then
		return {
			Image = "rbxassetid://" .. entry[1],
			ImageRectOffset = Vector2.new(entry[2], entry[3]),
			ImageRectSize = Vector2.new(entry[4] or 48, entry[5] or 48),
		}
	end
	return nil
end

function Icons.Register(name, assetId, offsetX, offsetY, rectW, rectH)
	DATA[name] = { assetId, offsetX or 0, offsetY or 0, rectW, rectH }
end

function Icons.Make(parent, name, size, color, position, anchorPoint, zIndex)
	local img = Instance.new("ImageLabel")
	img.Name = "Icon"
	img.BackgroundTransparency = 1
	img.BorderSizePixel = 0
	img.Size = UDim2.new(0, size, 0, size)
	img.ScaleType = Enum.ScaleType.Fit
	img.ZIndex = zIndex or 2
	local data = Icons.Get(name)
	if data then
		img.Image = data.Image
		img.ImageRectOffset = data.ImageRectOffset
		img.ImageRectSize = data.ImageRectSize
	end
	if color then
		img.ImageColor3 = color
	end
	if position then
		img.Position = position
	end
	if anchorPoint then
		img.AnchorPoint = anchorPoint
	end
	img.Parent = parent
	return img
end

Icons.Data = DATA

return Icons
