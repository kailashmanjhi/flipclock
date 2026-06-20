import SwiftUI

struct PreferencesView: View {
    @StateObject private var settings = AppSettings.shared
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            generalTab
                .tabItem {
                    Label("General", systemImage: "clock")
                }
                .tag(0)
            
            themeTab
                .tabItem {
                    Label("Theme", systemImage: "paintpalette")
                }
                .tag(1)
        }
        .padding(20)
        // Set standard, neat sizing for macOS settings panels
        .frame(width: 400, height: 280)
    }
    
    private var generalTab: some View {
        VStack(alignment: .leading, spacing: 14) {
            GroupBox(label: Text("Display Format").fontWeight(.semibold)) {
                VStack(alignment: .leading, spacing: 8) {
                    Toggle("Show Seconds", isOn: $settings.showSeconds)
                    Toggle("Use 24-Hour Time Format", isOn: $settings.use24HourTime)
                    Toggle("Show Date Label", isOn: $settings.showDate)
                }
                .padding(6)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            GroupBox(label: Text("Behavior & Accessibility").fontWeight(.semibold)) {
                VStack(alignment: .leading, spacing: 8) {
                    Toggle("Float Window (Always on Top)", isOn: $settings.alwaysOnTop)
                    Toggle("Reduce Motion (Instant Flip)", isOn: $settings.reduceMotion)
                    Toggle("Desk Clock Mode (Hide Window Controls)", isOn: $settings.deskClockMode)
                    Toggle("Launch at Login", isOn: $settings.launchAtLogin)
                }
                .padding(6)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
    
    private var themeTab: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Select Theme Presets:")
                .font(.headline)
                .padding(.bottom, 4)
            
            Picker("Selected Theme", selection: $settings.selectedTheme) {
                Text("Minimal Dark").tag("minimalDark")
                Text("Minimal Light").tag("minimalLight")
                Text("Matrix").tag("matrix")
                Text("Retro Amber").tag("retroAmber")
                Text("Neon Blue").tag("neonBlue")
            }
            .pickerStyle(.radioGroup)
            .labelsHidden()
            .padding(.horizontal, 10)
            
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
