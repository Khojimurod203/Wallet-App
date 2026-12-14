import Foundation

enum TransactionMapper {
    static func transaction(from entity: TransactionEntity) -> Transaction? {
        guard let id = entity.id,
              let type = entity.typeRaw.flatMap(TransactionType.init(rawValue:)),
              let accountID = entity.accountID,
              let categoryID = entity.categoryID,
              let date = entity.date,
              let currencyCode = entity.currencyCode
        else { return nil }
        // The receipt is stored as JSON; a receipt that can't be decoded shouldn't hide the transaction.
        let receipt = entity.receiptData.flatMap { try? JSONDecoder().decode(Receipt.self, from: $0) }
        return Transaction(
            id: id,
            amount: Money(minorUnits: entity.amountMinor, currencyCode: currencyCode),
            type: type,
            accountID: accountID,
            categoryID: categoryID,
            date: date,
            note: entity.note ?? "",
            receipt: receipt
        )
    }

    static func apply(_ transaction: Transaction, to entity: TransactionEntity) throws {
        entity.id = transaction.id
        entity.amountMinor = transaction.amount.minorUnits
        entity.currencyCode = transaction.amount.currencyCode
        entity.typeRaw = transaction.type.rawValue
        entity.accountID = transaction.accountID
        entity.categoryID = transaction.categoryID
        entity.date = transaction.date
        entity.note = transaction.note
        entity.receiptData = try transaction.receipt.map { try JSONEncoder().encode($0) }
    }
}
