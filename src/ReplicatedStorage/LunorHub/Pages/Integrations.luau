local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local UI = require(script.Parent.Parent.UI:WaitForChild("Components"))
local Dialogs = require(script.Parent.Parent.UI:WaitForChild("Dialogs"))
local Common = require(script.Parent:WaitForChild("Common"))
local C = Theme.Palette

local Integrations = {}

function Integrations.Render(parent, context)
	local content = Common.Begin(parent, "Integrations", "Connect Lunor to Roblox's supported storage and portable project formats.")
	local isDataStore = context.storageMode == "DataStore"
	local isLocalFile = context.storageMode == "Local file"
	local cardTitle = isLocalFile and "Local file storage" or (isDataStore and "Roblox DataStore" or "Session memory")
	local cardSubtitle = isLocalFile and "Executor local-file APIs are available." or (isDataStore and "Roblox persistent storage is available." or "No persistent storage API is available.")
	local dataCard = UI.Card(content, cardTitle, cardSubtitle, UDim2.new(1, 0, 0, 152))
	dataCard.LayoutOrder = 3
	local statusText = context.persistent and "●  Connected" or "●  Not available"
	local status = UI.Label(dataCard, statusText, UDim2.new(0, 180, 0, 22), context.persistent and C.Success or C.Warning, Theme.Fonts.Medium, 12)
	status.Position = UDim2.new(0, 18, 0, 79)
	local detailText = isLocalFile
		and "Workspace JSON is written through local file APIs provided by the runtime. It is stored on this device, not in Roblox DataStore or on a server."
		or (isDataStore
			and "Roblox DataStore is server-side. Enable Studio API access for Studio testing; live experiences must be published and allowed to use DataStores."
			or (context.storageMode == "Memory only" and "Changes are held in server memory only and will be lost when this server session ends."
				or "Changes are held in client memory only and will be lost when this client session ends."))
	local details = UI.Label(dataCard, detailText, UDim2.new(1, -36, 0, 40), C.Secondary, Theme.Fonts.UI, 11)
	details.Position = UDim2.new(0, 18, 0, 104)
	details.TextWrapped = true
	details.TextYAlignment = Enum.TextYAlignment.Top

	local backup = UI.Card(content, "Portable backups", "Import and export use Lunor Hub's versioned JSON format.", UDim2.new(1, 0, 0, 118))
	backup.LayoutOrder = 4
	local exportButton = UI.Button(backup, "Export workspace", function()
		local result = context.Call("export-workspace", {})
		if not result.ok then context.toast(result.error, "error") return end
		Dialogs.Message(context.gui, "Workspace backup", "Copy this JSON and keep it somewhere safe.", { Text = result.json })
	end, { Size = UDim2.new(0, 138, 0, 32), Background = C.Selected, Border = C.Border, TextSize = 11 })
	exportButton.Position = UDim2.new(0, 18, 0, 80)
	local import = UI.Button(backup, "Import workspace", function()
		context.Navigate("Library")
		context.toast("Use Import Project in the Script Library to paste a Lunor JSON backup.", "info")
	end, { Size = UDim2.new(0, 138, 0, 32), Background = C.Selected, Border = C.Border, TextSize = 11 })
	import.Position = UDim2.new(0, 166, 0, 80)

	local note = UI.Card(content, "External services", nil, UDim2.new(1, 0, 0, 104))
	note.LayoutOrder = 5
	UI.Label(note, "There are no fake integrations or payment providers in this build. Additional services can be added through server-side modules and explicitly configured credentials in Roblox—not pasted into client code.", UDim2.new(1, -36, 0, 48), C.Secondary, Theme.Fonts.UI, 11).Position = UDim2.new(0, 18, 0, 44)
end

return Integrations
