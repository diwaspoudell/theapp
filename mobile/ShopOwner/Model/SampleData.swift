import Foundation

/// Clearly sample data. Names/jobs/prices are illustrative, not real customers.
enum SampleData {
    struct Bundle {
        var today: [Job]
        var approvals: [ApprovalRequest]
        var grow: [GrowBatch]
        var weekly: String
    }

    static func make(for config: BusinessConfig) -> Bundle {
        switch config.id {
        case "savior-plumbing": return plumbing(config)
        case "lungu-law": return law(config)
        default: return hvac(config)
        }
    }

    private static func hvac(_ c: BusinessConfig) -> Bundle {
        let maria = Job(customerName: "Maria R.", city: "Dublin", serviceName: "No cooling / no heat check",
                        windowLabel: "Sun 8–10am", dayOffset: 0, startMinute: 480, problem: "No cooling, house at 84°",
                        source: "Maps booking", paymentMode: .freeCheck)
        var warranty = Job(customerName: "James T.", city: "Fremont", serviceName: "Furnace repair",
                           windowLabel: "Sun 10am–12pm", dayOffset: 0, startMinute: 600, problem: "Furnace short-cycling",
                           source: "Warranty dispatch", paymentMode: .homeWarranty,
                           warrantyCompany: "Home warranty co.", claimNumber: "CLM-0000",
                           authorization: .approved)
        warranty.diagnosis = "Ignition sensor fouled; flame rod reading low."
        warranty.quoteOptions = [
            .init(title: "Clean + recalibrate sensor", detail: "Covered repair", price: 240, coveredByWarranty: true),
            .init(title: "Replace ignition assembly", detail: "Non-covered upgrade", price: 480),
        ]
        var plan = Job(customerName: "Priya S.", city: "Pleasanton", serviceName: "Maintenance tune-up",
                       windowLabel: "Sun 1–2pm", dayOffset: 0, startMinute: 780, problem: "Spring tune-up, plan member",
                       source: "Recall text", paymentMode: .maintenancePlan)
        plan.diagnosis = "Filter due, capacitor within spec."
        let approvals = [
            ApprovalRequest(job: Job(customerName: "Dan K.", city: "San Ramon", serviceName: "No cooling / no heat check",
                                     windowLabel: "Mon 8–10am", dayOffset: 1, startMinute: 480, problem: "AC blowing warm",
                                     source: "Missed-call text-back", paymentMode: .freeCheck),
                            urgency: "Tomorrow", receivedLabel: "Sat 9:42pm · after hours"),
            ApprovalRequest(job: Job(customerName: "Lee W.", city: "Dublin", serviceName: "System replacement estimate",
                                     windowLabel: "Mon 4–5pm", dayOffset: 1, startMinute: 960, problem: "18-year-old system, wants options",
                                     source: "Website", paymentMode: .freeCheck),
                            urgency: "This week", receivedLabel: "Sat 10:15pm · after hours"),
        ]
        return Bundle(today: [maria, warranty, plan], approvals: approvals, grow: [
            .init(title: "Unsold estimates", detail: "Day 1/3/7/14 follow-up, stops on reply", count: 6),
            .init(title: "Maintenance recall", detail: "Due this month, pre-book window included", count: 23),
            .init(title: "Review asks", detail: "Everyone from this week, no gating", count: 11),
            .init(title: "Dormant customers", detail: "No visit in 18+ months, consent-checked", count: 48),
        ], weekly: "11 jobs booked · 3 recovered after hours · 2 estimates closed from follow-up · est. $8,400")
    }

    private static func plumbing(_ c: BusinessConfig) -> Bundle {
        let today = [
            Job(customerName: "Ana M.", city: "Pleasanton", serviceName: "Leak check",
                windowLabel: "Today 9–11am", dayOffset: 0, startMinute: 540, problem: "Water stain under kitchen sink",
                source: "Maps booking", paymentMode: .freeCheck),
            Job(customerName: "Rob H.", city: "Dublin", serviceName: "Water heater service",
                windowLabel: "Today 1–3pm", dayOffset: 0, startMinute: 780, problem: "Pilot keeps going out",
                source: "Warranty dispatch", paymentMode: .homeWarranty,
                warrantyCompany: "Home warranty co.", claimNumber: "CLM-0000", authorization: .pending),
        ]
        let approvals = [
            ApprovalRequest(job: Job(customerName: "Kim J.", city: "Livermore", serviceName: "Drain cleaning",
                                     windowLabel: "Tomorrow 8–10am", dayOffset: 1, startMinute: 480, problem: "Slow main drain",
                                     source: "Missed-call text-back", paymentMode: .freeCheck),
                            urgency: "Tomorrow", receivedLabel: "8:12pm · after hours"),
        ]
        return Bundle(today: today, approvals: approvals, grow: [
            .init(title: "Unsold estimates", detail: "Water-heater quotes awaiting reply", count: 4),
            .init(title: "Review asks", detail: "Everyone from this week, no gating", count: 8),
            .init(title: "Dormant customers", detail: "No visit in 18+ months, consent-checked", count: 31),
        ], weekly: "9 visits booked · 2 recovered after hours · 1 estimate closed from follow-up")
    }

    private static func law(_ c: BusinessConfig) -> Bundle {
        let today = [
            Job(customerName: "Elena V.", city: "Pleasanton", serviceName: "Estate planning consult",
                windowLabel: "Today 2:00pm", dayOffset: 0, startMinute: 840, problem: "Married couple, Dublin home, no trust yet",
                source: "Webinar", paymentMode: .freeCheck),
            Job(customerName: "Mark D.", city: "San Ramon", serviceName: "Trust review",
                windowLabel: "Today 3:30pm", dayOffset: 0, startMinute: 930, problem: "Trust is 4 years old, new grandchild",
                source: "Past-client recall", paymentMode: .freeCheck),
        ]
        let approvals = [
            ApprovalRequest(job: Job(customerName: "Sofia L.", city: "Dublin", serviceName: "Estate planning consult",
                                     windowLabel: "Thu 4:00pm", dayOffset: 3, startMinute: 960, problem: "New baby, wants will + guardianship",
                                     source: "Class signup", paymentMode: .freeCheck),
                            urgency: "This week", receivedLabel: "9:05pm · after hours"),
        ]
        return Bundle(today: today, approvals: approvals, grow: [
            .init(title: "Unsigned engagement letters", detail: "Day 1/3/7/14 follow-up, stops on reply", count: 5),
            .init(title: "Past-client trust reviews", detail: "Plans 3+ years old", count: 27),
            .init(title: "Class attendees not booked", detail: "Webinar/class follow-up with consult windows", count: 14),
        ], weekly: "6 consults booked · 2 from webinar · 1 engagement signed from follow-up")
    }
}
