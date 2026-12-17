import SwiftUI

struct AppRootView: View {
    let dependencies: AppDependencies
    @State private var router = AppRouter()
    @State private var dashboard: VisitDashboardViewModel

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
        _dashboard = State(initialValue: VisitDashboardViewModel(repository: dependencies.repository))
    }

    var body: some View {
        VisitDashboardView(model: dashboard) {
            router.showingLogVisit = true
        }
        .sheet(isPresented: $router.showingLogVisit) {
            LogVisitView(repository: dependencies.repository) {
                router.showingLogVisit = false
                dashboard.reload()
            }
        }
    }
}
