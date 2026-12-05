local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")

local Storage = {}
local store
local sessionData = {}
local persistentUsers = {}
local MAX_STORE_BYTES = 3_600_000

local function emptyWorkspace()
	return { version = 1, projects = {} }
end

local function validWorkspace(value)
	return type(value) == "table" and type(value.projects) == "table"
end

function Storage.Init()
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore("LunorHub_Workspaces_v1")
	end)
	if ok then
		store = result
	else
		warn("[Lunor Hub] DataStore unavailable; workspaces will only persist for this server session.")
	end
end

function Storage.Load(userId)
	local key = "user_" .. tostring(userId)
	if store then
		local ok, value = pcall(function()
			return store:GetAsync(key)
		end)
		if ok then
			persistentUsers[userId] = true
			if validWorkspace(value) then
				sessionData[userId] = value
			else
				sessionData[userId] = emptyWorkspace()
			end
			return sessionData[userId], true
		end
		warn("[Lunor Hub] Could not load a saved workspace; using session memory.")
	end
	sessionData[userId] = sessionData[userId] or emptyWorkspace()
	persistentUsers[userId] = false
	return sessionData[userId], false
end

function Storage.Get(userId)
	return sessionData[userId]
end

function Storage.Set(userId, workspace)
	sessionData[userId] = workspace
end

function Storage.IsPersistent(userId)
	return persistentUsers[userId] == true
end

function Storage.Save(userId, workspace)
	local key = "user_" .. tostring(userId)
	sessionData[userId] = workspace
	if not store then
		persistentUsers[userId] = false
		return false, "Roblox DataStore is unavailable in this server. Changes are held for this session only."
	end
	local encodedOk, encoded = pcall(function()
		return HttpService:JSONEncode(workspace)
	end)
	if not encodedOk then
		return false, "Workspace data could not be encoded."
	end
	if #encoded > MAX_STORE_BYTES then
		return false, "Workspace is too large for a single Roblox DataStore key. Export it and reduce its size."
	end
	local ok, err = pcall(function()
		store:UpdateAsync(key, function()
			return workspace
		end)
	end)
	persistentUsers[userId] = ok
	if not ok then
		warn("[Lunor Hub] A workspace save failed; it remains in server memory.")
		return false, "DataStore save failed. Your changes remain available during this server session."
	end
	return true
end

function Storage.Remove(userId)
	sessionData[userId] = nil
	persistentUsers[userId] = nil
end

Storage.Init()
return Storage
