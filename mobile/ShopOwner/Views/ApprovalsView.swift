import SwiftUI

/// One tap per decision. No forms, no typing.
/// Real bookings from the backend (LIVE) sit above the sample requests.
struct ApprovalsView: View {
    @Environment(Store.self) private var store

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if store.livePending.isEmpty {
                        Text("No live requests waiting.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(store.livePending) { booking in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(booking.window).font(.headline)
                                Spacer()
                                Text("LIVE")
                                    .font(.caption.weight(.bold))
                                    .padding(.horizontal, 8).padding(.vertical, 3)
                                    .background(Color.green.opacity(0.18)).clipShape(Capsule())
                            }
                            Text("\(booking.name) · \(booking.phone) — \(booking.service)")
                            Text("via \(booking.source) · $0 due today")
                                .font(.caption).foregroundStyle(.tertiary)
                            HStack(spacing: 12) {
                                Button {
                                    Task { await store.decideLive(booking, approve: true) }
                                } label: {
                                    Label("Y — Confirm", systemImage: "checkmark")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.borderedProminent)
                                Button(role: .destructive) {
                                    Task { await store.decideLive(booking, approve: false) }
                                } label: {
                                    Text("Decline").frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.bordered)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                } header: {
                    Text("Live requests")
                } footer: {
                    Text(store.liveStatus)
                }

                Section("Sample requests") {
                    if store.approvals.isEmpty {
                        ContentUnavailableView("All caught up",
                                               systemImage: "checkmark.circle",
                                               description: Text("New booking requests appear here for one-tap approval."))
                    }
                    ForEach(store.approvals) { request in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(request.job.windowLabel).font(.headline)
                                Spacer()
                                Text(request.urgency)
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 8).padding(.vertical, 3)
                                    .background(Color.red.opacity(0.12)).clipShape(Capsule())
                            }
                            Text("\(request.job.customerName) · \(request.job.city) — \(request.job.serviceName)")
                            Text(request.job.problem).font(.subheadline).foregroundStyle(.secondary)
                            Text("\(request.receivedLabel) · via \(request.job.source) · \(request.job.paymentMode.rawValue)")
                                .font(.caption).foregroundStyle(.tertiary)
                            HStack(spacing: 12) {
                                Button {
                                    store.approve(request)
                                } label: {
                                    Label("Y — Confirm", systemImage: "checkmark")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.borderedProminent)
                                Button(role: .destructive) {
                                    store.decline(request)
                                } label: {
                                    Text("Decline").frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.bordered)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Approvals")
            .refreshable { await store.refreshLive() }
            .task { await store.refreshLive() }
        }
    }
}
