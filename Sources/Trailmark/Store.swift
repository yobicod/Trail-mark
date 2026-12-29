import SwiftUI
import AVFoundation
import SwiftData
import UserNotifications

enum SchemaV1: VersionedSchema {
    static var versionIdentifier: Schema.Version { .init(1,0,0) }
    static var models: [any PersistentModel.Type] { [Entry.self] }

}
extension SchemaV1 {
    @Model
    final class Entry: Codable, Identifiable {
        @Attribute(.unique)
        var id = UUID()
        var kind: String
        var title: String
        var note = ""
        var created = Date()
        var day = ""
        var journey: UUID?
        var parent: UUID?
        var done = false
        var paused = false
        var minutes = 0
        var rank = 0
        var weekdays = [Int]()
        var elapsed = 0.0
        var mode = ""
        var state = ""
        var intervals = [Double]()
        var updated = Date()
        init(_ kind: String, _ title: String) {
            self.kind = kind
            self.title = title
        }
        enum CodingKeys: CodingKey {
            case id,kind,title,note,created,day,journey,parent,done,paused,minutes,rank,weekdays,elapsed,mode,state,intervals,updated
        }
        required init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            self.id = try c.decode(UUID.self, forKey: .id)
            self.kind = try c.decode(String.self, forKey: .kind)
            self.title = try c.decode(String.self, forKey: .title)
            self.note = try c.decode(String.self, forKey: .note)
            self.created = try c.decode(Date.self, forKey: .created)
            self.day = try c.decode(String.self, forKey: .day)
            self.journey = try c.decode(UUID?.self, forKey: .journey)
            self.parent = try c.decode(UUID?.self, forKey: .parent)
            self.done = try c.decode(Bool.self, forKey: .done)
            self.paused = try c.decode(Bool.self, forKey: .paused)
            self.minutes = try c.decode(Int.self, forKey: .minutes)
            self.rank = try c.decode(Int.self, forKey: .rank)
            self.weekdays = try c.decode([Int].self, forKey: .weekdays)
            self.elapsed = try c.decode(Double.self, forKey: .elapsed)
            self.mode = try c.decode(String.self, forKey: .mode)
            self.state = try c.decode(String.self, forKey: .state)
            self.intervals = try c.decode([Double].self, forKey: .intervals)
            self.updated = try c.decode(Date.self, forKey: .updated)
        }
        func encode(to encoder: Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(id,forKey:.id)
            try c.encode(kind,forKey:.kind)
            try c.encode(title,forKey:.title)
            try c.encode(note,forKey:.note)
            try c.encode(created,forKey:.created)
            try c.encode(day,forKey:.day)
            try c.encode(journey,forKey:.journey)
            try c.encode(parent,forKey:.parent)
            try c.encode(done,forKey:.done)
            try c.encode(paused,forKey:.paused)
            try c.encode(minutes,forKey:.minutes)
            try c.encode(rank,forKey:.rank)
            try c.encode(weekdays,forKey:.weekdays)
            try c.encode(elapsed,forKey:.elapsed)
            try c.encode(mode,forKey:.mode)
            try c.encode(state,forKey:.state)
            try c.encode(intervals,forKey:.intervals)
            try c.encode(updated,forKey:.updated)
        }
    }
}
typealias Entry = SchemaV1.Entry

enum Screen: String, CaseIterable {
    case today = "Today", focus = "Focus", activities = "Activities", atlas = "Atlas", journal = "Journal"
    var icon: String {
        switch self {
        case .today: "sun.max"
        case .focus: "timer"
        case .activities: "checklist"
        case .atlas: "mountain.2"
        case .journal: "book.closed"
        }
    }
}

