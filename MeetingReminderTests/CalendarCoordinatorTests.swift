import XCTest
@testable import MeetingReminder

final class CalendarCoordinatorTests: XCTestCase {

    func testDeduplicateByTitleAndTime() {
        let time = Date().addingTimeInterval(600)
        let endTime = Date().addingTimeInterval(3600)

        let googleEvent = CalendarEvent(
            id: "g1", title: "Standup", startTime: time, endTime: endTime,
            meetingLink: URL(string: "https://meet.google.com/abc"), source: .google
        )
        let appleEvent = CalendarEvent(
            id: "a1", title: "Standup", startTime: time, endTime: endTime,
            meetingLink: nil, source: .apple
        )

        let deduplicated = CalendarCoordinator.deduplicate(google: [googleEvent], apple: [appleEvent])

        XCTAssertEqual(deduplicated.count, 1)
        XCTAssertEqual(deduplicated[0].source, .google)
        XCTAssertNotNil(deduplicated[0].meetingLink)
    }

    func testDifferentEventsNotDeduplicated() {
        let time1 = Date().addingTimeInterval(600)
        let time2 = Date().addingTimeInterval(3600)
        let endTime = Date().addingTimeInterval(7200)

        let event1 = CalendarEvent(
            id: "g1", title: "Standup", startTime: time1, endTime: endTime,
            meetingLink: nil, source: .google
        )
        let event2 = CalendarEvent(
            id: "a1", title: "Design Review", startTime: time2, endTime: endTime,
            meetingLink: nil, source: .apple
        )

        let deduplicated = CalendarCoordinator.deduplicate(google: [event1], apple: [event2])
        XCTAssertEqual(deduplicated.count, 2)
    }

    func testSortsByStartTime() {
        let now = Date()
        let event1 = CalendarEvent(
            id: "1", title: "Later", startTime: now.addingTimeInterval(3600),
            endTime: now.addingTimeInterval(7200), meetingLink: nil, source: .google
        )
        let event2 = CalendarEvent(
            id: "2", title: "Sooner", startTime: now.addingTimeInterval(600),
            endTime: now.addingTimeInterval(3600), meetingLink: nil, source: .google
        )

        let deduplicated = CalendarCoordinator.deduplicate(google: [event1, event2], apple: [])
        XCTAssertEqual(deduplicated[0].title, "Sooner")
        XCTAssertEqual(deduplicated[1].title, "Later")
    }
}
