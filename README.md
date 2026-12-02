# Arena Gui

**A premium, modular Roblox interface library — by Arena Team.**

Arena Gui is a complete dashboard-grade UI framework for Roblox. It ships a dark, rounded, gradient-accented design system, a reusable component library, a draggable window with real motion, notifications, tooltips, live theming and a full dashboard builder. Every component is drawn from native Roblox instances — no HTML, CSS, browsers or external images at runtime.

A 1:1 interactive **HTML / CSS / JavaScript prototype** is included in `web-prototype/` and mirrors the Luau runtime component by component.

---

## Highlights

- Premium dark dashboard aesthetic with four built-in themes and custom theme support.
- Native Luau implementation: Frames, TextLabels, UIGradient, UIStroke, TweenService and UserInputService only.
- 18 reusable components with a consistent, chainable API.
- Draggable, minimizable, closable window with animated open/close, fit-to-screen scaling and a dedicated phone layout.
- Complete dashboard and settings page builders (stat cards, payroll timeline, expense chart, payroll table, live appearance controls).
- Notification service with history, four corner positions, progress bars and hover pause.
- Custom tooltips, global search filtering, keybind recording and a toggle hotkey.
- Strict module separation, cleanup discipline and safe handling of invalid configuration.
- Fully working examples and an automated smoke test suite.

---

## Repository layout

```
Arena-Gui/
├── src/
│   ├── init.luau                 Public entry point
│   ├── Core/
│   │   ├── Window.luau           Window, titlebar, sidebar, popups
│   │   ├── Tabs.luau             Tabs, rail items, header actions
│   │   ├── Dashboard.luau        Dashboard page builder
│   │   ├── SettingsPage.luau     Settings page builder
│   │   ├── Theme.luau            Palettes, accents, bindings
│   │   └── State.luau            Shared keyed state
│   ├── Components/
│   │   ├── Base.luau             Shared row/registration layer
│   │   ├── Section.luau          Card container + component factory
│   │   ├── Button.luau           Toggle.luau           Slider.luau
│   │   ├── Dropdown.luau         MultiDropdown.luau    Input.luau
│   │   ├── Textbox.luau          Keybind.luau          Label.luau
│   │   ├── Paragraph.luau        Divider.luau          ColorPicker.luau
│   │   ├── SearchBar.luau        Image.luau
│   ├── Services/
│   │   ├── Notifications.luau    Toast service + history
│   │   ├── Animations.luau       Tweens, ripples, counting
│   │   ├── Tooltips.luau         Hover tooltips
│   │   └── Search.luau           Query/filter service
│   └── Utilities/
│       ├── Helpers.luau          Instance/colour/number helpers
│       ├── Icons.luau            Procedural icon renderer
│       ├── Events.luau           Signal implementation
│       ├── Cleanup.luau          Connection/instance cleanup
│       └── Dragging.luau         Viewport-clamped window dragging
├── examples/
│   ├── Basic.luau
│   ├── Advanced.luau
│   └── FullDemo.luau
├── web-prototype/
│   ├── index.html
│   ├── css/                      tokens, base, layout, components, pages
│   └── js/                       core, components, services, pages
├── tools/
│   ├── build.py                  Bundles src/ into dist/
│   ├── smoke_test.py             Automated runtime test suite
│   ├── mock_roblox.lua           Headless Roblox API mock
│   └── example_scenario.lua      Example runner
└── dist/ArenaGui.luau            Generated single-file distribution
```

`src/` is authored as independent modules. `tools/build.py` compiles them into the single-file distribution that `loadstring` can execute inside Roblox.

```bash
python3 tools/build.py
```

The generated bundle is written to `dist/ArenaGui.luau` (all 32 modules, roughly 230 KB).

---

## Quick start

```lua
local Arena = loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/ArenaHub/main/dist/ArenaGui.luau"))()

local Window = Arena:CreateWindow({
	Name = "Arena Hub",
	Subtitle = "Premium Interface",
	Theme = "Dark",
	ToggleKeybind = Enum.KeyCode.RightShift,
})

local Tab = Window:CreateTab({ Name = "Main", Icon = "home" })
local Section = Tab:CreateSection("General")

Section:CreateButton({
	Name = "Example Button",
	Callback = function()
		print("Button clicked")
	end,
})

Arena:Notify({
	Title = "Arena Gui",
	Description = "Library successfully loaded.",
	Duration = 5,
})
```

Press **Right Shift** to toggle the interface, or use the titlebar controls.

---

## Window API

