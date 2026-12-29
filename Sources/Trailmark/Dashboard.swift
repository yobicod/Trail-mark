import SwiftUI

struct Today: View {
    @Bindable var store: Store
    let width: CGFloat
    @LocalState private var showBudget = false
    var plan: Entry? { store.list("Plan").first { $0.day == store.day } }
    var tasks: [Entry] { store.list("Task").filter { $0.day == store.day && !$0.done && !$0.paused } }
    var habits: [Entry] {
        store.list("Habit").filter {
            !$0.paused
                && ($0.weekdays.isEmpty || $0.weekdays.contains(Calendar.current.component(.weekday, from: store.now)))
        }
    }
    var body: some View {
        if width >= 650 {
            HStack(alignment: .top, spacing: Style.inset) {
                planner.accessibilityElement(children: .contain).frame(maxWidth: .infinity, alignment: .leading)
                Divider()
                Start(store: store).accessibilityElement(children: .contain).frame(width: min(410, width * 0.425))
            }
        } else {
            Start(store: store).frame(maxWidth: 390).frame(maxWidth: .infinity)
            Divider()
            planner
        }
    }

    private var planner: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today’s plan").font(Style.section)
                Spacer()
                Button("Add task", systemImage: "plus") {
                    let row = Entry("Task", "")
                    row.day = store.day
                    store.editing = row
                }
            }
            budgetControl
            if tasks.isEmpty {
                EmptyHint(
                    icon: "checklist", title: "No tasks planned",
                    detail: "Add a task or start a focus session without one.")
            }
            ForEach(tasks) { item in
                Row(store: store, item: item)
            }
            Divider().padding(.vertical, 8)
            HStack {
                Text("Habits").font(Style.section)
                Spacer()
                Button("Add habit", systemImage: "plus") { store.editing = Entry("Habit", "") }
            }
            if habits.isEmpty {
                Text(
                    store.list("Habit").isEmpty ? "Add a routine to check off here." : "No habits scheduled for today."
                )
                .foregroundStyle(.secondary)
            }
            ForEach(habits) { habit in Row(store: store, item: habit) }
            Divider().padding(.vertical, 8)
            if let journey = store.list("Journey").first(where: { !$0.paused && !$0.done }) {
                Button {
                    store.selected = journey.id
                    store.screen = .atlas
                } label: {
                    HStack {
                        Label(journey.title, systemImage: "mountain.2").font(.headline)
                        Spacer()
                        Image(systemName: "chevron.right")
                    }.contentShape(Rectangle())
                }.buttonStyle(.plain).help("View journey")
                if let next = store.list("Milestone").first(where: { $0.journey == journey.id && !$0.done }) {
                    Text("Next milestone · " + next.title).foregroundStyle(.secondary)
                }
            } else {
                Button("Create journey", systemImage: "mountain.2") { store.editing = Entry("Journey", "") }
                    .buttonStyle(.plain).foregroundStyle(.secondary).help("Track a goal with milestones")
            }
        }
    }

    private var budgetControl: some View {
        let budget = plan?.minutes ?? 0
        let total = tasks.reduce(0) { $0 + $1.minutes }
        let unknown = tasks.filter { $0.minutes == 0 }.count
        let balance = "\(abs(budget - total)) min " + (total > budget ? "over budget" : "available")
        return VStack(alignment: .leading, spacing: 5) {
            Button {
                showBudget = true
            } label: {
                HStack(spacing: 7) {
                    Text(
                        budget > 0
                            ? "\(total) min planned · " + balance
                            : (total > 0 ? "\(total) min planned · " : "") + "Set time budget")
                    Image(systemName: "pencil")
                }
            }.buttonStyle(.plain).foregroundStyle(.secondary)
                .help("Edit today’s time budget").accessibilityIdentifier("budget")
                .popover(isPresented: $showBudget) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Today’s time budget").font(.headline)
                        Text("Compare task estimates with the time you have. This doesn’t change the timer.")
                            .foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                        Stepper(
                            budget == 0 ? "No budget" : "\(budget) min",
                            value: Binding(
                                get: { budget },
                                set: { value in
                                    let row = plan ?? store.add(Entry("Plan", "Daily capacity"))
                                    row.day = store.day
                                    row.minutes = value
                                    store.save()
                                }), in: 0...1440, step: 15)
                        if budget > 0 { ProgressView(value: Double(min(total, budget)), total: Double(budget)) }
                    }.frame(width: 240).padding()
                }
            if unknown > 0 { Text("\(unknown) without an estimate").font(.callout).foregroundStyle(.secondary) }
        }
    }
}

