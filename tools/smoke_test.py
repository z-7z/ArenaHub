#!/usr/bin/env python3
import pathlib
import sys

from lupa import LuaRuntime

ROOT = pathlib.Path(__file__).resolve().parent.parent
MOCK = ROOT / "tools" / "mock_roblox.lua"
BUNDLE = ROOT / "dist" / "ArenaGui.luau"

SCENARIO = r"""
local Arena = load(ARENA_SOURCE)()
local results = {}
local failures = 0

local function check(name, callback)
    local ok, err = pcall(callback)
    if ok then
        table.insert(results, "PASS " .. name)
    else
        failures = failures + 1
        table.insert(results, "FAIL " .. name .. " :: " .. tostring(err))
    end
end

check("version", function()
    assert(Arena.Version == "1.0.0", "version mismatch")
    assert(Arena.Name == "Arena Gui", "name mismatch")
end)

local window
check("create window", function()
    window = Arena:CreateWindow({
        Name = "Arena Hub",
        Subtitle = "Premium Interface",
        Theme = "Dark",
        PrivateAccess = "HRID Private Access",
        ToggleKeybind = Enum.KeyCode.RightShift,
    })
    assert(window and window.Root, "window missing root")
end)

local section
local components = {}
check("create tab and section", function()
    local tab = window:CreateTab({ Name = "Main", Icon = "home" })
    section = tab:CreateSection("General")
    assert(section and section.Frame, "section missing")
end)

check("label paragraph divider", function()
    components.label = section:CreateLabel({ Text = "Welcome to Arena Gui", Bold = true })
    components.paragraph = section:CreateParagraph("A full featured paragraph that explains the library capabilities.")
    components.divider = section:CreateDivider()
end)

check("button", function()
    local clicks = 0
    components.button = section:CreateButton({
        Name = "Example Button",
        Icon = "sparkle",
        Callback = function()
            clicks = clicks + 1
        end,
    })
    local overlay = components.button.Frame:FindFirstChild("Hitbox")
    overlay.MouseButton1Click:Fire()
    assert(clicks == 1, "button callback did not fire")
    components.button:SetText("Renamed")
    assert(components.button:Get() == "Renamed", "button text not updated")
end)

check("primary button", function()
    components.primary = section:CreateButton({
        Name = "Create a Report",
        Style = "Primary",
        Icon = "arrow-up-right",
        Callback = function() end,
    })
end)

check("toggle", function()
    local last
    components.toggle = section:CreateToggle({
        Name = "Example Toggle",
        Default = false,
        Callback = function(value)
            last = value
        end,
    })
    assert(components.toggle:Get() == false, "toggle default mismatch")
    components.toggle:Set(true)
    assert(components.toggle:Get() == true, "toggle set failed")
    assert(last == true, "toggle callback missing")
    local overlay = components.toggle.Frame:FindFirstChild("Hitbox")
    overlay.MouseButton1Click:Fire()
    assert(components.toggle:Get() == false, "toggle click failed")
end)

check("slider", function()
    local last
    components.slider = section:CreateSlider({
        Name = "Example Slider",
        Min = 0,
        Max = 100,
        Default = 50,
        Suffix = "%",
        Callback = function(value)
            last = value
        end,
    })
    assert(components.slider:Get() == 50, "slider default mismatch")
    components.slider:Set(73)
    assert(components.slider:Get() == 73, "slider set failed: " .. tostring(components.slider:Get()))
    assert(last == 73, "slider callback missing")
    components.slider:SetRange(0, 10, 1)
    assert(components.slider:Get() == 10, "slider range clamp failed")
end)

check("dropdown", function()
    local last
    components.dropdown = section:CreateDropdown({
        Name = "Example Dropdown",
        Options = { "Option 1", "Option 2", "Option 3" },
        Default = "Option 2",
        Callback = function(value)
            last = value
        end,
    })
    assert(components.dropdown:Get() == "Option 2", "dropdown default mismatch")
    components.dropdown:Set("Option 3")
    assert(components.dropdown:Get() == "Option 3", "dropdown set failed")
    assert(last == "Option 3", "dropdown callback missing")
    components.dropdown:Open()
    components.dropdown:Close()
    components.dropdown:SetOptions({ "Option 3" })
end)

check("multi dropdown", function()
    components.multi = section:CreateMultiDropdown({
        Name = "Notifications",
        Options = { "Payroll", "Employees", "Reports" },
        Default = { "Payroll" },
        Callback = function() end,
    })
    local values = components.multi:Get()
    assert(#values == 1 and values[1] == "Payroll", "multi default mismatch")
    components.multi:Set({ "Payroll", "Reports" })
    values = components.multi:Get()
    assert(#values == 2, "multi set failed")
    components.multi:Open()
    components.multi:Close()
end)

check("input", function()
    local last
    components.input = section:CreateInput({
        Name = "Display name",
        Default = "Arena Gui",
        Placeholder = "Type here...",
        Callback = function(value)
            last = value
        end,
    })
    assert(components.input:Get() == "Arena Gui", "input default mismatch")
    components.input:Set("Updated")
    assert(components.input:Get() == "Updated", "input set failed")
    assert(last == "Updated", "input callback missing")
end)

check("textbox", function()
    components.textbox = section:CreateTextbox({
        Name = "Notes",
        Placeholder = "Write something...",
        Callback = function() end,
    })
    components.textbox:Set("Line one")
    assert(components.textbox:Get() == "Line one", "textbox set failed")
end)

check("keybind", function()
    local name
    components.keybind = section:CreateKeybind({
        Name = "Toggle interface",
        Default = Enum.KeyCode.RightShift,
        Callback = function(value)
            name = value
        end,
    })
    local current = components.keybind:Get()
    assert(current == "Right Shift", "keybind label mismatch: " .. tostring(current))
    components.keybind:Set(Enum.KeyCode.F)
    assert(components.keybind:Get() == "F", "keybind set failed")
    assert(name == "F", "keybind callback missing")
end)

check("color picker", function()
    components.color = section:CreateColorPicker({
        Name = "Accent",
        Default = "#A855F7",
        Callback = function() end,
    })
    local colour = components.color:Get()
    assert(colour, "colour missing")
    assert(components.color:GetHex() == "#a855f7", "hex mismatch: " .. tostring(components.color:GetHex()))
    components.color:Set(Color3.fromRGB(255, 0, 0))
    assert(components.color:GetHex() == "#ff0000", "colour set failed")
    components.color:Open()
    components.color:Close()
end)

check("search bar", function()
    local last
    components.search = section:CreateSearchBar({
        Placeholder = "Search components...",
        OnChanged = function(value)
            last = value
        end,
    })
    components.search:Set("payroll")
    assert(components.search:Get() == "payroll", "search set failed")
    assert(last == "payroll", "search callback missing")
end)

check("image", function()
    components.image = section:CreateImage({
        Image = "rbxassetid://123456",
        Height = 96,
        Caption = "Workspace",
    })
    assert(components.image:GetImage() == "rbxassetid://123456", "image source mismatch")
end)

check("search filtering", function()
    Arena.Search:SetQuery("Toggle")
    assert(Arena.Search:GetQuery() == "Toggle", "search query mismatch")
    local toggleVisible = components.toggle.Frame.Visible
    local imageVisible = components.image.Frame.Visible
    assert(toggleVisible == true, "matching component hidden")
    assert(imageVisible == false, "non matching component visible")
    Arena.Search:SetQuery("")
    assert(components.image.Frame.Visible == true, "search reset failed")
end)

check("themes", function()
    for _, name in ipairs({ "Midnight", "Amethyst", "Light", "Dark" }) do
        Arena:SetTheme(name)
        assert(Arena:GetTheme() == name, "theme switch failed: " .. name)
    end
    Arena:SetAccent("#0EA5E9")
    assert(Arena.Theme:Get("Accent"), "accent missing")
    local cycled = Arena:CycleTheme()
    assert(type(cycled) == "string", "cycle theme failed")
end)

check("notifications", function()
    local handle = Arena:Notify({
        Title = "Arena Gui",
        Description = "Library successfully loaded.",
        Duration = 5,
    })
    assert(handle and handle.Dismiss, "notification handle missing")
    assert(#Arena:GetNotifications() >= 1, "notification history missing")
    handle.Dismiss()
    Arena:SetNotificationPosition("BottomRight")
    Arena:Notify({ Title = "Update", Kind = "success", Duration = 1 })
end)

check("actions and header", function()
    local tab = window:GetTabs()[1]
    local action = tab:AddAction({
        Name = "Create a Report",
        Style = "Primary",
        Icon = "arrow-up-right",
        Callback = function() end,
    })
    action:SetVisible(true)
    window:SelectTab(tab)
    assert(window:GetActiveTab() == tab, "active tab mismatch")
    window:SetTitle("Arena Hub")
    window:FocusSearch()
end)

check("dashboard", function()
    local dashboardTab = window:CreateDashboard({
        Name = "Overview",
        Icon = "chart",
        Welcome = "Welcome back, Athan",
        OnCreateReport = function() end,
    })
    assert(dashboardTab and #dashboardTab.Sections >= 0, "dashboard tab missing")
    window:SelectTab(dashboardTab)
end)

check("window state", function()
    window:Minimize()
    assert(window.Minimized == true, "minimize failed")
    window:Restore()
    assert(window.Minimized == false, "restore failed")
    window:Close()
    assert(window.Opened == false, "close failed")
    window:Open()
    assert(window.Opened == true, "open failed")
    window:Toggle()
    window:Toggle()
    assert(window:IsCompactViewport() == false or window:IsCompactViewport() == true, "compact state missing")
end)

check("state", function()
    Arena.State:Set("example", 5)
    assert(Arena.State:Get("example") == 5, "state failed")
    local received
    local connection = Arena.State:Bind("example", function(value)
        received = value
    end, false)
    Arena.State:Set("example", 9)
    assert(received == 9, "state binding failed")
    connection:Disconnect()
end)

check("popups", function()
    window:ToggleNotifications()
    assert(window.ActivePopup ~= nil, "notifications popup missing")
    window:ToggleProfile()
    assert(window.ActivePopup ~= nil, "profile popup missing")
    window:ToggleProfile()
    assert(window.ActivePopup == nil, "popup toggle close failed")
    window:ToggleNotifications()
    window:ClosePopup()
    assert(window.ActivePopup == nil, "popup close failed")
end)

check("dropdown interaction", function()
    components.dropdown:Open()
    local menu = components.dropdown.Menu
    assert(menu, "menu missing")
    local item
    for _, child in ipairs(menu:GetDescendants()) do
        if child.ClassName == "TextButton" and child.Name == "Option 3" then
            item = child
            break
        end
    end
    assert(item, "menu item missing")
    item.MouseButton1Click:Fire()
    assert(components.dropdown:Get() == "Option 3", "dropdown selection failed")
    assert(components.dropdown.Menu == nil, "menu did not close")
end)

check("misc api", function()
    components.slider:SetRange(0, 10, 1)
    components.slider:Set(99)
    assert(components.slider:Get() == 10, "slider clamp failed")
    components.input:Set("Value")
    assert(components.input:Get() == "Value", "input set failed")
    components.textbox:Set("Note")
    assert(components.textbox:Get() == "Note", "textbox set failed")
    Arena:SetNotificationPosition("BottomLeft")
    assert(Arena.Notifications:GetPosition() == "BottomLeft", "notification position failed")
    Arena:SetNotificationPosition("TopRight")
    components.color:Open()
    assert(components.color.Panel ~= nil, "color panel missing")
    components.color:Close()
    assert(components.color.Panel == nil, "color panel not closed")
    local popup = window:OpenPopup("Test", 200, 100, function() end)
    assert(popup ~= nil and window.ActivePopup == popup, "popup open failed")
    window:ClosePopup()
    assert(window.ActivePopup == nil, "popup close failed")
end)

check("settings page", function()
    local before = #window:GetTabs()
    local settingsTab = window:CreateSettings({ Name = "Preferences" })
    assert(#window:GetTabs() == before + 1, "settings tab missing")
    assert(#settingsTab.Sections >= 4, "settings sections missing")
    window:SelectTab(settingsTab)
    assert(window:GetActiveTab() == settingsTab, "settings tab not selected")
    window:SelectTab(window:GetTabs()[1])
end)

check("multi dropdown interaction", function()
    components.multi:Open()
    local menu = components.multi.Menu
    assert(menu ~= nil, "multi menu missing")
    local target
    for _, child in ipairs(Mock.findAllOfClass("TextButton", menu)) do
        if child.Name == "Employees" then
            target = child
            break
        end
    end
    assert(target ~= nil, "multi menu item missing")
    target.MouseButton1Click:Fire()
    local values = components.multi:Get()
    local found = false
    for _, value in ipairs(values) do
        if value == "Employees" then
            found = true
        end
    end
    assert(found, "multi toggle failed")
    components.multi:Close()
end)

check("keybind recording", function()
    components.keybind:StartRecording()
    assert(components.keybind.Recording == true, "recording did not start")
    local inputService = game:GetService("UserInputService")
    inputService.InputBegan:Fire({
        KeyCode = Enum.KeyCode.G,
        UserInputType = Enum.UserInputType.Keyboard,
    }, false)
    assert(components.keybind:Get() == "G", "recorded key mismatch: " .. tostring(components.keybind:Get()))
    assert(Arena.ToggleSuspended == false, "toggle stayed suspended")
end)

check("toggle keybind", function()
    local openedBefore = window.Opened
    game:GetService("UserInputService").InputBegan:Fire({
        KeyCode = Enum.KeyCode.RightShift,
        UserInputType = Enum.UserInputType.Keyboard,
    }, false)
    assert(window.Opened ~= openedBefore, "toggle keybind did not toggle window")
    game:GetService("UserInputService").InputBegan:Fire({
        KeyCode = Enum.KeyCode.RightShift,
        UserInputType = Enum.UserInputType.Keyboard,
    }, false)
end)

check("dashboard interactions", function()
    local dashboardTab = window:GetTabs()[2]
    window:SelectTab(dashboardTab)
    local seeMore
    local employeesTab
    local sortButton
    local searchBox
    for _, child in ipairs(window.Root:GetDescendants()) do
        if child.ClassName == "TextButton" and child.Name == "SeeMore" then
            seeMore = child
        elseif child.ClassName == "TextButton" and child.Name == "Employees" then
            employeesTab = child
        elseif child.ClassName == "TextButton" and child.Name == "Sort" then
            sortButton = child
        elseif child.ClassName == "TextBox" and child.Name == "Search" then
            searchBox = child
        end
    end
    assert(seeMore and employeesTab and sortButton and searchBox, "dashboard controls missing")
    seeMore.MouseButton1Click:Fire()
    employeesTab.MouseButton1Click:Fire()
    sortButton.MouseButton1Click:Fire()
    searchBox.Text = "Darlene"
    searchBox.Text = ""
end)

check("tooltips", function()
    local target = components.button.Frame:FindFirstChild("Hitbox")
    target.MouseEnter:Fire()
    target.MouseLeave:Fire()
end)

check("window tabs", function()
    assert(#window:GetTabs() >= 2, "tabs missing")
    assert(window:GetActiveTab() ~= nil, "active tab missing")
    assert(window:GetGui() ~= nil, "gui missing")
    window:SetTitle("Renamed Window")
    assert(window.TitleLabel.Text == "Renamed Window", "title not updated")
end)

check("minimize", function()
    window:Minimize()
    assert(window.Minimized == true, "minimize failed")
    window:Restore()
    assert(window.Minimized == false, "restore failed")
end)

check("accent reset", function()
    Arena:SetAccent("#0EA5E9")
    assert(Arena.Theme:Hex("Accent") == "#0ea5e9", "accent not applied")
    Arena:SetTheme("Midnight")
    assert(Arena.Theme:Hex("Accent") == "#6366f1", "theme accent not restored")
    Arena:SetTheme("Dark")
    assert(Arena.Theme:Hex("Accent") == "#a855f7", "dark accent mismatch")
end)

check("custom theme", function()
    Arena:RegisterTheme("Sunset", {
        Background = "#0B0708",
        Surface = "#171012",
        Accent = "#F97316",
        AccentSecond = "#EC4899",
    })
    Arena:SetTheme("Sunset")
    assert(Arena:GetTheme() == "Sunset", "custom theme not applied")
    Arena:SetTheme("Dark")
    assert(Arena:GetTheme() == "Dark", "theme reset failed")
end)

check("notification history", function()
    local before = #Arena:GetNotifications()
    local toast = Arena:Notify({ Title = "History", Description = "Tracked", Duration = 3 })
    assert(#Arena:GetNotifications() == before + 1, "notification not tracked")
    toast:Dismiss()
end)

check("dropdown options", function()
    components.dropdown:SetOptions({ "Alpha", "Beta" })
    assert(components.dropdown:Get() == "Alpha", "options reset failed")
    components.dropdown:Set("Beta")
    assert(components.dropdown:Get() == "Beta", "option selection failed")
end)

check("state store", function()
    Arena.State:Set("testKey", 7)
    assert(Arena.State:Get("testKey", 0) == 7, "state set failed")
    Arena.State:ToggleFlag("testFlag")
    assert(Arena.State:GetFlag("testFlag") == true, "flag toggle failed")
end)

check("compact layout", function()
    local camera = game:GetService("Workspace").CurrentCamera
    local previous = camera.ViewportSize
    camera.ViewportSize = Vector2.new(390, 844)
    local compactWindow = Arena:CreateWindow({ Name = "Compact", Theme = "Dark" })
    assert(compactWindow:IsCompactViewport() == true, "compact viewport not detected")
    assert(compactWindow.BaseSize.X <= 390, "compact width overflows the screen")
    assert(compactWindow.BaseSize.Y <= 844, "compact height overflows the screen")
    assert(compactWindow.Scale.Scale == 1, "compact window should not scale down")
    assert(compactWindow.Stage.Size.X.Scale == 1, "stage must stay full screen")
    assert(compactWindow.Root.Position.X.Scale == 0.5, "window must stay centered")
    assert(compactWindow.Titlebar.Size.Y.Offset <= 52, "compact titlebar too tall")
    assert(compactWindow.ActionHost.Visible == false, "compact header actions must hide")
    assert(compactWindow.ThemeLabel == nil, "compact titlebar must use the icon only")
    local search = compactWindow.SearchFrame
    assert(search.Position.X.Offset + search.Size.X.Offset <= compactWindow.BaseSize.X - 186, "compact search overlaps the titlebar controls")
    assert(compactWindow.Launcher ~= nil, "compact launcher missing")
    assert(compactWindow.Launcher.Visible == false, "launcher must hide while open")
    compactWindow:Close()
    assert(compactWindow.Launcher.Visible == true, "launcher must appear when closed")
    compactWindow:Open()
    assert(compactWindow.Launcher.Visible == false, "launcher must hide on reopen")
    compactWindow:Minimize()
    assert(compactWindow.Root.Size.Y.Offset == compactWindow.TitlebarHeight, "minimize height mismatch")
    compactWindow:Restore()
    assert(compactWindow.Root.Size.Y.Offset == compactWindow.BaseSize.Y, "restore height mismatch")
    local compactTab = compactWindow:CreateTab({ Name = "Home", Icon = "home" })
    compactWindow:SelectTab(compactTab)
    local compactSection = compactTab:CreateSection("General")
    compactSection:CreateButton({ Name = "Tap", Callback = function() end })
    local compactDashboard = compactWindow:CreateDashboard({ Name = "Overview" })
    assert(compactDashboard and compactDashboard.Page, "compact dashboard failed")
    compactWindow:Destroy()
    camera.ViewportSize = previous
end)

check("property validation", function()
    local rejected = pcall(function()
        window.Root.ClipDescendants = true
    end)
    assert(rejected == false, "mock must reject invalid properties")
    window.Root.ClipsDescendants = true
    assert(window.Root.ClipsDescendants == true, "valid property must be stored")
end)

check("destroy", function()
    window:Destroy()
    Arena:Destroy()
    Arena:Destroy()
    assert(#Arena:GetWindows() == 0, "window not released")
end)

local summary = {}
table.insert(summary, string.rep("=", 60))
for _, line in ipairs(results) do
    table.insert(summary, line)
end
table.insert(summary, string.rep("=", 60))
table.insert(summary, ("%d checks, %d failures"):format(#results, failures))
return table.concat(summary, "\n")
"""


