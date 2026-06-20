import SwiftUI

@main
struct FlipClockApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 420, maxWidth: .infinity, minHeight: 220, maxHeight: .infinity)
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            FlipClockCommands()
        }
        
        Settings {
            PreferencesView()
        }
    }
}

struct FlipClockCommands: Commands {
    @ObservedObject var settings = AppSettings.shared
    
    var body: some Commands {
        // Appends to the standard View menu bar items
        CommandGroup(after: .toolbar) {
            Divider()
            
            Toggle("Toggle Seconds", isOn: $settings.showSeconds)
                .keyboardShortcut("s", modifiers: [.command])
            
            Toggle("Toggle Date", isOn: $settings.showDate)
                .keyboardShortcut("d", modifiers: [.command])
            
            Toggle("Toggle 12/24 Hour Time", isOn: $settings.use24HourTime)
                .keyboardShortcut("t", modifiers: [.command])
            
            Toggle("Toggle Always on Top", isOn: $settings.alwaysOnTop)
                .keyboardShortcut("a", modifiers: [.command, .shift])
            
            Toggle("Toggle Desk Clock Mode", isOn: $settings.deskClockMode)
                .keyboardShortcut("k", modifiers: [.command, .shift])
        }
        
        // Adds a top-level Theme menu in the macOS menu bar
        CommandMenu("Theme") {
            Picker("Theme Preset", selection: $settings.selectedTheme) {
                Text("Minimal Dark").tag("minimalDark")
                Text("Minimal Light").tag("minimalLight")
                Text("Matrix").tag("matrix")
                Text("Retro Amber").tag("retroAmber")
                Text("Neon Blue").tag("neonBlue")
            }
            .pickerStyle(.inline)
        }
    }
}
