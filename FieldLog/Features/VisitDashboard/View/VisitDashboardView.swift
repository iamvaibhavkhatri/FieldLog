import SwiftUI

struct VisitDashboardView: View {
    @Environment(\.scenePhase) private var phase
    @State private var model: VisitDashboardViewModel

    init(dependencies: AppDependencies) {
        _model = State(initialValue: VisitDashboardViewModel(repository: dependencies.repository))
    }

    var body: some View {
        NavigationStack {
            List {
                if model.loadFailed {
                    Button("Couldn’t load visits. Try again") { model.reload() }
                } else {
                    ForEach(model.visits) { visit in
                        VisitRowView(visit: visit)
                    }
                }
            }
            .navigationTitle("Today’s visits")
            .refreshable { model.reload() }
            .onChange(of: phase, initial: true) {
                if phase == .active { model.reload() }
            }
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
                model.reload()
            }
        }
    }
}
