import Foundation
import Combine

enum ZoomMuteStatus {
    case unmuted
    case muted
    case off
    case noAudio
}

class ZoomStatusMonitor: ObservableObject {
    @Published var status: ZoomMuteStatus = .off
    private var timer: Timer?
    private var isChecking = false

    init() {
        startPolling()
    }

    func startPolling() {
        // Reduced polling interval to 0.25 seconds for near-instant updates
        timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            self?.checkStatus()
        }
        checkStatus()
    }

    func stopPolling() {
        timer?.invalidate()
        timer = nil
    }

    func checkStatus() {
        guard !isChecking else { return }
        isChecking = true
        
        // Execute AppleScript on a background thread so we don't block the UI
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            let scriptSource = """
            tell application "System Events"
                if (get name of every application process) contains "zoom.us" then
                    tell application process "zoom.us"
                        if menu bar item "Meeting" of menu bar 1 exists then
                            if menu item "Join Audio" of menu 1 of menu bar item "Meeting" of menu bar 1 exists then
                                return "noAudio"
                            else if (menu item "Mute audio" of menu 1 of menu bar item "Meeting" of menu bar 1 exists) or (menu item "Mute telephone" of menu 1 of menu bar item "Meeting" of menu bar 1 exists) then
                                return "unmuted"
                            else if (menu item "Unmute audio" of menu 1 of menu bar item "Meeting" of menu bar 1 exists) or (menu item "Unmute telephone" of menu 1 of menu bar item "Meeting" of menu bar 1 exists) then
                                return "muted"
                            else
                                return "off"
                            end if
                        else
                            return "off"
                        end if
                    end tell
                else
                    return "off"
                end if
            end tell
            """

            var error: NSDictionary?
            if let scriptObject = NSAppleScript(source: scriptSource) {
                let output = scriptObject.executeAndReturnError(&error)
                if error == nil {
                    let result = output.stringValue
                    DispatchQueue.main.async {
                        switch result {
                        case "unmuted":
                            self.status = .unmuted
                        case "muted":
                            self.status = .muted
                        case "noAudio":
                            self.status = .noAudio
                        default:
                            self.status = .off
                        }
                        self.isChecking = false
                    }
                } else {
                    DispatchQueue.main.async {
                        self.status = .off
                        self.isChecking = false
                    }
                }
            } else {
                DispatchQueue.main.async {
                    self.isChecking = false
                }
            }
        }
    }

    func toggleMute() {
        // We do this on a background thread too to avoid UI stutters on toggle
        DispatchQueue.global(qos: .userInitiated).async {
            let robustToggleSource = """
            tell application "System Events"
                if (get name of every application process) contains "zoom.us" then
                    tell application process "zoom.us"
                        if menu bar item "Meeting" of menu bar 1 exists then
                            if (menu item "Mute audio" of menu 1 of menu bar item "Meeting" of menu bar 1 exists) then
                                click menu item "Mute audio" of menu 1 of menu bar item "Meeting" of menu bar 1
                            else if (menu item "Unmute audio" of menu 1 of menu bar item "Meeting" of menu bar 1 exists) then
                                click menu item "Unmute audio" of menu 1 of menu bar item "Meeting" of menu bar 1
                            end if
                        end if
                    end tell
                end if
            end tell
            """
            
            var error: NSDictionary?
            if let scriptObject = NSAppleScript(source: robustToggleSource) {
                scriptObject.executeAndReturnError(&error)
            }
            
            // Wait slightly for the UI to update, then force a status check
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                // Force check regardless of `isChecking` state to update the UI fast
                self?.isChecking = false
                self?.checkStatus()
            }
        }
    }
}
