local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local UI = require(script.Parent:WaitForChild("Components"))
local Dialogs = require(script.Parent:WaitForChild("Dialogs"))
local PremiumCard = require(script.Parent:WaitForChild("PremiumCard"))
local Model = require(script.Parent.Parent:WaitForChild("Model"))
local C = Theme.Palette

local Sidebar = {}

local TOP_LINKS = {
	{ "search", "Search", "Library" },
	{ "clipboard-list", "Reports", "Analytics" },
	{ "file-text", "Contracts", "Projects" },
}
local MAIN_LINKS = {
	{ "layout-grid", "Dashboard", "Dashboard" },
	{ "file-text", "Script Library", "Library" },
	{ "activity", "Analytics", "Analytics" },
	{ "book-open", "Templates", "Templates" },
	{ "folder", "Projects", "Projects" },
	{ "sliders-horizontal", "Integrations", "Integrations" },
	{ "settings", "Settings", "Settings" },
}

local function sectionLabel(parent, text)
	local label = UI.Label(parent, string.upper(text), UDim2.new(1, -8, 0, 16), C.Muted, Theme.Fonts.Medium, 10)
	return label
end

local function navRow(parent, glyph, title, route, context, topLink)
	local selected = context.route == route and not topLink
	local button = UI.Button(parent, title, function()
		if title == "Search" then
			context.focusSearch = true
		end
		context.selectedFolderId = nil
		context.Navigate(route)
	end, {
		Size = UDim2.new(1, 0, 0, 34),
		Background = selected and C.Selected or C.Sidebar,
		TextColor = selected and C.Primary or C.Secondary,
		Font = selected and Theme.Fonts.Medium or Theme.Fonts.UI,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 13,
		Border = selected and C.Border or nil,
		Corner = 7,
		HoverColor = C.Selected,
	})
	local icon = UI.Icon(button, glyph, UDim2.new(0, 10, 0.5, 0), UDim2.new(0, 16, 0, 16), selected and C.Primary or C.Secondary)
	icon.AnchorPoint = Vector2.new(0, 0.5)
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 36)
	padding.Parent = button
	return button
end

local function addFolderRows(parent, items, context, depth)
	local any = false
	for _, item in ipairs(items or {}) do
		if item.kind == "folder" then
			any = true
			context._folderOrder = (context._folderOrder or 33) + 1
			local currentItem = item
			local indent = math.min(depth, 5) * 13
			local row = UI.Frame(parent, "FolderRow", UDim2.new(1, 0, 0, 30), C.Sidebar)
			row.LayoutOrder = context._folderOrder
			local expand = UI.Button(row, context.expandedFolders[currentItem.id] and "⌄" or "›", function()
				context.expandedFolders[currentItem.id] = not context.expandedFolders[currentItem.id]
				context.RefreshSidebar()
			end, { Size = UDim2.new(0, 24, 1, 0), Background = C.Sidebar, TextColor = C.Muted, Corner = 5, TextSize = 15 })
			expand.Position = UDim2.new(0, indent, 0, 0)
			local open = UI.Button(row, currentItem.name, function()
				context.selectedFolderId = currentItem.id
				context.Navigate("Library")
			end, { Size = UDim2.new(1, -(indent + 27), 1, 0), Background = C.Sidebar, TextColor = C.Primary, TextXAlignment = Enum.TextXAlignment.Left, TextSize = 12, Corner = 5, HoverColor = C.Selected })
			open.Position = UDim2.new(0, indent + 24, 0, 0)
			local folderIcon = UI.Icon(open, "folder", UDim2.new(0, 7, 0.5, 0), UDim2.new(0, 14, 0, 14), C.Secondary)
			folderIcon.AnchorPoint = Vector2.new(0, 0.5)
			local openPadding = Instance.new("UIPadding")
			openPadding.PaddingLeft = UDim.new(0, 27)
			openPadding.Parent = open
			if context.expandedFolders[currentItem.id] then
				addFolderRows(parent, currentItem.children, context, depth + 1)
			end
		end
	end
	return any
end

