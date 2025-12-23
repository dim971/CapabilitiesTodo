import SwiftUI

@main
struct CapabilitiesTodoApp: App {
    var body: some Scene {
        WindowGroup {
            TodoView(env: .live)
        }
    }
}

#Preview {
    TodoView(env: .mock)
}
