import Foundation

enum CalendarCoordinator {

    static func deduplicate(google: [CalendarEvent], apple: [CalendarEvent]) -> [CalendarEvent] {
        var result = google

        for appleEvent in apple {
            let isDuplicate = google.contains { googleEvent in
                googleEvent.title == appleEvent.title &&
                abs(googleEvent.startTime.timeIntervalSince(appleEvent.startTime)) < 60
            }
            if !isDuplicate {
                result.append(appleEvent)
            }
        }

        return result.sorted { $0.startTime < $1.startTime }
    }
}
