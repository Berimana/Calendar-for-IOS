//
//  CalendarMath.swift
//  NotebookCalendar
//
//  All date calculations in one place. Never compute dates by hand
//  ("add 30 days"): months have different lengths, there are leap years and
//  time zones. Always ask `Calendar` to do it.
//

import Foundation

enum CalendarMath {

    static var calendar: Calendar { Calendar.current }

    /// The first instant of the month containing `date` (e.g. 1 March, 00:00).
    static func startOfMonth(for date: Date) -> Date {
        let components = calendar.dateComponents([.year, .month], from: date)
        return calendar.date(from: components) ?? date
    }

    /// Adds (or subtracts, with a negative value) months.
    static func month(_ month: Date, adding value: Int) -> Date {
        let moved = calendar.date(byAdding: .month, value: value, to: month) ?? month
        return startOfMonth(for: moved)
    }

    static func isSameMonth(_ a: Date, _ b: Date) -> Bool {
        calendar.isDate(a, equalTo: b, toGranularity: .month)
    }

    /// The cells of the month grid, row by row, 7 per row.
    /// `nil` = an empty cell before the 1st of the month.
    ///
    /// Example for a month starting on a Wednesday (week starting Monday):
    /// [nil, nil, 1, 2, 3, 4, 5, 6, 7, ...]
    static func gridDays(for month: Date) -> [Date?] {
        let first = startOfMonth(for: month)
        guard let range = calendar.range(of: .day, in: .month, for: first) else { return [] }

        // weekday: 1 = Sunday ... 7 = Saturday. firstWeekday depends on the
        // user's region (Monday in France, Sunday in the US).
        let weekdayOfFirst = calendar.component(.weekday, from: first)
        let leadingEmptyCells = (weekdayOfFirst - calendar.firstWeekday + 7) % 7

        var cells: [Date?] = Array(repeating: nil, count: leadingEmptyCells)
        for day in range {
            cells.append(calendar.date(byAdding: .day, value: day - 1, to: first))
        }
        // Fill the last row so the grid is always complete.
        while cells.count % 7 != 0 { cells.append(nil) }
        return cells
    }

    /// Short weekday names in the right order for the user's region.
    /// e.g. ["Mon", "Tue", ...] or ["lun.", "mar.", ...] in French.
    static var weekdaySymbols: [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let start = calendar.firstWeekday - 1
        return Array(symbols[start...] + symbols[..<start])
    }

    /// A stable text key for a day, used to save notes: "2026-12-10".
    static func key(for date: Date) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}
