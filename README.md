# Niqaa / نقاء

**Niqaa (نقاء)** is a lightweight, ultra-fast, and safe system cleaner, live storage & memory monitor natively crafted for **macOS** and **Windows**. It enables you to inspect, manage, and reclaim disk space from application caches, system logs, developer leftovers, and memory clutter with transparent safety controls. Niqaa clearly distinguishes between **Discovered** and **Actually Saved** space, never touching personal documents or running applications.

- **Developer**: [Majed Alsaadi](https://x.com/iMl7x) (@iMl7x)
- **Copyright**: © 2026 Majed Alsaadi. All rights reserved.
- **License**: MIT License

---

## English

### Core Highlights & What We Improved

- **100% Native Parity (macOS & Windows)**: Complete feature and design alignment across platforms—runs unobtrusively from the macOS Menu Bar and Windows System Tray.
- **Live Disk Space Monitor**: Real-time visual storage progress bar displaying used, available, and total disk space with color-coded health states (normal, warning at >85%, critical at >95%). Instantly refreshes when cleaning completes.
- **Live Memory / RAM Monitor**: Real-time transparent RAM usage monitoring (used, total, percentage) with one-click refresh to track system performance without artificial purges.
- **High-Performance Parallel Engine**: Asynchronously scans caches, temporary locations, and developer leftovers across CPU cores in seconds.
- **Zero Subprocess Overhead on Windows**: Switched disk space queries from deprecated `wmic` subprocesses to native Node.js `statfsSync`, querying available drive capacity in sub-milliseconds.
- **Safe Large Files Inspector (Zero-Risk)**: Quickly finds files >100MB across user directories with a read-only "Show in Finder / Explorer" button (no auto-deletion).
- **Taskbar Quick Scan Integration**: One-click "Quick Scan" from the macOS menu bar or Windows tray menu immediately triggers and displays scan results.
- **Smart Low Disk Space Warning**: Gentle, proactive notifications when available disk space drops below 15GB to prevent system freezes.
- **Live Free Space in Status Bar**: Real-time free disk space displayed directly next to the app icon in the menu bar and system tray tooltip.
- **Global Hotkey**: Instant toggling anywhere via `Cmd + Shift + N` (macOS) or `Ctrl + Shift + N` (Windows).
- **Rock-Solid Safety Model**:
  - Automatically detects and skips open browsers and running applications.
  - Safe default: Move to Trash / Recycle Bin instead of permanent deletion.
  - Custom exclusion list for user-specified paths.
  - Completely local execution with zero tracking or telemetry.
- **Subtle Spiritual Companion (Quiet & Optional)**:
  - A subtle, quiet dhikr bar to earn good deeds during daily work, with one-click tap-to-copy and silent notifications.
  - Optional offline astronomical prayer times calculation (100% offline, disabled by default, easily enabled or completely hidden).
  - Independent notification channels for dhikr and prayer reminders.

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

- **Notification permission** for optional dhikr and prayer reminders.
- **Files and folders permission** when macOS requires access to a location.
- **Administrator permission** only for the system-update category in `/Library/Updates`.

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

#### Developer ID Notarization (macOS):
```bash
DEVELOPER_ID_APPLICATION="Developer ID Application: Your Name (TEAMID)" \
NOTARY_KEYCHAIN_PROFILE="notary-profile" \
./Scripts/sign_and_notarize.sh
```

---

## العربية

**نقاء (Niqaa)** تطبيق خفيف، فائق السرعة وآمن لتنظيف النظام، ومراقبة مساحة القرص والذاكرة، متاح لنظامي **macOS** و **Windows**. صُمم ليساعدك على فحص واسترجاع المساحة التخزينية وتنظيف ملفات الكاش، والملفات المؤقتة، ومخلفات البرامج والمطورين بأعلى معايير الأمان والشفافية. يوضح التطبيق الفرق بدقة بين المساحة **المكتشفة** والمساحة **الموفرة فعليًا**، دون المساس بأي من ملفاتك الشخصية.

الاسم العربي: **نقاء** (الصفاء، النظافة، والوضوح)  
الاسم الإنجليزي: **Niqaa**  
المطور: **ماجد السعدي** ([@iMl7x](https://x.com/iMl7x))  
الحقوق: جميع الحقوق محفوظة © 2026  

### أبرز المميزات وكيف طورنا الأداة؟

- **دعم كامل ومطابق لنظامي macOS و Windows**: واجهة أصلية وخفيفة تعمل من شريط القوائم (Menu Bar) في الماك، وصينية النظام (System Tray) في الويندوز.
- **مراقب مساحة القرص الحي (Live Disk Space Monitor)**: شريط بياني حي ومباشر يوضح المساحة المستخدمة والمتوفرة والكلية ونسبة الامتلاء مع ألوان ذكية للحالة (طبيعي، تحذيري فوق 85%، حرج فوق 95%)، ويتحدث فورياً عند إتمام التنظيف.
- **مراقب الذاكرة الحية (Live RAM Monitor)**: قراءة فورية ودقيقة لنسبة استهلاك الذاكرة العشوائية (المستخدم والمتبقي) لمتابعة أداء وصحة جهازك لحظة بلحظة وبكل شفافية.
- **محرك فحص متوازٍ فائق السرعة (Parallel Engine)**: فحص متزامن عبر نوى المعالج يراجع مئات الآلاف من الملفات والمواقع التخزينية في ثوانٍ معدودة.
- **أداء فائق السرعة بدون عمليات فرعية في الويندوز**: قراءة مساحة القرص عبر دالة `statfsSync` الأصلية في Node.js في أجزاء من الميلي ثانية بدلاً من استدعاءات `wmic` البطيئة.
- **فاحص الملفات الكبيرة الآمن 100% (Safe Large Files Inspector)**: كشف الملفات الأكبر من 100MB في مجلدات المستخدم مع زر معاينة "عرض في المجلد" بدون أي حذف تلقائي لحماية بياناتك.
- **زر فحص سريع من شريط المهام**: إمكانية إطلاق الفحص بنقرة واحدة من قائمة صينية النظام في الويندوز أو شريط القوائم في الماك.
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
  - قنوات إشعارات مستقلة لكل من الأذكار ومواقيت الصلاة.

### الأقسام التي يراجعها

- كاش المستخدم والملفات المؤقتة
- سجلات المستخدم وتقارير الأعطال
- كاش متجر التطبيقات (Mac App Store & Windows Store)
- كاش المتصفحات: Safari وChrome وEdge وArc وBrave وFirefox (مع حماية البرامج المفتوحة)
- كاش المطورين: Xcode DerivedData، npm، pnpm، Yarn، SwiftPM، CocoaPods، Gradle، Rust، Composer، pip، nuget
- كاش الحاويات والأنظمة الافتراضية: Docker buildx، OrbStack، محاكيات iOS
- برامج التصميم والإبداع: Adobe Media Cache، كاش Figma
- مدير الحزم: Homebrew، winget
- نسخ iPhone المحلية وملفات تحديث iOS
- تنزيلات ومرفقات Mail
- سلة مهملات المستخدم (Recycle Bin / Trash)
- بقايا المثبتات: `.dmg`، `.pkg`، `.mpkg`، `.iso`، `.exe`، `.msi`
- بقايا تحديثات النظام (في macOS `/Library/Updates` وفي Windows `SoftwareDistribution\Download`)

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

### البناء والتشغيل

#### نظام macOS:
```bash
./Scripts/build_app.sh
```
النواتج:
- `dist/Niqaa.app`
- `dist/Niqaa-macOS.zip`
- `dist/Niqaa.dmg`

#### نظام Windows:
```bash
cd windows
npm install
npm start
```
لحزم النسخة المحمولة:
```bash
./windows/build_windows.sh
```
الناتج:
- `dist/windows/Niqaa-Windows-Portable.zip`

---

## License

Released under the MIT License. See [LICENSE](LICENSE).
