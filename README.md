# TabsBarGUI

مكتبة واجهة Roblox مكتوبة بـ **Luau** وتستخدم Roblox `Instance` API. المكتبة لا تنشئ أي تبويب أو مجموعة تجريبية تلقائياً: أنت تنشئ النافذة، ثم المجموعات، ثم كل Tab مع Sections وعناصر تحكم حقيقية عبر الـ API.

## الملفات

```
Main.lua
Example.lua
Loader.lua
TabsBarGUI.lua
Modules/
├── Theme.luau
├── State.luau
├── Utils.luau
├── Icons.luau
├── Widgets.luau
├── Pages.luau
├── Tabs.luau
└── Window.luau
tools/build.py
```

`TabsBarGUI.lua` هو ملف المكتبة المجمّع تلقائياً من `Main.lua` وملفات `Modules/`. `Example.lua` ينشئ المحتوى بالكامل باستخدام API المكتبة، ولا توجد Tabs جاهزة مضمنة في المكتبة. لا يوجد زر `+ Create Tab`؛ إنشاء Tab يتطلب تعريف Sections ومحتواها.

## التشغيل عبر الرابط

في Executor:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/ArenaHub/main/Example.lua"))()
```

لتحميل المكتبة دون المثال:

```lua
local Main = loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/ArenaHub/main/TabsBarGUI.lua"))()
Main.Create()
```

داخل Roblox Studio، ضع المكتبة كـ ModuleScripts داخل `ReplicatedStorage/TabsBarGUI`، ثم شغّل `Example.lua` من `LocalScript`. يعمل Example في Studio إذا وجد المجلد، وإلا يستخدم رابط الملف المجمّع.

بعد تعديل ملفات المكتبة، أنشئ النسخة المجمّعة بالأمر:

```bash
python3 tools/build.py
```

## API: Tab → Sections → Controls

كل Tab يحتاج Section واحداً على الأقل وفيه Controls؛ `AddTab` يرفض التبويب الفارغ. مثال كامل قابل للتشغيل:

```lua
local Main = loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/ArenaHub/main/TabsBarGUI.lua"))()
Main.Create()

local group = Main.AddGroup("Tools", "tools")
local tab = Main.AddTab(group, {
    Id = "settings",
    Name = "Settings",
    Icon = "settings",
    Title = "Settings",
    Subtitle = "Live options",
    Sections = {
        {
            Title = "Player options",
            Controls = {
                {
                    Type = "Toggle",
                    Id = "enabled",
                    Text = "Enabled",
                    Default = false,
                    Callback = function(value)
                        print("Enabled:", value)
                    end,
                },
                {
                    Type = "Slider",
                    Id = "speed",
                    Text = "Speed",
                    Min = 1,
                    Max = 10,
                    Value = 5,
                    Callback = function(value)
                        print("Speed:", value)
                    end,
                },
                {
                    Type = "Dropdown",
                    Id = "mode",
                    Text = "Mode",
                    Options = { "Safe", "Fast" },
                    Value = "Safe",
                    Callback = function(value)
                        print("Mode:", value)
                    end,
                },
                {
                    Type = "Button",
                    Text = "Apply",
                    Style = "Primary",
                    Callback = function()
                        print("Applied")
                    end,
                },
            },
        },
    },
})

Main.AddRailItem({ Id = "settings-shortcut", TabId = tab, Icon = "settings" })
Main.SelectTab(tab)
```

الأنواع المدعومة: `Toggle`, `Slider`, `Dropdown`, `Button`, `Textbox`, `ColorPicker`, `Keybind`, `Label`, `Divider`. ضع عناصر التحكم داخل `Section.Controls`، واربط كل عنصر بوظيفته من خلال `Callback` أو `OnChanged`.

## وظائف المكتبة

- تبديل صفحات Tabs الحقيقية التي تحتوي Sections، مع مجموعات قابلة للطي والفتح.
- سحب Tabs لإعادة ترتيبها ضمن المجموعة، وسحب أيقونات الـ Rail لإعادة ترتيبها.
- حذف وإعادة تسمية التبويبات وتغيير العدد المعروض، والبحث في التبويبات.
- إضافة أيقونات Rail من API وربط كل أيقونة بتبويب عبر `TabId`؛ النقر يفتح نفس التبويب.
- عناصر تحكم عملية، ثيم قابل للتعديل، عرض جانبي متجاوب، وتحكم فعلي بمقياس الواجهة.
- أيقونات Lucide مضمّنة كـ Roblox asset IDs داخل `Modules/Icons.luau`.

## الوظائف الأساسية

```lua
Main.AddGroup(name, optionalId)
Main.AddTab(groupId, definition)
Main.RemoveTab(tabId)
Main.RenameTab(tabId, name)
Main.SetTabCount(tabId, count)
Main.MoveTab(tabId, index)
Main.SelectTab(tabId)
Main.AddRailItem({ Id = "shortcut", TabId = tabId, Icon = "home" })
Main.SetControl(controlId, value, fireCallback)
Main.GetControl(controlId)
Main.SetAccent(colorOrHex)
Main.SetCompact(enabled)
Main.SetSidebarWidth(pixels)
Main.SetScale(scale)
Main.SetCountsVisible(enabled)
Main.SetTabFilter(text)
Main.Destroy()
```
