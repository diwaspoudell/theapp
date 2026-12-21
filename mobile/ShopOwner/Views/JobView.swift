import SwiftUI

/// At-the-job flow: diagnose first, quote second, pay on approval.
/// Voice note is a placeholder in v1 (Speech framework + on-device summary next).
struct JobView: View {
    @Environment(Store.self) private var store
    @State private var selectedJobID: UUID?
    @State private var voiceNoteDraft = ""

    private var jobIndex: Int? {
        if let id = selectedJobID, let i = store.scheduledJobs.firstIndex(where: { $0.id == id }) { return i }
        // Fall back to the first job in window order, never a stale index.
        guard let first = store.allJobsSorted.first else { return nil }
        return store.scheduledJobs.firstIndex(where: { $0.id == first.id })
    }

    /// Picker always shows a real selection: first job by default, reset when
    /// the business (and therefore the whole sample job list) switches.
    private func syncSelection() {
        if selectedJobID == nil || !store.scheduledJobs.contains(where: { $0.id == selectedJobID }) {
            selectedJobID = store.allJobsSorted.first?.id
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if let i = jobIndex {
                    jobDetail(index: i)
                } else {
                    ContentUnavailableView("No \(store.config.jobNoun) selected",
                                           systemImage: "wrench.and.screwdriver",
                                           description: Text("Approve a request and it appears here."))
                }
            }
            .navigationTitle("Job")
            .onAppear { syncSelection() }
            .onChange(of: store.config.id) { _, _ in
                selectedJobID = store.allJobsSorted.first?.id
                voiceNoteDraft = ""
            }
            .onChange(of: store.scheduledJobs.map(\.id)) { _, _ in syncSelection() }
        }
    }

    @ViewBuilder
    private func jobDetail(index i: Int) -> some View {
        @Bindable var store = store
        let job = store.scheduledJobs[i]
        List {
            Section {
                Picker("\(store.config.jobNoun.capitalized)", selection: $selectedJobID) {
                    ForEach(store.allJobsSorted) { j in
                        Text("\(j.windowLabel) · \(j.customerName)").tag(Optional(j.id))
                    }
                }
            }
            Section("Customer") {
                LabeledContent("Name", value: "\(job.customerName) · \(job.city)")
                LabeledContent("Service", value: job.serviceName)
                LabeledContent("Problem", value: job.problem)
                LabeledContent("Source", value: job.source)
            }
            Section("Payment") {
                LabeledContent("Mode", value: job.paymentMode.rawValue)
                LabeledContent("Due today", value: job.dueToday(config: store.config) == 0 ? "$0" : "$\(job.dueToday(config: store.config))")
                LabeledContent("Collectible", value: job.paid ? "Paid $\(job.amountPaid)" : "$\(job.collectible(config: store.config))")
                if job.paymentMode == .homeWarranty {
                    LabeledContent("Warranty", value: job.warrantyCompany ?? "—")
                    LabeledContent("Claim", value: job.claimNumber ?? "Scan or enter")
                    LabeledContent("Authorization", value: job.authorization.rawValue)
                    Button(job.claimScanned ? "Scan again (sample)" : "Scan claim / work order") {
                        // Sample scan result — VisionKit DataScanner wires in next.
                        store.scheduledJobs[i].claimScanned = true
                        if store.scheduledJobs[i].claimNumber == nil || store.scheduledJobs[i].claimNumber == "CLM-0000" {
                            store.scheduledJobs[i].claimNumber = "CLM-4821"
                        }
                        if store.scheduledJobs[i].warrantyCompany == nil {
                            store.scheduledJobs[i].warrantyCompany = "Home warranty co."
                        }
                        if store.scheduledJobs[i].authorization == .notNeeded {
                            store.scheduledJobs[i].authorization = .pending
                        }
                        store.eventLog.insert("Scanned claim \(store.scheduledJobs[i].claimNumber ?? "") for \(job.customerName) (sample scan)", at: 0)
                    }
                    if job.claimScanned {
                        Text("Sample scan — no document was read. Claim \(job.claimNumber ?? "—"), \(job.authorization.rawValue.lowercased()). VisionKit scanning wires in next.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    Button("Request authorization") {
                        store.scheduledJobs[i].authorization = .pending
                    }
                }
                if job.paymentMode == .freeCheck && store.config.diagnosticFee > 0 {
                    Text("Free check today. $\(store.config.diagnosticFee) diagnostic fee\(store.config.diagnosticWaivedWithRepair ? " waived if repair is approved" : ""). Nothing paid to begin with.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            Section("Diagnosis (voice note)") {
                if let diagnosis = job.diagnosis {
                    Text(diagnosis)
                } else {
                    Button {
                        store.scheduledJobs[i].diagnosis = "Voice note transcribed on-device (sample): fault found, options below."
                        if store.scheduledJobs[i].quoteOptions.isEmpty {
                            store.scheduledJobs[i].quoteOptions = [
                                .init(title: "Repair today", detail: "Parts on truck", price: 385),
                                .init(title: "Repair + plan", detail: "Repair plus maintenance plan", price: 465),
                            ]
                        }
                    } label: {
                        Label("Record voice note", systemImage: "mic.circle.fill")
                    }
                    Text("Placeholder in v1 — Speech + on-device summary wires in next.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            if !job.quoteOptions.isEmpty {
                Section("Quote options — customer approves on their phone") {
                    ForEach(job.quoteOptions) { option in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(option.title).font(.subheadline.weight(.semibold))
                                Text(option.detail).font(.footnote).foregroundStyle(.secondary)
                                if option.coveredByWarranty {
                                    Text("Covered by warranty").font(.caption).foregroundStyle(.green)
                                }
                            }
                            Spacer()
                            Text("$\(option.price)").font(.headline)
                            if job.approvedOptionID == option.id {
                                Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture { if !job.paid { store.scheduledJobs[i].approvedOptionID = option.id } }
                    }
                }
            }
            Section {
                Button {
                    store.scheduledJobs[i].amountPaid = job.collectible(config: store.config)
                    store.scheduledJobs[i].paid = true
                    store.scheduledJobs[i].done = true
                    store.eventLog.insert("Collected $\(store.scheduledJobs[i].amountPaid) from \(job.customerName) (sample Tap to Pay)", at: 0)
                } label: {
                    Label(job.paid ? "Paid $\(job.amountPaid)" : "Tap to Pay on iPhone — $\(job.collectible(config: store.config))", systemImage: "wave.3.right.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(job.paid)
                Text("Placeholder in v1 — Tap to Pay needs a payment processor + Apple entitlement.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
    }
}
