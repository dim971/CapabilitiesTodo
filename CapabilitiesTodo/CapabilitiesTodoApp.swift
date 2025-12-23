import SwiftUI

@main
struct CapabilitiesTodoApp: App {
    var body: some Scene {
        WindowGroup {
            TodoView()
                .environment(\.appEnvironment, .live)
        }
    }
}

#Preview {
    TodoView()
        .environment(\.appEnvironment, .mock)
}
