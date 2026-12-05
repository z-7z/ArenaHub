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
