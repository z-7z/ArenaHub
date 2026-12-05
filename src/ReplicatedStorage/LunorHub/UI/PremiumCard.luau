local Theme = require(script.Parent.Parent:WaitForChild("Theme"))
local UI = require(script.Parent:WaitForChild("Components"))
local Dialogs = require(script.Parent:WaitForChild("Dialogs"))
local C = Theme.Palette

local PremiumCard = {}

function PremiumCard.Build(parent, context)
	if context.premiumDismissed then
		return nil
	end
	local card = UI.Frame(parent, "PremiumCard", UDim2.new(1, -20, 0, 184), C.Card)
	card.Position = UDim2.new(0, 10, 1, -194)
	UI.Corner(card, 10)
	UI.Stroke(card, C.Border)
	local emblem = UI.Frame(card, "PremiumEmblem", UDim2.new(0, 38, 0, 38), C.Editor, UDim2.new(0, 12, 0, 12))
	UI.Corner(emblem, 8)
	UI.Stroke(emblem, C.Border)
	local icon = UI.Icon(emblem, "sparkles", UDim2.new(0.5, 0, 0.5, 0), UDim2.new(0, 19, 0, 19), C.Accent)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	local close = UI.Button(card, "×", function()
		context.premiumDismissed = true
		context.RefreshSidebar()
	end, { Size = UDim2.new(0, 24, 0, 24), Background = C.Card, TextColor = C.Secondary, TextSize = 18, Corner = 6 })
	close.Position = UDim2.new(1, -34, 0, 8)
	UI.Label(card, "Upgrade To Premium!", UDim2.new(1, -24, 0, 20), C.Primary, Theme.Fonts.Medium, 13).Position = UDim2.new(0, 12, 0, 58)
	local description = UI.Label(card, "Unlock advanced development tools and customize your workspace.", UDim2.new(1, -24, 0, 37), C.Secondary, Theme.Fonts.UI, 11)
	description.Position = UDim2.new(0, 12, 0, 82)
	description.TextWrapped = true
	description.TextYAlignment = Enum.TextYAlignment.Top
	local upgrade = UI.Button(card, "Upgrade Now", function()
		Dialogs.Message(context.gui, "Lunor Premium", "Premium checkout is not enabled. This button is intentionally informational; no payment is collected and no premium entitlement is claimed.", { ConfirmText = "Understood" })
	end, { Size = UDim2.new(1, -24, 0, 34), Background = C.Selected, Border = C.Border, HoverColor = C.CardRaised })
	upgrade.Position = UDim2.new(0, 12, 1, -46)
	return card
end

return PremiumCard
