import AppKit

@main
struct NiqaaSpaceMain {
    @MainActor private static var appDelegate: AppDelegate?

    @MainActor
    static func main() {
        if CommandLine.arguments.contains("--scan-summary") {
            printScanSummary()
            return
        }

        let app = NSApplication.shared
        let delegate = AppDelegate()
        appDelegate = delegate

        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
    }

    private static func printScanSummary() {
        let engine = CleanerEngine()
        let results = engine.scanAll()

        print("Niqaa Space scan summary")
        print("Available: \(engine.availableDiskSpace().map(ByteFormat.string) ?? "unknown")")
        for result in results {
            print("\(result.category.id.rawValue): \(ByteFormat.string(result.bytes)) / \(result.itemCount) items")
        }
    }
}
