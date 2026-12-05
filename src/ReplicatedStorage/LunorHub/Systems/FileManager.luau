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
