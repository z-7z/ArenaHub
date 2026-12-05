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
