local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Main
local libFolder = ReplicatedStorage:FindFirstChild("TabsBarGUI")
if libFolder then
	Main = require(libFolder:WaitForChild("Main"))
else
	Main = loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/ArenaHub/main/TabsBarGUI.lua"))()
end

Main.Create()
Main.Settings.ToggleKey = Enum.KeyCode.G

local models = {}
local tabIds = {}

local function workflowSections(tabId, name, count)
	local state = {
		Priority = "Normal",
		MinimumStaff = 2,
		IncludePaused = true,
		Note = "",
		Runs = 0,
		Count = count or 0,
	}
	models[tabId] = state
	local prefix = tabId .. "-"
	return {
		{
			Title = "Workflow settings",
			Subtitle = "Changes are kept in this session and applied by the action below.",
			Controls = {
				{
					Type = "Toggle",
					Id = prefix .. "include-paused",
					Text = "Include paused work",
					Desc = "Include items waiting for a dependency",
					Default = true,
					Callback = function(value)
						state.IncludePaused = value
					end,
				},
				{
					Type = "Dropdown",
					Id = prefix .. "priority",
					Text = "Priority level",
					Options = { "Low", "Normal", "High", "Urgent" },
					Value = "Normal",
					Callback = function(value)
						state.Priority = value
					end,
				},
				{
					Type = "Slider",
					Id = prefix .. "staff",
					Text = "Minimum staff",
					Min = 1,
					Max = 12,
					Value = 2,
					Increment = 1,
					Callback = function(value)
						state.MinimumStaff = value
					end,
				},
				{
					Type = "Textbox",
					Id = prefix .. "note",
					Text = "Work note",
					Placeholder = "Add an internal note",
					OnChanged = function(value)
						state.Note = value
					end,
				},
			},
		},
		{
			Title = "Apply and activity",
			Controls = {
				{
					Type = "Button",
					Id = prefix .. "apply",
					Text = "Apply " .. name .. " workflow",
					Style = "Primary",
					Callback = function()
						state.Runs += 1
						state.LastApplied = {
							Priority = state.Priority,
						MinimumStaff = state.MinimumStaff,
						IncludePaused = state.IncludePaused,
						Note = state.Note,
					}
						local summary = string.format("Applied %s workflow #%d (priority: %s, staff: %d).", name, state.Runs, state.Priority, state.MinimumStaff)
						print("TabsBarGUI:", summary)
						Main.SetControl(prefix .. "result", summary, false)
					end,
				},
				{
					Type = "Button",
					Id = prefix .. "reset",
					Text = "Reset workflow fields",
					Style = "Secondary",
					Callback = function()
						state.Priority = "Normal"
						state.MinimumStaff = 2
						state.IncludePaused = true
						state.Note = ""
						Main.SetControl(prefix .. "priority", "Normal", false)
						Main.SetControl(prefix .. "staff", 2, false)
						Main.SetControl(prefix .. "include-paused", true, false)
						Main.SetControl(prefix .. "note", "", false)
						Main.SetControl(prefix .. "result", "Workflow fields reset.", false)
					end,
				},
				{
					Type = "Label",
					Id = prefix .. "result",
					Text = "No workflow action has been applied yet.",
					Height = 34,
				},
			},
		},
	}
end

local function addTab(groupId, definition)
	definition.Sections = workflowSections(definition.Id, definition.Name, definition.Count)
	local id = Main.AddTab(groupId, definition)
	if id then
		table.insert(tabIds, id)
	end
	return id
end

local workspaceGroup = Main.AddGroup(nil, "workspace")
local allTab = addTab(workspaceGroup, {
	Id = "all",
	Name = "All",
	Icon = "layout-grid",
	Count = 60,
	Instant = true,
	Title = "Discharge Planner",
	Subtitle = "Configure and apply a workflow for the selected queue.",
})
local archivedTab = addTab(workspaceGroup, {
	Id = "archived",
	Name = "Archived",
	Icon = "archive",
	Count = 0,
	Instant = true,
	Title = "Archived",
	Subtitle = "Archived queue workflow settings.",
})

local statusGroup = Main.AddGroup("Status", "status")
local statusTabs = {
	{ Id = "status-new", Name = "New", Icon = "sparkles", Count = 11 },
	{ Id = "status-open", Name = "Open", Icon = "circle-dot", Count = 31 },
	{ Id = "status-needs", Name = "Needs approval", Icon = "circle-alert", Count = 7 },
	{ Id = "status-solved", Name = "Solved", Icon = "circle-check", Count = 11 },
}
for _, definition in ipairs(statusTabs) do
	addTab(statusGroup, definition)
end

local departmentGroup = Main.AddGroup("Department", "department")
local departmentTabs = {
	{ Id = "dept-ed", Name = "ED", Icon = "siren", Count = 12 },
	{ Id = "dept-icu", Name = "ICU", Icon = "heart-pulse", Count = 17 },
	{ Id = "dept-surgery", Name = "Surgery", Icon = "scissors", Count = 17 },
	{ Id = "dept-peds", Name = "Pediatrics", Icon = "baby", Count = 14 },
	{ Id = "dept-pharmacy", Name = "Pharmacy", Icon = "pill", Count = 2 },
}
for _, definition in ipairs(departmentTabs) do
	addTab(departmentGroup, definition)
end

