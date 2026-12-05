local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local UI = require(script.Parent.Parent.UI:WaitForChild("Components"))
local Dialogs = require(script.Parent.Parent.UI:WaitForChild("Dialogs"))
local Common = require(script.Parent:WaitForChild("Common"))
local Model = require(script.Parent.Parent:WaitForChild("Model"))
local Highlighter = require(script.Parent.Parent:WaitForChild("SyntaxHighlighter"))
local C = Theme.Palette

local Editor = {}

local function findOpenFile(context, fileId)
	local tab = context.openFileTabs[fileId]
	if not tab then return nil end
	local project = Common.Project(context.workspace, tab.projectId)
	local item = project and Model.FindItem(project, fileId)
	if not item or item.kind ~= "file" then
		context.openFileTabs[fileId] = nil
		return nil
	end
	tab.name = item.name
	if not tab.dirty then
		tab.content = item.content or ""
		tab.savedContent = tab.content
	end
	return tab, project, item
end

local function updateWorkspaceFile(context, projectId, fileId, content, updatedAt)
	local project = Common.Project(context.workspace, projectId)
	local item = project and Model.FindItem(project, fileId)
	if item then
		item.content = content
		item.updatedAt = updatedAt or os.time()
		project.updatedAt = item.updatedAt
	end
end

local saveTab
local scheduleAutosave

saveTab = function(context, tab, statusLabel)
	if not tab or not tab.dirty or tab.saving then return end
	local content = tab.content
	tab.saving = true
	if statusLabel and statusLabel.Parent then statusLabel.Text = "Saving…" end
	local response = context.Call("save-file", {
		projectId = tab.projectId,
		fileId = tab.fileId,
		content = content,
	})
	tab.saving = false
	if response.ok then
		tab.savedContent = content
		tab.dirty = tab.content ~= content
		tab.savedAt = response.updatedAt or os.time()
		updateWorkspaceFile(context, tab.projectId, tab.fileId, content, tab.savedAt)
		if statusLabel and statusLabel.Parent then
			if response.storageMode == "Local file" then
				statusLabel.Text = "Saved to local file"
			elseif response.storageMode == "DataStore" then
				statusLabel.Text = "Saved in server memory · syncing"
			else
				statusLabel.Text = "Session-only · not durable"
			end
		end
		if not tab.dirty and context.activeFileId == tab.fileId then
			if context.editorDirtyLabel and context.editorDirtyLabel.Parent then
				context.editorDirtyLabel.Text = "Saved"
				context.editorDirtyLabel.TextColor3 = C.Success
			end
			if context.editorTabLabel and context.editorTabLabel.Parent then context.editorTabLabel.Text = tab.name end
		end
		if tab.dirty then scheduleAutosave(context, tab, statusLabel) end
	else
		if statusLabel and statusLabel.Parent then statusLabel.Text = "Save request failed · unsaved" end
		context.toast(response.error, "error")
		tab.dirty = true
	end
end

scheduleAutosave = function(context, tab, statusLabel)
	tab.revision = (tab.revision or 0) + 1
	local revision = tab.revision
	if not context.autoSave then return end
	if statusLabel and statusLabel.Parent then statusLabel.Text = "Unsaved changes · auto-save pending" end
	task.delay(context.autosaveDelay, function()
		if tab.revision == revision and tab.dirty then
			saveTab(context, tab, statusLabel)
		end
	end)
end

