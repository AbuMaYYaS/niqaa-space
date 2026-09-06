import AppKit
import Darwin
import Foundation

struct MemoryUsage: Sendable {
    let totalBytes: UInt64
    let usedBytes: UInt64
    let freeBytes: UInt64
    let percentUsed: Int
}

struct DiskSpaceInfo: Sendable, Equatable {
    let totalBytes: Int64
    let availableBytes: Int64
    let usedBytes: Int64
    let percentUsed: Int

    var availableFormatted: String {
        ByteFormat.string(availableBytes)
    }

    var usedFormatted: String {
        ByteFormat.string(usedBytes)
    }

    var totalFormatted: String {
        ByteFormat.string(totalBytes)
    }
}

enum CategoryID: String, CaseIterable, Identifiable, Codable, Sendable {
    case userCaches
    case temporary
    case logs
    case appStore
    case safariCache
    case chromeCache
    case edgeCache
    case otherBrowsers
    case crashReports
    case xcodeDerived
    case simulatorCache
    case developerCaches
    case packageManagerCaches
    case dockerCache
    case creativeCache
    case mobileBackups
    case mailDownloads
    case trash
    case installers
    case systemUpdates

    var id: String { rawValue }
}

enum CleanupAction: Sendable {
    case deleteContents
    case trashContents
    case trashFilteredTopLevel
    case adminDeleteContents
}

enum CleanupPreference: String, CaseIterable, Identifiable, Codable, Sendable {
    case moveToTrash
    case permanentDelete

    var id: String { rawValue }
}

enum SafetyLevel: String, Sendable {
    case safe
    case review
    case admin
}

struct CleanerCategory: Identifiable, Sendable {
    let id: CategoryID
    let titleKey: String
    let subtitleKey: String
    let roots: [URL]
    let defaultSelected: Bool
    let action: CleanupAction
    let safety: SafetyLevel
    let blockedProcessNames: [String]

    init(
        id: CategoryID,
        titleKey: String,
        subtitleKey: String,
        roots: [URL],
        defaultSelected: Bool,
        action: CleanupAction,
        safety: SafetyLevel,
        blockedProcessNames: [String] = []
    ) {
        self.id = id
        self.titleKey = titleKey
        self.subtitleKey = subtitleKey
        self.roots = roots
        self.defaultSelected = defaultSelected
        self.action = action
        self.safety = safety
        self.blockedProcessNames = blockedProcessNames
    }

