import SwiftUI

struct VisitDashboardView: View {
    @Environment(\.scenePhase) private var phase
    @State private var expandedDays: Set<Date> = []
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
                } else {
                    Section {
                        summary
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    }
                    Section("Today") {
                        if model.log.today.visits.isEmpty {
                            Text("No visits yet today").foregroundStyle(.secondary)
                        }
                        rows(model.log.today.visits)
                    }
                    ForEach(model.log.history) { day in
                        Section {
                            DisclosureGroup(isExpanded: expansion(for: day.id)) {
                                rows(day.visits)
                            } label: {
                                HStack {
                                    Text(day.title).font(.subheadline.weight(.semibold))
                                    Spacer()
                                    Text(day.visits.count, format: .number)
                                        .font(.subheadline.monospacedDigit())
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }
                }
            }
            .listSectionSpacing(14)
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
            .navigationTitle("Visits")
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

    private func expansion(for date: Date) -> Binding<Bool> {
        Binding {
            expandedDays.contains(date)
        } set: { expanded in
            if expanded { expandedDays.insert(date) }
            else { expandedDays.remove(date) }
        }
    }

    private func rows(_ visits: [Visit]) -> some View {
        ForEach(visits) { visit in
            VisitRowView(visit: visit, uploading: model.sync.uploadingID == visit.id)
        }
    }

    private var summary: some View {
        let counts = VisitSummary(visits: model.log.today.visits)
        return VStack(alignment: .leading, spacing: 16) {
            Label(model.log.today.id.formatted(.dateTime.weekday(.wide).day().month(.wide)), systemImage: "calendar")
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
