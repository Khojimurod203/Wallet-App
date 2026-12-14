import CoreGraphics
import Foundation
import Testing
@testable import Wallet_App

struct ReceiptParserTests {
    private let parser = ReceiptParser(calendar: TestClock.calendar)

    @Test func parsesPolishFiscalReceipt() throws {
        let lines = [
            "BIEDRONKA",
            "Jeronimo Martins Polska S.A.",
            "NIP 779-10-11-327",
            "2026-10-12 14:33",
            "PARAGON FISKALNY",
            "MLEKO 2% 1L          3,79 C",
            "CHLEB ŻYTNI  1 x5,49  5,49 C",
            "JABŁKA LUZ           6,12 C",
            "KAWA MIELONA        21,99 A",
            "SER GOUDA            8,99 C",
            "RABAT               -2,00",
            "SUMA PTU             4,32",
            "SUMA PLN            44,38",
            "KARTA               44,38"
        ]
        let receipt = try #require(parser.parse(lines: lines, now: TestClock.now))

        #expect(receipt.store == "Biedronka")
        #expect(receipt.total == pln(4_438))
        #expect(receipt.items.map(\.name) == ["MLEKO 2% 1L", "CHLEB ŻYTNI", "JABŁKA LUZ", "KAWA MIELONA", "SER GOUDA", "RABAT"])
        #expect(receipt.items.last?.amount == pln(-200))
        #expect(receipt.items.allSatisfy { $0.confidence == 1 })
        #expect(TestClock.calendar.isDate(receipt.date, inSameDayAs: TestClock.date(2026, 10, 12)))
    }

    @Test func totalOnTheNextLine() throws {
        let receipt = try #require(parser.parse(lines: ["Corner Shop", "Milk 2.10", "Bread 3.40", "TOTAL", "5.50"], now: TestClock.now))
        #expect(receipt.total == pln(550))
        #expect(receipt.items.count == 2)
    }

    @Test func fallsBackToItemSumWithoutTotal() throws {
        let receipt = try #require(parser.parse(lines: ["Kiosk", "Gazeta 4,50", "Woda 2,99"], now: TestClock.now))
        #expect(receipt.total == pln(749))
    }

    @Test func flagsItemsWhenTheyDoNotAddUp() throws {
        let receipt = try #require(parser.parse(lines: ["Shop", "Item one 10,00", "Item two 5,00", "SUMA 20,00"], now: TestClock.now))
        #expect(receipt.total == pln(2_000))
        #expect(receipt.items.allSatisfy { $0.confidence < 1 })
    }

    @Test func returnsNilWithoutAmounts() {
        #expect(parser.parse(lines: ["Hello", "World"], now: TestClock.now) == nil)
        #expect(parser.parse(lines: [], now: TestClock.now) == nil)
    }

    @Test func usesTodayWhenNoDateIsPrinted() throws {
        let receipt = try #require(parser.parse(lines: ["Shop", "SUMA 9,99"], now: TestClock.now))
        #expect(receipt.date == TestClock.now)
    }

    @Test func lineAssemblerJoinsFragmentsOnTheSameRow() {
        let fragments = [
            ReceiptLineAssembler.Fragment(text: "3,79 C", box: CGRect(x: 0.7, y: 0.80, width: 0.2, height: 0.03)),
            ReceiptLineAssembler.Fragment(text: "BIEDRONKA", box: CGRect(x: 0.3, y: 0.90, width: 0.4, height: 0.04)),
            ReceiptLineAssembler.Fragment(text: "MLEKO", box: CGRect(x: 0.1, y: 0.805, width: 0.2, height: 0.03))
        ]
        #expect(ReceiptLineAssembler.lines(from: fragments) == ["BIEDRONKA", "MLEKO  3,79 C"])
    }
}
