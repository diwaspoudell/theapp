import AppIntents
import Foundation

/// Siri / Shortcuts surface. Intents act on `Store.shared` — the exact store
/// the app UI shows — so a Siri approval moves the real Approvals badge and
/// speaks the currently selected business config, never a fresh sample copy.
/// Production swaps the store's backing for the thin backend; phrases stay.
struct ApproveNextRequestIntent: AppIntent {
    static var title: LocalizedStringResource = "Approve the next request"
    static var description = IntentDescription("Approves the next waiting booking request and confirms it to the customer.")

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let store = Store.shared
        return .result(dialog: IntentDialog(stringLiteral: store.approveNext()))
    }
}

struct TodaySummaryIntent: AppIntent {
    static var title: LocalizedStringResource = "What's today look like"
    static var description = IntentDescription("Reads today's day sheet.")

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let store = Store.shared
        let today = store.daySheetJobs
        let lines = today.map { "\($0.windowLabel), \($0.customerName), \($0.serviceName)" }
        var text = lines.isEmpty
            ? "Nothing scheduled today at \(store.config.businessName)."
            : "\(lines.count) \(store.config.jobNoun)s today at \(store.config.businessName): " + lines.joined(separator: ". ") + "."
        if !store.comingUpJobs.isEmpty {
            text += " Coming up: " +
                store.comingUpJobs.map { "\($0.windowLabel), \($0.customerName)" }.joined(separator: ". ") + "."
        }
        if !store.approvals.isEmpty {
            text += " \(store.approvals.count) waiting approval."
        }
        return .result(dialog: IntentDialog(stringLiteral: text))
    }
}

struct ShopShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: ApproveNextRequestIntent(),
                    phrases: ["Approve the next request in \(.applicationName)"],
                    shortTitle: "Approve next",
                    systemImageName: "checkmark.circle")
        AppShortcut(intent: TodaySummaryIntent(),
                    phrases: ["What's today look like in \(.applicationName)"],
                    shortTitle: "Today",
                    systemImageName: "sun.max")
    }
}
