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
