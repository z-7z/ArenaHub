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
