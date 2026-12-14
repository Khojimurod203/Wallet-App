import Foundation

/// Turns recognized receipt lines into a `Receipt`: store, date, items and total.
/// Tuned for Polish fiscal receipts ("SUMA PLN", "RABAT", tax letters after prices) and common English ones.
nonisolated struct ReceiptParser {
    var defaultCurrencyCode = Money.defaultCurrencyCode
    var calendar = Calendar(identifier: .gregorian)

    private static let totalKeywords = ["SUMA", "TOTAL", "RAZEM", "DO ZAPLATY", "DO ZAPŁATY", "AMOUNT DUE", "BALANCE DUE", "SUMME"]
    /// Lines that mention a total but aren't the amount paid (tax summaries, subtotals).
    private static let notTotalKeywords = ["PTU", "VAT", "TAX", "SUB"]
    private static let ignoredKeywords = ["NIP", "PTU", "VAT", "SPRZEDAZ", "SPRZEDAŻ", "PARAGON", "RESZTA", "GOTOWKA", "GOTÓWKA", "KARTA", "CHANGE", "CASH", "TAX", "KASJER", "NR "]
    private static let discountKeywords = ["RABAT", "UPUST", "OPUST", "DISCOUNT", "PROMO"]
    private static let headerNoise = ["PARAGON", "FISKALNY", "NIP", "UL.", "TEL", "SKLEP", "S.A.", "SP. Z", "WWW"]

    func parse(lines rawLines: [String], now: Date = .now) -> Receipt? {
        let lines = rawLines
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        guard !lines.isEmpty else { return nil }

        let currencyCode = detectCurrency(in: lines) ?? defaultCurrencyCode
        let totalIndex = lines.indices.first { isTotalLine(lines[$0]) && trailingAmount(in: lines[$0], currencyCode: currencyCode) != nil }
            ?? lines.indices.first { isTotalLine(lines[$0]) }

        var total: Money?
        if let totalIndex {
            total = trailingAmount(in: lines[totalIndex], currencyCode: currencyCode)?.amount
            // Some receipts print the total amount on the line below the keyword.
            if total == nil, lines.indices.contains(totalIndex + 1) {
                total = trailingAmount(in: lines[totalIndex + 1], currencyCode: currencyCode)?.amount
            }
        }

        var items: [ReceiptItem] = []
        for line in lines[..<(totalIndex ?? lines.endIndex)] where !containsAny(line, Self.ignoredKeywords) {
            guard let match = trailingAmount(in: line, currencyCode: currencyCode) else { continue }
            let name = cleanName(match.prefix)
            guard name.filter(\.isLetter).count >= 2 else { continue }
            let amount = containsAny(line, Self.discountKeywords) ? -match.amount.absolute : match.amount
            items.append(ReceiptItem(id: UUID(), name: name, amount: amount, confidence: 1))
        }

        let itemsSum = items.reduce(Money.zero(currencyCode: currencyCode)) { $0 + $1.amount }
        guard let resolvedTotal = total ?? (itemsSum.isPositive ? itemsSum : nil), resolvedTotal.isPositive else { return nil }
        if !items.isEmpty && itemsSum != resolvedTotal {
            // The lines don't add up, so at least one was probably misread.
            items = items.map { item in
                var item = item
                item.confidence = 0.5
                return item
            }
        }

        return Receipt(
            id: UUID(),
            store: storeName(in: lines) ?? "",
            date: date(in: lines, now: now) ?? now,
            total: resolvedTotal,
            items: items
        )
    }

    // MARK: Amounts

    /// The amount printed at the end of a line (optionally followed by a tax letter) and the text before it.
    func trailingAmount(in line: String, currencyCode: String) -> (prefix: String, amount: Money)? {
        let pattern = #/(?<amount>[-−]?\s?\d{1,3}(?:[  ]\d{3})+[.,]\d{2}|[-−]?\s?\d+[.,]\d{2})\s*(?:PLN|ZŁ|zł|EUR|€|\$)?\s*(?:[A-Ga-g]|\*)?\s*$/#
        guard let match = line.firstMatch(of: pattern),
              let amount = Money(parsing: String(match.output.amount), currencyCode: currencyCode)
        else { return nil }
        return (String(line[..<match.range.lowerBound]), amount)
    }

    private func cleanName(_ text: String) -> String {
        // Drop quantity × unit price segments like "2 x 3,79" or "1,000 * 5,49".
        let quantity = #/\d+(?:[.,]\d+)?\s*(?:szt\.?\s*)?[x×*]\s*[-−]?\d+[.,]\d{2}/#
        return text
            .replacing(quantity, with: "")
            .trimmingCharacters(in: .whitespaces.union(.punctuationCharacters))
    }

    // MARK: Metadata

    private func isTotalLine(_ line: String) -> Bool {
        containsAny(line, Self.totalKeywords) && !containsAny(line, Self.notTotalKeywords)
    }

    private func storeName(in lines: [String]) -> String? {
        lines.prefix(5)
            .first { line in
                line.filter(\.isLetter).count >= 3
                    && !containsAny(line, Self.headerNoise)
                    && trailingAmount(in: line, currencyCode: defaultCurrencyCode) == nil
            }
            .map { $0.localizedCapitalized }
    }

    private func date(in lines: [String], now: Date) -> Date? {
        let yearFirst = #/(?<year>20\d{2})[-./](?<month>\d{1,2})[-./](?<day>\d{1,2})/#
        let dayFirst = #/(?<day>\d{1,2})[-./](?<month>\d{1,2})[-./](?<year>20\d{2})/#
        for line in lines {
            let parts: (Substring, Substring, Substring)?
            if let match = line.firstMatch(of: yearFirst) {
                parts = (match.output.year, match.output.month, match.output.day)
            } else if let match = line.firstMatch(of: dayFirst) {
                parts = (match.output.year, match.output.month, match.output.day)
            } else {
                parts = nil
            }
            guard let (year, month, day) = parts,
                  let date = calendar.date(from: DateComponents(timeZone: calendar.timeZone, year: Int(year), month: Int(month), day: Int(day), hour: 12)),
                  calendar.component(.month, from: date) == Int(month),
                  date <= now.addingTimeInterval(86_400)
            else { continue }
            return date
        }
        return nil
    }

    private func detectCurrency(in lines: [String]) -> String? {
        let text = lines.joined(separator: " ").uppercased()
        if text.contains("PLN") || text.contains("ZŁ") { return "PLN" }
        if text.contains("EUR") || text.contains("€") { return "EUR" }
        if text.contains("GBP") || text.contains("£") { return "GBP" }
        if text.contains("USD") || text.contains("$") { return "USD" }
        return nil
    }

    private func containsAny(_ line: String, _ keywords: [String]) -> Bool {
        let upper = line.uppercased()
        return keywords.contains { upper.contains($0) }
    }
}
