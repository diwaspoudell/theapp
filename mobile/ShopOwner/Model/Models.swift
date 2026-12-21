import Foundation

/// How this job gets paid. The seamless rule: nothing is paid to begin with unless the
/// business configures otherwise. Diagnosis first, quote second, payment on approval.
enum PaymentMode: String, CaseIterable, Identifiable {
    case freeCheck = "Free check"
    case homeWarranty = "Home warranty"
    case maintenancePlan = "Maintenance plan"
    var id: String { rawValue }
}

enum AuthorizationState: String {
    case notNeeded = "No authorization needed"
    case pending = "Authorization requested"
    case approved = "Authorized"
    case denied = "Authorization denied"
}

struct Job: Identifiable, Equatable {
    var id = UUID()
    var customerName: String
    var city: String
    var serviceName: String
    var windowLabel: String        // "Sun 8–10am"
    var problem: String            // "No cooling, house at 84°"
    var source: String             // "Maps booking", "Missed-call text-back", "Warranty dispatch", "Webinar"
    var paymentMode: PaymentMode
    var warrantyCompany: String? = nil
    var claimNumber: String? = nil
    var authorization: AuthorizationState = .notNeeded
    var diagnosis: String? = nil
    var quoteOptions: [QuoteOption] = []
    var approvedOptionID: UUID? = nil
    var paid: Bool = false
    var done: Bool = false

    /// What the customer owes at the door today. Free check and plan = $0.
    /// Warranty = trade service fee only; the rest is billed to the warranty company
    /// for covered items once authorized.
    func dueToday(config: BusinessConfig) -> Int {
        switch paymentMode {
        case .freeCheck, .maintenancePlan: return 0
        case .homeWarranty: return config.warrantyTradeFee
        }
    }
}

struct QuoteOption: Identifiable, Equatable {
    var id = UUID()
    var title: String
    var detail: String
    var price: Int                 // dollars
    var coveredByWarranty: Bool = false
}

/// A new booking request waiting on the owner's one tap.
struct ApprovalRequest: Identifiable, Equatable {
    var id = UUID()
    var job: Job
    var urgency: String            // "Tonight", "Tomorrow", "This week"
    var receivedLabel: String      // "Sat 9:42pm · after hours"
}

struct GrowBatch: Identifiable, Equatable {
    var id = UUID()
    var title: String
    var detail: String
    var count: Int
    var sent: Bool = false
}
