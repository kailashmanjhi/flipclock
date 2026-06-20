import AppKit

let size = NSSize(width: 600, height: 400)
let img = NSImage(size: size)
img.lockFocus()

// Fill background
let bgPath = NSBezierPath(rect: NSRect(origin: .zero, size: size))
NSColor(white: 0.08, alpha: 1.0).setFill()
bgPath.fill()

// Draw subtle radial gradient
let gradient = NSGradient(starting: NSColor(white: 0.12, alpha: 1.0), ending: NSColor(white: 0.04, alpha: 1.0))
gradient?.draw(in: NSRect(origin: .zero, size: size), angle: 90)

// Draw outer window border highlight
let borderPath = NSBezierPath(rect: NSRect(origin: .zero, size: size))
NSColor(white: 0.18, alpha: 0.15).setStroke()
borderPath.lineWidth = 2
borderPath.stroke()

// Draw a subtle premium installation arrow in the center
let arrowColor = NSColor(red: 1.0, green: 0.69, blue: 0.0, alpha: 0.4) // amber highlight
arrowColor.setStroke()
let arrowPath = NSBezierPath()
arrowPath.move(to: NSPoint(x: 275, y: 220))
arrowPath.line(to: NSPoint(x: 325, y: 220))
arrowPath.line(to: NSPoint(x: 315, y: 230))
arrowPath.move(to: NSPoint(x: 325, y: 220))
arrowPath.line(to: NSPoint(x: 315, y: 210))
arrowPath.lineWidth = 4
arrowPath.lineCapStyle = .round
arrowPath.lineJoinStyle = .round
arrowPath.stroke()

// Draw label text helper
let paragraphStyle = NSMutableParagraphStyle()
paragraphStyle.alignment = .center
let attrs: [NSAttributedString.Key: Any] = [
    .font: NSFont.systemFont(ofSize: 13, weight: .semibold),
    .foregroundColor: NSColor(white: 0.5, alpha: 1.0),
    .paragraphStyle: paragraphStyle
]
let text = "Drag FlipClock to Applications"
text.draw(in: NSRect(x: 150, y: 175, width: 300, height: 25), withAttributes: attrs)

img.unlockFocus()

if let tiffData = img.tiffRepresentation,
   let bitmap = NSBitmapImageRep(data: tiffData),
   let pngData = bitmap.representation(using: .png, properties: [:]) {
    try? pngData.write(to: URL(fileURLWithPath: "dist/.background/background.png"))
}
