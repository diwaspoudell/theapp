import Foundation

/// The one real flow: missed call -> text -> booking -> owner approval.
/// Everything else in the app is still sample data; live bookings are labeled
/// LIVE and shown above the sample requests.
enum Backend {
    /// Placeholder deployment URL — change this one constant after deploying
    /// the backend (see README "Real flow" section).
    static let baseURL = URL(string: "https://theapp-diwas.vercel.app")!

    struct LiveBooking: Identifiable, Codable, Equatable {
        var id: String
        var name: String
        var phone: String
        var service: String
        var window: String
        var source: String
        var status: String      // pending | approved | declined
        var createdAt: String?
    }

    private struct ListResponse: Codable { var bookings: [LiveBooking] }

    static func fetchBookings() async throws -> [LiveBooking] {
        var request = URLRequest(url: baseURL.appendingPathComponent("api/bookings"))
        request.timeoutInterval = 10
        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(ListResponse.self, from: data).bookings
    }

    static func decide(_ booking: LiveBooking, approve: Bool) async throws {
        let action = approve ? "approve" : "decline"
        var request = URLRequest(url: baseURL
            .appendingPathComponent("api/bookings/\(booking.id)/\(action)"))
        request.httpMethod = "POST"
        request.timeoutInterval = 10
        let (_, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
    }
}
