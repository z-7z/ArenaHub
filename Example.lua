local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Main
local libFolder = ReplicatedStorage:FindFirstChild("TabsBarGUI")
if libFolder then
	Main = require(libFolder:WaitForChild("Main"))
else
	Main = loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/ArenaHub/main/TabsBarGUI.lua"))()
end

Main.Create()

local allTabIds = {}

local rootGroup = Main.AddGroup(nil)

local allTab = Main.AddTab(rootGroup, {
	Id = "all",
	Name = "All",
	Icon = "layout-grid",
	Count = 60,
	Instant = true,
	Title = "Discharge Planner",
	Subtitle = "Agents prepare each discharge. A clinician signs off before the patient leaves.",
	Columns = {
		{
			Title = "Ready",
			Cards = {
				{ Name = "Arjun Sato", Code = "SURG-01", Progress = 4, Time = "01:06" },
				{ Name = "Ibrahim Tanaka", Code = "SURG-13", Progress = 4, Time = "07:16" },
			},
		},
		{
			Title = "Pending labs",
			Cards = {
				{ Name = "Emeka Fischer", Code = "SURG-02", Progress = 1, Time = "03:42" },
				{ Name = "Leila Duarte", Code = "SURG-04", Progress = 1, Time = "05:19" },
			},
		},
		{
			Title = "Sign-off",
			Cards = {
				{ Name = "Tomas Berg", Code = "SURG-07", Progress = 5, Time = "00:48" },
				{ Name = "Nadia Rahman", Code = "SURG-09", Progress = 5, Time = "02:15" },
			},
		},
	},
})
table.insert(allTabIds, allTab)

local archivedTab = Main.AddTab(rootGroup, {
	Id = "archived",
	Name = "Archived",
	Icon = "archive",
	Count = 0,
	Instant = true,
	Title = "Archived",
	Subtitle = "Cases you archived. Restore one any time.",
	Columns = {
		{ Title = "Archived", Cards = {} },
	},
})
table.insert(allTabIds, archivedTab)

local statusGroup = Main.AddGroup("Status")

local statusNew = Main.AddTab(statusGroup, { Id = "status-new", Name = "New", Icon = "sparkles", Count = 11, Instant = true, CodePrefix = "NEW" })
local statusOpen = Main.AddTab(statusGroup, { Id = "status-open", Name = "Open", Icon = "circle-dot", Count = 31, Instant = true, CodePrefix = "OPEN" })
local statusNeeds = Main.AddTab(statusGroup, { Id = "status-needs", Name = "Needs approval", Icon = "circle-alert", Count = 7, Instant = true, CodePrefix = "REV" })
local statusSolved = Main.AddTab(statusGroup, { Id = "status-solved", Name = "Solved", Icon = "circle-check", Count = 11, Instant = true, CodePrefix = "DONE" })
table.insert(allTabIds, statusNew)
table.insert(allTabIds, statusOpen)
table.insert(allTabIds, statusNeeds)
table.insert(allTabIds, statusSolved)

local departmentGroup = Main.AddGroup("Department")

local deptEd = Main.AddTab(departmentGroup, { Id = "dept-ed", Name = "ED", Icon = "siren", Count = 12, Instant = true, CodePrefix = "ED" })
local deptIcu = Main.AddTab(departmentGroup, { Id = "dept-icu", Name = "ICU", Icon = "heart-pulse", Count = 17, Instant = true, CodePrefix = "ICU" })
local deptSurgery = Main.AddTab(departmentGroup, { Id = "dept-surgery", Name = "Surgery", Icon = "scissors", Count = 17, Instant = true, CodePrefix = "SURG" })
local deptPeds = Main.AddTab(departmentGroup, { Id = "dept-peds", Name = "Pediatrics", Icon = "baby", Count = 14, Instant = true, CodePrefix = "PEDS" })
local deptPharmacy = Main.AddTab(departmentGroup, { Id = "dept-pharmacy", Name = "Pharmacy", Icon = "pill", Count = 2, Instant = true, CodePrefix = "PHARM" })
table.insert(allTabIds, deptEd)
table.insert(allTabIds, deptIcu)
table.insert(allTabIds, deptSurgery)
table.insert(allTabIds, deptPeds)
table.insert(allTabIds, deptPharmacy)

