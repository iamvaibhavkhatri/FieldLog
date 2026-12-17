import SwiftUI

@main
struct FieldLogApp: App {
    var body: some Scene {
        WindowGroup {
            ContentUnavailableView("No visits today", systemImage: "storefront")
        }
    }
}
