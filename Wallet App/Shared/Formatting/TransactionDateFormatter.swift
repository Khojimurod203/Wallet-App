import Foundation

nonisolated enum TransactionDateFormatter {
    /// Section titles: "Today", "Yesterday", "Sunday, 11 Oct".
    static func dayTitle(for date: Date, now: Date = .now, calendar: Calendar = .current) -> String {
        if let relative = relativeDay(for: date, now: now, calendar: calendar) { return relative }
        return date.formatted(style(calendar).weekday(.wide).day().month(.abbreviated))
    }

    /// Compact dates in row subtitles: "Today", "Yesterday", "Mon", "12 Oct", "12 Oct 2025".
    static func shortDay(for date: Date, now: Date = .now, calendar: Calendar = .current) -> String {
        if let relative = relativeDay(for: date, now: now, calendar: calendar) { return relative }
        let startOfToday = calendar.startOfDay(for: now)
        if let weekAgo = calendar.date(byAdding: .day, value: -6, to: startOfToday), date >= weekAgo, date < startOfToday {
            return date.formatted(style(calendar).weekday(.abbreviated))
        }
        if calendar.isDate(date, equalTo: now, toGranularity: .year) {
            return date.formatted(style(calendar).day().month(.abbreviated))
        }
        return date.formatted(style(calendar).day().month(.abbreviated).year())
    }

    /// "October", or "October 2025" outside the current year.
    static func monthTitle(for date: Date, now: Date = .now, calendar: Calendar = .current) -> String {
        if calendar.isDate(date, equalTo: now, toGranularity: .year) {
            return date.formatted(style(calendar).month(.wide))
        }
        return date.formatted(style(calendar).month(.wide).year())
    }

    /// "Monday, 12 October".
    static func longDay(for date: Date, calendar: Calendar = .current) -> String {
        date.formatted(style(calendar).weekday(.wide).day().month(.wide))
    }

    private static func relativeDay(for date: Date, now: Date, calendar: Calendar) -> String? {
        if calendar.isDate(date, inSameDayAs: now) { return String(localized: "Today") }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now), calendar.isDate(date, inSameDayAs: yesterday) {
            return String(localized: "Yesterday")
        }
        return nil
    }

    private static func style(_ calendar: Calendar) -> Date.FormatStyle {
        Date.FormatStyle(calendar: calendar, timeZone: calendar.timeZone)
    }
}