```lua
local Window = Arena:CreateWindow({
	Name = "Arena Hub",
	Subtitle = "Premium Interface",
	Welcome = "Welcome back",
	PrivateAccess = "Private Access",
	Assistant = "AI Assistant",
	Theme = "Dark",
	Width = 940,
	Height = 630,
	Draggable = true,
	Minimizable = true,
	Closable = true,
	ShowSearch = true,
	ShowNotifications = true,
	ShowProfile = true,
	ToggleKeybind = Enum.KeyCode.RightShift,
	DisplayOrder = 50,
	OnAssistant = function(window) end,
})
```

| Method | Description |
| --- | --- |
| `Window:CreateTab(config)` | Creates a sidebar tab with `Name`, `Icon` and optional `Description`. |
| `Window:CreateDashboard(config)` | Builds the complete dashboard page inside a new tab. |
| `Window:CreateSettings(config)` | Builds the appearance, notification, interface and about sections in a new tab. |
| `Window:SelectTab(tabOrName)` | Activates a tab, updates the header and tab actions. |
| `Window:GetTabs()` / `Window:GetActiveTab()` | Tab accessors. |
| `Window:SetTitle(text)` / `Window:SetSubtitle(text)` | Updates window metadata. |
| `Window:Open()` / `Window:Close()` / `Window:Toggle()` | Visibility control with animation. |
| `Window:Minimize()` / `Window:Restore()` | Collapses the body into a compact titlebar. |
| `Window:FocusSearch()` | Focuses the header search field. |
| `Window:Notify(config)` | Forwards to the notification service. |
| `Window:SetTheme(name)` / `Window:SetAccent(colour)` | Live appearance changes. |
| `Window:IsCompactViewport()` | `true` when the viewport is narrower than 900 px (phone layout). |

### Responsive behaviour

The window always fits the current viewport. Above 900 px it uses the 940 × 630 desktop canvas and scales down on demand; below 900 px it switches to the phone canvas, which fills the screen, uses a shorter titlebar and header, a slimmer rail, tighter page padding, an icon-only theme button and a stacked dashboard. The layout is chosen when the window is created, so restart the script after rotating a device to rebuild it for the new orientation.

On the phone layout the titlebar controls never overlap the search field, the minimize button toggles between collapsed and full height, tapping the collapsed titlebar restores it, and closing the window leaves a round launcher in the bottom right corner so it can be reopened without a keyboard.
| `Window:GetGui()` | The backing `ScreenGui`. |
| `Window:Destroy()` | Removes the GUI and disconnects everything. |

Signals: `Window.TabChanged`, `Window.Closed`, `Window.MinimizedSignal`.

### Tabs and actions

```lua
local Tab = Window:CreateTab({ Name = "Overview", Icon = "chart" })

Tab:AddAction({
	Name = "Create a Report",
	Style = "Primary",
	Icon = "arrow-up-right",
	Callback = function() end,
})

Tab:CreateSection({ Name = "Payroll", Description = "Cycle configuration" })
Tab:Select()
```

Available icons are drawn procedurally: `home`, `chart`, `users`, `grid`, `gear`, `help`, `search`, `bell`, `lock`, `dots`, `sparkle`, `pie`, `play`, `download`, `refresh`, `plus`, `minus`, `close`, `check`, `key`, `image`, `mail`, `shield`, `clock`, `code`, `palette`, `chevron-down`, `chevron-left`, `chevron-right`, `arrow-up`, `arrow-down`, `arrow-up-right`.

---

## Components

Every component is created from a `Section`, accepts a configuration table, and returns a handle with `Set`, `Get`, `SetVisible` and `Destroy` where applicable. Values also expose a `Changed` signal.

```lua
local Section = Tab:CreateSection("General")
```

### Button

```lua
Section:CreateButton({
	Name = "Run action",
	Icon = "sparkle",
	Style = "Primary", -- Primary | Secondary | Ghost | Danger
	Callback = function() end,
})
```

### Toggle

```lua
local Toggle = Section:CreateToggle({
	Name = "Enable animations",
	Description = "Optional supporting line",
	Default = true,
	Callback = function(value) end,
})

Toggle:Set(false)
print(Toggle:Get())
```

### Slider

```lua
local Slider = Section:CreateSlider({
	Name = "Refresh interval",
	Min = 1,
	Max = 60,
	Default = 15,
	Step = 1,
	Decimals = 0,
	Suffix = "s",
	Callback = function(value) end,
})

Slider:Set(30)
Slider:SetRange(1, 120, 1)
```

### Dropdown

```lua
local Dropdown = Section:CreateDropdown({
	Name = "Department",
	Options = { "Engineering", "Marketing", "Reports" },
	Default = "Engineering",
	Searchable = true,
	Callback = function(value) end,
})

Dropdown:Set("Marketing")
Dropdown:SetOptions({ "Engineering", "Marketing" })
```

