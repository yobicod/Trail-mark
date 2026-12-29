import SwiftUI
import Charts

struct Today:View {
    @Bindable var store:Store
    @LocalState var capture = ""
    var plan:Entry? { store.list("Plan").first { $0.day == store.day } }
    var tasks:[Entry] { store.list("Task").filter { $0.day == store.day && !$0.done && !$0.paused } }
    var body:some View {
        HStack(spacing:20) {
            VStack(alignment:.leading,spacing:12) {
                Text(store.now.formatted(date:.complete,time:.omitted)).foregroundStyle(.secondary)
                Start(store:store)
            }.frame(maxWidth:.infinity,alignment:.leading)
            Landscape().frame(width:215,height:148)
        }.panel()
        HStack(alignment:.top,spacing:18) {
            VStack(alignment:.leading,spacing:14) {
                Text("Daily plan").font(.title2.bold())
                let budget = plan?.minutes ?? 0
                let total = tasks.reduce(0) { $0 + $1.minutes }
                Stepper(budget == 0 ? "Set capacity" : "Capacity · \(budget) min",value:Binding(get:{ budget },set:{ value in
                    let row = plan ?? store.add(Entry("Plan","Daily capacity"))
                    row.day = store.day
                    row.minutes = value
                    store.save()
                }),in:0...1440,step:15)
                if budget > 0 {
                    ProgressView(value:Double(min(total,budget)),total:Double(budget))
                    Text("\(abs(budget-total)) min " + (total > budget ? "over capacity" : "available"))
                }
                Text("\(total) min planned · \(tasks.filter { $0.minutes == 0 }.count) unestimated").foregroundStyle(.secondary)
                ForEach(tasks) { item in Row(store:store,item:item) }
                Button("Plan a task",systemImage:"plus") {
                    let row = Entry("Task","")
                    row.day = store.day
                    store.editing = row
                }
                Divider()
                TextField("Quick capture to Inbox",text:$capture).onSubmit {
                    guard !capture.isEmpty else { return }
                    store.add(Entry("Inbox",capture))
                    store.save()
                    capture = ""
                }.textFieldStyle(.roundedBorder)
            }.panel()
            VStack(alignment:.leading,spacing:16) {
                VStack(alignment:.leading) {
                    Text("Journey").font(.title2.bold())
                    if let journey = store.list("Journey").first(where:{ !$0.paused && !$0.done }) {
                        Text(journey.title)
                        Trail(store:store,journey:journey)
                        Button("View Journey") { store.selected = journey.id; store.screen = .atlas }
                    } else { Button("Create journey") { store.editing = Entry("Journey","") } }
                }.panel()
                VStack(alignment:.leading) {
                    Text("Habits").font(.title2.bold())
                    ForEach(store.list("Habit").filter {
                        !$0.paused && ($0.weekdays.isEmpty || $0.weekdays.contains(Calendar.current.component(.weekday,from:store.now)))
                    }) { habit in Row(store:store,item:habit) }
                    Button("Add habit") { store.editing = Entry("Habit","") }
                }.panel()
            }.frame(width:265)
        }
    }
}
struct Trail:View {
    let store:Store
    let journey:Entry
    @Environment(\.accessibilityReduceMotion) var reduced
    var body:some View {
        let steps = store.list("Milestone").filter { $0.journey == journey.id }
        let current = steps.first { !$0.done }
        Landscape().frame(height:120)
            .overlay(RoundedRectangle(cornerRadius: 20).fill(.black.opacity(0.28)))
            .overlay {
            GeometryReader { geo in
                let width = geo.size.width
                Path { path in
                    path.move(to:CGPoint(x:16,y:94))
                    path.addCurve(to:CGPoint(x:width-16,y:30),control1:CGPoint(x:width*0.35,y:14),control2:CGPoint(x:width*0.65,y:110))
                }.stroke(.white.opacity(0.85),style:StrokeStyle(lineWidth:3,dash:[5,4]))
                ForEach(Array(steps.enumerated()),id:\.element.id) { index,step in
                    let t = Double(index)/Double(max(1,steps.count-1))
                    let u = 1-t
                    let x = 16*u*u*u + 1.05*width*u*u*t + 1.95*width*u*t*t + (width-16)*t*t*t
                    let y = 94*u*u*u + 42*u*u*t + 330*u*t*t + 30*t*t*t
                    Image(systemName:step.done ? "checkmark.circle.fill" : step === current ? "location.circle.fill" : "circle")
                        .font(.title2).foregroundStyle(.white).background(.teal,in:Circle())
                        .position(x:x,y:y).accessibilityLabel(step.title)
                }
            }
        }.animation(reduced ? nil : .easeInOut,value:current?.id)
        if let current { Text("Next · " + current.title).font(.callout) }
    }
}
struct Atlas:View {
    @Bindable var store:Store
    var body:some View {
        let journeys = store.list("Journey")
        HStack {
            Picker("Journey",selection:Binding(get:{ store.selected ?? journeys.first?.id },set:{ store.selected = $0 })) {
                ForEach(journeys) { Text($0.title).tag(Optional($0.id)) }
            }
            Button("New journey") { store.editing = Entry("Journey","") }
        }
        if let journey = store.find(store.selected) ?? journeys.first {
            Row(store:store,item:journey)
            Trail(store:store,journey:journey)
            Button("Add milestone",systemImage:"plus") {
                let row = Entry("Milestone","")
                row.journey = journey.id
                store.editing = row
            }
            ForEach(store.list("Milestone").filter { $0.journey == journey.id }) { item in
                Row(store:store,item:item)
            }
            Divider()
            Text("Linked work").font(.title2.bold())
            ForEach(store.rows.filter { $0.journey == journey.id && $0.kind != "Milestone" }) { item in
                History(store:store,item:item)
            }
        } else { ContentUnavailableView("Create your first journey",systemImage:"mountain.2") }
    }
}
struct History:View {
    let store:Store
    let item:Entry
    var body:some View {
        VStack(alignment:.leading) {
            Text(item.kind + " · " + (item.done ? item.updated : item.created).formatted()).font(.caption).foregroundStyle(.secondary)
            if ["Task","Habit","Note","Milestone"].contains(item.kind) { Row(store:store,item:item) }
            else {
                Text(item.title)
                if item.kind == "Session" || item.kind == "Break" {
                    if item.state == "finished" {
                        Button("Correct or delete") { store.editing = item }
                    }
                    Text("\(item.mode) · \(Int(item.elapsed)/60)m \(Int(item.elapsed)%60)s").foregroundStyle(.secondary)
                }
            }
        }.panel()
    }
}
struct Journal:View {
    let store:Store
    var body:some View {
        Button("Record accomplishment",systemImage:"plus") { store.editing = Entry("Note","") }
        let sessions = store.list("Session").filter { $0.state == "finished" }
        if !sessions.isEmpty {
            Text("Focus minutes by day").font(.headline)
            Chart(sessions) { s in
                BarMark(x:.value("Day",s.created,unit:.day),y:.value("Minutes",s.elapsed/60))
            }.frame(height:125).foregroundStyle(.teal)
        }
        ForEach(store.rows.filter { $0.state == "finished" || $0.done || ["Note","Check"].contains($0.kind) }) { item in
            History(store:store,item:item)
        }
    }
}
