import SwiftUI

struct DataSettings: View {
    let store: Store
    @LocalState private var selection: Set<UUID> = []
    @LocalState private var confirming = false
    @LocalState private var failure = ""
    @LocalState private var cleared = false

    var body: some View {
        Section("Local data") {
            HStack {
                Text(store.rows.count == 1 ? "1 record" : "\(store.rows.count) records")
                Spacer()
                Button("Delete all records…", role: .destructive) {
                    selection = Set(store.rows.map(\.id))
                    confirming = true
                }
                .accessibilityIdentifier("data.deleteAll")
                .disabled(store.rows.isEmpty || store.deletionBlocker != nil)
            }
            if cleared && store.rows.isEmpty {
                Label("All records deleted", systemImage: "checkmark.circle")
            } else {
                Text(
                    store.deletionBlocker
                        ?? "To keep a copy, choose More options → Export data as JSON in the main window."
                )
                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
        }
        .alert(
            selection.count == 1 ? "Delete the only record?" : "Delete all \(selection.count) records?",
            isPresented: $confirming
        ) {
            Button("Cancel", role: .cancel) {}
            Button("Delete all records", role: .destructive) {
                do {
                    try store.deleteAllRecords(confirmedIDs: selection)
                    cleared = true
                } catch { failure = error.localizedDescription }
            }
        } message: {
            Text(
                "This permanently removes all plans, inbox items, tasks, habits, journeys, milestones and journal history from Trailmark. Settings, exported files and legacy archives stay on disk. This cannot be undone. Trailmark cannot restore exports."
            )
        }
        .alert("Couldn’t delete records", isPresented: Binding(get: { !failure.isEmpty }, set: { _ in failure = "" })) {
            Button("OK") { failure = "" }
        } message: {
            Text(failure)
        }
    }
}

extension View {
    @MainActor func confirmRemoval(
        of item: Entry, in store: Store, isPresented: Binding<Bool>, onDelete: @escaping () -> Void = {}
    ) -> some View {
        let kind = item.kind == "Check" ? "habit check-in" : item.kind.lowercased()
        return alert("Delete \(kind) “\(item.title)”?", isPresented: isPresented) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                store.remove(item)
                onDelete()
            }
        } message: {
            Text(
                "This removes the record from Trailmark, including its history and graph totals. Linked records remain. This cannot be undone."
            )
        }
    }
}