    static let all: [CleanerCategory] = {
        let fileManager = FileManager.default
        let home = fileManager.homeDirectoryForCurrentUser
        let library = home.appendingPathComponent("Library", isDirectory: true)
        let downloads = fileManager.urls(for: .downloadsDirectory, in: .userDomainMask).first
            ?? home.appendingPathComponent("Downloads", isDirectory: true)
        let trash = home.appendingPathComponent(".Trash", isDirectory: true)

        func browserProfileCacheRoots(base: URL) -> [URL] {
            let cacheNames = [
                "Cache",
                "Code Cache",
                "GPUCache",
                "Media Cache",
                "Service Worker/CacheStorage"
            ]

            guard let profiles = try? fileManager.contentsOfDirectory(
                at: base,
                includingPropertiesForKeys: [.isDirectoryKey],
                options: [.skipsHiddenFiles]
            ) else {
                return []
            }

            return profiles.flatMap { profile -> [URL] in
                guard (try? profile.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true else {
                    return []
                }
                return cacheNames.map { profile.appendingPathComponent($0, isDirectory: true) }
            }
        }

        let chromeSupport = library.appendingPathComponent("Application Support/Google/Chrome", isDirectory: true)
        let edgeSupport = library.appendingPathComponent("Application Support/Microsoft Edge", isDirectory: true)
        let braveSupport = library.appendingPathComponent("Application Support/BraveSoftware/Brave-Browser", isDirectory: true)
        let arcSupport = library.appendingPathComponent("Application Support/Arc/User Data", isDirectory: true)
        let firefoxProfiles = library.appendingPathComponent("Application Support/Firefox/Profiles", isDirectory: true)

        return [
            CleanerCategory(
                id: .userCaches,
                titleKey: "category.userCaches.title",
                subtitleKey: "category.userCaches.subtitle",
                roots: [library.appendingPathComponent("Caches", isDirectory: true)],
                defaultSelected: true,
                action: .deleteContents,
                safety: .safe
            ),
            CleanerCategory(
                id: .temporary,
                titleKey: "category.temporary.title",
                subtitleKey: "category.temporary.subtitle",
                roots: [URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)],
                defaultSelected: true,
                action: .deleteContents,
                safety: .safe
            ),
            CleanerCategory(
                id: .logs,
                titleKey: "category.logs.title",
                subtitleKey: "category.logs.subtitle",
                roots: [library.appendingPathComponent("Logs", isDirectory: true)],
                defaultSelected: true,
                action: .deleteContents,
                safety: .safe
            ),
            CleanerCategory(
                id: .appStore,
                titleKey: "category.appStore.title",
                subtitleKey: "category.appStore.subtitle",
                roots: [
                    library.appendingPathComponent("Caches/com.apple.appstore", isDirectory: true),
                    library.appendingPathComponent("Caches/com.apple.appstoreagent", isDirectory: true),
                    library.appendingPathComponent("Caches/storeaccount", isDirectory: true),
                    library.appendingPathComponent("Caches/storedownloadd", isDirectory: true)
                ],
                defaultSelected: true,
                action: .deleteContents,
                safety: .safe
            ),
            CleanerCategory(
                id: .safariCache,
                titleKey: "category.safariCache.title",
                subtitleKey: "category.safariCache.subtitle",
                roots: [
                    library.appendingPathComponent("Caches/com.apple.Safari", isDirectory: true),
                    library.appendingPathComponent("Containers/com.apple.Safari/Data/Library/Caches", isDirectory: true)
                ],
                defaultSelected: false,
                action: .deleteContents,
                safety: .review,
                blockedProcessNames: ["Safari"]
            ),
            CleanerCategory(
                id: .chromeCache,
                titleKey: "category.chromeCache.title",
                subtitleKey: "category.chromeCache.subtitle",
                roots: [library.appendingPathComponent("Caches/Google/Chrome", isDirectory: true)]
                    + browserProfileCacheRoots(base: chromeSupport),
                defaultSelected: false,
                action: .deleteContents,
                safety: .review,
                blockedProcessNames: ["Google Chrome"]
            ),
            CleanerCategory(
                id: .edgeCache,
                titleKey: "category.edgeCache.title",
                subtitleKey: "category.edgeCache.subtitle",
                roots: [library.appendingPathComponent("Caches/Microsoft Edge", isDirectory: true)]
                    + browserProfileCacheRoots(base: edgeSupport),
                defaultSelected: false,
                action: .deleteContents,
                safety: .review,
                blockedProcessNames: ["Microsoft Edge"]
            ),
            CleanerCategory(
                id: .otherBrowsers,
                titleKey: "category.otherBrowsers.title",
                subtitleKey: "category.otherBrowsers.subtitle",
                roots: [
                    library.appendingPathComponent("Caches/BraveSoftware/Brave-Browser", isDirectory: true),
                    library.appendingPathComponent("Caches/company.thebrowser.Browser", isDirectory: true),
                    library.appendingPathComponent("Caches/Firefox", isDirectory: true)
                ]
                    + browserProfileCacheRoots(base: braveSupport)
                    + browserProfileCacheRoots(base: arcSupport)
                    + browserProfileCacheRoots(base: firefoxProfiles),
                defaultSelected: false,
                action: .deleteContents,
                safety: .review,
                blockedProcessNames: ["Brave Browser", "Arc", "Firefox"]
            ),
            CleanerCategory(
                id: .crashReports,
                titleKey: "category.crashReports.title",
                subtitleKey: "category.crashReports.subtitle",
                roots: [
                    library.appendingPathComponent("Logs/DiagnosticReports", isDirectory: true),
                    library.appendingPathComponent("Logs/CrashReporter", isDirectory: true)
                ],
                defaultSelected: true,
                action: .deleteContents,
                safety: .safe
            ),
            CleanerCategory(
                id: .xcodeDerived,
                titleKey: "category.xcodeDerived.title",
                subtitleKey: "category.xcodeDerived.subtitle",
                roots: [
                    library.appendingPathComponent("Developer/Xcode/DerivedData", isDirectory: true),
                    library.appendingPathComponent("Developer/Xcode/ModuleCache.noindex", isDirectory: true)
                ],
                defaultSelected: false,
                action: .trashContents,
                safety: .review,
                blockedProcessNames: ["Xcode"]
            ),
            CleanerCategory(
                id: .simulatorCache,
                titleKey: "category.simulatorCache.title",
                subtitleKey: "category.simulatorCache.subtitle",
                roots: [
                    library.appendingPathComponent("Developer/CoreSimulator/Caches", isDirectory: true)
                ],
                defaultSelected: false,
                action: .trashContents,
                safety: .review,
                blockedProcessNames: ["Simulator", "Xcode"]
            ),
            CleanerCategory(
                id: .developerCaches,
                titleKey: "category.developerCaches.title",
                subtitleKey: "category.developerCaches.subtitle",
                roots: [
                    home.appendingPathComponent(".npm", isDirectory: true),
                    home.appendingPathComponent(".pnpm-store", isDirectory: true),
                    home.appendingPathComponent(".gradle/caches", isDirectory: true),
                    home.appendingPathComponent(".cargo/registry/cache", isDirectory: true),
                    home.appendingPathComponent(".cargo/git/checkouts", isDirectory: true),
                    home.appendingPathComponent(".composer/cache", isDirectory: true),
                    home.appendingPathComponent(".cache/pip", isDirectory: true),
                    home.appendingPathComponent(".cache/Homebrew", isDirectory: true),
                    home.appendingPathComponent(".swiftpm/cache", isDirectory: true),
                    library.appendingPathComponent("pnpm/store", isDirectory: true),
                    library.appendingPathComponent("Caches/Yarn", isDirectory: true),
                    home.appendingPathComponent(".cache/yarn", isDirectory: true),
                    library.appendingPathComponent("Caches/org.swift.swiftpm", isDirectory: true),
                    library.appendingPathComponent("Caches/CocoaPods", isDirectory: true)
                ],
                defaultSelected: false,
                action: .trashContents,
                safety: .review
            ),
            CleanerCategory(
                id: .packageManagerCaches,
                titleKey: "category.packageManagerCaches.title",
                subtitleKey: "category.packageManagerCaches.subtitle",
                roots: [
                    library.appendingPathComponent("Caches/Homebrew", isDirectory: true),
                    URL(fileURLWithPath: "/opt/homebrew/var/homebrew/cache", isDirectory: true),
                    URL(fileURLWithPath: "/usr/local/var/homebrew/cache", isDirectory: true)
                ],
                defaultSelected: false,
                action: .trashContents,
                safety: .review
            ),
            CleanerCategory(
                id: .dockerCache,
                titleKey: "category.dockerCache.title",
                subtitleKey: "category.dockerCache.subtitle",
                roots: [
                    home.appendingPathComponent(".docker/buildx/activity", isDirectory: true),
                    home.appendingPathComponent(".docker/cache", isDirectory: true),
                    library.appendingPathComponent("Containers/com.docker.docker/Data/log", isDirectory: true),
                    home.appendingPathComponent(".orbstack/cache", isDirectory: true)
                ],
                defaultSelected: false,
                action: .trashContents,
                safety: .review,
                blockedProcessNames: ["Docker", "OrbStack"]
            ),
            CleanerCategory(
                id: .creativeCache,
                titleKey: "category.creativeCache.title",
                subtitleKey: "category.creativeCache.subtitle",
                roots: [
                    library.appendingPathComponent("Caches/Adobe", isDirectory: true),
                    library.appendingPathComponent("Application Support/Adobe/Common/Media Cache Files", isDirectory: true),
                    library.appendingPathComponent("Caches/com.figma.Desktop", isDirectory: true)
                ],
                defaultSelected: false,
                action: .trashContents,
                safety: .review,
                blockedProcessNames: ["Adobe Photoshop", "Adobe Illustrator", "Adobe Premiere Pro", "Figma"]
            ),
            CleanerCategory(
                id: .mobileBackups,
                titleKey: "category.mobileBackups.title",
                subtitleKey: "category.mobileBackups.subtitle",
                roots: [
                    library.appendingPathComponent("Application Support/MobileSync/Backup", isDirectory: true),
                    library.appendingPathComponent("iTunes/iPhone Software Updates", isDirectory: true),
                    library.appendingPathComponent("Apple Computer/iTunes/iPhone Software Updates", isDirectory: true)
                ],
                defaultSelected: false,
                action: .trashContents,
                safety: .review
            ),
            CleanerCategory(
                id: .mailDownloads,
                titleKey: "category.mailDownloads.title",
                subtitleKey: "category.mailDownloads.subtitle",
                roots: [
                    library.appendingPathComponent("Containers/com.apple.mail/Data/Library/Mail Downloads", isDirectory: true),
                    library.appendingPathComponent("Mail Downloads", isDirectory: true)
                ],
                defaultSelected: false,
                action: .trashContents,
                safety: .review,
                blockedProcessNames: ["Mail"]
            ),
            CleanerCategory(
                id: .trash,
                titleKey: "category.trash.title",
                subtitleKey: "category.trash.subtitle",
                roots: [trash],
                defaultSelected: false,
                action: .deleteContents,
                safety: .review
            ),
            CleanerCategory(
                id: .installers,
                titleKey: "category.installers.title",
                subtitleKey: "category.installers.subtitle",
                roots: [downloads],
                defaultSelected: false,
                action: .trashFilteredTopLevel,
                safety: .review
            ),
            CleanerCategory(
                id: .systemUpdates,
                titleKey: "category.systemUpdates.title",
                subtitleKey: "category.systemUpdates.subtitle",
                roots: [URL(fileURLWithPath: "/Library/Updates", isDirectory: true)],
                defaultSelected: false,
                action: .adminDeleteContents,
                safety: .admin
            )
        ]
    }()
}