### MultiDropdown

```lua
local Multi = Section:CreateMultiDropdown({
	Name = "Visible columns",
	Options = { "Name", "Salary", "Status" },
	Default = { "Name", "Salary" },
	Callback = function(values) end,
})

print(table.concat(Multi:Get(), ", "))
```

### Input and Textbox

```lua
local Input = Section:CreateInput({
	Name = "Display name",
	Default = "Arena Gui",
	Placeholder = "Enter a name",
	Callback = function(text) end,
	OnSubmit = function(text) end,
})

local Textbox = Section:CreateTextbox({
	Name = "Notes",
	Placeholder = "Write something",
	FieldHeight = 68,
	Callback = function(text) end,
})
```

### Keybind

```lua
local Keybind = Section:CreateKeybind({
	Name = "Toggle interface",
	Default = Enum.KeyCode.RightShift,
	Callback = function(name, keyCode) end,
})

Keybind:Set(Enum.KeyCode.F)
```

Click the bind to record a new key, press `Escape` to cancel.

### Label, Paragraph and Divider

```lua
Section:CreateLabel({ Text = "Section label", Bold = true, TextSize = 13 })
Section:CreateLabel("Compact label")
Section:CreateParagraph("A wrapped paragraph of supporting copy.")
Section:CreateDivider()
```

### ColorPicker

```lua
Section:CreateColorPicker({
	Name = "Accent colour",
	Default = "#A855F7",
	Callback = function(colour, hex) end,
})
```

The picker provides a saturation/value area, a hue bar, a live preview and the hex value.

### SearchBar

```lua
Section:CreateSearchBar({
	Placeholder = "Search this tab...",
	OnChanged = function(text)
		Arena:SearchInterface(text)
	end,
})
```

### Image

```lua
Section:CreateImage({
	Image = "rbxassetid://0",
	Height = 120,
	Caption = "Workspace",
})
```

---

## Dashboard builder

`Window:CreateDashboard()` constructs the reference dashboard using the library components and layouts:

```lua
Window:CreateDashboard({
	Name = "Dashboard Overview",
	Icon = "home",
	Welcome = "Welcome back, Athan",
	ActionName = "Create a Report",
	OnCreateReport = function() end,
	Total = {
		Title = "Total Payroll Expenses",
		Tag = "Now",
		Value = "$3.049K",
		Delta = "2.3%",
		Note = "This month (May 2024)",
	},
	Period = {
		Title = "Payroll Period Breakdown",
		WorkingDays = 21,
		WorkingHours = 168,
		Progress = 58,
		Range = "Jan 1st - 31st",
		Marker = "25th",
	},
	Chart = { Title = "Payroll Expenses Breakdown" },
	Payroll = { Title = "Recent Payroll" },
})
```

`Window:CreateSettings()` builds the companion settings page:

```lua
Window:CreateSettings({
	Name = "Settings",
	Icon = "gear",
	ShowAppearance = true,
	ShowNotifications = true,
	ShowInterface = true,
})
```

It includes the theme selector, accent colour picker, notification position and duration, keybind recorder, window controls and an about section with a reset action.

The generated page includes a counting stat card, an interactive payroll period timeline, a hoverable expense chart with tooltip, and a searchable, sortable, tabbed payroll table.

---

## Theme system

Built-in palettes: `Dark`, `Midnight`, `Amethyst`, `Light`.

```lua
Arena:SetTheme("Midnight")
Arena:SetAccent("#0EA5E9")
Arena:CycleTheme()
print(Arena:GetTheme())
print(table.concat(Arena:GetThemes(), ", "))
```

Register a custom palette (any omitted key falls back to the default accent palette):

```lua
Arena:RegisterTheme("Sunset", {
	Background = "#0B0708",
	Surface = "#171012",
	SurfaceAlt = "#1E1518",
	SurfaceHover = "#281B1F",
	Border = "#2A1D21",
	BorderStrong = "#3B2A2F",
	Text = "#FFF6F7",
	TextMuted = "#B49AA0",
	TextDim = "#7A666B",
	Accent = "#F97316",
	AccentSecond = "#EC4899",
	Positive = "#4ADE80",
	Warning = "#FBBF24",
	Danger = "#F87171",
	Inverse = "#FFFFFF",
	InverseText = "#0B0708",
})

Arena:SetTheme("Sunset")
```

Every component, window surface and notification rebinds automatically when the palette or accent changes.

---

## Notifications, tooltips, search and state

