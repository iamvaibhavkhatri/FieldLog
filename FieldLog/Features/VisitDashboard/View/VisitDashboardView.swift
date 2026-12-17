import SwiftUI

struct VisitDashboardView: View {
    @Environment(\.scenePhase) private var phase
    @Bindable var model: VisitDashboardViewModel
    let logVisit: () -> Void

    var body: some View {
        NavigationStack {
            List {
                if model.isOffline {
                    Label("Simulated offline. Visits are saved here and will sync when back online.",
                          systemImage: "wifi.slash")
                        .font(.subheadline)
                        .listRowBackground(Color.orange.opacity(0.14))
                } else if model.sync.storageError {
                    Button("Sync couldn’t access storage. Retry") { model.refresh() }
                }
                if model.loadFailed {
                    Button("Couldn’t load visits. Try again") { model.reload() }
                } else if model.visits.isEmpty {
                    ContentUnavailableView("No visits yet", systemImage: "storefront",
                                           description: Text("Your visits will appear here as you log them."))
                        .listRowBackground(Color.clear)
                } else {
                    summary
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                    Section("Visit log") {
                        ForEach(model.visits) { visit in
                            VisitRowView(visit: visit, uploading: model.sync.uploadingID == visit.id)
                        }
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button(action: logVisit) {
                    Label("Log visit", systemImage: "plus")
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 32)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(.bar)
            }
            .navigationTitle("Today’s visits")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Toggle("Simulate Offline", isOn: $model.isOffline)
                    } label: {
                        Label("Sync options", systemImage: "ellipsis")
                    }
                }
            }
            .refreshable { model.refresh() }
            .onChange(of: model.sync.revision) { model.reload() }
            .onChange(of: phase, initial: true) {
                if phase == .active { model.refresh() }
                if phase == .background { model.sync.pause() }
            }
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
                model.reload()
            }
        }
    }

    private var summary: some View {
        let counts = VisitSummary(visits: model.visits)
        return VStack(alignment: .leading, spacing: 16) {
            Label(model.date.formatted(.dateTime.weekday(.wide).day().month(.wide)), systemImage: "calendar")
                .font(.subheadline.weight(.medium))
            HStack(alignment: .top, spacing: 12) {
                metric("Visits", counts.total)
                metric("Synced", counts.synced)
                metric("Pending", counts.pending)
            }
        }
        .padding(20)
        .foregroundStyle(.white)
        .background(LinearGradient(colors: [Color(red: 0.08, green: 0.24, blue: 0.59),
                                            Color(red: 0.13, green: 0.36, blue: 0.73)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 20))
    }

    private func metric(_ title: String, _ count: Int) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(count, format: .number).font(.title.bold())
            Text(title).font(.caption)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