local function treeRows(parent, items, context, depth, openFile, orderState)
	orderState = orderState or { value = 0 }
	for _, item in ipairs(items or {}) do
		orderState.value += 1
		local currentItem = item
		local row = UI.Frame(parent, "ExplorerRow", UDim2.new(1, 0, 0, 28), C.Editor)
		row.LayoutOrder = orderState.value
		local indent = math.min(depth, 6) * 12
		local label = currentItem.name
		local button = UI.Button(row, label, function()
			if currentItem.kind == "folder" then
				context.expandedFolders[currentItem.id] = not context.expandedFolders[currentItem.id]
				context.router:Refresh()
			else
				openFile(currentItem.id)
			end
		end, { Size = UDim2.new(1, -indent, 1, 0), Background = C.Editor, TextColor = currentItem.kind == "folder" and C.Secondary or C.Code, Font = currentItem.kind == "file" and Theme.Fonts.Code or Theme.Fonts.UI, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Corner = 5, HoverColor = C.Selected })
		button.Position = UDim2.new(0, indent, 0, 0)
		local icon = UI.Icon(button, currentItem.kind == "folder" and "folder" or "file-text", UDim2.new(0, 6, 0.5, 0), UDim2.new(0, 14, 0, 14), currentItem.kind == "folder" and C.Secondary or C.Accent)
		icon.AnchorPoint = Vector2.new(0, 0.5)
		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, 27)
		padding.Parent = button
		if currentItem.kind == "folder" and context.expandedFolders[currentItem.id] then
			treeRows(parent, currentItem.children, context, depth + 1, openFile, orderState)
		end
	end
end

