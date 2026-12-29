import SwiftUI

struct Editor: View {
    let store: Store
    let item: Entry
    let onCapture: () -> Void
    @Environment(\.dismiss) var dismiss
    @LocalState var title = ""
    @LocalState var kind = ""
    @LocalState var note = ""
    @LocalState var day = ""
    @LocalState var minutes = 0
    @LocalState var journey: UUID?
    @LocalState var parent: UUID?
    @LocalState var days = Set<Int>()
    @LocalState var confirm = false
    @LocalState var paused = false
    @LocalState var seconds = 0
    @LocalState var due = Date()
    @FocusState private var enteringTitle: Bool
    @LocalState private var details = false
    var heading: String {
        if item.kind == "Inbox" { return store.find(item.id) == nil ? "Add to Inbox" : "Organize inbox item" }
        if item.kind == "Note" && store.find(item.id) == nil {
            return item.parent == nil ? "Record accomplishment" : "Add reflection"
        }
        return (store.find(item.id) == nil ? "New " : "Edit ") + item.kind.lowercased()
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(heading).font(Style.section).padding()
            Divider()
            Form {
                TextField("Title", text: $title).focused($enteringTitle).accessibilityIdentifier("editor.title")
                if item.kind == "Inbox" {
                    Picker("Save as", selection: $kind) {
                        ForEach(["Inbox", "Task", "Note"], id: \.self) { Text($0) }
                    }.pickerStyle(.segmented)
                }
                TextField(kind == "Note" ? "Next step" : "Details", text: $note, axis: .vertical)
                if kind == "Session" || kind == "Break" {
                    TextField("Recorded time (seconds)", value: $seconds, format: .number).accessibilityIdentifier(
                        "editor.seconds")
                }
                if kind == "Task" {
                    TextField("Estimate in minutes", value: $minutes, format: .number).accessibilityIdentifier(
                        "editor.estimate")
                    Text("Leave at 0 for no estimate.").font(.callout).foregroundStyle(.secondary)
                    Toggle("Schedule", isOn: Binding(get: { !day.isEmpty }, set: { day = $0 ? store.day : "" }))
                    if !day.isEmpty { DatePicker("Plan for", selection: $due, displayedComponents: .date) }
                    DisclosureGroup("Subtask options", isExpanded: $details) {
                        Picker("Subtask of", selection: $parent) {
                            Text("None").tag(nil as UUID?)
                            ForEach(store.list("Task").filter { $0.id != item.id && $0.parent == nil }) { row in
                                Text(row.title).tag(Optional(row.id))
                            }
                        }
                    }
                }
                if kind == "Habit" {
                    Text(
                        days.isEmpty
                            ? "Repeats every day. Select days to limit the schedule." : "Repeat on selected days")
                    HStack {
                        ForEach(1...7, id: \.self) { n in
                            Toggle(
                                Calendar.current.shortWeekdaySymbols[n - 1],
                                isOn: Binding(
                                    get: { days.contains(n) },
                                    set: { if $0 { days.insert(n) } else { days.remove(n) } }
                                )
                            ).toggleStyle(.button)
                        }
                    }
                }
                if kind == "Habit" || kind == "Journey" { Toggle("Paused", isOn: $paused) }
                if kind != "Journey" && (!store.list("Journey").isEmpty || journey != nil) {
                    Picker("Journey", selection: $journey) {
                        if kind != "Milestone" { Text("None").tag(nil as UUID?) }
                        ForEach(store.list("Journey")) { row in Text(row.title).tag(Optional(row.id)) }
                    }
                }
            }.formStyle(.grouped)
            Divider()
            HStack {
                if store.find(item.id) != nil {
                    Button("Delete", role: .destructive) { confirm = true }
                }
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Save") { commit() }.keyboardShortcut(.defaultAction)
                    .disabled(
                        title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || minutes < 0 || minutes > 100000
                    )
            }.padding()
        }.frame(width: 520, height: kind == "Task" ? 500 : kind == "Habit" ? 440 : 340)
            .confirmRemoval(of: item, in: store, isPresented: $confirm) { dismiss() }
            .onAppear {
                enteringTitle = true
                details = item.parent != nil
                title = item.title
                kind = item.kind
                note = item.note
                minutes = item.minutes
                seconds = Int(item.elapsed)
                day = item.day
                due = item.planDate ?? Date()
                journey = item.journey
                parent = item.parent
                days = Set(item.weekdays)
                paused = item.paused
            }
    }
    func commit() {
        let isNew = store.find(item.id) == nil
        if isNew {
            item.rank = (store.list(kind).last?.rank ?? -1) + 1
            store.add(item)
        }
        if kind == "Session" || kind == "Break" {
            item.elapsed = Double(max(0, seconds))
            item.updated = Date()
        }
        if kind == "Journey" { store.selected = item.id }
        item.title = title
        item.kind = kind
        item.note = note
        item.minutes = minutes
        item.day = day.isEmpty ? "" : Store.dayKey(due)
        item.journey = journey
        item.parent = parent
        item.weekdays = days.sorted()
        item.paused = paused
        store.save()
        if isNew && kind == "Inbox" { onCapture() }
        dismiss()
    }
}

