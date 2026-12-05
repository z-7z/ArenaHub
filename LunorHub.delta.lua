-- Lunor Hub client-only bundle. Source modules remain separate under src/.
-- This bundle edits and stores code as text; it does not execute saved files.
local __cache = {}
local __chunks = {
["Theme"] = function(script, require)
local Theme = {
	Palette = {
		Background = Color3.fromRGB(16, 16, 16),
		Sidebar = Color3.fromRGB(13, 13, 13),
		Main = Color3.fromRGB(17, 17, 17),
		Card = Color3.fromRGB(27, 27, 29),
		CardRaised = Color3.fromRGB(31, 31, 33),
		Selected = Color3.fromRGB(36, 36, 38),
		Border = Color3.fromRGB(37, 37, 37),
		Primary = Color3.fromRGB(242, 242, 242),
		Secondary = Color3.fromRGB(133, 133, 133),
		Muted = Color3.fromRGB(91, 91, 94),
		Accent = Color3.fromRGB(74, 143, 232),
		AccentSoft = Color3.fromRGB(33, 53, 78),
		Success = Color3.fromRGB(104, 190, 139),
		Warning = Color3.fromRGB(224, 176, 95),
		Danger = Color3.fromRGB(221, 105, 105),
		Editor = Color3.fromRGB(15, 15, 16),
		Code = Color3.fromRGB(218, 218, 220),
	},
	Sizes = {
		SidebarWidth = 244,
		Corner = 10,
		CardCorner = 12,
		RowHeight = 36,
	},
	Fonts = {
		UI = Enum.Font.Gotham,
		Medium = Enum.Font.GothamMedium,
		Bold = Enum.Font.GothamSemibold,
		Code = Enum.Font.Code,
	},
}

return Theme
end,
["Icons"] = function(script, require)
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
end,
["Templates"] = function(script, require)
local Templates = {
	{
		Id = "basic-script",
		Name = "Basic Script",
		Description = "A clean server-side Luau starting point.",
		Category = "Script",
		FileName = "Main.server.lua",
		Code = "-- Lunor Hub | Basic Script\n\nlocal Players = game:GetService(\"Players\")\n\nPlayers.PlayerAdded:Connect(function(player)\n\tprint(string.format(\"Welcome, %s!\", player.Name))\nend)\n",
	},
	{
		Id = "local-script",
		Name = "LocalScript",
		Description = "A client script with safe service references.",
		Category = "Client",
		FileName = "Main.client.lua",
		Code = "-- Lunor Hub | LocalScript\n\nlocal Players = game:GetService(\"Players\")\nlocal player = Players.LocalPlayer\n\nprint(\"Client ready for\", player.Name)\n",
	},
	{
		Id = "module-script",
		Name = "ModuleScript",
		Description = "A reusable module with a small public API.",
		Category = "Module",
		FileName = "Module.luau",
		Code = "local Module = {}\n\nfunction Module.Init()\n\t-- Add reusable behavior here.\nend\n\nreturn Module\n",
	},
	{
		Id = "ui-system",
		Name = "UI System",
		Description = "A small, reusable Roblox UI controller.",
		Category = "UI",
		FileName = "UIController.luau",
		Code = "local UIController = {}\n\nfunction UIController.Create(parent)\n\tlocal screen = Instance.new(\"ScreenGui\")\n\tscreen.Name = \"AppUI\"\n\tscreen.ResetOnSpawn = false\n\tscreen.Parent = parent\n\treturn screen\nend\n\nreturn UIController\n",
	},
	{
		Id = "configuration",
		Name = "Configuration",
		Description = "A typed configuration table with defaults.",
		Category = "Config",
		FileName = "Config.luau",
		Code = "-- Keep configuration values together and validate them at startup.\nlocal Config = {\n\tDebug = false,\n\tMaxPlayers = 24,\n\tSaveInterval = 60,\n}\n\nreturn table.freeze(Config)\n",
	},
	{
		Id = "utility-module",
		Name = "Utility Module",
		Description = "Useful small helpers, ready to extend.",
		Category = "Utility",
		FileName = "Utilities.luau",
		Code = "local Utilities = {}\n\nfunction Utilities.Clamp(value, minimum, maximum)\n\treturn math.max(minimum, math.min(maximum, value))\nend\n\nfunction Utilities.IsFiniteNumber(value)\n\treturn typeof(value) == \"number\" and value == value and math.abs(value) < math.huge\nend\n\nreturn Utilities\n",
	},
}

function Templates.GetAll()
	return table.clone(Templates)
end

function Templates.Find(id)
	for _, template in ipairs(Templates) do
		if template.Id == id then
			return template
		end
	end
	return nil
end

return Templates
end,
["Model"] = function(script, require)
local Model = {}

function Model.FindProject(workspace, projectId)
	for _, project in ipairs(workspace and workspace.projects or {}) do
		if project.id == projectId then
			return project
		end
	end
	return nil
end

function Model.FindItem(project, itemId)
	if not project or not itemId then
		return nil
	end
	local function walk(items, parent)
		for index, item in ipairs(items or {}) do
			if item.id == itemId then
				return item, items, index, parent
			end
			if item.kind == "folder" then
				local found, list, foundIndex, foundParent = walk(item.children, item)
				if found then
					return found, list, foundIndex, foundParent
				end
			end
		end
		return nil
	end
	return walk(project.items)
end

function Model.Count(workspace)
	local projects = #(workspace and workspace.projects or {})
	local files, folders, scripts = 0, 0, 0
	local function walk(items)
		for _, item in ipairs(items or {}) do
			if item.kind == "folder" then
				folders += 1
				walk(item.children)
			else
				files += 1
				local extension = string.lower(string.match(item.name or "", "%.([^%.]+)$") or "")
				if extension == "lua" or extension == "luau" then scripts += 1 end
			end
		end
	end
	for _, project in ipairs(workspace and workspace.projects or {}) do
		walk(project.items)
	end
	return { projects = projects, files = files, scripts = scripts, folders = folders, total = files + folders }
end

function Model.Flatten(project)
	local output = {}
	local function walk(items, parentPath)
		for _, item in ipairs(items or {}) do
			local path = parentPath == "" and item.name or (parentPath .. "/" .. item.name)
			local entry = { id = item.id, name = item.name, kind = item.kind, path = path, updatedAt = item.updatedAt }
			if item.kind == "file" then
				entry.content = item.content or ""
				table.insert(output, entry)
			else
				walk(item.children, path)
			end
		end
	end
	if project then
		walk(project.items, "")
	end
	return output
end

function Model.FilePath(project, fileId)
	local item = Model.FindItem(project, fileId)
	if not item then
		return nil
	end
	local segments = { item.name }
	local function findParent(items, target, stack)
		for _, candidate in ipairs(items or {}) do
			if candidate == target then
				return true
			end
			if candidate.kind == "folder" then
				table.insert(stack, candidate.name)
				if findParent(candidate.children, target, stack) then
					return true
				end
				table.remove(stack)
			end
		end
		return false
	end
	local parentNames = {}
	findParent(project.items, item, parentNames)
	for index = #parentNames, 1, -1 do
		table.insert(segments, 1, parentNames[index])
	end
	return table.concat(segments, "/")
end

function Model.RecentFiles(workspace, limit)
	local files = {}
	for _, project in ipairs(workspace and workspace.projects or {}) do
		for _, item in ipairs(Model.Flatten(project)) do
			if item.kind == "file" then
				item.projectId = project.id
				item.projectName = project.name
				table.insert(files, item)
			end
		end
	end
	table.sort(files, function(a, b)
		return (a.updatedAt or 0) > (b.updatedAt or 0)
	end)
	while #files > (limit or 10) do
		table.remove(files)
	end
	return files
end

return Model
end,
["SyntaxHighlighter"] = function(script, require)
local SyntaxHighlighter = {}

local COLORS = {
	keyword = "#C792EA",
	builtin = "#82AAFF",
	string = "#C3E88D",
	number = "#F78C6C",
	comment = "#687078",
	operator = "#89DDFF",
}

local function makeSet(words)
	local set = {}
	for _, word in ipairs(string.split(words, " ")) do
		set[word] = true
	end
	return set
end

local KEYWORDS = makeSet("and break do else elseif end false for function if in local nil not or repeat return then true until while continue export type")
local BUILTINS = makeSet("game workspace script task Instance Vector2 Vector3 CFrame Color3 UDim2 Enum math string table pairs ipairs typeof require print warn assert error pcall xpcall select unpack setmetatable getmetatable")

local function escape(value)
	return (value:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

local function span(value, kind)
	return '<font color="' .. COLORS[kind] .. '">' .. escape(value) .. "</font>"
end

local function highlightLine(line, inBlockComment)
	local chunks = {}
	local index = 1
	while index <= #line do
		if inBlockComment then
			local finish = line:find("]]", index, true)
			if not finish then
				table.insert(chunks, span(line:sub(index), "comment"))
				return table.concat(chunks), true
			end
			table.insert(chunks, span(line:sub(index, finish + 1), "comment"))
			index = finish + 2
			inBlockComment = false
		elseif line:sub(index, index + 3) == "--[[" then
			local finish = line:find("]]", index + 4, true)
			if not finish then
				table.insert(chunks, span(line:sub(index), "comment"))
				return table.concat(chunks), true
			end
			table.insert(chunks, span(line:sub(index, finish + 1), "comment"))
			index = finish + 2
		elseif line:sub(index, index + 1) == "--" then
			table.insert(chunks, span(line:sub(index), "comment"))
			break
		else
			local char = line:sub(index, index)
			if char == "'" or char == '"' or char == "`" then
				local start = index
				index += 1
				while index <= #line do
					local current = line:sub(index, index)
					if current == "\\" then
					index += 2
				elseif current == char then
					index += 1
					break
				else
					index += 1
				end
			end
				table.insert(chunks, span(line:sub(start, math.min(index - 1, #line)), "string"))
			elseif char:match("%d") then
				local token = line:sub(index):match("^%d[%w_%.]*") or char
				table.insert(chunks, span(token, "number"))
				index += #token
			elseif char:match("[%a_]") then
				local token = line:sub(index):match("^[%a_][%w_]*") or char
				local kind = KEYWORDS[token] and "keyword" or (BUILTINS[token] and "builtin" or nil)
				table.insert(chunks, kind and span(token, kind) or escape(token))
				index += #token
			elseif char:match("[%+%-%*/%%%^#=<>~]") then
				table.insert(chunks, span(char, "operator"))
				index += 1
			else
				table.insert(chunks, escape(char))
				index += 1
			end
		end
	end
	return table.concat(chunks), inBlockComment
end

function SyntaxHighlighter.Highlight(source)
	local lines = string.split(tostring(source or ""), "\n")
	local output = table.create(#lines)
	local inBlockComment = false
	for index, line in ipairs(lines) do
		output[index], inBlockComment = highlightLine(line, inBlockComment)
	end
	return table.concat(output, "\n")
end

return SyntaxHighlighter
end,
["Systems.FileManager"] = function(script, require)
local HttpService = game:GetService("HttpService")

local FileManager = {}
local MAX_ITEMS = 1000
local MAX_DEPTH = 12
local MAX_FILE_BYTES = 180_000

local function makeId()
	return HttpService:GenerateGUID(false)
end

local function validName(name)
	return type(name) == "string"
		and #name > 0
		and #name <= 80
		and name ~= "."
		and name ~= ".."
		and not name:find("[/\\%c]")
end

local function findItem(items, id, depth)
	if depth > MAX_DEPTH then
		return nil
	end
	for index, item in ipairs(items or {}) do
		if item.id == id then
			return item, items, index
		end
		if item.kind == "folder" then
			local found, list, foundIndex = findItem(item.children, id, depth + 1)
			if found then
				return found, list, foundIndex
			end
		end
	end
	return nil
end

local function countItems(items)
	local count = 0
	for _, item in ipairs(items or {}) do
		count += 1
		if item.kind == "folder" then
			count += countItems(item.children)
		end
	end
	return count
end

local function hasDescendant(folder, id)
	for _, item in ipairs(folder.children or {}) do
		if item.id == id or (item.kind == "folder" and hasDescendant(item, id)) then
			return true
		end
	end
	return false
end

local function depthOf(items, target, depth)
	for _, item in ipairs(items or {}) do
		if item == target then return depth end
		if item.kind == "folder" then
			local found = depthOf(item.children, target, depth + 1)
			if found then return found end
		end
	end
	return nil
end

local function subtreeHeight(item)
	if item.kind ~= "folder" then return 1 end
	local height = 1
	for _, child in ipairs(item.children or {}) do
		height = math.max(height, 1 + subtreeHeight(child))
	end
	return height
end

local function cloneItem(item)
	local copy = {
		id = makeId(),
		kind = item.kind,
		name = string.sub(item.name, 1, 75) .. " Copy",
		updatedAt = os.time(),
	}
	if item.kind == "folder" then
		copy.children = {}
		for _, child in ipairs(item.children or {}) do
			table.insert(copy.children, cloneItem(child))
		end
	else
		copy.content = item.content or ""
	end
	return copy
end

function FileManager.Count(project)
	return countItems(project and project.items)
end

function FileManager.Find(project, itemId)
	if not project then
		return nil
	end
	return findItem(project.items, itemId, 1)
end

function FileManager.Create(project, parentId, kind, name, content)
	if not project or (kind ~= "file" and kind ~= "folder") then
		return nil, "Choose a valid project and item type."
	end
	if not validName(name) then
		return nil, "Name is empty, too long, or contains a slash/control character."
	end
	if FileManager.Count(project) >= MAX_ITEMS then
		return nil, "This project has reached its 1,000-item limit."
	end
	local parentItems = project.items
	local depth = 1
	if parentId then
		local parent = FileManager.Find(project, parentId)
		if not parent or parent.kind ~= "folder" then
			return nil, "Choose an existing folder as the destination."
		end
		depth = 2
		local cursor = project.items
		local function findDepth(items, target, level)
			for _, item in ipairs(items or {}) do
				if item == target then
					return level
				end
				if item.kind == "folder" then
					local found = findDepth(item.children, target, level + 1)
					if found then
						return found
					end
				end
			end
		end
		depth = (findDepth(cursor, parent, 1) or 1) + 1
		if depth > MAX_DEPTH then
			return nil, "Folders can be nested up to 12 levels."
		end
		parentItems = parent.children
	end
	local item = {
		id = makeId(),
		kind = kind,
		name = name,
		updatedAt = os.time(),
	}
	if kind == "folder" then
		item.children = {}
	else
		local text = type(content) == "string" and content or ""
		if #text > MAX_FILE_BYTES then
			return nil, "Files are limited to 180 KB each."
		end
		item.content = text
	end
	table.insert(parentItems, item)
	project.updatedAt = os.time()
	return item
end

function FileManager.Rename(project, itemId, name)
	if not validName(name) then
		return false, "Name is empty, too long, or contains a slash/control character."
	end
	local item = FileManager.Find(project, itemId)
	if not item then
		return false, "That file or folder no longer exists."
	end
	item.name = name
	item.updatedAt = os.time()
	project.updatedAt = os.time()
	return true
end

function FileManager.Duplicate(project, itemId)
	local item, siblings = FileManager.Find(project, itemId)
	if not item then
		return nil, "That file or folder no longer exists."
	end
	if FileManager.Count(project) + countItems({ item }) > MAX_ITEMS then
		return nil, "Duplicating this item would exceed the project item limit."
	end
	local copy = cloneItem(item)
	table.insert(siblings, copy)
	project.updatedAt = os.time()
	return copy
end

function FileManager.Delete(project, itemId)
	local _, siblings, index = FileManager.Find(project, itemId)
	if not siblings or not index then
		return false, "That file or folder no longer exists."
	end
	table.remove(siblings, index)
	project.updatedAt = os.time()
	return true
end

function FileManager.Move(project, itemId, parentId)
	local item, oldSiblings, oldIndex = FileManager.Find(project, itemId)
	if not item then
		return false, "That file or folder no longer exists."
	end
	local destination = project.items
	local destinationDepth = 0
	if parentId then
		local destinationFolder = FileManager.Find(project, parentId)
		if not destinationFolder or destinationFolder.kind ~= "folder" then
			return false, "Choose an existing destination folder."
		end
		if item.kind == "folder" and (item.id == parentId or hasDescendant(item, parentId)) then
			return false, "A folder cannot be moved into itself or one of its descendants."
		end
		destinationDepth = depthOf(project.items, destinationFolder, 1) or 1
		if destinationDepth + subtreeHeight(item) > MAX_DEPTH then
			return false, "Moving this subtree would exceed the 12-level nesting limit."
		end
		destination = destinationFolder.children
	end
	if #destination >= MAX_ITEMS then
		return false, "The destination has reached its item limit."
	end
	table.remove(oldSiblings, oldIndex)
	table.insert(destination, item)
	item.updatedAt = os.time()
	project.updatedAt = os.time()
	return true
end

function FileManager.Save(project, itemId, content)
	if type(content) ~= "string" or #content > MAX_FILE_BYTES then
		return false, "File content must be text under 180 KB."
	end
	local item = FileManager.Find(project, itemId)
	if not item or item.kind ~= "file" then
		return false, "That file no longer exists."
	end
	item.content = content
	item.updatedAt = os.time()
	project.updatedAt = os.time()
	return true
end

function FileManager.ReplaceItems(project, items)
	project.items = items
	project.updatedAt = os.time()
end

return FileManager
end,
["Systems.ProjectManager"] = function(script, require)
local HttpService = game:GetService("HttpService")
local FileManager = require(script.Parent:WaitForChild("FileManager"))

local ProjectManager = {}
local MAX_PROJECTS = 100

local function newId()
	return HttpService:GenerateGUID(false)
end

local function cloneNode(item)
	local copy = {
		id = newId(),
		kind = item.kind,
		name = item.name,
		updatedAt = os.time(),
	}
	if item.kind == "folder" then
		copy.children = {}
		for _, child in ipairs(item.children or {}) do
			table.insert(copy.children, cloneNode(child))
		end
	else
		copy.content = item.content or ""
	end
	return copy
end

local function cloneItems(items)
	local copy = {}
	for _, item in ipairs(items or {}) do
		table.insert(copy, cloneNode(item))
	end
	return copy
end

function ProjectManager.Create(workspace, name)
	if type(name) ~= "string" or #name < 1 or #name > 80 or name:find("[/\\%c]") then
		return nil, "Enter a project name up to 80 characters without slashes."
	end
	if #workspace.projects >= MAX_PROJECTS then
		return nil, "You have reached the 100-project limit."
	end
	local project = {
		id = newId(),
		name = name,
		createdAt = os.time(),
		updatedAt = os.time(),
		items = {},
	}
	table.insert(workspace.projects, project)
	workspace.updatedAt = os.time()
	return project
end

function ProjectManager.Find(workspace, projectId)
	for index, project in ipairs(workspace.projects or {}) do
		if project.id == projectId then
			return project, index
		end
	end
	return nil
end

function ProjectManager.Rename(workspace, projectId, name)
	if type(name) ~= "string" or #name < 1 or #name > 80 or name:find("[/\\%c]") then
		return false, "Enter a project name up to 80 characters without slashes."
	end
	local project = ProjectManager.Find(workspace, projectId)
	if not project then
		return false, "That project no longer exists."
	end
	project.name = name
	project.updatedAt = os.time()
	workspace.updatedAt = os.time()
	return true
end

function ProjectManager.Delete(workspace, projectId)
	local _, index = ProjectManager.Find(workspace, projectId)
	if not index then
		return false, "That project no longer exists."
	end
	table.remove(workspace.projects, index)
	workspace.updatedAt = os.time()
	return true
end

function ProjectManager.Duplicate(workspace, projectId)
	local project = ProjectManager.Find(workspace, projectId)
	if not project then
		return nil, "That project no longer exists."
	end
	if #workspace.projects >= MAX_PROJECTS then
		return nil, "You have reached the 100-project limit."
	end
	local copy = {
		id = newId(),
		name = string.sub(project.name, 1, 74) .. " Copy",
		createdAt = os.time(),
		updatedAt = os.time(),
		items = cloneItems(project.items),
	}
	if FileManager.Count({ items = copy.items }) > 1000 then
		return nil, "This project is too large to duplicate."
	end
	table.insert(workspace.projects, copy)
	workspace.updatedAt = os.time()
	return copy
end

function ProjectManager.Import(workspace, projects)
	if #workspace.projects + #projects > MAX_PROJECTS then
		return false, "Importing these projects would exceed the 100-project limit."
	end
	for _, project in ipairs(projects) do
		local copy = {
			id = newId(),
			name = project.name,
			createdAt = os.time(),
			updatedAt = os.time(),
			items = cloneItems(project.items),
		}
		table.insert(workspace.projects, copy)
	end
	workspace.updatedAt = os.time()
	return true
end

return ProjectManager
end,
["Systems.ImportExport"] = function(script, require)
local HttpService = game:GetService("HttpService")

local ImportExport = {}
local MAX_IMPORT_BYTES = 3_000_000
local MAX_PROJECTS = 100
local MAX_ITEMS = 1000
local MAX_DEPTH = 12
local MAX_FILE_BYTES = 180_000

local function validName(name)
	return type(name) == "string"
		and #name > 0
		and #name <= 80
		and name ~= "."
		and name ~= ".."
		and not name:find("[/\\%c]")
end

local function decodeProject(project, counter, depth)
	if type(project) ~= "table" or not validName(project.name) or type(project.items) ~= "table" then
		return nil, "Project entries need a valid name and items list."
	end
	local output = { name = project.name, items = {} }
	for _, item in ipairs(project.items) do
		counter.count += 1
		if counter.count > MAX_ITEMS then
			return nil, "A project contains more than 1,000 items."
		end
		if depth > MAX_DEPTH or type(item) ~= "table" or not validName(item.name) then
			return nil, "An imported item has an invalid name or nesting depth."
		end
		if item.kind == "folder" then
			if type(item.children) ~= "table" then
				return nil, "Folder contents must be a list."
			end
			local childProject, err = decodeProject({ name = "Folder", items = item.children }, counter, depth + 1)
			if not childProject then
				return nil, err
			end
			table.insert(output.items, { kind = "folder", name = item.name, children = childProject.items })
		elseif item.kind == "file" then
			local content = item.content or ""
			if type(content) ~= "string" or #content > MAX_FILE_BYTES then
				return nil, "An imported file is invalid or exceeds 180 KB."
			end
			table.insert(output.items, { kind = "file", name = item.name, content = content })
		else
			return nil, "An imported item has an unsupported type."
		end
	end
	return output
end

local function decode(json)
	if type(json) ~= "string" or #json == 0 or #json > MAX_IMPORT_BYTES then
		return nil, "Paste a JSON export under 3 MB."
	end
	local ok, value = pcall(function()
		return HttpService:JSONDecode(json)
	end)
	if not ok or type(value) ~= "table" then
		return nil, "This is not valid Lunor Hub JSON."
	end
	if value.format ~= "LunorHub" or value.version ~= 1 or type(value.projects) ~= "table" then
		return nil, "Unsupported export format or version."
	end
	if #value.projects > MAX_PROJECTS then
		return nil, "An export may contain up to 100 projects."
	end
	local projects = {}
	for _, project in ipairs(value.projects) do
		local normalized, err = decodeProject(project, { count = 0 }, 1)
		if not normalized then
			return nil, err
		end
		table.insert(projects, normalized)
	end
	return projects
end

function ImportExport.ExportProject(project)
	local ok, encoded = pcall(function()
		return HttpService:JSONEncode({
			format = "LunorHub",
			version = 1,
			projects = { project },
		})
	end)
	if not ok or #encoded > MAX_IMPORT_BYTES then
		return nil, "Project export is too large or could not be encoded."
	end
	return encoded
end

function ImportExport.ExportWorkspace(workspace)
	local ok, encoded = pcall(function()
		return HttpService:JSONEncode({
			format = "LunorHub",
			version = 1,
			projects = workspace.projects or {},
		})
	end)
	if not ok or #encoded > MAX_IMPORT_BYTES then
		return nil, "Workspace export is too large or could not be encoded."
	end
	return encoded
end

function ImportExport.Decode(json)
	return decode(json)
end

return ImportExport
end,
["Systems.LocalRuntime"] = function(script, require)
local HttpService = game:GetService("HttpService")
local FileManager = require(script.Parent:WaitForChild("FileManager"))
local ProjectManager = require(script.Parent:WaitForChild("ProjectManager"))
local ImportExport = require(script.Parent:WaitForChild("ImportExport"))
local Templates = require(script.Parent.Parent:WaitForChild("Templates"))

local LocalRuntime = {}
local DATA_PATH = "LunorHub/workspace.json"
local workspaceData = { version = 1, projects = {} }
local loaded = false
local storageMode = "Memory only"
local persistent = false
local warning = nil

local function environmentFunction(name)
	local ok, value = pcall(function()
		if type(getgenv) == "function" then
			local environment = getgenv()
			if type(environment) == "table" and type(environment[name]) == "function" then
				return environment[name]
			end
		end
		if type(getfenv) == "function" then
			local environment = getfenv(0)
			if type(environment) == "table" and type(environment[name]) == "function" then
				return environment[name]
			end
		end
		if type(_G) == "table" then return _G[name] end
		return nil
	end)
	if ok and type(value) == "function" then return value end
	return nil
end

local readfileApi = environmentFunction("readfile")
local writefileApi = environmentFunction("writefile")
local isfileApi = environmentFunction("isfile")
local makefolderApi = environmentFunction("makefolder")

local function ensureFolder()
	if not makefolderApi then return end
	pcall(makefolderApi, "LunorHub")
end

local function writeWorkspace()
	if not writefileApi then
		persistent = false
		storageMode = "Memory only"
		return false, "This runtime does not provide local file storage; changes last for this session only."
	end
	ensureFolder()
	local encodedOk, encoded = pcall(function()
		return HttpService:JSONEncode(workspaceData)
	end)
	if not encodedOk or #encoded > 3_600_000 then
		return false, "Workspace is too large or could not be encoded for local storage."
	end
	local ok = pcall(writefileApi, DATA_PATH, encoded)
	if not ok then
		persistent = false
		storageMode = "Memory only"
		return false, "The local file write failed; changes are currently in memory only."
	end
	persistent = true
	storageMode = "Local file"
	return true
end

function LocalRuntime.Init()
	if loaded then
		return { workspace = workspaceData, persistent = persistent, storageMode = storageMode, warning = warning }
	end
	loaded = true
	if readfileApi and writefileApi then
		local canRead = false
		if isfileApi then
			local ok, result = pcall(isfileApi, DATA_PATH)
			canRead = ok and result == true
		else
			canRead = pcall(readfileApi, DATA_PATH)
		end
		if canRead then
			local ok, contents = pcall(readfileApi, DATA_PATH)
			if ok and type(contents) == "string" then
				local decoded, value = pcall(function() return HttpService:JSONDecode(contents) end)
				if decoded and type(value) == "table" and type(value.projects) == "table" then
					workspaceData = value
					persistent = true
					storageMode = "Local file"
				else
					warning = "The saved workspace file is invalid; a fresh in-memory workspace was started without overwriting it."
				end
			else
				warning = "The saved workspace could not be read; changes will remain in memory."
			end
		else
			writeWorkspace()
		end
	else
		warning = "Local file APIs are unavailable; changes will last for this session only."
	end
	return { workspace = workspaceData, persistent = persistent, storageMode = storageMode, warning = warning }
end

local function response(extra)
	local result = { ok = true, workspace = workspaceData, persistent = persistent, storageMode = storageMode }
	if extra then
		for key, value in pairs(extra) do result[key] = value end
	end
	return result
end

local function failure(message)
	return { ok = false, error = message or "The operation could not be completed." }
end

local function saveAfterMutation(extra)
	local saved, err = writeWorkspace()
	local result = response(extra)
	result.persisted = saved
	result.warning = not saved and err or nil
	return result
end

local function run(action, payload)
	payload = payload or {}
	if type(payload) ~= "table" then return failure("Invalid request.") end
	LocalRuntime.Init()
	if action == "load" then
		return response({ warning = warning })
	elseif action == "create-project" then
		local project, err = ProjectManager.Create(workspaceData, payload.name)
		if not project then return failure(err) end
		return saveAfterMutation({ projectId = project.id })
	elseif action == "rename-project" then
		local ok, err = ProjectManager.Rename(workspaceData, payload.projectId, payload.name)
		if not ok then return failure(err) end
	elseif action == "delete-project" then
		local ok, err = ProjectManager.Delete(workspaceData, payload.projectId)
		if not ok then return failure(err) end
	elseif action == "duplicate-project" then
		local project, err = ProjectManager.Duplicate(workspaceData, payload.projectId)
		if not project then return failure(err) end
	elseif action == "create-item" then
		local project = ProjectManager.Find(workspaceData, payload.projectId)
		if not project then return failure("Choose a project first.") end
		local item, err = FileManager.Create(project, payload.parentId, payload.kind, payload.name, payload.content)
		if not item then return failure(err) end
		payload.createdProjectId = project.id
		payload.createdFileId = item.kind == "file" and item.id or nil
	elseif action == "create-template" then
		local template = Templates.Find(payload.templateId)
		if not template then return failure("That template no longer exists.") end
		local project = payload.projectId and ProjectManager.Find(workspaceData, payload.projectId)
		if payload.projectId and not project then return failure("Choose a valid project.") end
		if not project then
			local err
			project, err = ProjectManager.Create(workspaceData, template.Name .. " Project")
			if not project then return failure(err) end
		end
		local item, err = FileManager.Create(project, payload.parentId, "file", template.FileName, template.Code)
		if not item then return failure(err) end
		payload.createdProjectId = project.id
		payload.createdFileId = item.id
	elseif action == "rename-item" then
		local project = ProjectManager.Find(workspaceData, payload.projectId)
		local ok, err = FileManager.Rename(project, payload.itemId, payload.name)
		if not ok then return failure(err) end
	elseif action == "duplicate-item" then
		local project = ProjectManager.Find(workspaceData, payload.projectId)
		local item, err = FileManager.Duplicate(project, payload.itemId)
		if not item then return failure(err) end
	elseif action == "delete-item" then
		local project = ProjectManager.Find(workspaceData, payload.projectId)
		local ok, err = FileManager.Delete(project, payload.itemId)
		if not ok then return failure(err) end
	elseif action == "move-item" then
		local project = ProjectManager.Find(workspaceData, payload.projectId)
		local ok, err = FileManager.Move(project, payload.itemId, payload.parentId)
		if not ok then return failure(err) end
	elseif action == "save-file" then
		local project = ProjectManager.Find(workspaceData, payload.projectId)
		local ok, err = FileManager.Save(project, payload.fileId, payload.content)
		if not ok then return failure(err) end
		local item = FileManager.Find(project, payload.fileId)
		local saved, saveError = writeWorkspace()
		return { ok = true, saved = true, updatedAt = item and item.updatedAt or os.time(), persistent = persistent, storageMode = storageMode, warning = not saved and saveError or nil }
	elseif action == "save-workspace" then
		local saved, err = writeWorkspace()
		return {
			ok = true,
			saved = saved,
			persistent = persistent,
			storageMode = storageMode,
			warning = not saved and err or nil,
		}
	elseif action == "export-project" then
		local project = ProjectManager.Find(workspaceData, payload.projectId)
		if not project then return failure("Choose a project to export.") end
		local json, err = ImportExport.ExportProject(project)
		if not json then return failure(err) end
		return { ok = true, json = json }
	elseif action == "export-workspace" then
		local json, err = ImportExport.ExportWorkspace(workspaceData)
		if not json then return failure(err) end
		return { ok = true, json = json }
	elseif action == "import-workspace" then
		local projects, err = ImportExport.Decode(payload.json)
		if not projects then return failure(err) end
		local ok, importError = ProjectManager.Import(workspaceData, projects)
		if not ok then return failure(importError) end
	else
		return failure("Unknown action.")
	end
	return saveAfterMutation({ projectId = payload.createdProjectId, fileId = payload.createdFileId })
end

function LocalRuntime.Invoke(action, payload)
	local ok, result = pcall(run, action, payload)
	if not ok then
		warn("[Lunor Hub] Local workspace operation failed safely.")
		return failure("The local operation failed unexpectedly; existing workspace data was not intentionally removed.")
	end
	return result
end

return LocalRuntime
end,
["UI.Components"] = function(script, require)
local TweenService = game:GetService("TweenService")
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local Icons = require(script.Parent.Parent:WaitForChild("Icons"))
local C = Theme.Palette

local UI = {}

function UI.Corner(object, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or Theme.Sizes.Corner)
	corner.Parent = object
	return corner
end

function UI.Stroke(object, color, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or C.Border
	stroke.Thickness = 1
	stroke.Transparency = transparency or 0
	stroke.Parent = object
	return stroke
end

function UI.Frame(parent, name, size, color, position)
	local frame = Instance.new("Frame")
	frame.Name = name or "Frame"
	frame.Size = size or UDim2.new(1, 0, 0, 40)
	frame.Position = position or UDim2.new()
	frame.BackgroundColor3 = color or C.Main
	frame.BorderSizePixel = 0
	frame.Parent = parent
	return frame
end

function UI.Label(parent, text, size, color, font, textSize)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Text = tostring(text or "")
	label.TextColor3 = color or C.Primary
	label.Font = font or Theme.Fonts.UI
	label.TextSize = textSize or 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.TextWrapped = false
	label.Size = size or UDim2.new(1, 0, 0, 22)
	label.Parent = parent
	return label
end

function UI.Button(parent, text, callback, options)
	options = options or {}
	local button = Instance.new("TextButton")
	button.Name = options.Name or "ActionButton"
	button.AutoButtonColor = false
	button.Text = text or "Action"
	button.Font = options.Font or Theme.Fonts.Medium
	button.TextSize = options.TextSize or 13
	button.TextColor3 = options.TextColor or C.Primary
	button.TextXAlignment = options.TextXAlignment or Enum.TextXAlignment.Center
	button.BackgroundColor3 = options.Background or C.Selected
	button.BorderSizePixel = 0
	button.Size = options.Size or UDim2.new(0, 112, 0, 34)
	button.Parent = parent
	UI.Corner(button, options.Corner or 8)
	if options.Border then
		UI.Stroke(button, options.Border)
	end
	local scale = Instance.new("UIScale")
	scale.Scale = 1
	scale.Parent = button
	button.MouseEnter:Connect(function()
		if options.HoverColor then
			TweenService:Create(button, TweenInfo.new(0.12), { BackgroundColor3 = options.HoverColor }):Play()
		end
	end)
	button.MouseLeave:Connect(function()
		if options.HoverColor then
			TweenService:Create(button, TweenInfo.new(0.12), { BackgroundColor3 = options.Background or C.Selected }):Play()
		end
	end)
	button.Activated:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.07), { Scale = 0.97 }):Play()
		task.delay(0.07, function()
			if button.Parent then
				TweenService:Create(scale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
			end
		end)
		if callback then
			callback()
		end
	end)
	return button
end

function UI.Input(parent, placeholder, size, multiline)
	local input = Instance.new("TextBox")
	input.Name = "TextInput"
	input.ClearTextOnFocus = false
	input.Text = ""
	input.PlaceholderText = placeholder or ""
	input.PlaceholderColor3 = C.Muted
	input.TextColor3 = C.Primary
	input.BackgroundColor3 = C.Editor
	input.BorderSizePixel = 0
	input.Font = multiline and Theme.Fonts.Code or Theme.Fonts.UI
	input.TextSize = multiline and 14 or 13
	input.TextXAlignment = Enum.TextXAlignment.Left
	input.TextYAlignment = Enum.TextYAlignment.Top
	input.TextWrapped = multiline == true
	input.MultiLine = multiline == true
	input.Size = size or UDim2.new(1, 0, 0, 38)
	input.Parent = parent
	UI.Corner(input, 8)
	local stroke = UI.Stroke(input, C.Border)
	input.Focused:Connect(function()
		TweenService:Create(stroke, TweenInfo.new(0.12), { Color = C.Accent }):Play()
	end)
	input.FocusLost:Connect(function()
		TweenService:Create(stroke, TweenInfo.new(0.12), { Color = C.Border }):Play()
	end)
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 11)
	padding.PaddingRight = UDim.new(0, 10)
	padding.PaddingTop = UDim.new(0, multiline and 9 or 0)
	padding.Parent = input
	return input
end

function UI.Card(parent, title, subtitle, size)
	local card = UI.Frame(parent, "Card", size or UDim2.new(1, 0, 0, 160), C.Card)
	UI.Corner(card, Theme.Sizes.CardCorner)
	UI.Stroke(card, C.Border)
	local heading = UI.Label(card, title or "", UDim2.new(1, -36, 0, 22), C.Primary, Theme.Fonts.Medium, 14)
	heading.Position = UDim2.new(0, 18, 0, 14)
	if subtitle and subtitle ~= "" then
		local sub = UI.Label(card, subtitle, UDim2.new(1, -36, 0, 34), C.Secondary, Theme.Fonts.UI, 12)
		sub.Position = UDim2.new(0, 18, 0, 41)
		sub.TextWrapped = true
		sub.TextYAlignment = Enum.TextYAlignment.Top
	end
	return card, heading
end

function UI.Separator(parent, position)
	local line = UI.Frame(parent, "Separator", UDim2.new(1, 0, 0, 1), C.Border, position)
	return line
end

function UI.Scroll(parent, name, size, position)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = name or "Scroll"
	scroll.Size = size or UDim2.new(1, 0, 1, 0)
	scroll.Position = position or UDim2.new()
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 4
	scroll.ScrollBarImageColor3 = C.Muted
	scroll.CanvasSize = UDim2.new()
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.Parent = parent
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 10)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = scroll
	return scroll, layout
end

function UI.ApplyList(parent, padding)
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, padding or 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = parent
	return layout
end

function UI.Clear(parent)
	for _, child in ipairs(parent:GetChildren()) do
		if not child:IsA("UIListLayout") and not child:IsA("UIPadding") and not child:IsA("UIGridLayout") then
			child:Destroy()
		end
	end
end

function UI.Empty(parent, title, description)
	local frame = UI.Frame(parent, "EmptyState", UDim2.new(1, 0, 0, 116), C.Card)
	UI.Corner(frame, 10)
	UI.Stroke(frame, C.Border)
	local titleLabel = UI.Label(frame, title or "Nothing here yet", UDim2.new(1, -28, 0, 24), C.Primary, Theme.Fonts.Medium, 14)
	titleLabel.Position = UDim2.new(0, 14, 0, 25)
	local desc = UI.Label(frame, description or "Create something to get started.", UDim2.new(1, -28, 0, 36), C.Secondary, Theme.Fonts.UI, 12)
	desc.Position = UDim2.new(0, 14, 0, 55)
	desc.TextWrapped = true
	desc.TextYAlignment = Enum.TextYAlignment.Top
	return frame
end

function UI.Icon(parent, iconName, position, size, color)
	local dimension = size and size.X.Offset or 20
	return Icons.Make(parent, iconName, dimension, color or C.Secondary, position, nil, 4)
end

function UI.Grid(parent, cellSize, cellPadding)
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = cellSize
	grid.CellPadding = cellPadding or UDim2.new(0, 12, 0, 12)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = parent
	return grid
end

return UI
end,
["UI.Dialogs"] = function(script, require)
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
end,
["UI.PremiumCard"] = function(script, require)
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local UI = require(script.Parent:WaitForChild("Components"))
local Dialogs = require(script.Parent:WaitForChild("Dialogs"))
local C = Theme.Palette

local PremiumCard = {}

function PremiumCard.Build(parent, context)
	if context.premiumDismissed then
		return nil
	end
	local card = UI.Frame(parent, "PremiumCard", UDim2.new(1, -20, 0, 184), C.Card)
	card.Position = UDim2.new(0, 10, 1, -194)
	UI.Corner(card, 10)
	UI.Stroke(card, C.Border)
	local emblem = UI.Frame(card, "PremiumEmblem", UDim2.new(0, 38, 0, 38), C.Editor, UDim2.new(0, 12, 0, 12))
	UI.Corner(emblem, 8)
	UI.Stroke(emblem, C.Border)
	local icon = UI.Icon(emblem, "sparkles", UDim2.new(0.5, 0, 0.5, 0), UDim2.new(0, 19, 0, 19), C.Accent)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	local close = UI.Button(card, "×", function()
		context.premiumDismissed = true
		context.RefreshSidebar()
	end, { Size = UDim2.new(0, 24, 0, 24), Background = C.Card, TextColor = C.Secondary, TextSize = 18, Corner = 6 })
	close.Position = UDim2.new(1, -34, 0, 8)
	UI.Label(card, "Upgrade To Premium!", UDim2.new(1, -24, 0, 20), C.Primary, Theme.Fonts.Medium, 13).Position = UDim2.new(0, 12, 0, 58)
	local description = UI.Label(card, "Unlock advanced development tools and customize your workspace.", UDim2.new(1, -24, 0, 37), C.Secondary, Theme.Fonts.UI, 11)
	description.Position = UDim2.new(0, 12, 0, 82)
	description.TextWrapped = true
	description.TextYAlignment = Enum.TextYAlignment.Top
	local upgrade = UI.Button(card, "Upgrade Now", function()
		Dialogs.Message(context.gui, "Lunor Premium", "Premium checkout is not enabled. This button is intentionally informational; no payment is collected and no premium entitlement is claimed.", { ConfirmText = "Understood" })
	end, { Size = UDim2.new(1, -24, 0, 34), Background = C.Selected, Border = C.Border, HoverColor = C.CardRaised })
	upgrade.Position = UDim2.new(0, 12, 1, -46)
	return card
end

return PremiumCard
end,
["UI.Sidebar"] = function(script, require)
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local UI = require(script.Parent:WaitForChild("Components"))
local Dialogs = require(script.Parent:WaitForChild("Dialogs"))
local PremiumCard = require(script.Parent:WaitForChild("PremiumCard"))
local Model = require(script.Parent.Parent:WaitForChild("Model"))
local C = Theme.Palette

local Sidebar = {}

local TOP_LINKS = {
	{ "search", "Search", "Library" },
	{ "clipboard-list", "Reports", "Analytics" },
	{ "file-text", "Contracts", "Projects" },
}
local MAIN_LINKS = {
	{ "layout-grid", "Dashboard", "Dashboard" },
	{ "file-text", "Script Library", "Library" },
	{ "activity", "Analytics", "Analytics" },
	{ "book-open", "Templates", "Templates" },
	{ "folder", "Projects", "Projects" },
	{ "sliders-horizontal", "Integrations", "Integrations" },
	{ "settings", "Settings", "Settings" },
}

local function sectionLabel(parent, text)
	local label = UI.Label(parent, string.upper(text), UDim2.new(1, -8, 0, 16), C.Muted, Theme.Fonts.Medium, 10)
	return label
end

local function navRow(parent, glyph, title, route, context, topLink)
	local selected = context.route == route and not topLink
	local button = UI.Button(parent, title, function()
		if title == "Search" then
			context.focusSearch = true
		end
		context.selectedFolderId = nil
		context.Navigate(route)
	end, {
		Size = UDim2.new(1, 0, 0, 34),
		Background = selected and C.Selected or C.Sidebar,
		TextColor = selected and C.Primary or C.Secondary,
		Font = selected and Theme.Fonts.Medium or Theme.Fonts.UI,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 13,
		Border = selected and C.Border or nil,
		Corner = 7,
		HoverColor = C.Selected,
	})
	local icon = UI.Icon(button, glyph, UDim2.new(0, 10, 0.5, 0), UDim2.new(0, 16, 0, 16), selected and C.Primary or C.Secondary)
	icon.AnchorPoint = Vector2.new(0, 0.5)
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 36)
	padding.Parent = button
	return button
end

local function addFolderRows(parent, items, context, depth)
	local any = false
	for _, item in ipairs(items or {}) do
		if item.kind == "folder" then
			any = true
			context._folderOrder = (context._folderOrder or 33) + 1
			local currentItem = item
			local indent = math.min(depth, 5) * 13
			local row = UI.Frame(parent, "FolderRow", UDim2.new(1, 0, 0, 30), C.Sidebar)
			row.LayoutOrder = context._folderOrder
			local expand = UI.Button(row, context.expandedFolders[currentItem.id] and "⌄" or "›", function()
				context.expandedFolders[currentItem.id] = not context.expandedFolders[currentItem.id]
				context.RefreshSidebar()
			end, { Size = UDim2.new(0, 24, 1, 0), Background = C.Sidebar, TextColor = C.Muted, Corner = 5, TextSize = 15 })
			expand.Position = UDim2.new(0, indent, 0, 0)
			local open = UI.Button(row, currentItem.name, function()
				context.selectedFolderId = currentItem.id
				context.Navigate("Library")
			end, { Size = UDim2.new(1, -(indent + 27), 1, 0), Background = C.Sidebar, TextColor = C.Primary, TextXAlignment = Enum.TextXAlignment.Left, TextSize = 12, Corner = 5, HoverColor = C.Selected })
			open.Position = UDim2.new(0, indent + 24, 0, 0)
			local folderIcon = UI.Icon(open, "folder", UDim2.new(0, 7, 0.5, 0), UDim2.new(0, 14, 0, 14), C.Secondary)
			folderIcon.AnchorPoint = Vector2.new(0, 0.5)
			local openPadding = Instance.new("UIPadding")
			openPadding.PaddingLeft = UDim.new(0, 27)
			openPadding.Parent = open
			if context.expandedFolders[currentItem.id] then
				addFolderRows(parent, currentItem.children, context, depth + 1)
			end
		end
	end
	return any
end

function Sidebar.Build(parent, context)
	for _, child in ipairs(parent:GetChildren()) do
		child:Destroy()
	end
	parent.BackgroundColor3 = C.Sidebar
	parent.BorderSizePixel = 0
	UI.Stroke(parent, C.Border)

	context._folderOrder = 33
	local content, layout = UI.Scroll(parent, "SidebarNavigation", UDim2.new(1, -10, 1, -218), UDim2.new(0, 5, 0, 10))
	content.ScrollBarThickness = 2
	layout.Padding = UDim.new(0, 8)
	local inset = Instance.new("UIPadding")
	inset.PaddingLeft = UDim.new(0, 7)
	inset.PaddingRight = UDim.new(0, 7)
	inset.PaddingBottom = UDim.new(0, 12)
	inset.Parent = content

	local workspaceButton = UI.Button(content, "◐   Lunor                 ▾", function()
		local open = parent:FindFirstChild("WorkspaceMenu")
		if open then
			open:Destroy()
			return
		end
		local menu = UI.Frame(parent, "WorkspaceMenu", UDim2.new(1, -26, 0, 190), C.Card)
		menu.Position = UDim2.new(0, 13, 0, 54)
		menu.ZIndex = 50
		menu.ClipsDescendants = true
		UI.Corner(menu, 8)
		UI.Stroke(menu, C.Border)
		local projectList = context.workspace.projects
		local optionsScroll = Instance.new("ScrollingFrame")
		optionsScroll.Size = UDim2.new(1, -12, 1, -46)
		optionsScroll.Position = UDim2.new(0, 6, 0, 6)
		optionsScroll.BackgroundTransparency = 1
		optionsScroll.BorderSizePixel = 0
		optionsScroll.ScrollBarThickness = 3
		optionsScroll.ScrollBarImageColor3 = C.Muted
		optionsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		optionsScroll.CanvasSize = UDim2.new()
		optionsScroll.ZIndex = 51
		optionsScroll.Parent = menu
		local optionsLayout = Instance.new("UIListLayout")
		optionsLayout.Padding = UDim.new(0, 4)
		optionsLayout.Parent = optionsScroll
		if #projectList == 0 then
			local empty = UI.Label(optionsScroll, "No projects yet", UDim2.new(1, -8, 0, 30), C.Secondary, Theme.Fonts.UI, 12)
			empty.ZIndex = 52
		else
			for index, project in ipairs(projectList) do
				local currentProject = project
				local option = UI.Button(optionsScroll, currentProject.name, function()
					context.activeProjectId = currentProject.id
					context.selectedFolderId = nil
					menu:Destroy()
					context.RefreshSidebar()
					if context.route == "Library" or context.route == "Editor" then
						context.router:Refresh()
					end
				end, { Size = UDim2.new(1, -8, 0, 30), Background = currentProject.id == context.activeProjectId and C.Selected or C.Card, TextColor = currentProject.id == context.activeProjectId and C.Accent or C.Primary, TextXAlignment = Enum.TextXAlignment.Left, TextSize = 12, Corner = 6, HoverColor = C.Selected })
				option.LayoutOrder = index
				option.ZIndex = 52
				local optionPadding = Instance.new("UIPadding")
				optionPadding.PaddingLeft = UDim.new(0, 8)
				optionPadding.Parent = option
			end
		end
		local newProject = UI.Button(menu, "+  New project", function()
			menu:Destroy()
			context.CreateProject()
		end, { Size = UDim2.new(1, -12, 0, 30), Background = C.Selected, TextColor = C.Primary, TextSize = 12, Corner = 6 })
		newProject.Position = UDim2.new(0, 6, 1, -36)
		newProject.ZIndex = 52
	end, { Size = UDim2.new(1, 0, 0, 38), Background = C.Card, Border = C.Border, TextColor = C.Primary, TextXAlignment = Enum.TextXAlignment.Left, Font = Theme.Fonts.Medium, TextSize = 13, Corner = 8, HoverColor = C.CardRaised })
	workspaceButton.LayoutOrder = 1
	local workspacePadding = Instance.new("UIPadding")
	workspacePadding.PaddingLeft = UDim.new(0, 10)
	workspacePadding.Parent = workspaceButton

	for _, link in ipairs(TOP_LINKS) do
		local row = navRow(content, link[1], link[2], link[3], context, true)
		row.LayoutOrder = 10 + _
	end
	local firstDivider = UI.Frame(content, "TopDivider", UDim2.new(1, 0, 0, 1), C.Border)
	firstDivider.LayoutOrder = 20
	sectionLabel(content, "Workspace").LayoutOrder = 21
	for index, link in ipairs(MAIN_LINKS) do
		local row = navRow(content, link[1], link[2], link[3], context, false)
		row.LayoutOrder = 22 + index
	end
	local secondDivider = UI.Frame(content, "FolderDivider", UDim2.new(1, 0, 0, 1), C.Border)
	secondDivider.LayoutOrder = 32
	sectionLabel(content, "Folders").LayoutOrder = 33
	local folderProject = Model.FindProject(context.workspace, context.activeProjectId)
	local anyFolders = folderProject and addFolderRows(content, folderProject.items, context, 0)
	if not anyFolders then
		local empty = UI.Label(content, "Folders you create appear here.", UDim2.new(1, 0, 0, 24), C.Muted, Theme.Fonts.UI, 11)
		empty.LayoutOrder = 34
	end
	local createFolder = UI.Button(content, "+   Create Folder", function()
		context.EnsureProject(function(project)
			Dialogs.Prompt(context.gui, "Create folder", "Add a folder to the selected project's file tree.", { Placeholder = "Folder name", ConfirmText = "Create" }, function(name)
				if name == "" then return false end
				local response = context.Call("create-item", { projectId = project.id, kind = "folder", name = name })
				if not response.ok then
					context.toast(response.error, "error")
					return false
				end
				context.toast("Folder created.", "success")
				context.Refresh()
			end)
		end)
	end, { Size = UDim2.new(1, 0, 0, 32), Background = C.Sidebar, TextColor = C.Secondary, TextXAlignment = Enum.TextXAlignment.Left, TextSize = 12, Corner = 7, HoverColor = C.Selected })
	createFolder.LayoutOrder = 3000
	local createPadding = Instance.new("UIPadding")
	createPadding.PaddingLeft = UDim.new(0, 8)
	createPadding.Parent = createFolder

	PremiumCard.Build(parent, context)
end

return Sidebar
end,
["Pages.Common"] = function(script, require)
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local UI = require(script.Parent.Parent.UI:WaitForChild("Components"))
local C = Theme.Palette

local Common = {}

function Common.Begin(parent, title, subtitle)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "PageScroll"
	scroll.Size = UDim2.fromScale(1, 1)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 4
	scroll.ScrollBarImageColor3 = C.Muted
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new()
	scroll.Parent = parent
	local content = Instance.new("Frame")
	content.Name = "PageContent"
	content.Size = UDim2.new(1, -2, 0, 0)
	content.AutomaticSize = Enum.AutomaticSize.Y
	content.BackgroundTransparency = 1
	content.Parent = scroll
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 20)
	padding.PaddingRight = UDim.new(0, 20)
	padding.PaddingTop = UDim.new(0, 20)
	padding.PaddingBottom = UDim.new(0, 28)
	padding.Parent = content
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 16)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = content
	local titleLabel = UI.Label(content, title or "", UDim2.new(1, 0, 0, 30), C.Primary, Theme.Fonts.Bold, 20)
	titleLabel.LayoutOrder = 1
	if subtitle and subtitle ~= "" then
		local sub = UI.Label(content, subtitle, UDim2.new(1, 0, 0, 20), C.Secondary, Theme.Fonts.UI, 12)
		sub.LayoutOrder = 2
	end
	return content, scroll
end

function Common.Section(parent, title, subtitle)
	local section = UI.Frame(parent, "Section", UDim2.new(1, 0, 0, 24), C.Main)
	section.AutomaticSize = Enum.AutomaticSize.Y
	section.BackgroundTransparency = 1
	local titleLabel = UI.Label(section, title or "", UDim2.new(1, 0, 0, 22), C.Primary, Theme.Fonts.Medium, 14)
	if subtitle then
		local desc = UI.Label(section, subtitle, UDim2.new(1, 0, 0, 28), C.Secondary, Theme.Fonts.UI, 12)
		desc.Position = UDim2.new(0, 0, 0, 25)
		desc.TextWrapped = true
	end
	return section, titleLabel
end

function Common.StatCard(parent, title, value, caption, position, width)
	local card = UI.Frame(parent, "StatCard", UDim2.new(width or 0.24, -10, 0, 108), C.Card, position)
	UI.Corner(card, Theme.Sizes.CardCorner)
	UI.Stroke(card, C.Border)
	local label = UI.Label(card, title, UDim2.new(1, -28, 0, 18), C.Secondary, Theme.Fonts.UI, 12)
	label.Position = UDim2.new(0, 14, 0, 11)
	local metric = UI.Label(card, tostring(value), UDim2.new(1, -28, 0, 30), C.Primary, Theme.Fonts.Medium, 23)
	metric.Position = UDim2.new(0, 14, 0, 31)
	local note = UI.Label(card, caption or "In this workspace", UDim2.new(1, -28, 0, 16), C.Muted, Theme.Fonts.UI, 10)
	note.Position = UDim2.new(0, 14, 0, 66)
	return card
end

function Common.CardRow(parent, title, subtitle, rightText, callback, options)
	options = options or {}
	local row = UI.Frame(parent, "RowCard", UDim2.new(1, 0, 0, options.Height or 54), options.Background or C.Card)
	UI.Corner(row, 8)
	UI.Stroke(row, C.Border)
	local name = UI.Label(row, title, UDim2.new(1, -145, 0, 20), C.Primary, Theme.Fonts.Medium, 12)
	name.Position = UDim2.new(0, 12, 0, subtitle and 8 or 17)
	if subtitle then
		local desc = UI.Label(row, subtitle, UDim2.new(1, -145, 0, 17), C.Secondary, Theme.Fonts.UI, 10)
		desc.Position = UDim2.new(0, 12, 0, 29)
	end
	if rightText then
		if callback then
			local action = UI.Button(row, rightText, callback, {
				Size = UDim2.new(0, 100, 0, 30),
				Background = C.Selected,
				Border = C.Border,
				TextSize = 11,
				HoverColor = C.CardRaised,
			})
			action.Position = UDim2.new(1, -112, 0.5, -15)
		else
			local value = UI.Label(row, rightText, UDim2.new(0, 86, 0, 22), C.Accent, Theme.Fonts.Medium, 11)
			value.Position = UDim2.new(1, -100, 0.5, -11)
			value.TextXAlignment = Enum.TextXAlignment.Right
		end
	end
	return row
end

function Common.Grid(parent, columns, cellHeight)
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(1 / columns, -12, 0, cellHeight)
	grid.CellPadding = UDim2.new(0, 12, 0, 12)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = parent
	return grid
end

function Common.Project(workspace, projectId)
	for _, project in ipairs(workspace.projects or {}) do
		if project.id == projectId then
			return project
		end
	end
	return nil
end

function Common.FormatTime(timestamp)
	if not timestamp or timestamp <= 0 then return "Not edited yet" end
	local age = math.max(0, os.time() - timestamp)
	if age < 60 then return "Just now" end
	if age < 3600 then return math.floor(age / 60) .. " min ago" end
	if age < 86400 then return math.floor(age / 3600) .. " hr ago" end
	return os.date("%b %d, %Y", timestamp)
end

return Common
end,
["Pages.Dashboard"] = function(script, require)
local Players = game:GetService("Players")
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local UI = require(script.Parent.Parent.UI:WaitForChild("Components"))
local Common = require(script.Parent:WaitForChild("Common"))
local Model = require(script.Parent.Parent:WaitForChild("Model"))
local C = Theme.Palette

local Dashboard = {}

local function actionCard(parent, iconName, title, description, action)
	local card = UI.Frame(parent, "QuickActionCard", UDim2.new(0.32, -10, 0, 94), C.Card)
	UI.Corner(card, 10)
	UI.Stroke(card, C.Border)
	UI.Icon(card, iconName, UDim2.new(0, 15, 0, 17), UDim2.new(0, 20, 0, 20), C.Accent)
	local titleLabel = UI.Label(card, title, UDim2.new(1, -56, 0, 19), C.Primary, Theme.Fonts.Medium, 12)
	titleLabel.Position = UDim2.new(0, 52, 0, 14)
	local desc = UI.Label(card, description, UDim2.new(1, -24, 0, 32), C.Secondary, Theme.Fonts.UI, 10)
	desc.Position = UDim2.new(0, 14, 0, 51)
	desc.TextWrapped = true
	local overlay = Instance.new("TextButton")
	overlay.Name = "Action"
	overlay.Text = ""
	overlay.BackgroundTransparency = 1
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.Parent = card
	overlay.Activated:Connect(action)
	return card
end

function Dashboard.Render(parent, context)
	local player = Players.LocalPlayer
	local name = player and (player.DisplayName or player.Name) or "there"
	local content = Common.Begin(parent, "Welcome back, " .. name .. "!", "A clear view of your Roblox development workspace.")
	local stats = Model.Count(context.workspace)
	local statGrid = UI.Frame(content, "WorkspaceStats", UDim2.new(1, 0, 0, 204), C.Main)
	statGrid.BackgroundTransparency = 1
	statGrid.LayoutOrder = 3
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.5, -8, 0, 96)
	grid.CellPadding = UDim2.new(0, 12, 0, 12)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = statGrid
	Common.StatCard(statGrid, "Total Scripts", stats.scripts, "Luau source files across projects")
	Common.StatCard(statGrid, "Total Projects", stats.projects, "Your independent workspaces")
	Common.StatCard(statGrid, "Total Files", stats.files, stats.folders .. " folders in your workspace")
	local recentFiles = Model.RecentFiles(context.workspace, 1)
	Common.StatCard(statGrid, "Last Activity", recentFiles[1] and Common.FormatTime(recentFiles[1].updatedAt) or "—", recentFiles[1] and recentFiles[1].name or "No files edited yet")

	local quickSection = Common.Section(content, "Quick actions", "Create something new or continue working.")
	quickSection.LayoutOrder = 4
	local quickRow = UI.Frame(quickSection, "QuickActions", UDim2.new(1, 0, 0, 94), C.Main)
	quickRow.Position = UDim2.new(0, 0, 0, 58)
	quickRow.BackgroundTransparency = 1
	local quickGrid = Instance.new("UIGridLayout")
	quickGrid.CellSize = UDim2.new(0.333, -10, 0, 94)
	quickGrid.CellPadding = UDim2.new(0, 12, 0, 0)
	quickGrid.Parent = quickRow
	actionCard(quickRow, "file-text", "Create Script", "Start with a blank Luau file.", function()
		context.EnsureProject(function(project)
			context.CreateItem(project.id, nil, "file")
		end)
	end)
	actionCard(quickRow, "layout-grid", "Create Project", "Start a separate workspace.", function()
		context.CreateProject()
	end)
	actionCard(quickRow, "folder", "Create Folder", "Organize files in a project.", function()
		context.EnsureProject(function(project)
			context.CreateItem(project.id, nil, "folder")
		end)
	end)

	local recentSection = Common.Section(content, "Recently edited", "Files are sorted by their saved workspace timestamps.")
	recentSection.LayoutOrder = 5
	local recentList = UI.Frame(recentSection, "RecentFiles", UDim2.new(1, 0, 0, 0), C.Main)
	recentList.AutomaticSize = Enum.AutomaticSize.Y
	recentList.Position = UDim2.new(0, 0, 0, 58)
	recentList.BackgroundTransparency = 1
	UI.ApplyList(recentList, 8)
	local files = Model.RecentFiles(context.workspace, 6)
	if #files == 0 then
		local empty = UI.Empty(recentList, "Your workspace is ready", "Create a project or add a script. Dashboard totals will update from your real saved content.")
		empty.Size = UDim2.new(1, 0, 0, 116)
	else
		for _, file in ipairs(files) do
			Common.CardRow(recentList, file.name, file.projectName .. "  ·  " .. file.path .. "  ·  " .. Common.FormatTime(file.updatedAt), "Open", function()
				context.OpenFile(file.projectId, file.id)
			end)
		end
	end

	local projectsSection = Common.Section(content, "Recent projects", "Open a project to browse its folders and files.")
	projectsSection.LayoutOrder = 6
	local projectList = UI.Frame(projectsSection, "RecentProjects", UDim2.new(1, 0, 0, 0), C.Main)
	projectList.AutomaticSize = Enum.AutomaticSize.Y
	projectList.Position = UDim2.new(0, 0, 0, 58)
	projectList.BackgroundTransparency = 1
	UI.ApplyList(projectList, 8)
	local projects = table.clone(context.workspace.projects or {})
	table.sort(projects, function(a, b) return (a.updatedAt or 0) > (b.updatedAt or 0) end)
	if #projects == 0 then
		UI.Empty(projectList, "No projects yet", "Projects you create will appear here.")
	else
		for index = 1, math.min(#projects, 4) do
			local project = projects[index]
			Common.CardRow(projectList, project.name, Model.Count({ projects = { project } }).files .. " scripts  ·  Updated " .. Common.FormatTime(project.updatedAt), "Open", function()
				context.activeProjectId = project.id
				context.Navigate("Library")
			end)
		end
	end
end

return Dashboard
end,
["Pages.Library"] = function(script, require)
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local UI = require(script.Parent.Parent.UI:WaitForChild("Components"))
local Dialogs = require(script.Parent.Parent.UI:WaitForChild("Dialogs"))
local Common = require(script.Parent:WaitForChild("Common"))
local Model = require(script.Parent.Parent:WaitForChild("Model"))
local C = Theme.Palette

local Library = {}

local function containsQuery(item, query)
	if query == "" then return true end
	if string.find(string.lower(item.name or ""), query, 1, true) then return true end
	if item.kind == "file" then
		return string.find(string.lower(item.content or ""), query, 1, true) ~= nil
	end
	for _, child in ipairs(item.children or {}) do
		if containsQuery(child, query) then return true end
	end
	return false
end

local function moveItem(context, project, item)
	local choices = { { label = "Project root", value = false } }
	local function collect(items, path)
		for _, entry in ipairs(items or {}) do
			if entry.kind == "folder" and entry.id ~= item.id then
				local isDescendant = item.kind == "folder" and string.find((Model.FilePath(project, entry.id) or "") .. "/", (Model.FilePath(project, item.id) or "") .. "/", 1, true) == 1
				if not isDescendant then
					local folderPath = path == "" and entry.name or path .. "/" .. entry.name
					table.insert(choices, { label = folderPath, value = entry.id })
					collect(entry.children, folderPath)
				end
			end
		end
	end
	collect(project.items, "")
	Dialogs.Choose(context.gui, "Move " .. item.kind, "Choose a destination inside " .. project.name .. ".", choices, function(parentId)
		local response = context.Call("move-item", { projectId = project.id, itemId = item.id, parentId = parentId or nil })
		if not response.ok then context.toast(response.error, "error") return end
		context.toast("Item moved.", "success")
		context.Refresh()
	end)
end

local function itemActions(parent, project, item, context)
	local menu = UI.Button(parent, "···", function()
		local choices = {
			{ label = "Rename", value = "rename" },
			{ label = "Duplicate", value = "duplicate" },
			{ label = "Move…", value = "move" },
			{ label = "Delete", value = "delete" },
		}
		Dialogs.Choose(context.gui, item.name, "Manage this " .. item.kind .. ".", choices, function(action)
			if action == "rename" then
				Dialogs.Prompt(context.gui, "Rename " .. item.kind, "Choose a new name. Your saved content stays intact.", { Placeholder = "New name", Initial = item.name, ConfirmText = "Save" }, function(name)
					if name == "" then return false end
					local response = context.Call("rename-item", { projectId = project.id, itemId = item.id, name = name })
					if not response.ok then context.toast(response.error, "error") return false end
					context.Refresh()
				end)
			elseif action == "duplicate" then
				local response = context.Call("duplicate-item", { projectId = project.id, itemId = item.id })
				if not response.ok then context.toast(response.error, "error") return end
				context.toast("A copy was created.", "success")
				context.Refresh()
			elseif action == "move" then
				moveItem(context, project, item)
			elseif action == "delete" then
				Dialogs.Confirm(context.gui, "Delete " .. item.name .. "?", "This permanently removes this " .. item.kind .. " and its contents from the saved project.", "Delete", function()
					local response = context.Call("delete-item", { projectId = project.id, itemId = item.id })
					if not response.ok then context.toast(response.error, "error") return end
					if context.openFileTabs[item.id] then context.openFileTabs[item.id] = nil end
					if context.selectedFolderId == item.id then context.selectedFolderId = nil end
					context.Refresh()
				end, true)
			end
		end)
	end, { Size = UDim2.new(0, 34, 0, 30), Background = C.Card, TextColor = C.Secondary, TextSize = 16, Corner = 6, HoverColor = C.Selected })
	menu.Position = UDim2.new(1, -42, 0.5, -15)
end

local function buildItems(parent, project, items, context, depth, query, sortMode, orderState)
	orderState = orderState or { value = 0 }
	local sorted = table.clone(items or {})
	if sortMode == "Recent" then
		table.sort(sorted, function(a, b) return (a.updatedAt or 0) > (b.updatedAt or 0) end)
	else
		table.sort(sorted, function(a, b)
			if a.kind ~= b.kind then return a.kind == "folder" end
			return string.lower(a.name) < string.lower(b.name)
		end)
	end
	local shown = 0
	for _, item in ipairs(sorted) do
		if containsQuery(item, query) then
			shown += 1
			orderState.value += 1
			local indent = math.min(depth, 6) * 15
			local row = UI.Frame(parent, "LibraryItem", UDim2.new(1, 0, 0, 48), C.Card)
			row.LayoutOrder = orderState.value
			UI.Corner(row, 8)
			UI.Stroke(row, C.Border)
			local open = UI.Button(row, item.name, function()
				if item.kind == "folder" then
					context.expandedFolders[item.id] = not context.expandedFolders[item.id]
					context.selectedFolderId = item.id
					context.Refresh()
				else
					context.OpenFile(project.id, item.id)
				end
			end, { Size = UDim2.new(1, -(158 + indent), 1, 0), Background = C.Card, TextColor = item.kind == "folder" and C.Primary or C.Code, Font = item.kind == "file" and Theme.Fonts.Code or Theme.Fonts.Medium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Corner = 7, HoverColor = C.Selected })
			open.Position = UDim2.new(0, indent + 9, 0, 0)
			local itemIcon = UI.Icon(open, item.kind == "folder" and "folder" or "file-text", UDim2.new(0, 10, 0.5, 0), UDim2.new(0, 15, 0, 15), item.kind == "folder" and C.Secondary or C.Accent)
			itemIcon.AnchorPoint = Vector2.new(0, 0.5)
			local pad = Instance.new("UIPadding")
			pad.PaddingLeft = UDim.new(0, 33)
			pad.Parent = open
			local modified = UI.Label(row, Common.FormatTime(item.updatedAt), UDim2.new(0, 102, 0, 18), C.Muted, Theme.Fonts.UI, 10)
			modified.Position = UDim2.new(1, -145, 0.5, -9)
			itemActions(row, project, item, context)
			if item.kind == "folder" and context.expandedFolders[item.id] then
				orderState.value += 1
				local children = UI.Frame(parent, "FolderChildren", UDim2.new(1, 0, 0, 0), C.Main)
				children.AutomaticSize = Enum.AutomaticSize.Y
				children.BackgroundTransparency = 1
				UI.ApplyList(children, 6)
				children.LayoutOrder = orderState.value
				local childCount = buildItems(children, project, item.children, context, depth + 1, query, sortMode, orderState)
				if childCount == 0 then
					local blank = UI.Label(children, "Empty folder", UDim2.new(1, -20, 0, 28), C.Muted, Theme.Fonts.UI, 11)
					blank.LayoutOrder = 1
				end
			end
		end
	end
	return shown
end

local function promptCreate(context, project, kind, parentId)
	local defaultName = kind == "file" and "NewScript.server.lua" or "NewFolder"
	Dialogs.Prompt(context.gui, "Create " .. kind, kind == "file" and "Add an editable Luau file to " .. project.name .. "." or "Add a folder to " .. project.name .. ".", {
		Placeholder = kind == "file" and "Script.server.lua" or "Folder name",
		Initial = defaultName,
		ConfirmText = "Create",
	}, function(name)
		if name == "" then return false end
		local response = context.Call("create-item", { projectId = project.id, parentId = parentId, kind = kind, name = name })
		if not response.ok then context.toast(response.error, "error") return false end
		context.toast((kind == "file" and "Script" or "Folder") .. " created.", "success")
		context.Refresh()
	end)
end

function Library.Render(parent, context)
	local content = Common.Begin(parent, "Script Library", "Browse, search, and manage the files in your Lunor workspaces.")
	local project = Common.Project(context.workspace, context.activeProjectId)
	local toolbar = UI.Frame(content, "LibraryToolbar", UDim2.new(1, 0, 0, 40), C.Main)
	toolbar.BackgroundTransparency = 1
	toolbar.LayoutOrder = 3
	local search = UI.Input(toolbar, "Search files and code… (Enter)", UDim2.new(1, -292, 0, 36), false)
	search.Position = UDim2.new(0, 0, 0, 0)
	search.Text = context.libraryQuery or ""
	search.FocusLost:Connect(function(enterPressed)
		context.libraryQuery = search.Text
		if enterPressed then
			context.Refresh()
		end
	end)
	if context.focusSearch then
		context.focusSearch = false
		task.defer(function() if search.Parent then search:CaptureFocus() end end)
	end
	local scope = UI.Button(toolbar, project and project.name or "All projects", function()
		local choices = { { label = "All projects", value = false } }
		for _, entry in ipairs(context.workspace.projects or {}) do
			table.insert(choices, { label = entry.name, value = entry.id })
		end
		Dialogs.Choose(context.gui, "Library scope", "Choose which project's files to browse.", choices, function(projectId)
			context.activeProjectId = projectId or nil
			context.selectedFolderId = nil
			context.Refresh()
		end)
	end, { Size = UDim2.new(0, 125, 0, 36), Background = C.Card, Border = C.Border, TextSize = 11, HoverColor = C.CardRaised })
	scope.Position = UDim2.new(1, -282, 0, 0)
	local sort = UI.Button(toolbar, context.librarySort or "A–Z", function()
		context.librarySort = context.librarySort == "Recent" and "A–Z" or "Recent"
		context.Refresh()
	end, { Size = UDim2.new(0, 66, 0, 36), Background = C.Card, Border = C.Border, TextSize = 10, HoverColor = C.CardRaised })
	sort.Position = UDim2.new(1, -150, 0, 0)
	local addScript = UI.Button(toolbar, "+ Script", function()
		context.EnsureProject(function(active) promptCreate(context, active, "file") end)
	end, { Size = UDim2.new(0, 78, 0, 36), Background = C.Accent, TextColor = Color3.new(1, 1, 1), TextSize = 10, HoverColor = Color3.fromRGB(93, 158, 246) })
	addScript.Position = UDim2.new(1, -84, 0, 0)

	local secondary = UI.Frame(content, "LibrarySecondary", UDim2.new(1, 0, 0, 33), C.Main)
	secondary.BackgroundTransparency = 1
	secondary.LayoutOrder = 4
	local addFolder = UI.Button(secondary, "+ Create Folder", function()
		context.EnsureProject(function(active) promptCreate(context, active, "folder") end)
	end, { Size = UDim2.new(0, 118, 0, 30), Background = C.Card, Border = C.Border, TextSize = 11, HoverColor = C.CardRaised })
	local importButton = UI.Button(secondary, "Import Project…", function()
		Dialogs.Prompt(context.gui, "Import workspace", "Paste a JSON export created by Lunor Hub. Imports are validated before saving.", { Multiline = true, Placeholder = "Paste Lunor Hub JSON here…", ConfirmText = "Import" }, function(json)
			local response = context.Call("import-workspace", { json = json })
			if not response.ok then context.toast(response.error, "error") return false end
			context.toast("Workspace import completed.", "success")
			context.Refresh()
		end)
	end, { Size = UDim2.new(0, 130, 0, 30), Background = C.Card, Border = C.Border, TextSize = 11, HoverColor = C.CardRaised })
	importButton.Position = UDim2.new(0, 128, 0, 0)
	local exportButton = UI.Button(secondary, "Export Workspace", function()
		local response = context.Call("export-workspace", {})
		if not response.ok then context.toast(response.error, "error") return end
		Dialogs.Message(context.gui, "Workspace export", "Select and copy this JSON to keep an external backup.", { Text = response.json })
	end, { Size = UDim2.new(0, 132, 0, 30), Background = C.Card, Border = C.Border, TextSize = 11, HoverColor = C.CardRaised })
	exportButton.Position = UDim2.new(0, 268, 0, 0)

	local projectList = context.activeProjectId and (project and { project } or {}) or context.workspace.projects
	local shown = 0
	if context.selectedFolderId and project then
		local selected = Model.FindItem(project, context.selectedFolderId)
		if selected and selected.kind == "folder" then
			local folderCard = UI.Card(content, "▰  " .. selected.name, Model.FilePath(project, selected.id), UDim2.new(1, 0, 0, 82))
			folderCard.LayoutOrder = 5
			local up = UI.Button(folderCard, "Project root", function()
				context.selectedFolderId = nil
				context.Refresh()
			end, { Size = UDim2.new(0, 110, 0, 30), Background = C.Selected, Border = C.Border, TextSize = 10 })
			up.Position = UDim2.new(1, -128, 0, 17)
			local childArea = UI.Frame(content, "FolderContents", UDim2.new(1, 0, 0, 0), C.Main)
			childArea.AutomaticSize = Enum.AutomaticSize.Y
			childArea.BackgroundTransparency = 1
			childArea.LayoutOrder = 6
			UI.ApplyList(childArea, 7)
			shown = buildItems(childArea, project, selected.children, context, 0, string.lower(context.libraryQuery or ""), context.librarySort or "A–Z")
			if shown == 0 then UI.Empty(childArea, "Empty folder", "Add a file or create a nested folder here.") end
			local createChild = UI.Button(content, "+ Add to this folder", function()
				Dialogs.Choose(context.gui, "Add to " .. selected.name, "Choose what to create inside this folder.", {
					{ label = "New Luau file", value = "file" }, { label = "New folder", value = "folder" },
				}, function(kind) promptCreate(context, project, kind, selected.id) end)
			end, { Size = UDim2.new(0, 160, 0, 34), Background = C.Selected, Border = C.Border, TextSize = 11 })
			createChild.LayoutOrder = 7
			return
		end
	end

	local treeHeader = UI.Frame(content, "TreeHeader", UDim2.new(1, 0, 0, 28), C.Main)
	treeHeader.BackgroundTransparency = 1
	treeHeader.LayoutOrder = 5
	UI.Label(treeHeader, context.activeProjectId and "Project files" or "Workspace files", UDim2.new(1, -120, 1, 0), C.Secondary, Theme.Fonts.Medium, 11)
	local noProjects = #projectList == 0
	if noProjects then
		local empty = UI.Empty(content, "No project files yet", "Create a project first, or use a template to add a real editable script.")
		empty.LayoutOrder = 6
		local createProject = UI.Button(empty, "Create Project", function() context.CreateProject() end, { Size = UDim2.new(0, 130, 0, 32), Background = C.Accent, TextColor = Color3.new(1, 1, 1), TextSize = 11 })
		createProject.Position = UDim2.new(0, 14, 1, -42)
	else
		local tree = UI.Frame(content, "WorkspaceTree", UDim2.new(1, 0, 0, 0), C.Main)
		tree.AutomaticSize = Enum.AutomaticSize.Y
		tree.BackgroundTransparency = 1
		tree.LayoutOrder = 6
		UI.ApplyList(tree, 7)
		local orderState = { value = 0 }
		for _, entry in ipairs(projectList) do
			if not context.activeProjectId and #projectList > 1 then
				orderState.value += 1
				local header = UI.Frame(tree, "ProjectHeading", UDim2.new(1, 0, 0, 34), C.Main)
				header.BackgroundTransparency = 1
				header.LayoutOrder = orderState.value
				local heading = UI.Button(header, "▦   " .. entry.name, function()
					context.activeProjectId = entry.id
					context.Refresh()
				end, { Size = UDim2.new(1, 0, 1, 0), Background = C.Selected, Border = C.Border, TextXAlignment = Enum.TextXAlignment.Left, TextSize = 12 })
				local padding = Instance.new("UIPadding")
				padding.PaddingLeft = UDim.new(0, 10)
				padding.Parent = heading
			end
			local count = buildItems(tree, entry, entry.items, context, 0, string.lower(context.libraryQuery or ""), context.librarySort or "A–Z", orderState)
			shown += count
		end
		if shown == 0 then
			UI.Empty(tree, "No matching files", context.libraryQuery and "Try a different search term." or "Create a Luau file or folder to start this project.")
		end
	end
end

return Library
end,
["Pages.Editor"] = function(script, require)
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local UI = require(script.Parent.Parent.UI:WaitForChild("Components"))
local Dialogs = require(script.Parent.Parent.UI:WaitForChild("Dialogs"))
local Common = require(script.Parent:WaitForChild("Common"))
local Model = require(script.Parent.Parent:WaitForChild("Model"))
local Highlighter = require(script.Parent.Parent:WaitForChild("SyntaxHighlighter"))
local C = Theme.Palette

local Editor = {}

local function findOpenFile(context, fileId)
	local tab = context.openFileTabs[fileId]
	if not tab then return nil end
	local project = Common.Project(context.workspace, tab.projectId)
	local item = project and Model.FindItem(project, fileId)
	if not item or item.kind ~= "file" then
		context.openFileTabs[fileId] = nil
		return nil
	end
	tab.name = item.name
	if not tab.dirty then
		tab.content = item.content or ""
		tab.savedContent = tab.content
	end
	return tab, project, item
end

local function updateWorkspaceFile(context, projectId, fileId, content, updatedAt)
	local project = Common.Project(context.workspace, projectId)
	local item = project and Model.FindItem(project, fileId)
	if item then
		item.content = content
		item.updatedAt = updatedAt or os.time()
		project.updatedAt = item.updatedAt
	end
end

local saveTab
local scheduleAutosave

saveTab = function(context, tab, statusLabel)
	if not tab or not tab.dirty or tab.saving then return end
	local content = tab.content
	tab.saving = true
	if statusLabel and statusLabel.Parent then statusLabel.Text = "Saving…" end
	local response = context.Call("save-file", {
		projectId = tab.projectId,
		fileId = tab.fileId,
		content = content,
	})
	tab.saving = false
	if response.ok then
		tab.savedContent = content
		tab.dirty = tab.content ~= content
		tab.savedAt = response.updatedAt or os.time()
		updateWorkspaceFile(context, tab.projectId, tab.fileId, content, tab.savedAt)
		if statusLabel and statusLabel.Parent then
			if response.storageMode == "Local file" then
				statusLabel.Text = "Saved to local file"
			elseif response.storageMode == "DataStore" then
				statusLabel.Text = "Saved in server memory · syncing"
			else
				statusLabel.Text = "Session-only · not durable"
			end
		end
		if not tab.dirty and context.activeFileId == tab.fileId then
			if context.editorDirtyLabel and context.editorDirtyLabel.Parent then
				context.editorDirtyLabel.Text = "Saved"
				context.editorDirtyLabel.TextColor3 = C.Success
			end
			if context.editorTabLabel and context.editorTabLabel.Parent then context.editorTabLabel.Text = tab.name end
		end
		if tab.dirty then scheduleAutosave(context, tab, statusLabel) end
	else
		if statusLabel and statusLabel.Parent then statusLabel.Text = "Save request failed · unsaved" end
		context.toast(response.error, "error")
		tab.dirty = true
	end
end

scheduleAutosave = function(context, tab, statusLabel)
	tab.revision = (tab.revision or 0) + 1
	local revision = tab.revision
	if not context.autoSave then return end
	if statusLabel and statusLabel.Parent then statusLabel.Text = "Unsaved changes · auto-save pending" end
	task.delay(context.autosaveDelay, function()
		if tab.revision == revision and tab.dirty then
			saveTab(context, tab, statusLabel)
		end
	end)
end

local function treeRows(parent, items, context, depth, openFile, orderState)
	orderState = orderState or { value = 0 }
	for _, item in ipairs(items or {}) do
		orderState.value += 1
		local currentItem = item
		local row = UI.Frame(parent, "ExplorerRow", UDim2.new(1, 0, 0, 28), C.Editor)
		row.LayoutOrder = orderState.value
		local indent = math.min(depth, 6) * 12
		local label = currentItem.name
		local button = UI.Button(row, label, function()
			if currentItem.kind == "folder" then
				context.expandedFolders[currentItem.id] = not context.expandedFolders[currentItem.id]
				context.router:Refresh()
			else
				openFile(currentItem.id)
			end
		end, { Size = UDim2.new(1, -indent, 1, 0), Background = C.Editor, TextColor = currentItem.kind == "folder" and C.Secondary or C.Code, Font = currentItem.kind == "file" and Theme.Fonts.Code or Theme.Fonts.UI, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Corner = 5, HoverColor = C.Selected })
		button.Position = UDim2.new(0, indent, 0, 0)
		local icon = UI.Icon(button, currentItem.kind == "folder" and "folder" or "file-text", UDim2.new(0, 6, 0.5, 0), UDim2.new(0, 14, 0, 14), currentItem.kind == "folder" and C.Secondary or C.Accent)
		icon.AnchorPoint = Vector2.new(0, 0.5)
		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, 27)
		padding.Parent = button
		if currentItem.kind == "folder" and context.expandedFolders[currentItem.id] then
			treeRows(parent, currentItem.children, context, depth + 1, openFile, orderState)
		end
	end
