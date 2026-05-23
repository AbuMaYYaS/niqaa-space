import AppKit
import Foundation

guard CommandLine.arguments.count == 2 else {
    fputs("Usage: make_icon.swift <iconset-path>\n", stderr)
    exit(2)
}

let outputURL = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let fileManager = FileManager.default
try? fileManager.removeItem(at: outputURL)
try fileManager.createDirectory(at: outputURL, withIntermediateDirectories: true)

let specs: [(name: String, pixels: Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

for spec in specs {
    let size = CGFloat(spec.pixels)
    let image = NSImage(size: NSSize(width: size, height: size))
    image.lockFocus()

    let bounds = NSRect(x: 0, y: 0, width: size, height: size)
    NSColor.clear.setFill()
    bounds.fill()

    let cornerRadius = size * 0.22
    let shape = NSBezierPath(roundedRect: bounds.insetBy(dx: size * 0.07, dy: size * 0.07), xRadius: cornerRadius, yRadius: cornerRadius)
    let gradient = NSGradient(colors: [
        NSColor(calibratedRed: 0.08, green: 0.47, blue: 0.43, alpha: 1),
        NSColor(calibratedRed: 0.11, green: 0.20, blue: 0.38, alpha: 1)
    ])
    gradient?.draw(in: shape, angle: 135)

    NSColor.white.withAlphaComponent(0.18).setStroke()
    shape.lineWidth = max(1, size * 0.012)
    shape.stroke()

    let paragraph = NSMutableParagraphStyle()
    paragraph.alignment = .center

    let symbol = "ن"
    let font = NSFont.systemFont(ofSize: size * 0.48, weight: .bold)
    let attributes: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: NSColor.white,
        .paragraphStyle: paragraph
    ]
    let attributed = NSAttributedString(string: symbol, attributes: attributes)
    let textHeight = attributed.size().height
    let textRect = NSRect(
        x: size * 0.12,
        y: (size - textHeight) / 2 + size * 0.02,
        width: size * 0.76,
        height: textHeight
    )
    attributed.draw(in: textRect)

    NSColor.white.withAlphaComponent(0.24).setStroke()
    let ring = NSBezierPath(ovalIn: NSRect(x: size * 0.66, y: size * 0.66, width: size * 0.13, height: size * 0.13))
    ring.lineWidth = max(1, size * 0.012)
    ring.stroke()

    image.unlockFocus()

    guard
        let tiff = image.tiffRepresentation,
        let bitmap = NSBitmapImageRep(data: tiff),
        let png = bitmap.representation(using: .png, properties: [:])
    else {
        fputs("Could not render \(spec.name)\n", stderr)
        exit(1)
    }

    try png.write(to: outputURL.appendingPathComponent(spec.name))
}
