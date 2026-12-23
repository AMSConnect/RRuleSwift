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

    func testLastSundayWritesBackAsBysetpos() throws {
        let rule = try XCTUnwrap(RRule.ruleFromString("RRULE:FREQ=MONTHLY;BYDAY=-1SU"))
        let serialized = RRule.stringFromRule(rule)
        let parts = serialized.components(separatedBy: ";")
        XCTAssertTrue(parts.contains("BYDAY=SU"), "Expected BYDAY=SU in \(serialized)")
        XCTAssertTrue(parts.contains("BYSETPOS=-1"), "Expected BYSETPOS=-1 in \(serialized)")
        XCTAssertFalse(parts.contains("BYDAY=-1SU"), "Did not expect BYDAY=-1SU in \(serialized)")
    }

    func testByDayMixedPlainAndOrdinalLeavesUnconverted() throws {
        let rule = try XCTUnwrap(RRule.ruleFromString("RRULE:FREQ=MONTHLY;BYDAY=MO,2TU"))
        XCTAssertEqual(rule.frequency, .monthly)
        XCTAssertEqual(rule.byweekday, [.monday])
        XCTAssertEqual(rule.bysetpos, [])
    }

    func testByDayDuplicateWeekdayDeduplicated() throws {
        var rule = try XCTUnwrap(RRule.ruleFromString("RRULE:FREQ=MONTHLY;BYDAY=2TU,4TU;COUNT=4"))
        XCTAssertEqual(rule.byweekday, [.tuesday])
        XCTAssertEqual(rule.bysetpos, [2, 4])
        XCTAssertEqual(try occurrenceMonthDays(for: &rule), ["1-13", "1-27", "2-10", "2-24"])
    }

    func testByDayLastSundayDates() throws {
        var rule = try XCTUnwrap(RRule.ruleFromString("RRULE:FREQ=MONTHLY;BYDAY=-1SU;COUNT=2"))
        XCTAssertEqual(try occurrenceMonthDays(for: &rule), ["1-25", "2-22"])
    }

    func testByDayMultipleWeekdaysWithPositions() throws {
        var rule = try XCTUnwrap(RRule.ruleFromString("RRULE:FREQ=MONTHLY;BYDAY=1MO,1FR;COUNT=2"))
        XCTAssertEqual(rule.byweekday, [])
        XCTAssertEqual(rule.bysetpos, [])
        let dates = try occurrenceMonthDays(for: &rule)
        expectKnownOrdinalByDayGap {
            XCTAssertEqual(dates, ["1-2", "1-5"])
        }
    }

    func testByDayWithExplicitBySetPosNotOverwritten() throws {
        var rule = try XCTUnwrap(RRule.ruleFromString("RRULE:FREQ=MONTHLY;BYDAY=-1SU;BYSETPOS=1;COUNT=2"))
        XCTAssertEqual(rule.bysetpos, [1])
        let dates = try occurrenceMonthDays(for: &rule)
        expectKnownOrdinalByDayGap {
            XCTAssertEqual(dates, ["1-25", "2-22"])
        }
    }

    func testByDayYearlyWithByMonth() throws {
        var rule = try XCTUnwrap(RRule.ruleFromString("RRULE:FREQ=YEARLY;BYMONTH=1,2;BYDAY=-1SU;COUNT=2"))
        XCTAssertEqual(rule.bymonth, [1, 2])
        XCTAssertEqual(rule.byweekday, [])
        XCTAssertEqual(rule.bysetpos, [])
        let dates = try occurrenceMonthDays(for: &rule)
        expectKnownOrdinalByDayGap {
            XCTAssertEqual(dates, ["1-25", "2-22"])
        }
    }

    func testByDayMonthlyWithByMonthConverted() throws {
        // Last Sunday of March and October (DST-style rule).
        var rule = try XCTUnwrap(RRule.ruleFromString("RRULE:FREQ=MONTHLY;BYMONTH=3,10;BYDAY=-1SU;COUNT=2"))
        XCTAssertEqual(rule.byweekday, [.sunday])
        XCTAssertEqual(rule.bysetpos, [-1])
        XCTAssertEqual(rule.bymonth, [3, 10])
        XCTAssertEqual(try occurrenceMonthDays(for: &rule), ["3-29", "10-25"])
    }

    func testByDayWithByHour() throws {
        var rule = try XCTUnwrap(RRule.ruleFromString("RRULE:FREQ=MONTHLY;BYDAY=-1SU;BYHOUR=9,17;COUNT=2"))
        XCTAssertEqual(rule.byhour, [9, 17])
        XCTAssertEqual(rule.byweekday, [])
        XCTAssertEqual(rule.bysetpos, [])
        let dates = try occurrenceMonthDays(for: &rule)
        expectKnownOrdinalByDayGap {
            XCTAssertEqual(dates, ["1-25", "1-25"])
        }
    }

    func testByDayNegativeFifthOrdinal() throws {
        // Only months with five Sundays match: March and May 2026.
        var rule = try XCTUnwrap(RRule.ruleFromString("RRULE:FREQ=MONTHLY;BYDAY=-5SU;COUNT=2"))
        XCTAssertEqual(rule.byweekday, [.sunday])
        XCTAssertEqual(rule.bysetpos, [-5])
        XCTAssertEqual(try occurrenceMonthDays(for: &rule), ["3-1", "5-3"])
    }

    func testByDayPositiveFifthOrdinal() throws {
        // Only months with five Fridays match: January and May 2026.
        var rule = try XCTUnwrap(RRule.ruleFromString("RRULE:FREQ=MONTHLY;BYDAY=5FR;COUNT=2"))
        XCTAssertEqual(rule.byweekday, [.friday])
        XCTAssertEqual(rule.bysetpos, [5])
        XCTAssertEqual(try occurrenceMonthDays(for: &rule), ["1-30", "5-29"])
    }

    func testByDayFirstAndLastSameWeekday() throws {
        var rule = try XCTUnwrap(RRule.ruleFromString("RRULE:FREQ=MONTHLY;BYDAY=1MO,-1MO;COUNT=2"))
        XCTAssertEqual(rule.byweekday, [.monday])
        XCTAssertEqual(rule.bysetpos, [-1, 1])
        XCTAssertEqual(try occurrenceMonthDays(for: &rule), ["1-5", "1-26"])
    }

    func testByDayMixedSignsOverlappingPositions() throws {
        // January and February 2026 have four Mondays, so 1MO and -4MO are the same day.
        var rule = try XCTUnwrap(RRule.ruleFromString("RRULE:FREQ=MONTHLY;BYDAY=1MO,-4MO;COUNT=2"))
        XCTAssertEqual(rule.byweekday, [.monday])
        XCTAssertEqual(rule.bysetpos, [-4, 1])
        XCTAssertEqual(try occurrenceMonthDays(for: &rule), ["1-5", "2-2"])
    }

    func testExplicitBySetPosOutOfRangeNegativeSkipsMonth() throws {
        // Only months with five Sundays have a -5th: March and May 2026.
        var rule = try XCTUnwrap(RRule.ruleFromString("RRULE:FREQ=MONTHLY;BYDAY=SU;BYSETPOS=-5;COUNT=2"))
        XCTAssertEqual(try occurrenceMonthDays(for: &rule), ["3-1", "5-3"])
    }

    func testExplicitBySetPosOverlappingPositionsDeduplicated() throws {
        // January and February 2026 have four Mondays, so positions 1 and -4 coincide.
        var rule = try XCTUnwrap(RRule.ruleFromString("RRULE:FREQ=MONTHLY;BYDAY=MO;BYSETPOS=1,-4;COUNT=2"))
        XCTAssertEqual(try occurrenceMonthDays(for: &rule), ["1-5", "2-2"])
    }

    /// These rules cannot be expressed as byweekday + bysetpos, so the parser drops
    /// the ordinal BYDAY and they fall back to the DTSTART day. The assertions state
    /// the RFC 5545 result; the expected failure becomes an error once it is supported.
    private func expectKnownOrdinalByDayGap(_ assertions: () -> Void) {
        XCTExpectFailure("RecurrenceRule has no per-weekday ordinals yet; ordinal BYDAY is dropped", failingBlock: assertions)
    }

    private func occurrenceMonthDays(for rule: inout RecurrenceRule) throws -> [String] {
        let gregorian = Calendar(identifier: .gregorian)
        rule.calendar = gregorian
        rule.startDate = try XCTUnwrap(
            gregorian.date(from: DateComponents(year: 2026, month: 1, day: 1, hour: 12)),
        )
        return rule.allOccurrences().map { date in
            let comps = gregorian.dateComponents([.month, .day], from: date)
            return "\(comps.month ?? 0)-\(comps.day ?? 0)"
        }
    }
}
