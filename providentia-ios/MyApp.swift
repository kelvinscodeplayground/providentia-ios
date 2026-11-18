import SwiftUI

@main struct MyApp: App {
    @State private var authUserStore: AuthUserStore

    init() {
        let store = AuthUserStore()
        _authUserStore = State(initialValue: store)
        // On 401, clear the session; ContentView reacts to isLoggedIn and shows login.
        Net.onUnauthorized = { Task { await store.logout() } }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(authUserStore)
        }
    }
}
