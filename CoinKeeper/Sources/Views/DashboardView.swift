import SwiftUI

struct DashboardView: View {
    @ObservedObject var viewModel: FinanceViewModel
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    BalanceCard(balance: viewModel.totalBalance)
                    
                    HStack {
                        Text("Recent Activity")
                            .font(.headline)
                        Spacer()
                    }
                    .padding(.horizontal)
                    
                    if viewModel.recentTransactions.isEmpty {
                        Text("No recent activity")
                            .foregroundColor(.secondary)
                            .padding()
                    } else {
                        ForEach(viewModel.recentTransactions) { transaction in
                            TransactionRow(transaction: transaction)
                        }
                    }
                }
                .padding(.top)
            }
            .navigationTitle("Dashboard")
        }
    }
}

struct BalanceCard: View {
    let balance: Double
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.blue)
                .shadow(radius: 5)
            
            VStack(alignment: .leading) {
                Text("Total Balance")
                    .foregroundColor(.white.opacity(0.8))
                    .font(.subheadline)
                Text("$\(String(format: "%.2f", balance))")
                    .foregroundColor(.white)
                    .font(.system(size: 34, weight: .bold))
            }
            .padding()
        }
        .frame(height: 120)
        .padding(.horizontal)
    }
}

struct TransactionRow: View {
    let transaction: Transaction
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(transaction.title)
                    .font(.body)
                    .fontWeight(.medium)
                Text(transaction.category)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Text((transaction.isExpense ? "-" : "+") + "$\(String(format: "%.2f", transaction.amount))")
                .foregroundColor(transaction.isExpense ? .red : .green)
                .fontWeight(.bold)
        }
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(12)
        .padding(.horizontal)
    }
}