struct Trail: View {
    let store: Store
    let journey: Entry
    @Environment(\.accessibilityReduceMotion) var reduced
    var body: some View {
        let steps = store.list("Milestone").filter { $0.journey == journey.id }
        let current = steps.first { !$0.done }
        Landscape(trail: true).frame(height: 150)
            .overlay(RoundedRectangle(cornerRadius: Style.radius).fill(.black.opacity(0.28)))
            .overlay {
                GeometryReader { geo in
                    let width = geo.size.width
                    Path { path in
                        path.move(to: CGPoint(x: 16, y: 94))
                        path.addCurve(
                            to: CGPoint(x: width - 16, y: 30), control1: CGPoint(x: width * 0.35, y: 14),
                            control2: CGPoint(x: width * 0.65, y: 110))
                    }.stroke(.white.opacity(0.85), style: StrokeStyle(lineWidth: 3, dash: [5, 4]))
                    ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                        let t = Double(index) / Double(max(1, steps.count - 1))
                        let u = 1 - t
                        let x =
                            16 * u * u * u + 1.05 * width * u * u * t + 1.95 * width * u * t * t + (width - 16) * t * t
                            * t
                        let y = 94 * u * u * u + 42 * u * u * t + 330 * u * t * t + 30 * t * t * t
                        Image(
                            systemName: step.done
                                ? "checkmark.circle.fill" : step === current ? "location.circle.fill" : "circle"
                        )
                        .font(.title2).foregroundStyle(.white).background(.black.opacity(0.7), in: Circle())
                        .position(x: x, y: y).accessibilityLabel(
                            step.title + (step.done ? ", completed" : step === current ? ", next" : ", upcoming"))
                    }
                }
            }.animation(reduced ? nil : .easeInOut, value: current?.id)
        if let current { Text("Next · " + current.title).font(.callout) }
    }
}
struct Atlas: View {
    @Bindable var store: Store
    var body: some View {
        let journeys = store.list("Journey")
        if let journey = store.find(store.selected) ?? journeys.first {
            HStack {
                Picker(
                    "Journey",
                    selection: Binding(get: { store.selected ?? journeys.first?.id }, set: { store.selected = $0 })
                ) {
                    ForEach(journeys) { Text($0.title).tag(Optional($0.id)) }
                }.fixedSize(horizontal: false, vertical: true).frame(maxWidth: 360, alignment: .leading)
                Spacer()
                Button("New journey", systemImage: "plus") { store.editing = Entry("Journey", "") }
            }.controlSize(.large)
            Row(store: store, item: journey)
            Trail(store: store, journey: journey)
            HStack {
                Text("Milestones").font(Style.section)
                Spacer()
                Button("Add milestone", systemImage: "plus") {
                    let row = Entry("Milestone", "")
                    row.journey = journey.id
                    store.editing = row
                }.buttonStyle(PrimaryAction())
            }
            let steps = store.list("Milestone").filter { $0.journey == journey.id }
            if steps.isEmpty {
                Text("Add a milestone to mark the next result you want to reach.").foregroundStyle(.secondary)
            }
            VStack(spacing: 4) {
                ForEach(steps) { item in Row(store: store, item: item) }
            }
            Divider()
            Text("Linked work").font(Style.section)
            let linked = store.rows.filter { $0.journey == journey.id && $0.kind != "Milestone" }
            if linked.isEmpty {
                Text("Choose this journey when editing a task, habit or note to see it here.").foregroundStyle(
                    .secondary)
            }
            ForEach(linked) { item in History(store: store, item: item) }
        } else {
            Landscape(trail: true).frame(height: 176)
            EmptyHint(
                icon: "mountain.2", title: "Create your first journey",
                detail: "Choose a goal, like learning a language. Add milestones and link tasks as you go.")
            Button("New journey", systemImage: "plus") { store.editing = Entry("Journey", "") }
                .buttonStyle(PrimaryAction())
        }
    }
}

struct History: View {
    @LocalState private var confirmDelete = false
    let store: Store
    let item: Entry
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label(item.kind == "Check" ? "Habit check-in" : item.kind, systemImage: item.symbol)
                Text((item.done ? item.updated : item.created).formatted(date: .omitted, time: .shortened))
                if store.screen == .journal, let journey = store.find(item.journey) {
                    Text("· " + journey.title)
                }
            }.foregroundStyle(.secondary).font(.callout)
            if ["Task", "Habit", "Note", "Milestone", "Journey"].contains(item.kind) {
                Row(store: store, item: item)
            } else {
                HStack {
                    Text(item.title).font(.headline)
                    Spacer()
                    if item.kind == "Session" || item.kind == "Break" {
                        Text(item.mode + " · " + item.elapsedText).foregroundStyle(.secondary)
                        if item.state == "finished" {
                            Button("Edit time") { store.editing = item }.help("Correct or delete this record")
                        }
                    }
                    if item.kind == "Check" || item.state == "finished" {
                        Button("Delete record", systemImage: "trash", role: .destructive) { confirmDelete = true }
                            .buttonStyle(.borderless).labelStyle(.iconOnly)
                            .accessibilityLabel("Delete " + item.title)
                            .help("Delete this record")
                    }
                }
            }
            Divider().padding(.top, 8)
        }.confirmRemoval(of: item, in: store, isPresented: $confirmDelete)
    }
}

struct Journal: View {
    let store: Store
    var body: some View {
        let records = store.rows.filter { $0.state == "finished" || $0.done || ["Note", "Check"].contains($0.kind) }
        let days = Dictionary(grouping: records) { Calendar.current.startOfDay(for: $0.done ? $0.updated : $0.created) }
        HStack {
            Label("Activity trends", systemImage: "chart.bar").font(Style.section)
            Spacer()
            Button("Record accomplishment", systemImage: "plus") { store.editing = Entry("Note", "") }
                .buttonStyle(PrimaryAction())
        }
        Trends(records: records, today: Calendar.current.startOfDay(for: store.now))
        Text("History").font(Style.section)
        if records.isEmpty {
            Text("Record an accomplishment or finish a session to start your journal.").foregroundStyle(.secondary)
        }
        ForEach(days.keys.sorted(by: >), id: \.self) { day in
            Text(day.formatted(date: .long, time: .omitted)).font(.headline)
            ForEach(days[day] ?? []) { item in History(store: store, item: item) }
        }
    }
}
