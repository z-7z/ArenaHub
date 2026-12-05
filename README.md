# TabsBarGUI — مكتبة واجهات Roblox كاملة (Luau)

مكتبة GUI احترافية بلغة **Luau فقط** و **Instance API فقط**، مقسّمة إلى ملفات منظمة، بدون أي صور خارجية من جهازك — الأيقونات **صور حقيقية** (Lucide Sprite Sheets مدمجة في المكتبة). كل التبويبات والودجتس حقيقية وتعمل: إضافة، حذف، سحب وإعادة ترتيب، تنقّل، طيّ وتوسيع مجموعات، وودجتس مربوطة بوظائف فعلية.

## هيكل المشروع

```
Main.lua                  ← نقطة دخول المكتبة (ModuleScript)
Example.lua               ← سكربت كامل جاهز يبني واجهة حقيقية عبر الـ API
Modules/
├── Theme.luau            ← الألوان والأبعاد والإعدادات
├── State.luau            ← حالة المكتبة المشتركة
├── Utils.luau            ← أدوات البناء والأنيميشن (Tween آمن ضد التعارض)
├── Icons.luau            ← نظام الأيقونات (صور Lucide + تسجيل أيقوناتك)
├── Widgets.luau          ← Toggle / Slider / Dropdown / Button / Textbox / ColorPicker / Keybind ...
├── Pages.luau            ← صفحات المحتوى (Kanban بطاقات + Sections ودجتس)
├── Tabs.luau             ← التبويبات والمجموعات والسحب والتنقل والـ Rail
└── Window.luau           ← النافذة الرئيسية والتجاوب مع الشاشات
```

## طريقة التركيب في Roblox Studio

1. في `ReplicatedStorage` أنشئ **Folder** باسم `TabsBarGUI`.
2. داخله أنشئ **ModuleScript** باسم `Main` والصق فيه محتوى `Main.lua`.
3. داخله أيضاً أنشئ **Folder** باسم `Modules`، وداخلها ModuleScript لكل ملف في `Modules/` بنفس الاسم، والصق محتواه.
4. في `StarterPlayer` ← `StarterPlayerScripts` أنشئ **LocalScript** باسم `Example` والصق فيه `Example.lua`.
5. اضغط **Play**.

المكتبة نفسها **لا تحتوي أي تبويبات جاهزة** — كل التبويبات تُبنى عبر الـ API كما في `Example.lua`، وهو سكربت كامل يمكنك نسخه وتعديله كبداية لأي سكربت حقيقي.

## التشغيل برابط واحد (Executor مثل Delta)

الصق سطر `Loader.lua` في الـ Executor وسيحمّل Example والمكتبة من GitHub تلقائياً:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/ArenaHub/main/Example.lua"))()
```

أو حمّل المكتبة فقط داخل سكربتك:

```lua
local Main = loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/ArenaHub/main/TabsBarGUI.lua"))()
Main.Create()
```

ملف `TabsBarGUI.lua` نسخة مجمّعة تلقائياً من `Main.lua` وكل ملفات `Modules/` — بعد أي تعديل على المصادر أعد بناءه بـ `python3 tools/build.py`. و `Example.lua` نفسه يعمل في الوضعين: إن وجد مجلد `TabsBarGUI` في ReplicatedStorage استخدمه، وإلا حمّل المكتبة من الرابط.

## الأيقونات (صور حقيقية)

- كل أيقونات الواجهة صور `ImageLabel` من Sprite Sheets لأيقونات **Lucide** (نفس أسلوب الصورة المرجعية: خطوط رفيعة)، مدمجة في `Modules/Icons.luau` كخريطة اسم ← Asset ID + Offset.
- في تعريف أي Tab مرّر اسم أيقونة: `Icon = "heart-pulse"`، أو رقم Asset مباشرة: `Icon = 16898613509`، أو رابط كامل: `Icon = "rbxassetid://..."`.
- أيقوناتك الخاصة: ارفع صورتك كـ Decal في Roblox ثم `Main.Icons.Register("my-icon", ASSET_ID)` واستخدمها بنفس الطريقة.
- الأيقونات قابلة للتلوين (`ImageColor3`) فتتغير مع الثيم والحالة تلقائياً.

## ما يعمل فعلياً

- **كل التبويبات تتحرك**: اسحب أي تبويب لإعادة ترتيبه داخل مجموعته (الصفوف تتحرك بسلاسة)، وأيقونات الـ Rail أيضاً قابلة للسحب وإعادة الترتيب.
- **التنقل والطي/التوسيع**: النقر على تبويب يبدّل صفحته بحركة انزلاق وتلاشي عنوان، والمجموعات تُطوى وتُوسّع بسلاسة بدون أي تداخل بين الصفوف.
- **إضافة وحذف**: صفوف `+ Add ...` تضيف تبويبات حقيقية، وزر الحذف (يظهر عند المرور) يحذف مع تحديث العدّادات.
- **ودجتس حقيقية**: Toggle، Slider (سحب فعلي)، Dropdown (قائمة منبثقة)، Buttons بثلاثة ستايلات، Textbox (Enter + تحديث لحظي)، ColorPicker، Keybind (التقاط أي زر)، Label، Divider — وكلها في Example مربوطة بتأثيرات حقيقية (ثيم اللون، عرض الـ Sidebar، مقياس الواجهة، إخفاء الواجهة بزر، بحث يفلتر التبويبات...).
- **بطاقات تفاعلية**: الضغط على بطاقة يعبّي تقدمها، والضغط على المكتملة ينقلها للعمود التالي.
- **بدون تعارض عند التصغير**: أنيميشنات آمنة (كل Tween يلغي المتعارض)، وSidebar يتحول تلقائياً لوضع Compact على الشاشات الضيقة.

## الـ API

```lua
local Main = require(game:GetService("ReplicatedStorage"):WaitForChild("TabsBarGUI"):WaitForChild("Main"))

