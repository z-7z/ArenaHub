local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local UI = require(script.Parent.Parent.UI:WaitForChild("Components"))
local Dialogs = require(script.Parent.Parent.UI:WaitForChild("Dialogs"))
local Common = require(script.Parent:WaitForChild("Common"))
local C = Theme.Palette
local Templates = require(script.Parent.Parent:WaitForChild("Templates"))

local TemplatesPage = {}

local function createTemplate(context, template, projectId)
	local response = context.Call("create-template", { templateId = template.Id, projectId = projectId })
	if not response.ok then
		context.toast(response.error, "error")
		return
	end
	context.activeProjectId = response.projectId
	context.toast(template.Name .. " added as an editable file.", "success")
	context.RefreshSidebar()
	context.OpenFile(response.projectId, response.fileId)
end

local function chooseProject(context, template)
	local choices = {}
	for _, project in ipairs(context.workspace.projects or {}) do
		table.insert(choices, { label = project.name, value = project.id })
	end
	table.insert(choices, { label = "Create a new project for this template", value = "__new__" })
	Dialogs.Choose(context.gui, "Add " .. template.Name, "Choose where the template's real file should be created.", choices, function(projectId)
		if projectId == "__new__" then
			Dialogs.Prompt(context.gui, "New template project", "This creates a new project containing the selected template file.", { Initial = template.Name .. " Project", Placeholder = "Project name", ConfirmText = "Create and add" }, function(name)
				local response = context.Call("create-project", { name = name })
				if not response.ok then context.toast(response.error, "error") return false end
				createTemplate(context, template, response.projectId)
			end)
		else
			createTemplate(context, template, projectId)
		end
	end)
end

local function templateCard(parent, template, context)
	local card = UI.Frame(parent, "TemplateCard", UDim2.new(0.333, -9, 0, 190), C.Card)
	UI.Corner(card, 11)
	UI.Stroke(card, C.Border)
	local icon = UI.Frame(card, "TemplateIcon", UDim2.new(0, 34, 0, 34), C.Editor, UDim2.new(0, 14, 0, 14))
	UI.Corner(icon, 8)
	local codeGlyph = UI.Icon(icon, "file-text", UDim2.new(0.5, 0, 0.5, 0), UDim2.new(0, 18, 0, 18), C.Accent)
	codeGlyph.AnchorPoint = Vector2.new(0.5, 0.5)
	local name = UI.Label(card, template.Name, UDim2.new(1, -64, 0, 22), C.Primary, Theme.Fonts.Medium, 13)
	name.Position = UDim2.new(0, 58, 0, 20)
	local category = UI.Label(card, template.Category, UDim2.new(1, -28, 0, 16), C.Accent, Theme.Fonts.Medium, 10)
	category.Position = UDim2.new(0, 14, 0, 58)
	local desc = UI.Label(card, template.Description, UDim2.new(1, -28, 0, 40), C.Secondary, Theme.Fonts.UI, 11)
	desc.Position = UDim2.new(0, 14, 0, 80)
	desc.TextWrapped = true
	desc.TextYAlignment = Enum.TextYAlignment.Top
	local file = UI.Label(card, template.FileName, UDim2.new(1, -28, 0, 18), C.Muted, Theme.Fonts.Code, 10)
	file.Position = UDim2.new(0, 14, 0, 126)
	local use = UI.Button(card, "Use template", function()
		if context.activeProjectId then
			createTemplate(context, template, context.activeProjectId)
		else
			chooseProject(context, template)
		end
	end, { Size = UDim2.new(1, -28, 0, 32), Background = C.Selected, Border = C.Border, TextSize = 11, HoverColor = C.CardRaised })
	use.Position = UDim2.new(0, 14, 1, -44)
	return card
end

function TemplatesPage.Render(parent, context)
	local content = Common.Begin(parent, "Templates", "Start from a maintained template, then edit the file in Lunor's editor.")
	local note = UI.Frame(content, "TemplateNote", UDim2.new(1, 0, 0, 54), C.AccentSoft)
	note.LayoutOrder = 3
	UI.Corner(note, 9)
	local noteText = UI.Label(note, "Templates create real files in the selected project. No file is added until you choose a template.", UDim2.new(1, -28, 1, -16), C.Primary, Theme.Fonts.UI, 11)
	noteText.Position = UDim2.new(0, 14, 0, 8)
	noteText.TextWrapped = true
	local gridFrame = UI.Frame(content, "TemplateGrid", UDim2.new(1, 0, 0, 0), C.Main)
	gridFrame.AutomaticSize = Enum.AutomaticSize.Y
	gridFrame.BackgroundTransparency = 1
	gridFrame.LayoutOrder = 4
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.5, -8, 0, 190)
	grid.CellPadding = UDim2.new(0, 12, 0, 12)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = gridFrame
	for _, template in ipairs(Templates.GetAll()) do
		templateCard(gridFrame, template, context)
	end
end

return TemplatesPage
