import AppKit
import Combine
import CoreText
import ServiceManagement
import SwiftUI
import UniformTypeIdentifiers
import UserNotifications

enum PanelTab: String, CaseIterable, Identifiable {
    case clean
    case preview
    case largeFiles
    case history
    case settings

    var id: String { rawValue }
}

enum DhikrMode: String, CaseIterable, Identifiable, Codable {
    case arabic
    case english
    case both

    var id: String { rawValue }
}

struct CleanupHistoryEntry: Identifiable, Codable, Sendable {
    let id: UUID
    let date: Date
    let bytesFreed: Int64
    let bytesMovedToTrash: Int64
    let removedCount: Int
    let skippedCount: Int
    let availableBefore: Int64?
    let availableAfter: Int64?
    let categoryIDs: [CategoryID]

    var totalChangedBytes: Int64 {
        bytesFreed + bytesMovedToTrash
    }
}

@MainActor
final class CleanerViewModel: ObservableObject {
    @Published var language: AppLanguage
    @Published var results: [CategoryScanResult] = []
    @Published var selectedIDs: Set<CategoryID>
    @Published var isScanning = false
    @Published var isCleaning = false
    @Published var isLoadingPreview = false
    @Published var statusMessageKey = "ready"
    @Published var lastScanDate: Date?
    @Published var availableDiskSpace: Int64?
    @Published var diskSpaceInfo: DiskSpaceInfo?
    @Published var lastSummary: CleanSummary?
    @Published var previewCategoryID: CategoryID?
    @Published var previewItems: [PreviewItem] = []
    @Published var largeFiles: [LargeFileItem] = []
    @Published var isLoadingLargeFiles = false
    @Published var history: [CleanupHistoryEntry] = []
    @Published var excludedPaths: [String] = []
    @Published var dhikrEnabled = true
    @Published var dhikrInterval: Double = 5
    @Published var dhikrMode: DhikrMode = .both
    @Published var dhikrReminderEnabled = true
    @Published var dhikrReminderMinutes: Double = 5
    @Published var dhikrSoundEnabled = false
    @Published var showMenuBarSpace = false
    @Published var globalHotkeyEnabled = true
    @Published var lowDiskAlertEnabled = true
    @Published var dhikrScheduleMode: String = "timeOfDay"
    @Published var prayerTimesEnabled = false
    @Published var selectedCityId = "riyadh"
    @Published var prayerReminderEnabled = false
    @Published var nextPrayerName: PrayerName?
    @Published var nextPrayerTime: Date?
    @Published var nextPrayerRemaining: String = ""
    @Published var memoryUsage: MemoryUsage?
    @Published var notificationStatusKey = "notificationStatus.unknown"
    @Published var launchAtLoginEnabled = false
    @Published var autoScanAtLaunch = false
    @Published var cleanupPreference: CleanupPreference = .moveToTrash
    @Published var launchAtLoginError: String?

    private let engine = CleanerEngine()
    private let defaults = UserDefaults.standard

    init() {
        let savedLanguage = defaults.string(forKey: AppPreferences.language)
        language = savedLanguage.flatMap(AppLanguage.init(rawValue:)) ?? .system
        selectedIDs = Set(CleanerCategory.all.filter(\.defaultSelected).map(\.id))
        history = Self.decode([CleanupHistoryEntry].self, from: defaults.data(forKey: AppPreferences.history)) ?? []
        excludedPaths = defaults.stringArray(forKey: AppPreferences.exclusions) ?? []
        dhikrEnabled = defaults.object(forKey: AppPreferences.dhikrEnabled) as? Bool ?? true
        let savedInterval = defaults.double(forKey: AppPreferences.dhikrInterval)
        dhikrInterval = savedInterval > 0 ? min(max(savedInterval, 3), 30) : 5
        dhikrMode = defaults.string(forKey: AppPreferences.dhikrMode).flatMap(DhikrMode.init(rawValue:)) ?? .both
        dhikrReminderEnabled = defaults.object(forKey: AppPreferences.dhikrReminderEnabled) as? Bool ?? true
        let reminderMinutes = defaults.double(forKey: AppPreferences.dhikrReminderMinutes)
        dhikrReminderMinutes = reminderMinutes > 0 ? min(max(reminderMinutes, 1), 60) : 5
        dhikrSoundEnabled = defaults.bool(forKey: AppPreferences.dhikrSoundEnabled)
        showMenuBarSpace = defaults.bool(forKey: AppPreferences.showMenuBarSpace)
        globalHotkeyEnabled = defaults.object(forKey: AppPreferences.globalHotkeyEnabled) as? Bool ?? true
        lowDiskAlertEnabled = defaults.object(forKey: AppPreferences.lowDiskAlert) as? Bool ?? true
        dhikrScheduleMode = defaults.string(forKey: AppPreferences.dhikrSchedule) ?? "timeOfDay"
        prayerTimesEnabled = defaults.bool(forKey: AppPreferences.prayerTimesEnabled)
        selectedCityId = defaults.string(forKey: AppPreferences.prayerCity) ?? "riyadh"
        prayerReminderEnabled = defaults.bool(forKey: AppPreferences.prayerReminderEnabled)
        autoScanAtLaunch = defaults.object(forKey: AppPreferences.autoScan) as? Bool ?? false
        cleanupPreference = defaults.string(forKey: AppPreferences.cleanupPreference)
            .flatMap(CleanupPreference.init(rawValue:)) ?? .moveToTrash
        refreshLaunchAtLogin()
        refreshDiskSpace()
        refreshNotificationStatus()
        refreshMemory()
        updatePrayerTimes()

        if autoScanAtLaunch {
            Task { scan() }
        }
    }

    var totalReclaimableBytes: Int64 {
        results.reduce(Int64(0)) { $0 + $1.bytes }
    }

    var selectedBytes: Int64 {
        results
            .filter { selectedIDs.contains($0.category.id) && $0.canClean }
            .reduce(Int64(0)) { $0 + $1.bytes }
    }

    var totalActuallySavedBytes: Int64 {
        history.reduce(Int64(0)) { $0 + $1.totalChangedBytes }
    }

    var selectedCleanableCategories: [CleanerCategory] {
        CleanerCategory.all.filter { category in
            guard selectedIDs.contains(category.id) else { return false }
            return result(for: category.id)?.canClean == true
        }
    }

    var selectedPreviewCategory: CleanerCategory? {
        guard let previewCategoryID else { return nil }
        return CleanerCategory.all.first { $0.id == previewCategoryID }
    }

    func text(_ key: String) -> String {
        L10n.text(key, language: language)
    }

    func setLanguage(_ nextLanguage: AppLanguage) {
        language = nextLanguage
        defaults.set(nextLanguage.rawValue, forKey: AppPreferences.language)
        AppPreferences.notifyChanged()
    }

    func result(for id: CategoryID) -> CategoryScanResult? {
        results.first { $0.category.id == id }
    }

    func isSelected(_ id: CategoryID) -> Bool {
        selectedIDs.contains(id)
    }

    func setSelected(_ isSelected: Bool, id: CategoryID) {
        if isSelected {
            selectedIDs.insert(id)
        } else {
            selectedIDs.remove(id)
        }
    }

