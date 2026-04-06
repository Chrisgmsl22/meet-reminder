import XCTest
@testable import MeetingReminder

final class CalendarEventTests: XCTestCase {

    func testDecodeGoogleCalendarEvent() throws {
        let json = """
        {
            "id": "abc123",
            "summary": "Sprint Planning",
            "start": { "dateTime": "2026-04-06T14:00:00-07:00" },
            "end": { "dateTime": "2026-04-06T14:30:00-07:00" },
            "htmlLink": "https://calendar.google.com/event?eid=abc123",
            "conferenceData": {
                "entryPoints": [
                    {
                        "entryPointType": "video",
                        "uri": "https://meet.google.com/abc-defg-hij"
                    }
                ]
            }
        }
        """.data(using: .utf8)!

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let event = try decoder.decode(GoogleCalendarEvent.self, from: json)

        let calendarEvent = CalendarEvent(from: event)

        XCTAssertEqual(calendarEvent.id, "abc123")
        XCTAssertEqual(calendarEvent.title, "Sprint Planning")
        XCTAssertEqual(calendarEvent.meetingLink?.absoluteString, "https://meet.google.com/abc-defg-hij")
        XCTAssertNotNil(calendarEvent.startTime)
        XCTAssertNotNil(calendarEvent.endTime)
    }

    func testDecodeEventWithoutConferenceData() throws {
        let json = """
        {
            "id": "xyz789",
            "summary": "Lunch",
            "start": { "dateTime": "2026-04-06T12:00:00-07:00" },
            "end": { "dateTime": "2026-04-06T13:00:00-07:00" },
            "htmlLink": "https://calendar.google.com/event?eid=xyz789"
        }
        """.data(using: .utf8)!

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let event = try decoder.decode(GoogleCalendarEvent.self, from: json)

        let calendarEvent = CalendarEvent(from: event)

        XCTAssertEqual(calendarEvent.title, "Lunch")
        XCTAssertNil(calendarEvent.meetingLink)
    }

    func testMinutesUntilStart() {
        let event = CalendarEvent(
            id: "test",
            title: "Test",
            startTime: Date().addingTimeInterval(90),
            endTime: Date().addingTimeInterval(3600),
            meetingLink: nil,
            source: .google
        )
        let minutes = event.minutesUntilStart
        XCTAssertTrue(minutes >= 1 && minutes <= 2)
    }

    func testIsHappeningSoon() {
        let soonEvent = CalendarEvent(
            id: "soon",
            title: "Soon",
            startTime: Date().addingTimeInterval(30),
            endTime: Date().addingTimeInterval(3600),
            meetingLink: nil,
            source: .google
        )
        XCTAssertTrue(soonEvent.isHappeningSoon(withinMinutes: 1))

        let laterEvent = CalendarEvent(
            id: "later",
            title: "Later",
            startTime: Date().addingTimeInterval(600),
            endTime: Date().addingTimeInterval(3600),
            meetingLink: nil,
            source: .google
        )
        XCTAssertFalse(laterEvent.isHappeningSoon(withinMinutes: 1))
    }
}
