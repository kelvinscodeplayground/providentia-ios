import Foundation

enum AuthAPI {
    static let baseURL = AppConstants.baseURL.appendingPathComponent("auth")

    static func refresh() async throws {
        var request = URLRequest(url: baseURL.appendingPathComponent("refresh"))
        request.httpMethod = "POST"

        let (_, response) = try await Net.session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }

        switch http.statusCode {
        case 200...299: return  // new cookies already saved
        case 401, 403: throw APIError.unauthorized  // refresh cookie rejected or expired
        default: throw APIError.server(http.statusCode)
        }
    }

    enum APIError: Error { case invalidResponse, unauthorized, server(Int) }
}

actor RefreshCoordinator {
    private var inFlight: Task<Void, Error>?

    func refresh() async throws {
        if let inFlight { return try await inFlight.value }
        let task = Task { try await AuthAPI.refresh() }
        inFlight = task
        defer { inFlight = nil }
        try await task.value
    }
}

final class APIClient {
    private let coordinator = RefreshCoordinator()
    private let onSessionExpired: @MainActor () -> Void

    init(onSessionExpired: @escaping @MainActor () -> Void) {
        self.onSessionExpired = onSessionExpired
    }

    func send<T: Decodable>(_ request: URLRequest) async throws -> T {
        var (data, response) = try await Net.session.data(for: request)

        if (response as? HTTPURLResponse)?.statusCode == 401 {
            do {
                try await coordinator.refresh()
            } catch AuthAPI.APIError.unauthorized {
                await onSessionExpired()  // refresh cookie is dead, back to login
                throw AuthAPI.APIError.unauthorized
            }
            (data, response) = try await Net.session.data(for: request)  // retry once
        }

        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode)
        else { throw AuthAPI.APIError.invalidResponse }
        return try JSONDecoder().decode(T.self, from: data)
    }
}
