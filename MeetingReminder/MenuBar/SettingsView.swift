import SwiftUI
import ServiceManagement

struct SettingsView: View {
    @AppStorage("reminderMinutes") private var reminderMinutes: Double = 1.0
    @AppStorage("enableAppleCalendar") private var enableAppleCalendar = false
    @AppStorage("launchAtLogin") private var launchAtLogin = false

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Settings")
                .font(.title2)
                .fontWeight(.bold)

            VStack(alignment: .leading, spacing: 8) {
                Text("Remind me before meetings")
                    .font(.headline)
                Picker("", selection: $reminderMinutes) {
                    Text("30 seconds").tag(0.5)
                    Text("1 minute").tag(1.0)
                    Text("2 minutes").tag(2.0)
                    Text("5 minutes").tag(5.0)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }

            Toggle("Also read from Apple Calendar", isOn: $enableAppleCalendar)

            Toggle("Launch at login", isOn: $launchAtLogin)
                .onChange(of: launchAtLogin) { _, newValue in
                    do {
                        if newValue {
                            try SMAppService.mainApp.register()
                        } else {
                            try SMAppService.mainApp.unregister()
                        }
                    } catch {
                        print("Failed to update login item: \(error)")
                        launchAtLogin = !newValue
                    }
                }

            Spacer()

            HStack {
                Spacer()
                Button("Done") { dismiss() }
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 380, height: 300)
    }
}
