import XCTest
@testable import MeetingReminder

final class KeychainHelperTests: XCTestCase {

    let testService = "com.chrisgmsl22.MeetingReminder.test"
    let testAccount = "test-token"

    override func tearDown() {
        super.tearDown()
        KeychainHelper.delete(service: testService, account: testAccount)
    }

    func testSaveAndRead() {
        let saved = KeychainHelper.save(
            service: testService,
            account: testAccount,
            data: "my-secret-token".data(using: .utf8)!
        )
        XCTAssertTrue(saved)

        let data = KeychainHelper.read(service: testService, account: testAccount)
        XCTAssertNotNil(data)
        XCTAssertEqual(String(data: data!, encoding: .utf8), "my-secret-token")
    }

    func testReadNonExistent() {
        let data = KeychainHelper.read(service: testService, account: "nonexistent")
        XCTAssertNil(data)
    }

    func testUpdate() {
        KeychainHelper.save(
            service: testService,
            account: testAccount,
            data: "old-token".data(using: .utf8)!
        )
        let updated = KeychainHelper.save(
            service: testService,
            account: testAccount,
            data: "new-token".data(using: .utf8)!
        )
        XCTAssertTrue(updated)

        let data = KeychainHelper.read(service: testService, account: testAccount)
        XCTAssertEqual(String(data: data!, encoding: .utf8), "new-token")
    }

    func testDelete() {
        KeychainHelper.save(
            service: testService,
            account: testAccount,
            data: "token".data(using: .utf8)!
        )
        let deleted = KeychainHelper.delete(service: testService, account: testAccount)
        XCTAssertTrue(deleted)

        let data = KeychainHelper.read(service: testService, account: testAccount)
        XCTAssertNil(data)
    }
}
