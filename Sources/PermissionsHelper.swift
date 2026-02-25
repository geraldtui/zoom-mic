import AppKit

struct PermissionsHelper {
    static func checkAndPromptAccessibility() {
        let checkOptPrompt = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as NSString
        let options = [checkOptPrompt: true] as CFDictionary
        let accessEnabled = AXIsProcessTrustedWithOptions(options)
        
        if !accessEnabled {
            print("Accessibility not granted")
        } else {
            print("Accessibility is granted")
        }
    }
}
