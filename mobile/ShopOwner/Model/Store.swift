import Foundation
import Observation

/// In-memory sample state for v1. Production replaces this with the thin backend
/// (telephony/SMS, scheduling, payments, consent ledger) — screens stay the same.
///
/// One shared instance: the app, in-app Ask commands, and Siri App Intents all
/// read and mutate `Store.shared`, so a Siri approval moves the same Approvals
/// badge the owner sees, in whichever business config is currently selected.
@Observable
final class Store {
    static let shared = Store()

    var config: BusinessConfig = .giantHVAC {
        didSet { loadSampleData() }
    }
    /// Every scheduled job, today and future. Views use the sorted slices below.
    var scheduledJobs: [Job] = []
    var approvals: [ApprovalRequest] = []
    var growBatches: [GrowBatch] = []
    var eventLog: [String] = []
    var weeklySummary: String = ""

    // MARK: - Live bookings (real backend; sample data below stays sample)

    var liveBookings: [Backend.LiveBooking] = []
    /// Shown in Approvals so offline/demo state is never mistaken for live.
    var liveStatus: String = "Live bookings not loaded yet"
    var livePending: [Backend.LiveBooking] { liveBookings.filter { $0.status == "pending" } }

    /// Fetch real bookings. Any failure leaves sample data untouched and says so.
    func refreshLive() async {
        do {
            liveBookings = try await Backend.fetchBookings()
            liveStatus = livePending.isEmpty
                ? "LIVE · connected, no requests waiting"
                : "LIVE · \(livePending.count) waiting"
        } catch {
            liveStatus = "Offline — showing sample requests only"
        }
    }

    func decideLive(_ booking: Backend.LiveBooking, approve: Bool) async {
        // Optimistic: remove from pending immediately, restore on failure.
        liveBookings.removeAll { $0.id == booking.id }
        do {
            try await Backend.decide(booking, approve: approve)
            eventLog.insert(
                "\(approve ? "Approved" : "Declined") LIVE \(booking.name) — \(booking.window), confirmation text sent by backend",
                at: 0)
            await refreshLive()
        } catch {
            liveBookings.insert(booking, at: 0)
            liveStatus = "Couldn't reach backend — decision not sent"
        }
    }

    init() { loadSampleData() }

    func loadSampleData() {
        let sample = SampleData.make(for: config)
        scheduledJobs = sample.today
        approvals = sample.approvals
        growBatches = sample.grow
        weeklySummary = sample.weekly
        eventLog = ["Sample data loaded for \(config.businessName)"]
    }

    // MARK: - Day sheet slices, always sorted by window

    private func sorted(_ jobs: [Job]) -> [Job] {
        jobs.sorted { ($0.dayOffset, $0.startMinute) < ($1.dayOffset, $1.startMinute) }
    }

    /// Jobs on today's day sheet only — a Monday approval never inflates today.
    var daySheetJobs: [Job] { sorted(scheduledJobs.filter { $0.dayOffset == 0 }) }
    /// Approved jobs for a future day.
    var comingUpJobs: [Job] { sorted(scheduledJobs.filter { $0.dayOffset > 0 }) }
    /// Everything scheduled, today first, each day in window order.
    var allJobsSorted: [Job] { sorted(scheduledJobs) }

    /// One tap: approve a request and it lands on the schedule — today if its
    /// window is today, otherwise under "Coming up".
    func approve(_ request: ApprovalRequest) {
        approvals.removeAll { $0.id == request.id }
        var job = request.job
        if request.receivedLabel.contains("after hours") {
            job.recoveredAfterHours = true
        }
        scheduledJobs.append(job)
        eventLog.insert("Approved \(job.customerName) — \(job.windowLabel), confirmation text sent", at: 0)
    }

    func decline(_ request: ApprovalRequest) {
        approvals.removeAll { $0.id == request.id }
        eventLog.insert("Declined \(request.job.customerName) — polite text with next openings sent", at: 0)
    }

    func approveNext() -> String {
        guard let next = approvals.first else {
            return "No requests waiting at \(config.businessName)."
        }
        approve(next)
        return "Approved \(next.job.customerName), \(next.job.windowLabel), at \(config.businessName)."
    }

    func sendBatch(_ batch: GrowBatch) {
        guard let i = growBatches.firstIndex(where: { $0.id == batch.id }) else { return }
        growBatches[i].sent = true
        eventLog.insert("Sent: \(batch.title) to \(batch.count) people (stops on reply)", at: 0)
    }

    /// Recovered after hours = still waiting plus already approved. Approving a
    /// recovered job must never make the count drop.
    var recoveredAfterHours: Int {
        approvals.filter { $0.receivedLabel.contains("after hours") }.count
            + scheduledJobs.filter { $0.recoveredAfterHours }.count
    }

    // MARK: - Money

    var collectibleToday: Int {
        daySheetJobs.reduce(0) { $0 + $1.collectible(config: config) }
    }
    var collectibleComingUp: Int {
        comingUpJobs.reduce(0) { $0 + $1.collectible(config: config) }
    }
    var paidJobs: [Job] { sorted(scheduledJobs.filter { $0.paid }) }
    var paidTotal: Int { scheduledJobs.reduce(0) { $0 + $1.amountPaid } }
}
