import Foundation

// GET: /stats/overview
struct OverviewApiResponse: Codable {
    var free: Int
    var paid: Int
    var total: Int
    var monthlyAvg: Int
    var linearAvg: Int
    var pullCount: Int
}
