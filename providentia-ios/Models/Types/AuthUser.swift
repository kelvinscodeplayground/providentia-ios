import Foundation
import Security

struct AuthUser: Codable, Equatable {
    var username: String
    var authToken: String
    var authTokenExpiry: Date
    var refreshToken: String
    var refreshTokenExpiry: Date

    // Build from the login/refresh response (TTL in seconds)
    init(
        username: String,
        authToken: String, authTokenTTL: Int,
        refreshToken: String, refreshTokenTTL: Int,
        now: Date = .now
    ) {
        self.username = username
        self.authToken = authToken
        self.authTokenExpiry = now.addingTimeInterval(TimeInterval(authTokenTTL))
        self.refreshToken = refreshToken
        self.refreshTokenExpiry = now.addingTimeInterval(TimeInterval(refreshTokenTTL))
    }

    // Small buffer so we refresh slightly before the token actually dies
    var isAuthTokenValid: Bool { authTokenExpiry > .now.addingTimeInterval(30) }
    var isRefreshTokenValid: Bool { refreshTokenExpiry > .now }
}
