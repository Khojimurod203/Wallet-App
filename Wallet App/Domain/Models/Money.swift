import Foundation

/// An amount of money stored as whole minor units (grosze, cents…) so arithmetic never
/// suffers from floating-point rounding.
nonisolated struct Money: Codable, Hashable, Comparable, Sendable {
    var minorUnits: Int64
    var currencyCode: String

    static let defaultCurrencyCode = "PLN"
    static let zeroPLN = Money(minorUnits: 0, currencyCode: "PLN")

    init(minorUnits: Int64, currencyCode: String) {
        self.minorUnits = minorUnits
        self.currencyCode = currencyCode
    }

    init(decimal: Decimal, currencyCode: String) {
        var scaled = decimal * Money.scale(for: currencyCode)
        var rounded = Decimal()
        NSDecimalRound(&rounded, &scaled, 0, .plain)
        self.init(minorUnits: NSDecimalNumber(decimal: rounded).int64Value, currencyCode: currencyCode)
    }

    /// Parses user or receipt text such as "1 234,56", "12.5", "-3,79" or "−2,00".
    /// The last `.` or `,` is treated as the decimal separator; earlier ones are grouping separators.
    init?(parsing text: String, currencyCode: String) {
        var cleaned = text.filter { !$0.isWhitespace }.replacingOccurrences(of: "−", with: "-")
        let isNegative = cleaned.hasPrefix("-")
        if isNegative { cleaned.removeFirst() }

        let separators: Set<Character> = [".", ","]
        var integerPart = cleaned
        var fractionPart = ""
        if let separatorIndex = cleaned.lastIndex(where: { separators.contains($0) }) {
            integerPart = String(cleaned[..<separatorIndex])
            fractionPart = String(cleaned[cleaned.index(after: separatorIndex)...])
        }
        integerPart.removeAll { separators.contains($0) }

        let isDigit: (Character) -> Bool = { $0.isASCII && $0.isNumber }
        guard !(integerPart.isEmpty && fractionPart.isEmpty),
              integerPart.count <= 13,
              integerPart.allSatisfy(isDigit),
              fractionPart.allSatisfy(isDigit),
              let value = Decimal(
                string: "\(integerPart.isEmpty ? "0" : integerPart).\(fractionPart.isEmpty ? "0" : fractionPart)",
                locale: Locale(identifier: "en_US_POSIX")
              )
        else { return nil }

        self.init(decimal: isNegative ? -value : value, currencyCode: currencyCode)
    }

    static func zero(currencyCode: String = defaultCurrencyCode) -> Money {
        Money(minorUnits: 0, currencyCode: currencyCode)
    }

    var fractionDigits: Int { Money.fractionDigits(for: currencyCode) }
    var decimalValue: Decimal { Decimal(minorUnits) / Money.scale(for: currencyCode) }
    var isZero: Bool { minorUnits == 0 }
    var isPositive: Bool { minorUnits > 0 }
    var isNegative: Bool { minorUnits < 0 }
    var absolute: Money { Money(minorUnits: abs(minorUnits), currencyCode: currencyCode) }

    static func + (lhs: Money, rhs: Money) -> Money {
        assert(lhs.currencyCode == rhs.currencyCode, "Adding \(lhs.currencyCode) and \(rhs.currencyCode)")
        return Money(minorUnits: lhs.minorUnits + rhs.minorUnits, currencyCode: lhs.currencyCode)
    }

    static func - (lhs: Money, rhs: Money) -> Money {
        lhs + -rhs
    }

    static prefix func - (value: Money) -> Money {
        Money(minorUnits: -value.minorUnits, currencyCode: value.currencyCode)
    }

    static func += (lhs: inout Money, rhs: Money) { lhs = lhs + rhs }
    static func -= (lhs: inout Money, rhs: Money) { lhs = lhs - rhs }

    static func < (lhs: Money, rhs: Money) -> Bool {
        lhs.minorUnits < rhs.minorUnits
    }

    /// Number of minor-unit digits (ISO 4217) for a currency.
    static func fractionDigits(for currencyCode: String) -> Int {
        let zeroDigit: Set<String> = ["BIF", "CLP", "DJF", "GNF", "ISK", "JPY", "KMF", "KRW", "PYG", "RWF", "UGX", "VND", "VUV", "XAF", "XOF", "XPF"]
        let threeDigit: Set<String> = ["BHD", "IQD", "JOD", "KWD", "LYD", "OMR", "TND"]
        let code = currencyCode.uppercased()
        if zeroDigit.contains(code) { return 0 }
        if threeDigit.contains(code) { return 3 }
        return 2
    }

    private static func scale(for currencyCode: String) -> Decimal {
        pow(10, fractionDigits(for: currencyCode))
    }
}
