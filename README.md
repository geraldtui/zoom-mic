# Zoom Mic Menu Bar

A native macOS application that lives in your Menu Bar and displays a red or green microphone icon based on your active Zoom meeting status. It allows you to quickly see if you are muted or unmuted, toggle your microphone, and optionally launch the app automatically when you log in.

## Features

- **Menu Bar Icon**: Shows a green microphone when unmuted, a red microphone with a slash when muted, an orange microphone when audio is not joined, and a gray microphone when Zoom is not running or you are not in a meeting.
- **Toggle Mute**: Click the menu bar icon and select "Mute" or "Unmute" to quickly toggle your microphone status in Zoom.
- **Launch at Login**: Easily enable or disable the app launching automatically when you log into your Mac.
- **Native SwiftUI**: Built using modern SwiftUI and `MenuBarExtra` for a lightweight, native experience.

## Requirements

- macOS 13.0 (Ventura) or later
- Zoom desktop application
- Xcode (for building from source)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (for generating the Xcode project)

## How to Build and Test

1. **Install XcodeGen** (if you haven't already):
   ```bash
   brew install xcodegen
   ```

2. **Generate the Xcode Project**:
   Navigate to the project root directory in your terminal and run:
   ```bash
   xcodegen
   ```
   This will generate a `ZoomMic.xcodeproj` file based on the `project.yml` configuration.

3. **Open in Xcode**:
   ```bash
   open ZoomMic.xcodeproj
   ```

4. **Build and Run**:
   - In Xcode, select the `ZoomMic` scheme.
   - Click the "Run" button (or press `Cmd + R`) to build and launch the app.
   - The app will appear in your Menu Bar.

## Permissions

For the app to read Zoom's menu items and toggle the mute status, it requires specific macOS permissions.

1. **Accessibility**: When you first run the app, macOS will prompt you to grant it Accessibility permissions. You must allow this in **System Settings > Privacy & Security > Accessibility**.
2. **Automation (System Events)**: The app uses AppleScript to interact with Zoom. You may be prompted to allow the app to control "System Events". You must allow this in **System Settings > Privacy & Security > Automation**.

If you miss the initial prompt, you can click "Check Permissions" in the app's menu to trigger it again, or manually add the app in System Settings.

## How to Install (Create a standalone app)

If you want to create a standalone `.app` file that you can move to your `/Applications` folder:

1. Open the project in Xcode (`open ZoomMic.xcodeproj`).
2. Select **Product > Archive** from the Xcode menu bar.
3. Once the archive is created, the Organizer window will open.
4. Click **Distribute App**.
5. Select **Custom** and then **Copy App** to save the `.app` file to your Mac.
6. Drag the resulting `Zoom Mic.app` into your `/Applications` folder.
7. You can now launch it directly from Applications or Spotlight.
