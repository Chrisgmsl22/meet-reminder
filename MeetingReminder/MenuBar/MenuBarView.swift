import SwiftUI

struct MenuBarView: View {
    @ObservedObject var calendarService: GoogleCalendarService
    @ObservedObject var authManager: GoogleAuthManager
    @State private var showSettings = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if !authManager.isSignedIn {
                Button("Sign in with Google") {
                    authManager.signIn()
                }
            } else {
                if let next = nextEvent {
                    Text("Next: \(next.title)")
                        .font(.headline)
                    Text(relativeTime(for: next))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                } else {
                    Text("No upcoming meetings")
                        .foregroundColor(.secondary)
                }

                if !calendarService.events.isEmpty {
                    Divider()
                    Text("Upcoming")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    ForEach(calendarService.events.prefix(5)) { event in
                        HStack {
                            Text(timeString(for: event))
                                .font(.system(.body, design: .monospaced))
                                .frame(width: 70, alignment: .leading)
                            Text(event.title)
                                .lineLimit(1)
                        }
                    }
                }

                Divider()

                Button("Sign Out") {
                    authManager.signOut()
                    calendarService.stopPolling()
                }
            }

            Divider()

            Button("Settings...") {
                showSettings = true
            }

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
        .padding(8)
        .frame(width: 240)
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
    }

    private var nextEvent: CalendarEvent? {
        calendarService.events.first { $0.minutesUntilStart > 0 }
    }

    private func timeString(for event: CalendarEvent) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: event.startTime)
    }

    private func relativeTime(for event: CalendarEvent) -> String {
        let minutes = Int(event.minutesUntilStart)
        if minutes < 1 { return "Starting now" }
        if minutes == 1 { return "in 1 minute" }
        if minutes < 60 { return "in \(minutes) minutes" }
        let hours = minutes / 60
        return hours == 1 ? "in 1 hour" : "in \(hours) hours"
    }
}
