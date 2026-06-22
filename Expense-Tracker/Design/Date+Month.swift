//
//  Date+Month.swift
//  Expense-Tracker
//

import Foundation

extension Date {
    /// The month interval (start of month ..< start of next month) containing this date.
    func monthInterval(calendar: Calendar = .current) -> DateInterval {
        calendar.dateInterval(of: .month, for: self) ?? DateInterval(start: self, duration: 0)
    }

    func monthYearLabel(calendar: Calendar = .current) -> String {
        formatted(.dateTime.month(.wide).year())
    }
}

extension DateInterval {
    static func currentMonth(calendar: Calendar = .current) -> DateInterval {
        Date().monthInterval(calendar: calendar)
    }
}
