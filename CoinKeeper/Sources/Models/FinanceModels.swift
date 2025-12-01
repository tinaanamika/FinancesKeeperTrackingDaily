import SwiftUI
import Combine

enum AppTheme: String, CaseIterable, Identifiable {
    case system
    case light
    case dark
    
    var id: String { self.rawValue }
    
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

class ThemeManager: ObservableObject {
    @Published var currentTheme: AppTheme = .system {
        didSet {
            UserDefaults.standard.set(currentTheme.rawValue, forKey: "selected_theme")
        }
    }
    
    init() {
        if let saved = UserDefaults.standard.string(forKey: "selected_theme"),
           let theme = AppTheme(rawValue: saved) {
            self.currentTheme = theme
        }
    }
}

struct Transaction: Identifiable {
    let id = UUID()
    let title: String
    let amount: Double
    let date: Date
    let isExpense: Bool
    let category: String
}

struct Goal: Identifiable {
    let id: UUID
    let title: String
    let targetAmount: Double
    let currentAmount: Double
    
    init(id: UUID = UUID(), title: String, targetAmount: Double, currentAmount: Double) {
        self.id = id
        self.title = title
        self.targetAmount = targetAmount
        self.currentAmount = currentAmount
    }
}