local libraryGroup = Main.AddGroup("Library", "library")
local controlsTab = Main.AddTab(libraryGroup, {
	Id = "library-controls",
	Name = "Controls",
	Icon = "sliders-horizontal",
	Instant = true,
	Title = "Controls",
	Subtitle = "Live interface options and actions.",
	Sections = {
		{
			Title = "Interface",
			Controls = {
				{ Type = "Toggle", Id = "animations", Text = "Animations", Default = true, Callback = function(value) Main.Settings.Animations = value end },
				{ Type = "Toggle", Id = "counts", Text = "Sidebar counts", Default = true, Callback = function(value) Main.SetCountsVisible(value) end },
				{ Type = "Toggle", Id = "compact", Text = "Compact sidebar", Default = false, Callback = function(value) Main.SetCompact(value) end },
				{ Type = "Slider", Id = "sidebar-width", Text = "Sidebar width", Min = 160, Max = 300, Value = 230, Increment = 2, Suffix = "px", Callback = function(value) Main.SetSidebarWidth(value) end },
				{ Type = "Slider", Id = "ui-scale", Text = "UI scale", Min = 50, Max = 110, Value = 100, Increment = 1, Suffix = "%", Callback = function(value) Main.SetScale(value / 100) end },
			},
		},
		{
			Title = "Navigation",
			Controls = {
				{ Type = "Dropdown", Id = "quick-tab", Text = "Open a tab", Options = { "All", "New", "Open", "Needs approval", "Solved", "Archived" }, Value = "All", Callback = function(value)
					local lookup = { All = "all", New = "status-new", Open = "status-open", ["Needs approval"] = "status-needs", Solved = "status-solved", Archived = "archived" }
					Main.SelectTab(lookup[value])
				end },
				{ Type = "Button", Text = "Reset interface settings", Style = "Danger", Callback = function()
					Main.ResetSettings()
					Main.SetControl("animations", true, false)
					Main.SetControl("counts", true, false)
					Main.SetControl("compact", false, false)
					Main.SetControl("sidebar-width", 230, false)
					Main.SetControl("ui-scale", 100, false)
				end },
			},
		},
	},
})

local appearanceTab = Main.AddTab(libraryGroup, {
	Id = "library-appearance",
	Name = "Appearance",
	Icon = "palette",
	Instant = true,
	Title = "Appearance",
	Subtitle = "Color and shape changes apply to the live interface.",
	Sections = {
		{
			Title = "Accent",
			Controls = {
				{ Type = "Dropdown", Id = "accent-theme", Text = "Accent theme", Options = { "Orange", "Red", "Pink", "Purple", "Blue", "Teal", "Green", "Yellow" }, Value = "Orange", Callback = function(theme)
					local colors = { Orange = "#FFB52E", Red = "#FF5A5A", Pink = "#FF7AB8", Purple = "#A78BFA", Blue = "#4DA3FF", Teal = "#38E1D4", Green = "#4ADE80", Yellow = "#FDE047" }
					Main.SetAccent(colors[theme])
				end },
				{ Type = "ColorPicker", Id = "accent-picker", Text = "Custom accent", Value = Color3.fromRGB(255, 181, 46), Callback = function(color) Main.SetAccent(color) end },
			},
		},
		{
			Title = "Shape",
			Controls = {
				{ Type = "Slider", Id = "corner-radius", Text = "Corner radius", Min = 0, Max = 20, Value = 12, Increment = 1, Suffix = "px", Callback = function(value) Main.SetCornerRadius("card", value); Main.SetCornerRadius("row", value) end },
				{ Type = "Button", Text = "Restore orange accent", Style = "Secondary", Callback = function() Main.SetAccent(Color3.fromRGB(255, 181, 46)); Main.SetControl("accent-theme", "Orange", false) end },
			},
		},
	},
})

local inputTab = Main.AddTab(libraryGroup, {
	Id = "library-input",
	Name = "Input",
	Icon = "keyboard",
	Instant = true,
	Title = "Input",
	Subtitle = "Search and keyboard shortcuts are connected to the interface.",
	Sections = {
		{
			Title = "Search tabs",
			Controls = {
				{ Type = "Textbox", Id = "tab-search", Text = "Filter sidebar", Placeholder = "Type a tab name", OnChanged = function(value) Main.SetTabFilter(value) end },
				{ Type = "Button", Text = "Clear search", Style = "Secondary", Callback = function() Main.SetControl("tab-search", "", false); Main.SetTabFilter("") end },
			},
		},
		{
			Title = "Keyboard",
			Controls = {
				{ Type = "Keybind", Id = "visibility-key", Text = "Toggle interface", Key = Enum.KeyCode.G, Callback = function(key) Main.Settings.ToggleKey = key end },
				{ Type = "Label", Text = "The selected key hides or shows this interface when the game is focused.", Height = 32 },
			},
		},
	},
})

Main.AddRailItem({ Id = "rail-all", TabId = allTab, Icon = "layout-grid" })
Main.AddRailItem({ Id = "rail-new", TabId = "status-new", Icon = "sparkles" })
Main.AddRailItem({ Id = "rail-library", TabId = "library-controls", Icon = "sliders-horizontal", Bottom = true })

Main.SelectTab(allTab, true)
print("TabsBarGUI Example ready. Press G to toggle the interface.")