struct Row: View {
    @LocalState private var confirmDelete = false
    let store: Store
    let item: Entry
    var check: Entry? { store.list("Check").first { $0.parent == item.id && $0.day == store.day } }
    var checked: Bool { item.kind == "Habit" ? check != nil : item.done }
    var planning: Bool { store.screen == .today && item.kind == "Task" }
    var selected: Bool { planning && store.task?.id == item.id }
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        HStack(spacing: 10) {
            if ["Task", "Habit", "Milestone", "Journey"].contains(item.kind) {
                Button(checked ? "Reopen" : "Complete", systemImage: checked ? "checkmark.circle.fill" : "circle") {
                    if item.kind == "Habit" {
                        if let check {
                            store.remove(check)
                        } else {
                            let row = store.add(Entry("Check", item.title))
                            row.day = store.day
                            row.parent = item.id
                            row.journey = item.journey
                        }
                    } else {
                        item.done.toggle()
                        item.updated = Date()
                        if item.done && store.active == nil && ["Task", "Milestone"].contains(item.kind) {
                            store.prompt = item
                        }
                    }
                    store.save()
                }.labelStyle(.iconOnly).font(.title3)
                    .accessibilityLabel((checked ? "Reopen " : "Complete ") + item.title)
                    .help(checked ? "Reopen" : "Complete")
            }
            Button {
                if planning && store.active == nil { store.task = selected ? nil : item } else { store.editing = item }
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title).strikethrough(checked)
                    if !item.note.isEmpty { Text(item.note).foregroundStyle(.secondary) }
                    if let parent = store.find(item.parent), item.kind == "Task" { Text(parent.title).font(.caption) }
                    if item.paused { Text(item.kind == "Task" ? "Archived" : "Paused").font(.caption) }
                }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
            }.buttonStyle(.plain)
                .help(planning && store.active == nil ? (selected ? "Unlink task" : "Select for focus") : "Edit")
                .accessibilityAddTraits(selected ? .isSelected : [])
            if item.kind == "Task" {
                if !item.day.isEmpty && store.screen != .today {
                    Text(item.planDateLabel).font(.callout).foregroundStyle(.secondary)
                }
                Text(item.minutes == 0 ? "—" : "\(item.minutes) min").foregroundStyle(.secondary)
                if !planning {
                    Button("Start focus", systemImage: "play.fill") { store.start(item) }.labelStyle(.iconOnly)
                        .disabled(store.active != nil).help("Start focus on this task")
                }
            }
            Menu {
                Button("Edit", systemImage: "pencil") { store.editing = item }
                if planning {
                    Button("Start focus") { store.start(item) }.disabled(store.active != nil)
                }
                if item.kind == "Task" {
                    Button("Plan today") {
                        item.day = store.day
                        store.save()
                    }
                    Button("Defer until tomorrow") {
                        item.day = Store.dayKey(Calendar.current.date(byAdding: .day, value: 1, to: store.now)!)
                        store.save()
                    }
                    Button("Select for focus") {
                        store.task = item
                        store.screen = .today
                    }.disabled(store.active != nil)
                    Button(item.paused ? "Unarchive" : "Archive") {
                        item.paused.toggle()
                        store.save()
                    }
                }
                Button("Move to top") {
                    item.rank = (store.list(item.kind).first?.rank ?? 0) - 1
                    store.save()
                }
                Divider()
                Button("Delete…", systemImage: "trash", role: .destructive) { confirmDelete = true }
            } label: {
                Image(systemName: "ellipsis").frame(width: 22, height: 24)
            }
            .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
            .accessibilityIdentifier("row.options").accessibilityLabel("Options for " + item.title).help(
                "Edit and more options")
        }.confirmRemoval(of: item, in: store, isPresented: $confirmDelete)
            .buttonStyle(.plain).padding(.vertical, 9).padding(.horizontal, 10)
            .background(selected ? Style.mint(scheme).opacity(0.1) : .clear, in: RoundedRectangle(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 9).stroke(selected ? Style.mint(scheme).opacity(0.65) : .clear))
    }
}

struct Activities: View {
    let store: Store
    @LocalState private var archived = false
    @Binding var kind: String
    var action: String {
        switch kind {
        case "Inbox": "Capture idea"
        case "Habit": "Add habit"
        default: "Add task"
        }
    }
    var body: some View {
        HStack {
            Picker("List", selection: $kind) {
                Text("Tasks").tag("Task")
                Text("Habits").tag("Habit")
                Text("Inbox").tag("Inbox")
            }.labelsHidden().pickerStyle(.segmented).fixedSize()
            Spacer()
            Button(action, systemImage: "plus") { store.editing = Entry(kind, "") }
                .buttonStyle(PrimaryAction())
        }.controlSize(.large)
        let rows = store.list(kind).filter { kind != "Task" || archived || !$0.paused }
        if kind == "Task" && store.list("Task").contains(where: \.paused) {
            Toggle("Show archived tasks", isOn: $archived)
        }
        if rows.isEmpty {
            switch kind {
            case "Inbox":
                EmptyHint(
                    icon: "tray", title: "Your inbox is empty",
                    detail: "Use Add to Inbox anywhere. Open a saved idea here to turn it into a task or note.")
            case "Habit":
                EmptyHint(
                    icon: "repeat", title: "No habits yet", detail: "Add a routine and choose when it appears on Today."
                )
            default:
                EmptyHint(
                    icon: "checklist", title: "No tasks yet",
                    detail: "Add a task, then choose a date to include it in your daily plan.")
            }
        } else {
            if kind == "Inbox" { Text("Open an idea to turn it into a task or note.").foregroundStyle(.secondary) }
            LazyVStack(spacing: 2) {
                ForEach(rows) { item in
                    Row(store: store, item: item)
                    Divider()
                }
            }
        }
    }
}
