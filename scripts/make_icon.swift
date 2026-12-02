// Usage: swift scripts/make_icon.swift Resources/AppIcon.icns
import AppKit

func render(_ px: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let s = CGFloat(px)
    // macOS icon grid: body is ~80% of canvas
    let body = NSRect(x: s * 0.1, y: s * 0.1, width: s * 0.8, height: s * 0.8)
    let shape = NSBezierPath(roundedRect: body, xRadius: s * 0.18, yRadius: s * 0.18)
    NSGraphicsContext.current?.cgContext.setShadow(offset: CGSize(width: 0, height: -s * 0.012), blur: s * 0.03,
                                                    color: NSColor.black.withAlphaComponent(0.35).cgColor)
    NSGradient(colors: [NSColor(red: 1.0, green: 0.55, blue: 0.25, alpha: 1),
                        NSColor(red: 0.90, green: 0.22, blue: 0.30, alpha: 1)])!.draw(in: shape, angle: -90)
    NSGraphicsContext.current?.cgContext.setShadow(offset: .zero, blur: 0, color: nil)

    let c = CGPoint(x: s / 2, y: s / 2)
    let r = s * 0.27
    // clock face
    NSColor.white.setFill()
    NSBezierPath(ovalIn: NSRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)).fill()
    // elapsed wedge (25%)
    let wedge = NSBezierPath()
    wedge.move(to: c)
    wedge.appendArc(withCenter: c, radius: r * 0.86, startAngle: 90, endAngle: 0, clockwise: true)
    wedge.close()
    NSColor(red: 0.90, green: 0.22, blue: 0.30, alpha: 0.9).setFill()
    wedge.fill()
    // ticks
    NSColor(white: 0.25, alpha: 1).setStroke()
    for i in 0..<12 {
        let a = CGFloat(i) * .pi / 6
        let p = NSBezierPath()
        p.lineWidth = s * 0.008
        p.move(to: CGPoint(x: c.x + cos(a) * r * 0.9, y: c.y + sin(a) * r * 0.9))
        p.line(to: CGPoint(x: c.x + cos(a) * r * 0.97, y: c.y + sin(a) * r * 0.97))
        p.stroke()
    }
    // hand
    let hand = NSBezierPath()
    hand.lineWidth = s * 0.02
    hand.lineCapStyle = .round
    hand.move(to: c)
    hand.line(to: CGPoint(x: c.x, y: c.y + r * 0.8))
    NSColor(white: 0.15, alpha: 1).setStroke()
    hand.stroke()
    NSColor(white: 0.15, alpha: 1).setFill()
    let d = s * 0.025
    NSBezierPath(ovalIn: NSRect(x: c.x - d, y: c.y - d, width: 2 * d, height: 2 * d)).fill()
    // top button
    let btn = NSBezierPath(roundedRect: NSRect(x: c.x - s * 0.04, y: c.y + r + s * 0.01, width: s * 0.08, height: s * 0.04),
                           xRadius: s * 0.01, yRadius: s * 0.01)
    NSColor.white.setFill()
    btn.fill()

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon.icns"
let set = NSTemporaryDirectory() + "AppIcon.iconset"
try? FileManager.default.removeItem(atPath: set)
try! FileManager.default.createDirectory(atPath: set, withIntermediateDirectories: true)
for base in [16, 32, 128, 256, 512] {
    try! render(base).write(to: URL(fileURLWithPath: "\(set)/icon_\(base)x\(base).png"))
    try! render(base * 2).write(to: URL(fileURLWithPath: "\(set)/icon_\(base)x\(base)@2x.png"))
}
let p = Process()
p.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
p.arguments = ["-c", "icns", set, "-o", out]
try! p.run(); p.waitUntilExit()
print("Wrote \(out)")
