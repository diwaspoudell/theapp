import SwiftUI

/// Voice-first commands. In-app buttons mirror the Siri/App Intents phrases so the
/// owner can learn them by tapping; Shortcuts/Siri call the same intents.
struct AskView: View {
    @Environment(Store.self) private var store
    @State private var answer = "Try a command below, or say it to Siri."

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Label(answer, systemImage: "sparkles")
                        .font(.subheadline)
                }
                Section("Commands") {
                    Button("\"Approve the next request\"") {
                        answer = store.approveNext()
                    }
                    Button("\"What's today look like?\"") {
                        answer = "\(store.todayJobs.count) \(store.config.jobNoun)s today. " +
                            store.todayJobs.map { "\($0.windowLabel) \($0.customerName)" }.joined(separator: ", ") + "."
                    }
                    Button("\"Anything waiting?\"") {
                        answer = store.approvals.isEmpty
                            ? "Nothing waiting."
                            : "\(store.approvals.count) waiting: " + store.approvals.map { "\($0.job.customerName) \($0.job.windowLabel)" }.joined(separator: ", ") + "."
                    }
                    Button("\"Send the follow-ups\"") {
                        if let batch = store.growBatches.first(where: { !$0.sent }) {
                            store.sendBatch(batch)
                            answer = "Sent \(batch.title.lowercased()) to \(batch.count) people."
                        } else {
                            answer = "All batches already sent."
                        }
                    }
                }
                Section {
                    Text("Siri phrases are registered via App Intents (see Intents/ShopIntents.swift). On-device summaries use Foundation Models where available, with a plain-text fallback.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Ask")
        }
    }
}
