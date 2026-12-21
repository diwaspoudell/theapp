import ActivityKit
import Foundation

/// Live Activity: next job on the lock screen / Dynamic Island.
/// Shared by the app and the widget extension (same pattern as Trippy's Shared/).
struct DaySheetAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var nextWindow: String
        var nextCustomer: String
        var jobsLeft: Int
        var waitingApprovals: Int
    }
    var businessName: String
}

extension DaySheetAttributes.ContentState {
    static let sample = DaySheetAttributes.ContentState(
        nextWindow: "Sun 8–10am", nextCustomer: "Maria R. — no cooling",
        jobsLeft: 3, waitingApprovals: 2)
}
