import Foundation

struct HealthcheckResponse: Decodable {
    let status: String
    let initialized: Bool
}
