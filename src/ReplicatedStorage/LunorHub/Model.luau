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