Main.Create()

local groupId = Main.AddGroup("Status")
local tabId = Main.AddTab(groupId, {
    Name = "Open", Icon = "circle-dot", Count = 31,
    Title = "Open", Subtitle = "Cases in progress",
    CodePrefix = "OPEN",
})


Main.AddTab(groupId, {
    Name = "Board", Icon = "layout-grid",
    Columns = { { Title = "Queue", Cards = {
        { Name = "Sara Lindqvist", Code = "SURG-21", Progress = 2, Time = "04:10" } } } },
})
Main.AddCard(tabId, 1, { Name = "Mia Rossi", Code = "SURG-30", Progress = 3, Time = "02:44" })
Main.AddColumn(tabId, { Title = "Done", Cards = {} })


Main.AddTab(groupId, {
    Name = "Settings", Icon = "settings",
    Sections = {
        { Title = "General", Subtitle = "Main options", Controls = {
            { Type = "Toggle", Id = "god", Text = "God mode", Default = false,
              Callback = function(v) print(v) end },
            { Type = "Slider", Id = "speed", Text = "Walk speed", Min = 16, Max = 100, Value = 16, Suffix = "",
              Callback = function(v) print(v) end },
            { Type = "Dropdown", Id = "mode", Text = "Mode", Options = { "A", "B" }, Value = "A",
              Callback = function(v) print(v) end },
            { Type = "Button", Text = "Apply", Style = "Primary", Callback = function() print("clicked") end },
            { Type = "Textbox", Id = "name", Text = "Name", Icon = "search", Placeholder = "Type + Enter",
              Callback = function(text) print(text) end },
            { Type = "ColorPicker", Id = "col", Text = "Color", Value = Color3.fromRGB(255, 181, 46),
              Callback = function(c) print(c) end },
            { Type = "Keybind", Id = "key", Text = "Bind", Key = Enum.KeyCode.G,
              Callback = function(k) print(k.Name) end },
            { Type = "Label", Text = "Some hint text" },
            { Type = "Divider" },
        }},
    },
})

Main.SelectTab(tabId)
Main.RenameTab(tabId, "Open cases")
Main.SetTabCount(tabId, 12)
Main.MoveTab(tabId, 2)
Main.RemoveTab(tabId)

Main.SetControl("speed", 50, true)
Main.GetControl("god"):Set(true)
Main.SetAccent("#4DA3FF")
Main.SetCornerRadius("card", 16)
Main.SetSidebarWidth(260)
Main.SetCompact(true)
Main.SetTabFilter("sur")
Main.ToggleInterface()
Main.ResetSettings()
Main.SelectRailItem("clipboard", true)
Main.SetRailBadge("clipboard", "3")
Main.Settings.ToggleKey = Enum.KeyCode.G
Main.Icons.Register("logo", 123456789)
Main.Destroy()
```

## التخصيص

- **الألوان والأبعاد والإعدادات**: `Modules/Theme.luau`.
- **الأيقونات**: `Modules/Icons.luau` — أضف أو غيّر أي Asset ID + Offset.
- **التجربة الكاملة**: عدّل `Example.lua` — هو نقطة البداية لأي سكربت حقيقي.
