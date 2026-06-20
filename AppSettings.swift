import SwiftUI
import ServiceManagement

class AppSettings: ObservableObject {
    @AppStorage("showSeconds") var showSeconds: Bool = false {
        willSet { objectWillChange.send() }
    }
    @AppStorage("use24HourTime") var use24HourTime: Bool = true {
        willSet { objectWillChange.send() }
    }
    @AppStorage("alwaysOnTop") var alwaysOnTop: Bool = false {
        willSet { objectWillChange.send() }
    }
    @AppStorage("selectedTheme") var selectedTheme: String = "minimalDark" {
        willSet { objectWillChange.send() }
    }
    @AppStorage("showDate") var showDate: Bool = false {
        willSet { objectWillChange.send() }
    }
    @AppStorage("reduceMotion") var reduceMotion: Bool = false {
        willSet { objectWillChange.send() }
    }
    @AppStorage("deskClockMode") var deskClockMode: Bool = false {
        willSet { objectWillChange.send() }
    }
    @AppStorage("launchAtLogin") var launchAtLogin: Bool = false {
        willSet {
            objectWillChange.send()
            updateLaunchAtLogin(enabled: newValue)
        }
    }
    
    static let shared = AppSettings()
    
    private init() {
        // Synchronize startup state of launch registration
        updateLaunchAtLogin(enabled: launchAtLogin)
    }
    
    private func updateLaunchAtLogin(enabled: Bool) {
        let service = SMAppService.mainApp
        if enabled {
            // Register app as launch item
            try? service.register()
        } else {
            // Unregister app
            try? service.unregister()
        }
    }
}
