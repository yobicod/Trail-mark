import SwiftUI

struct Editor:View {
    let store:Store
    let item:Entry
    @Environment(\.dismiss) var dismiss
    @LocalState var title = ""
    @LocalState var kind = ""
    @LocalState var note = ""
    @LocalState var day = ""
    @LocalState var minutes = 0
    @LocalState var journey:UUID?
    @LocalState var parent:UUID?
    @LocalState var days = Set<Int>()
    @LocalState var confirm = false
    @LocalState var paused = false
    @LocalState var seconds = 0
    @LocalState var due = Date()
    var body:some View {
        Form {
            Text(kind).font(.title.bold())
            TextField("Title",text:$title)
            if item.kind == "Inbox" {
                Picker("Keep as",selection:$kind) {
                    ForEach(["Inbox","Task","Note"],id:\.self) { Text($0) }
                }
            }
            TextField(kind == "Note" ? "Next step" : "Details",text:$note,axis:.vertical)
            if kind == "Session" || kind == "Break" {
                TextField("Recorded seconds",value:$seconds,format:.number)
            }
            if kind == "Task" {
                TextField("Minutes (0 = unestimated)",value:$minutes,format:.number)
                Toggle("Schedule",isOn:Binding(get:{ !day.isEmpty },set:{ day = $0 ? store.day : "" }))
                if !day.isEmpty { DatePicker("Plan for",selection:$due,displayedComponents:.date) }
                Picker("Subtask of",selection:$parent) {
                    Text("None").tag(nil as UUID?)
                    ForEach(store.list("Task").filter { $0.id != item.id && $0.parent == nil }) { row in
                        Text(row.title).tag(Optional(row.id))
                    }
                }
            }
            if kind == "Habit" {
                Text("Repeat · leave empty for every day")
                HStack {
                    ForEach(1...7,id:\.self) { n in
                        Toggle(Calendar.current.shortWeekdaySymbols[n-1],isOn:Binding(
                            get:{ days.contains(n) },
                            set:{ if $0 { days.insert(n) } else { days.remove(n) } }
                        )).toggleStyle(.button)
                    }
                }
            }
            if kind == "Habit" || kind == "Journey" { Toggle("Paused",isOn:$paused) }
            if kind != "Journey" {
                Picker("Journey",selection:$journey) {
                    if kind != "Milestone" { Text("None").tag(nil as UUID?) }
                    ForEach(store.list("Journey")) { row in Text(row.title).tag(Optional(row.id)) }
                }
            }
            HStack {
                if store.find(item.id) != nil {
                    Button("Delete",role:.destructive) { confirm = true }
                }
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Save") { commit() }.keyboardShortcut(.defaultAction)
                    .disabled(title.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty || minutes < 0 || minutes > 100000)
            }
        }.formStyle(.grouped).frame(width:500,height:475)
        .confirmationDialog("Delete this record permanently? Linked records will remain.",isPresented:$confirm,titleVisibility:.visible) {
            Button("Delete",role:.destructive) { store.remove(item); dismiss() }
        }
        .onAppear {
            title = item.title
            kind = item.kind
            note = item.note
            minutes = item.minutes
            seconds = Int(item.elapsed)
            day = item.day
            let formatter = DateFormatter()
            formatter.calendar = Calendar(identifier:.gregorian)
            formatter.dateFormat = "yyyy-MM-dd"
            due = formatter.date(from:day) ?? Date()
            journey = item.journey
            parent = item.parent
            days = Set(item.weekdays)
            paused = item.paused
        }
    }
    func commit() {
        if store.find(item.id) == nil {
            item.rank = (store.list(kind).last?.rank ?? -1) + 1
            store.add(item)
        }
        if kind == "Session" || kind == "Break" {
            item.elapsed = Double(max(0,seconds))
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
        dismiss()
    }
}

struct Row:View {
    let store:Store
    let item:Entry
    var check:Entry? { store.list("Check").first { $0.parent == item.id && $0.day == store.day } }
    var checked:Bool { item.kind == "Habit" ? check != nil : item.done }
    var body:some View {
        HStack(spacing:12) {
            if ["Task","Habit","Milestone","Journey"].contains(item.kind) {
                Button(checked ? "Reopen" : "Complete",systemImage:checked ? "checkmark.circle.fill" : "circle") {
                    if item.kind == "Habit" {
                        if let check { store.remove(check) }
                        else {
                            let row = store.add(Entry("Check",item.title))
                            row.day = store.day
                            row.parent = item.id
                            row.journey = item.journey
                        }
                    } else {
                        item.done.toggle()
                        item.updated = Date()
                        if item.done && store.active == nil && ["Task","Milestone"].contains(item.kind) {
                            store.prompt = item
                        }
                    }
                    store.save()
                }.labelStyle(.iconOnly)
            }
            VStack(alignment:.leading,spacing:4) {
                Text(item.title).strikethrough(checked)
                if !item.note.isEmpty { Text(item.note).foregroundStyle(.secondary) }
                if let parent = store.find(item.parent), item.kind == "Task" { Text(parent.title).font(.caption) }
                if item.paused { Text(item.kind == "Task" ? "Archived" : "Paused").font(.caption) }
            }
            Spacer()
            if item.kind == "Task" {
                if !item.day.isEmpty && store.screen != .today { Text(item.day).font(.caption) }
                Text(item.minutes == 0 ? "—" : "\(item.minutes)m").foregroundStyle(.secondary)
                Button("Start focus",systemImage:"play.fill") { store.start(item) }.labelStyle(.iconOnly).disabled(store.active != nil)
            }
            Button("Edit",systemImage:"pencil") { store.editing = item }.labelStyle(.iconOnly)
            Menu {
                if item.kind == "Task" {
                    Button("Plan today") { item.day = store.day; store.save() }
                    Button("Defer until tomorrow") {
                        item.day = Store.dayKey(Calendar.current.date(byAdding:.day,value:1,to:store.now)!)
                        store.save()
                    }
                    Button("Select for Focus") { store.task = item; store.screen = .today }
                }
                if item.kind == "Task" {
                    Button(item.paused ? "Unarchive" : "Archive") {
                        item.paused.toggle()
                        store.save()
                    }
                }
                Button("Move to top") {
                    item.rank = (store.list(item.kind).first?.rank ?? 0)-1
                    store.save()
                }
            } label: { Image(systemName:"ellipsis") }.menuIndicator(.hidden).fixedSize()
        }.buttonStyle(.borderless).padding(.vertical,5)
    }
}

struct Activities:View {
    let store:Store
    @LocalState var archived = false
    var body: some View {
        Toggle("Show archived tasks",isOn:$archived)
        ForEach(["Inbox","Task","Habit"],id:\.self) { kind in
            VStack(alignment:.leading) {
                HStack {
                    Text(kind == "Inbox" ? kind : kind+"s").font(.title2.bold())
                    Spacer()
                    Button("Add",systemImage:"plus") { store.editing = Entry(kind,"") }
                }
                ForEach(store.list(kind).filter { kind != "Task" || archived || !$0.paused }) { item in Row(store:store,item:item) }
            }.panel()
        }
    }
}
