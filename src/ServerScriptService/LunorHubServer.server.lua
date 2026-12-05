local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ServerSystems = script.Parent:WaitForChild("Systems")
local Storage = require(ServerSystems:WaitForChild("Storage"))
local Shared = ReplicatedStorage:WaitForChild("LunorHub")
local SharedSystems = Shared:WaitForChild("Systems")
local ProjectManager = require(SharedSystems:WaitForChild("ProjectManager"))
local FileManager = require(SharedSystems:WaitForChild("FileManager"))
local ImportExport = require(SharedSystems:WaitForChild("ImportExport"))
local Templates = require(Shared:WaitForChild("Templates"))

local network = ReplicatedStorage:FindFirstChild("LunorHubNetwork")
if not network then
	network = Instance.new("Folder")
	network.Name = "LunorHubNetwork"
	network.Parent = ReplicatedStorage
end
local request = network:FindFirstChild("Request") or Instance.new("RemoteFunction")
request.Name = "Request"
request.Parent = network
local changed = network:FindFirstChild("Changed") or Instance.new("RemoteEvent")
changed.Name = "Changed"
changed.Parent = network

local loaded = {}
local loading = {}
local saveRevision = {}
local requestWindows = {}

local function getWorkspace(player)
	local userId = player.UserId
	if loaded[userId] then return Storage.Get(userId) end
	if loading[userId] then
		loading[userId].Event:Wait()
		return Storage.Get(userId)
	end
	local gate = Instance.new("BindableEvent")
	loading[userId] = gate
	Storage.Load(userId)
	loaded[userId] = true
	loading[userId] = nil
	gate:Fire()
	gate:Destroy()
	return Storage.Get(userId)
end

local function scheduleSave(player)
	local userId = player.UserId
	saveRevision[userId] = (saveRevision[userId] or 0) + 1
	local revision = saveRevision[userId]
	task.delay(1.8, function()
		if not player.Parent or saveRevision[userId] ~= revision then
			return
		end
		local workspace = Storage.Get(userId)
		if workspace then
			local saved, err = Storage.Save(userId, workspace)
			changed:FireClient(player, {
				type = "save-status",
					ok = saved,
					persistent = Storage.IsPersistent(userId),
				storageMode = Storage.IsPersistent(userId) and "DataStore" or "Memory only",
				error = err,
			})
		end
	end)
end

local function rateAllowed(player)
	local now = os.clock()
	local window = requestWindows[player.UserId]
	if not window or now - window.started > 10 then
		requestWindows[player.UserId] = { started = now, count = 1 }
		return true
	end
	window.count += 1
	return window.count <= 120
end

local function fail(message)
	return { ok = false, error = message or "The request could not be completed." }
end

local function success(workspace, extra)
	local response = { ok = true, workspace = workspace }
	if extra then
		for key, value in pairs(extra) do
			response[key] = value
		end
	end
	return response
end

