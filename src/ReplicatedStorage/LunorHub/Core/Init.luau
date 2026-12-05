local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Root = script.Parent.Parent
local Theme = require(Root:WaitForChild("Theme"))
local Model = require(Root:WaitForChild("Model"))
local Icons = require(Root:WaitForChild("Icons"))
local Bridge = require(Root.Core:WaitForChild("Bridge"))
local Router = require(Root.Core:WaitForChild("Router"))
local Sidebar = require(Root.UI:WaitForChild("Sidebar"))
local UI = require(Root.UI:WaitForChild("Components"))
local Dialogs = require(Root.UI:WaitForChild("Dialogs"))
local PagesFolder = Root:WaitForChild("Pages")

local Pages = {
	Dashboard = require(PagesFolder:WaitForChild("Dashboard")),
	Library = require(PagesFolder:WaitForChild("Library")),
	Editor = require(PagesFolder:WaitForChild("Editor")),
	Analytics = require(PagesFolder:WaitForChild("Analytics")),
	Templates = require(PagesFolder:WaitForChild("Templates")),
	Projects = require(PagesFolder:WaitForChild("Projects")),
	Integrations = require(PagesFolder:WaitForChild("Integrations")),
	Settings = require(PagesFolder:WaitForChild("Settings")),
}

local C = Theme.Palette
local Init = {}

local function createToast(parent, message, kind)
	local existing = parent:FindFirstChild("LunorToast")
	if existing then existing:Destroy() end
	local frame = Instance.new("Frame")
	frame.Name = "LunorToast"
	frame.AnchorPoint = Vector2.new(1, 1)
	frame.Position = UDim2.new(1, -18, 1, -18)
	frame.Size = UDim2.new(0, 320, 0, 46)
	frame.BackgroundColor3 = C.CardRaised
	frame.BorderSizePixel = 0
	frame.ZIndex = 150
	frame.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = frame
	local stroke = Instance.new("UIStroke")
	stroke.Color = kind == "error" and C.Danger or (kind == "success" and C.Success or C.Border)
	stroke.Parent = frame
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Position = UDim2.new(0, 13, 0, 4)
	text.Size = UDim2.new(1, -26, 1, -8)
	text.Font = Theme.Fonts.UI
	text.TextSize = 11
	text.TextColor3 = C.Primary
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextWrapped = true
	text.Text = tostring(message)
	text.ZIndex = 151
	text.Parent = frame
	frame.BackgroundTransparency = 1
	TweenService:Create(frame, TweenInfo.new(0.15), { BackgroundTransparency = 0 }):Play()
	task.delay(3.5, function()
		if frame.Parent then
			local tween = TweenService:Create(frame, TweenInfo.new(0.16), { BackgroundTransparency = 1 })
			tween:Play()
			tween.Completed:Once(function() frame:Destroy() end)
		end
	end)
end

local function routeHeader(route)
	local titles = {
		Dashboard = { "layout-grid", "Dashboard" },
		Library = { "file-text", "Script Library" },
		Editor = { "file-text", "Code Editor" },
		Analytics = { "activity", "Reports" },
		Templates = { "book-open", "Templates" },
		Projects = { "folder", "Projects" },
		Integrations = { "sliders-horizontal", "Integrations" },
		Settings = { "settings", "Settings" },
	}
	return titles[route] or titles.Dashboard
end

