import SwiftUI

struct ShoppingListView: View {
    @Environment(ShoppingViewModel.self) private var viewModel
    @State private var showAddSheet = false

    var body: some View {
        @Bindable var vm = viewModel

        NavigationStack {
            Group {
                switch viewModel.viewState {
                case .loading:
                    ProgressView()
                case .empty:
                    ViewStateView(
                        state: .empty,
                        emptyAnimationName: "shopping",
                        emptyTitle: "Список пуст",
                        emptySubtitle: "Добавьте первый товар для покупки"
                    )
                case .content:
                    listContent
                case .error(let message):
                    ViewStateView(
                        state: .error(message),
                        emptyAnimationName: "shopping",
                        emptyTitle: "Ошибка",
                        emptySubtitle: message
                    )
                }
            }
            .navigationTitle("Покупки")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $vm.searchText, placement: .navigationBarDrawer, prompt: "Поиск по названию или магазину")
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
                NavigationStack {
                    AddEditItemView(isPresentedAsSheet: true)
                        .environment(viewModel)
                }
            }
            .onAppear { viewModel.load() }
            .onDisappear { viewModel.cancelLoad() }
        }
    }

    @ViewBuilder
    private var listContent: some View {
        List {
            Section {
                ForEach(viewModel.filteredItems, id: \.id) { item in
                    NavigationLink {
                        AddEditItemView(item: item)
                            .environment(viewModel)
                    } label: {
                        ShoppingRowView(item: item) {
                            Task { await viewModel.togglePurchased(item) }
                        }
                    }
                }
                .onDelete { indexSet in
                    for index in indexSet {
                        let item = viewModel.filteredItems[index]
                        Task { await viewModel.delete(item) }
                    }
                }
            }

            Section {
                HStack {
                    Text("Итого к покупке")
                        .fontWeight(.semibold)
                    Spacer()
                    Text("\(Int(viewModel.unpurchasedCost)) ₽")
                        .fontWeight(.bold)
                        .foregroundStyle(.green)
                }
                HStack {
                    Text("Общая сумма")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(Int(viewModel.totalCost)) ₽")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}
