import SwiftUI

/// Approved batches, not blasts: owner taps send once, sequences stop on reply.
struct GrowView: View {
    @Environment(Store.self) private var store

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.growBatches) { batch in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(batch.title).font(.headline)
                            Spacer()
                            Text("\(batch.count)").font(.headline).foregroundStyle(.secondary)
                        }
                        Text(batch.detail).font(.subheadline).foregroundStyle(.secondary)
                        Button {
                            store.sendBatch(batch)
                        } label: {
                            Label(batch.sent ? "Sent — stops on reply" : "Approve & send",
                                  systemImage: batch.sent ? "checkmark.circle.fill" : "paperplane")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(batch.sent)
                    }
                    .padding(.vertical, 4)
                }
                Section {
                    Text("Every batch is consent-checked and stops the moment someone replies. Review asks go to everyone — no gating.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Grow")
        }
    }
}
