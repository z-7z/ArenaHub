# TabsBarGUI — مكتبة واجهات Roblox كاملة (Luau)

مكتبة GUI متكاملة بلغة **Luau فقط** و **Instance API فقط**، بدون أي صور خارجية أو مكتبات. كل عنصر فيها **حقيقي ويعمل**: التبويبات قابلة للإضافة والحذف والسحب وإعادة الترتيب، والودجتس (Toggle / Slider / Dropdown / Buttons / Textbox / ColorPicker / Keybind) مربوطة بوظائف فعلية تغيّر الواجهة مباشرة.

## التشغيل

1. في Roblox Studio من `StarterPlayer` ← `StarterPlayerScripts` أضف **LocalScript**.
2. الصق محتوى [`src/TabsBarGUI.luau`](src/TabsBarGUI.luau) كاملاً (الملف بدون أي تعليقات).
3. اضغط **Play**.

## بنية المشروع

```
ArenaHub/
├── README.md
└── src/
    └── TabsBarGUI.luau   ← المكتبة كاملة في ملف واحد جاهز
```

## التصميم

- Rail أيسر `#090909` بأيقونات رمادية، المحدد داخل مربع `#303030`، شارة برتقالية `#FFB52E`.
- Sidebar ‏`#090909` بتبويبات ومجموعات قابلة للطي وعدّادات.
- لوحة رئيسية `#111111` بحواف مستديرة، Breadcrumb وعنوان أبيض.
- صفحات Kanban ببطاقات `#202020` مع مؤشر تقدم برتقالي، وصفحات Sections للودجتس.
- كل الألوان في جدول `PALETTE` وكل الأبعاد في جدول `SIZES` أعلى الملف.

## إصلاح مشكلة تداخل التبويبات عند التصغير

- كل Tween جديد **يلغي** أي Tween سابق على نفس الخاصية لنفس العنصر، فلا تتراكم حركات متعارضة أثناء الطي/السحب/التبديل.
- عند تغيّر حجم الشاشة يُطبّق المقياس فوراً وتُصفّى مواضع الصفوف لحظياً (بدون انتظار حركات).
- على الشاشات الضيقة (أقل من 700px) يتحوّل الـ Sidebar تلقائياً لوضع **Compact** (أيقونات فقط بعرض 64) فلا تتداخل النصوص أبداً، ويمكن تفعيله يدوياً من Toggle.

## تبويبات المكتبة التجريبية (كلها حقيقية)

| التبويب | المحتوى والوظائف |
|---|---|
| **All** | لوحة Discharge Planner: الضغط على البطاقة يعبّي التقدم، والضغط على بطاقة مكتملة ينقلها للعمود التالي |
| **Controls** | Toggle للحركات، Toggle للعدّادات، Toggle للوضع المضغوط، Slider لعرض الـ Sidebar، Slider لتجاوز مقياس الواجهة، أزرار (تبويب عشوائي، مسح/استعادة الشارة، إعادة ضبط الكل) |
| **Appearance** | Dropdown لثيم اللون (8 ألوان تغيّر كل العناصر البرتقالية فوراً)، ColorPicker مخصص، Slider لانحناء الزوايا، Toggle لتأثير Hover على البطاقات |
| **Input** | Textbox بحث يفلتر تبويبات الـ Sidebar أثناء الكتابة، Keybind لإخفاء/إظهار الواجهة (الافتراضي `G`)، Textbox لإعادة تسمية التبويب النشط |

## الودجتس المدعومة

`Toggle` (مع وصف اختياري) • `Slider` (Min/Max/Increment/Suffix/Decimals، سحب حقيقي) • `Dropdown` (قائمة منبثقة بحركة فتح) • `Button` (Primary/Secondary/Danger) • `Textbox` (Callback عند Enter + OnChanged لحظي) • `ColorPicker` (12 لوناً جاهزاً + عرض Hex) • `Keybind` (التقاط أي زر كيبورد) • `Label` • `Divider` • أقسام `Section` بعناوين وعناوين فرعية.

