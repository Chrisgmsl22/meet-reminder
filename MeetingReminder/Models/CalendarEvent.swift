import Foundation

// MARK: - Google Calendar API Response Types

struct GoogleCalendarEventsResponse: Codable {
    let items: [GoogleCalendarEvent]?
}

struct GoogleCalendarEvent: Codable {
    let id: String
    let summary: String?
    let start: GoogleDateTime
    let end: GoogleDateTime
    let htmlLink: String?
    let description: String?
    let location: String?
    let conferenceData: ConferenceData?

    struct GoogleDateTime: Codable {
        let dateTime: String?
        let date: String?
    }

    struct ConferenceData: Codable {
        let entryPoints: [EntryPoint]?

        struct EntryPoint: Codable {
            let entryPointType: String
            let uri: String?
        }
    }
}

// MARK: - Unified Calendar Event

enum CalendarSource: Equatable {
    case google
    case apple
}

struct CalendarEvent: Identifiable {
    let id: String
    let title: String
    let startTime: Date
    let endTime: Date
    let meetingLink: URL?
    let source: CalendarSource

    var minutesUntilStart: Double {
        startTime.timeIntervalSinceNow / 60.0
    }

    func isHappeningSoon(withinMinutes minutes: Double) -> Bool {
        let timeUntil = minutesUntilStart
        return timeUntil > 0 && timeUntil <= minutes
    }

    init(id: String, title: String, startTime: Date, endTime: Date, meetingLink: URL?, source: CalendarSource) {
        self.id = id
        self.title = title
        self.startTime = startTime
        self.endTime = endTime
        self.meetingLink = meetingLink
        self.source = source
    }

    init(from google: GoogleCalendarEvent) {
        self.id = google.id
        self.title = google.summary ?? "(No title)"
        self.source = .google

        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        self.startTime = formatter.date(from: google.start.dateTime ?? "") ?? Date()
        self.endTime = formatter.date(from: google.end.dateTime ?? "") ?? Date()

        let videoEntry = google.conferenceData?.entryPoints?.first { $0.entryPointType == "video" }
        if let uri = videoEntry?.uri, let url = URL(string: uri) {
            self.meetingLink = url
        } else {
            self.meetingLink = MeetingLinkParser.extractLink(
                description: google.description,
                location: google.location
            )
        }
    }
}