def main():
    if not BUNDLE.exists():
        print("bundle missing, run tools/build.py first", file=sys.stderr)
        return 1

    lua = LuaRuntime(unpack_returned_tuples=True)
    lua.execute("fake_clock = 0")
    lua.execute("local realClock = os.clock; os.clock = function() fake_clock = fake_clock + 0.12; return fake_clock end")
    lua.globals().MOCK_SOURCE = MOCK.read_text(encoding="utf-8")
    lua.execute("Mock = load(MOCK_SOURCE)()")
    lua.execute("Mock.install()")
    lua.globals().ARENA_SOURCE = BUNDLE.read_text(encoding="utf-8")

    try:
        output = lua.execute(SCENARIO)
    except Exception as error:
        print("smoke test crashed:")
        print(error)
        return 1

    print(output)

    example_scenario = pathlib.Path("/tmp/example_scenario.lua")
    if not example_scenario.exists():
        example_scenario = ROOT / "tools" / "example_scenario.lua"

    runtime = LuaRuntime(unpack_returned_tuples=True)
    runtime.execute("fake_clock = 0")
    runtime.execute("local realClock = os.clock; os.clock = function() fake_clock = fake_clock + 0.12; return fake_clock end")
    runtime.execute("setmetatable(_G, { __index = function(_, key) error('undefined global: ' .. tostring(key), 2) end })")
    runtime.execute("setmetatable(_G, { __index = function(_, key) error('undefined global: ' .. tostring(key), 2) end })")
    runtime.globals().MOCK_SOURCE = MOCK.read_text(encoding="utf-8")
    runtime.execute("Mock = load(MOCK_SOURCE)()")
    runtime.execute("Mock.install()")
    runtime.globals().ARENA_SOURCE = BUNDLE.read_text(encoding="utf-8")
    runtime.globals().EXAMPLE_PATHS = runtime.table(
        *[str(path) for path in sorted((ROOT / "examples").glob("*.luau"))]
    )
    example_output = runtime.execute(example_scenario.read_text(encoding="utf-8"))
    print(example_output)

    failures = 0
    for line in f"{output}\n{example_output}".splitlines():
        if line.startswith("FAIL"):
            failures += 1
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
