import Foundation

struct LoginApiRequest: Codable {
    let username: String
    let password: String
}

struct LoginApiResponse: Codable {
    let username: String
    let authToken: String
    let authTokenTTL: Int
    let refreshToken: String
    let refreshTokenTTL: Int
}

enum LoginAPI {
    enum LoginError: Error, LocalizedError {
        case invalidCredentials
        case invalidResponse
        case server(Int)

        var errorDescription: String? {
            switch self {
            case .invalidCredentials: return "Invalid username or password."
            case .invalidResponse: return "Unexpected response from server."
            case .server(let code): return "Server error (\(code))."
            }
        }
    }

    static func login(username: String, password: String) async throws -> LoginApiResponse {
        var request = URLRequest(url: AppConstants.baseURL.appendingPathComponent("auth/login"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(
            LoginApiRequest(username: username, password: password))

        // Net.session stores Set-Cookie (refreshToken) automatically
        let (data, response) = try await Net.session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw LoginError.invalidResponse }

        switch http.statusCode {
        case 200...299:
            let body = try JSONDecoder().decode(CommonApiResponse<LoginApiResponse>.self, from: data)
            guard body.success else { throw LoginError.invalidResponse }
            return body.data
        case 400, 401, 403:
            throw LoginError.invalidCredentials
        default:
            throw LoginError.server(http.statusCode)
        }
    }
}
