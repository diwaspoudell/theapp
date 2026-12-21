import SwiftUI

/// Everything that changes per business lives here. The app screens never hard-code a trade,
/// a service, a price, or a word like "job" vs "consult" — they read it from the config.
/// White-label = a new BusinessConfig, not new code. In production this is loaded from the
/// backend per shop; in v1 the three sample configs below prove the switch in-app.
struct BusinessConfig: Identifiable, Equatable {
    var id: String
    var businessName: String
    var trade: String
    var city: String
    var phone: String
    var hoursLine: String
    /// Vocabulary: what one unit of work is called.
    var jobNoun: String          // "job", "visit", "consult"
    var customerNoun: String     // "customer", "client"
    var services: [Service]
    /// Free diagnostic check: fee shown up front, waived when the repair is approved.
    /// Nothing is paid to begin with.
    var diagnosticFee: Int       // dollars
    var diagnosticWaivedWithRepair: Bool
    /// Home-warranty branch (HVAC/plumbing/appliance): trade service fee due at the visit,
    /// authorization from the warranty company, covered vs non-covered split on the quote.
    var supportsHomeWarranty: Bool
    var warrantyTradeFee: Int    // dollars, typical
    /// Maintenance-plan members: visit included, no fee.
    var supportsMaintenancePlan: Bool
    var accent: Color

    struct Service: Identifiable, Equatable {
        var id: String { name }
        var name: String
        var durationMinutes: Int
        var note: String
    }

    static func == (lhs: BusinessConfig, rhs: BusinessConfig) -> Bool { lhs.id == rhs.id }
}

extension BusinessConfig {
    static let giantHVAC = BusinessConfig(
        id: "giant-hvac",
        businessName: "Giant HVAC",
        trade: "HVAC",
        city: "Fremont",
        phone: "(510) 624-4268",
        hoursLine: "Mon–Fri 8–5 · Sat 9–1 · Sun closed",
        jobNoun: "job",
        customerNoun: "customer",
        services: [
            .init(name: "No cooling / no heat check", durationMinutes: 60, note: "Free check, fee waived with repair"),
            .init(name: "AC repair", durationMinutes: 90, note: "Quote after diagnosis"),
            .init(name: "Furnace repair", durationMinutes: 90, note: "Quote after diagnosis"),
            .init(name: "Maintenance tune-up", durationMinutes: 60, note: "Included for plan members"),
            .init(name: "System replacement estimate", durationMinutes: 60, note: "Free in-home estimate"),
        ],
        diagnosticFee: 89,
        diagnosticWaivedWithRepair: true,
        supportsHomeWarranty: true,
        warrantyTradeFee: 85,
        supportsMaintenancePlan: true,
        accent: .orange
    )

    static let saviorPlumbing = BusinessConfig(
        id: "savior-plumbing",
        businessName: "Savior Plumbing",
        trade: "Plumbing",
        city: "Pleasanton",
        phone: "(925) 475-0035",
        hoursLine: "Mon–Fri 7:30–4:30 · after-hours by appointment",
        jobNoun: "visit",
        customerNoun: "customer",
        services: [
            .init(name: "Leak check", durationMinutes: 60, note: "Free check, fee waived with repair"),
            .init(name: "Drain cleaning", durationMinutes: 60, note: "Flat price quoted on site"),
            .init(name: "Water heater service", durationMinutes: 90, note: "Quote after diagnosis"),
            .init(name: "Emergency plumbing", durationMinutes: 90, note: "Same-day when possible"),
        ],
        diagnosticFee: 79,
        diagnosticWaivedWithRepair: true,
        supportsHomeWarranty: true,
        warrantyTradeFee: 85,
        supportsMaintenancePlan: false,
        accent: .blue
    )

    static let lunguLaw = BusinessConfig(
        id: "lungu-law",
        businessName: "Law Offices of Daniela Lungu",
        trade: "Estate law",
        city: "Pleasanton",
        phone: "(925) 558-2710",
        hoursLine: "By appointment",
        jobNoun: "consult",
        customerNoun: "client",
        services: [
            .init(name: "Estate planning consult", durationMinutes: 45, note: "Complimentary first consult"),
            .init(name: "Trust review", durationMinutes: 45, note: "For existing clients"),
            .init(name: "Class / webinar seat", durationMinutes: 60, note: "Free presentation"),
        ],
        diagnosticFee: 0,
        diagnosticWaivedWithRepair: false,
        supportsHomeWarranty: false,
        warrantyTradeFee: 0,
        supportsMaintenancePlan: false,
        accent: .purple
    )

    static let all: [BusinessConfig] = [.giantHVAC, .saviorPlumbing, .lunguLaw]
}