    func selectAllCleanable() {
        let cleanable = results.filter(\.canClean).map(\.category.id)
        selectedIDs.formUnion(cleanable)
    }

    func deselectAll() {
        selectedIDs.removeAll()
    }

    func scan() {
        guard !isScanning && !isCleaning else { return }
        isScanning = true
        statusMessageKey = "scanning"
        lastSummary = nil

        let engine = engine
        let exclusions = Set(excludedPaths)
        Task.detached(priority: .userInitiated) {
            let scanResults = engine.scanAll(excludedPaths: exclusions)
            let diskInfo = engine.diskSpaceInfo()

            await MainActor.run {
                self.results = scanResults
                self.diskSpaceInfo = diskInfo
                self.availableDiskSpace = diskInfo?.availableBytes
                self.lastScanDate = Date()
                self.isScanning = false
                self.statusMessageKey = "scanComplete"
                self.selectedIDs.formUnion(
                    scanResults
                        .filter { $0.category.defaultSelected && $0.canClean }
                        .map(\.category.id)
                )
            }
        }
    }

    func cleanSelected() {
        guard !isScanning && !isCleaning else { return }
        let categories = selectedCleanableCategories
        guard !categories.isEmpty else {
            statusMessageKey = "nothingSelected"
            return
        }

        isCleaning = true
        statusMessageKey = "cleaning"
        let beforeSpace = availableDiskSpace
        let selectedCategoryIDs = categories.map(\.id)
        let engine = engine
        let exclusions = Set(excludedPaths)
        let cleanupPreference = cleanupPreference

        Task.detached(priority: .userInitiated) {
            let summary = engine.clean(
                categories: categories,
                excludedPaths: exclusions,
                cleanupPreference: cleanupPreference
            )
            let scanResults = engine.scanAll(excludedPaths: exclusions)
            let diskInfo = engine.diskSpaceInfo()

            await MainActor.run {
                self.lastSummary = summary
                self.results = scanResults
                self.diskSpaceInfo = diskInfo
                self.availableDiskSpace = diskInfo?.availableBytes
                self.lastScanDate = Date()
                self.isCleaning = false
                self.statusMessageKey = summary.skippedCount > 0 ? "partialClean" : "cleanComplete"
                self.addHistoryEntry(
                    summary: summary,
                    beforeSpace: beforeSpace,
                    afterSpace: diskInfo?.availableBytes,
                    categoryIDs: selectedCategoryIDs
                )
            }
        }
    }

    func loadPreview(for category: CleanerCategory) {
        previewCategoryID = category.id
        previewItems = []
        isLoadingPreview = true

        let engine = engine
        let exclusions = Set(excludedPaths)
        Task.detached(priority: .userInitiated) {
            let items = engine.previewItems(for: category, excludedPaths: exclusions)

            await MainActor.run {
                self.previewItems = items
                self.isLoadingPreview = false
            }
        }
    }

    func loadLargeFiles() {
        guard !isLoadingLargeFiles else { return }
        isLoadingLargeFiles = true
        let engine = engine

        Task.detached(priority: .userInitiated) {
            let items = engine.scanLargeFiles()
            await MainActor.run {
                self.largeFiles = items
                self.isLoadingLargeFiles = false
            }
        }
    }

    func setShowMenuBarSpace(_ enabled: Bool) {
        showMenuBarSpace = enabled
        defaults.set(enabled, forKey: AppPreferences.showMenuBarSpace)
        AppPreferences.notifyChanged()
    }

    func setGlobalHotkeyEnabled(_ enabled: Bool) {
        globalHotkeyEnabled = enabled
        defaults.set(enabled, forKey: AppPreferences.globalHotkeyEnabled)
        AppPreferences.notifyChanged()
    }

    func setLowDiskAlert(_ enabled: Bool) {
        lowDiskAlertEnabled = enabled
        defaults.set(enabled, forKey: AppPreferences.lowDiskAlert)
        AppPreferences.notifyChanged()
    }

    func setDhikrScheduleMode(_ mode: String) {
        dhikrScheduleMode = mode
        defaults.set(mode, forKey: AppPreferences.dhikrSchedule)
        AppPreferences.notifyChanged()
    }

    func refreshMemory() {
        memoryUsage = engine.memoryUsage()
    }

    func setPrayerTimesEnabled(_ enabled: Bool) {
        prayerTimesEnabled = enabled
        defaults.set(enabled, forKey: AppPreferences.prayerTimesEnabled)
        AppPreferences.notifyChanged()
        updatePrayerTimes()
    }

    func setSelectedCity(_ cityId: String) {
        selectedCityId = cityId
        defaults.set(cityId, forKey: AppPreferences.prayerCity)
        AppPreferences.notifyChanged()
        updatePrayerTimes()
    }

    func setPrayerReminderEnabled(_ enabled: Bool) {
        prayerReminderEnabled = enabled
        defaults.set(enabled, forKey: AppPreferences.prayerReminderEnabled)
        AppPreferences.notifyChanged()
    }

    func updatePrayerTimes() {
        guard prayerTimesEnabled else { return }
        let city = PrayerCity.city(byId: selectedCityId)
        if let next = PrayerTimesEngine.nextPrayer(for: city) {
            nextPrayerName = next.prayer
            nextPrayerTime = next.time
            let hours = Int(next.timeRemaining) / 3600
            let mins = (Int(next.timeRemaining) % 3600) / 60
            nextPrayerRemaining = String(format: "%02d:%02d", hours, mins)
        }
    }

    var currentCityTimes: PrayerDayTimes {
        PrayerTimesEngine.calculate(for: PrayerCity.city(byId: selectedCityId))
    }

    func refreshDiskSpace() {
        diskSpaceInfo = engine.diskSpaceInfo()
        availableDiskSpace = diskSpaceInfo?.availableBytes
    }

    func refreshNotificationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { [weak self] settings in
            let key: String
            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                key = "notificationStatus.allowed"
            case .denied:
                key = "notificationStatus.denied"
            case .notDetermined:
                key = "notificationStatus.notDetermined"
            @unknown default:
                key = "notificationStatus.unknown"
            }

