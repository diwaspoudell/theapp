import Foundation
import Observation

/// In-memory sample state for v1. Production replaces this with the thin backend
/// (telephony/SMS, scheduling, payments, consent ledger) — screens stay the same.
@Observable
final class Store {
    var config: BusinessConfig = .giantHVAC {
        didSet { loadSampleData() }
    }
    var todayJobs: [Job] = []
    var approvals: [ApprovalRequest] = []
    var growBatches: [GrowBatch] = []
    var eventLog: [String] = []
    var weeklySummary: String = ""

    init() { loadSampleData() }

    func loadSampleData() {
        let sample = SampleData.make(for: config)
        todayJobs = sample.today
        approvals = sample.approvals
        growBatches = sample.grow
        weeklySummary = sample.weekly
        eventLog = ["Sample data loaded for \(config.businessName)"]
    }

    /// One tap: approve a request and it lands on Today.
    func approve(_ request: ApprovalRequest) {
        approvals.removeAll { $0.id == request.id }
        todayJobs.append(request.job)
        eventLog.insert("Approved \(request.job.customerName) — \(request.job.windowLabel), confirmation text sent", at: 0)
    }

    func decline(_ request: ApprovalRequest) {
        approvals.removeAll { $0.id == request.id }
        eventLog.insert("Declined \(request.job.customerName) — polite text with next openings sent", at: 0)
    }

    func approveNext() -> String {
        guard let next = approvals.first else { return "No requests waiting." }
        approve(next)
        return "Approved \(next.job.customerName), \(next.job.windowLabel)."
    }

    func sendBatch(_ batch: GrowBatch) {
        guard let i = growBatches.firstIndex(where: { $0.id == batch.id }) else { return }
        growBatches[i].sent = true
        eventLog.insert("Sent: \(batch.title) to \(batch.count) people (stops on reply)", at: 0)
    }

    var recoveredAfterHours: Int { approvals.filter { $0.receivedLabel.contains("after hours") }.count }
}
