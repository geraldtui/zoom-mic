import AppKit

let size = CGSize(width: 1024, height: 1024)
let image = NSImage(size: size)

image.lockFocus()

// Draw background (Rounded Rectangle)
let rect = NSRect(origin: .zero, size: size)
let path = NSBezierPath(roundedRect: rect, xRadius: 225, yRadius: 225)
NSColor.controlAccentColor.setFill()
path.fill()

// Draw Emoji
let emoji = "🎤"
let font = NSFont.systemFont(ofSize: 700)
let attributes: [NSAttributedString.Key: Any] = [.font: font]
let stringSize = emoji.size(withAttributes: attributes)
let stringRect = NSRect(
    x: (size.width - stringSize.width) / 2,
    y: (size.height - stringSize.height) / 2 - 50, // slight vertical adjustment
    width: stringSize.width,
    height: stringSize.height
)
emoji.draw(in: stringRect, withAttributes: attributes)

image.unlockFocus()

if let tiffData = image.tiffRepresentation,
   let bitmapImage = NSBitmapImageRep(data: tiffData),
   let pngData = bitmapImage.representation(using: .png, properties: [:]) {
    let url = URL(fileURLWithPath: "icon.png")
    try? pngData.write(to: url)
    print("Successfully generated icon.png")
}