            DispatchQueue.main.async {
                self?.notificationStatusKey = key
            }
        }
    }

    func openTrash() {
        NSWorkspace.shared.open(URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent(".Trash"))
    }

    func openApplicationsFolder() {
        NSWorkspace.shared.open(URL(fileURLWithPath: "/Applications", isDirectory: true))
    }

    func openFirstRoot(for category: CleanerCategory) {
        guard let root = category.roots.first(where: { FileManager.default.fileExists(atPath: $0.path) }) else {
            return
        }
        NSWorkspace.shared.open(root)
    }

    func revealInFinder(_ url: URL) {
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    func revealAppInFinder() {
        NSWorkspace.shared.activateFileViewerSelecting([Bundle.main.bundleURL])
    }

    func openDeveloperProfile() {
        NSWorkspace.shared.open(AppInfo.xProfileURL)
    }

    func addExclusion() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = true
        panel.canCreateDirectories = false

        guard panel.runModal() == .OK else { return }
        let next = Set(excludedPaths).union(panel.urls.map { $0.standardizedFileURL.path })
        excludedPaths = next.sorted()
        saveExclusions()
        scan()
    }

    func removeExclusion(_ path: String) {
        excludedPaths.removeAll { $0 == path }
        saveExclusions()
        scan()
    }

    func setDhikrEnabled(_ enabled: Bool) {
        dhikrEnabled = enabled
        defaults.set(enabled, forKey: AppPreferences.dhikrEnabled)
        AppPreferences.notifyChanged()
    }

    func setDhikrInterval(_ interval: Double) {
        dhikrInterval = min(max(interval, 3), 30)
        defaults.set(dhikrInterval, forKey: AppPreferences.dhikrInterval)
    }

    func setDhikrMode(_ mode: DhikrMode) {
        dhikrMode = mode
        defaults.set(mode.rawValue, forKey: AppPreferences.dhikrMode)
        AppPreferences.notifyChanged()
    }

    func setDhikrReminderEnabled(_ enabled: Bool) {
        dhikrReminderEnabled = enabled
        defaults.set(enabled, forKey: AppPreferences.dhikrReminderEnabled)
        AppPreferences.notifyChanged()
        refreshNotificationStatus()
    }

    func setDhikrReminderMinutes(_ minutes: Double) {
        dhikrReminderMinutes = min(max(minutes, 1), 60)
        defaults.set(dhikrReminderMinutes, forKey: AppPreferences.dhikrReminderMinutes)
        AppPreferences.notifyChanged()
    }

    func setDhikrSoundEnabled(_ enabled: Bool) {
        dhikrSoundEnabled = enabled
        defaults.set(enabled, forKey: AppPreferences.dhikrSoundEnabled)
        AppPreferences.notifyChanged()
    }

    func sendTestDhikrNotification() {
        let entry = DhikrLibrary.entries.randomElement() ?? ("سبحان الله", "Glory be to Allah")
        let isArabic = language.isArabic
        let body: String
        switch dhikrMode {
        case .arabic:
            body = entry.arabic
        case .english:
            body = entry.english
        case .both:
            body = language.isArabic ? "\(entry.arabic)\n\(entry.english)" : "\(entry.english)\n\(entry.arabic)"
        }

        let soundEnabled = dhikrSoundEnabled
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { [weak self] granted, _ in
            guard granted else {
                DispatchQueue.main.async {
                    self?.notificationStatusKey = "notificationStatus.denied"
                }
                return
            }

            let content = UNMutableNotificationContent()
            content.title = isArabic ? "نقاء · تجربة الأذكار" : "Niqaa · Dhikr Test"
            content.body = body
            content.sound = soundEnabled ? .default : nil

            let request = UNNotificationRequest(
                identifier: "niqaa-dhikr-test-\(UUID().uuidString)",
                content: content,
                trigger: UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
            )
            UNUserNotificationCenter.current().add(request)

            DispatchQueue.main.async {
                self?.notificationStatusKey = "notificationStatus.testSent"
            }
        }
    }

    func setAutoScanAtLaunch(_ enabled: Bool) {
        autoScanAtLaunch = enabled
        defaults.set(enabled, forKey: AppPreferences.autoScan)
    }

    func setCleanupPreference(_ preference: CleanupPreference) {
        cleanupPreference = preference
        defaults.set(preference.rawValue, forKey: AppPreferences.cleanupPreference)
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        launchAtLoginError = nil

        do {
            if enabled {
                if SMAppService.mainApp.status != .enabled {
                    try SMAppService.mainApp.register()
                }
            } else if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            launchAtLoginError = error.localizedDescription
        }

        refreshLaunchAtLogin()
    }

    func exportLatestReport() {
        guard let entry = history.first else { return }

        let panel = NSSavePanel()
        panel.nameFieldStringValue = "Niqaa-Report.md"
        panel.allowedContentTypes = [.plainText]
        guard panel.runModal() == .OK, let url = panel.url else { return }

        let report = reportText(for: entry)
        do {
            try report.write(to: url, atomically: true, encoding: .utf8)
            NSWorkspace.shared.activateFileViewerSelecting([url])
        } catch {
            statusMessageKey = "exportFailed"
        }
    }

    func quit() {
        NSApplication.shared.terminate(nil)
    }

    private func refreshLaunchAtLogin() {
        launchAtLoginEnabled = SMAppService.mainApp.status == .enabled
    }

    private func addHistoryEntry(
        summary: CleanSummary,
        beforeSpace: Int64?,
        afterSpace: Int64?,
        categoryIDs: [CategoryID]
    ) {
        guard summary.removedCount > 0 || summary.skippedCount > 0 else { return }

        let entry = CleanupHistoryEntry(
            id: UUID(),
            date: Date(),
            bytesFreed: summary.bytesFreed,
            bytesMovedToTrash: summary.bytesMovedToTrash,
            removedCount: summary.removedCount,
            skippedCount: summary.skippedCount,
            availableBefore: beforeSpace,
            availableAfter: afterSpace,
            categoryIDs: categoryIDs
        )

        history.insert(entry, at: 0)
        history = Array(history.prefix(20))
        saveHistory()
    }

    private func reportText(for entry: CleanupHistoryEntry) -> String {
        let categoryNames = entry.categoryIDs.compactMap { id in
            CleanerCategory.all.first { $0.id == id }.map { text($0.titleKey) }
        }

        return """
        # Niqaa Report

        Date: \(entry.date.formatted(date: .abbreviated, time: .shortened))
        Freed: \(ByteFormat.string(entry.bytesFreed))
        Moved to Trash: \(ByteFormat.string(entry.bytesMovedToTrash))
        Removed items: \(entry.removedCount)
        Skipped items: \(entry.skippedCount)
        Available before: \(entry.availableBefore.map(ByteFormat.string) ?? "--")
        Available after: \(entry.availableAfter.map(ByteFormat.string) ?? "--")
        Categories: \(categoryNames.joined(separator: ", "))

        \(AppInfo.copyright)
        """
    }

    private func saveHistory() {
        defaults.set(Self.encode(history), forKey: AppPreferences.history)
    }

    private func saveExclusions() {
        defaults.set(excludedPaths, forKey: AppPreferences.exclusions)
    }

    private static func encode<T: Encodable>(_ value: T) -> Data? {
        try? JSONEncoder().encode(value)
    }

    private static func decode<T: Decodable>(_ type: T.Type, from data: Data?) -> T? {
        guard let data else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}

