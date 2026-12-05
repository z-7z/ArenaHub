local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local UI = require(script.Parent.Parent.UI:WaitForChild("Components"))
local Common = require(script.Parent:WaitForChild("Common"))
local Model = require(script.Parent.Parent:WaitForChild("Model"))
local C = Theme.Palette

local Analytics = {}

local function extension(name)
	return string.match(name or "", "%.([^%.]+)$") or "no extension"
end

function Analytics.Render(parent, context)
	local content = Common.Begin(parent, "Reports & analytics", "Counts and activity are calculated from your current saved workspace.")
	local stats = Model.Count(context.workspace)
	local recent = Model.RecentFiles(context.workspace, 8)
	local metrics = UI.Frame(content, "Metrics", UDim2.new(1, 0, 0, 204), C.Main)
	metrics.BackgroundTransparency = 1
	metrics.LayoutOrder = 3
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.5, -8, 0, 96)
	grid.CellPadding = UDim2.new(0, 12, 0, 12)
	grid.Parent = metrics
	Common.StatCard(metrics, "Projects", stats.projects, "In this workspace")
	Common.StatCard(metrics, "Scripts & files", stats.files, "Actual saved files")
	Common.StatCard(metrics, "Folders", stats.folders, "Across all projects")
	Common.StatCard(metrics, "Recently edited", #recent, "Most recent 8 files")

	local typesSection = Common.Section(content, "File types", "Derived from file names in your projects.")
	typesSection.LayoutOrder = 4
	local list = UI.Frame(typesSection, "FileTypes", UDim2.new(1, 0, 0, 0), C.Main)
	list.AutomaticSize = Enum.AutomaticSize.Y
	list.Position = UDim2.new(0, 0, 0, 58)
	list.BackgroundTransparency = 1
	UI.ApplyList(list, 7)
	local extensions = {}
	for _, project in ipairs(context.workspace.projects or {}) do
		for _, file in ipairs(Model.Flatten(project)) do
			if file.kind == "file" then
				local ext = extension(file.name)
				extensions[ext] = (extensions[ext] or 0) + 1
			end
		end
	end
	local extNames = {}
	for name in pairs(extensions) do table.insert(extNames, name) end
	table.sort(extNames)
	if #extNames == 0 then
		UI.Empty(list, "No file data yet", "Create files to see an accurate type breakdown.")
	else
		for _, ext in ipairs(extNames) do
			Common.CardRow(list, "." .. ext, "Workspace file extension", tostring(extensions[ext]), nil)
		end
	end

	local activitySection = Common.Section(content, "Recent activity", "Ordered by the last edit recorded on each file.")
	activitySection.LayoutOrder = 5
	local activity = UI.Frame(activitySection, "Activity", UDim2.new(1, 0, 0, 0), C.Main)
	activity.AutomaticSize = Enum.AutomaticSize.Y
	activity.Position = UDim2.new(0, 0, 0, 58)
	activity.BackgroundTransparency = 1
	UI.ApplyList(activity, 7)
	if #recent == 0 then
		UI.Empty(activity, "No recent edits", "Saved file activity will show up here.")
	else
		for _, file in ipairs(recent) do
			Common.CardRow(activity, file.name, file.projectName .. "  ·  " .. file.path, Common.FormatTime(file.updatedAt), function()
				context.OpenFile(file.projectId, file.id)
			end)
		end
	end
end

return Analytics
