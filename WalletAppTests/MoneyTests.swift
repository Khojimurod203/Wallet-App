import Foundation
import Testing
@testable import Wallet_App

struct MoneyTests {
    @Test(arguments: [
        ("12,50", Int64(1_250)),
        ("12.5", 1_250),
        ("1 234,56", 123_456),
        ("1.234,56", 123_456),
        ("1,234.56", 123_456),
        ("-3,79", -379),
        ("−2,00", -200),
        ("42", 4_200),
        (",99", 99),
        ("0,005", 1)
    ])
    func parsesUserText(text: String, expected: Int64) {
        #expect(Money(parsing: text, currencyCode: "PLN")?.minorUnits == expected)
    }

    @Test(arguments: ["", "abc", "12,5x", "--1", "1 2a"])
    func rejectsInvalidText(text: String) {
        #expect(Money(parsing: text, currencyCode: "PLN") == nil)
    }

    @Test func respectsCurrencyMinorUnits() {
        #expect(Money(parsing: "1500", currencyCode: "JPY")?.minorUnits == 1_500)
        #expect(Money(parsing: "1,5", currencyCode: "KWD")?.minorUnits == 1_500)
        #expect(Money(minorUnits: 1_500, currencyCode: "JPY").decimalValue == 1_500)
    }

    @Test func arithmeticAndComparison() {
        var total = pln(1_000)
        total += pln(250)
        total -= pln(100)
        #expect(total == pln(1_150))
        #expect(-total == pln(-1_150))
        #expect(pln(-5).absolute == pln(5))
        #expect(pln(1) < pln(2))
        #expect(pln(0).isZero && pln(1).isPositive && pln(-1).isNegative)
    }

    @Test func signedAmountFollowsType() {
        #expect(makeTransaction(500, .expense).signedAmount == pln(-500))
        #expect(makeTransaction(500, .income).signedAmount == pln(500))
    }
}