## واجهة البرمجة (API)

الدوال التالية متاحة داخل نفس الملف (استدعِها من قسم Demo في نهايته أو أضفها بعده):

```lua
local groupId = TabsBarGUI.AddGroup("Status")

-- تبويب بصفحة ودجتس (Sections)
TabsBarGUI.AddTab(groupId, {
    Name = "Settings", Icon = "⚙",
    Title = "Settings", Subtitle = "Real controls",
    Sections = {
        { Title = "General", Subtitle = "Main options", Controls = {
            { Type = "Toggle", Id = "godmode", Text = "God mode", Default = false,
              Callback = function(v) print("God:", v) end },
            { Type = "Slider", Id = "speed", Text = "Walk speed", Min = 16, Max = 100, Value = 16,
              Increment = 1, Suffix = "", Callback = function(v) print(v) end },
            { Type = "Dropdown", Id = "mode", Text = "Mode", Options = { "A", "B" }, Value = "A",
              Callback = function(v) print(v) end },
            { Type = "Button", Text = "Apply", Style = "Primary", Callback = function() print("clicked") end },
            { Type = "Textbox", Id = "name", Text = "Name", Placeholder = "Type + Enter",
              Callback = function(text) print(text) end },
            { Type = "ColorPicker", Id = "col", Text = "Color", Value = Color3.fromRGB(255, 181, 46),
              Callback = function(c) print(c) end },
            { Type = "Keybind", Id = "key", Text = "Bind", Key = Enum.KeyCode.G,
              Callback = function(k) print(k.Name) end },
        }},
    },
})

-- تبويب بصفحة أعمدة وبطاقات (Columns)
TabsBarGUI.AddTab(groupId, {
    Name = "Board", Icon = "☰",
    Columns = { { Title = "Queue", Cards = {
        { Name = "Sara Lindqvist", Code = "SURG-21", Progress = 2, Time = "04:10" } } } },
})

TabsBarGUI.AddCard(tabId, 1, { Name = "Mia Rossi", Code = "SURG-30", Progress = 3, Time = "02:44" })
TabsBarGUI.AddColumn(tabId, { Title = "Done", Cards = {} })

TabsBarGUI.SelectTab(tabId)
TabsBarGUI.RenameTab(tabId, "Open")
TabsBarGUI.SetTabCount(tabId, 12)
TabsBarGUI.MoveTab(tabId, 2)
TabsBarGUI.RemoveTab(tabId)

TabsBarGUI.SetControl("speed", 50, true)     -- ضبط أي ودجت (الثالث: تشغيل الـ Callback)
TabsBarGUI.GetControl("godmode"):Set(true)   -- أو عبر مرجع الودجت نفسه
TabsBarGUI.SetAccent("#4DA3FF")              -- تغيير اللون الأساسي فوراً
TabsBarGUI.SetSidebarWidth(260)
TabsBarGUI.SetCompact(true)
TabsBarGUI.SetTabFilter("sur")               -- فلترة التبويبات ("" للإلغاء)
TabsBarGUI.ToggleInterface()                 -- إخفاء/إظهار الواجهة
TabsBarGUI.ResetSettings()                   -- إعادة ضبط كل شيء للافتراضي
TabsBarGUI.SelectRailItem("clipboard")
TabsBarGUI.SetRailBadge("clipboard", "3")
TabsBarGUI.Destroy()
```

## التخصيص

- **الألوان والأبعاد**: جدولا `PALETTE` و `SIZES` أعلى الملف.
- **الأيقونات**: حقل `Icon` في تعريف كل Tab وكل عنصر Rail (رموز Unicode).
- **البيانات**: قسم `BuildDemo` في نهاية الملف — عدّل التبويبات والمجموعات والودجتس هناك.
