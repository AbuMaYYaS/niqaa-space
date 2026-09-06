import AppKit
import Carbon
import SwiftUI
import UserNotifications

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private let popover = NSPopover()
    private let viewModel = CleanerViewModel()
    private let dhikrReminderController = DhikrReminderController()
    private var hotKeyRef: EventHotKeyRef?
    private var spaceTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        configureStatusItem()
        configurePopover()
        dhikrReminderController.start()
        registerGlobalHotkey()
        startSpaceMonitoring()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handlePreferencesChanged),
            name: .niqaaPreferencesChanged,
            object: nil
        )
    }

    private func configureStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem = item

        if let button = item.button {
            let symbol = NSImage(
                systemSymbolName: "leaf.circle",
                accessibilityDescription: AppInfo.displayName
            ) ?? NSImage(
                systemSymbolName: "leaf",
                accessibilityDescription: AppInfo.displayName
            )
            symbol?.isTemplate = true
            button.image = symbol
            button.toolTip = AppInfo.displayName
            button.action = #selector(togglePopover)
            button.target = self
        }
        updateStatusItemDisplay()
    }

    func updateStatusItemDisplay() {
        guard let button = statusItem?.button else { return }
        let showSpace = UserDefaults.standard.bool(forKey: AppPreferences.showMenuBarSpace)

        if showSpace, let space = CleanerEngine().availableDiskSpace() {
            button.title = " \(ByteFormat.string(space))"
            button.imagePosition = .imageLeading
        } else {
            button.title = ""
            button.imagePosition = .imageOnly
        }
    }

    private var lastLowSpaceAlertDate: Date?

    private func checkLowDiskSpace(space: Int64) {
        let isAlertEnabled = UserDefaults.standard.object(forKey: AppPreferences.lowDiskAlert) as? Bool ?? true
        guard isAlertEnabled else { return }

        let threshold: Int64 = 15 * 1024 * 1024 * 1024 // 15 GB
        guard space < threshold else { return }

        if let last = lastLowSpaceAlertDate, Date().timeIntervalSince(last) < 12 * 3600 {
            return
        }

        lastLowSpaceAlertDate = Date()
        let language = UserDefaults.standard.string(forKey: AppPreferences.language).flatMap(AppLanguage.init(rawValue:)) ?? .system
        let content = UNMutableNotificationContent()
        content.title = language.isArabic ? "نقاء - تنبيه مساحة القرص" : "Niqaa - Low Disk Space Alert"
        content.body = language.isArabic
            ? "المساحة المتوفرة أقل من 15 جيجا (\(ByteFormat.string(space))). يمكنك إجراء تنظيف سريع لتوفير المساحة."
            : "Available space is less than 15 GB (\(ByteFormat.string(space))). You can perform a quick clean to free up space."
        content.sound = UserDefaults.standard.bool(forKey: AppPreferences.dhikrSoundEnabled) ? .default : nil

        let request = UNNotificationRequest(
            identifier: "Niqaa.LowSpaceAlert.\(UUID().uuidString)",
            content: content,
            trigger: nil
        )
        UNUserNotificationCenter.current().add(request)
    }

    private func startSpaceMonitoring() {
        spaceTimer?.invalidate()
        spaceTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateStatusItemDisplay()
                if let space = CleanerEngine().availableDiskSpace() {
                    self?.checkLowDiskSpace(space: space)
                }
            }
        }
    }

    @objc private func handlePreferencesChanged() {
        updateStatusItemDisplay()
        registerGlobalHotkey()
    }

    private func configurePopover() {
        popover.behavior = .transient
        popover.contentSize = NSSize(width: 460, height: 640)
        popover.contentViewController = NSHostingController(
            rootView: CleanerPanel(viewModel: viewModel)
        )
    }

    @objc func togglePopover() {
        guard let button = statusItem?.button else { return }

        if popover.isShown {
            popover.performClose(nil)
        } else {
            viewModel.refreshDiskSpace()
            viewModel.refreshMemory()
            viewModel.updatePrayerTimes()
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
            updateStatusItemDisplay()
        }
    }

    private func registerGlobalHotkey() {
        unregisterGlobalHotkey()
        let isEnabled = UserDefaults.standard.object(forKey: AppPreferences.globalHotkeyEnabled) as? Bool ?? true
        guard isEnabled else { return }

        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { (_, _, userData) -> OSStatus in
            guard let userData else { return noErr }
            let delegate = Unmanaged<AppDelegate>.fromOpaque(userData).takeUnretainedValue()
            DispatchQueue.main.async {
                delegate.togglePopover()
            }
            return noErr
        }, 1, &eventType, Unmanaged.passUnretained(self).toOpaque(), nil)

        let hotKeyID = EventHotKeyID(signature: OSType(0x4E514141), id: 1)
        let modifiers = UInt32(cmdKey | shiftKey)
        RegisterEventHotKey(UInt32(kVK_ANSI_N), modifiers, hotKeyID, GetApplicationEventTarget(), 0, &hotKeyRef)
    }

    private func unregisterGlobalHotkey() {
        if let hotKeyRef {
            UnregisterEventHotKey(hotKeyRef)
            self.hotKeyRef = nil
        }
    }
}

enum AppInfo {
    static let displayName = "Niqaa"
    static let developerName = "ماجد السعدي"
    static let copyright = "جميع الحقوق محفوظة © 2026"
    static let bundleIdentifier = "com.iml7x.niqaaspace"
    static let xProfileURL = URL(string: "https://x.com/iMl7x")!
}
