import Foundation

final class AppContainer {
    let accountRepository: any AccountRepository
    let transactionRepository: any TransactionRepository
    let budgetRepository: any BudgetRepository

    init(
        accountRepository: any AccountRepository = CoreDataAccountRepository(),
        transactionRepository: any TransactionRepository = CoreDataTransactionRepository(),
        budgetRepository: any BudgetRepository = CoreDataBudgetRepository()
    ) {
        self.accountRepository = accountRepository
        self.transactionRepository = transactionRepository
        self.budgetRepository = budgetRepository
    }
}