struct CleanerPanel: View {
    @ObservedObject var viewModel: CleanerViewModel
    @State private var showCleanConfirmation = false
    @State private var selectedTab: PanelTab = .clean
    @State private var showPrayerDetails = false

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            tabPicker
            Divider()
            content
            Divider()
            footer
        }
        .frame(width: 460, height: 640)
        .background(Color(nsColor: .windowBackgroundColor))
        .environment(\.layoutDirection, viewModel.language.layoutDirection)
        .confirmationDialog(
            viewModel.text("confirmTitle"),
            isPresented: $showCleanConfirmation,
            titleVisibility: .visible
        ) {
            Button(viewModel.text("confirmClean"), role: .destructive) {
                viewModel.cleanSelected()
            }
            Button(viewModel.text("cancel"), role: .cancel) {}
        } message: {
            Text(cleanConfirmationMessage)
        }
        .onReceive(Timer.publish(every: 30, on: .main, in: .common).autoconnect()) { _ in
            viewModel.updatePrayerTimes()
            viewModel.refreshMemory()
            viewModel.refreshDiskSpace()
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: viewModel.language.isArabic ? .trailing : .leading, spacing: 4) {
                Text(AppInfo.displayName)
                    .font(.system(size: 21, weight: .semibold, design: .rounded))
                    .foregroundStyle(.primary)
                Text(viewModel.text("app.tagline"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                DhikrTicker(
                    language: viewModel.language,
                    isEnabled: viewModel.dhikrEnabled,
                    mode: viewModel.dhikrMode,
                    interval: viewModel.dhikrInterval
                )
            }

            Spacer(minLength: 8)

            Picker("", selection: languageBinding) {
                ForEach(AppLanguage.allCases) { language in
                    Text(languageTitle(language)).tag(language)
                }
            }
            .pickerStyle(.segmented)
            .frame(width: 132)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
    }

    private var tabPicker: some View {
        Picker("", selection: $selectedTab) {
            ForEach(PanelTab.allCases) { tab in
                Text(tabTitle(tab)).tag(tab)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    @ViewBuilder
    private var content: some View {
        switch selectedTab {
        case .clean:
            cleanContent
        case .preview:
            previewContent
        case .largeFiles:
            largeFilesContent
        case .history:
            historyContent
        case .settings:
            settingsContent
        }
    }

    private var cleanContent: some View {
        VStack(spacing: 0) {
            prayerStrip
            summaryBar
            Divider()
            systemMonitorView
            Divider()
            actionBar
            Divider()
            categoryList
        }
    }

    @ViewBuilder
    private var prayerStrip: some View {
        if viewModel.prayerTimesEnabled, let next = viewModel.nextPrayerName {
            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    Image(systemName: "moon.stars.fill")
                        .foregroundStyle(.teal)
                        .font(.caption)
                    Text("\(viewModel.text("nextPrayer")): \(viewModel.text("prayer.\(next.rawValue)"))")
                        .font(.caption.weight(.medium))
                    Text("\(viewModel.text("in")) \(viewModel.nextPrayerRemaining)")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.teal)
                    Spacer()
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showPrayerDetails.toggle()
                        }
                    } label: {
                        Image(systemName: showPrayerDetails ? "chevron.up" : "chevron.down")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .background(Color.teal.opacity(0.08))

                if showPrayerDetails {
                    let times = viewModel.currentCityTimes
                    HStack(spacing: 12) {
                        prayerTimeCell(name: "fajr", date: times.fajr)
                        prayerTimeCell(name: "sunrise", date: times.sunrise)
                        prayerTimeCell(name: "dhuhr", date: times.dhuhr)
                        prayerTimeCell(name: "asr", date: times.asr)
                        prayerTimeCell(name: "maghrib", date: times.maghrib)
                        prayerTimeCell(name: "isha", date: times.isha)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .background(Color.teal.opacity(0.04))
                }
                Divider()
            }
        }
    }

    private func prayerTimeCell(name: String, date: Date) -> some View {
        VStack(spacing: 2) {
            Text(viewModel.text("prayer.\(name)"))
                .font(.system(size: 9))
                .foregroundStyle(.secondary)
            Text(date.formatted(date: .omitted, time: .shortened))
                .font(.system(size: 9.5, weight: .semibold))
        }
    }

    private var systemMonitorView: some View {
        VStack(spacing: 5) {
            // Disk Space Monitor
            HStack(spacing: 8) {
                Image(systemName: "internaldrive.fill")
                    .foregroundStyle(diskColor)
                    .font(.caption)
                Text(viewModel.text("diskMonitor"))
                    .font(.caption.weight(.medium))
                if let disk = viewModel.diskSpaceInfo {
                    Text("\(disk.percentUsed)%")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(diskColor)
                    ProgressView(value: Double(disk.percentUsed), total: 100)
                        .progressViewStyle(.linear)
                        .tint(diskColor)
                        .frame(maxWidth: 55)
                    Spacer()
                    Text("\(disk.availableFormatted) / \(disk.totalFormatted)")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(.secondary)
                } else {
                    Spacer()
                }
                Button {
                    viewModel.refreshDiskSpace()
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 9.5))
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                .help(viewModel.text("refresh"))
            }

            // RAM Monitor
            HStack(spacing: 8) {
                Image(systemName: "memorychip")
                    .foregroundStyle(.blue)
                    .font(.caption)
                Text(viewModel.text("ramOptimizer"))
                    .font(.caption.weight(.medium))
                if let ram = viewModel.memoryUsage {
                    Text("\(ram.percentUsed)%")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(ram.percentUsed > 85 ? .orange : .primary)
                    ProgressView(value: Double(ram.percentUsed), total: 100)
                        .progressViewStyle(.linear)
                        .tint(ram.percentUsed > 85 ? .orange : .blue)
                        .frame(maxWidth: 55)
                    Spacer()
                    Text("\(ByteFormat.string(Int64(ram.usedBytes))) / \(ByteFormat.string(Int64(ram.totalBytes)))")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(.secondary)
                } else {
                    Spacer()
                }
                Button {
                    viewModel.refreshMemory()
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 9.5))
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                .help(viewModel.text("refresh"))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .background(Color.blue.opacity(0.05))
    }

    private var diskColor: Color {
        guard let disk = viewModel.diskSpaceInfo else { return .teal }
        if disk.percentUsed >= 95 { return .red }
        if disk.percentUsed >= 85 { return .orange }
        return .teal
    }

    private var summaryBar: some View {
        HStack(spacing: 10) {
            MetricView(
                title: viewModel.text("available"),
                value: viewModel.availableDiskSpace.map(ByteFormat.string) ?? "--",
                color: .green
            )
            MetricView(
                title: viewModel.text("discovered"),
                value: ByteFormat.string(viewModel.totalReclaimableBytes),
                color: .orange
            )
            MetricView(
                title: viewModel.text("actuallySaved"),
                value: ByteFormat.string(viewModel.totalActuallySavedBytes),
                color: .blue
            )
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, viewModel.history.isEmpty ? 6 : 12)
    }

    private var actionBar: some View {
        HStack(spacing: 8) {
            if viewModel.history.isEmpty {
                Label(viewModel.text("noCleanYet"), systemImage: "info.circle")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Label(viewModel.text("cleaningRecorded"), systemImage: "checkmark.circle")
                    .font(.caption)
                    .foregroundStyle(.green)
            }

            Spacer(minLength: 6)

            Button {
                viewModel.scan()
            } label: {
                Label(viewModel.isScanning ? viewModel.text("scanning") : scanTitle, systemImage: "arrow.clockwise")
            }
            .disabled(viewModel.isScanning || viewModel.isCleaning)
            .keyboardShortcut("r", modifiers: [.command])

            Button {
                showCleanConfirmation = true
            } label: {
                Label(viewModel.isCleaning ? viewModel.text("cleaning") : viewModel.text("clean"), systemImage: "eraser")
            }
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.selectedBytes == 0 || viewModel.isScanning || viewModel.isCleaning)
            .help("\(viewModel.text("selectedToClean")) \(ByteFormat.string(viewModel.selectedBytes))")

            Button {
                if let category = viewModel.selectedPreviewCategory ?? CleanerCategory.all.first {
                    viewModel.loadPreview(for: category)
                    selectedTab = .preview
                }
            } label: {
                Image(systemName: "eye")
            }
            .help(viewModel.text("preview"))

            Button {
                viewModel.openTrash()
            } label: {
                Image(systemName: "trash")
            }
            .help(viewModel.text("openTrash"))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    private var categoryList: some View {
        VStack(spacing: 0) {
            HStack {
                if viewModel.isScanning {
                    ProgressView()
                        .controlSize(.small)
                    Text(viewModel.text("scanning"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else if !viewModel.results.isEmpty {
                    Text("\(viewModel.results.filter(\.canClean).count) \(viewModel.text("items"))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Button(viewModel.text("selectAll")) {
                    viewModel.selectAllCleanable()
                }
                .buttonStyle(.plain)
                .font(.caption)
                .foregroundStyle(.blue)
                .disabled(viewModel.isScanning || viewModel.isCleaning || viewModel.results.isEmpty)

                Text("·")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Button(viewModel.text("deselectAll")) {
                    viewModel.deselectAll()
                }
                .buttonStyle(.plain)
                .font(.caption)
                .foregroundStyle(.secondary)
                .disabled(viewModel.isScanning || viewModel.isCleaning || viewModel.selectedIDs.isEmpty)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 2)

            ScrollView {
                LazyVStack(spacing: 8) {
                    if viewModel.results.isEmpty && !viewModel.isScanning {
                        Text(viewModel.text("noResults"))
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, minHeight: 150)
                    }

                    ForEach(CleanerCategory.all) { category in
                        CategoryRow(
                            category: category,
                            result: viewModel.result(for: category.id),
                            isSelected: viewModel.isSelected(category.id),
                            language: viewModel.language,
                            setSelected: { viewModel.setSelected($0, id: category.id) },
                            openLocation: { viewModel.openFirstRoot(for: category) },
                            preview: {
                                viewModel.loadPreview(for: category)
                                selectedTab = .preview
                            }
                        )
                    }
                }
                .padding(16)
            }
        }
    }

    private var previewContent: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Picker(viewModel.text("category"), selection: previewSelectionBinding) {
                    ForEach(CleanerCategory.all) { category in
                        Text(viewModel.text(category.titleKey)).tag(Optional(category.id))
                    }
                }
                .frame(maxWidth: .infinity)

                Button {
                    if let category = viewModel.selectedPreviewCategory {
                        viewModel.loadPreview(for: category)
                    }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .help(viewModel.text("refresh"))
            }
            .padding(16)

            Divider()

            ScrollView {
                LazyVStack(spacing: 8) {
                    if viewModel.isLoadingPreview {
                        ProgressView()
                            .frame(maxWidth: .infinity, minHeight: 180)
                    } else if viewModel.previewItems.isEmpty {
                        Text(viewModel.text("noPreviewItems"))
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, minHeight: 180)
                    } else {
                        ForEach(viewModel.previewItems) { item in
                            PreviewItemRow(
                                item: item,
                                language: viewModel.language,
                                reveal: { viewModel.revealInFinder(item.url) }
                            )
                        }
                    }
                }
                .padding(16)
            }
        }
        .onAppear {
            if viewModel.selectedPreviewCategory == nil, let first = CleanerCategory.all.first {
                viewModel.loadPreview(for: first)
            }
        }
    }

    private var largeFilesContent: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Label(
                    "\(viewModel.largeFiles.count) \(viewModel.text("largeFilesFound"))",
                    systemImage: "doc.badge.gearshape"
                )
                .font(.caption)
                .foregroundStyle(.secondary)

                Spacer()

                Button {
                    viewModel.loadLargeFiles()
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .help(viewModel.text("refresh"))
                .disabled(viewModel.isLoadingLargeFiles)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

            Divider()

            ScrollView {
                LazyVStack(spacing: 8) {
                    if viewModel.isLoadingLargeFiles {
                        ProgressView()
                            .frame(maxWidth: .infinity, minHeight: 200)
                    } else if viewModel.largeFiles.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "checkmark.seal")
                                .font(.system(size: 32))
                                .foregroundStyle(.secondary.opacity(0.6))
                            Text(viewModel.text("noLargeFiles"))
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, minHeight: 200)
                    } else {
                        ForEach(viewModel.largeFiles) { item in
                            LargeFileRow(
                                item: item,
                                language: viewModel.language,
                                reveal: { viewModel.revealInFinder(item.url) }
                            )
                        }
                    }
                }
                .padding(16)
            }
        }
        .onAppear {
            if viewModel.largeFiles.isEmpty {
                viewModel.loadLargeFiles()
            }
        }
    }

    private var historyContent: some View {
        VStack(spacing: 0) {
            HStack {
                Text(viewModel.text("history"))
                    .font(.headline)
                Spacer()
                Button {
                    viewModel.exportLatestReport()
                } label: {
                    Label(viewModel.text("exportReport"), systemImage: "square.and.arrow.up")
                }
                .disabled(viewModel.history.isEmpty)
            }
            .padding(16)

            Divider()

            ScrollView {
                LazyVStack(spacing: 8) {
                    if viewModel.history.isEmpty {
                        Text(viewModel.text("noHistory"))
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, minHeight: 220)
                    } else {
                        ForEach(viewModel.history) { entry in
                            HistoryRow(entry: entry, language: viewModel.language)
                        }
                    }
                }
                .padding(16)
            }
        }
    }

    private var settingsContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SettingsSection(title: viewModel.text("general")) {
                    Toggle(viewModel.text("launchAtLogin"), isOn: launchAtLoginBinding)
                    Toggle(viewModel.text("autoScanAtLaunch"), isOn: autoScanBinding)
                    Toggle(viewModel.text("showMenuBarSpace"), isOn: showMenuBarSpaceBinding)
                    Toggle(viewModel.text("globalHotkey"), isOn: globalHotkeyBinding)
                    Toggle(viewModel.text("lowDiskAlert"), isOn: lowDiskAlertBinding)

                    if let error = viewModel.launchAtLoginError {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }

                    HStack(spacing: 8) {
                        Button {
                            viewModel.revealAppInFinder()
                        } label: {
                            Label(viewModel.text("showInFinder"), systemImage: "finder")
                        }

                        Button {
                            viewModel.openApplicationsFolder()
                        } label: {
                            Label(viewModel.text("applications"), systemImage: "folder")
                        }
                    }
                }

                SettingsSection(title: viewModel.text("cleanupSafety")) {
                    Picker(viewModel.text("cleanupMode"), selection: cleanupPreferenceBinding) {
                        ForEach(CleanupPreference.allCases) { preference in
                            Text(cleanupPreferenceTitle(preference)).tag(preference)
                        }
                    }
                    .pickerStyle(.segmented)

                    Label(cleanupPreferenceHelp, systemImage: cleanupPreferenceIcon)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "exclamationmark.shield")
                            .foregroundStyle(.orange)
                        VStack(alignment: viewModel.language.isArabic ? .trailing : .leading, spacing: 3) {
                            Text(viewModel.text("disclaimerTitle"))
                                .font(.caption.weight(.semibold))
                            Text(viewModel.text("disclaimerBody"))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: viewModel.language.isArabic ? .trailing : .leading)
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color.orange.opacity(0.08))
                    )
                }

                SettingsSection(title: viewModel.text("dhikr")) {
                    Toggle(viewModel.text("showDhikr"), isOn: dhikrEnabledBinding)
                    Toggle(viewModel.text("dhikrReminder"), isOn: dhikrReminderEnabledBinding)
                    Toggle(viewModel.text("dhikrSound"), isOn: dhikrSoundBinding)
                        .disabled(!viewModel.dhikrReminderEnabled)

                    Picker(viewModel.text("dhikrSchedule"), selection: dhikrScheduleBinding) {
                        Text(viewModel.text("dhikrSchedule.timeOfDay")).tag("timeOfDay")
                        Text(viewModel.text("dhikrSchedule.all")).tag("all")
                    }
                    .pickerStyle(.segmented)

                    Picker(viewModel.text("dhikrMode"), selection: dhikrModeBinding) {
                        ForEach(DhikrMode.allCases) { mode in
                            Text(dhikrModeTitle(mode)).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    Stepper(
                        "\(viewModel.text("dhikrInterval")): \(Int(viewModel.dhikrInterval))s",
                        value: dhikrIntervalBinding,
                        in: 3...30,
                        step: 1
                    )

                    Stepper(
                        "\(viewModel.text("dhikrReminderEvery")): \(Int(viewModel.dhikrReminderMinutes)) \(viewModel.text("minutes"))",
                        value: dhikrReminderMinutesBinding,
                        in: 1...60,
                        step: 1
                    )
                    .disabled(!viewModel.dhikrReminderEnabled)
                }

                SettingsSection(title: viewModel.text("prayerTimes")) {
                    Toggle(viewModel.text("showPrayerTimes"), isOn: prayerTimesBinding)

                    if viewModel.prayerTimesEnabled {
                        Picker(viewModel.text("prayerCity"), selection: selectedCityBinding) {
                            ForEach(PrayerCity.all) { city in
                                Text(viewModel.language.isArabic ? city.nameAr : city.nameEn).tag(city.id)
                            }
                        }

                        Toggle(viewModel.text("prayerReminder"), isOn: prayerReminderBinding)
                    }
                }

                SettingsSection(title: viewModel.text("exclusions")) {
                    HStack {
                        Button {
                            viewModel.addExclusion()
                        } label: {
                            Label(viewModel.text("addExclusion"), systemImage: "plus")
                        }
                        Spacer()
                    }

                    if viewModel.excludedPaths.isEmpty {
                        Text(viewModel.text("noExclusions"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(viewModel.excludedPaths, id: \.self) { path in
                            HStack(spacing: 8) {
                                Text(path)
                                    .font(.caption)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                                Spacer()
                                Button {
                                    viewModel.removeExclusion(path)
                                } label: {
                                    Image(systemName: "xmark.circle")
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                SettingsSection(title: viewModel.text("appActions")) {
                    HStack(spacing: 8) {
                        Button {
                            viewModel.openTrash()
                        } label: {
                            Label(viewModel.text("openTrash"), systemImage: "trash")
                        }
                        Button {
                            viewModel.quit()
                        } label: {
                            Label(viewModel.text("quit"), systemImage: "power")
                        }
                    }
                }
            }
            .padding(16)
        }
    }

    private var footer: some View {
        HStack(spacing: 8) {
            Text(viewModel.text(viewModel.statusMessageKey))
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            if let summary = viewModel.lastSummary {
                Text(summaryText(summary))
                    .font(.caption)
                    .foregroundStyle(summary.skippedCount > 0 ? .orange : .secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            DeveloperCredit(language: viewModel.language, openProfile: viewModel.openDeveloperProfile)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 9)
    }

    private var languageBinding: Binding<AppLanguage> {
        Binding(
            get: { viewModel.language },
            set: { viewModel.setLanguage($0) }
        )
    }

    private var previewSelectionBinding: Binding<CategoryID?> {
        Binding(
            get: { viewModel.previewCategoryID },
            set: { id in
                guard let id, let category = CleanerCategory.all.first(where: { $0.id == id }) else {
                    return
                }
                viewModel.loadPreview(for: category)
            }
        )
    }

    private var launchAtLoginBinding: Binding<Bool> {
        Binding(
            get: { viewModel.launchAtLoginEnabled },
            set: { viewModel.setLaunchAtLogin($0) }
        )
    }

    private var autoScanBinding: Binding<Bool> {
        Binding(
            get: { viewModel.autoScanAtLaunch },
            set: { viewModel.setAutoScanAtLaunch($0) }
        )
    }

    private var cleanupPreferenceBinding: Binding<CleanupPreference> {
        Binding(
            get: { viewModel.cleanupPreference },
            set: { viewModel.setCleanupPreference($0) }
        )
    }

    private var dhikrEnabledBinding: Binding<Bool> {
        Binding(
            get: { viewModel.dhikrEnabled },
            set: { viewModel.setDhikrEnabled($0) }
        )
    }

    private var dhikrModeBinding: Binding<DhikrMode> {
        Binding(
            get: { viewModel.dhikrMode },
            set: { viewModel.setDhikrMode($0) }
        )
    }

    private var dhikrIntervalBinding: Binding<Double> {
        Binding(
            get: { viewModel.dhikrInterval },
            set: { viewModel.setDhikrInterval($0) }
        )
    }

    private var dhikrReminderEnabledBinding: Binding<Bool> {
        Binding(
            get: { viewModel.dhikrReminderEnabled },
            set: { viewModel.setDhikrReminderEnabled($0) }
        )
    }

    private var dhikrReminderMinutesBinding: Binding<Double> {
        Binding(
            get: { viewModel.dhikrReminderMinutes },
            set: { viewModel.setDhikrReminderMinutes($0) }
        )
    }

    private var dhikrSoundBinding: Binding<Bool> {
        Binding(
            get: { viewModel.dhikrSoundEnabled },
            set: { viewModel.setDhikrSoundEnabled($0) }
        )
    }

    private var showMenuBarSpaceBinding: Binding<Bool> {
        Binding(
            get: { viewModel.showMenuBarSpace },
            set: { viewModel.setShowMenuBarSpace($0) }
        )
    }

    private var globalHotkeyBinding: Binding<Bool> {
        Binding(
            get: { viewModel.globalHotkeyEnabled },
            set: { viewModel.setGlobalHotkeyEnabled($0) }
        )
    }

    private var lowDiskAlertBinding: Binding<Bool> {
        Binding(
            get: { viewModel.lowDiskAlertEnabled },
            set: { viewModel.setLowDiskAlert($0) }
        )
    }

    private var dhikrScheduleBinding: Binding<String> {
        Binding(
            get: { viewModel.dhikrScheduleMode },
            set: { viewModel.setDhikrScheduleMode($0) }
        )
    }

    private var prayerTimesBinding: Binding<Bool> {
        Binding(
            get: { viewModel.prayerTimesEnabled },
            set: { viewModel.setPrayerTimesEnabled($0) }
        )
    }

    private var selectedCityBinding: Binding<String> {
        Binding(
            get: { viewModel.selectedCityId },
            set: { viewModel.setSelectedCity($0) }
        )
    }

    private var prayerReminderBinding: Binding<Bool> {
        Binding(
            get: { viewModel.prayerReminderEnabled },
            set: { viewModel.setPrayerReminderEnabled($0) }
        )
    }

    private var scanTitle: String {
        viewModel.results.isEmpty ? viewModel.text("scan") : viewModel.text("rescan")
    }

    private func languageTitle(_ language: AppLanguage) -> String {
        switch language {
        case .system:
            viewModel.language.isArabic ? "النظام" : "System"
        case .arabic:
            "عربي"
        case .english:
            "EN"
        }
    }

    private func tabTitle(_ tab: PanelTab) -> String {
        viewModel.text("tab.\(tab.rawValue)")
    }

    private func dhikrModeTitle(_ mode: DhikrMode) -> String {
        viewModel.text("dhikrMode.\(mode.rawValue)")
    }

    private func cleanupPreferenceTitle(_ preference: CleanupPreference) -> String {
        viewModel.text("cleanupMode.\(preference.rawValue)")
    }

    private var cleanupPreferenceHelp: String {
        viewModel.text("cleanupMode.\(viewModel.cleanupPreference.rawValue).help")
    }

    private var cleanupPreferenceIcon: String {
        viewModel.cleanupPreference == .moveToTrash ? "trash" : "delete.left"
    }

    private var cleanConfirmationMessage: String {
        [
            viewModel.text("confirmMessage"),
            "\(viewModel.text("cleanupMode")): \(cleanupPreferenceTitle(viewModel.cleanupPreference))",
            viewModel.text("disclaimerBody")
        ].joined(separator: "\n\n")
    }

    private func summaryText(_ summary: CleanSummary) -> String {
        let freed = "\(viewModel.text("freed")) \(ByteFormat.string(summary.bytesFreed))"
        let trashed = "\(viewModel.text("movedToTrash")) \(ByteFormat.string(summary.bytesMovedToTrash))"
        if summary.bytesMovedToTrash > 0 {
            return "\(freed) · \(trashed)"
        }
        return freed
    }
}

private struct DhikrTicker: View {
    let language: AppLanguage
    let isEnabled: Bool
    let mode: DhikrMode
    let interval: Double
    @State private var index = 0
    @State private var rotator = DhikrRotator()
    @State private var showCopiedFeedback = false

    var body: some View {
        Group {
            if isEnabled {
                HStack(spacing: 8) {
                    Image(systemName: showCopiedFeedback ? "checkmark.circle.fill" : "text.quote")
                        .foregroundStyle(showCopiedFeedback ? .green : .teal)

                    ZStack(alignment: language.isArabic ? .trailing : .leading) {
                        if showCopiedFeedback {
                            Text(language.isArabic ? "تم النسخ للحافظة" : "Copied to clipboard")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.green)
                                .transition(.opacity)
                        } else {
                            Text(currentText)
                                .id(index)
                                .font(DhikrFont.preferred(size: 16))
                                .lineLimit(1)
                                .minimumScaleFactor(0.72)
                                .transition(
                                    .asymmetric(
                                        insertion: .move(edge: .top).combined(with: .opacity),
                                        removal: .move(edge: .bottom).combined(with: .opacity)
                                    )
                                )
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: language.isArabic ? .trailing : .leading)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        copyCurrentText()
                    }
                    .help(language.isArabic ? "اضغط لنسخ الذكر" : "Click to copy dhikr")

                    Button {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            index = randomNextIndex()
                        }
                    } label: {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(.teal.opacity(0.85))
                    }
                    .buttonStyle(.plain)
                    .help(language.isArabic ? "الذكر التالي" : "Next dhikr")
                }
                .padding(.horizontal, 10)
                .frame(height: 36)
                .background(
                    Capsule(style: .continuous)
                        .fill(Color.teal.opacity(0.10))
                        .overlay(
                            Capsule(style: .continuous)
                                .stroke(Color.teal.opacity(showCopiedFeedback ? 0.4 : 0.14), lineWidth: 1)
                        )
                )
                .frame(maxWidth: .infinity, alignment: language.isArabic ? .trailing : .leading)
                .padding(.top, 4)
                .padding(.trailing, language.isArabic ? 0 : 12)
                .padding(.leading, language.isArabic ? 12 : 0)
                .clipShape(Capsule(style: .continuous))
                .transition(.opacity.combined(with: .move(edge: .top)))
                .accessibilityLabel(currentText)
                .task(id: "\(interval)-\(mode.rawValue)-\(isEnabled)") {
                    while !Task.isCancelled {
                        try? await Task.sleep(for: .seconds(interval))
                        guard !Task.isCancelled else { return }
                        await MainActor.run {
                            if !showCopiedFeedback {
                                withAnimation(.easeInOut(duration: 0.45)) {
                                    index = randomNextIndex()
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private func copyCurrentText() {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(currentText, forType: .string)

        withAnimation {
            showCopiedFeedback = true
        }

        Task {
            try? await Task.sleep(for: .seconds(1.5))
            await MainActor.run {
                withAnimation {
                    showCopiedFeedback = false
                }
            }
        }
    }

    private var currentText: String {
        let entry = DhikrLibrary.entries[index % DhikrLibrary.entries.count]
        switch mode {
        case .arabic:
            return entry.arabic
        case .english:
            return entry.english
        case .both:
            return language.isArabic ? "\(entry.arabic) · \(entry.english)" : "\(entry.english) · \(entry.arabic)"
        }
    }

    private func randomNextIndex() -> Int {
        let next = rotator.next()
        return DhikrLibrary.entries.firstIndex { $0.arabic == next.arabic } ?? ((index + 1) % DhikrLibrary.entries.count)
    }
}

private struct LargeFileRow: View {
    let item: LargeFileItem
    let language: AppLanguage
    let reveal: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "doc.fill")
                .font(.system(size: 20))
                .foregroundStyle(.blue)

            VStack(alignment: language.isArabic ? .trailing : .leading, spacing: 2) {
                Text(item.name)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .truncationMode(.middle)

                Text(item.path)
                    .font(.system(size: 10))
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }

            Spacer(minLength: 8)

            Text(ByteFormat.string(item.bytes))
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(.primary)

            Button {
                reveal()
            } label: {
                Image(systemName: "magnifyingglass")
            }
            .help(L10n.text("showInFinder", language: language))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color(nsColor: .controlBackgroundColor))
        )
    }
}

@MainActor
private enum DhikrFont {
    static let postScriptName = "thmanyahserifdisplay-Medium"
    private static let bundledFileName = "thmanyahserifdisplay-Medium"
    private static let bundledFileExtension = "otf"
    private static var didRegisterBundledFont = false

    static func preferred(size: CGFloat) -> Font {
        registerBundledFontIfAvailable()

        if NSFont(name: postScriptName, size: size) != nil {
            return .custom(postScriptName, size: size)
        }

        return .system(size: size, weight: .semibold, design: .rounded)
    }

    private static func registerBundledFontIfAvailable() {
        guard !didRegisterBundledFont else { return }
        didRegisterBundledFont = true

        guard let fontURL = Bundle.main.url(
            forResource: bundledFileName,
            withExtension: bundledFileExtension,
            subdirectory: "Fonts"
        ) else {
            return
        }

        CTFontManagerRegisterFontsForURL(fontURL as CFURL, .process, nil)
    }
}

private struct MetricView: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
        .padding(.horizontal, 10)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(color.opacity(0.10))
        )
    }
}

private struct DeveloperCredit: View {
    let language: AppLanguage
    let openProfile: () -> Void

    var body: some View {
        HStack(spacing: 6) {
            VStack(alignment: language.isArabic ? .trailing : .leading, spacing: 1) {
                Text(AppInfo.copyright)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
                Text("\(L10n.text("developer", language: language)) \(AppInfo.developerName)")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Button {
                openProfile()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "xmark")
                        .font(.system(size: 8, weight: .bold))
                    Text("iMl7x")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                }
                .padding(.horizontal, 7)
                .padding(.vertical, 4)
                .background(
                    Capsule(style: .continuous)
                        .fill(Color(nsColor: .controlBackgroundColor))
                )
            }
            .buttonStyle(.plain)
            .help("x.com/iMl7x")
        }
    }
}

private struct CategoryRow: View {
    let category: CleanerCategory
    let result: CategoryScanResult?
    let isSelected: Bool
    let language: AppLanguage
    let setSelected: (Bool) -> Void
    let openLocation: () -> Void
    let preview: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Toggle("", isOn: selectionBinding)
                .labelsHidden()
                .disabled(!canSelect)

            Image(systemName: iconName)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(iconColor)
                .frame(width: 24)

            VStack(alignment: language.isArabic ? .trailing : .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(L10n.text(category.titleKey, language: language))
                        .font(.system(size: 13, weight: .semibold))
                        .lineLimit(1)
                    SafetyBadge(safety: category.safety, language: language)
                }

                Text(L10n.text(category.subtitleKey, language: language))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 4) {
                Text(result.map { ByteFormat.string($0.bytes) } ?? "--")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Text(itemText)
                    .font(.caption2)
                    .foregroundStyle((result?.isBlocked ?? false) ? .orange : .secondary)
                    .lineLimit(1)
            }
            .frame(width: 86, alignment: .trailing)

            Button {
                preview()
            } label: {
                Image(systemName: "eye")
            }
            .buttonStyle(.plain)
            .help(L10n.text("preview", language: language))

            Button {
                openLocation()
            } label: {
                Image(systemName: "folder")
            }
            .buttonStyle(.plain)
            .help(L10n.text("openLocation", language: language))
            .opacity(hasLocation ? 1 : 0.35)
            .disabled(!hasLocation)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color(nsColor: .controlBackgroundColor))
        )
    }

    private var selectionBinding: Binding<Bool> {
        Binding(
            get: { isSelected },
            set: { setSelected($0) }
        )
    }

    private var canSelect: Bool {
        guard let result else { return true }
        return result.canClean
    }

    private var hasLocation: Bool {
        category.roots.contains { FileManager.default.fileExists(atPath: $0.path) }
    }

    private var itemText: String {
        guard let result else {
            return L10n.text("never", language: language)
        }

        if !result.isReadable {
            return L10n.text("permissionNeeded", language: language)
        }

        if result.isBlocked {
            return "\(L10n.text("close", language: language)) \(result.blockedAppNames.joined(separator: ", "))"
        }

        return "\(result.itemCount) \(L10n.text("items", language: language))"
    }

    private var iconName: String {
        switch category.id {
        case .userCaches:
            "tray.full"
        case .temporary:
            "timer"
        case .logs:
            "doc.text.magnifyingglass"
        case .appStore:
            "bag"
        case .safariCache:
            "safari"
        case .chromeCache, .edgeCache, .otherBrowsers:
            "globe"
        case .crashReports:
            "exclamationmark.triangle"
        case .xcodeDerived:
            "hammer"
        case .simulatorCache:
            "iphone.gen3"
        case .developerCaches:
            "terminal"
        case .packageManagerCaches:
            "archivebox"
        case .dockerCache:
            "server.rack"
        case .creativeCache:
            "paintpalette"
        case .mobileBackups:
            "iphone"
        case .mailDownloads:
            "envelope"
        case .trash:
            "trash"
        case .installers:
            "shippingbox"
        case .systemUpdates:
            "gear.badge"
        }
    }

    private var iconColor: Color {
        switch category.safety {
        case .safe:
            .green
        case .review:
            .orange
        case .admin:
            .blue
        }
    }
}

private struct PreviewItemRow: View {
    let item: PreviewItem
    let language: AppLanguage
    let reveal: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: item.isDirectory ? "folder" : "doc")
                .foregroundStyle(item.isDirectory ? .blue : .secondary)
                .frame(width: 22)

            VStack(alignment: language.isArabic ? .trailing : .leading, spacing: 3) {
                Text(item.url.lastPathComponent)
                    .font(.system(size: 13, weight: .semibold))
                    .lineLimit(1)
                Text(item.url.deletingLastPathComponent().path)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }

            Spacer()

            Text(ByteFormat.string(item.bytes))
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .frame(width: 72, alignment: .trailing)

            Button {
                reveal()
            } label: {
                Image(systemName: "arrow.up.forward.app")
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color(nsColor: .controlBackgroundColor))
        )
    }
}

