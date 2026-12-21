import WidgetKit
import SwiftUI
import ActivityKit

@main
struct ShopOwnerWidgetBundle: WidgetBundle {
    var body: some Widget {
        DaySheetWidget()
        DaySheetLiveActivity()
    }
}

struct DaySheetEntry: TimelineEntry {
    var date: Date
    var state: DaySheetAttributes.ContentState
}

struct DaySheetProvider: TimelineProvider {
    func placeholder(in context: Context) -> DaySheetEntry {
        DaySheetEntry(date: Date(), state: .sample)
    }
    func getSnapshot(in context: Context, completion: @escaping (DaySheetEntry) -> Void) {
        completion(DaySheetEntry(date: Date(), state: .sample))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<DaySheetEntry>) -> Void) {
        // v1: sample state. Production reads the snapshot the app writes to the
        // shared keychain group (Trippy's pattern; no App Group needed).
        let entry = DaySheetEntry(date: Date(), state: .sample)
        completion(Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(1800))))
    }
}

struct DaySheetWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "DaySheetWidget", provider: DaySheetProvider()) { entry in
            VStack(alignment: .leading, spacing: 4) {
                Label("Next job", systemImage: "wrench.and.screwdriver")
                    .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                Text(entry.state.nextWindow).font(.headline)
                Text(entry.state.nextCustomer).font(.subheadline).lineLimit(2)
                Text("\(entry.state.jobsLeft) left · \(entry.state.waitingApprovals) waiting approval")
                    .font(.caption).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Day sheet")
        .description("Next job, jobs left, and approvals waiting.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct DaySheetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: DaySheetAttributes.self) { ctx in
            VStack(alignment: .leading, spacing: 4) {
                Text(ctx.attributes.businessName)
                    .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                Text("\(ctx.state.nextWindow) — \(ctx.state.nextCustomer)")
                    .font(.subheadline.weight(.semibold)).lineLimit(2)
                Text("\(ctx.state.jobsLeft) jobs left · \(ctx.state.waitingApprovals) waiting approval")
                    .font(.caption).foregroundStyle(.secondary)
            }
            .padding()
            .activityBackgroundTint(Color(.systemBackground).opacity(0.6))
        } dynamicIsland: { ctx in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) { Image(systemName: "wrench.and.screwdriver") }
                DynamicIslandExpandedRegion(.trailing) { Text("\(ctx.state.jobsLeft) left").font(.caption.monospacedDigit()) }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("\(ctx.state.nextWindow) — \(ctx.state.nextCustomer)")
                        .font(.caption).lineLimit(1)
                }
            } compactLeading: {
                Image(systemName: "wrench.and.screwdriver")
            } compactTrailing: {
                Text(ctx.state.nextWindow).font(.caption2)
            } minimal: {
                Image(systemName: "wrench.and.screwdriver")
            }
        }
    }
}
