import SwiftUI

@main
struct MeetingReminderApp: App {
    @StateObject private var authManager = GoogleAuthManager()
    @StateObject private var overlayManager = OverlayManager()

    @AppStorage("reminderMinutes") private var reminderMinutes: Double = 1.0
    @AppStorage("enableAppleCalendar") private var enableAppleCalendar = false

    @State private var calendarService: GoogleCalendarService?
    @State private var appleCalendarService: AppleCalendarService?
    @State private var reminderTimer: Timer?

    var body: some Scene {
        MenuBarExtra {
            if let calendarService {
                MenuBarView(
                    calendarService: calendarService,
                    authManager: authManager
                )
            } else {
                VStack {
                    Button("Sign in with Google") {
                        authManager.signIn()
                    }
                    Divider()
                    Button("Quit") {
                        NSApplication.shared.terminate(nil)
                    }
                }
                .padding(8)
            }
        } label: {
            Image(systemName: menuBarIcon)
        }
        .onChange(of: authManager.isSignedIn) { _, signedIn in
            if signedIn {
                startServices()
            } else {
                stopServices()
            }
        }
        .onChange(of: enableAppleCalendar) { _, enabled in
            if enabled {
                Task { await setupAppleCalendar() }
            } else {
                appleCalendarService = nil
            }
        }
    }

    private var menuBarIcon: String {
        if calendarService?.isStale == true {
            return "calendar.badge.exclamationmark"
        }
        return "calendar.badge.clock"
    }

    private func startServices() {
        let service = GoogleCalendarService(authManager: authManager)
        calendarService = service
        service.startPolling()

        if enableAppleCalendar {
            Task { await setupAppleCalendar() }
        }

        startReminderLoop()
    }

    private func stopServices() {
        calendarService?.stopPolling()
        calendarService = nil
        appleCalendarService = nil
        reminderTimer?.invalidate()
        reminderTimer = nil
    }

    private func setupAppleCalendar() async {
        let service = AppleCalendarService()
        await service.requestAccess()
        appleCalendarService = service
    }

    private func startReminderLoop() {
        reminderTimer = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { _ in
            Task { @MainActor in
                checkMeetings()
            }
        }
    }

    @MainActor
    private func checkMeetings() {
        let googleEvents = calendarService?.events ?? []
        var appleEvents: [CalendarEvent] = []

        if enableAppleCalendar {
            appleCalendarService?.fetchEvents()
            appleEvents = appleCalendarService?.events ?? []
        }

        let allEvents = CalendarCoordinator.deduplicate(google: googleEvents, apple: appleEvents)
        overlayManager.checkForUpcomingMeetings(events: allEvents, reminderMinutes: reminderMinutes)
    }
}