```lua
Arena:Notify({
	Title = "Payroll processed",
	Description = "All approved records were paid.",
	Kind = "success", -- info | success | warning | error | message
	Duration = 5,
})

Arena:SetNotificationPosition("BottomRight")
print(#Arena:GetNotifications())
```

`Arena:Notify` returns a handle with `Dismiss()` and `Frame`.

- Tooltips are attached automatically to titlebar controls and tab rail buttons; components can attach their own through `Window.Tooltips:Attach(guiObject, "text")`.
- `Arena:SearchInterface(query)` filters every section and component by name; matching sections with no results hide themselves.
- `Arena.State` is a keyed store: `Set`, `Get`, `Bind`, `SetFlag`, `GetFlag`, `ToggleFlag`, `Clear`.
- `Arena:SetToggleKey(Enum.KeyCode.RightShift)` registers the global show/hide hotkey.

---

## Lifecycle

```lua
local Window = Arena:CreateWindow({ Name = "Arena Hub" })
local Tab = Window:CreateTab({ Name = "Main", Icon = "home" })
local Section = Tab:CreateSection("General")

local Button = Section:CreateButton({ Name = "Dispose", Callback = function() end })
Button:Destroy()

Window:Destroy()
Arena:Destroy()
```

Every component registers its connections, instances and theme bindings with a `Cleanup` object. Destroying a section, tab, window or the library releases all of them.

---

## Examples

| File | Demonstrates |
| --- | --- |
| `examples/Basic.luau` | Window, tab, section and the four core components. |
| `examples/Advanced.luau` | Dashboard, header actions, inputs, selections, color picker, keybind and the settings page. |
| `examples/FullDemo.luau` | Complete showcase: dashboard, component gallery, settings page and notifications. |

Each example loads the published bundle, closes windows left by an earlier run, and draws an in-game error card instead of failing silently when `HttpGet` or `loadstring` is unavailable. Run any example as a LocalScript, or point the `HttpGet` URL at your own hosted copy.

---

## Web prototype

The Phase 1 prototype is a complete, interactive implementation of the same interface.

```bash
cd web-prototype
python3 -m http.server 8000
```

Then open `http://localhost:8000`.

Included behaviour:

- Draggable, minimizable and closable window with open/close animation and a launcher.
- Dashboard with counting stats, draggable payroll timeline, hoverable bar chart with tooltip, sortable/searchable payroll table and tabbed views.
- Employees directory with department filter, live search and pagination.
- Analytics page with distribution bars and a department donut.
- Component showcase: buttons, toggles, sliders, inputs, dropdowns, multi dropdowns, keybinds, colour picker, notifications, images, labels and dividers.
- Settings page: four theme presets, accent picker, window opacity, corner radius, compact spacing, blur, notification position and duration.
- Global search (`Ctrl K`), toast notifications, tooltips, keyboard shortcut recording and `Right Shift` window toggle.
- Responsive layout down to mobile widths.

Prototype files are modular ES modules:

```
web-prototype/
├── css/     tokens, base, layout, components, dashboard, settings
└── js/
    ├── core/         dom, icons, state, theme, drag, router, shortcuts
    ├── components/   button, toggle, slider, dropdown, keybind, chart, table
    ├── services/     toast, tooltip, search
    └── pages/        dashboard, settings
```

---

## Build and tests

```bash
python3 tools/build.py            # regenerate dist/ArenaGui.luau
python3 tools/smoke_test.py       # run the headless runtime suite (requires lupa)
```

The smoke test executes the bundled library against a mock Roblox API: it creates a window, every component, the dashboard, notifications, popups, dropdown menus, keybind recording and window state, then loads all three examples. The mock rejects properties that are not valid Roblox members, so a mistyped property fails the suite instead of only failing in-game. **42 checks, 0 failures.**

`tools/smoke_test.py` requires Python with the `lupa` package:

```bash
python3 -m venv .venv
.venv/bin/pip install lupa
.venv/bin/python tools/smoke_test.py
```

---

## Design notes

- **No external assets.** Icons are composed from Frames, UICorner and UIStroke by `Utilities/Icons.luau`.
- **Fonts.** Gotham regular, medium and bold, mapped through the theme.
- **Motion.** `Quint` and `Back` easing at 120–320 ms; no oversized animations.
- **Spacing.** 8 px rhythm inside sections, 12 px between sections, 20 px page padding.
- **Safety.** Configuration values are coerced and clamped (`Helpers.Number`, `Helpers.Boolean`, `Helpers.Options`), callbacks run through `pcall`, unknown themes and keybinds warn instead of erroring.

---

## Credits

**Arena Gui** — designed and maintained by the **Arena Team**.

Version 1.0.0