local function makeApp(playerGui)
	local old = playerGui:FindFirstChild("LunorHub")
	if old then old:Destroy() end
	local gui = Instance.new("ScreenGui")
	gui.Name = "LunorHub"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 25
	gui.Parent = playerGui

	local backdrop = Instance.new("Frame")
	backdrop.Name = "Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = C.Background
	backdrop.BorderSizePixel = 0
	backdrop.Parent = gui

	local app = Instance.new("Frame")
	app.Name = "AppWindow"
	app.AnchorPoint = Vector2.new(0.5, 0.5)
	app.Position = UDim2.fromScale(0.5, 0.5)
	app.Size = UDim2.new(0.96, 0, 0.92, 0)
	app.BackgroundColor3 = C.Main
	app.BorderSizePixel = 0
	app.ClipsDescendants = true
	app.Parent = backdrop
	local constraint = Instance.new("UISizeConstraint")
	constraint.MinSize = Vector2.new(640, 460)
	constraint.MaxSize = Vector2.new(1440, 920)
	constraint.Parent = app
	local appScale = Instance.new("UIScale")
	appScale.Parent = app
	local function updateScale()
		local camera = Workspace.CurrentCamera
		if camera then
			local viewport = camera.ViewportSize
			appScale.Scale = math.clamp(math.min(viewport.X / 720, viewport.Y / 520), 0.56, 1)
		end
	end
	updateScale()
	if Workspace.CurrentCamera then
		Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
	end
	Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(updateScale)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 13)
	corner.Parent = app
	local border = Instance.new("UIStroke")
	border.Color = C.Border
	border.Thickness = 1
	border.Parent = app

	local sidebar = Instance.new("Frame")
	sidebar.Name = "Sidebar"
	sidebar.Size = UDim2.new(0, Theme.Sizes.SidebarWidth, 1, 0)
	sidebar.BackgroundColor3 = C.Sidebar
	sidebar.BorderSizePixel = 0
	sidebar.Parent = app
	local divider = Instance.new("Frame")
	divider.Name = "SidebarDivider"
	divider.Size = UDim2.new(0, 1, 1, 0)
	divider.Position = UDim2.new(1, -1, 0, 0)
	divider.BackgroundColor3 = C.Border
	divider.BorderSizePixel = 0
	divider.Parent = sidebar

	local main = Instance.new("Frame")
	main.Name = "MainContent"
	main.Position = UDim2.new(0, Theme.Sizes.SidebarWidth, 0, 0)
	main.Size = UDim2.new(1, -Theme.Sizes.SidebarWidth, 1, 0)
	main.BackgroundColor3 = C.Main
	main.BorderSizePixel = 0
	main.Parent = app
	local topbar = Instance.new("Frame")
	topbar.Name = "Topbar"
	topbar.Size = UDim2.new(1, 0, 0, 56)
	topbar.BackgroundColor3 = C.Main
	topbar.BorderSizePixel = 0
	topbar.Parent = main
	local routeIcon = UI.Icon(topbar, "layout-grid", UDim2.new(0, 20, 0.5, 0), UDim2.new(0, 18, 0, 18), C.Secondary)
	routeIcon.Name = "RouteIcon"
	routeIcon.AnchorPoint = Vector2.new(0, 0.5)
	local routeTitle = Instance.new("TextLabel")
	routeTitle.Name = "RouteTitle"
	routeTitle.BackgroundTransparency = 1
	routeTitle.Position = UDim2.new(0, 51, 0, 0)
	routeTitle.Size = UDim2.new(1, -70, 1, 0)
	routeTitle.Font = Theme.Fonts.UI
	routeTitle.TextSize = 14
	routeTitle.TextColor3 = C.Secondary
	routeTitle.TextXAlignment = Enum.TextXAlignment.Left
	routeTitle.Text = "Dashboard"
	routeTitle.Parent = topbar
	local pageContainer = Instance.new("Frame")
	pageContainer.Name = "PageContainer"
	pageContainer.Position = UDim2.new(0, 0, 0, 56)
	pageContainer.Size = UDim2.new(1, 0, 1, -56)
	pageContainer.BackgroundColor3 = C.Main
	pageContainer.BorderSizePixel = 0
	pageContainer.ClipsDescendants = true
	pageContainer.Parent = main

	local context = {
		gui = gui,
		workspace = { version = 1, projects = {} },
		activeProjectId = nil,
		selectedFolderId = nil,
		expandedFolders = {},
		openFileTabs = {},
		activeFileId = nil,
		route = "Dashboard",
		persistent = false,
		storageMode = "Unknown",
		premiumDismissed = false,
		autosaveDelay = 1.2,
		autoSave = true,
		fontSize = 14,
		showLineNumbers = true,
		editorWordWrap = false,
		libraryQuery = "",
		librarySort = "A–Z",
	}
	context.toast = function(message, kind) createToast(gui, message, kind) end
	context.RefreshSidebar = function() Sidebar.Build(sidebar, context) end
	context.Call = function(action, payload)
		local response = Bridge.Invoke(action, payload)
		if response.workspace then
			context.workspace = response.workspace
			if context.activeProjectId and not Model.FindProject(context.workspace, context.activeProjectId) then
				context.activeProjectId = context.workspace.projects[1] and context.workspace.projects[1].id or nil
			end
			context.RefreshSidebar()
		end
		if response.persistent ~= nil then context.persistent = response.persistent end
		if response.storageMode then context.storageMode = response.storageMode end
		if response.warning and not context.warningShown then
			context.warningShown = true
			context.toast(response.warning, "info")
		end
		if action == "save-file" and response.ok then
			local project = Model.FindProject(context.workspace, payload.projectId)
			local item = project and Model.FindItem(project, payload.fileId)
			if item then
				item.content = payload.content
				item.updatedAt = response.updatedAt or os.time()
				project.updatedAt = item.updatedAt
			end
		end
		return response
	end
	context.Navigate = function(route)
		context.route = route
		local header = routeHeader(route)
		local iconData = Icons.Get(header[1])
		if iconData then
			routeIcon.Image = iconData.Image
			routeIcon.ImageRectOffset = iconData.ImageRectOffset
			routeIcon.ImageRectSize = iconData.ImageRectSize
		end
		routeTitle.Text = header[2]
		context.RefreshSidebar()
		context.router:Navigate(route)
	end
	context.Refresh = function()
		context.RefreshSidebar()
		context.router:Refresh()
	end
	context.CreateProject = function()
		Dialogs.Prompt(gui, "Create project", "Start a separate workspace with its own folders and Luau files.", { Placeholder = "Project name", Initial = "New Roblox Project", ConfirmText = "Create" }, function(name)
			local response = context.Call("create-project", { name = name })
			if not response.ok then context.toast(response.error, "error") return false end
			context.activeProjectId = response.projectId
			context.toast("Project created.", "success")
			context.Navigate("Library")
		end)
	end
	context.EnsureProject = function(callback)
		local project = Model.FindProject(context.workspace, context.activeProjectId)
		if project then callback(project) return end
		Dialogs.Prompt(gui, "Create a project first", "A file or folder needs a project to live in.", { Placeholder = "Project name", Initial = "New Roblox Project", ConfirmText = "Create project" }, function(name)
			local response = context.Call("create-project", { name = name })
			if not response.ok then context.toast(response.error, "error") return false end
			context.activeProjectId = response.projectId
			local created = Model.FindProject(context.workspace, response.projectId)
			context.RefreshSidebar()
			callback(created)
		end)
	end
	context.CreateItem = function(projectId, parentId, kind)
		local defaultName = kind == "folder" and "NewFolder" or "NewScript.server.lua"
		Dialogs.Prompt(gui, "Create " .. kind, kind == "folder" and "Add a folder to this project." or "Add an editable Luau file to this project.", {
			Placeholder = kind == "folder" and "Folder name" or "Script.server.lua",
			Initial = defaultName,
			ConfirmText = "Create",
		}, function(name)
			if name == "" then return false end
			local response = context.Call("create-item", { projectId = projectId, parentId = parentId, kind = kind, name = name })
			if not response.ok then context.toast(response.error, "error") return false end
			context.activeProjectId = projectId
			context.toast(kind == "folder" and "Folder created." or "Script created.", "success")
			context.Refresh()
			if kind == "file" and response.fileId then context.OpenFile(projectId, response.fileId) end
		end)
	end
	context.OpenFile = function(projectId, fileId)
		local project = Model.FindProject(context.workspace, projectId)
		local item = project and Model.FindItem(project, fileId)
		if not item or item.kind ~= "file" then
			context.toast("That file is no longer available.", "error")
			return
		end
		local tab = context.openFileTabs[fileId]
		if not tab then
			tab = { projectId = projectId, fileId = fileId, name = item.name, content = item.content or "", savedContent = item.content or "", dirty = false }
			context.openFileTabs[fileId] = tab
		end
		context.activeProjectId = projectId
		context.selectedFolderId = nil
		context.activeFileId = fileId
		context.Navigate("Editor")
	end
	context.router = Router.new(pageContainer, Pages, context)

	local connectionOk, connectionError = Bridge.Init()
	if not connectionOk then
		context.toast(connectionError, "error")
	else
		Bridge.Subscribe(function(message)
			if type(message) ~= "table" or message.type ~= "save-status" then return end
			context.persistent = message.persistent == true
			context.storageMode = message.storageMode or context.storageMode
			if context.editorStatus and context.editorStatus.Parent then
				context.editorStatus.Text = message.ok and "Saved to DataStore" or "Session-only · save failed"
			end
			if not message.ok then
				context.toast(message.error or "DataStore save failed.", "error")
			end
		end)
		local response = Bridge.Invoke("load", {})
		if response.ok then
			context.workspace = response.workspace or context.workspace
			context.persistent = response.persistent == true
			context.storageMode = response.storageMode or (context.persistent and "DataStore" or "Memory only")
			context.activeProjectId = context.workspace.projects[1] and context.workspace.projects[1].id or nil
			if response.warning then context.toast(response.warning, "info") end
		else
			context.toast(response.error, "error")
		end
	end
	context.Navigate("Dashboard")
	if context.storageMode == "Local file" then
		task.delay(1, function()
			if gui.Parent then context.toast("Client-only mode: workspace is stored by the executor's local file API.", "info") end
		end)
	elseif not context.persistent then
		task.delay(1, function()
			if gui.Parent then context.toast("Session-only storage: no DataStore or local file API is available.", "info") end
		end)
	end
	return gui
end

function Init.Start()
	local player = Players.LocalPlayer
	if not player then return nil end
	local playerGui = player:WaitForChild("PlayerGui")
	return makeApp(playerGui)
end

return Init