local function renderCode(editor, tab, context)
	for _, child in ipairs(editor:GetChildren()) do
		if not child:IsA("UICorner") and not child:IsA("UIStroke") then child:Destroy() end
	end
	local gutterWidth = context.showLineNumbers and 48 or 8
	local gutter = UI.Frame(editor, "LineNumberGutter", UDim2.new(0, gutterWidth, 1, 0), C.Editor)
	gutter.ClipsDescendants = true
	gutter.Visible = context.showLineNumbers
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "CodeViewport"
	scroll.Position = UDim2.new(0, gutterWidth, 0, 0)
	scroll.Size = UDim2.new(1, -gutterWidth, 1, 0)
	scroll.BackgroundColor3 = C.Editor
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 5
	scroll.ScrollBarImageColor3 = C.Muted
	scroll.ScrollingDirection = Enum.ScrollingDirection.XY
	scroll.CanvasSize = UDim2.new()
	scroll.Parent = editor

	local numbers = UI.Label(gutter, "", UDim2.new(1, -7, 0, 500), C.Muted, Theme.Fonts.Code, context.fontSize)
	numbers.Name = "LineNumbers"
	numbers.Position = UDim2.new(0, 0, 0, 12)
	numbers.TextXAlignment = Enum.TextXAlignment.Right
	numbers.TextYAlignment = Enum.TextYAlignment.Top
	numbers.TextWrapped = false
	local highlighted = UI.Label(scroll, "", UDim2.new(1, -22, 0, 500), C.Code, Theme.Fonts.Code, context.fontSize)
	highlighted.Name = "HighlightedCode"
	highlighted.Position = UDim2.new(0, 10, 0, 12)
	highlighted.TextYAlignment = Enum.TextYAlignment.Top
	highlighted.TextXAlignment = Enum.TextXAlignment.Left
	highlighted.TextWrapped = context.editorWordWrap
	highlighted.RichText = true
	highlighted.Active = false
	local input = Instance.new("TextBox")
	input.Name = "CodeInput"
	input.ClearTextOnFocus = false
	input.MultiLine = true
	input.Text = tab.content or ""
	input.TextColor3 = C.Code
	input.TextTransparency = 1
	input.CursorColor3 = C.Accent
	input.SelectionColor3 = Color3.fromRGB(54, 86, 119)
	input.BackgroundTransparency = 1
	input.BorderSizePixel = 0
	input.Font = Theme.Fonts.Code
	input.TextSize = context.fontSize
	input.TextXAlignment = Enum.TextXAlignment.Left
	input.TextYAlignment = Enum.TextYAlignment.Top
	input.TextWrapped = context.editorWordWrap
	input.Size = UDim2.new(1, -22, 0, 500)
	input.Position = UDim2.new(0, 10, 0, 12)
	input.ZIndex = highlighted.ZIndex + 1
	input.Parent = scroll

	local function updateCanvas(keepAtBottom)
		local source = input.Text
		local lineList = string.split(source, "\n")
		local charWidth = math.max(5, context.fontSize * 0.61)
		local visibleChars = math.max(20, math.floor((scroll.AbsoluteSize.X - 32) / charWidth))
		local visualLines = 0
		local longest = 0
		for _, line in ipairs(lineList) do
			visualLines += context.editorWordWrap and math.max(1, math.ceil(#line / visibleChars)) or 1
			longest = math.max(longest, #line)
		end
		local lineHeight = context.fontSize + 7
		local contentHeight = math.max(500, visualLines * lineHeight + 28)
		local contentWidth = context.editorWordWrap and scroll.AbsoluteSize.X or math.max(scroll.AbsoluteSize.X, longest * charWidth + 24)
		local codeWidth = math.max(100, contentWidth - 22)
		local codeSize = UDim2.new(0, codeWidth, 0, contentHeight - 12)
		numbers.Size = UDim2.new(1, -7, 0, contentHeight - 12)
		numbers.TextSize = context.fontSize
		local lineNumbers = table.create(#lineList)
		for index = 1, #lineList do lineNumbers[index] = tostring(index) end
		numbers.Text = table.concat(lineNumbers, "\n")
		highlighted.Size = codeSize
		highlighted.TextSize = context.fontSize
		highlighted.Text = Highlighter.Highlight(source)
		input.Size = codeSize
		input.TextSize = context.fontSize
		scroll.CanvasSize = UDim2.new(0, contentWidth, 0, contentHeight)
		if keepAtBottom then
			task.defer(function()
				if scroll.Parent and input.CursorPosition >= #input.Text then
					scroll.CanvasPosition = Vector2.new(scroll.CanvasPosition.X, math.max(0, contentHeight - scroll.AbsoluteSize.Y))
				end
			end)
		end
	end

	scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		numbers.Position = UDim2.new(0, 0, 0, 12 - scroll.CanvasPosition.Y)
	end)
	scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		updateCanvas(false)
	end)
	updateCanvas(false)
	input:GetPropertyChangedSignal("Text"):Connect(function()
		tab.content = input.Text
		tab.dirty = tab.content ~= tab.savedContent
		updateCanvas(true)
		context.activeEditorText = input
		if context.editorTabLabel and context.editorTabLabel.Parent then
			context.editorTabLabel.Text = (tab.dirty and "● " or "") .. tab.name
		end
		scheduleAutosave(context, tab, context.editorStatus)
		if context.editorDirtyLabel and context.editorDirtyLabel.Parent then
			context.editorDirtyLabel.Text = tab.dirty and "● Unsaved" or "Saved"
			context.editorDirtyLabel.TextColor3 = tab.dirty and C.Warning or C.Success
		end
	end)
	ContextActionService:BindActionAtPriority("LunorHubTabIndent", function(_, inputState)
		if inputState ~= Enum.UserInputState.Begin or not input:IsFocused() then
			return Enum.ContextActionResult.Pass
		end
		local cursor = input.CursorPosition
		if cursor < 1 then cursor = #input.Text + 1 end
		input.Text = input.Text:sub(1, cursor - 1) .. "\t" .. input.Text:sub(cursor)
		input.CursorPosition = cursor + 1
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Tab)
	input.Destroying:Connect(function()
		ContextActionService:UnbindAction("LunorHubTabIndent")
	end)
	context.activeEditorText = input
	return input
end

local function findInEditor(context, tab, input)
	Dialogs.Prompt(context.gui, "Find in file", "Searches the currently open file using a literal match.", { Placeholder = "Text to find", ConfirmText = "Find" }, function(term)
		if term == "" then return false end
		local startAt = string.find(input.Text, term, math.max(1, (input.CursorPosition or 1)), true) or string.find(input.Text, term, 1, true)
		if not startAt then
			context.toast("No matching text in this file.", "info")
			return
		end
		input:CaptureFocus()
		input.SelectionStart = startAt
		input.CursorPosition = startAt + #term
	end)
end

local function replaceInEditor(context, input)
	Dialogs.Prompt(context.gui, "Replace text", "Enter the exact text to find in this file.", { Placeholder = "Find literal text", ConfirmText = "Next" }, function(term)
		if term == "" then return false end
		Dialogs.Prompt(context.gui, "Replace text", "Enter replacement text. Replace all literal matches in this file.", { Placeholder = "Replacement text" }, function(replacement)
			local source = input.Text
			local output, count, cursor = {}, 0, 1
			while true do
				local first, last = string.find(source, term, cursor, true)
				if not first then break end
				table.insert(output, source:sub(cursor, first - 1))
				table.insert(output, replacement)
				cursor = last + 1
				count += 1
			end
			if count == 0 then
				context.toast("No matching text in this file.", "info")
			else
				table.insert(output, source:sub(cursor))
				input.Text = table.concat(output)
				context.toast("Replaced " .. count .. " occurrence(s).", "success")
			end
		end)
	end)
end

function Editor.Render(parent, context)
	context.editorTabLabel = nil
	local header = UI.Label(parent, "Code Editor", UDim2.new(1, -40, 0, 26), C.Primary, Theme.Fonts.Bold, 20)
	header.Position = UDim2.new(0, 20, 0, 16)
	local subtitle = UI.Label(parent, "Edit files locally in the workspace; changes auto-save to Roblox DataStore.", UDim2.new(1, -40, 0, 18), C.Secondary, Theme.Fonts.UI, 11)
	subtitle.Position = UDim2.new(0, 20, 0, 46)
	local shell = UI.Frame(parent, "EditorShell", UDim2.new(1, -40, 1, -92), C.Card, UDim2.new(0, 20, 0, 76))
	UI.Corner(shell, 10)
	UI.Stroke(shell, C.Border)
	local project = Common.Project(context.workspace, context.activeProjectId)
	local explorer = UI.Frame(shell, "FileExplorer", UDim2.new(0, 210, 1, 0), C.Card)
	explorer.ClipsDescendants = true
	local explorerTitle = UI.Label(explorer, project and project.name or "No project", UDim2.new(1, -18, 0, 20), C.Primary, Theme.Fonts.Medium, 12)
	explorerTitle.Position = UDim2.new(0, 12, 0, 12)
	local switchProject = UI.Button(explorer, "Switch project", function()
		local choices = {}
		for _, entry in ipairs(context.workspace.projects or {}) do table.insert(choices, { label = entry.name, value = entry.id }) end
		if #choices == 0 then context.CreateProject() else
			Dialogs.Choose(context.gui, "Choose project", "Select a file tree for the editor explorer.", choices, function(id)
				context.activeProjectId = id
				context.router:Refresh()
			end)
		end
	end, { Size = UDim2.new(1, -24, 0, 28), Background = C.Selected, Border = C.Border, TextSize = 10 })
	switchProject.Position = UDim2.new(0, 12, 0, 39)
	local explorerLine = UI.Frame(explorer, "ExplorerDivider", UDim2.new(1, -20, 0, 1), C.Border)
	explorerLine.Position = UDim2.new(0, 10, 0, 77)
	local explorerScroll = Instance.new("ScrollingFrame")
	explorerScroll.Name = "FileTree"
	explorerScroll.Position = UDim2.new(0, 8, 0, 86)
	explorerScroll.Size = UDim2.new(1, -16, 1, -94)
	explorerScroll.BackgroundTransparency = 1
	explorerScroll.BorderSizePixel = 0
	explorerScroll.ScrollBarThickness = 3
	explorerScroll.ScrollBarImageColor3 = C.Muted
	explorerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	explorerScroll.CanvasSize = UDim2.new()
	explorerScroll.Parent = explorer
	local explorerLayout = Instance.new("UIListLayout")
	explorerLayout.Padding = UDim.new(0, 3)
	explorerLayout.Parent = explorerScroll
	if project then
		treeRows(explorerScroll, project.items, context, 0, function(fileId) context.OpenFile(project.id, fileId) end)
	else
		local empty = UI.Label(explorerScroll, "Create or select a project.", UDim2.new(1, -8, 0, 38), C.Muted, Theme.Fonts.UI, 10)
		empty.TextWrapped = true
	end

	local work = UI.Frame(shell, "EditorWorkArea", UDim2.new(1, -211, 1, 0), C.Editor, UDim2.new(0, 211, 0, 0))
	local tabsBar = Instance.new("ScrollingFrame")
	tabsBar.Name = "OpenFileTabs"
	tabsBar.Size = UDim2.new(1, 0, 0, 40)
	tabsBar.BackgroundColor3 = C.Main
	tabsBar.BorderSizePixel = 0
	tabsBar.ScrollBarThickness = 2
	tabsBar.ScrollingDirection = Enum.ScrollingDirection.X
	tabsBar.AutomaticCanvasSize = Enum.AutomaticSize.X
	tabsBar.CanvasSize = UDim2.new()
	tabsBar.Parent = work
	local tabsLayout = Instance.new("UIListLayout")
	tabsLayout.FillDirection = Enum.FillDirection.Horizontal
	tabsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	tabsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	tabsLayout.Padding = UDim.new(0, 3)
	tabsLayout.Parent = tabsBar
	local openIds = {}
	for fileId in pairs(context.openFileTabs) do
		local tab, tabProject = findOpenFile(context, fileId)
		if tab then table.insert(openIds, fileId) end
	end
	table.sort(openIds, function(a, b) return context.openFileTabs[a].name < context.openFileTabs[b].name end)
	for index, fileId in ipairs(openIds) do
		local currentFileId = fileId
		local tab = context.openFileTabs[currentFileId]
		local currentTab = tab
		local active = context.activeFileId == currentFileId
		local tabFrame = UI.Frame(tabsBar, "OpenTab", UDim2.new(0, math.clamp(#tab.name * 8 + 54, 116, 220), 0, 38), active and C.Editor or C.Main)
		tabFrame.LayoutOrder = index
		UI.Corner(tabFrame, 5)
		if active then UI.Stroke(tabFrame, C.Border) end
		local button = UI.Button(tabFrame, (tab.dirty and "● " or "") .. tab.name, function()
			local current = findOpenFile(context, currentFileId)
			if not current then return end
			context.activeFileId = currentFileId
			context.router:Refresh()
		end, { Size = UDim2.new(1, -30, 1, 0), Background = active and C.Editor or C.Main, TextColor = active and C.Primary or C.Secondary, TextXAlignment = Enum.TextXAlignment.Left, TextSize = 10, Corner = 5, HoverColor = C.Selected })
		if active then context.editorTabLabel = button end
		local tabPadding = Instance.new("UIPadding")
		tabPadding.PaddingLeft = UDim.new(0, 9)
		tabPadding.Parent = button
		local close = UI.Button(tabFrame, "×", function()
			if currentTab.saving then
				context.toast("Wait for the current save request to finish before closing this tab.", "info")
				return
			end
			local function removeTab()
				currentTab.revision = (currentTab.revision or 0) + 1
				currentTab.dirty = false
				context.openFileTabs[currentFileId] = nil
				if context.activeFileId == currentFileId then
					context.activeFileId = openIds[index + 1] or openIds[index - 1]
				end
				context.router:Refresh()
			end
			if currentTab.dirty then
				Dialogs.Confirm(context.gui, "Close unsaved file?", "This tab has unsaved changes. Close it without saving?", "Discard", removeTab, true)
			else
				removeTab()
			end
		end, { Size = UDim2.new(0, 26, 0, 26), Background = active and C.Editor or C.Main, TextColor = C.Secondary, TextSize = 15, Corner = 5 })
		close.Position = UDim2.new(1, -28, 0.5, -13)
	end

	local toolbar = UI.Frame(work, "EditorToolbar", UDim2.new(1, 0, 0, 40), C.Card, UDim2.new(0, 0, 0, 40))
	local selected = context.activeFileId and context.openFileTabs[context.activeFileId]
	local selectedTab, selectedProject, selectedItem
	if selected then selectedTab, selectedProject, selectedItem = findOpenFile(context, context.activeFileId) end
	local input, statusLabel, dirtyLabel
	if selectedTab then
		local save = UI.Button(toolbar, "Save", function() saveTab(context, selectedTab, statusLabel) end, { Size = UDim2.new(0, 62, 0, 28), Background = C.Selected, Border = C.Border, TextSize = 10 })
		save.Position = UDim2.new(0, 10, 0, 6)
		local find = UI.Button(toolbar, "Find", function() findInEditor(context, selectedTab, input) end, { Size = UDim2.new(0, 58, 0, 28), Background = C.Selected, Border = C.Border, TextSize = 10 })
		find.Position = UDim2.new(0, 80, 0, 6)
		local replace = UI.Button(toolbar, "Replace", function() replaceInEditor(context, input) end, { Size = UDim2.new(0, 68, 0, 28), Background = C.Selected, Border = C.Border, TextSize = 10 })
		replace.Position = UDim2.new(0, 146, 0, 6)
		statusLabel = UI.Label(toolbar, "", UDim2.new(0, 160, 1, 0), C.Secondary, Theme.Fonts.UI, 9)
		statusLabel.Position = UDim2.new(1, -286, 0, 0)
		dirtyLabel = UI.Label(toolbar, selectedTab.dirty and "● Unsaved" or "Saved", UDim2.new(0, 90, 1, 0), selectedTab.dirty and C.Warning or C.Success, Theme.Fonts.Medium, 9)
		dirtyLabel.Position = UDim2.new(1, -102, 0, 0)
		context.editorStatus = statusLabel
		context.editorDirtyLabel = dirtyLabel
		local editor = UI.Frame(work, "CodeEditor", UDim2.new(1, 0, 1, -80), C.Editor, UDim2.new(0, 0, 0, 80))
		UI.Stroke(editor, C.Border, 0.35)
		input = renderCode(editor, selectedTab, context)
		input.Focused:Connect(function()
			if statusLabel.Parent then statusLabel.Text = "Editing " .. selectedTab.name end
		end)
		local inputConnection
		inputConnection = UserInputService.InputBegan:Connect(function(inputObject)
			if not input:IsFocused() then return end
			local control = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
			if control and inputObject.KeyCode == Enum.KeyCode.S then
				saveTab(context, selectedTab, statusLabel)
			elseif control and inputObject.KeyCode == Enum.KeyCode.F then
				findInEditor(context, selectedTab, input)
			end
		end)
		input.Destroying:Connect(function() inputConnection:Disconnect() end)
	else
		local blank = UI.Frame(work, "EditorEmpty", UDim2.new(1, 0, 1, -80), C.Editor, UDim2.new(0, 0, 0, 80))
		UI.Label(blank, "Open a file to start editing", UDim2.new(1, -40, 0, 28), C.Primary, Theme.Fonts.Medium, 16).Position = UDim2.new(0, 20, 0, 22)
		local storageDescription = context.storageMode == "Local file" and "In local-only mode, files save to the runtime's local workspace file." or (context.storageMode == "DataStore" and "Files save to Roblox DataStore through the server." or "Without a storage API, edits remain in client memory for this session.")
		local message = UI.Label(blank, "Select a file in the explorer or create a script from the Script Library.\n" .. storageDescription, UDim2.new(1, -40, 0, 54), C.Secondary, Theme.Fonts.UI, 11)
		message.Position = UDim2.new(0, 20, 0, 58)
		message.TextWrapped = true
		message.TextYAlignment = Enum.TextYAlignment.Top
	end
end

return Editor
