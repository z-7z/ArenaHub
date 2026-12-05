local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Theme = require(script.Parent:WaitForChild("Theme"))
local State = require(script.Parent:WaitForChild("State"))
local Utils = require(script.Parent:WaitForChild("Utils"))
local Icons = require(script.Parent:WaitForChild("Icons"))
local Tabs = require(script.Parent:WaitForChild("Tabs"))
local Widgets = require(script.Parent:WaitForChild("Widgets"))

local PALETTE = Theme.Palette
local SIZES = Theme.Sizes
local UI = State.UI

local Window = {}

function Window.SetVisible(visible)
	if UI.Container then
		UI.Container.Visible = visible and true or false
	end
	if UI.ReopenButton then
		UI.ReopenButton.Visible = not visible
	end
end

function Window.ToggleInterface()
	Window.SetVisible(not (UI.Container and UI.Container.Visible))
end

function Window.BuildInterface()
	if State.Built then
		return
	end
	State.Built = true

	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")

	local existing = playerGui:FindFirstChild("TabsBarGUI")
	if existing then
		existing:Destroy()
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "TabsBarGUI"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.DisplayOrder = 20
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = playerGui
	UI.ScreenGui = screenGui

	local container = Instance.new("Frame")
	container.Name = "ScaleContainer"
	container.AnchorPoint = Vector2.new(0.5, 0.5)
	container.Position = UDim2.new(0.5, 0, 0.5, 0)
	container.Size = UDim2.new(0, SIZES.RootWidth, 0, SIZES.RootHeight)
	container.BackgroundTransparency = 1
	container.BorderSizePixel = 0
	container.ZIndex = 1
	container.Parent = screenGui

	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 1
	uiScale.Parent = container
	UI.Scale = uiScale
	UI.Container = container
	UI.SetVisible = Window.SetVisible
	UI.ToggleVisibility = Window.ToggleInterface

	local reopenButton = Utils.CreateButton(screenGui, {
		Size = UDim2.new(0, 46, 0, 46),
		Position = UDim2.new(1, -18, 1, -18),
		AnchorPoint = Vector2.new(1, 1),
		Bg = PALETTE.MainPanel,
		Corner = 12,
		ZIndex = 50,
	})
	reopenButton.Name = "ReopenInterfaceButton"
	reopenButton.Visible = false
	Utils.AddStroke(reopenButton, PALETTE.OuterBorder, 1)
	Icons.Make(reopenButton, "eye", 19, PALETTE.PrimaryText, UDim2.new(0.5, 0, 0.5, 0), Vector2.new(0.5, 0.5), 51)
	reopenButton.MouseEnter:Connect(function()
		Utils.TweenObj(reopenButton, { BackgroundColor3 = PALETTE.Selected }, 0.14)
	end)
	reopenButton.MouseLeave:Connect(function()
		Utils.TweenObj(reopenButton, { BackgroundColor3 = PALETTE.MainPanel }, 0.14)
	end)
	reopenButton.Activated:Connect(Window.ToggleInterface)
	UI.ReopenButton = reopenButton

	local shadow = Instance.new("Frame")
	shadow.Name = "Shadow"
	shadow.AnchorPoint = Vector2.new(0.5, 0.5)
	shadow.Position = UDim2.new(0.5, 0, 0.5, 12)
	shadow.Size = UDim2.new(0, SIZES.RootWidth, 0, SIZES.RootHeight)
	shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	shadow.BackgroundTransparency = 0.45
	shadow.BorderSizePixel = 0
	shadow.ZIndex = 1
	Utils.AddCorner(shadow, SIZES.CornerRoot)
	shadow.Parent = container
	UI.Shadow = shadow

	local root = Instance.new("Frame")
	root.Name = "Root"
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.new(0.5, 0, 0.5, 0)
	root.Size = UDim2.new(0, SIZES.RootWidth, 0, SIZES.RootHeight)
	root.BackgroundColor3 = PALETTE.Background
	root.BorderSizePixel = 0
	root.ClipsDescendants = true
	root.ZIndex = 2
	Utils.AddCorner(root, SIZES.CornerRoot)
	Utils.AddStroke(root, PALETTE.OuterBorder, 1)
	root.Parent = container
	UI.Root = root

	local rail = Instance.new("Frame")
	rail.Name = "Rail"
	rail.Position = UDim2.new(0, 0, 0, 0)
	rail.Size = UDim2.new(0, SIZES.RailWidth, 1, 0)
	rail.BackgroundColor3 = PALETTE.Rail
	rail.BorderSizePixel = 0
	rail.ZIndex = 1
	rail.Parent = root
	UI.Rail = rail

	local railDivider = Instance.new("Frame")
	railDivider.Name = "RailDivider"
	railDivider.Position = UDim2.new(0, SIZES.RailWidth, 0, 0)
	railDivider.Size = UDim2.new(0, 1, 1, 0)
	railDivider.BackgroundColor3 = PALETTE.BorderSoft
	railDivider.BorderSizePixel = 0
	railDivider.ZIndex = 2
	railDivider.Parent = root

	local logo = Instance.new("Frame")
	logo.Name = "Logo"
	logo.Size = UDim2.new(0, 38, 0, 38)
	logo.Position = UDim2.new(0, (SIZES.RailWidth - 38) / 2, 0, 14)
	logo.BackgroundColor3 = PALETTE.White
	logo.BorderSizePixel = 0
	logo.ZIndex = 2
	Utils.AddCorner(logo, 11)
	logo.Parent = rail
	Icons.Make(logo, "settings", 24, Utils.Hex("#151515"), UDim2.new(0.5, 0, 0.5, 0), Vector2.new(0.5, 0.5), 3)
	UI.Logo = logo

	Tabs.BuildRailItems(State.RailDefinitions)

	local sidebar = Instance.new("Frame")
	sidebar.Name = "Sidebar"
	sidebar.Position = UDim2.new(0, SIZES.RailWidth, 0, 0)
	sidebar.Size = UDim2.new(0, SIZES.SidebarWidth, 1, 0)
	sidebar.BackgroundColor3 = PALETTE.Sidebar
	sidebar.BorderSizePixel = 0
	sidebar.ZIndex = 1
	sidebar.Parent = root
	UI.Sidebar = sidebar

	UI.CasesLabel = Utils.CreateLabel(sidebar, {
		Text = "Navigation",
		Font = Enum.Font.GothamBold,
		TextSize = 17,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(0, 160, 0, 30),
		Position = UDim2.new(0, 16, 0, 12),
		ZIndex = 2,
	})

	local sidebarScroll = Instance.new("ScrollingFrame")
	sidebarScroll.Name = "SidebarScroll"
	sidebarScroll.BackgroundTransparency = 1
	sidebarScroll.BorderSizePixel = 0
	sidebarScroll.Position = UDim2.new(0, 0, 0, 54)
	sidebarScroll.Size = UDim2.new(1, 0, 1, -54)
	sidebarScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	sidebarScroll.ScrollBarThickness = 0
	sidebarScroll.ZIndex = 1
	sidebarScroll.Parent = sidebar
	UI.SidebarScroll = sidebarScroll

	local mainX = SIZES.RailWidth + SIZES.SidebarWidth + SIZES.MainMargin
	local mainPanel = Instance.new("Frame")
	mainPanel.Name = "MainPanel"
	mainPanel.Position = UDim2.new(0, mainX, 0, SIZES.MainMargin)
	mainPanel.Size = UDim2.new(1, -(mainX + SIZES.MainMargin), 1, -(SIZES.MainMargin * 2))
	mainPanel.BackgroundColor3 = PALETTE.MainPanel
	mainPanel.BorderSizePixel = 0
	mainPanel.ClipsDescendants = true
	mainPanel.ZIndex = 1
	Utils.AddCorner(mainPanel, SIZES.CornerMain)
	Utils.AddStroke(mainPanel, PALETTE.Border, 1)
	mainPanel.Parent = root
	UI.MainPanel = mainPanel

	UI.Breadcrumb1 = Utils.CreateLabel(mainPanel, {
		Text = "Workspace",
		Font = Enum.Font.Gotham,
		TextSize = 13,
		Color = PALETTE.SecondaryText,
		Size = UDim2.new(0, 170, 0, 42),
		Position = UDim2.new(0, 20, 0, 2),
		ZIndex = 2,
	})
	UI.BreadcrumbSlash = Utils.CreateLabel(mainPanel, {
		Text = "/",
		Font = Enum.Font.Gotham,
		TextSize = 13,
		Color = PALETTE.MutedIcon,
		Size = UDim2.new(0, 14, 0, 42),
		Position = UDim2.new(0, 194, 0, 2),
		ZIndex = 2,
	})
	UI.Breadcrumb2 = Utils.CreateLabel(mainPanel, {
		Text = "Select a tab",
		Font = Enum.Font.GothamSemibold,
		TextSize = 13,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(0, 320, 0, 42),
		Position = UDim2.new(0, 212, 0, 2),
		ZIndex = 2,
	})

	local hideButton = Utils.CreateButton(mainPanel, {
		Size = UDim2.new(0, 34, 0, 34),
		Position = UDim2.new(1, -16, 0, 6),
		AnchorPoint = Vector2.new(1, 0),
		Bg = PALETTE.InputBg,
		Corner = 9,
		ZIndex = 10,
	})
	hideButton.Name = "HideInterfaceButton"
	Utils.AddStroke(hideButton, PALETTE.Border, 1)
	Icons.Make(hideButton, "eye", 16, PALETTE.SecondaryText, UDim2.new(0.5, 0, 0.5, 0), Vector2.new(0.5, 0.5), 11)
	hideButton.MouseEnter:Connect(function()
		Utils.TweenObj(hideButton, { BackgroundColor3 = PALETTE.Selected }, 0.14)
	end)
	hideButton.MouseLeave:Connect(function()
		Utils.TweenObj(hideButton, { BackgroundColor3 = PALETTE.InputBg }, 0.14)
	end)
	hideButton.Activated:Connect(function()
		Window.SetVisible(false)
	end)
	UI.HideButton = hideButton

	local headerDivider = Instance.new("Frame")
	headerDivider.Name = "HeaderDivider"
	headerDivider.Position = UDim2.new(0, 20, 0, 46)
	headerDivider.Size = UDim2.new(1, -40, 0, 1)
	headerDivider.BackgroundColor3 = PALETTE.Divider
	headerDivider.BorderSizePixel = 0
	headerDivider.ZIndex = 1
	headerDivider.Parent = mainPanel

	UI.Title = Utils.CreateLabel(mainPanel, {
		Text = "Select a tab",
		Font = Enum.Font.GothamBold,
		TextSize = 30,
		Color = PALETTE.PrimaryText,
		Size = UDim2.new(0, 640, 0, 38),
		Position = UDim2.new(0, 20, 0, 58),
		ZIndex = 2,
	})

	UI.Subtitle = Utils.CreateLabel(mainPanel, {
		Text = "Create groups, tabs, sections and controls through the library API.",
		Font = Enum.Font.Gotham,
		TextSize = 14,
		Color = PALETTE.SecondaryText,
		Size = UDim2.new(0, 760, 0, 20),
		Position = UDim2.new(0, 20, 0, 100),
		ZIndex = 2,
	})

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Position = UDim2.new(0, 0, 0, 126)
	content.Size = UDim2.new(1, 0, 1, -126)
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.ZIndex = 1
	content.Parent = mainPanel
	UI.Content = content

	UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseMovement
			and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if Widgets.HandleInputChanged(input) then
			return
		end
		Tabs.HandleInputChanged(input)
	end)
	UserInputService.InputEnded:Connect(function(input)
		Widgets.HandleInputEnded(input)
		Tabs.HandleInputEnded(input)
	end)
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		Widgets.HandleInputBegan(input, gameProcessed)
	end)

	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			Tabs.RefreshResponsive()
		end)
	end
	Tabs.RefreshResponsive()
end

return Window