end

local function renderCode(editor, tab, context)
	for _, child in ipairs(editor:GetChildren()) do
		if not child:IsA("UICorner") and not child:IsA("UIStroke") then child:Destroy() end
	end
	local gutterWidth = context.showLineNumbers and 48 or 8
	local gutter = UI.Frame(editor, "LineNumberGutter", UDim2.new(0, gutterWidth, 1, 0), C.Editor)
	gutter.ClipsDescendants = true
	gutter.Visible = context.showLineNumbers
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "CodeViewport"
	scroll.Position = UDim2.new(0, gutterWidth, 0, 0)
	scroll.Size = UDim2.new(1, -gutterWidth, 1, 0)
	scroll.BackgroundColor3 = C.Editor
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 5
	scroll.ScrollBarImageColor3 = C.Muted
	scroll.ScrollingDirection = Enum.ScrollingDirection.XY
	scroll.CanvasSize = UDim2.new()
	scroll.Parent = editor

	local numbers = UI.Label(gutter, "", UDim2.new(1, -7, 0, 500), C.Muted, Theme.Fonts.Code, context.fontSize)
	numbers.Name = "LineNumbers"
	numbers.Position = UDim2.new(0, 0, 0, 12)
	numbers.TextXAlignment = Enum.TextXAlignment.Right
	numbers.TextYAlignment = Enum.TextYAlignment.Top
	numbers.TextWrapped = false
	local highlighted = UI.Label(scroll, "", UDim2.new(1, -22, 0, 500), C.Code, Theme.Fonts.Code, context.fontSize)
	highlighted.Name = "HighlightedCode"
	highlighted.Position = UDim2.new(0, 10, 0, 12)
	highlighted.TextYAlignment = Enum.TextYAlignment.Top
	highlighted.TextXAlignment = Enum.TextXAlignment.Left
	highlighted.TextWrapped = context.editorWordWrap
	highlighted.RichText = true
	highlighted.Active = false
	local input = Instance.new("TextBox")
	input.Name = "CodeInput"
	input.ClearTextOnFocus = false
	input.MultiLine = true
	input.Text = tab.content or ""
	input.TextColor3 = C.Code
	input.TextTransparency = 1
	input.CursorColor3 = C.Accent
	input.SelectionColor3 = Color3.fromRGB(54, 86, 119)
	input.BackgroundTransparency = 1
	input.BorderSizePixel = 0
	input.Font = Theme.Fonts.Code
	input.TextSize = context.fontSize
	input.TextXAlignment = Enum.TextXAlignment.Left
	input.TextYAlignment = Enum.TextYAlignment.Top
	input.TextWrapped = context.editorWordWrap
	input.Size = UDim2.new(1, -22, 0, 500)
	input.Position = UDim2.new(0, 10, 0, 12)
	input.ZIndex = highlighted.ZIndex + 1
	input.Parent = scroll

	local function updateCanvas(keepAtBottom)
		local source = input.Text
		local lineList = string.split(source, "\n")
		local charWidth = math.max(5, context.fontSize * 0.61)
		local visibleChars = math.max(20, math.floor((scroll.AbsoluteSize.X - 32) / charWidth))
		local visualLines = 0
		local longest = 0
		for _, line in ipairs(lineList) do
			visualLines += context.editorWordWrap and math.max(1, math.ceil(#line / visibleChars)) or 1
			longest = math.max(longest, #line)
		end
		local lineHeight = context.fontSize + 7
		local contentHeight = math.max(500, visualLines * lineHeight + 28)
		local contentWidth = context.editorWordWrap and scroll.AbsoluteSize.X or math.max(scroll.AbsoluteSize.X, longest * charWidth + 24)
		local codeWidth = math.max(100, contentWidth - 22)
		local codeSize = UDim2.new(0, codeWidth, 0, contentHeight - 12)
		numbers.Size = UDim2.new(1, -7, 0, contentHeight - 12)
		numbers.TextSize = context.fontSize
		local lineNumbers = table.create(#lineList)
		for index = 1, #lineList do lineNumbers[index] = tostring(index) end
		numbers.Text = table.concat(lineNumbers, "\n")
		highlighted.Size = codeSize
		highlighted.TextSize = context.fontSize
		highlighted.Text = Highlighter.Highlight(source)
		input.Size = codeSize
		input.TextSize = context.fontSize
		scroll.CanvasSize = UDim2.new(0, contentWidth, 0, contentHeight)
		if keepAtBottom then
			task.defer(function()
				if scroll.Parent and input.CursorPosition >= #input.Text then
					scroll.CanvasPosition = Vector2.new(scroll.CanvasPosition.X, math.max(0, contentHeight - scroll.AbsoluteSize.Y))
				end
			end)
		end
	end

	scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		numbers.Position = UDim2.new(0, 0, 0, 12 - scroll.CanvasPosition.Y)
	end)
	scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		updateCanvas(false)
	end)
	updateCanvas(false)
	input:GetPropertyChangedSignal("Text"):Connect(function()
		tab.content = input.Text
		tab.dirty = tab.content ~= tab.savedContent
		updateCanvas(true)
		context.activeEditorText = input
		if context.editorTabLabel and context.editorTabLabel.Parent then
			context.editorTabLabel.Text = (tab.dirty and "● " or "") .. tab.name
		end
		scheduleAutosave(context, tab, context.editorStatus)
		if context.editorDirtyLabel and context.editorDirtyLabel.Parent then
			context.editorDirtyLabel.Text = tab.dirty and "● Unsaved" or "Saved"
			context.editorDirtyLabel.TextColor3 = tab.dirty and C.Warning or C.Success
		end
	end)
	ContextActionService:BindActionAtPriority("LunorHubTabIndent", function(_, inputState)
		if inputState ~= Enum.UserInputState.Begin or not input:IsFocused() then
			return Enum.ContextActionResult.Pass
		end
		local cursor = input.CursorPosition
		if cursor < 1 then cursor = #input.Text + 1 end
		input.Text = input.Text:sub(1, cursor - 1) .. "\t" .. input.Text:sub(cursor)
		input.CursorPosition = cursor + 1
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Tab)
	input.Destroying:Connect(function()
		ContextActionService:UnbindAction("LunorHubTabIndent")
	end)
	context.activeEditorText = input
	return input
end

local function findInEditor(context, tab, input)
	Dialogs.Prompt(context.gui, "Find in file", "Searches the currently open file using a literal match.", { Placeholder = "Text to find", ConfirmText = "Find" }, function(term)
		if term == "" then return false end
		local startAt = string.find(input.Text, term, math.max(1, (input.CursorPosition or 1)), true) or string.find(input.Text, term, 1, true)
		if not startAt then
			context.toast("No matching text in this file.", "info")
			return
		end
		input:CaptureFocus()
		input.SelectionStart = startAt
		input.CursorPosition = startAt + #term
	end)
end

local function replaceInEditor(context, input)
	Dialogs.Prompt(context.gui, "Replace text", "Enter the exact text to find in this file.", { Placeholder = "Find literal text", ConfirmText = "Next" }, function(term)
		if term == "" then return false end
		Dialogs.Prompt(context.gui, "Replace text", "Enter replacement text. Replace all literal matches in this file.", { Placeholder = "Replacement text" }, function(replacement)
			local source = input.Text
			local output, count, cursor = {}, 0, 1
			while true do
				local first, last = string.find(source, term, cursor, true)
				if not first then break end
				table.insert(output, source:sub(cursor, first - 1))
				table.insert(output, replacement)
				cursor = last + 1
				count += 1
			end
			if count == 0 then
				context.toast("No matching text in this file.", "info")
			else
				table.insert(output, source:sub(cursor))
				input.Text = table.concat(output)
				context.toast("Replaced " .. count .. " occurrence(s).", "success")
			end
		end)
	end)
end

function Editor.Render(parent, context)
	context.editorTabLabel = nil
	local header = UI.Label(parent, "Code Editor", UDim2.new(1, -40, 0, 26), C.Primary, Theme.Fonts.Bold, 20)
	header.Position = UDim2.new(0, 20, 0, 16)
	local subtitle = UI.Label(parent, "Edit files locally in the workspace; changes auto-save to Roblox DataStore.", UDim2.new(1, -40, 0, 18), C.Secondary, Theme.Fonts.UI, 11)
	subtitle.Position = UDim2.new(0, 20, 0, 46)
	local shell = UI.Frame(parent, "EditorShell", UDim2.new(1, -40, 1, -92), C.Card, UDim2.new(0, 20, 0, 76))
	UI.Corner(shell, 10)
	UI.Stroke(shell, C.Border)
	local project = Common.Project(context.workspace, context.activeProjectId)
	local explorer = UI.Frame(shell, "FileExplorer", UDim2.new(0, 210, 1, 0), C.Card)
	explorer.ClipsDescendants = true
	local explorerTitle = UI.Label(explorer, project and project.name or "No project", UDim2.new(1, -18, 0, 20), C.Primary, Theme.Fonts.Medium, 12)
	explorerTitle.Position = UDim2.new(0, 12, 0, 12)
	local switchProject = UI.Button(explorer, "Switch project", function()
		local choices = {}
		for _, entry in ipairs(context.workspace.projects or {}) do table.insert(choices, { label = entry.name, value = entry.id }) end
		if #choices == 0 then context.CreateProject() else
			Dialogs.Choose(context.gui, "Choose project", "Select a file tree for the editor explorer.", choices, function(id)
				context.activeProjectId = id
				context.router:Refresh()
			end)
		end
	end, { Size = UDim2.new(1, -24, 0, 28), Background = C.Selected, Border = C.Border, TextSize = 10 })
	switchProject.Position = UDim2.new(0, 12, 0, 39)
	local explorerLine = UI.Frame(explorer, "ExplorerDivider", UDim2.new(1, -20, 0, 1), C.Border)
	explorerLine.Position = UDim2.new(0, 10, 0, 77)
	local explorerScroll = Instance.new("ScrollingFrame")
	explorerScroll.Name = "FileTree"
	explorerScroll.Position = UDim2.new(0, 8, 0, 86)
	explorerScroll.Size = UDim2.new(1, -16, 1, -94)
	explorerScroll.BackgroundTransparency = 1
	explorerScroll.BorderSizePixel = 0
	explorerScroll.ScrollBarThickness = 3
	explorerScroll.ScrollBarImageColor3 = C.Muted
	explorerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	explorerScroll.CanvasSize = UDim2.new()
	explorerScroll.Parent = explorer
	local explorerLayout = Instance.new("UIListLayout")
	explorerLayout.Padding = UDim.new(0, 3)
	explorerLayout.Parent = explorerScroll
	if project then
		treeRows(explorerScroll, project.items, context, 0, function(fileId) context.OpenFile(project.id, fileId) end)
	else
		local empty = UI.Label(explorerScroll, "Create or select a project.", UDim2.new(1, -8, 0, 38), C.Muted, Theme.Fonts.UI, 10)
		empty.TextWrapped = true
	end

	local work = UI.Frame(shell, "EditorWorkArea", UDim2.new(1, -211, 1, 0), C.Editor, UDim2.new(0, 211, 0, 0))
	local tabsBar = Instance.new("ScrollingFrame")
	tabsBar.Name = "OpenFileTabs"
	tabsBar.Size = UDim2.new(1, 0, 0, 40)
	tabsBar.BackgroundColor3 = C.Main
	tabsBar.BorderSizePixel = 0
	tabsBar.ScrollBarThickness = 2
	tabsBar.ScrollingDirection = Enum.ScrollingDirection.X
	tabsBar.AutomaticCanvasSize = Enum.AutomaticSize.X
	tabsBar.CanvasSize = UDim2.new()
	tabsBar.Parent = work
	local tabsLayout = Instance.new("UIListLayout")
	tabsLayout.FillDirection = Enum.FillDirection.Horizontal
	tabsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	tabsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	tabsLayout.Padding = UDim.new(0, 3)
	tabsLayout.Parent = tabsBar
	local openIds = {}
	for fileId in pairs(context.openFileTabs) do
		local tab, tabProject = findOpenFile(context, fileId)
		if tab then table.insert(openIds, fileId) end
	end
	table.sort(openIds, function(a, b) return context.openFileTabs[a].name < context.openFileTabs[b].name end)
	for index, fileId in ipairs(openIds) do
		local currentFileId = fileId
		local tab = context.openFileTabs[currentFileId]
		local currentTab = tab
		local active = context.activeFileId == currentFileId
		local tabFrame = UI.Frame(tabsBar, "OpenTab", UDim2.new(0, math.clamp(#tab.name * 8 + 54, 116, 220), 0, 38), active and C.Editor or C.Main)
		tabFrame.LayoutOrder = index
		UI.Corner(tabFrame, 5)
		if active then UI.Stroke(tabFrame, C.Border) end
		local button = UI.Button(tabFrame, (tab.dirty and "● " or "") .. tab.name, function()
			local current = findOpenFile(context, currentFileId)
			if not current then return end
			context.activeFileId = currentFileId
			context.router:Refresh()
		end, { Size = UDim2.new(1, -30, 1, 0), Background = active and C.Editor or C.Main, TextColor = active and C.Primary or C.Secondary, TextXAlignment = Enum.TextXAlignment.Left, TextSize = 10, Corner = 5, HoverColor = C.Selected })
		if active then context.editorTabLabel = button end
		local tabPadding = Instance.new("UIPadding")
		tabPadding.PaddingLeft = UDim.new(0, 9)
		tabPadding.Parent = button
		local close = UI.Button(tabFrame, "×", function()
			if currentTab.saving then
				context.toast("Wait for the current save request to finish before closing this tab.", "info")
				return
			end
			local function removeTab()
				currentTab.revision = (currentTab.revision or 0) + 1
				currentTab.dirty = false
				context.openFileTabs[currentFileId] = nil
				if context.activeFileId == currentFileId then
					context.activeFileId = openIds[index + 1] or openIds[index - 1]
				end
				context.router:Refresh()
			end
			if currentTab.dirty then
				Dialogs.Confirm(context.gui, "Close unsaved file?", "This tab has unsaved changes. Close it without saving?", "Discard", removeTab, true)
			else
				removeTab()
			end
		end, { Size = UDim2.new(0, 26, 0, 26), Background = active and C.Editor or C.Main, TextColor = C.Secondary, TextSize = 15, Corner = 5 })
		close.Position = UDim2.new(1, -28, 0.5, -13)
	end

	local toolbar = UI.Frame(work, "EditorToolbar", UDim2.new(1, 0, 0, 40), C.Card, UDim2.new(0, 0, 0, 40))
	local selected = context.activeFileId and context.openFileTabs[context.activeFileId]
	local selectedTab, selectedProject, selectedItem
	if selected then selectedTab, selectedProject, selectedItem = findOpenFile(context, context.activeFileId) end
	local input, statusLabel, dirtyLabel
	if selectedTab then
		local save = UI.Button(toolbar, "Save", function() saveTab(context, selectedTab, statusLabel) end, { Size = UDim2.new(0, 62, 0, 28), Background = C.Selected, Border = C.Border, TextSize = 10 })
		save.Position = UDim2.new(0, 10, 0, 6)
		local find = UI.Button(toolbar, "Find", function() findInEditor(context, selectedTab, input) end, { Size = UDim2.new(0, 58, 0, 28), Background = C.Selected, Border = C.Border, TextSize = 10 })
		find.Position = UDim2.new(0, 80, 0, 6)
		local replace = UI.Button(toolbar, "Replace", function() replaceInEditor(context, input) end, { Size = UDim2.new(0, 68, 0, 28), Background = C.Selected, Border = C.Border, TextSize = 10 })
		replace.Position = UDim2.new(0, 146, 0, 6)
		statusLabel = UI.Label(toolbar, "", UDim2.new(0, 160, 1, 0), C.Secondary, Theme.Fonts.UI, 9)
		statusLabel.Position = UDim2.new(1, -286, 0, 0)
		dirtyLabel = UI.Label(toolbar, selectedTab.dirty and "● Unsaved" or "Saved", UDim2.new(0, 90, 1, 0), selectedTab.dirty and C.Warning or C.Success, Theme.Fonts.Medium, 9)
		dirtyLabel.Position = UDim2.new(1, -102, 0, 0)
		context.editorStatus = statusLabel
		context.editorDirtyLabel = dirtyLabel
		local editor = UI.Frame(work, "CodeEditor", UDim2.new(1, 0, 1, -80), C.Editor, UDim2.new(0, 0, 0, 80))
		UI.Stroke(editor, C.Border, 0.35)
		input = renderCode(editor, selectedTab, context)
		input.Focused:Connect(function()
			if statusLabel.Parent then statusLabel.Text = "Editing " .. selectedTab.name end
		end)
		local inputConnection
		inputConnection = UserInputService.InputBegan:Connect(function(inputObject)
			if not input:IsFocused() then return end
			local control = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
			if control and inputObject.KeyCode == Enum.KeyCode.S then
				saveTab(context, selectedTab, statusLabel)
			elseif control and inputObject.KeyCode == Enum.KeyCode.F then
				findInEditor(context, selectedTab, input)
			end
		end)
		input.Destroying:Connect(function() inputConnection:Disconnect() end)
	else
		local blank = UI.Frame(work, "EditorEmpty", UDim2.new(1, 0, 1, -80), C.Editor, UDim2.new(0, 0, 0, 80))
		UI.Label(blank, "Open a file to start editing", UDim2.new(1, -40, 0, 28), C.Primary, Theme.Fonts.Medium, 16).Position = UDim2.new(0, 20, 0, 22)
		local storageDescription = context.storageMode == "Local file" and "In local-only mode, files save to the runtime's local workspace file." or (context.storageMode == "DataStore" and "Files save to Roblox DataStore through the server." or "Without a storage API, edits remain in client memory for this session.")
		local message = UI.Label(blank, "Select a file in the explorer or create a script from the Script Library.\n" .. storageDescription, UDim2.new(1, -40, 0, 54), C.Secondary, Theme.Fonts.UI, 11)
		message.Position = UDim2.new(0, 20, 0, 58)
		message.TextWrapped = true
		message.TextYAlignment = Enum.TextYAlignment.Top
	end
end

return Editor
end,
["Pages.Analytics"] = function(script, require)
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local UI = require(script.Parent.Parent.UI:WaitForChild("Components"))
local Common = require(script.Parent:WaitForChild("Common"))
local Model = require(script.Parent.Parent:WaitForChild("Model"))
local C = Theme.Palette

local Analytics = {}

local function extension(name)
	return string.match(name or "", "%.([^%.]+)$") or "no extension"
end

function Analytics.Render(parent, context)
	local content = Common.Begin(parent, "Reports & analytics", "Counts and activity are calculated from your current saved workspace.")
	local stats = Model.Count(context.workspace)
	local recent = Model.RecentFiles(context.workspace, 8)
	local metrics = UI.Frame(content, "Metrics", UDim2.new(1, 0, 0, 204), C.Main)
	metrics.BackgroundTransparency = 1
	metrics.LayoutOrder = 3
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.5, -8, 0, 96)
	grid.CellPadding = UDim2.new(0, 12, 0, 12)
	grid.Parent = metrics
	Common.StatCard(metrics, "Projects", stats.projects, "In this workspace")
	Common.StatCard(metrics, "Scripts & files", stats.files, "Actual saved files")
	Common.StatCard(metrics, "Folders", stats.folders, "Across all projects")
	Common.StatCard(metrics, "Recently edited", #recent, "Most recent 8 files")

	local typesSection = Common.Section(content, "File types", "Derived from file names in your projects.")
	typesSection.LayoutOrder = 4
	local list = UI.Frame(typesSection, "FileTypes", UDim2.new(1, 0, 0, 0), C.Main)
	list.AutomaticSize = Enum.AutomaticSize.Y
	list.Position = UDim2.new(0, 0, 0, 58)
	list.BackgroundTransparency = 1
	UI.ApplyList(list, 7)
	local extensions = {}
	for _, project in ipairs(context.workspace.projects or {}) do
		for _, file in ipairs(Model.Flatten(project)) do
			if file.kind == "file" then
				local ext = extension(file.name)
				extensions[ext] = (extensions[ext] or 0) + 1
			end
		end
	end
	local extNames = {}
	for name in pairs(extensions) do table.insert(extNames, name) end
	table.sort(extNames)
	if #extNames == 0 then
		UI.Empty(list, "No file data yet", "Create files to see an accurate type breakdown.")
	else
		for _, ext in ipairs(extNames) do
			Common.CardRow(list, "." .. ext, "Workspace file extension", tostring(extensions[ext]), nil)
		end
	end

	local activitySection = Common.Section(content, "Recent activity", "Ordered by the last edit recorded on each file.")
	activitySection.LayoutOrder = 5
	local activity = UI.Frame(activitySection, "Activity", UDim2.new(1, 0, 0, 0), C.Main)
	activity.AutomaticSize = Enum.AutomaticSize.Y
	activity.Position = UDim2.new(0, 0, 0, 58)
	activity.BackgroundTransparency = 1
	UI.ApplyList(activity, 7)
	if #recent == 0 then
		UI.Empty(activity, "No recent edits", "Saved file activity will show up here.")
	else
		for _, file in ipairs(recent) do
			Common.CardRow(activity, file.name, file.projectName .. "  ·  " .. file.path, Common.FormatTime(file.updatedAt), function()
				context.OpenFile(file.projectId, file.id)
			end)
		end
	end
end

return Analytics
end,
["Pages.Templates"] = function(script, require)
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local UI = require(script.Parent.Parent.UI:WaitForChild("Components"))
local Dialogs = require(script.Parent.Parent.UI:WaitForChild("Dialogs"))
local Common = require(script.Parent:WaitForChild("Common"))
local C = Theme.Palette
local Templates = require(script.Parent.Parent:WaitForChild("Templates"))

local TemplatesPage = {}

local function createTemplate(context, template, projectId)
	local response = context.Call("create-template", { templateId = template.Id, projectId = projectId })
	if not response.ok then
		context.toast(response.error, "error")
		return
	end
	context.activeProjectId = response.projectId
	context.toast(template.Name .. " added as an editable file.", "success")
	context.RefreshSidebar()
	context.OpenFile(response.projectId, response.fileId)
end

local function chooseProject(context, template)
	local choices = {}
	for _, project in ipairs(context.workspace.projects or {}) do
		table.insert(choices, { label = project.name, value = project.id })
	end
	table.insert(choices, { label = "Create a new project for this template", value = "__new__" })
	Dialogs.Choose(context.gui, "Add " .. template.Name, "Choose where the template's real file should be created.", choices, function(projectId)
		if projectId == "__new__" then
			Dialogs.Prompt(context.gui, "New template project", "This creates a new project containing the selected template file.", { Initial = template.Name .. " Project", Placeholder = "Project name", ConfirmText = "Create and add" }, function(name)
				local response = context.Call("create-project", { name = name })
				if not response.ok then context.toast(response.error, "error") return false end
				createTemplate(context, template, response.projectId)
			end)
		else
			createTemplate(context, template, projectId)
		end
	end)
end

local function templateCard(parent, template, context)
	local card = UI.Frame(parent, "TemplateCard", UDim2.new(0.333, -9, 0, 190), C.Card)
	UI.Corner(card, 11)
	UI.Stroke(card, C.Border)
	local icon = UI.Frame(card, "TemplateIcon", UDim2.new(0, 34, 0, 34), C.Editor, UDim2.new(0, 14, 0, 14))
	UI.Corner(icon, 8)
	local codeGlyph = UI.Icon(icon, "file-text", UDim2.new(0.5, 0, 0.5, 0), UDim2.new(0, 18, 0, 18), C.Accent)
	codeGlyph.AnchorPoint = Vector2.new(0.5, 0.5)
	local name = UI.Label(card, template.Name, UDim2.new(1, -64, 0, 22), C.Primary, Theme.Fonts.Medium, 13)
	name.Position = UDim2.new(0, 58, 0, 20)
	local category = UI.Label(card, template.Category, UDim2.new(1, -28, 0, 16), C.Accent, Theme.Fonts.Medium, 10)
	category.Position = UDim2.new(0, 14, 0, 58)
	local desc = UI.Label(card, template.Description, UDim2.new(1, -28, 0, 40), C.Secondary, Theme.Fonts.UI, 11)
	desc.Position = UDim2.new(0, 14, 0, 80)
	desc.TextWrapped = true
	desc.TextYAlignment = Enum.TextYAlignment.Top
	local file = UI.Label(card, template.FileName, UDim2.new(1, -28, 0, 18), C.Muted, Theme.Fonts.Code, 10)
	file.Position = UDim2.new(0, 14, 0, 126)
	local use = UI.Button(card, "Use template", function()
		if context.activeProjectId then
			createTemplate(context, template, context.activeProjectId)
		else
			chooseProject(context, template)
		end
	end, { Size = UDim2.new(1, -28, 0, 32), Background = C.Selected, Border = C.Border, TextSize = 11, HoverColor = C.CardRaised })
	use.Position = UDim2.new(0, 14, 1, -44)
	return card
end

function TemplatesPage.Render(parent, context)
	local content = Common.Begin(parent, "Templates", "Start from a maintained template, then edit the file in Lunor's editor.")
	local note = UI.Frame(content, "TemplateNote", UDim2.new(1, 0, 0, 54), C.AccentSoft)
	note.LayoutOrder = 3
	UI.Corner(note, 9)
	local noteText = UI.Label(note, "Templates create real files in the selected project. No file is added until you choose a template.", UDim2.new(1, -28, 1, -16), C.Primary, Theme.Fonts.UI, 11)
	noteText.Position = UDim2.new(0, 14, 0, 8)
	noteText.TextWrapped = true
	local gridFrame = UI.Frame(content, "TemplateGrid", UDim2.new(1, 0, 0, 0), C.Main)
	gridFrame.AutomaticSize = Enum.AutomaticSize.Y
	gridFrame.BackgroundTransparency = 1
	gridFrame.LayoutOrder = 4
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.5, -8, 0, 190)
	grid.CellPadding = UDim2.new(0, 12, 0, 12)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = gridFrame
	for _, template in ipairs(Templates.GetAll()) do
		templateCard(gridFrame, template, context)
	end
end

return TemplatesPage
end,
["Pages.Projects"] = function(script, require)
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local UI = require(script.Parent.Parent.UI:WaitForChild("Components"))
local Dialogs = require(script.Parent.Parent.UI:WaitForChild("Dialogs"))
local Common = require(script.Parent:WaitForChild("Common"))
local Model = require(script.Parent.Parent:WaitForChild("Model"))
local C = Theme.Palette

local Projects = {}

local function exportProject(context, project)
	local response = context.Call("export-project", { projectId = project.id })
	if not response.ok then
		context.toast(response.error, "error")
		return
	end
	Dialogs.Message(context.gui, project.name .. " export", "Select and copy this JSON to keep an external project backup.", { Text = response.json })
end

local function importWorkspace(context)
	Dialogs.Prompt(context.gui, "Import projects", "Paste an export produced by Lunor Hub. Imported data is validated before it is added.", {
		Multiline = true,
		Placeholder = "Paste JSON export…",
		ConfirmText = "Import",
	}, function(json)
		local response = context.Call("import-workspace", { json = json })
		if not response.ok then context.toast(response.error, "error") return false end
		context.toast("Projects imported.", "success")
		context.Refresh()
	end)
end

local function projectCard(parent, project, context)
	local card = UI.Frame(parent, "ProjectCard", UDim2.new(0.5, -7, 0, 186), C.Card)
	UI.Corner(card, 11)
	UI.Stroke(card, C.Border)
	local icon = UI.Frame(card, "ProjectIcon", UDim2.new(0, 36, 0, 36), C.Editor, UDim2.new(0, 14, 0, 14))
	UI.Corner(icon, 8)
	local glyph = UI.Icon(icon, "layout-grid", UDim2.new(0.5, 0, 0.5, 0), UDim2.new(0, 18, 0, 18), C.Accent)
	glyph.AnchorPoint = Vector2.new(0.5, 0.5)
	local title = UI.Label(card, project.name, UDim2.new(1, -66, 0, 22), C.Primary, Theme.Fonts.Medium, 14)
	title.Position = UDim2.new(0, 60, 0, 14)
	local count = Model.Count({ projects = { project } })
	local details = UI.Label(card, string.format("%d files  ·  %d folders", count.files, count.folders), UDim2.new(1, -28, 0, 18), C.Secondary, Theme.Fonts.UI, 11)
	details.Position = UDim2.new(0, 14, 0, 62)
	local updated = UI.Label(card, "Updated " .. Common.FormatTime(project.updatedAt), UDim2.new(1, -28, 0, 16), C.Muted, Theme.Fonts.UI, 10)
	updated.Position = UDim2.new(0, 14, 0, 84)
	local open = UI.Button(card, "Open project", function()
		context.activeProjectId = project.id
		context.selectedFolderId = nil
		context.Navigate("Library")
	end, { Size = UDim2.new(0, 120, 0, 32), Background = C.Accent, TextColor = Color3.new(1, 1, 1), TextSize = 11, HoverColor = Color3.fromRGB(93, 158, 246) })
	open.Position = UDim2.new(0, 14, 1, -45)
	local menu = UI.Button(card, "Manage", function()
		Dialogs.Choose(context.gui, project.name, "Project actions affect only this workspace.", {
			{ label = "Rename project", value = "rename" },
			{ label = "Duplicate project", value = "duplicate" },
			{ label = "Export project JSON", value = "export" },
			{ label = "Delete project", value = "delete" },
		}, function(action)
			if action == "rename" then
				Dialogs.Prompt(context.gui, "Rename project", "Choose a new project name.", { Initial = project.name, Placeholder = "Project name", ConfirmText = "Save" }, function(name)
					if name == "" then return false end
					local response = context.Call("rename-project", { projectId = project.id, name = name })
					if not response.ok then context.toast(response.error, "error") return false end
					context.Refresh()
				end)
			elseif action == "duplicate" then
				local response = context.Call("duplicate-project", { projectId = project.id })
				if not response.ok then context.toast(response.error, "error") return end
				context.toast("Project duplicated with new file IDs.", "success")
				context.Refresh()
			elseif action == "export" then
				exportProject(context, project)
			elseif action == "delete" then
				Dialogs.Confirm(context.gui, "Delete " .. project.name .. "?", "This removes this project and every file in it from the saved workspace.", "Delete", function()
					local response = context.Call("delete-project", { projectId = project.id })
					if not response.ok then context.toast(response.error, "error") return end
					if context.activeProjectId == project.id then context.activeProjectId = response.workspace.projects[1] and response.workspace.projects[1].id or nil end
					context.toast("Project deleted.", "success")
					context.Refresh()
				end, true)
			end
		end)
	end, { Size = UDim2.new(0, 90, 0, 32), Background = C.Selected, Border = C.Border, TextSize = 11, HoverColor = C.CardRaised })
	menu.Position = UDim2.new(1, -104, 1, -45)
	return card
end

function Projects.Render(parent, context)
	local content = Common.Begin(parent, "Projects", "Keep independent Roblox projects organized and portable.")
	local actions = UI.Frame(content, "ProjectActions", UDim2.new(1, 0, 0, 38), C.Main)
	actions.BackgroundTransparency = 1
	actions.LayoutOrder = 3
	local create = UI.Button(actions, "+  Create Project", function() context.CreateProject() end, {
		Size = UDim2.new(0, 142, 0, 36), Background = C.Accent, TextColor = Color3.new(1, 1, 1), TextSize = 11,
	})
	local import = UI.Button(actions, "Import JSON…", function() importWorkspace(context) end, {
		Size = UDim2.new(0, 128, 0, 36), Background = C.Card, Border = C.Border, TextSize = 11,
	})
	import.Position = UDim2.new(0, 152, 0, 0)
	local projectGrid = UI.Frame(content, "ProjectGrid", UDim2.new(1, 0, 0, 0), C.Main)
	projectGrid.AutomaticSize = Enum.AutomaticSize.Y
	projectGrid.BackgroundTransparency = 1
	projectGrid.LayoutOrder = 4
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.5, -7, 0, 186)
	grid.CellPadding = UDim2.new(0, 14, 0, 14)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = projectGrid
	if #(context.workspace.projects or {}) == 0 then
		grid.CellSize = UDim2.new(1, 0, 0, 116)
		local empty = UI.Empty(projectGrid, "No projects yet", "Create a project to get a separate, persistent tree of folders and editable scripts.")
		empty.Size = UDim2.new(1, 0, 0, 116)
		local start = UI.Button(empty, "Create your first project", function() context.CreateProject() end, { Size = UDim2.new(0, 164, 0, 32), Background = C.Accent, TextColor = Color3.new(1, 1, 1), TextSize = 11 })
		start.Position = UDim2.new(0, 14, 1, -42)
	else
		local projects = table.clone(context.workspace.projects)
		table.sort(projects, function(a, b) return (a.updatedAt or 0) > (b.updatedAt or 0) end)
		for _, project in ipairs(projects) do projectCard(projectGrid, project, context) end
	end
end

return Projects
end,
["Pages.Integrations"] = function(script, require)
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local UI = require(script.Parent.Parent.UI:WaitForChild("Components"))
local Dialogs = require(script.Parent.Parent.UI:WaitForChild("Dialogs"))
local Common = require(script.Parent:WaitForChild("Common"))
local C = Theme.Palette

local Integrations = {}

function Integrations.Render(parent, context)
	local content = Common.Begin(parent, "Integrations", "Connect Lunor to Roblox's supported storage and portable project formats.")
	local isDataStore = context.storageMode == "DataStore"
	local isLocalFile = context.storageMode == "Local file"
	local cardTitle = isLocalFile and "Local file storage" or (isDataStore and "Roblox DataStore" or "Session memory")
	local cardSubtitle = isLocalFile and "Executor local-file APIs are available." or (isDataStore and "Roblox persistent storage is available." or "No persistent storage API is available.")
	local dataCard = UI.Card(content, cardTitle, cardSubtitle, UDim2.new(1, 0, 0, 152))
	dataCard.LayoutOrder = 3
	local statusText = context.persistent and "●  Connected" or "●  Not available"
	local status = UI.Label(dataCard, statusText, UDim2.new(0, 180, 0, 22), context.persistent and C.Success or C.Warning, Theme.Fonts.Medium, 12)
	status.Position = UDim2.new(0, 18, 0, 79)
	local detailText = isLocalFile
		and "Workspace JSON is written through local file APIs provided by the runtime. It is stored on this device, not in Roblox DataStore or on a server."
		or (isDataStore
			and "Roblox DataStore is server-side. Enable Studio API access for Studio testing; live experiences must be published and allowed to use DataStores."
			or (context.storageMode == "Memory only" and "Changes are held in server memory only and will be lost when this server session ends."
				or "Changes are held in client memory only and will be lost when this client session ends."))
	local details = UI.Label(dataCard, detailText, UDim2.new(1, -36, 0, 40), C.Secondary, Theme.Fonts.UI, 11)
	details.Position = UDim2.new(0, 18, 0, 104)
	details.TextWrapped = true
	details.TextYAlignment = Enum.TextYAlignment.Top

	local backup = UI.Card(content, "Portable backups", "Import and export use Lunor Hub's versioned JSON format.", UDim2.new(1, 0, 0, 118))
	backup.LayoutOrder = 4
	local exportButton = UI.Button(backup, "Export workspace", function()
		local result = context.Call("export-workspace", {})
		if not result.ok then context.toast(result.error, "error") return end
		Dialogs.Message(context.gui, "Workspace backup", "Copy this JSON and keep it somewhere safe.", { Text = result.json })
	end, { Size = UDim2.new(0, 138, 0, 32), Background = C.Selected, Border = C.Border, TextSize = 11 })
	exportButton.Position = UDim2.new(0, 18, 0, 80)
	local import = UI.Button(backup, "Import workspace", function()
		context.Navigate("Library")
		context.toast("Use Import Project in the Script Library to paste a Lunor JSON backup.", "info")
	end, { Size = UDim2.new(0, 138, 0, 32), Background = C.Selected, Border = C.Border, TextSize = 11 })
	import.Position = UDim2.new(0, 166, 0, 80)

	local note = UI.Card(content, "External services", nil, UDim2.new(1, 0, 0, 104))
	note.LayoutOrder = 5
	UI.Label(note, "There are no fake integrations or payment providers in this build. Additional services can be added through server-side modules and explicitly configured credentials in Roblox—not pasted into client code.", UDim2.new(1, -36, 0, 48), C.Secondary, Theme.Fonts.UI, 11).Position = UDim2.new(0, 18, 0, 44)
end

return Integrations
end,
["Pages.Settings"] = function(script, require)
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local UI = require(script.Parent.Parent.UI:WaitForChild("Components"))
local Dialogs = require(script.Parent.Parent.UI:WaitForChild("Dialogs"))
local Common = require(script.Parent:WaitForChild("Common"))
local C = Theme.Palette

local Settings = {}

local function settingRow(parent, title, description, valueText, callback)
	local row = UI.Frame(parent, "SettingRow", UDim2.new(1, 0, 0, 62), C.Card)
	UI.Corner(row, 8)
	UI.Stroke(row, C.Border)
	local titleLabel = UI.Label(row, title, UDim2.new(1, -170, 0, 20), C.Primary, Theme.Fonts.Medium, 12)
	titleLabel.Position = UDim2.new(0, 12, 0, 10)
	local desc = UI.Label(row, description, UDim2.new(1, -170, 0, 20), C.Secondary, Theme.Fonts.UI, 10)
	desc.Position = UDim2.new(0, 12, 0, 32)
	local value = UI.Button(row, valueText, callback, { Size = UDim2.new(0, 136, 0, 32), Background = C.Selected, Border = C.Border, TextSize = 11, HoverColor = C.CardRaised })
	value.Position = UDim2.new(1, -148, 0.5, -16)
	return row
end

function Settings.Render(parent, context)
	local content = Common.Begin(parent, "Settings", "Tune your editor. These local preferences apply for this session.")
	local workspaceStorage = context.storageMode == "Local file" and "Workspace files use the runtime's local storage API." or (context.storageMode == "DataStore" and "Workspace files are saved by the Roblox server." or "Workspace files are held in client memory for this session.")
	local section = Common.Section(content, "Editor", workspaceStorage .. " Editor display preferences are client-session only.")
	section.LayoutOrder = 3
	local controls = UI.Frame(section, "EditorSettings", UDim2.new(1, 0, 0, 0), C.Main)
	controls.AutomaticSize = Enum.AutomaticSize.Y
	controls.Position = UDim2.new(0, 0, 0, 58)
	controls.BackgroundTransparency = 1
	UI.ApplyList(controls, 8)
	settingRow(controls, "Auto-save delay", "How long to wait after typing before saving the file.", string.format("%.1f sec", context.autosaveDelay), function()
		local options = { 0.7, 1.2, 2.0, 3.0 }
		local index = table.find(options, context.autosaveDelay) or 2
		context.autosaveDelay = options[index % #options + 1]
		context.Refresh()
	end)
	settingRow(controls, "Code font size", "Change the editor size without altering saved code.", tostring(context.fontSize) .. " px", function()
		context.fontSize = context.fontSize >= 18 and 12 or context.fontSize + 1
		context.Refresh()
	end)
	settingRow(controls, "Line numbers", "Show or hide the editor's line number gutter.", context.showLineNumbers and "Shown" or "Hidden", function()
		context.showLineNumbers = not context.showLineNumbers
		context.Refresh()
	end)
	settingRow(controls, "Word wrap", "Wrap long code lines inside the editor.", context.editorWordWrap and "On" or "Off", function()
		context.editorWordWrap = not context.editorWordWrap
		context.Refresh()
	end)

	local data = UI.Card(content, "Workspace data", "Save the current workspace using its available storage mode, or export a portable JSON backup.", UDim2.new(1, 0, 0, 122))
	data.LayoutOrder = 4
	local save = UI.Button(data, "Save now", function()
		local response = context.Call("save-workspace", {})
		if not response.ok then context.toast(response.error, "error") return end
		if not response.saved then
			context.toast(response.warning or "Workspace remains in memory for this session; no persistent storage is available.", "info")
		elseif response.storageMode == "Local file" then
			context.toast("Workspace saved to the local file.", "success")
		elseif response.storageMode == "DataStore" then
			context.toast("Workspace saved to Roblox DataStore.", "success")
		else
			context.toast("Workspace is available in memory for this session only.", "info")
		end
	end, { Size = UDim2.new(0, 104, 0, 32), Background = C.Accent, TextColor = Color3.new(1, 1, 1), TextSize = 11 })
	save.Position = UDim2.new(0, 18, 0, 80)
	local exportButton = UI.Button(data, "Export backup", function()
		local response = context.Call("export-workspace", {})
		if not response.ok then context.toast(response.error, "error") return end
		Dialogs.Message(context.gui, "Workspace backup", "Copy this JSON to store an external backup.", { Text = response.json })
	end, { Size = UDim2.new(0, 130, 0, 32), Background = C.Selected, Border = C.Border, TextSize = 11 })
	exportButton.Position = UDim2.new(0, 132, 0, 80)
end

return Settings
end,
["Core.Router"] = function(script, require)
local Router = {}
Router.__index = Router

function Router.new(container, pages, context)
	return setmetatable({ Container = container, Pages = pages, Context = context, Current = nil }, Router)
end

function Router:Navigate(route)
	local page = self.Pages[route]
	if not page then
		return false
	end
	self.Current = route
	self.Context.route = route
	for _, child in ipairs(self.Container:GetChildren()) do
		child:Destroy()
	end
	local ok, err = pcall(function()
		page.Render(self.Container, self.Context)
	end)
	if not ok then
		warn("[Lunor Hub] A page failed to render safely: " .. tostring(err))
		self.Context.toast("This page could not be opened. Your workspace data is unchanged.", "error")
	end
	return true
end

function Router:Refresh()
	if self.Current then
		self:Navigate(self.Current)
	end
end

return Router
end,
["Core.Bridge"] = function(script, require)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalRuntime = require(script.Parent.Parent.Systems:WaitForChild("LocalRuntime"))

local Bridge = {}
local request
local changed
local localMode = false

function Bridge.Init()
	local network = ReplicatedStorage:FindFirstChild("LunorHubNetwork")
	if network then
		request = network:FindFirstChild("Request")
		changed = network:FindFirstChild("Changed")
	end
	if request and request:IsA("RemoteFunction") then
		localMode = false
		return true
	end
	localMode = true
	LocalRuntime.Init()
	return true
end

function Bridge.Subscribe(callback)
	if not localMode and changed and changed:IsA("RemoteEvent") then
		return changed.OnClientEvent:Connect(callback)
	end
	return nil
end

function Bridge.Invoke(action, payload)
	if localMode or not request then
		return LocalRuntime.Invoke(action, payload or {})
	end
	local ok, response = pcall(function()
		return request:InvokeServer(action, payload or {})
	end)
	if not ok or type(response) ~= "table" then
		localMode = true
		LocalRuntime.Init()
		return LocalRuntime.Invoke(action, payload or {})
	end
	return response
end

function Bridge.IsLocal()
	return localMode
end

return Bridge
end,
["Core.Init"] = function(script, require)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Root = script.Parent.Parent
local Theme = require(Root:WaitForChild("Theme"))
local Model = require(Root:WaitForChild("Model"))
local Icons = require(Root:WaitForChild("Icons"))
local Bridge = require(Root.Core:WaitForChild("Bridge"))
local Router = require(Root.Core:WaitForChild("Router"))
local Sidebar = require(Root.UI:WaitForChild("Sidebar"))
local UI = require(Root.UI:WaitForChild("Components"))
local Dialogs = require(Root.UI:WaitForChild("Dialogs"))
local PagesFolder = Root:WaitForChild("Pages")

local Pages = {
	Dashboard = require(PagesFolder:WaitForChild("Dashboard")),
	Library = require(PagesFolder:WaitForChild("Library")),
	Editor = require(PagesFolder:WaitForChild("Editor")),
	Analytics = require(PagesFolder:WaitForChild("Analytics")),
	Templates = require(PagesFolder:WaitForChild("Templates")),
	Projects = require(PagesFolder:WaitForChild("Projects")),
	Integrations = require(PagesFolder:WaitForChild("Integrations")),
	Settings = require(PagesFolder:WaitForChild("Settings")),
}

local C = Theme.Palette
local Init = {}

local function createToast(parent, message, kind)
	local existing = parent:FindFirstChild("LunorToast")
	if existing then existing:Destroy() end
	local frame = Instance.new("Frame")
	frame.Name = "LunorToast"
	frame.AnchorPoint = Vector2.new(1, 1)
	frame.Position = UDim2.new(1, -18, 1, -18)
	frame.Size = UDim2.new(0, 320, 0, 46)
	frame.BackgroundColor3 = C.CardRaised
	frame.BorderSizePixel = 0
	frame.ZIndex = 150
	frame.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = frame
	local stroke = Instance.new("UIStroke")
	stroke.Color = kind == "error" and C.Danger or (kind == "success" and C.Success or C.Border)
	stroke.Parent = frame
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Position = UDim2.new(0, 13, 0, 4)
	text.Size = UDim2.new(1, -26, 1, -8)
	text.Font = Theme.Fonts.UI
	text.TextSize = 11
	text.TextColor3 = C.Primary
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextWrapped = true
	text.Text = tostring(message)
	text.ZIndex = 151
	text.Parent = frame
	frame.BackgroundTransparency = 1
	TweenService:Create(frame, TweenInfo.new(0.15), { BackgroundTransparency = 0 }):Play()
	task.delay(3.5, function()
		if frame.Parent then
			local tween = TweenService:Create(frame, TweenInfo.new(0.16), { BackgroundTransparency = 1 })
			tween:Play()
			tween.Completed:Once(function() frame:Destroy() end)
		end
	end)
end

local function routeHeader(route)
	local titles = {
		Dashboard = { "layout-grid", "Dashboard" },
		Library = { "file-text", "Script Library" },
		Editor = { "file-text", "Code Editor" },
		Analytics = { "activity", "Reports" },
		Templates = { "book-open", "Templates" },
		Projects = { "folder", "Projects" },
		Integrations = { "sliders-horizontal", "Integrations" },
		Settings = { "settings", "Settings" },
	}
	return titles[route] or titles.Dashboard
end

local function makeApp(playerGui)
	local old = playerGui:FindFirstChild("LunorHub")
	if old then old:Destroy() end
	local gui = Instance.new("ScreenGui")
	gui.Name = "LunorHub"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 25
	gui.Parent = playerGui

	local backdrop = Instance.new("Frame")
	backdrop.Name = "Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = C.Background
	backdrop.BorderSizePixel = 0
	backdrop.Parent = gui

	local app = Instance.new("Frame")
	app.Name = "AppWindow"
	app.AnchorPoint = Vector2.new(0.5, 0.5)
	app.Position = UDim2.fromScale(0.5, 0.5)
	app.Size = UDim2.new(0.96, 0, 0.92, 0)
	app.BackgroundColor3 = C.Main
	app.BorderSizePixel = 0
	app.ClipsDescendants = true
	app.Parent = backdrop
	local constraint = Instance.new("UISizeConstraint")
	constraint.MinSize = Vector2.new(640, 460)
	constraint.MaxSize = Vector2.new(1440, 920)
	constraint.Parent = app
	local appScale = Instance.new("UIScale")
	appScale.Parent = app
	local function updateScale()
		local camera = Workspace.CurrentCamera
		if camera then
			local viewport = camera.ViewportSize
			appScale.Scale = math.clamp(math.min(viewport.X / 720, viewport.Y / 520), 0.56, 1)
		end
	end
	updateScale()
	if Workspace.CurrentCamera then
		Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
	end
	Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(updateScale)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 13)
	corner.Parent = app
	local border = Instance.new("UIStroke")
	border.Color = C.Border
	border.Thickness = 1
	border.Parent = app

	local sidebar = Instance.new("Frame")
	sidebar.Name = "Sidebar"
	sidebar.Size = UDim2.new(0, Theme.Sizes.SidebarWidth, 1, 0)
	sidebar.BackgroundColor3 = C.Sidebar
	sidebar.BorderSizePixel = 0
	sidebar.Parent = app
	local divider = Instance.new("Frame")
	divider.Name = "SidebarDivider"
	divider.Size = UDim2.new(0, 1, 1, 0)
	divider.Position = UDim2.new(1, -1, 0, 0)
	divider.BackgroundColor3 = C.Border
	divider.BorderSizePixel = 0
	divider.Parent = sidebar

	local main = Instance.new("Frame")
	main.Name = "MainContent"
	main.Position = UDim2.new(0, Theme.Sizes.SidebarWidth, 0, 0)
	main.Size = UDim2.new(1, -Theme.Sizes.SidebarWidth, 1, 0)
	main.BackgroundColor3 = C.Main
	main.BorderSizePixel = 0
	main.Parent = app
	local topbar = Instance.new("Frame")
	topbar.Name = "Topbar"
	topbar.Size = UDim2.new(1, 0, 0, 56)
	topbar.BackgroundColor3 = C.Main
	topbar.BorderSizePixel = 0
	topbar.Parent = main
	local routeIcon = UI.Icon(topbar, "layout-grid", UDim2.new(0, 20, 0.5, 0), UDim2.new(0, 18, 0, 18), C.Secondary)
	routeIcon.Name = "RouteIcon"
	routeIcon.AnchorPoint = Vector2.new(0, 0.5)
	local routeTitle = Instance.new("TextLabel")
	routeTitle.Name = "RouteTitle"
	routeTitle.BackgroundTransparency = 1
	routeTitle.Position = UDim2.new(0, 51, 0, 0)
	routeTitle.Size = UDim2.new(1, -70, 1, 0)
	routeTitle.Font = Theme.Fonts.UI
	routeTitle.TextSize = 14
	routeTitle.TextColor3 = C.Secondary
	routeTitle.TextXAlignment = Enum.TextXAlignment.Left
	routeTitle.Text = "Dashboard"
	routeTitle.Parent = topbar
	local pageContainer = Instance.new("Frame")
	pageContainer.Name = "PageContainer"
	pageContainer.Position = UDim2.new(0, 0, 0, 56)
	pageContainer.Size = UDim2.new(1, 0, 1, -56)
	pageContainer.BackgroundColor3 = C.Main
	pageContainer.BorderSizePixel = 0
	pageContainer.ClipsDescendants = true
	pageContainer.Parent = main

	local context = {
		gui = gui,
		workspace = { version = 1, projects = {} },
		activeProjectId = nil,
		selectedFolderId = nil,
		expandedFolders = {},
		openFileTabs = {},
		activeFileId = nil,
		route = "Dashboard",
		persistent = false,
		storageMode = "Unknown",
		premiumDismissed = false,
		autosaveDelay = 1.2,
		autoSave = true,
		fontSize = 14,
		showLineNumbers = true,
		editorWordWrap = false,
		libraryQuery = "",
		librarySort = "A–Z",
	}
	context.toast = function(message, kind) createToast(gui, message, kind) end
	context.RefreshSidebar = function() Sidebar.Build(sidebar, context) end
	context.Call = function(action, payload)
		local response = Bridge.Invoke(action, payload)
		if response.workspace then
			context.workspace = response.workspace
			if context.activeProjectId and not Model.FindProject(context.workspace, context.activeProjectId) then
				context.activeProjectId = context.workspace.projects[1] and context.workspace.projects[1].id or nil
			end
			context.RefreshSidebar()
		end
		if response.persistent ~= nil then context.persistent = response.persistent end
		if response.storageMode then context.storageMode = response.storageMode end
		if response.warning and not context.warningShown then
			context.warningShown = true
			context.toast(response.warning, "info")
		end
		if action == "save-file" and response.ok then
			local project = Model.FindProject(context.workspace, payload.projectId)
			local item = project and Model.FindItem(project, payload.fileId)
			if item then
				item.content = payload.content
				item.updatedAt = response.updatedAt or os.time()
				project.updatedAt = item.updatedAt
			end
		end
		return response
	end
	context.Navigate = function(route)
		context.route = route
		local header = routeHeader(route)
		local iconData = Icons.Get(header[1])
		if iconData then
			routeIcon.Image = iconData.Image
			routeIcon.ImageRectOffset = iconData.ImageRectOffset
			routeIcon.ImageRectSize = iconData.ImageRectSize
		end
		routeTitle.Text = header[2]
		context.RefreshSidebar()
		context.router:Navigate(route)
	end
	context.Refresh = function()
		context.RefreshSidebar()
		context.router:Refresh()
	end
	context.CreateProject = function()
		Dialogs.Prompt(gui, "Create project", "Start a separate workspace with its own folders and Luau files.", { Placeholder = "Project name", Initial = "New Roblox Project", ConfirmText = "Create" }, function(name)
			local response = context.Call("create-project", { name = name })
			if not response.ok then context.toast(response.error, "error") return false end
			context.activeProjectId = response.projectId
			context.toast("Project created.", "success")
			context.Navigate("Library")
		end)
	end
	context.EnsureProject = function(callback)
		local project = Model.FindProject(context.workspace, context.activeProjectId)
		if project then callback(project) return end
		Dialogs.Prompt(gui, "Create a project first", "A file or folder needs a project to live in.", { Placeholder = "Project name", Initial = "New Roblox Project", ConfirmText = "Create project" }, function(name)
			local response = context.Call("create-project", { name = name })
			if not response.ok then context.toast(response.error, "error") return false end
			context.activeProjectId = response.projectId
			local created = Model.FindProject(context.workspace, response.projectId)
			context.RefreshSidebar()
			callback(created)
		end)
	end
	context.CreateItem = function(projectId, parentId, kind)
		local defaultName = kind == "folder" and "NewFolder" or "NewScript.server.lua"
		Dialogs.Prompt(gui, "Create " .. kind, kind == "folder" and "Add a folder to this project." or "Add an editable Luau file to this project.", {
			Placeholder = kind == "folder" and "Folder name" or "Script.server.lua",
			Initial = defaultName,
			ConfirmText = "Create",
		}, function(name)
			if name == "" then return false end
			local response = context.Call("create-item", { projectId = projectId, parentId = parentId, kind = kind, name = name })
			if not response.ok then context.toast(response.error, "error") return false end
			context.activeProjectId = projectId
			context.toast(kind == "folder" and "Folder created." or "Script created.", "success")
			context.Refresh()
			if kind == "file" and response.fileId then context.OpenFile(projectId, response.fileId) end
		end)
	end
	context.OpenFile = function(projectId, fileId)
		local project = Model.FindProject(context.workspace, projectId)
		local item = project and Model.FindItem(project, fileId)
		if not item or item.kind ~= "file" then
			context.toast("That file is no longer available.", "error")
			return
		end
		local tab = context.openFileTabs[fileId]
		if not tab then
			tab = { projectId = projectId, fileId = fileId, name = item.name, content = item.content or "", savedContent = item.content or "", dirty = false }
			context.openFileTabs[fileId] = tab
		end
		context.activeProjectId = projectId
		context.selectedFolderId = nil
		context.activeFileId = fileId
		context.Navigate("Editor")
	end
	context.router = Router.new(pageContainer, Pages, context)

	local connectionOk, connectionError = Bridge.Init()
	if not connectionOk then
		context.toast(connectionError, "error")
	else
		Bridge.Subscribe(function(message)
			if type(message) ~= "table" or message.type ~= "save-status" then return end
			context.persistent = message.persistent == true
			context.storageMode = message.storageMode or context.storageMode
			if context.editorStatus and context.editorStatus.Parent then
				context.editorStatus.Text = message.ok and "Saved to DataStore" or "Session-only · save failed"
			end
			if not message.ok then
				context.toast(message.error or "DataStore save failed.", "error")
			end
		end)
		local response = Bridge.Invoke("load", {})
		if response.ok then
			context.workspace = response.workspace or context.workspace
			context.persistent = response.persistent == true
			context.storageMode = response.storageMode or (context.persistent and "DataStore" or "Memory only")
			context.activeProjectId = context.workspace.projects[1] and context.workspace.projects[1].id or nil
			if response.warning then context.toast(response.warning, "info") end
		else
			context.toast(response.error, "error")
		end
	end
	context.Navigate("Dashboard")
	if context.storageMode == "Local file" then
		task.delay(1, function()
			if gui.Parent then context.toast("Client-only mode: workspace is stored by the executor's local file API.", "info") end
		end)
	elseif not context.persistent then
		task.delay(1, function()
			if gui.Parent then context.toast("Session-only storage: no DataStore or local file API is available.", "info") end
		end)
	end
	return gui
end

function Init.Start()
	local player = Players.LocalPlayer
	if not player then return nil end
	local playerGui = player:WaitForChild("PlayerGui")
	return makeApp(playerGui)
end

return Init
end,
}
local function __makeNode(name, parent)
	local node = { Name = name, Parent = parent, _children = {} }
	return setmetatable(node, { __index = function(self, key)
		if key == "WaitForChild" then
			return function(_, childName) return self._children[childName] end
		end
		return self._children[key] or rawget(self, key)
	end })
end
local function __makeFolder(name, parent)
	return __makeNode(name, parent)
end
local function __makeModule(name, key, parent)
	local module = __makeNode(name, parent)
	module._moduleKey = key
	return module
end
local __root = __makeFolder("LunorHub", nil)
local __module_Theme = __makeModule("Theme", "Theme", __root)
__root._children["Theme"] = __module_Theme
local __module_Icons = __makeModule("Icons", "Icons", __root)
__root._children["Icons"] = __module_Icons
local __module_Templates = __makeModule("Templates", "Templates", __root)
__root._children["Templates"] = __module_Templates
local __module_Model = __makeModule("Model", "Model", __root)
__root._children["Model"] = __module_Model
local __module_SyntaxHighlighter = __makeModule("SyntaxHighlighter", "SyntaxHighlighter", __root)
__root._children["SyntaxHighlighter"] = __module_SyntaxHighlighter
local __folder_Systems = __makeFolder("Systems", __root)
__root._children["Systems"] = __folder_Systems
local __module_Systems_FileManager = __makeModule("FileManager", "Systems.FileManager", __folder_Systems)
__folder_Systems._children["FileManager"] = __module_Systems_FileManager
local __module_Systems_ProjectManager = __makeModule("ProjectManager", "Systems.ProjectManager", __folder_Systems)
__folder_Systems._children["ProjectManager"] = __module_Systems_ProjectManager
local __module_Systems_ImportExport = __makeModule("ImportExport", "Systems.ImportExport", __folder_Systems)
__folder_Systems._children["ImportExport"] = __module_Systems_ImportExport
local __module_Systems_LocalRuntime = __makeModule("LocalRuntime", "Systems.LocalRuntime", __folder_Systems)
__folder_Systems._children["LocalRuntime"] = __module_Systems_LocalRuntime
local __folder_UI = __makeFolder("UI", __root)
__root._children["UI"] = __folder_UI
local __module_UI_Components = __makeModule("Components", "UI.Components", __folder_UI)
__folder_UI._children["Components"] = __module_UI_Components
local __module_UI_Dialogs = __makeModule("Dialogs", "UI.Dialogs", __folder_UI)
__folder_UI._children["Dialogs"] = __module_UI_Dialogs
local __module_UI_PremiumCard = __makeModule("PremiumCard", "UI.PremiumCard", __folder_UI)
__folder_UI._children["PremiumCard"] = __module_UI_PremiumCard
local __module_UI_Sidebar = __makeModule("Sidebar", "UI.Sidebar", __folder_UI)
__folder_UI._children["Sidebar"] = __module_UI_Sidebar
local __folder_Pages = __makeFolder("Pages", __root)
__root._children["Pages"] = __folder_Pages
local __module_Pages_Common = __makeModule("Common", "Pages.Common", __folder_Pages)
__folder_Pages._children["Common"] = __module_Pages_Common
local __module_Pages_Dashboard = __makeModule("Dashboard", "Pages.Dashboard", __folder_Pages)
__folder_Pages._children["Dashboard"] = __module_Pages_Dashboard
local __module_Pages_Library = __makeModule("Library", "Pages.Library", __folder_Pages)
__folder_Pages._children["Library"] = __module_Pages_Library
local __module_Pages_Editor = __makeModule("Editor", "Pages.Editor", __folder_Pages)
__folder_Pages._children["Editor"] = __module_Pages_Editor
local __module_Pages_Analytics = __makeModule("Analytics", "Pages.Analytics", __folder_Pages)
__folder_Pages._children["Analytics"] = __module_Pages_Analytics
local __module_Pages_Templates = __makeModule("Templates", "Pages.Templates", __folder_Pages)
__folder_Pages._children["Templates"] = __module_Pages_Templates
local __module_Pages_Projects = __makeModule("Projects", "Pages.Projects", __folder_Pages)
__folder_Pages._children["Projects"] = __module_Pages_Projects
local __module_Pages_Integrations = __makeModule("Integrations", "Pages.Integrations", __folder_Pages)
__folder_Pages._children["Integrations"] = __module_Pages_Integrations
local __module_Pages_Settings = __makeModule("Settings", "Pages.Settings", __folder_Pages)
__folder_Pages._children["Settings"] = __module_Pages_Settings
local __folder_Core = __makeFolder("Core", __root)
__root._children["Core"] = __folder_Core
local __module_Core_Router = __makeModule("Router", "Core.Router", __folder_Core)
__folder_Core._children["Router"] = __module_Core_Router
local __module_Core_Bridge = __makeModule("Bridge", "Core.Bridge", __folder_Core)
__folder_Core._children["Bridge"] = __module_Core_Bridge
local __module_Core_Init = __makeModule("Init", "Core.Init", __folder_Core)
__folder_Core._children["Init"] = __module_Core_Init
local function __require(module)
	local key = module._moduleKey
	if __cache[key] ~= nil then return __cache[key] end
	local chunk = __chunks[key]
	assert(chunk, "Lunor Hub module missing from bundle: " .. tostring(key))
	local result = chunk(module, __require)
	__cache[key] = result
	return result
end
__require(__root.Core.Init).Start()