struct CategoryScanResult: Identifiable, Sendable {
    let category: CleanerCategory
    let bytes: Int64
    let itemCount: Int
    let rootCount: Int
    let isReadable: Bool
    let blockedAppNames: [String]

    var id: String { category.id.rawValue }
    var isBlocked: Bool { !blockedAppNames.isEmpty }
    var canClean: Bool { bytes > 0 && !isBlocked }
}

struct PreviewItem: Identifiable, Sendable {
    let url: URL
    let bytes: Int64
    let isDirectory: Bool

    var id: String { url.path }
}

struct LargeFileItem: Identifiable, Sendable {
    let url: URL
    let name: String
    let bytes: Int64
    let path: String
    let modifiedDate: Date?

    var id: String { url.path }
}

struct CleanSummary: Sendable {
    var bytesFreed: Int64 = 0
    var bytesMovedToTrash: Int64 = 0
    var removedCount: Int = 0
    var skippedCount: Int = 0
    var errors: [String] = []
    var skippedBlockedCategoryIDs: [CategoryID] = []
}

final class CleanerEngine: @unchecked Sendable {
    private let fileManager = FileManager.default
    private let byteKeys: Set<URLResourceKey> = [
        .isRegularFileKey,
        .isDirectoryKey,
        .isSymbolicLinkKey,
        .fileSizeKey,
        .fileAllocatedSizeKey,
        .totalFileAllocatedSizeKey
    ]

