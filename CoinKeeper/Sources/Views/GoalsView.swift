import SwiftUI

struct GoalsView: View {
    @ObservedObject var viewModel: FinanceViewModel
    @State private var showingAddGoal = false
    @State private var editingGoal: Goal?
    
    var body: some View {
        NavigationView {
            ScrollView {
                if viewModel.goals.isEmpty {
                    Text("No goals yet. Add one to start saving!")
                        .foregroundColor(.gray)
                        .padding(.top, 40)
                } else {
                    VStack(spacing: 16) {
                        ForEach(viewModel.goals) { goal in
                            GoalCard(goal: goal)
                                .onTapGesture {
                                    editingGoal = goal
                                }
                                .contextMenu {
                                    Button(role: .destructive) {
                                        if let index = viewModel.goals.firstIndex(where: { $0.id == goal.id }) {
                                            viewModel.deleteGoal(at: IndexSet(integer: index))
                                        }
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                    
                                    Button {
                                        editingGoal = goal
                                    } label: {
                                        Label("Edit", systemImage: "pencil")
                                    }
                                }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Goals")
            .toolbar {
                Button(action: { showingAddGoal = true }) {
                    Image(systemName: "plus")
                }
            }
            .sheet(isPresented: $showingAddGoal) {
                GoalFormView(viewModel: viewModel)
            }
            .sheet(item: $editingGoal) { goal in
                GoalFormView(viewModel: viewModel, goalToEdit: goal)
            }
        }
    }
}

struct GoalCard: View {
    let goal: Goal
    
    var progress: Double {
        guard goal.targetAmount > 0 else { return 0 }
        return min(max(goal.currentAmount / goal.targetAmount, 0), 1)
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text(goal.title)
                    .font(.headline)
                Spacer()
                Text("$\(Int(goal.currentAmount)) / $\(Int(goal.targetAmount))")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 10)
                    
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.green)
                        .frame(width: geometry.size.width * CGFloat(progress), height: 10)
                }
            }
            .frame(height: 10)
        }
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(12)
    }
}

struct GoalFormView: View {
    @ObservedObject var viewModel: FinanceViewModel
    @Environment(\.presentationMode) var presentationMode
    
    let goalToEdit: Goal?
    
    @State private var title = ""
    @State private var targetAmount = ""
    @State private var currentAmount = ""
    
    init(viewModel: FinanceViewModel, goalToEdit: Goal? = nil) {
        self.viewModel = viewModel
        self.goalToEdit = goalToEdit
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Goal Details")) {
                    TextField("Goal Title", text: $title)
                    TextField("Target Amount", text: $targetAmount)
                        .keyboardType(.decimalPad)
                    TextField("Current Saved", text: $currentAmount)
                        .keyboardType(.decimalPad)
                }
            }
            .navigationTitle(goalToEdit == nil ? "New Goal" : "Edit Goal")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let target = Double(targetAmount), !title.isEmpty {
                            let current = Double(currentAmount) ?? 0
                            
                            if let existingGoal = goalToEdit {
                                viewModel.updateGoal(existingGoal, title: title, targetAmount: target, currentAmount: current)
                            } else {
                                viewModel.addGoal(title: title, targetAmount: target, currentAmount: current)
                            }
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                    .disabled(title.isEmpty || targetAmount.isEmpty)
                }
            }
            .onAppear {
                if let goal = goalToEdit {
                    title = goal.title
                    targetAmount = String(format: "%.0f", goal.targetAmount)
                    currentAmount = String(format: "%.0f", goal.currentAmount)
                }
            }
        }
    }
}
