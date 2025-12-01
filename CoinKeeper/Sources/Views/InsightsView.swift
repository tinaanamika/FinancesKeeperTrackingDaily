import SwiftUI
import Charts

struct InsightsView: View {
    @ObservedObject var viewModel: FinanceViewModel
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Spending by Category")
                        .font(.title2)
                        .bold()
                        .padding(.horizontal)
                    
                    if viewModel.expensesByCategory.isEmpty {
                        Text("No expense data available yet.")
                            .foregroundColor(.secondary)
                            .padding()
                    } else {
                        Chart(viewModel.expensesByCategory, id: \.category) { item in
                            BarMark(
                                x: .value("Category", item.category),
                                y: .value("Amount", item.amount)
                            )
                            .foregroundStyle(by: .value("Category", item.category))
                        }
                        .frame(height: 300)
                        .padding()
                        
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(viewModel.expensesByCategory, id: \.category) { item in
                                HStack {
                                    Text(item.category)
                                    Spacer()
                                    Text("$\(String(format: "%.2f", item.amount))")
                                        .bold()
                                }
                                .padding(.horizontal)
                                Divider()
                            }
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Insights")
        }
    }
}