    private final class LockedResults: @unchecked Sendable {
        private var items: [CategoryScanResult?]
        private let lock = NSLock()

        init(count: Int) {
            self.items = [CategoryScanResult?](repeating: nil, count: count)
        }

        func set(_ item: CategoryScanResult, at index: Int) {
            lock.lock()
            items[index] = item
            lock.unlock()
        }

        func collected() -> [CategoryScanResult] {
            lock.lock()
            defer { lock.unlock() }
            return items.compactMap { $0 }
        }
    }

    func scanAll(excludedPaths: Set<String> = []) -> [CategoryScanResult] {
        let categories = CleanerCategory.all
        let container = LockedResults(count: categories.count)

        DispatchQueue.concurrentPerform(iterations: categories.count) { index in
            let category = categories[index]
            let res = self.scan(category: category, excludedPaths: excludedPaths)
            container.set(res, at: index)
        }

        return container.collected()
    }

    func previewItems(
        for category: CleanerCategory,
        excludedPaths: Set<String> = [],
        limit: Int = 30
    ) -> [PreviewItem] {
        cleanableItems(for: category, excludedPaths: excludedPaths)
            .map { url in
                PreviewItem(
                    url: url,
                    bytes: allocatedSize(of: url),
                    isDirectory: ((try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true)
                )
            }
            .filter { $0.bytes > 0 }
            .sorted { $0.bytes > $1.bytes }
            .prefix(limit)
            .map { $0 }
    }

    private final class LockedList<T>: @unchecked Sendable {
        private var elements: [T] = []
        private let lock = NSLock()

        func append(contentsOf items: [T]) {
            lock.lock()
            elements.append(contentsOf: items)
            lock.unlock()
        }

        func values() -> [T] {
            lock.lock()
            defer { lock.unlock() }
            return elements
        }
    }

    func scanLargeFiles(minSizeBytes: Int64 = 100 * 1024 * 1024, limit: Int = 40) -> [LargeFileItem] {
        let home = FileManager.default.homeDirectoryForCurrentUser
        let searchDirectories = [
            home.appendingPathComponent("Downloads", isDirectory: true),
            home.appendingPathComponent("Desktop", isDirectory: true),
            home.appendingPathComponent("Documents", isDirectory: true),
            home.appendingPathComponent("Movies", isDirectory: true)
        ]

        let container = LockedList<LargeFileItem>()

        DispatchQueue.concurrentPerform(iterations: searchDirectories.count) { index in
            let dir = searchDirectories[index]
            let fm = FileManager.default
            guard fm.fileExists(atPath: dir.path) else { return }

            guard let enumerator = fm.enumerator(
                at: dir,
                includingPropertiesForKeys: [.fileSizeKey, .fileAllocatedSizeKey, .totalFileAllocatedSizeKey, .contentModificationDateKey, .isRegularFileKey],
                options: [.skipsHiddenFiles, .skipsPackageDescendants]
            ) else { return }

            var localItems: [LargeFileItem] = []

            for case let fileURL as URL in enumerator {
                guard let values = try? fileURL.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey, .fileAllocatedSizeKey, .totalFileAllocatedSizeKey, .contentModificationDateKey]) else {
                    continue
                }

                guard values.isRegularFile == true else { continue }
                let size = Int64(values.totalFileAllocatedSize ?? values.fileAllocatedSize ?? values.fileSize ?? 0)
                if size >= minSizeBytes {
                    localItems.append(
                        LargeFileItem(
                            url: fileURL,
                            name: fileURL.lastPathComponent,
                            bytes: size,
                            path: fileURL.path,
                            modifiedDate: values.contentModificationDate
                        )
                    )
                }
            }

            container.append(contentsOf: localItems)
        }

