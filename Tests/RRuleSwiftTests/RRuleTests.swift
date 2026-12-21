import EventKit
import RRuleSwift
import XCTest

final class RRuleTests: XCTestCase {
    func testByDayLastSunday() throws {
        let rule = try XCTUnwrap(RRule.ruleFromString("RRULE:FREQ=MONTHLY;BYDAY=-1SU"))
        XCTAssertEqual(rule.frequency, .monthly)
        XCTAssertEqual(rule.byweekday, [.sunday])
        XCTAssertEqual(rule.bysetpos, [-1])
    }

    func testByDaySecondTuesday() throws {
        let rule = try XCTUnwrap(RRule.ruleFromString("RRULE:FREQ=MONTHLY;BYDAY=2TU"))
        XCTAssertEqual(rule.frequency, .monthly)
        XCTAssertEqual(rule.byweekday, [.tuesday])
        XCTAssertEqual(rule.bysetpos, [2])
    }

    func testByDayMultipleWeekdaysWithoutPosition() throws {
        let rule = try XCTUnwrap(RRule.ruleFromString("RRULE:FREQ=WEEKLY;BYDAY=MO,WE"))
        XCTAssertEqual(rule.frequency, .weekly)
        XCTAssertEqual(rule.byweekday, [.monday, .wednesday])
        XCTAssertEqual(rule.bysetpos, [])
    }

    func testByDayWithExplicitBySetPos() throws {
        let rule = try XCTUnwrap(RRule.ruleFromString("RRULE:FREQ=MONTHLY;BYDAY=SU;BYSETPOS=-1"))
        XCTAssertEqual(rule.frequency, .monthly)
        XCTAssertEqual(rule.byweekday, [.sunday])
        XCTAssertEqual(rule.bysetpos, [-1])
    }

    func test_lastSunday_writesBackAsBysetpos() throws {
        let rule = try XCTUnwrap(RRule.ruleFromString("RRULE:FREQ=MONTHLY;BYDAY=-1SU"))
        let serialized = RRule.stringFromRule(rule)
        let parts = serialized.components(separatedBy: ";")
        XCTAssertTrue(parts.contains("BYDAY=SU"), "Expected BYDAY=SU in \(serialized)")
        XCTAssertTrue(parts.contains("BYSETPOS=-1"), "Expected BYSETPOS=-1 in \(serialized)")
        XCTAssertFalse(parts.contains("BYDAY=-1SU"), "Did not expect BYDAY=-1SU in \(serialized)")
    }
}
