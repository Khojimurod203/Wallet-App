import Foundation

enum AccountMapper {
    static func account(from entity: AccountEntity) -> Account? {
        guard let id = entity.id,
              let name = entity.name,
              let kind = entity.kindRaw.flatMap(Account.Kind.init(rawValue:)),
              let currencyCode = entity.currencyCode
        else { return nil }
        return Account(
            id: id,
            name: name,
            kind: kind,
            openingBalance: Money(minorUnits: entity.openingBalanceMinor, currencyCode: currencyCode)
        )
    }

    static func apply(_ account: Account, to entity: AccountEntity) {
        entity.id = account.id
        entity.name = account.name
        entity.kindRaw = account.kind.rawValue
        entity.openingBalanceMinor = account.openingBalance.minorUnits
        entity.currencyCode = account.openingBalance.currencyCode
    }
}
