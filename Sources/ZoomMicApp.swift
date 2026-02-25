import SwiftUI
import ServiceManagement

@main
struct ZoomMicApp: App {
    @StateObject private var monitor = ZoomStatusMonitor()
    @AppStorage("launchAtLogin") private var launchAtLogin = false

    init() {
        PermissionsHelper.checkAndPromptAccessibility()
    }

    var body: some Scene {
        MenuBarExtra(content: {
            VStack {
                Text("Status: \(statusText)")
                Divider()
                Button(monitor.status == .unmuted ? "Mute" : "Unmute") {
                    monitor.toggleMute()
                }
                .disabled(monitor.status == .off || monitor.status == .noAudio)
                
                Divider()
                Toggle("Launch at Login", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { newValue in
                        toggleLaunchAtLogin(enabled: newValue)
                    }
                
                Button("Check Permissions") {
                    PermissionsHelper.checkAndPromptAccessibility()
                }
                
                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
            }
        }, label: {
            if let icon = getIcon() {
                Image(nsImage: icon)
            } else {
                Image(systemName: "mic.slash")
            }
        })
    }
    
    private var statusText: String {
        switch monitor.status {
        case .unmuted: return "Unmuted"
        case .muted: return "Muted"
        case .off: return "Zoom not running / no meeting"
        case .noAudio: return "Audio not joined"
        }
    }
    
    private func getIcon() -> NSImage? {
        switch monitor.status {
        case .unmuted:
            return NSImage.tintedImage(systemName: "mic.fill", color: .systemGreen)
        case .muted:
            return NSImage.tintedImage(systemName: "mic.slash.fill", color: .systemRed)
        case .noAudio:
            return NSImage.tintedImage(systemName: "mic.slash", color: .systemOrange)
        case .off:
            // return a monochrome default icon
            return NSImage.tintedImage(systemName: "mic.slash", color: .systemGray)
        }
    }
    
    private func toggleLaunchAtLogin(enabled: Bool) {
        do {
            if enabled {
                if SMAppService.mainApp.status == .notRegistered {
                    try SMAppService.mainApp.register()
                }
            } else {
                if SMAppService.mainApp.status == .enabled {
                    try SMAppService.mainApp.unregister()
                }
            }
        } catch {
            print("Failed to toggle launch at login: \(error)")
        }
    }
}
