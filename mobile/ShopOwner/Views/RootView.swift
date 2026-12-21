import SwiftUI

struct RootView: View {
    @Environment(Store.self) private var store
    @State private var showSettings = false

    var body: some View {
        TabView {
            TodayView(showSettings: $showSettings)
                .tabItem { Label("Today", systemImage: "sun.max") }
            ApprovalsView()
                .tabItem { Label("Approvals", systemImage: "checkmark.circle") }
                .badge(store.approvals.count + store.livePending.count)
            JobView()
                .tabItem { Label("Job", systemImage: "wrench.and.screwdriver") }
            MoneyView()
                .tabItem { Label("Money", systemImage: "dollarsign.circle") }
            GrowView()
                .tabItem { Label("Grow", systemImage: "chart.line.uptrend.xyaxis") }
            // Ask lives on Today (mic section) — five tabs, nothing hidden in More.
        }
        .sheet(isPresented: $showSettings) { SettingsView() }
    }
}

/// White-label proof: same app, different config. In production the config is
/// provisioned per shop by the backend; the picker exists only in this sample.
struct SettingsView: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Business (sample switcher)") {
                    Picker("Business", selection: Binding(
                        get: { store.config.id },
                        set: { id in
                            if let match = BusinessConfig.all.first(where: { $0.id == id }) {
                                store.config = match
                            }
                        })) {
                        ForEach(BusinessConfig.all) { config in
                            Text("\(config.businessName) — \(config.city)").tag(config.id)
                        }
                    }
                    .pickerStyle(.inline)
                }
                Section("Current config") {
                    LabeledContent("Trade", value: store.config.trade)
                    LabeledContent("Hours", value: store.config.hoursLine)
                    LabeledContent("Diagnostic fee", value: store.config.diagnosticFee == 0 ? "Free" : "$\(store.config.diagnosticFee)\(store.config.diagnosticWaivedWithRepair ? ", waived with repair" : "")")
                    LabeledContent("Home warranty", value: store.config.supportsHomeWarranty ? "Yes — $\(store.config.warrantyTradeFee) trade fee" : "No")
                    LabeledContent("Maintenance plan", value: store.config.supportsMaintenancePlan ? "Yes" : "No")
                }
                Section {
                    Text("Sample data only. No real customers, no backend connected yet.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
            .toolbar { Button("Done") { dismiss() } }
        }
    }
}
