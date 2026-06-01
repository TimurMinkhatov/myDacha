import SwiftUI

struct TasksView: View {
    @Environment(TasksViewModel.self) private var viewModel
    @State private var showAddSheet = false
    @State private var taskToEdit: DachaTask?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                seasonFilterBar

                taskSection
            }
            .navigationTitle("Задачи")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddEditTaskView(initialDate: Date())
                    .environment(viewModel)
            }
            .sheet(item: $taskToEdit) { task in
                AddEditTaskView(task: task)
                    .environment(viewModel)
            }
            .onAppear { viewModel.load() }
            .onDisappear { viewModel.cancelLoad() }
        }
    }

    private var seasonFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                FilterChip(title: "Все", isSelected: viewModel.selectedSeason == nil) {
                    viewModel.selectedSeason = nil
                }
                ForEach(Season.allCases, id: \.self) { season in
                    FilterChip(title: season.rawValue, isSelected: viewModel.selectedSeason == season) {
                        viewModel.selectedSeason = season
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var taskSection: some View {
        if viewModel.filteredTasks.isEmpty {
            ViewStateView(
                state: .empty,
                emptyAnimationName: "tasks_empty",
                emptyTitle: "Нет задач",
                emptySubtitle: "Добавьте первую задачу"
            )
        } else {
            TasksTableRepresentable(
                tasks: viewModel.filteredTasks,
                version: viewModel.version,
                onToggle: { task in
                    Task { await viewModel.toggleCompletion(task) }
                },
                onDelete: { task in
                    Task { await viewModel.delete(task) }
                },
                onTap: { task in
                    taskToEdit = task
                }
            )
        }
    }
}

private struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.green : Color(.systemGray5))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
