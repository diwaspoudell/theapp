import SwiftUI

struct MoneyView: View {
    @Environment(Store.self) private var store

    var body: some View {
        NavigationStack {
            List {
                Section("Collectible today") {
                    ForEach(store.todayJobs) { job in
                        HStack {
                            VStack(alignment: .leading) {
                                Text("\(job.customerName) — \(job.serviceName)").font(.subheadline)
                                Text(job.paymentMode.rawValue).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(job.dueToday(config: store.config) == 0 ? "$0" : "$\(job.dueToday(config: store.config))")
                                .font(.headline)
                        }
                    }
                    HStack {
                        Text("Total due at doors today").font(.subheadline.weight(.semibold))
                        Spacer()
                        Text("$\(store.todayJobs.reduce(0) { $0 + $1.dueToday(config: store.config) })")
                            .font(.headline)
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
                }
                Section("This week") {
                    Text(store.weeklySummary).font(.subheadline)
                }
            }
            .navigationTitle("Money")
        }
    }
}