private struct HistoryRow: View {
    let entry: CleanupHistoryEntry
    let language: AppLanguage

    var body: some View {
        VStack(alignment: language.isArabic ? .trailing : .leading, spacing: 8) {
            HStack {
                Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.system(size: 13, weight: .semibold))
                Spacer()
                Text(ByteFormat.string(entry.totalChangedBytes))
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(.green)
            }

            HStack(spacing: 10) {
                Text("\(L10n.text("freed", language: language)) \(ByteFormat.string(entry.bytesFreed))")
                Text("\(L10n.text("movedToTrash", language: language)) \(ByteFormat.string(entry.bytesMovedToTrash))")
                Text("\(entry.removedCount) \(L10n.text("items", language: language))")
                if entry.skippedCount > 0 {
                    Text("\(L10n.text("skipped", language: language)) \(entry.skippedCount)")
                        .foregroundStyle(.orange)
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            .lineLimit(1)

            HStack(spacing: 10) {
                Text("\(L10n.text("before", language: language)): \(entry.availableBefore.map(ByteFormat.string) ?? "--")")
                Text("\(L10n.text("after", language: language)): \(entry.availableAfter.map(ByteFormat.string) ?? "--")")
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color(nsColor: .controlBackgroundColor))
        )
    }
}

private struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 4)
    }
}

private struct SafetyBadge: View {
    let safety: SafetyLevel
    let language: AppLanguage

    var body: some View {
        Text(L10n.text(safety.rawValue, language: language))
            .font(.system(size: 9, weight: .bold))
            .foregroundStyle(color)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(
                Capsule(style: .continuous)
                    .fill(color.opacity(0.12))
            )
    }

    private var color: Color {
        switch safety {
        case .safe:
            .green
        case .review:
            .orange
        case .admin:
            .blue
        }
    }
}