        return container.values().sorted { $0.bytes > $1.bytes }.prefix(limit).map { $0 }
    }

    func clean(
        categories: [CleanerCategory],
        excludedPaths: Set<String> = [],
        cleanupPreference: CleanupPreference = .moveToTrash
    ) -> CleanSummary {
        var summary = CleanSummary()

        for category in categories {
            let blocked = runningAppNames(for: category)
            if !blocked.isEmpty {
                summary.skippedBlockedCategoryIDs.append(category.id)
                summary.skippedCount += 1
                summary.errors.append("\(blocked.joined(separator: ", ")) is running.")
                continue
            }

            switch category.action {
            case .deleteContents, .trashContents:
                if cleanupPreference == .permanentDelete {
                    cleanDeletableContents(for: category, excludedPaths: excludedPaths, summary: &summary)
                } else if category.id == .trash {
                    skipContents(
                        for: category,
                        excludedPaths: excludedPaths,
                        reason: "Trash cleanup requires permanent delete mode.",
                        summary: &summary
                    )
                } else {
                    trashContents(for: category, excludedPaths: excludedPaths, summary: &summary)
                }
            case .trashFilteredTopLevel:
                trashFilteredItems(for: category, excludedPaths: excludedPaths, summary: &summary)
            case .adminDeleteContents:
                if cleanupPreference == .permanentDelete {
                    cleanAdminContents(for: category, excludedPaths: excludedPaths, summary: &summary)
                } else {
                    skipContents(
                        for: category,
                        excludedPaths: excludedPaths,
                        reason: "Administrator cleanup requires permanent delete mode.",
                        summary: &summary
                    )
                }
            }
        }

        return summary
    }

    func diskSpaceInfo() -> DiskSpaceInfo? {
        let home = fileManager.homeDirectoryForCurrentUser
        guard let values = try? home.resourceValues(forKeys: [
            .volumeTotalCapacityKey,
            .volumeAvailableCapacityForImportantUsageKey,
            .volumeAvailableCapacityKey
        ]) else {
            return nil
        }

        guard let total = values.volumeTotalCapacity.map(Int64.init), total > 0 else {
            return nil
        }

        let available = values.volumeAvailableCapacityForImportantUsage ?? values.volumeAvailableCapacity.map { Int64($0) } ?? 0
        let used = max(0, total - available)
        let percent = Int(min(max((Double(used) / Double(total)) * 100.0, 0), 100))

        return DiskSpaceInfo(
            totalBytes: total,
            availableBytes: available,
            usedBytes: used,
            percentUsed: percent
        )
    }

    func availableDiskSpace() -> Int64? {
        diskSpaceInfo()?.availableBytes
    }

    private func scan(category: CleanerCategory, excludedPaths: Set<String>) -> CategoryScanResult {
        var bytes: Int64 = 0
        var itemCount = 0
        var rootCount = 0
        var readable = true

        for root in category.roots where fileManager.fileExists(atPath: root.path) {
            rootCount += 1

            switch category.action {
            case .trashFilteredTopLevel:
                let items = filteredTopLevelItems(in: root, for: category, excludedPaths: excludedPaths)
                itemCount += items.count
                bytes += items.reduce(Int64(0)) { $0 + allocatedSize(of: $1) }
            case .deleteContents, .trashContents, .adminDeleteContents:
                guard let enumerator = fileManager.enumerator(
                    at: root,
                    includingPropertiesForKeys: Array(byteKeys),
                    options: [.skipsPackageDescendants],
                    errorHandler: { _, _ in
                        readable = false
                        return true
                    }
                ) else {
                    readable = false
                    continue
                }

                for case let url as URL in enumerator {
                    if shouldSkip(url, under: root, for: category, excludedPaths: excludedPaths) {
                        enumerator.skipDescendants()
                        continue
                    }

                    guard let values = try? url.resourceValues(forKeys: byteKeys) else {
                        readable = false
                        continue
                    }

                    if values.isSymbolicLink == true {
                        enumerator.skipDescendants()
                        continue
                    }

                    if values.isRegularFile == true {
                        bytes += Int64(values.totalFileAllocatedSize ?? values.fileAllocatedSize ?? values.fileSize ?? 0)
                        itemCount += 1
                    }
                }
            }
        }

        return CategoryScanResult(
            category: category,
            bytes: bytes,
            itemCount: itemCount,
            rootCount: rootCount,
            isReadable: readable,
            blockedAppNames: runningAppNames(for: category)
        )
    }

    private func cleanDeletableContents(
        for category: CleanerCategory,
        excludedPaths: Set<String>,
        summary: inout CleanSummary
    ) {
        for child in cleanableItems(for: category, excludedPaths: excludedPaths) {
            let size = allocatedSize(of: child)

            do {
                try fileManager.removeItem(at: child)
                summary.bytesFreed += size
                summary.removedCount += 1
            } catch {
                summary.skippedCount += 1
                summary.errors.append(error.localizedDescription)
            }
        }
    }

    private func trashContents(
        for category: CleanerCategory,
        excludedPaths: Set<String>,
        summary: inout CleanSummary
    ) {
        for child in cleanableItems(for: category, excludedPaths: excludedPaths) {
            let size = allocatedSize(of: child)

            do {
                _ = try fileManager.trashItem(at: child, resultingItemURL: nil)
                summary.bytesMovedToTrash += size
                summary.removedCount += 1
            } catch {
                summary.skippedCount += 1
                summary.errors.append(error.localizedDescription)
            }
        }
    }

    private func trashFilteredItems(
        for category: CleanerCategory,
        excludedPaths: Set<String>,
        summary: inout CleanSummary
    ) {
        for root in category.roots where fileManager.fileExists(atPath: root.path) {
            let items = filteredTopLevelItems(in: root, for: category, excludedPaths: excludedPaths)

            for item in items {
                let size = allocatedSize(of: item)

                do {
                    _ = try fileManager.trashItem(at: item, resultingItemURL: nil)
                    summary.bytesMovedToTrash += size
                    summary.removedCount += 1
                } catch {
                    summary.skippedCount += 1
                    summary.errors.append(error.localizedDescription)
                }
            }
        }
    }

    private func cleanAdminContents(
        for category: CleanerCategory,
        excludedPaths: Set<String>,
        summary: inout CleanSummary
    ) {
        let children = cleanableItems(for: category, excludedPaths: excludedPaths)
        guard !children.isEmpty else { return }

        let size = children.reduce(Int64(0)) { $0 + allocatedSize(of: $1) }
        let command = "/bin/rm -rf -- " + children.map { shellQuote($0.path) }.joined(separator: " ")
        let script = "do shell script \"\(appleScriptEscape(command))\" with administrator privileges"

        if runAppleScript(script) {
            summary.bytesFreed += size
            summary.removedCount += children.count
        } else {
            summary.skippedCount += children.count
            summary.errors.append("Administrator cleanup was cancelled or denied.")
        }
    }

    private func skipContents(
        for category: CleanerCategory,
        excludedPaths: Set<String>,
        reason: String,
        summary: inout CleanSummary
    ) {
        let skipped = cleanableItems(for: category, excludedPaths: excludedPaths).count
        guard skipped > 0 else { return }

        summary.skippedCount += skipped
        summary.errors.append(reason)
    }

    private func cleanableItems(for category: CleanerCategory, excludedPaths: Set<String>) -> [URL] {
        category.roots.flatMap { root -> [URL] in
            guard fileManager.fileExists(atPath: root.path), !isExcluded(root, excludedPaths: excludedPaths) else {
                return []
            }

            switch category.action {
            case .trashFilteredTopLevel:
                return filteredTopLevelItems(in: root, for: category, excludedPaths: excludedPaths)
            case .deleteContents, .trashContents, .adminDeleteContents:
                return topLevelCleanableItems(in: root, for: category, excludedPaths: excludedPaths)
            }
        }
    }

    private func topLevelCleanableItems(in root: URL, for category: CleanerCategory, excludedPaths: Set<String>) -> [URL] {
        let children = (try? fileManager.contentsOfDirectory(
            at: root,
            includingPropertiesForKeys: Array(byteKeys),
            options: []
        )) ?? []

        return children.filter { !shouldSkip($0, under: root, for: category, excludedPaths: excludedPaths) }
    }

    private func filteredTopLevelItems(
        in root: URL,
        for category: CleanerCategory,
        excludedPaths: Set<String>
    ) -> [URL] {
        guard category.id == .installers else { return [] }

        let extensions: Set<String> = ["dmg", "pkg", "mpkg", "ipsw"]
        let children = (try? fileManager.contentsOfDirectory(
            at: root,
            includingPropertiesForKeys: Array(byteKeys),
            options: []
        )) ?? []

        return children.filter {
            extensions.contains($0.pathExtension.lowercased())
                && !isExcluded($0, excludedPaths: excludedPaths)
        }
    }

    private func shouldSkip(
        _ url: URL,
        under root: URL,
        for category: CleanerCategory,
        excludedPaths: Set<String>
    ) -> Bool {
        if isExcluded(url, excludedPaths: excludedPaths) {
            return true
        }

        let relative = relativePath(of: url, under: root)
        guard let firstComponent = relative.split(separator: "/").first.map(String.init) else {
            return false
        }

        switch category.id {
        case .userCaches:
            let excluded: Set<String> = [
                "com.apple.appstore",
                "com.apple.appstoreagent",
                "com.apple.Safari",
                "Google",
                "Microsoft Edge",
                "storeaccount",
                "storedownloadd"
            ]
            return excluded.contains(firstComponent)
        case .logs:
            let excluded: Set<String> = ["DiagnosticReports", "CrashReporter"]
            return excluded.contains(firstComponent)
        default:
            return false
        }
    }

    private func runningAppNames(for category: CleanerCategory) -> [String] {
        guard !category.blockedProcessNames.isEmpty else { return [] }
        let running = NSWorkspace.shared.runningApplications
        let runningNames = Set(running.compactMap { $0.localizedName?.lowercased() })
        let runningExecutables = Set(running.compactMap { $0.executableURL?.deletingPathExtension().lastPathComponent.lowercased() })

        return category.blockedProcessNames.filter { target in
            let lower = target.lowercased()
            if runningNames.contains(lower) || runningExecutables.contains(lower) {
                return true
            }
            return runningNames.contains { $0.contains(lower) } || runningExecutables.contains { $0.contains(lower) }
        }
    }

    private func isExcluded(_ url: URL, excludedPaths: Set<String>) -> Bool {
        guard !excludedPaths.isEmpty else { return false }

        let path = url.standardizedFileURL.path
        return excludedPaths.contains { excluded in
            let normalized = URL(fileURLWithPath: excluded).standardizedFileURL.path
            return path == normalized || path.hasPrefix(normalized + "/")
        }
    }

    private func relativePath(of url: URL, under root: URL) -> String {
        let rootPath = root.standardizedFileURL.path
        let urlPath = url.standardizedFileURL.path
        guard urlPath.hasPrefix(rootPath) else { return url.lastPathComponent }
        return String(urlPath.dropFirst(rootPath.count)).trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    }

    private func allocatedSize(of url: URL) -> Int64 {
        guard let values = try? url.resourceValues(forKeys: byteKeys) else { return 0 }

        if values.isSymbolicLink == true {
            return 0
        }

        if values.isRegularFile == true {
            return Int64(values.totalFileAllocatedSize ?? values.fileAllocatedSize ?? values.fileSize ?? 0)
        }

        guard values.isDirectory == true else {
            return Int64(values.fileSize ?? 0)
        }

        guard let enumerator = fileManager.enumerator(
            at: url,
            includingPropertiesForKeys: Array(byteKeys),
            options: [.skipsPackageDescendants],
            errorHandler: { _, _ in true }
        ) else {
            return 0
        }

        var total: Int64 = 0
        for case let child as URL in enumerator {
            guard let childValues = try? child.resourceValues(forKeys: byteKeys) else { continue }

            if childValues.isSymbolicLink == true {
                enumerator.skipDescendants()
                continue
            }

            if childValues.isRegularFile == true {
                total += Int64(childValues.totalFileAllocatedSize ?? childValues.fileAllocatedSize ?? childValues.fileSize ?? 0)
            }
        }
        return total
    }

    private func runAppleScript(_ script: String) -> Bool {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        process.arguments = ["-e", script]
        process.standardOutput = Pipe()
        process.standardError = Pipe()

        do {
            try process.run()
            process.waitUntilExit()
            return process.terminationStatus == 0
        } catch {
            return false
        }
    }

    private func shellQuote(_ value: String) -> String {
        "'" + value.replacingOccurrences(of: "'", with: "'\\''") + "'"
    }

    private func appleScriptEscape(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
    }

    func memoryUsage() -> MemoryUsage {
        var stats = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64_data_t>.size / MemoryLayout<integer_t>.size)
        let hostPort = mach_host_self()
        let kerr = withUnsafeMutablePointer(to: &stats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(hostPort, HOST_VM_INFO64, $0, &count)
            }
        }
        let total = ProcessInfo.processInfo.physicalMemory
        guard kerr == KERN_SUCCESS else {
            return MemoryUsage(totalBytes: total, usedBytes: total / 2, freeBytes: total / 2, percentUsed: 50)
        }
        let pageSize = UInt64(getpagesize())
        let active = UInt64(stats.active_count) * pageSize
        let wired = UInt64(stats.wire_count) * pageSize
        let compressed = UInt64(stats.compressor_page_count) * pageSize
        let used = active + wired + compressed
        let free = total > used ? total - used : 0
        let percent = Int((Double(used) / Double(total)) * 100)
        return MemoryUsage(totalBytes: total, usedBytes: used, freeBytes: free, percentUsed: min(max(percent, 0), 100))
    }
}

enum ByteFormat: Sendable {
    nonisolated(unsafe) private static let formatter: ByteCountFormatter = {
        let f = ByteCountFormatter()
        f.allowedUnits = [.useKB, .useMB, .useGB, .useTB]
        f.countStyle = .file
        f.includesUnit = true
        f.isAdaptive = true
        return f
    }()

    static func string(_ bytes: Int64) -> String {
        formatter.string(fromByteCount: bytes)
    }
}
