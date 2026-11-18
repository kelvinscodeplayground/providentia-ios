import Foundation

struct CommonApiResponse<T>: Decodable where T: Decodable {
    let success: Bool
    let data: T
}
