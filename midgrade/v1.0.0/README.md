# MidGrade 1.0.0

Open a copy of [two-rows.dxf](examples/two-rows.dxf). Use `APPLOAD` to load [MidGrade.lsp](src/MidGrade.lsp).

1. Run `MID3D` on the points at (0, 0, 2) and (0, 6, 8). Their midpoint is **(0, 3, 5)**.
2. Run `MIDSET` on the two original rows. Pair points with the same X coordinate. Check the preview before drawing.
3. For two evenly spaced interior points per pair, the expected elevations are **4 and 6**. Across two pairs that gives four new points.

You can also open the [profile example](examples/profile.html) locally. This is a geometric check on the supplied data. Check your units, coordinate system and control elevations separately. A direct AutoCAD run is still pending.

[Project](../README.md) · [Known issues](ISSUES.md) · [Original notes](INTERACTION.md) · [Changes](../CHANGELOG.md)

## فارسی

با `APPLOAD` فایل [MidGrade.lsp](src/MidGrade.lsp) را بارگذاری کن. در [نقشهٔ نمونه](examples/two-rows.dxf)، دو نقطه‌ای را که مختصات X آن‌ها صفر است با `MID3D` انتخاب کن. وسط این دو نقطه باید روی ارتفاع ۵ باشد.

حالا در `MIDSET` هر نقطه را با نقطهٔ هم‌ردیفش در سمت مقابل جفت کن. اگر برای هر جفت دو نقطهٔ داخلی با فاصلهٔ برابر بخواهی، ارتفاع‌ها باید ۴ و ۶ باشند. در مجموع چهار نقطه ساخته می‌شود. قبل از تأیید، جفت‌ها را روی نقشه نگاه کن.
