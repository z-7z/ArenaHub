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
