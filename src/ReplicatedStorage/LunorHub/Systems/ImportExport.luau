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
