import XCTest
@testable import MeetingReminder

final class GoogleCalendarServiceTests: XCTestCase {

    @MainActor func testParseEventsResponse() throws {
        let json = """
        {
            "items": [
                {
                    "id": "event1",
                    "summary": "Standup",
                    "start": { "dateTime": "2026-04-06T09:00:00-07:00" },
                    "end": { "dateTime": "2026-04-06T09:15:00-07:00" },
                    "htmlLink": "https://calendar.google.com/event?eid=1",
                    "conferenceData": {
                        "entryPoints": [
                            { "entryPointType": "video", "uri": "https://meet.google.com/aaa-bbbb-ccc" }
                        ]
                    }
                },
                {
                    "id": "event2",
                    "summary": "Lunch",
                    "start": { "dateTime": "2026-04-06T12:00:00-07:00" },
                    "end": { "dateTime": "2026-04-06T13:00:00-07:00" },
                    "htmlLink": "https://calendar.google.com/event?eid=2"
                }
            ]
        }
        """.data(using: .utf8)!

        let events = GoogleCalendarService.parseEventsResponse(data: json)

        XCTAssertEqual(events.count, 2)
        XCTAssertEqual(events[0].title, "Standup")
        XCTAssertEqual(events[0].meetingLink?.absoluteString, "https://meet.google.com/aaa-bbbb-ccc")
        XCTAssertEqual(events[1].title, "Lunch")
        XCTAssertNil(events[1].meetingLink)
    }

    @MainActor func testParseEmptyResponse() throws {
        let json = """
        { "items": [] }
        """.data(using: .utf8)!

        let events = GoogleCalendarService.parseEventsResponse(data: json)
        XCTAssertTrue(events.isEmpty)
    }

    @MainActor func testParseMalformedResponse() throws {
        let json = "not json".data(using: .utf8)!
        let events = GoogleCalendarService.parseEventsResponse(data: json)
        XCTAssertTrue(events.isEmpty)
    }
}
