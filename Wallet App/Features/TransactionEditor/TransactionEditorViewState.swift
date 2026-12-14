import Foundation

enum NumericKey: Equatable {
    case digit(Int)
    case decimalSeparator
    case delete
}

struct TransactionEditorViewState: Equatable {
    var title = ""
    var type: TransactionType = .expense
    var amountText = ""
    var isAmountZero = true
    var detailText = ""
    var categories: [Category] = []
    var selectedCategoryID: UUID?
    var accounts: [AccountOption] = []
    var selectedAccountID: UUID?
    var date = Date.now
    var note = ""
    var saveTitle = ""
    var isSaveEnabled = false
    var isEditingExisting = false
}

/// Keypad-driven amount entry: whole units plus an optional fraction (after the separator).
struct AmountInput: Equatable {
    static let maxIntegerDigits = 9

    private(set) var integerDigits = ""
    /// `nil` until the separator is typed; then the digits typed after it.
    private(set) var fractionDigits: String?
    let maxFractionDigits: Int

    init(maxFractionDigits: Int) {
        self.maxFractionDigits = maxFractionDigits
    }

    init(money: Money) {
        self.init(maxFractionDigits: money.fractionDigits)
        let scale = Int64(pow(10, Double(money.fractionDigits)))
        let units = money.absolute.minorUnits
        integerDigits = units / scale == 0 ? "" : String(units / scale)
        if units % scale != 0 {
            let fraction = String(units % scale)
            fractionDigits = String(repeating: "0", count: money.fractionDigits - fraction.count) + fraction
        }
    }

    mutating func press(_ key: NumericKey) {
        switch key {
        case .digit(let digit):
            guard (0...9).contains(digit) else { return }
            if var fraction = fractionDigits {
                guard fraction.count < maxFractionDigits else { return }
                fraction.append(String(digit))
                fractionDigits = fraction
            } else if integerDigits.count < Self.maxIntegerDigits {
                // Replace a lone "0" so the amount never gets leading zeros like "007".
                integerDigits = integerDigits == "0" ? String(digit) : integerDigits + String(digit)
            }
        case .decimalSeparator:
            guard fractionDigits == nil, maxFractionDigits > 0 else { return }
            if integerDigits.isEmpty { integerDigits = "0" }
            fractionDigits = ""
        case .delete:
            if let fraction = fractionDigits {
                fractionDigits = fraction.isEmpty ? nil : String(fraction.dropLast())
            } else {
                integerDigits = String(integerDigits.dropLast())
            }
        }
    }

    func money(currencyCode: String) -> Money {
        Money(parsing: "\(integerDigits.isEmpty ? "0" : integerDigits).\(fractionDigits ?? "")", currencyCode: currencyCode)
            ?? .zero(currencyCode: currencyCode)
    }

    /// How many fraction digits to display so the user sees exactly what they typed.
    var displayedFractionDigits: Int { fractionDigits?.count ?? 0 }
}
