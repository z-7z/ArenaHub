local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local UI = require(script.Parent.Parent.UI:WaitForChild("Components"))
local Dialogs = require(script.Parent.Parent.UI:WaitForChild("Dialogs"))
local Common = require(script.Parent:WaitForChild("Common"))
local C = Theme.Palette

local Settings = {}

local function settingRow(parent, title, description, valueText, callback)
	local row = UI.Frame(parent, "SettingRow", UDim2.new(1, 0, 0, 62), C.Card)
	UI.Corner(row, 8)
	UI.Stroke(row, C.Border)
	local titleLabel = UI.Label(row, title, UDim2.new(1, -170, 0, 20), C.Primary, Theme.Fonts.Medium, 12)
	titleLabel.Position = UDim2.new(0, 12, 0, 10)
	local desc = UI.Label(row, description, UDim2.new(1, -170, 0, 20), C.Secondary, Theme.Fonts.UI, 10)
	desc.Position = UDim2.new(0, 12, 0, 32)
	local value = UI.Button(row, valueText, callback, { Size = UDim2.new(0, 136, 0, 32), Background = C.Selected, Border = C.Border, TextSize = 11, HoverColor = C.CardRaised })
	value.Position = UDim2.new(1, -148, 0.5, -16)
	return row
end

function Settings.Render(parent, context)
	local content = Common.Begin(parent, "Settings", "Tune your editor. These local preferences apply for this session.")
	local workspaceStorage = context.storageMode == "Local file" and "Workspace files use the runtime's local storage API." or (context.storageMode == "DataStore" and "Workspace files are saved by the Roblox server." or "Workspace files are held in client memory for this session.")
	local section = Common.Section(content, "Editor", workspaceStorage .. " Editor display preferences are client-session only.")
	section.LayoutOrder = 3
	local controls = UI.Frame(section, "EditorSettings", UDim2.new(1, 0, 0, 0), C.Main)
	controls.AutomaticSize = Enum.AutomaticSize.Y
	controls.Position = UDim2.new(0, 0, 0, 58)
	controls.BackgroundTransparency = 1
	UI.ApplyList(controls, 8)
	settingRow(controls, "Auto-save delay", "How long to wait after typing before saving the file.", string.format("%.1f sec", context.autosaveDelay), function()
		local options = { 0.7, 1.2, 2.0, 3.0 }
		local index = table.find(options, context.autosaveDelay) or 2
		context.autosaveDelay = options[index % #options + 1]
		context.Refresh()
	end)
	settingRow(controls, "Code font size", "Change the editor size without altering saved code.", tostring(context.fontSize) .. " px", function()
		context.fontSize = context.fontSize >= 18 and 12 or context.fontSize + 1
		context.Refresh()
	end)
	settingRow(controls, "Line numbers", "Show or hide the editor's line number gutter.", context.showLineNumbers and "Shown" or "Hidden", function()
		context.showLineNumbers = not context.showLineNumbers
		context.Refresh()
	end)
	settingRow(controls, "Word wrap", "Wrap long code lines inside the editor.", context.editorWordWrap and "On" or "Off", function()
		context.editorWordWrap = not context.editorWordWrap
		context.Refresh()
	end)

	local data = UI.Card(content, "Workspace data", "Save the current workspace using its available storage mode, or export a portable JSON backup.", UDim2.new(1, 0, 0, 122))
	data.LayoutOrder = 4
	local save = UI.Button(data, "Save now", function()
		local response = context.Call("save-workspace", {})
		if not response.ok then context.toast(response.error, "error") return end
		if not response.saved then
			context.toast(response.warning or "Workspace remains in memory for this session; no persistent storage is available.", "info")
		elseif response.storageMode == "Local file" then
			context.toast("Workspace saved to the local file.", "success")
		elseif response.storageMode == "DataStore" then
			context.toast("Workspace saved to Roblox DataStore.", "success")
		else
			context.toast("Workspace is available in memory for this session only.", "info")
		end
	end, { Size = UDim2.new(0, 104, 0, 32), Background = C.Accent, TextColor = Color3.new(1, 1, 1), TextSize = 11 })
	save.Position = UDim2.new(0, 18, 0, 80)
	local exportButton = UI.Button(data, "Export backup", function()
		local response = context.Call("export-workspace", {})
		if not response.ok then context.toast(response.error, "error") return end
		Dialogs.Message(context.gui, "Workspace backup", "Copy this JSON to store an external backup.", { Text = response.json })
	end, { Size = UDim2.new(0, 130, 0, 32), Background = C.Selected, Border = C.Border, TextSize = 11 })
	exportButton.Position = UDim2.new(0, 132, 0, 80)
end

return Settings
