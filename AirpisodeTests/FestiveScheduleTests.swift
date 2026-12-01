import XCTest
@testable import Airpisode

/// Boundary coverage for the automatic Festive Layer schedule (§2).
/// There is no user mode: Dec 1 – Jan 6 inclusive, local calendar.
final class FestiveScheduleTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
    }

    func testInactiveBeforeDecember1() {
        XCTAssertFalse(AppState.FestiveSchedule.isActive(on: date(2026, 11, 30), calendar: calendar))
        XCTAssertFalse(AppState.FestiveSchedule.isActive(on: date(2026, 11, 25), calendar: calendar))
    }

    func testActiveOnDecember1() {
        XCTAssertTrue(AppState.FestiveSchedule.isActive(on: date(2026, 12, 1), calendar: calendar))
    }

    func testCoversChristmasAndNewYear() {
        XCTAssertTrue(AppState.FestiveSchedule.isActive(on: date(2026, 12, 24), calendar: calendar))
        XCTAssertTrue(AppState.FestiveSchedule.isActive(on: date(2026, 12, 25), calendar: calendar))
        XCTAssertTrue(AppState.FestiveSchedule.isActive(on: date(2027, 1, 1), calendar: calendar))
    }

    func testJanuarySixIsTheLastActiveDay() {
        XCTAssertTrue(AppState.FestiveSchedule.isActive(on: date(2027, 1, 6), calendar: calendar))
        XCTAssertFalse(AppState.FestiveSchedule.isActive(on: date(2027, 1, 7), calendar: calendar))
    }

    func testInactiveOffSeason() {
        XCTAssertFalse(AppState.FestiveSchedule.isActive(on: date(2026, 7, 4), calendar: calendar))
        XCTAssertFalse(AppState.FestiveSchedule.isActive(on: date(2026, 10, 31), calendar: calendar))
    }

    func testBoundaryIsInclusiveOfBothEnds() {
        // Midnight on Dec 1 turns it on; midnight on Jan 7 turns it off.
        XCTAssertTrue(AppState.FestiveSchedule.isActive(on: date(2026, 12, 1, hour: 0), calendar: calendar))
        XCTAssertFalse(AppState.FestiveSchedule.isActive(on: date(2026, 11, 30, hour: 23), calendar: calendar))
        XCTAssertFalse(AppState.FestiveSchedule.isActive(on: date(2027, 1, 7, hour: 0), calendar: calendar))
    }
}
