import EventKit
import Foundation

@MainActor
final class AppleCalendarService: ObservableObject {
    @Published var events: [CalendarEvent] = []

    private let store = EKEventStore()
    private var hasAccess = false

    func requestAccess() async {
        do {
            hasAccess = try await store.requestFullAccessToEvents()
        } catch {
            print("Calendar access error: \(error)")
            hasAccess = false
        }
    }

    func fetchEvents() {
        guard hasAccess else { return }

        let now = Date()
        let twoHoursLater = now.addingTimeInterval(2 * 60 * 60)

        let predicate = store.predicateForEvents(
            withStart: now,
            end: twoHoursLater,
            calendars: nil
        )

        let ekEvents = store.events(matching: predicate)

        events = ekEvents.map { ekEvent in
            let meetingLink = MeetingLinkParser.extractLink(
                description: ekEvent.notes,
                location: ekEvent.location
            )
            return CalendarEvent(
                id: ekEvent.eventIdentifier,
                title: ekEvent.title ?? "(No title)",
                startTime: ekEvent.startDate,
                endTime: ekEvent.endDate,
                meetingLink: meetingLink,
                source: .apple
            )
        }
    }
}
