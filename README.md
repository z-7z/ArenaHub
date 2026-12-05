# TabsBarGUI — Roblox Tabs Bar GUI (Luau)

واجهة Roblox احترافية بلغة **Luau فقط** و **Instance API فقط**، مبنية من الصفر لمطابقة التصميم المرجعي (Dark Mode بسيط ومسطّح: شريط أيقونات أيسر + Sidebar بمجموعات + لوحة رئيسية ببطاقات)، بدون أي صور خارجية أو مكتبات أو HTML/CSS/JS.

## التشغيل في Roblox Studio

1. افتح مشروعك في Roblox Studio.
2. من `StarterPlayer` ← `StarterPlayerScripts` أضف **LocalScript**.
3. الصق محتوى [`src/TabsBarGUI.luau`](src/TabsBarGUI.luau) كاملاً داخله.
4. اضغط **Play** — ستظهر الواجهة مباشرة بالـ Demo المطابق للصورة.

لا حاجة لأي Assets: الأيقونات رموز Unicode مضمّنة في الخطوط (`⌂ ☰ ♥ ✂` إلخ). لو ظهر رمز معين كمربع على جهازك، غيّر حرف الحقل `Icon` الخاص به من مكان تعريفه في الملف.

## بنية المشروع

```
ArenaHub/
├── README.md
└── src/
    └── TabsBarGUI.luau   ← الملف الكامل (LocalScript واحد جاهز)
```

## التصميم (مطابق للصورة المرجعية)

| العنصر | التفاصيل |
|---|---|
| الخلفية العامة | `#080808` بحواف مستديرة (`UICorner 18`) وحدّ خارجي خفيف |
| Rail الأيسر | عرض `56px`، خلفية `#090909`، أيقونات رمادية رفيعة، المحدد داخل مربع `#303030` مستدير، شارة برتقالية `#FFB52E` |
| Tabs Sidebar | عرض `230px`، عنوان Cases، مجموعات قابلة للطي (Status / Department)، عدّادات رمادية بخط Code، صفوف `34px` مستديرة |
| اللوحة الرئيسية | خلفية `#111111` داخل إطار بحواف `14px`، Breadcrumb في الأعلى، عنوان كبير أبيض، ثم أعمدة وبطاقات `#202020` |
| البطاقات | اسم المريض أبيض، الكود رمادي بخط أحادي، مؤشر تقدم من 5 مقاطع برتقالية `#FFB52E`، مؤقّت أحادي على اليمين |

الألوان والأبعاد كلها مجمّعة في جدولَي `PALETTE` و `SIZES` في أعلى الملف — عدّلها من مكان واحد لتغيير الهوية بالكامل.

## الميزات

- **تبويبات حقيقية**: كل Tab في الـ Sidebar له صفحة مستقلة في اللوحة الرئيسية، والتنقل بينها بحركة انزلاق ناعمة مع Fade للعنوان.
- **إضافة / حذف / إعادة ترتيب**: صفوف `+ Add Status` و `+ Add Department` تضيف Tab جديداً فعلياً، وزر `✕` يظهر عند المرور فوق الصف للحذف، ويمكن **سحب أي صف لإعادة ترتيبه** داخل مجموعته (الصفوف الأخرى تتحرك بسلاسة لتفسح المكان).
- **مجموعات قابلة للطي**: النقر على عنوان المجموعة (Status / Department) يطوي/يفتح تبويباتها مع تدوير السهم.
- **Hover ناعم**: كل العناصر (Rail، صفوف، بطاقات، أزرار) لها انتقالات `TweenService` خفيفة بدون Glow أو Blur.
- **تجاوب الشاشات**: `UIScale` يُحسب من `ViewportSize` فيصغر/يكبر اللوحة تلقائياً على الشاشات المختلفة.
- **عداد ذكي**: عدّاد `All` = مجموع تبويبات مجموعة Status ويتحدث تلقائياً عند الإضافة/الحذف/تعديل العدّادات.
- **Rail تفاعلي**: النقر يبدّل العنصر المحدد، وفتح عنصر الحافظة يخفي شارة `8`.

## واجهة البرمجة (API)

الملف LocalScript واحد، وكل الدوال التالية متاحة داخل نفس الملف (استدعِها من قسم الـ Demo في نهاية الملف أو أضفها بعده):

```lua
-- إنشاء مجموعة جديدة (بدون عنوان: مرّر nil)
local groupId = TabsBarGUI.AddGroup("Status")

-- إضافة Tab مع صفحة مخصصة بأعمدة وبطاقات
TabsBarGUI.AddTab(groupId, {
    Name = "Needs review",
    Icon = "◉",
    Count = 3,
    Title = "Needs review",          -- عنوان الصفحة (اختياري، الافتراضي Name)
    Subtitle = "Waiting for a clinician.", -- اختياري
    Columns = {
        { Title = "Queue", Cards = {
            { Name = "Sara Lindqvist", Code = "SURG-21", Progress = 2, Time = "04:10" },
            { Name = "Jonas Weber",    Code = "SURG-22", Progress = 5, Time = "00:31" },
        }},
    },
})

-- بدون Columns تُبنى صفحة تلقائية ببطاقات تجريبية مولّدة من اسم التبويب

TabsBarGUI.AddCard(tabId, 1, { Name = "Mia Rossi", Code = "SURG-30", Progress = 3, Time = "02:44" }) -- (tabId, columnIndex, card)
TabsBarGUI.AddColumn(tabId, { Title = "Done", Cards = {} })

TabsBarGUI.SelectTab(tabId)          -- التبديل لتبويب معين
TabsBarGUI.RenameTab(tabId, "Open")  -- إعادة تسمية
TabsBarGUI.SetTabCount(tabId, 12)    -- تعديل العدّاد
TabsBarGUI.MoveTab(tabId, 2)         -- إعادة ترتيب برمجياً داخل المجموعة
TabsBarGUI.RemoveTab(tabId)          -- حذف (مع حركة تلاشٍ)

TabsBarGUI.SelectRailItem("clipboard") -- تحديد أيقونة في الشريط الأيسر
TabsBarGUI.SetRailBadge("clipboard", "3") -- شارة رقمية (nil للإخفاء)
TabsBarGUI.Destroy()                    -- إزالة الواجهة بالكامل
```

## التخصيص السريع

- **الألوان**: عدّل جدول `PALETTE` أعلى الملف.
- **الأبعاد**: عدّل جدول `SIZES` (عرض الـ Sidebar، ارتفاع الصفوف/البطاقات...).
- **الأيقونات**: غيّر حقل `Icon` في تعريف كل Tab (`RAIL_ITEMS` للـ Rail، و `BuildDemo` للـ Sidebar).
- **بيانات الـ Demo**: عدّل قسم `BuildDemo` في نهاية الملف — احذف/أضف تبويباتك هناك وستُبنى الواجهة حولها.
