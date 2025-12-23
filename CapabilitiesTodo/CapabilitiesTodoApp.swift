import SwiftUI

@main
struct CapabilitiesTodoApp: App {
    var body: some Scene {
        WindowGroup {
            TodoAppView(api: .live)
        }
    }
}

#Preview {
    TodoAppView(api: .mock)
}
