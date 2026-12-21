import SwiftUI

struct TodayView: View {
    @Environment(Store.self) private var store
    @Binding var showSettings: Bool

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(store.config.businessName).font(.title2.bold())
                        Text(store.config.hoursLine).font(.subheadline).foregroundStyle(.secondary)
                        Text("\(store.daySheetJobs.count) \(store.config.jobNoun)s today · \(store.recoveredAfterHours) recovered after hours")
                            .font(.subheadline.weight(.semibold))
                        Text(store.weeklySummary).font(.footnote).foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
                Section("Day sheet") {
                    ForEach(store.daySheetJobs) { job in
                        JobRow(job: job, config: store.config)
                    }
                    if store.daySheetJobs.isEmpty {
                        Text("Nothing scheduled today. New bookings land in Approvals.")
                            .foregroundStyle(.secondary)
                    }
                }
                if !store.comingUpJobs.isEmpty {
                    Section("Coming up") {
                        ForEach(store.comingUpJobs) { job in
                            JobRow(job: job, config: store.config)
                        }
                    }
                }
                AskSection()
                if !store.eventLog.isEmpty {
                    Section("Latest") {
                        ForEach(Array(store.eventLog.prefix(3)), id: \.self) { line in
                            Text(line).font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Today")
            .toolbar {
                Button { showSettings = true } label: { Image(systemName: "gearshape") }
            }
        }
    }
}

struct JobRow: View {
    var job: Job
    var config: BusinessConfig
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(job.windowLabel).font(.subheadline.weight(.bold))
                Spacer()
                PaymentBadge(job: job, config: config)
            }
            Text("\(job.customerName) · \(job.city) — \(job.serviceName)")
                .font(.subheadline)
            Text(job.problem).font(.footnote).foregroundStyle(.secondary)
            Text("via \(job.source)").font(.caption).foregroundStyle(.tertiary)
        }
        .padding(.vertical, 2)
    }
}

struct PaymentBadge: View {
    var job: Job
    var config: BusinessConfig
    var body: some View {
        let due = job.collectible(config: config)
        Text(job.paid ? "Paid $\(job.amountPaid)" : (due == 0 ? "$0 due today" : "$\(due) collectible"))
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8).padding(.vertical, 3)
            .background(job.paid || due == 0 ? Color.green.opacity(0.15) : Color.orange.opacity(0.18))
            .clipShape(Capsule())
    }
}
