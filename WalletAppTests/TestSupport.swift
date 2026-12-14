import Foundation
@testable import Wallet_App

/// Fixed clock and calendar so date-based logic is deterministic.
enum TestClock {
    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        return calendar
    }()

    /// Monday, 12 October 2026, 10:00 UTC.
    static let now = date(2026, 10, 12, hour: 10)

    static func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour)) ?? .distantPast
    }
}

func pln(_ minorUnits: Int64) -> Money {
    Money(minorUnits: minorUnits, currencyCode: "PLN")
}

func makeTransaction(
    _ minorUnits: Int64,
    _ type: TransactionType = .expense,
    account: Account = .defaultCard,
    category: Wallet_App.Category = .groceries,
    date: Date = TestClock.now,
    note: String = ""
) -> Transaction {
    Transaction(id: UUID(), amount: pln(minorUnits), type: type, accountID: account.id, categoryID: category.id, date: date, note: note, receipt: nil)
}
