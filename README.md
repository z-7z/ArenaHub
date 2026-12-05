# TabsBarGUI

مكتبة واجهات Roblox بلغة Luau. المكتبة **لا تنشئ أي مجموعة أو Tab أو Section أو عنصر تحكم جاهز**. هي واجهة ومحرك فقط؛ أنت تبني محتوى سكربتك باستخدام API بهذا الترتيب:

`Main.Create()` → `Main.AddGroup()` → `Main.AddTab()` → `Main.AddSection()` → `Main.AddControl()`

## التشغيل عبر الرابط

لتحميل المكتبة مع نافذة فارغة وإرجاع `Main` لتبني عليها محتواك:

```lua
local Main = loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/ArenaHub/main/Loader.lua"))()
```

أو حمّل المكتبة مباشرة ثم أنشئ النافذة:

```lua
local Main = loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/ArenaHub/main/TabsBarGUI.lua"))()
Main.Create()
```

`Loader.lua` و`Example.lua` يفتحان النافذة فقط؛ بلا تابات تجريبية ولا Sections مفروضة. `Loader.lua` يعيد كائن `Main` لتكمل استدعاءات API في نفس سكربتك. أضف محتوى سكربتك بعد `Main.Create()`.

في Roblox Studio يمكن وضع الملفات كـ ModuleScripts داخل `ReplicatedStorage/TabsBarGUI` وتشغيل `Example.lua` كـ LocalScript. عند عدم العثور على المجلد، Example يحمل الملف المجمّع من الرابط. بعد تعديل ملفات المكتبة أعد بناء الملف المجمّع بالأمر `python3 tools/build.py`.

## بناء واجهة سكربتك بالـ API

هذا مثال متكامل: كل Tab وSection وControl أدناه ينشأ من سكربتك، ولا يوجد محتوى افتراضي مخفي داخل المكتبة.

```lua
local Main = loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/ArenaHub/main/TabsBarGUI.lua"))()
Main.Create()

local groupId = Main.AddGroup("Combat", "combat")

local aimTabId = Main.AddTab(groupId, {
    Id = "aim-tab",
    Name = "Aim",
    Icon = "crosshair",
    Title = "Aim settings",
    Subtitle = "Configure your own feature callbacks",
})

local targetSectionId = Main.AddSection(aimTabId, {
    Id = "target-section",
    Title = "Target options",
    Subtitle = "This section is created by your script",
})

Main.AddControl(aimTabId, targetSectionId, {
    Type = "Toggle",
    Id = "aim-enabled",
    Text = "Enable feature",
    Default = false,
    Callback = function(enabled)
        print("Feature enabled:", enabled)
    end,
})

Main.AddControl(aimTabId, targetSectionId, {
    Type = "Slider",
    Id = "aim-range",
    Text = "Range",
    Min = 1,
    Max = 100,
    Value = 25,
    Increment = 1,
    Callback = function(value)
        print("Range:", value)
    end,
})

local displaySectionId = Main.AddSection(aimTabId, {
    Id = "display-section",
    Title = "Display",
    Controls = {
        {
            Type = "Dropdown",
            Id = "display-mode",
            Text = "Mode",
            Options = { "Simple", "Detailed" },
            Value = "Simple",
            Callback = function(value)
                print("Mode:", value)
            end,
        },
        {
            Type = "Button",
            Id = "apply-settings",
            Text = "Apply settings",
            Style = "Primary",
            Callback = function()
                print("Settings applied")
            end,
        },
    },
})

Main.AddRailItem({ Id = "aim-shortcut", TabId = aimTabId, Icon = "crosshair" })
Main.SelectTab(aimTabId)
```

`AddTab` لا يتطلب `Sections` داخل التعريف؛ أنشئ Sections منفصلة بـ `AddSection`، ثم أضف عناصرها بـ `AddControl`. أو مرّر `Sections = { { Title = ..., Controls = {...} } }` داخل تعريف Tab إذا تفضّل إنشاء المحتوى دفعة واحدة. لا ينشئ النظام Section فارغاً من تلقاء نفسه.

أول Tab ينشأ يصبح محدداً تلقائياً. يمكنك إنشاء المجموعات والتابات والـ Sections والـ Controls بعد `Main.Create()` مباشرة.

## أنواع عناصر التحكم

الأنواع المدعومة: `Toggle`, `Slider`, `Dropdown`, `Button`, `Textbox`, `ColorPicker`, `Keybind`, `Label`, `Divider`.

كل عنصر تفاعلي يقبل `Callback`. الـ `Textbox` يقبل `Callback` عند الإرسال أو `OnChanged` للتحديث أثناء الكتابة. `Label` و`Divider` عناصر عرض ولا تحتاج Callback. ضع كل عناصر التاب داخل Section من سكربتك.

## API

```lua
Main.Create()
Main.AddGroup(name, optionalId)
Main.AddTab(groupId, definition)
Main.AddSection(tabId, definition)
Main.AddControl(tabId, sectionId, controlDefinition)
Main.RemoveControl(tabId, sectionId, controlId)
Main.RemoveSection(tabId, sectionId)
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
Main.ToggleInterface()
Main.HideInterface()
Main.ShowInterface()
Main.SetInterfaceVisible(trueOrFalse)
Main.Destroy()
```

`AddGroup`, `AddTab`, `AddSection` تعيد IDs تستخدمها مع بقية الدوال. `AddControl` يعيد مراجع عنصر التحكم، وعند وضع `Id` له يمكن تحديثه لاحقاً عبر `Main.SetControl` أو `Main.GetControl`. معرّفات Controls يجب أن تكون فريدة.

## خصائص المكتبة

- مجموعات قابلة للطي، تبويبات قابلة للسحب وإعادة الترتيب، حذف وإعادة تسمية وبحث.
- API لإضافة عناصر Rail وربط كل عنصر بتبويب موجود.
- Toggle وSlider وDropdown وButton وTextbox وColorPicker وKeybind وLabel وDivider بتصميم متناسق مع ألوان وتحديد التابات.
- زر إخفاء في رأس النافذة، وزر عائم يظهر لإعادة فتحها، إضافة إلى `Main.HideInterface()`, `Main.ShowInterface()`, و`Main.ToggleInterface()`.
- تخطيط لمس مخصص للجوال: تكبير النافذة، تكبير أهداف التاب، وترتيب الحقول عمودياً؛ السحب والـ Slider يقبلان Touch input.
- تصميم متجاوب وثيم قابل للتعديل وأيقونات Roblox من Lucide sprite assets المضمّنة.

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
