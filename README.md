<p align="right"><a href="#فارسی">فارسی</a></p>

# Kaveh

When I have two rows of survey points, I want to see which points AutoCAD will pair before it draws anything. A wrong pair can still give me a believable elevation.

[MidGrade](midgrade/) is the AutoLISP tool I'm working on for this. Use `MID3D` for one pair or `MIDSET` for two rows. Start with the [sample drawing](midgrade/v1.0.0/examples/two-rows.dxf) and check one pair by hand.

[Setup and worked example](midgrade/v1.0.0/) · [AutoLISP source](midgrade/v1.0.0/src/MidGrade.lsp) · [Source releases](https://github.com/mohammadmasahi/Engineering-Macros-Kaveh/releases)

The release is a source archive. I still need to verify the workflow in AutoCAD. Use a copy of your drawing. For work in progress, see the [MidGrade branch](https://github.com/mohammadmasahi/Engineering-Macros-Kaveh/tree/module/midgrade).

[Review point pairing offline](checks/pairing.html)

## فارسی

<div dir="rtl" lang="fa">

وقتی بین دو ردیف نقطه، نقطهٔ میانی می‌سازم، اول از همه می‌خواهم ببینم کدام نقطه به کدام وصل می‌شود. اگر جفت‌ها اشتباه باشند، ممکن است ارتفاع به‌ظاهر درست از آب دربیاید و خطا توی نقشه بماند.

برای همین [میدگرید](midgrade/) را با AutoLISP آماده کردم. برای یک جفت نقطه از `MID3D` و برای دو ردیف از `MIDSET` استفاده کن. اول [نقشهٔ نمونه](midgrade/v1.0.0/examples/two-rows.dxf) را باز کن و نتیجهٔ یک جفت را دستی حساب کن. [راهنمای اجرا](midgrade/v1.0.0/) یک مثال عددی هم دارد.

نسخهٔ فعلی شامل کد منبع است. آزمون کامل در اتوکد هنوز باقی مانده، پس روی کپی نقشه کار کن.

</div>
