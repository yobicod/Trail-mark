import Foundation
import SwiftData
import Testing
@testable import Trailmark

@MainActor struct TrendsTests {
    @Test func focusDatesAndCorrections() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "America/Los_Angeles"))
        let now = try #require(calendar.date(from: DateComponents(year: 2026, month: 3, day: 10, hour: 12)))
        let store = try Store(inMemory: true)
        func session(_ daysAgo: Int, _ kind: String = "Session", _ state: String = "finished") -> Entry {
            let row = store.add(Entry(kind, "Example"))
            row.created = calendar.date(byAdding: .day, value: -daysAgo, to: now)!
            row.elapsed = 90
            row.state = state
            return row
        }
        let oldest = session(6)
        let latest = session(0)
        _ = session(7)
        _ = session(30)
        _ = session(-1)
        _ = session(1, "Break")
        _ = session(3, "Session", "paused")
        _ = session(2, "Session", "running")
        store.save()
        func series(_ metric: TrendMetric, _ range: TrendRange = .week) -> TrendSeries {
            TrendSeries(store.rows, metric: metric, range: range, today: now, calendar: calendar)
        }
        #expect(series(.focus).points.map(\.value) == [1.5, 0, 0, 0, 0, 0, 1.5])
        #expect(series(.sessions).total == 2)
        #expect(series(.sessions, .month).total == 3)
        #expect(series(.sessions, .all).total == 4)
        latest.elapsed = 120
        #expect(series(.focus).total == 3.5)
        let note = store.add(Entry("Note", "Reflection"))
        note.parent = oldest.id
        store.remove(oldest)
        #expect(note.parent == nil)
        #expect(store.find(note.id) != nil)
        #expect(series(.focus).total == 2)
    }

    @Test func completionAndCheckInDates() throws {
        let calendar = Calendar(identifier: .gregorian)
        let now = Date()
        let task = Entry("Task", "Read")
        let milestone = Entry("Milestone", "Finish a book")
        let check = Entry("Check", "Walk")
        let old = Entry("Check", "Walk")
        old.created = try #require(calendar.date(byAdding: .month, value: -4, to: now))
        task.created = old.created
        task.done = true
        milestone.done = true
        func trend(_ metric: TrendMetric, _ range: TrendRange = .week) -> TrendSeries {
            TrendSeries([task, milestone, check, old], metric: metric, range: range, today: now, calendar: calendar)
        }
        #expect(trend(.tasks).total == 1)
        task.done = false
        #expect(trend(.tasks).total == 0)
        #expect(trend(.milestones).total == 1)
        #expect(trend(.habits).total == 1)
        #expect(trend(.habits, .all).points.map(\.value) == [1, 0, 0, 0, 1])
        old.created = try #require(calendar.date(byAdding: .year, value: -3, to: now))
        #expect(trend(.habits, .all).points.map(\.value) == [1, 0, 0, 1])
    }

    @Test func clearingRequiresCurrentConfirmationAndIdleStore() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = try Store(directory: folder)
        let task = store.add(Entry("Task", "Read"))
        store.start(task)
        let ids = Set(store.rows.map(\.id))
        #expect(throws: Store.DeletionError.self) { try store.deleteAllRecords(confirmedIDs: ids) }
        store.pause()
        #expect(throws: Store.DeletionError.self) { try store.deleteAllRecords(confirmedIDs: ids) }
        store.finish()
        store.editing = task
        #expect(throws: Store.DeletionError.self) { try store.deleteAllRecords(confirmedIDs: ids) }
        store.editing = nil
        store.draft = "Done"
        store.record(try #require(store.summary))
        #expect(throws: Store.DeletionError.self) { try store.deleteAllRecords(confirmedIDs: ids) }
        #expect(store.rows.count == 3)
        try store.deleteAllRecords(confirmedIDs: Set(store.rows.map(\.id)))
        #expect(store.rows.isEmpty && store.summary == nil && store.draft.isEmpty)
        #expect(store.reflectionSaved == nil && store.task == nil && store.priorTask == nil)
        let reopened = try Store(directory: folder)
        #expect(reopened.rows.isEmpty)
    }

    @Test func failedDeletionRollsBack() throws {
        var fail = false
        let store = try Store(inMemory: true) { context in
            if fail { throw CocoaError(.fileWriteOutOfSpace) }
            try context.save()
        }
        let id = store.add(Entry("Task", "Read")).id
        store.save()
        fail = true
        #expect(throws: CocoaError.self) { try store.deleteAllRecords(confirmedIDs: [id]) }
        #expect(store.find(id)?.title == "Read")
        #expect(try store.context.fetchCount(FetchDescriptor<Entry>()) == 1)
        fail = false
        try store.deleteAllRecords(confirmedIDs: [id])
        #expect(try store.context.fetchCount(FetchDescriptor<Entry>()) == 0)
    }
}