Main.Settings.ToggleKey = Enum.KeyCode.G

local libraryGroup = Main.AddGroup("Library", "library")

local controlsTab = Main.AddTab(libraryGroup, {
	Id = "library-controls",
	Name = "Controls",
	Icon = "sliders-horizontal",
	Instant = true,
	Title = "Controls",
	Subtitle = "Every control here is live and wired to the interface.",
	Sections = {
		{
			Title = "Interface",
			Subtitle = "These settings change the real UI right now",
			Controls = {
				{
					Type = "Toggle",
					Id = "anim-toggle",
					Text = "Animations",
					Desc = "Smooth transitions across the whole GUI",
					Default = true,
					Callback = function(v)
						Main.Settings.Animations = v
					end,
				},
				{
					Type = "Toggle",
					Id = "counts-toggle",
					Text = "Sidebar counts",
					Default = true,
					Callback = function(v)
						Main.Settings.CountsVisible = v
					end,
				},
				{
					Type = "Toggle",
					Id = "compact-toggle",
					Text = "Compact sidebar",
					Desc = "Icon only sidebar, auto enables on small screens",
					Default = false,
					Callback = function(v)
						Main.SetCompact(v)
					end,
				},
				{
					Type = "Slider",
					Id = "width-slider",
					Text = "Sidebar width",
					Min = 160,
					Max = 300,
					Value = 230,
					Increment = 2,
					Suffix = "px",
					Callback = function(v)
						Main.SetSidebarWidth(v)
					end,
				},
				{
					Type = "Slider",
					Id = "scale-slider",
					Text = "UI scale override",
					Min = 50,
					Max = 110,
					Value = 100,
					Increment = 1,
					Suffix = "%",
					Callback = function(v)
						Main.Settings.ScaleOverride = v / 100
					end,
				},
			},
		},
		{
			Title = "Actions",
			Controls = {
				{
					Type = "Button",
					Text = "Open a random tab",
					Style = "Primary",
					Callback = function()
						if #allTabIds > 0 then
							Main.SelectTab(allTabIds[math.random(#allTabIds)])
						end
					end,
				},
				{
					Type = "Button",
					Text = "Clear clipboard badge",
					Style = "Secondary",
					Callback = function()
						Main.SetRailBadge("clipboard", nil)
					end,
				},
				{
					Type = "Button",
					Text = "Restore badge",
					Style = "Secondary",
					Callback = function()
						Main.SetRailBadge("clipboard", "8")
					end,
				},
				{
					Type = "Button",
					Text = "Reset all settings",
					Style = "Danger",
					Callback = function()
						Main.ResetSettings()
						Main.SetControl("anim-toggle", true, false)
						Main.SetControl("counts-toggle", true, false)
						Main.SetControl("compact-toggle", false, false)
						Main.SetControl("width-slider", 230, false)
						Main.SetControl("scale-slider", 100, false)
						Main.SetControl("corner-slider", 12, false)
						Main.SetControl("cardhover-toggle", true, false)
						Main.SetControl("accent-dropdown", "Orange", false)
						Main.SetControl("accent-picker", Color3.fromRGB(255, 181, 46), false)
						Main.SetControl("search-box", "", false)
						Main.SetControl("rename-box", "", false)
						Main.SetControl("visibility-key", Enum.KeyCode.G, false)
						Main.Settings.ToggleKey = Enum.KeyCode.G
					end,
				},
			},
		},
	},
})
table.insert(allTabIds, controlsTab)

local appearanceTab = Main.AddTab(libraryGroup, {
	Id = "library-appearance",
	Name = "Appearance",
	Icon = "palette",
	Instant = true,
	Title = "Appearance",
	Subtitle = "Theme changes apply instantly everywhere.",
	Sections = {
		{
			Title = "Accent color",
			Subtitle = "Updates cards, toggles, sliders, badge and buttons",
			Controls = {
				{
					Type = "Dropdown",
					Id = "accent-dropdown",
					Text = "Accent theme",
					Options = { "Orange", "Red", "Pink", "Purple", "Blue", "Teal", "Green", "Yellow" },
					Value = "Orange",
					Callback = function(theme)
						local themes = {
							Orange = "#FFB52E",
							Red = "#FF5A5A",
							Pink = "#FF7AB8",
							Purple = "#A78BFA",
							Blue = "#4DA3FF",
							Teal = "#38E1D4",
							Green = "#4ADE80",
							Yellow = "#FDE047",
						}
						if themes[theme] then
							Main.SetAccent(themes[theme])
						end
					end,
				},
				{
					Type = "ColorPicker",
					Id = "accent-picker",
					Text = "Custom accent",
					Value = Color3.fromRGB(255, 181, 46),
					Callback = function(color)
						Main.SetAccent(color)
					end,
				},
			},
		},
		{
			Title = "Shape",
			Controls = {
				{
					Type = "Slider",
					Id = "corner-slider",
					Text = "Corner radius",
					Min = 0,
					Max = 20,
					Value = 12,
					Increment = 1,
					Suffix = "px",
					Callback = function(v)
						Main.SetCornerRadius("card", v)
						Main.SetCornerRadius("row", v)
					end,
				},
				{
					Type = "Toggle",
					Id = "cardhover-toggle",
					Text = "Card hover effect",
					Default = true,
					Callback = function(v)
						Main.Settings.CardHover = v
					end,
				},
				{ Type = "Divider" },
				{
					Type = "Label",
					Text = "Tip: click any patient card on the All tab to advance its progress. Click a full card to move it to the next column.",
					Height = 40,
				},
			},
		},
	},
})
table.insert(allTabIds, appearanceTab)

local inputTab = Main.AddTab(libraryGroup, {
	Id = "library-input",
	Name = "Input",
	Icon = "keyboard",
	Instant = true,
	Title = "Input & keys",
	Subtitle = "Text fields and keybinds are fully functional.",
	Sections = {
		{
			Title = "Search",
			Subtitle = "Filters the sidebar tabs as you type",
			Controls = {
				{
					Type = "Textbox",
					Id = "search-box",
					Text = "Filter tabs",
					Icon = "search",
					Placeholder = "Type to filter...",
					OnChanged = function(text)
						Main.SetTabFilter(text)
					end,
				},
				{
					Type = "Button",
					Text = "Clear filter",
					Style = "Secondary",
					Callback = function()
						Main.SetControl("search-box", "", false)
						Main.SetTabFilter("")
					end,
				},
			},
		},
		{
			Title = "Keybinds",
			Controls = {
				{
					Type = "Keybind",
					Id = "visibility-key",
					Text = "Toggle interface",
					Key = Enum.KeyCode.G,
					Callback = function(key)
						Main.Settings.ToggleKey = key
					end,
				},
				{
					Type = "Label",
					Text = "Click the bind, then press any key. Press your bind anywhere outside a text field to hide or show the whole interface.",
					Height = 40,
				},
			},
		},
		{
			Title = "Rename",
			Controls = {
				{
					Type = "Textbox",
					Id = "rename-box",
					Text = "Rename active tab",
					Placeholder = "New name + Enter",
					Callback = function(text)
						if text ~= "" and Main.GetActiveTab() then
							Main.RenameTab(Main.GetActiveTab(), text)
						end
					end,
				},
			},
		},
	},
})
table.insert(allTabIds, inputTab)

Main.SelectRailItem("discharge", true)
Main.SelectTab("all", true)

print("TabsBarGUI Example ready - press G to toggle the interface")
