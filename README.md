# Niqaa / نقاء

**نقاء** تطبيق خفيف للـ macOS يعمل من شريط القوائم، يساعدك على مراجعة وتنظيف الكاش والملفات المؤقتة وبقايا البرامج بأمان ووضوح. التطبيق يدعم العربية والإنجليزية، ويفصل بين المساحة **المكتشفة** والمساحة **الموفرة فعليًا** بعد التنظيف.

الاسم العربي: **نقاء**
المعنى: الصفاء، النظافة، والوضوح.
الاسم الإنجليزي: **Niqaa**

المطور: **ماجد السعدي**
X: [iMl7x](https://x.com/iMl7x)  
الحقوق: جميع الحقوق محفوظة © 2026

## العربية

### ماذا يفعل؟

- يفحص مواقع كاش وملفات مؤقتة حقيقية على الجهاز بسرعة فائقة بالتوازي.
- يعرض المساحة القابلة للاسترجاع قبل التنظيف ويوضح الفرق بين **المكتشف** و **الموفر فعليًا**.
- يتيح الاختيار بين **النقل إلى السلة** و **الحذف النهائي** (النقل للسلة افتراضياً).
- **فاحص ملفات كبيرة آمن 100%**: استعراض الملفات الأكبر من 100MB في مجلدات المستخدم مع خيار "عرض في Finder / Explorer" بدون أي حذف تلقائي.
- **مراقب ومحرر الذاكرة (RAM Optimizer)**: عرض استهلاك الذاكرة الحية مع إمكانية تحرير الذاكرة غير النشطة بنقرة واحدة.
- **تنبيه انخفاض المساحة الذكي**: تنبيه لطيف عند انخفاض مساحة القرص عن 15GB.
- **إظهار المساحة في شريط القوائم/المهام**: قراءة المساحة الحرة للقرص مباشرة في شريط النظام بجانب الأيقونة.
- **اختصار الكيبورد العام**: `Cmd+Shift+N` (ماك) و `Ctrl+Shift+N` (ويندوز) لفتح اللوحة فوراً.
- **مكتبة أذكار ضخمة (+170 ذكراً ودعاءً)** بالعربية والإنجليزية مع إمكانية النسخ بنقرة واحدة، تصفح يدوي، وجدولة ذكية حسب وقت اليوم (صباح، مساء، نوم، عام).
- **تنبيهات صامتة هادئة**: إشعارات بانر بدون صوت افتراضياً لحماية تركيزك مع إمكانية تفعيل الصوت اختيارياً.
- **نسخة كاملة ومطابقة 100% لنظام الويندوز (Windows Edition)** في مجلد `windows/` تعمل من صينية النظام (System Tray).

### الأقسام التي يراجعها

- كاش المستخدم
- الملفات المؤقتة
- سجلات المستخدم
- كاش متجر التطبيقات
- كاش Safari وChrome وEdge وArc وBrave وFirefox
- تقارير الأعطال
- كاش Xcode مثل DerivedData وModuleCache
- كاش المطورين مثل npm وpnpm وYarn وSwiftPM وCocoaPods وGradle وRust وComposer وpip
- كاش Homebrew
- نسخ iPhone المحلية وملفات تحديث iOS
- تنزيلات Mail
- سلة مهملات المستخدم
- بقايا المثبتات مثل `.dmg` و`.pkg` و`.mpkg` و`.ipsw`
- بقايا تحديثات macOS في `/Library/Updates`

### نموذج الأمان

التطبيق مصمم ليكون محافظًا:

- الأقسام الحساسة غير مفعلة افتراضيًا.
- الحذف النهائي اختياري ويجب اختياره صراحة.
- سلة المهملات وتنظيف صلاحيات المدير لا يعملان إلا عند اختيار الحذف النهائي.
- تنظيف التطبيقات المفتوحة ممنوع لحماية الملفات المستخدمة.
- التنظيف لا يستهدف Documents أو Desktop أو Pictures أو iCloud Drive افتراضيًا.
- يمكن إضافة أي ملف أو مجلد إلى قائمة الاستثناءات.
- التطبيق لا يرفع أسماء الملفات أو المسارات أو نتائج الفحص أو سجل التنظيف إلى أي خادم.

### إخلاء المسؤولية

نقاء يغيّر ملفات محلية بعد موافقة المستخدم فقط. يجب مراجعة المعاينة وقائمة الاستثناءات قبل التنظيف. الحذف النهائي لا يمكن التراجع عنه من سلة المهملات.

### الصلاحيات

قد يحتاج التطبيق إلى:

- **إذن الإشعارات** لتنبيهات الأذكار الاختيارية.
- **إذن الملفات والمجلدات** عندما يطلب macOS ذلك للوصول إلى موقع معين.
- **صلاحية المدير** فقط عند تنظيف بقايا تحديثات النظام داخل `/Library/Updates`.

لو أردت نسخة متوافقة مع Mac App Store، يفضل إزالة تنظيف `/Library/Updates` أو جعله للعرض فقط، لأن تطبيقات المتجر يجب أن تكون مقيدة ببيئة sandbox قدر الإمكان.

### البناء

```bash
./Scripts/build_app.sh
```

النواتج:

- `dist/Niqaa.app`
- `dist/Niqaa-macOS.zip`
- `dist/Niqaa.dmg`

ملفات الخطوط الخاصة يمكن وضعها محليًا في `LocalAssets/Fonts` قبل البناء. هذا المجلد متجاهل من Git ولا يتم رفعه للمستودع.

### التشغيل من المصدر

```bash
./Scripts/run_dev.sh
```

## English

**Niqaa** is a lightweight macOS menu bar utility for reviewing and safely cleaning reclaimable space. It supports Arabic and English, includes optional dhikr reminders, and is designed to be transparent about what it can access and what it changes.

Arabic name: **نقاء**
Meaning: purity, cleanliness, and clarity.

### What It Does

- Scans real local cache and temporary-file locations.
- Shows discovered reclaimable space before cleanup.
- Separates **Discovered** space from **Actually saved** space.
- Lets the user choose between **Move to Trash** and **Delete permanently**.
- Uses **Move to Trash** as the default cleanup mode where macOS allows it.
- Records cleanup history with before/after disk-space details.
- Shows a preview of large cleanup candidates before action.
- Blocks browser/Xcode/Mail cleanup while those apps are running.
- Supports an exclusion list for files or folders that must never be touched.
- Includes optional macOS dhikr notifications and an in-app dhikr ticker.
- Uses **Thmanyah Serif Display Medium** for the dhikr ticker when it is bundled in the app or installed on the user's Mac, with a system-font fallback when unavailable.

### Cleanup Categories

Niqaa currently reviews these categories:

- User caches
- Temporary files
- User logs
- App Store cache
- Safari, Chrome, Edge, Arc, Brave, and Firefox cache locations
- Crash reports
- Xcode DerivedData and module cache
- Developer caches including npm, pnpm, Yarn, SwiftPM, CocoaPods, Gradle, Rust, Composer, and pip
- Homebrew package-manager caches
- iPhone local backups and iOS update files
- Mail downloads
- User Trash
- Installer leftovers such as `.dmg`, `.pkg`, `.mpkg`, and `.ipsw`
- macOS update leftovers in `/Library/Updates`

### Safety Model

Niqaa is designed to be conservative:

- Safe categories focus on rebuildable cache, log, and temporary files.
- Review categories are off by default.
- Sensitive categories should be previewed before cleanup.
- Permanent delete is optional and must be chosen explicitly.
- User Trash and administrator cleanup are skipped unless permanent delete mode is selected.
- Running apps are detected and protected from cleanup.
- The app never cleans Documents, Desktop, Pictures, or iCloud Drive by default.
- The app does not upload file names, paths, scan results, or cleanup history.

### Disclaimer

Niqaa changes local files only after user confirmation. Users should review the preview and exclusion list before cleaning. Permanent delete cannot be undone from Trash.

### Permissions

The app may access local files only to scan and clean selected categories. It can request:

- **Notification permission** for optional dhikr reminders.
- **Files and folders permission** when macOS requires access to a location.
- **Administrator permission** only for the system-update category in `/Library/Updates`.

For a public App Store version, the system-update/admin path should be removed or converted to review-only because Mac App Store apps are expected to use sandboxed access.

### Build

```bash
./Scripts/build_app.sh
```

Outputs:

- `dist/Niqaa.app`
- `dist/Niqaa-macOS.zip`
- `dist/Niqaa.dmg`

Private font files can be placed locally in `LocalAssets/Fonts` before building. This directory is ignored by Git and is not committed to the repository.

### Run From Source

```bash
./Scripts/run_dev.sh
```

### Developer ID Notarization

For sharing outside the Mac App Store without Gatekeeper friction:

```bash
DEVELOPER_ID_APPLICATION="Developer ID Application: Your Name (TEAMID)" \
NOTARY_KEYCHAIN_PROFILE="notary-profile" \
./Scripts/sign_and_notarize.sh
```

You can also use `APPLE_ID`, `APP_SPECIFIC_PASSWORD`, and `TEAM_ID` instead of a keychain profile.

## License

Released under the MIT License. See [LICENSE](LICENSE).
