import Foundation
import Testing
import SwiftData
@testable import Trailmark

@MainActor struct SessionTests {
    func temporaryDirectory() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    }

    @Test func linkedReflection() throws {
        let folder = temporaryDirectory()
        defer { try? FileManager.default.removeItem(at:folder) }
        let store = try Store(directory: folder)
        let journey = store.add(Entry("Journey","Learn"))
        let task = store.add(Entry("Task","Read"))
        task.journey = journey.id
        store.start(task)
        store.start()
        store.finish()
        store.finish()
        let session = try #require(store.summary)
        store.draft = "Halfway"
        store.record(session)
        store.record(session)
        #expect(store.list("Session").count == 1)
        #expect(store.list("Note").count == 1)
        #expect(store.list("Note").first?.journey == journey.id)
        #expect(!task.done)
        #expect(!journey.done)
        let data = try JSONEncoder().encode(store.rows)
        let decoded = try JSONDecoder().decode([Entry].self,from:data)
        #expect(decoded.map(\.id) == store.rows.map(\.id))
    }

    @Test func recovery() throws {
        let folder = temporaryDirectory()
        defer { try? FileManager.default.removeItem(at:folder) }
        let store = try Store(directory: folder)
        store.start()
        store.anchor = SuspendingClock.now.advanced(by:.seconds(-600))
        store.tick()
        store.pause()
        let session = try #require(store.active)
        #expect(session.elapsed >= 600 && session.elapsed < 602)
        #expect(session.state == "paused")
        store.resume()
        store.pause()
        #expect(session.intervals.count == 2)
        let recovered = try Store(directory: folder)
        #expect(recovered.recovery)
        #expect(recovered.anchor == nil)
        #expect(recovered.active?.elapsed == session.elapsed)
    }

    @Test func modesAndBreaks() throws {
        let folder = temporaryDirectory()
        defer { try? FileManager.default.removeItem(at:folder) }
        let store = try Store(directory: folder)
        for mode in store.modes {
            store.mode = mode
            store.start()
            let s = try #require(store.active)
            #expect((s.minutes == 0) == (mode == "Flow"))
            store.finish()
        }
        store.start(rest:true)
        store.finish()
        #expect(store.list("Session").count == 4)
        #expect(store.list("Break").count == 1)
    }

    @Test func failedSaveCanRetry() throws {
        let folder = temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: folder) }
        var attempts = 0
        let store = try Store(directory: folder) { context in
            attempts += 1
            if attempts == 1 { throw CocoaError(.fileWriteOutOfSpace) }
            try context.save()
        }
        store.start()
        #expect(!store.error.isEmpty)
        store.save()
        #expect(store.error.isEmpty)
        let restored = try Store(directory: folder)
        #expect(restored.list("Session").count == 1)
        #expect(restored.active?.state == "paused")
    }

    @Test func legacyImportSurvivesRelaunch() throws {
        let folder = temporaryDirectory()
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let source = folder.appending(path: "Local.json")
        let plan = Entry("Plan", "Daily capacity")
        plan.minutes = 240
        plan.day = "2026-12-29"
        let task = Entry("Task", "Draft")
        let note = Entry("Note", "Progress")
        note.parent = task.id
        let data = try JSONEncoder().encode([plan, task, note])
        try data.write(to: source)
        let store = try Store(directory: folder)
        #expect(store.rows.count == 3)
        #expect(store.find(plan.id)?.minutes == 240)
        #expect(store.find(note.id)?.parent == task.id)
        #expect(try Data(contentsOf: source.appendingPathExtension("imported")) == data)
        store.find(plan.id)?.minutes = 180
        store.save()
        // Simulate termination between saving and moving the JSON file.
        try data.write(to: source)
        let reopened = try Store(directory: folder)
        #expect(reopened.rows.count == 3)
        #expect(reopened.find(plan.id)?.minutes == 180)
        #expect(!FileManager.default.fileExists(atPath: source.path))
    }

    @Test func deadlineAndContinuation() throws {
        let folder = temporaryDirectory()
        defer { try? FileManager.default.removeItem(at:folder) }
        let store = try Store(directory: folder)
        let task = store.add(Entry("Task","Work"))
        store.start(task)
        let first = try #require(store.active)
        first.minutes = 1
        store.anchor = SuspendingClock.now.advanced(by:.seconds(-65))
        store.tick()
        #expect(store.active == nil)
        #expect(first.elapsed == 60)
        store.start(rest:true)
        store.finish()
        store.continueWork()
        #expect(store.active?.parent == task.id)
        #expect(!task.done)
    }
}

@MainActor struct PresentationTests {
    @Test func exportPreservesLinkedRecords() throws {
        let store = try Store(inMemory: true)
        let journey = store.add(Entry("Journey", "Learn guitar"))
        let task = store.add(Entry("Task", "Practice"))
        task.journey = journey.id
        task.minutes = 30
        store.start(task)
        store.finish()
        let session = try #require(store.summary)
        store.draft = "First chord"
        store.markedComplete = true
        store.record(session)
        let json = try Archive(records: store.rows).json()
        let object = try #require(JSONSerialization.jsonObject(with: json) as? [String: Any])
        #expect(object["version"] as? Int == 1)
        let records = try #require(object["records"] as? [[String: Any]])
        #expect(records.count == 4)
        let exported = try #require(records.first { $0["kind"] as? String == "Task" })
        #expect(exported["journey"] as? String == journey.id.uuidString)
        #expect(exported["done"] as? Bool == true)
        #expect(exported["minutes"] as? Int == 30)
        #expect(!journey.done)
    }

    @Test func bundledScenesLoad() throws {
        #if SWIFT_PACKAGE
        let bundle = Bundle.module
        #else
        let bundle = Bundle.main
        #endif
        #expect(bundle.url(forResource: "AppIcon", withExtension: "icns") != nil)
        for name in ["AlpineCabin", "AlpinePanorama"] {
            let url = try #require(bundle.url(forResource: name, withExtension: "png"))
            #expect(FileManager.default.isReadableFile(atPath: url.path))
        }
    }
}
