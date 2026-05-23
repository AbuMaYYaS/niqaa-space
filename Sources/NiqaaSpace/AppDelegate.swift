import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private let popover = NSPopover()
    private let viewModel = CleanerViewModel()
    private let dhikrReminderController = DhikrReminderController()

    func applicationDidFinishLaunching(_ notification: Notification) {
        configureStatusItem()
        configurePopover()
        dhikrReminderController.start()
    }

    private func configureStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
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
    }

    private func configurePopover() {
        popover.behavior = .transient
        popover.contentSize = NSSize(width: 460, height: 640)
        popover.contentViewController = NSHostingController(
            rootView: CleanerPanel(viewModel: viewModel)
        )
    }

    @objc private func togglePopover() {
        guard let button = statusItem?.button else { return }

        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }
}

enum AppInfo {
    static let displayName = "Niqaa Space"
    static let developerName = "ماجد السعدي"
    static let copyright = "جميع الحقوق محفوظة © 2026"
    static let bundleIdentifier = "com.iml7x.niqaaspace"
    static let xProfileURL = URL(string: "https://x.com/iMl7x")!
}
