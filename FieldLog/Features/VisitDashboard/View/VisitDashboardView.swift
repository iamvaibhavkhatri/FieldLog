import SwiftUI

struct VisitDashboardView: View {
    @Environment(\.scenePhase) private var phase
    @State private var expandedDays: Set<Date> = []
    @Bindable var model: VisitDashboardViewModel
    let logVisit: () -> Void

    var body: some View {
        NavigationStack {
            List {
                if let title = model.offlineTitle {
                    HStack(spacing: 12) {
                        Image(systemName: "wifi.slash").foregroundStyle(.orange)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(title).font(.subheadline.weight(.semibold))
                            Text("Saved locally. Sync resumes when online.")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                    .listRowInsets(EdgeInsets(top: 14, leading: 16, bottom: 14, trailing: 16))
                    .listRowBackground(Color.orange.opacity(0.12))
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
                        .foregroundStyle(.white)
                        .frame(maxWidth: 440, minHeight: 54)
                        .background(Color(red: 0.06, green: 0.34, blue: 0.82).gradient, in: Capsule())
                        .contentShape(Capsule())
                        .shadow(color: .blue.opacity(0.22), radius: 10, y: 5)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 24)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background {
                    LinearGradient(colors: [.clear, Color(.systemGroupedBackground)],
                                   startPoint: .top, endPoint: .bottom)
                        .ignoresSafeArea(edges: .bottom)
                        .allowsHitTesting(false)
                }
            }
            .navigationTitle("Visits")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Toggle("Simulate Offline", isOn: $model.simulateOffline)
                    } label: {
                        Label("Sync options", systemImage: "ellipsis")
                    }
                }
            }
            .refreshable { model.refresh() }
            .onChange(of: model.sync.revision) { model.reload() }
            .onChange(of: phase, initial: true) {
                if phase == .active { model.activate() }
                if phase == .background { model.deactivate() }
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
            HStack(alignment: .top, spacing: 4) {
                metric("Visits", counts.total)
                Divider().overlay(.white.opacity(0.25))
                metric("Synced", counts.synced)
                Divider().overlay(.white.opacity(0.25))
                metric("Pending", counts.pending)
            }
        }
        .padding(.vertical, 18)
        .padding(.horizontal, 16)
        .foregroundStyle(.white)
        .background(LinearGradient(colors: [Color(red: 0.08, green: 0.24, blue: 0.59),
                                            Color(red: 0.13, green: 0.36, blue: 0.73)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 20))
    }

    private func metric(_ title: String, _ count: Int) -> some View {
        VStack(spacing: 3) {
            Text(count, format: .number).font(.title.bold())
            Text(title).font(.caption)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
