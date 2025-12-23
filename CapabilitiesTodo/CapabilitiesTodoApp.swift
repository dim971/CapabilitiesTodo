import SwiftUI

@main
struct CapabilitiesTodoApp: App {
    var body: some Scene {
        WindowGroup {
            TodoView(api: .live)
        }
    }
}

#Preview {
    TodoView(api: .mock)
}