@MainActor @Observable final class Store {
    let testing: Bool
    let context: ModelContext
    private let commit: (ModelContext) throws -> Void
    var rows: [Entry]
    var screen: Screen = .today
    var editing: Entry?
    var selected: UUID?
    var active: Entry?
    var summary: Entry?
    var error = ""
    var recovery = false
    var now = Date()
    var anchor: SuspendingClock.Instant?
    var baseline = 0.0
    var checkpoint = 0.0
    var mode = "Pomodoro"
    let modes = ["Pomodoro","Deep Work","Momentum","Flow"]
    var intention = ""
    var chime: AVAudioPlayer?
    func playChime() {
        guard !testing, UserDefaults.standard.bool(forKey:"sound") else { return }
        let url = URL(fileURLWithPath:"/System/Library/Sounds/Glass.aiff")
        chime = try? AVAudioPlayer(contentsOf:url)
        chime?.volume = 0.25
        chime?.play()
    }
    var prompt: Entry?
    var priorTask: Entry?
    var priorMode = "Pomodoro"
    var priorTitle = ""
    var reflectionSaved: UUID?
    var draft = ""
    var nextStep = ""
    var markedComplete = false
    func record(_ s: Entry) {
        guard reflectionSaved != s.id else { return }
        if markedComplete, let work = find(s.parent) {
            work.done = true
            work.updated = Date()
        }
        let note = add(Entry("Note",draft.isEmpty ? s.title : draft))
        note.note = nextStep
        note.parent = s.id
        note.journey = s.journey
        reflectionSaved = s.id
        save()
    }
    func continueWork() {
        if let s = summary, s.kind == "Session" {
            mode = s.mode
            intention = s.title
            start(find(s.parent))
        } else {
            mode = priorMode
            intention = priorTitle
            start(priorTask)
        }
    }
    var task: Entry?
    var adjustment = 0
    var day: String { Self.dayKey(now) }
    static func dayKey(_ date: Date) -> String {
        var calendar = Calendar(identifier:.gregorian)
        calendar.timeZone = .current
        let c = calendar.dateComponents([.year,.month,.day],from:date)
        return String(format:"%04d-%02d-%02d",c.year!,c.month!,c.day!)
    }
    init(
        directory: URL? = nil,
        inMemory: Bool = false,
        commit: @escaping (ModelContext) throws -> Void = { try $0.save() }
    ) throws {
        self.commit = commit
        testing = directory != nil || inMemory
        // Keep the original store path so existing installations retain their history.
        let root = directory ?? URL.applicationSupportDirectory.appending(path: "Pomo")
        let schema = Schema(versionedSchema: SchemaV1.self)
        let config: ModelConfiguration
        if inMemory {
            config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        } else {
            try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
            config = ModelConfiguration(schema: schema, url: root.appending(path: "Pomo.store"), cloudKitDatabase: .none)
        }
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        self.context = context
        context.autosaveEnabled = false
        if !inMemory {
            try Self.importLegacyFile(in: root, into: context)
        }
        rows = try context.fetch(FetchDescriptor<Entry>(sortBy: [SortDescriptor(\.created, order: .reverse)]))
        if let session = rows.first(where: { $0.state == "running" || $0.state == "paused" }) {
            mode = session.kind == "Session" ? session.mode : "Pomodoro"
            task = find(session.parent)
            active = session
            session.state = "paused"
            adjustment = Int(session.elapsed / 60)
            recovery = true
            screen = .focus
            save()
        }
    }
    private static func importLegacyFile(in directory: URL, into context: ModelContext) throws {
        let source = directory.appending(path: "Local.json")
        let files = FileManager.default
        guard files.fileExists(atPath: source.path) else { return }
        let entries = try JSONDecoder().decode([Entry].self, from: Data(contentsOf: source))
        // A previous launch may have saved the import before archiving the file.
        var ids = Set(try context.fetch(FetchDescriptor<Entry>()).map(\.id))
        for entry in entries where ids.insert(entry.id).inserted {
            context.insert(entry)
        }
        try context.save()
        var backup = source.appendingPathExtension("imported")
        if files.fileExists(atPath: backup.path) {
            backup = backup.appendingPathExtension(UUID().uuidString)
        }
        try files.moveItem(at: source, to: backup)
    }

    func list(_ kind:String) -> [Entry] {
        rows.filter { $0.kind == kind }.sorted { $0.rank < $1.rank }
    }
    func find(_ id:UUID?) -> Entry? { rows.first { $0.id == id } }
    @discardableResult func add(_ item:Entry) -> Entry {
        context.insert(item)
        rows.insert(item,at:0)
        return item
    }
    func save() {
        do {
            try commit(context)
            error = ""
        }
        catch { self.error = error.localizedDescription }
    }
    func remove(_ item:Entry) {
        for row in rows {
            if row.parent == item.id { row.parent = nil }
            if row.journey == item.id { row.journey = nil }
        }
        if prompt === item { prompt = nil }
        if selected == item.id { selected = nil }
        if priorTask === item { priorTask = nil }
        if task === item { task = nil }
        if summary === item { summary = nil }
        rows.removeAll { $0.id == item.id }
        context.delete(item)
        save()
    }
    var deletionBlocker: String? {
        if active != nil { return "Finish or discard the current session or break first." }
        if editing != nil { return "Close the record editor first." }
        if !error.isEmpty { return "Retry the pending save first." }
        return nil
    }