local function run(player, action, payload)
	if type(action) ~= "string" or type(payload or {}) ~= "table" then
		return fail("Invalid request.")
	end
	if not rateAllowed(player) then
		return fail("Too many requests. Wait a moment and try again.")
	end
	local workspace = getWorkspace(player)
	payload = payload or {}

	if action == "load" then
		return success(workspace, { persistent = Storage.IsPersistent(player.UserId), storageMode = Storage.IsPersistent(player.UserId) and "DataStore" or "Memory only" })
	elseif action == "create-project" then
		local project, err = ProjectManager.Create(workspace, payload.name)
		if not project then return fail(err) end
		scheduleSave(player)
		return success(workspace, { projectId = project.id, persistent = Storage.IsPersistent(player.UserId), storageMode = Storage.IsPersistent(player.UserId) and "DataStore" or "Memory only" })
	elseif action == "rename-project" then
		local ok, err = ProjectManager.Rename(workspace, payload.projectId, payload.name)
		if not ok then return fail(err) end
	elseif action == "delete-project" then
		local ok, err = ProjectManager.Delete(workspace, payload.projectId)
		if not ok then return fail(err) end
	elseif action == "duplicate-project" then
		local project, err = ProjectManager.Duplicate(workspace, payload.projectId)
		if not project then return fail(err) end
	elseif action == "create-item" then
		local project = ProjectManager.Find(workspace, payload.projectId)
		if not project then return fail("Choose a project first.") end
		local item, err = FileManager.Create(project, payload.parentId, payload.kind, payload.name, payload.content)
		if not item then return fail(err) end
		payload.createdFileId = item.kind == "file" and item.id or nil
		payload.createdProjectId = project.id
	elseif action == "create-template" then
		local template = Templates.Find(payload.templateId)
		if not template then return fail("That template no longer exists.") end
		local project = payload.projectId and ProjectManager.Find(workspace, payload.projectId)
		if payload.projectId and not project then return fail("Choose a valid project.") end
		if not project then
			project = ProjectManager.Create(workspace, template.Name .. " Project")
		end
		local item, err = FileManager.Create(project, payload.parentId, "file", template.FileName, template.Code)
		if not item then return fail(err) end
		payload.createdFileId = item.id
		payload.createdProjectId = project.id
	elseif action == "rename-item" then
		local project = ProjectManager.Find(workspace, payload.projectId)
		local ok, err = FileManager.Rename(project, payload.itemId, payload.name)
		if not ok then return fail(err) end
	elseif action == "duplicate-item" then
		local project = ProjectManager.Find(workspace, payload.projectId)
		local item, err = FileManager.Duplicate(project, payload.itemId)
		if not item then return fail(err) end
	elseif action == "delete-item" then
		local project = ProjectManager.Find(workspace, payload.projectId)
		local ok, err = FileManager.Delete(project, payload.itemId)
		if not ok then return fail(err) end
	elseif action == "move-item" then
		local project = ProjectManager.Find(workspace, payload.projectId)
		local ok, err = FileManager.Move(project, payload.itemId, payload.parentId)
		if not ok then return fail(err) end
	elseif action == "save-file" then
		local project = ProjectManager.Find(workspace, payload.projectId)
		local ok, err = FileManager.Save(project, payload.fileId, payload.content)
		if not ok then return fail(err) end
		scheduleSave(player)
		local savedItem = FileManager.Find(project, payload.fileId)
		return { ok = true, saved = true, updatedAt = savedItem and savedItem.updatedAt or os.time(), persistent = Storage.IsPersistent(player.UserId), storageMode = Storage.IsPersistent(player.UserId) and "DataStore" or "Memory only" }
	elseif action == "save-workspace" then
		local saved, err = Storage.Save(player.UserId, workspace)
		if not saved then return fail(err) end
		return { ok = true, saved = true, persistent = true, storageMode = "DataStore" }
	elseif action == "export-project" then
		local project = ProjectManager.Find(workspace, payload.projectId)
		if not project then return fail("Choose a project to export.") end
		local json, err = ImportExport.ExportProject(project)
		if not json then return fail(err) end
		return { ok = true, json = json }
	elseif action == "export-workspace" then
		local json, err = ImportExport.ExportWorkspace(workspace)
		if not json then return fail(err) end
		return { ok = true, json = json }
	elseif action == "import-workspace" then
		local projects, err = ImportExport.Decode(payload.json)
		if not projects then return fail(err) end
		local ok, importError = ProjectManager.Import(workspace, projects)
		if not ok then return fail(importError) end
	else
		return fail("Unknown action.")
	end

	scheduleSave(player)
	return success(workspace, {
		projectId = payload.createdProjectId,
		fileId = payload.createdFileId,
		persistent = Storage.IsPersistent(player.UserId),
		storageMode = Storage.IsPersistent(player.UserId) and "DataStore" or "Memory only",
	})
end

request.OnServerInvoke = function(player, action, payload)
	local ok, response = pcall(run, player, action, payload)
	if not ok then
		warn("[Lunor Hub] A workspace operation failed safely.")
		return fail("The operation failed unexpectedly. Your saved data was not intentionally removed.")
	end
	return response
end

Players.PlayerAdded:Connect(function(player)
	getWorkspace(player)
end)

Players.PlayerRemoving:Connect(function(player)
	local workspace = Storage.Get(player.UserId)
	if workspace then
		Storage.Save(player.UserId, workspace)
	end
	Storage.Remove(player.UserId)
	loaded[player.UserId] = nil
	loading[player.UserId] = nil
	saveRevision[player.UserId] = nil
	requestWindows[player.UserId] = nil
end)

for _, player in ipairs(Players:GetPlayers()) do
	getWorkspace(player)
end

game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do
		local workspace = Storage.Get(player.UserId)
		if workspace then
			Storage.Save(player.UserId, workspace)
		end
	end
end)
