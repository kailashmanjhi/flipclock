import AppKit

func drawCard(at cardRect: NSRect, digit: String, scale: CGFloat) {
    // 1. Draw card drop shadow
    NSGraphicsContext.current?.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.65)
    shadow.shadowOffset = NSSize(width: 0, height: -6 * scale)
    shadow.shadowBlurRadius = 8 * scale
    shadow.set()
    
    let cardPath = NSBezierPath(roundedRect: cardRect, xRadius: 16 * scale, yRadius: 16 * scale)
    NSColor(white: 0.05, alpha: 1.0).setFill()
    cardPath.fill()
    NSGraphicsContext.current?.restoreGraphicsState()
    
    // 2. Draw card outer border stroke
    let cardBorderPath = NSBezierPath(roundedRect: cardRect.insetBy(dx: 0.5 * scale, dy: 0.5 * scale), xRadius: 15.5 * scale, yRadius: 15.5 * scale)
    NSColor(white: 0.18, alpha: 0.6).setStroke()
    cardBorderPath.lineWidth = 1 * scale
    cardBorderPath.stroke()
    
    // 3. Draw top card half cover and inner gradient
    NSGraphicsContext.current?.saveGraphicsState()
    let topCard = NSRect(x: cardRect.origin.x, y: cardRect.origin.y + cardRect.height/2, width: cardRect.width, height: cardRect.height/2)
    let topClip = NSBezierPath(rect: topCard)
    topClip.addClip()
    
    let topCardPath = NSBezierPath(roundedRect: cardRect, xRadius: 16 * scale, yRadius: 16 * scale)
    NSColor(white: 0.12, alpha: 1.0).setFill()
    topCardPath.fill()
    
    let topGradient = NSGradient(starting: NSColor(white: 0.18, alpha: 1.0), ending: NSColor(white: 0.10, alpha: 1.0))
    topGradient?.draw(in: topCard, angle: 90)
    NSGraphicsContext.current?.restoreGraphicsState()
    
    // 4. Draw central divider slit
    let divider = NSRect(x: cardRect.origin.x, y: cardRect.origin.y + cardRect.height/2 - 1 * scale, width: cardRect.width, height: 2 * scale)
    NSColor.black.setFill()
    NSBezierPath(rect: divider).fill()
    
    // 5. Draw digit text inside the card
    let paragraphStyle = NSMutableParagraphStyle()
    paragraphStyle.alignment = .center
    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.monospacedSystemFont(ofSize: 180 * scale, weight: .bold),
        .foregroundColor: NSColor(red: 1.0, green: 0.69, blue: 0.0, alpha: 1.0), // Amber glow
        .paragraphStyle: paragraphStyle
    ]
    let textSize = digit.size(withAttributes: attrs)
    let textRect = NSRect(
        x: cardRect.origin.x,
        y: cardRect.origin.y + (cardRect.height - textSize.height)/2 + 10 * scale,
        width: cardRect.width,
        height: textSize.height
    )
    digit.draw(in: textRect, withAttributes: attrs)
}

func drawIcon(size: CGFloat) -> NSImage {
    let imgSize = NSSize(width: size, height: size)
    let img = NSImage(size: imgSize)
    img.lockFocus()
    
    let rect = NSRect(origin: .zero, size: imgSize)
    let scale = size / 512.0
    
    // Draw background squircle (macOS rounded rect)
    let path = NSBezierPath(roundedRect: rect.insetBy(dx: 20 * scale, dy: 20 * scale), xRadius: 100 * scale, yRadius: 100 * scale)
    let startColor = NSColor(white: 0.16, alpha: 1.0)
    let endColor = NSColor(white: 0.06, alpha: 1.0)
    let gradient = NSGradient(starting: startColor, ending: endColor)
    gradient?.draw(in: path, angle: 90)
    
    // Draw outer silver/gray border highlight
    let borderPath = NSBezierPath(roundedRect: rect.insetBy(dx: 21 * scale, dy: 21 * scale), xRadius: 99 * scale, yRadius: 99 * scale)
    NSColor(white: 0.35, alpha: 0.15).setStroke()
    borderPath.lineWidth = 3 * scale
    borderPath.stroke()
    
    // Calculate bounds for two side-by-side cards inside the icon
    let cardRect = rect.insetBy(dx: 72 * scale, dy: 72 * scale)
    let cardGap = 16 * scale
    let cardWidth = (cardRect.width - cardGap) / 2
    
    let card1Rect = NSRect(x: cardRect.origin.x, y: cardRect.origin.y, width: cardWidth, height: cardRect.height)
    let card2Rect = NSRect(x: cardRect.origin.x + cardWidth + cardGap, y: cardRect.origin.y, width: cardWidth, height: cardRect.height)
    
    // Draw both cards showing "1" and "2"
    drawCard(at: card1Rect, digit: "1", scale: scale)
    drawCard(at: card2Rect, digit: "2", scale: scale)
    
    img.unlockFocus()
    return img
}

// Generate the standard sizes required for macOS .icns files
let fileManager = FileManager.default
try? fileManager.createDirectory(atPath: "AppIcon.iconset", withIntermediateDirectories: true)

let sizes: [(String, CGFloat)] = [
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

print("Generating AppIcon files...")
for (name, s) in sizes {
    let img = drawIcon(size: s)
    if let tiffData = img.tiffRepresentation,
       let bitmap = NSBitmapImageRep(data: tiffData),
       let pngData = bitmap.representation(using: .png, properties: [:]) {
        let path = "AppIcon.iconset/\(name)"
        try? pngData.write(to: URL(fileURLWithPath: path))
    }
}
print("AppIcon files generated.")
