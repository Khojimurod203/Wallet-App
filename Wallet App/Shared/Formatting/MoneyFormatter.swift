import Foundation

nonisolated struct MoneyFormatter {
    enum SignDisplay {
        /// Only negative amounts get a sign.
        case automatic
        /// Positive amounts get "+", negative amounts get "-".
        case always
    }

    var locale: Locale = .autoupdatingCurrent

    /// "8 412,60 zł", or "+6 200,00 zł" with `.always`.
    func string(from money: Money, sign: SignDisplay = .automatic) -> String {
        var style = Decimal.FormatStyle.Currency(code: money.currencyCode, locale: locale)
            .precision(.fractionLength(money.fractionDigits))
        // Zero is neither gained nor spent, so it never gets a "+".
        if sign == .always && !money.isZero {
            style = style.sign(strategy: .always())
        }
        return money.decimalValue.formatted(style)
    }

    /// The amount rounded to whole units without a currency, e.g. "1 238".
    func wholeNumberString(from money: Money) -> String {
        money.decimalValue.formatted(.number.precision(.fractionLength(0)).locale(locale))
    }

    /// The symbol shown next to amounts in this locale, e.g. "zł", "€", "$".
    func currencySymbol(for currencyCode: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = locale
        formatter.currencyCode = currencyCode
        return formatter.currencySymbol
    }

    /// Plain number for editing, e.g. "1500,5" — no grouping, locale decimal separator.
    func editingString(from money: Money) -> String {
        money.decimalValue.formatted(.number.grouping(.never).precision(.fractionLength(0...money.fractionDigits)).locale(locale))
    }
}
