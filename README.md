# Niqaa / نقاء

**نقاء (Niqaa)** تطبيق خفيف، فائق السرعة وآمن لتنظيف النظام وإدارة الذاكرة، متاح لنظامي **macOS** و **Windows**. صُمم ليساعدك على فحص واسترجاع المساحة التخزينية وتنظيف ملفات الكاش، والملفات المؤقتة، ومخلفات البرامج والمطورين بأعلى معايير الأمان والشفافية. يوضح التطبيق الفرق بدقة بين المساحة **المكتشفة** والمساحة **الموفرة فعليًا**، دون المساس بأي من ملفاتك الشخصية.

الاسم العربي: **نقاء**
المعنى: الصفاء، النظافة، والوضوح.
الاسم الإنجليزي: **Niqaa**

المطور: **ماجد السعدي**
X: [iMl7x](https://x.com/iMl7x)  
الحقوق: جميع الحقوق محفوظة © 2026

## العربية

### أبرز المميزات وكيف طورنا الأداة؟

- **دعم كامل ومطابق لنظامي macOS و Windows**: واجهة أصلية وخفيفة تعمل من شريط القوائم (Menu Bar) في الماك، وصينية النظام (System Tray) في الويندوز.
- **محرك فحص متوازٍ فائق السرعة (Parallel Engine)**: فحص متزامن عبر نوى المعالج يراجع مئات الآلاف من الملفات والمواقع التخزينية في ثوانٍ معدودة.
- **فاحص الملفات الكبيرة الآمن 100% (Safe Large Files Inspector)**: كشف الملفات الأكبر من 100MB في مجلدات المستخدم مع زر معاينة "عرض في المجلد" بدون أي حذف تلقائي لحماية بياناتك.
- **مراقب الذاكرة الحية (Live RAM Monitor)**: قراءة فورية ودقيقة لنسبة استهلاك الذاكرة العشوائية (المستخدم والمتبقي) لمتابعة أداء وصحة جهازك لحظة بلحظة وبكل شفافية.
- **تنبيه ذكي لانخفاض المساحة**: مراقبة استباقية وتنبيه هادئ عند انخفاض مساحة القرص عن 15GB لتفادي تعليق الجهاز.
- **عرض المساحة الحرة لحظياً**: إظهار المساحة المتوفرة في شريط النظام بجانب الأيقونة لتكون على اطلاع دائم.
- **اختصار كيبورد عام وسريع**: `Cmd+Shift+N` (ماك) و `Ctrl+Shift+N` (ويندوز) لفتح اللوحة فوراً من أي مكان.
- **أمان وموثوقية عالية**:
  - كشف تلقائي للتطبيقات والمتصفحات النشطة لحمايتها من التنظيف أثناء الاستخدام.
  - النقل إلى السلة افتراضياً بدلاً من الحذف النهائي لمنحك فرصة المراجعة.
  - دعم قائمة استثناءات مخصصة لأي مسار أو ملف.
- **إضافة هادئة لكسب الأجر (اختيارية)**:
  - شريط أذكار لطيف وخفيف لكسب الأجر أثناء العمل اليومي، مع إمكانية النسخ بنقرة واحدة وتنبيهات صامتة.
  - دعم اختياري لمواقيت الصلاة الفلكية (100% بدون إنترنت) مع إمكانية إخفائها أو تفعيلها بحرية من الإعدادات.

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

**Niqaa** is a lightweight, ultra-fast, and safe system cleaner and memory optimizer natively designed for **macOS** and **Windows**. It empowers you to inspect, manage, and reclaim disk space from application caches, system logs, developer leftovers, and memory clutter with transparent safety controls. Niqaa clearly distinguishes between **Discovered** and **Actually Saved** space, never touching personal documents or running applications.

Arabic name: **نقاء** (Purity, cleanliness, clarity)  
English name: **Niqaa**  
Developer: **Majed Alsaadi** ([@iMl7x](https://x.com/iMl7x))

### Core Highlights & What We Improved

- **100% Native Parity (macOS & Windows)**: Complete feature and design alignment across platforms—runs unobtrusively from the macOS Menu Bar and Windows System Tray.
- **High-Performance Parallel Engine**: Asynchronously scans caches, temporary locations, and developer leftovers across CPU cores in seconds.
- **Safe Large Files Inspector (Zero-Risk)**: Quickly finds files >100MB across user directories with a read-only "Show in Finder / Explorer" button (no auto-deletion).
- **Live Memory / RAM Monitor**: Real-time transparent RAM usage monitoring (used, total, percentage) with one-click refresh to track system performance.
- **Smart Low Disk Space Warning**: Gentle, proactive notifications when available disk space drops below 15GB.
- **Live Free Space in Status Bar**: Real-time free disk space displayed directly next to the app icon in the menu bar and system tray.
- **Global Hotkey**: Instant toggling anywhere via `Cmd + Shift + N` (macOS) or `Ctrl + Shift + N` (Windows).
- **Rock-Solid Safety Model**:
  - Automatically detects and skips open browsers and running applications.
  - Safe default: Move to Trash / Recycle Bin instead of permanent deletion.
  - Custom exclusion list for user-specified paths.
  - Completely local execution with zero tracking or telemetry.
- **Subtle Spiritual Companion (Quiet & Optional)**:
  - A subtle, quiet dhikr bar to earn good deeds during daily work, with one-click tap-to-copy and silent notifications.
  - Optional offline astronomical prayer times (disabled by default, easily enabled or completely hidden).

### Cleanup Categories

Niqaa currently reviews and cleans these categories:

- User caches & temporary files
- User and diagnostic logs
- App Store & Windows Store caches
- Safari, Chrome, Edge, Arc, Brave, and Firefox caches (with running process detection)
- Crash reports & crash dumps
- Developer caches (Xcode DerivedData, npm, pnpm, Yarn, SwiftPM, CocoaPods, Gradle, Rust, Composer, pip, nuget)
- Container & VM caches (Docker buildx, OrbStack, iOS Simulators)
- Creative tools (Adobe Media Cache, Figma desktop cache)
- System package managers (Homebrew, winget)
- iPhone local backups and iOS update files
- Mail attachments and downloads
- User Trash / Recycle Bin
- Installer leftovers (`.dmg`, `.pkg`, `.mpkg`, `.iso`, `.exe`, `.msi`)
- System update leftovers (macOS `/Library/Updates` and Windows `SoftwareDistribution\Download`)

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

### Build & Run

#### macOS:
```bash
./Scripts/build_app.sh
```
Outputs:
- `dist/Niqaa.app`
- `dist/Niqaa-macOS.zip`
- `dist/Niqaa.dmg`

#### Windows:
```bash
cd windows
npm install
npm start
```
To package the portable distribution:
```bash
./windows/build_windows.sh
```
Output:
- `dist/windows/Niqaa-Windows-Portable.zip`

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
