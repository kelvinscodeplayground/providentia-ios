import Foundation

@Observable
final class AuthUserStore {
    private(set) var username: String?
    private(set) var isLoggedIn: Bool

    private let baseURL = AppConstants.baseURL

    init() {
        username = UserDefaults.standard.string(forKey: "username")
        isLoggedIn = Self.hasValidRefreshCookie(for: AppConstants.baseURL)
    }

    func didLogin(username: String) {  // call after a successful login request
        UserDefaults.standard.set(username, forKey: "username")
        self.username = username
        isLoggedIn = true
    }

    func logout() async {
        // Tell the server to clear/revoke, ignoring failures
        var req = URLRequest(url: baseURL.appendingPathComponent("auth/logout"))
        req.httpMethod = "POST"
        _ = try? await Net.session.data(for: req)

        // Make sure nothing is left locally
        print(HTTPCookieStorage.shared.cookies)
        HTTPCookieStorage.shared.cookies(for: baseURL)?.forEach {
            HTTPCookieStorage.shared.deleteCookie($0)
        }
        UserDefaults.standard.removeObject(forKey: "username")
        username = nil
        isLoggedIn = false
    }

    private static func hasValidRefreshCookie(for url: URL) -> Bool {
        let cookies = HTTPCookieStorage.shared.cookies(for: url) ?? []
        guard let refresh = cookies.first(where: { $0.name == "refreshToken" }) else {
            return false
        }  // your cookie name
        return refresh.expiresDate.map { $0 > .now } ?? true
    }
}
