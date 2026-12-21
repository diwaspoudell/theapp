import SwiftUI

/// At-the-job flow: diagnose first, quote second, pay on approval.
/// Voice note is a placeholder in v1 (Speech framework + on-device summary next).
struct JobView: View {
    @Environment(Store.self) private var store
    @State private var selectedJobID: UUID?
    @State private var voiceNoteDraft = ""

    private var jobIndex: Int? {
        if let id = selectedJobID, let i = store.todayJobs.firstIndex(where: { $0.id == id }) { return i }
        return store.todayJobs.isEmpty ? nil : 0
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
        }
    }

    @ViewBuilder
    private func jobDetail(index i: Int) -> some View {
        @Bindable var store = store
        let job = store.todayJobs[i]
        List {
            Section {
                Picker("\(store.config.jobNoun.capitalized)", selection: $selectedJobID) {
                    ForEach(store.todayJobs) { j in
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
                if job.paymentMode == .homeWarranty {
                    LabeledContent("Warranty", value: job.warrantyCompany ?? "—")
                    LabeledContent("Claim", value: job.claimNumber ?? "Scan or enter")
                    LabeledContent("Authorization", value: job.authorization.rawValue)
                    Button("Scan claim / work order") { /* VisionKit DataScanner — next */ }
                    Button("Request authorization") {
                        store.todayJobs[i].authorization = .pending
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
                        store.todayJobs[i].diagnosis = "Voice note transcribed on-device (sample): fault found, options below."
                        if store.todayJobs[i].quoteOptions.isEmpty {
                            store.todayJobs[i].quoteOptions = [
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
                        .onTapGesture { store.todayJobs[i].approvedOptionID = option.id }
                    }
                }
            }
            Section {
                Button {
                    store.todayJobs[i].paid = true
                    store.todayJobs[i].done = true
                } label: {
                    Label(job.paid ? "Paid" : "Tap to Pay on iPhone", systemImage: "wave.3.right.circle.fill")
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
