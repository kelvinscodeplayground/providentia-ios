import SwiftUI

@main struct MyApp: App {
    @State private var authUserStore = AuthUserStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(authUserStore)
        }
    }
}
