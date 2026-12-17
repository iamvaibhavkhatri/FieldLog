import SwiftUI

@main
struct FieldLogApp: App {
    private let dependencies = try? AppDependencies()

    var body: some Scene {
        WindowGroup {
            if let dependencies {
                VisitDashboardView(dependencies: dependencies)
            } else {
                ContentUnavailableView("Storage unavailable", systemImage: "externaldrive.badge.exclamationmark",
                                       description: Text("Check available space and reopen FieldLog."))
            }
        }
    }
}
