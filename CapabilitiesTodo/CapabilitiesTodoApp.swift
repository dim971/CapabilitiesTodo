import SwiftUI
import RootFeature
import Services

@main
struct CapabilitiesTodoApp: App {
    var body: some Scene {
        WindowGroup {
            RootView(env: .live)
        }
    }
}

#Preview {
    RootView(env: .mock)
}
