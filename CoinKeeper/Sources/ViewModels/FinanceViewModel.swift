import Foundation
import SwiftUI
import Combine

class FinanceViewModel: ObservableObject {
    @Published var transactions: [Transaction] = []
    @Published var goals: [Goal] = []
    
    init() {
    }
    
    var totalBalance: Double {
        let income = transactions.filter { !$0.isExpense }.reduce(0) { $0 + $1.amount }
        let expense = transactions.filter { $0.isExpense }.reduce(0) { $0 + $1.amount }
        return income - expense
    }
    
    var recentTransactions: [Transaction] {
        Array(transactions.prefix(5))
    }
    
    var expensesByCategory: [(category: String, amount: Double)] {
        let expenses = transactions.filter { $0.isExpense }
        let grouped = Dictionary(grouping: expenses, by: { $0.category })
        return grouped.map { (key, value) in
            (category: key, amount: value.reduce(0) { $0 + $1.amount })
        }.sorted { $0.amount > $1.amount }
    }
    
    func addTransaction(title: String, amount: Double, isExpense: Bool, category: String) {
        let newOne = Transaction(title: title, amount: amount, date: Date(), isExpense: isExpense, category: category)
        transactions.insert(newOne, at: 0)
    }
    
    func deleteTransaction(at offsets: IndexSet) {
        transactions.remove(atOffsets: offsets)
    }
    
    func addGoal(title: String, targetAmount: Double, currentAmount: Double) {
        let newGoal = Goal(title: title, targetAmount: targetAmount, currentAmount: currentAmount)
        goals.append(newGoal)
    }
    
    func updateGoal(_ goal: Goal, title: String, targetAmount: Double, currentAmount: Double) {
        if let index = goals.firstIndex(where: { $0.id == goal.id }) {
            goals[index] = Goal(id: goal.id, title: title, targetAmount: targetAmount, currentAmount: currentAmount)
        }
    }
    
    func deleteGoal(at offsets: IndexSet) {
        goals.remove(atOffsets: offsets)
    }
}
