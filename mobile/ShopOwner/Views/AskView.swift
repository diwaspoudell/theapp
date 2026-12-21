import SwiftUI

/// Voice-first commands, folded into Today as a mic section so nothing hides
/// under a sixth "More" tab. In-app buttons mirror the Siri/App Intents
/// phrases — and call the same shared store Siri does.
struct AskSection: View {
    @Environment(Store.self) private var store
    @State private var answer = "Try a command below, or say it to Siri."

    var body: some View {
        Section {
            Label(answer, systemImage: "sparkles")
                .font(.subheadline)
            Button {
                answer = store.approveNext()
            } label: {
                Label("\"Approve the next request\"", systemImage: "mic")
            }
            Button {
                let today = store.daySheetJobs
                answer = "\(today.count) \(store.config.jobNoun)s today at \(store.config.businessName). " +
                    today.map { "\($0.windowLabel) \($0.customerName)" }.joined(separator: ", ") + "."
                if !store.comingUpJobs.isEmpty {
                    answer += " Coming up: " +
                        store.comingUpJobs.map { "\($0.windowLabel) \($0.customerName)" }.joined(separator: ", ") + "."
                }
            } label: {
                Label("\"What's today look like?\"", systemImage: "mic")
            }
            Button {
                answer = store.approvals.isEmpty
                    ? "Nothing waiting."
                    : "\(store.approvals.count) waiting: " + store.approvals.map { "\($0.job.customerName) \($0.job.windowLabel)" }.joined(separator: ", ") + "."
            } label: {
                Label("\"Anything waiting?\"", systemImage: "mic")
            }
            Button {
                if let batch = store.growBatches.first(where: { !$0.sent }) {
                    store.sendBatch(batch)
                    answer = "Sent \(batch.title.lowercased()) to \(batch.count) people."
                } else {
                    answer = "All batches already sent."
                }
            } label: {
                Label("\"Send the follow-ups\"", systemImage: "mic")
            }
            Text("Siri phrases are registered via App Intents and act on this same store and business. Sample data only.")
                .font(.footnote).foregroundStyle(.secondary)
        } header: {
            Label("Ask", systemImage: "mic.fill")
        }
    }
}
