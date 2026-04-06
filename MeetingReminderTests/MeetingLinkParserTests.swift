import XCTest
@testable import MeetingReminder

final class MeetingLinkParserTests: XCTestCase {

    func testExtractGoogleMeetFromDescription() {
        let description = "Join us at https://meet.google.com/abc-defg-hij for the standup"
        let link = MeetingLinkParser.extractLink(description: description, location: nil)
        XCTAssertEqual(link?.absoluteString, "https://meet.google.com/abc-defg-hij")
    }

    func testExtractZoomFromDescription() {
        let description = "Zoom: https://zoom.us/j/123456789?pwd=abc"
        let link = MeetingLinkParser.extractLink(description: description, location: nil)
        XCTAssertEqual(link?.absoluteString, "https://zoom.us/j/123456789?pwd=abc")
    }

    func testExtractZoomFromLocation() {
        let location = "https://company.zoom.us/j/987654321"
        let link = MeetingLinkParser.extractLink(description: nil, location: location)
        XCTAssertEqual(link?.absoluteString, "https://company.zoom.us/j/987654321")
    }

    func testExtractMeetFromLocation() {
        let location = "https://meet.google.com/xyz-abcd-efg"
        let link = MeetingLinkParser.extractLink(description: nil, location: location)
        XCTAssertEqual(link?.absoluteString, "https://meet.google.com/xyz-abcd-efg")
    }

    func testNoLinkFound() {
        let link = MeetingLinkParser.extractLink(description: "Team lunch at the cafe", location: "Building 5, Room 3")
        XCTAssertNil(link)
    }

    func testNilInputs() {
        let link = MeetingLinkParser.extractLink(description: nil, location: nil)
        XCTAssertNil(link)
    }

    func testDescriptionTakesPrecedenceOverLocation() {
        let description = "Join: https://meet.google.com/aaa-bbbb-ccc"
        let location = "https://zoom.us/j/111222333"
        let link = MeetingLinkParser.extractLink(description: description, location: location)
        XCTAssertEqual(link?.absoluteString, "https://meet.google.com/aaa-bbbb-ccc")
    }
}
