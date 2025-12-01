import SwiftUI

struct MainTabView: View {
    @StateObject private var financeViewModel = FinanceViewModel()
    @ObservedObject var themeManager: ThemeManager
    
    var body: some View {
        TabView {
            DashboardView(viewModel: financeViewModel)
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
            
            TransactionsView(viewModel: financeViewModel)
                .tabItem {
                    Image(systemName: "list.bullet.rectangle")
                    Text("Activity")
                }
            
            GoalsView(viewModel: financeViewModel)
                .tabItem {
                    Image(systemName: "target")
                    Text("Goals")
                }
            
            InsightsView(viewModel: financeViewModel)
                .tabItem {
                    Image(systemName: "chart.pie.fill")
                    Text("Insights")
                }
            
            SettingsView(themeManager: themeManager)
                .tabItem {
                    Image(systemName: "gearshape.fill")
                    Text("Settings")
                }
        }
    }
}