    enum DeletionError: LocalizedError {
        case unavailable(String)
        var errorDescription: String? {
            switch self { case .unavailable(let message): message }
        }
    }

    func deleteAllRecords(confirmedIDs: Set<UUID>) throws {
        if let reason = deletionBlocker { throw DeletionError.unavailable(reason) }
        guard confirmedIDs == Set(rows.map(\.id)) else {
            throw DeletionError.unavailable("Records changed. Review the new count and try again.")
        }
        // Rollback must only affect this deletion, never unrelated pending edits.
        if context.hasChanges { try commit(context) }
        for row in rows { context.delete(row) }
        do {
            try commit(context)
        } catch {
            context.rollback()
            throw error
        }
        rows.removeAll()
        summary = nil
        prompt = nil
        task = nil
        priorTask = nil
        selected = nil
        reflectionSaved = nil
        draft = ""
        nextStep = ""
        intention = ""
        priorTitle = ""
        markedComplete = false
        adjustment = 0
        baseline = 0
        checkpoint = 0
        recovery = false
        cancelAlert()
    }

    func duration(_ name:String) -> Int {
        if name == "Flow" { return 0 }
        let value = UserDefaults.standard.integer(forKey:name)
        return value > 0 ? value : (name == "Pomodoro" ? 25 : name == "Deep Work" ? 60 : 5)
    }
    func start(_ work:Entry? = nil, rest:Bool = false, show:Bool = true) {
        guard active == nil else { if show { screen = .focus }; return }
        let name = rest ? "Break" : mode
        let title = rest ? name : work?.title ?? (intention.isEmpty ? name : intention)
        prompt = nil
        let item = add(Entry(rest ? "Break" : "Session",title))
        item.mode = name
        item.minutes = duration(name)
        item.parent = rest ? priorTask?.id : work?.id
        item.journey = work?.journey
        active = item
        if !rest {
            priorTask = work
            priorTitle = title
            priorMode = name
        }
        task = work
        summary = nil
        intention = ""
        if show { screen = .focus }
        resume()
    }
    func resume() {
        guard let s = active, anchor == nil else { return }
        recovery = false
        baseline = s.elapsed
        checkpoint = baseline
        anchor = .now
        s.state = "running"
        save()
        schedule()
    }
    func tick() {
        now = Date()
        guard let s = active, let anchor else { return }
        let delta = anchor.duration(to:.now).components
        s.elapsed = baseline + Double(delta.seconds) + Double(delta.attoseconds)/1e18
        if s.minutes > 0 && s.elapsed >= Double(s.minutes*60) {
            s.elapsed = Double(s.minutes*60)
            playChime()
            finish()
        } else if s.elapsed - checkpoint >= 15 {
            checkpoint = s.elapsed
            s.updated = now
            save()
        }
    }
    func pause() {
        guard let s = active, anchor != nil else { return }
        tick()
        guard active != nil else { return }
        s.intervals.append(s.elapsed-baseline)
        anchor = nil
        s.state = "paused"
        s.updated = Date()
        save()
        cancelAlert()
    }
    func finish() {
        guard let s = active else { return }
        if let anchor {
            let duration = anchor.duration(to:.now).components
            let seconds = Double(duration.seconds) + Double(duration.attoseconds) / 1e18
            s.elapsed = baseline + seconds
            if s.minutes > 0 { s.elapsed = min(s.elapsed,Double(s.minutes * 60)) }
            s.intervals.append(s.elapsed-baseline)
        }
        anchor = nil
        s.state = "finished"
        s.updated = Date()
        active = nil
        recovery = false
        draft = ""
        nextStep = ""
        markedComplete = false
        summary = s
        save()
        cancelAlert()
    }
    func cancelAlert() {
        if !testing, Bundle.main.bundleIdentifier != nil {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers:["timer"])
        }
    }
    func schedule() {
        cancelAlert()
        guard !testing, Bundle.main.bundleIdentifier != nil, UserDefaults.standard.bool(forKey:"alerts"),
              let s = active, s.minutes > 0, anchor != nil else { return }
        let content = UNMutableNotificationContent()
        content.title = s.mode + " complete"

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval:max(1,Double(s.minutes*60)-s.elapsed),repeats:false)
        UNUserNotificationCenter.current().add(.init(identifier:"timer",content:content,trigger:trigger))
    }
    func clock(_ s:Entry) -> String {
        let n = s.minutes == 0 ? Int(s.elapsed) : max(0,s.minutes*60-Int(s.elapsed))
        return String(format:"%02d:%02d",n/60,n%60)
    }
}
