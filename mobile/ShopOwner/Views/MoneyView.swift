import SwiftUI

/// Money moves with the demo: approving a quote adds its customer share to
/// collectible, Tap to Pay moves it to Paid, paid jobs leave collectible.
struct MoneyView: View {
    @Environment(Store.self) private var store

    var body: some View {
        NavigationStack {
            List {
                Section("Collectible today") {
                    ForEach(store.daySheetJobs.filter { !$0.paid }) { job in
                        MoneyRow(job: job, config: store.config)
                    }
                    if store.daySheetJobs.allSatisfy({ $0.paid }) {
                        Text("Nothing left to collect today.").foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("Total collectible today").font(.subheadline.weight(.semibold))
                        Spacer()
                        Text("$\(store.collectibleToday)").font(.headline)
                    }
                }
                if !store.comingUpJobs.filter({ !$0.paid }).isEmpty {
                    Section("Coming up") {
                        ForEach(store.comingUpJobs.filter { !$0.paid }) { job in
                            MoneyRow(job: job, config: store.config)
                        }
                        HStack {
                            Text("Total collectible coming up").font(.subheadline.weight(.semibold))
                            Spacer()
                            Text("$\(store.collectibleComingUp)").font(.headline)
                        }
                    }
                }
                Section("Paid") {
                    ForEach(store.paidJobs) { job in
                        HStack {
                            VStack(alignment: .leading) {
                                Text("\(job.customerName) — \(job.serviceName)").font(.subheadline)
                                Text("Paid · \(job.paymentMode.rawValue)").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("$\(job.amountPaid)").font(.headline).foregroundStyle(.green)
                        }
                    }
                    if store.paidJobs.isEmpty {
                        Text("Nothing collected yet — approve a quote and Tap to Pay on the Job tab.")
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("Total paid").font(.subheadline.weight(.semibold))
                        Spacer()
                        Text("$\(store.paidTotal)").font(.headline).foregroundStyle(.green)
                    }
                }
                Section("How payment works here") {
                    Label("Free check: $0 to begin, quote after diagnosis, pay on approval", systemImage: "checkmark.shield")
                    if store.config.supportsHomeWarranty {
                        Label("Home warranty: $\(store.config.warrantyTradeFee) trade fee at visit, covered work billed to warranty co. after authorization", systemImage: "doc.text")
                    }
                    if store.config.supportsMaintenancePlan {
                        Label("Maintenance plan: visit included, membership in Wallet", systemImage: "wallet.pass")
                    }
                    Label("Text-to-pay link for balances — no card typed by customer", systemImage: "message")
                    Text("Sample data only — amounts move in-memory to prove the loop.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Section("This week") {
                    Text(store.weeklySummary).font(.subheadline)
                }
            }
            .navigationTitle("Money")
        }
    }
}

struct MoneyRow: View {
    var job: Job
    var config: BusinessConfig
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("\(job.customerName) — \(job.serviceName)").font(.subheadline)
                Text(detail).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Text(job.collectible(config: config) == 0 ? "$0" : "$\(job.collectible(config: config))")
                .font(.headline)
        }
    }

    private var detail: String {
        var parts = [job.windowLabel, job.paymentMode.rawValue]
        if let option = job.approvedOption {
            parts.append(option.coveredByWarranty
                ? "approved: \(option.title) (covered, billed to warranty co.)"
                : "approved: \(option.title) $\(option.price)")
        }
        return parts.joined(separator: " · ")
    }
}