function Sidebar.Build(parent, context)
	for _, child in ipairs(parent:GetChildren()) do
		child:Destroy()
	end
	parent.BackgroundColor3 = C.Sidebar
	parent.BorderSizePixel = 0
	UI.Stroke(parent, C.Border)

	context._folderOrder = 33
	local content, layout = UI.Scroll(parent, "SidebarNavigation", UDim2.new(1, -10, 1, -218), UDim2.new(0, 5, 0, 10))
	content.ScrollBarThickness = 2
	layout.Padding = UDim.new(0, 8)
	local inset = Instance.new("UIPadding")
	inset.PaddingLeft = UDim.new(0, 7)
	inset.PaddingRight = UDim.new(0, 7)
	inset.PaddingBottom = UDim.new(0, 12)
	inset.Parent = content

	local workspaceButton = UI.Button(content, "◐   Lunor                 ▾", function()
		local open = parent:FindFirstChild("WorkspaceMenu")
		if open then
			open:Destroy()
			return
		end
		local menu = UI.Frame(parent, "WorkspaceMenu", UDim2.new(1, -26, 0, 190), C.Card)
		menu.Position = UDim2.new(0, 13, 0, 54)
		menu.ZIndex = 50
		menu.ClipsDescendants = true
		UI.Corner(menu, 8)
		UI.Stroke(menu, C.Border)
		local projectList = context.workspace.projects
		local optionsScroll = Instance.new("ScrollingFrame")
		optionsScroll.Size = UDim2.new(1, -12, 1, -46)
		optionsScroll.Position = UDim2.new(0, 6, 0, 6)
		optionsScroll.BackgroundTransparency = 1
		optionsScroll.BorderSizePixel = 0
		optionsScroll.ScrollBarThickness = 3
		optionsScroll.ScrollBarImageColor3 = C.Muted
		optionsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		optionsScroll.CanvasSize = UDim2.new()
		optionsScroll.ZIndex = 51
		optionsScroll.Parent = menu
		local optionsLayout = Instance.new("UIListLayout")
		optionsLayout.Padding = UDim.new(0, 4)
		optionsLayout.Parent = optionsScroll
		if #projectList == 0 then
			local empty = UI.Label(optionsScroll, "No projects yet", UDim2.new(1, -8, 0, 30), C.Secondary, Theme.Fonts.UI, 12)
			empty.ZIndex = 52
		else
			for index, project in ipairs(projectList) do
				local currentProject = project
				local option = UI.Button(optionsScroll, currentProject.name, function()
					context.activeProjectId = currentProject.id
					context.selectedFolderId = nil
					menu:Destroy()
					context.RefreshSidebar()
					if context.route == "Library" or context.route == "Editor" then
						context.router:Refresh()
					end
				end, { Size = UDim2.new(1, -8, 0, 30), Background = currentProject.id == context.activeProjectId and C.Selected or C.Card, TextColor = currentProject.id == context.activeProjectId and C.Accent or C.Primary, TextXAlignment = Enum.TextXAlignment.Left, TextSize = 12, Corner = 6, HoverColor = C.Selected })
				option.LayoutOrder = index
				option.ZIndex = 52
				local optionPadding = Instance.new("UIPadding")
				optionPadding.PaddingLeft = UDim.new(0, 8)
				optionPadding.Parent = option
			end
		end
		local newProject = UI.Button(menu, "+  New project", function()
			menu:Destroy()
			context.CreateProject()
		end, { Size = UDim2.new(1, -12, 0, 30), Background = C.Selected, TextColor = C.Primary, TextSize = 12, Corner = 6 })
		newProject.Position = UDim2.new(0, 6, 1, -36)
		newProject.ZIndex = 52
	end, { Size = UDim2.new(1, 0, 0, 38), Background = C.Card, Border = C.Border, TextColor = C.Primary, TextXAlignment = Enum.TextXAlignment.Left, Font = Theme.Fonts.Medium, TextSize = 13, Corner = 8, HoverColor = C.CardRaised })
	workspaceButton.LayoutOrder = 1
	local workspacePadding = Instance.new("UIPadding")
	workspacePadding.PaddingLeft = UDim.new(0, 10)
	workspacePadding.Parent = workspaceButton

	for _, link in ipairs(TOP_LINKS) do
		local row = navRow(content, link[1], link[2], link[3], context, true)
		row.LayoutOrder = 10 + _
	end
	local firstDivider = UI.Frame(content, "TopDivider", UDim2.new(1, 0, 0, 1), C.Border)
	firstDivider.LayoutOrder = 20
	sectionLabel(content, "Workspace").LayoutOrder = 21
	for index, link in ipairs(MAIN_LINKS) do
		local row = navRow(content, link[1], link[2], link[3], context, false)
		row.LayoutOrder = 22 + index
	end
	local secondDivider = UI.Frame(content, "FolderDivider", UDim2.new(1, 0, 0, 1), C.Border)
	secondDivider.LayoutOrder = 32
	sectionLabel(content, "Folders").LayoutOrder = 33
	local folderProject = Model.FindProject(context.workspace, context.activeProjectId)
	local anyFolders = folderProject and addFolderRows(content, folderProject.items, context, 0)
	if not anyFolders then
		local empty = UI.Label(content, "Folders you create appear here.", UDim2.new(1, 0, 0, 24), C.Muted, Theme.Fonts.UI, 11)
		empty.LayoutOrder = 34
	end
	local createFolder = UI.Button(content, "+   Create Folder", function()
		context.EnsureProject(function(project)
			Dialogs.Prompt(context.gui, "Create folder", "Add a folder to the selected project's file tree.", { Placeholder = "Folder name", ConfirmText = "Create" }, function(name)
				if name == "" then return false end
				local response = context.Call("create-item", { projectId = project.id, kind = "folder", name = name })
				if not response.ok then
					context.toast(response.error, "error")
					return false
				end
				context.toast("Folder created.", "success")
				context.Refresh()
			end)
		end)
	end, { Size = UDim2.new(1, 0, 0, 32), Background = C.Sidebar, TextColor = C.Secondary, TextXAlignment = Enum.TextXAlignment.Left, TextSize = 12, Corner = 7, HoverColor = C.Selected })
	createFolder.LayoutOrder = 3000
	local createPadding = Instance.new("UIPadding")
	createPadding.PaddingLeft = UDim.new(0, 8)
	createPadding.Parent = createFolder

	PremiumCard.Build(parent, context)
end

return Sidebar
