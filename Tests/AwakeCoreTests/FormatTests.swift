import XCTest
@testable import AwakeCore

final class FormatTests: XCTestCase {

    func testEmpty() {
        XCTAssertEqual(summary([]), "nothing is keeping this Mac awake")
        XCTAssertEqual(formatTable([]), "nothing is keeping this Mac awake\n")
    }

    func testSummary() {
        let a = Assertion(pid: 1, name: "caffeinate", type: "PreventUserIdleSystemSleep", level: 255)
        let b = Assertion(pid: 2, name: "backupd", type: "PreventUserIdleSystemSleep", level: 255)
        XCTAssertEqual(summary([a]), "caffeinate is keeping this Mac awake")
        XCTAssertEqual(summary([a, b]), "caffeinate and 1 more are keeping this Mac awake")
    }

    func testTableIsSortedAndPadded() {
        let b = Assertion(pid: 222, name: "zsh", type: "PreventUserIdleSystemSleep", level: 255)
        let a = Assertion(pid: 11, name: "caffeinate", type: "PreventUserIdleDisplaySleep", level: 255)
        let text = formatTable([b, a])
        let lines = text.split(separator: "\n").map(String.init)

        XCTAssertTrue(lines[0].hasPrefix("awake — caffeinate is keeping this Mac awake"))
        XCTAssertEqual(lines[2], "  PROCESS     PID  ASSERTION")
        XCTAssertEqual(lines[4], "  caffeinate  11   PreventUserIdleDisplaySleep")
        XCTAssertEqual(lines[5], "  zsh         222  PreventUserIdleSystemSleep")
    }

    func testActive() {
        XCTAssertTrue(Assertion(pid: 1, name: "x", type: "t", level: 255).active)
        XCTAssertFalse(Assertion(pid: 1, name: "x", type: "t", level: 0).active)
    }
}
