import Foundation

enum Net {
    static let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.httpCookieStorage = .shared
        config.httpCookieAcceptPolicy = .always
        config.httpShouldSetCookies = true
        return URLSession(configuration: config)
    }()

    /// Called on the main actor whenever a request gets 401. Set once at app start.
    @MainActor static var onUnauthorized: (() -> Void)?

    enum NetError: Error { case unauthorized }

    /// Use instead of `session.data(for:)` so 401 responses route the user to login.
    static func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        if http.statusCode == 401 {
            await MainActor.run { onUnauthorized?() }
            throw NetError.unauthorized
        }
        return (data, http)
    }
}
