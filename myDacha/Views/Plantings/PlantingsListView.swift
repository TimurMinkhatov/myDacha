import SwiftUI

struct PlantingsListView: View {
    @Environment(PlantingsViewModel.self) private var viewModel
    @State private var showAddSheet = false

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.viewState {
                case .loading:
                    ViewStateView(state: .loading)
                case .error(let message):
                    ViewStateView(
                        state: .error(message),
                        retryAction: { viewModel.load() }
                    )
                case .empty:
                    List {
                        tipSection
                    }
                    .listStyle(.insetGrouped)
                    .overlay(alignment: .center) {
                        ViewStateView(
                            state: .empty,
                            emptyAnimationName: "garden_empty",
                            emptyTitle: "Посадок пока нет",
                            emptySubtitle: "Добавьте первую культуру на ваш участок"
                        )
                    }
                case .content:
                    contentView
                }
            }
            .navigationTitle("Посадки")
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
                AddEditPlantingView()
                    .environment(viewModel)
            }
            .onAppear {
                viewModel.load()
            }
            .onDisappear {
                viewModel.cancelLoad()
            }
        }
    }

    @ViewBuilder
    private var tipSection: some View {
        if let tip = viewModel.currentTip {
            Section {
                SeasonTipBannerView(tip: tip)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }
        }
    }

    private var contentView: some View {
        List {
            tipSection

            if !viewModel.zones.isEmpty {
                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            FilterChip(title: "Все", isSelected: viewModel.selectedZone.isEmpty) {
                                viewModel.selectedZone = ""
                            }
                            ForEach(viewModel.zones, id: \.self) { zone in
                                FilterChip(title: zone, isSelected: viewModel.selectedZone == zone) {
                                    viewModel.selectedZone = zone
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
            }

            Section {
                ForEach(viewModel.filteredPlantings, id: \.id) { planting in
                    NavigationLink {
                        PlantingDetailView(planting: planting)
                    } label: {
                        PlantingRowView(planting: planting)
                    }
                }
                .onDelete { indexSet in
                    for index in indexSet {
                        let planting = viewModel.filteredPlantings[index]
                        Task { await viewModel.delete(planting) }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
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
