import AppIntents
import Foundation

/// Siri / Shortcuts surface. v1 intents operate on a fresh sample store to prove the
/// phrases and plumbing; production injects the shared store/backend client.
struct ApproveNextRequestIntent: AppIntent {
    static var title: LocalizedStringResource = "Approve the next request"
    static var description = IntentDescription("Approves the next waiting booking request and confirms it to the customer.")

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let store = Store()
        return .result(dialog: IntentDialog(stringLiteral: store.approveNext()))
    }
}

struct TodaySummaryIntent: AppIntent {
    static var title: LocalizedStringResource = "What's today look like"
    static var description = IntentDescription("Reads today's day sheet.")

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let store = Store()
        let lines = store.todayJobs.map { "\($0.windowLabel), \($0.customerName), \($0.serviceName)" }
        let text = lines.isEmpty ? "Nothing scheduled today."
            : "\(lines.count) \(store.config.jobNoun)s today: " + lines.joined(separator: ". ") + "."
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
