import Foundation
import RRuleSwift

let rdateString = "RDATE:20180706T160000Z,20210706T160000Z"
var inclusionDate = InclusionDate(rdateString: rdateString)!

let exdateString = "EXDATE:20181231T160000Z,20211231T160000Z"
var exclusionDate = ExclusionDate(exdateString: exdateString, granularity: .year)!

let ruleString = "RRULE:FREQ=YEARLY;COUNT=11;WKST=MO"
var rule = RecurrenceRule(rruleString: ruleString)!
rule.rdate = inclusionDate
//rule.exdate = exclusionDate
print(rule)
let allDates = rule.allOccurrences()
print(allDates)

let dateFormatter: DateFormatter = {
    let df = DateFormatter()
    df.timeZone = TimeZone(secondsFromGMT: 0)
    df.locale = Locale(identifier: "en_US_POSIX")
    df.dateFormat = "yyyy-MM-dd HH:mm:ss EEE"
    return df
}()

// Test 1: Simple weekly rule
var testRule = RecurrenceRule(rruleString: "RRULE:FREQ=WEEKLY;DTSTART=20260701T000000Z;COUNT=5")!
// Occurrences: 2026-07-01, 2026-07-08, 2026-07-15, 2026-07-22, 2026-07-29

let afterJuly1 = testRule.nextOccurrence(after: dateFormatter.date(from: "2026-07-01 00:00:00 Wed")!)
assert(afterJuly1 == dateFormatter.date(from: "2026-07-08 00:00:00 Wed"), "Test 1 failed")

// Test 2: Handling exdate
testRule.exdate = ExclusionDate(exdateString: "EXDATE:20260708T000000Z", granularity: .day)
// Occurrences: 2026-07-01, (2026-07-08 excluded), 2026-07-15, 2026-07-22, 2026-07-29
let afterJuly1WithEx = testRule.nextOccurrence(after: dateFormatter.date(from: "2026-07-01 00:00:00 Wed")!)
assert(afterJuly1WithEx == dateFormatter.date(from: "2026-07-15 00:00:00 Wed"), "Test 2 failed")

// Test 3: Handling rdate
testRule.rdate = InclusionDate(rdateString: "RDATE:20260705T000000Z")
// Occurrences: 2026-07-01, 2026-07-05 (RDATE), 2026-07-15, 2026-07-22, 2026-07-29
let afterJuly1WithR = testRule.nextOccurrence(after: dateFormatter.date(from: "2026-07-01 00:00:00 Wed")!)
assert(afterJuly1WithR == dateFormatter.date(from: "2026-07-05 00:00:00 Sun"), "Test 3 failed")
let nextDate = testRule.nextOccurrence(after: afterJuly1WithR!)
assert(nextDate == dateFormatter.date(from: "2026-07-15 00:00:00 Wed"), "Test next failed")

// Test 4: End of occurrences (nil check)
let afterJuly29 = testRule.nextOccurrence(after: dateFormatter.date(from: "2026-07-29 00:00:00 Wed")!)
assert(afterJuly29 == nil, "Test 4 failed")

print("All tests passed successfully!")
