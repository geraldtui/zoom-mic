import AppKit

extension NSImage {
    static func tintedImage(systemName: String, color: NSColor) -> NSImage? {
        let config = NSImage.SymbolConfiguration(pointSize: 15, weight: .regular)
        guard let symbolImage = NSImage(systemSymbolName: systemName, accessibilityDescription: nil)?.withSymbolConfiguration(config) else {
            return nil
        }
        
        let image = NSImage(size: symbolImage.size)
        image.lockFocus()
        color.set()
        
        let rect = NSRect(origin: .zero, size: symbolImage.size)
        symbolImage.draw(in: rect, from: .zero, operation: .sourceOver, fraction: 1.0)
        rect.fill(using: .sourceAtop)
        
        image.unlockFocus()
        
        // Ensure it's not treated as a template so colors are shown
        image.isTemplate = false
        return image
    }
}