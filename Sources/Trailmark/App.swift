import Combine
import SwiftData
import SwiftUI
import UserNotifications

typealias LocalState<Value> = SwiftUI.State<Value>

@MainActor final class Delegate: NSObject, NSApplicationDelegate {
    var store: Store?
    var timer: AnyCancellable?
    func connect(_ store: Store) {
        guard timer == nil else { return }
        self.store = store
        timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect().sink { _ in store.tick() }
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(sleeping), name: NSWorkspace.willSleepNotification, object: nil)
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }
    @objc func sleeping() { store?.pause() }
    func applicationWillTerminate(_ notification: Notification) {
        store?.pause()
        store?.save()
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }
}

@main struct TrailmarkApp: App {
    @NSApplicationDelegateAdaptor(Delegate.self) var delegate
    @LocalState var store: Store?
    let failure: String
    init() {
        do {
            let isolated = ProcessInfo.processInfo.arguments.contains("--ui-testing")
            let testHost = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
            _store = State(initialValue: try Store(inMemory: isolated || testHost))
            failure = ""
        } catch { failure = error.localizedDescription }
    }
    var body: some Scene {
        Window("Trailmark", id: "main") {
            if let store {
                Root(store: store).onAppear { delegate.connect(store) }
            } else {
                ContentUnavailableView(
                    "Couldn’t open local data", systemImage: "exclamationmark.triangle",
                    description: Text(failure + " Reopen Trailmark to try again."))
            }
        }.defaultSize(width: 1080, height: 740)
            .commands {
                CommandMenu("Productivity") {
                    Button("Start or resume") {
                        if let store {
                            if store.active == nil { store.start(store.task) } else { store.resume() }
                        }
                    }.keyboardShortcut("r", modifiers: [.command, .shift])
                    Button("Add to Inbox") { store?.editing = Entry("Inbox", "") }
                        .keyboardShortcut("i", modifiers: [.command, .shift])
                }
            }
        MenuBarExtra {
            if let store { MenuControls(store: store) }
        } label: {
            if let store, let s = store.active {
                Label(store.clock(s), systemImage: store.anchor == nil ? "pause.circle" : "timer")
                    .labelStyle(.titleAndIcon)
            } else {
                Image(systemName: "mountain.2")
            }
        }
        Settings { Preferences(store: store) }
    }
}

struct MenuControls: View {
    @Bindable var store: Store
    @Environment(\.openWindow) var open
    var body: some View {
        if let s = store.active {
            Text(s.title + " · " + store.clock(s))
            SessionButtons(store: store)
        } else {
            ForEach(store.modes, id: \.self) { name in
                Button("Start " + name + (name == "Flow" ? " · Open-ended" : " · \(store.duration(name)) min")) {
                    store.mode = name
                    store.start(show: false)
                }
            }
        }
        Button("Open Trailmark") {
            open(id: "main")
            NSApp.activate(ignoringOtherApps: true)
        }
        SettingsLink()
        Button("Quit Trailmark") { NSApp.terminate(nil) }
    }
}

struct Preferences: View {
    let store: Store?
    @AppStorage("sound") var sound = false
    @AppStorage("alerts") var alerts = false
    @LocalState var denied = false
    var body: some View {
        Form {
            Section("Timer durations") {
                ForEach(["Pomodoro", "Deep Work", "Momentum", "Break"], id: \.self) { name in
                    DurationSetting(name: name)
                }
            }
            Section("When a timer ends") {
                Toggle("Gentle completion sound", isOn: $sound)
                Toggle("Session notifications", isOn: $alerts).onChange(of: alerts) {
                    guard Bundle.main.bundleIdentifier != nil else {
                        alerts = false
                        denied = true
                        return
                    }
                    if alerts {
                        Task {
                            let ok = try? await UNUserNotificationCenter.current().requestAuthorization(options: [
                                .alert, .sound,
                            ])
                            denied = ok != true
                            alerts = !denied
                        }
                    } else {
                        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
                    }
                }
                if denied { Text("Notifications unavailable. Timer controls still work.") }
            }
            if let store { DataSettings(store: store) }
        }.formStyle(.grouped).frame(width: 480, height: 530)
    }
}
struct DurationSetting: View {
    let name: String
    @AppStorage var value: Int
    init(name: String) {
        self.name = name
        _value = AppStorage(wrappedValue: name == "Pomodoro" ? 25 : name == "Deep Work" ? 60 : 5, name)
    }
    var body: some View { Stepper("\(name) · \(value) min", value: $value, in: 1...480) }
}

struct Root: View {
    @Bindable var store: Store
    @Environment(\.colorScheme) private var scheme
    @LocalState private var exportError = ""
    @LocalState private var exported = false
    @LocalState private var captured: UUID?
    @LocalState private var activityList = "Task"
    @LocalState private var exporting = false

    var body: some View {
        NavigationSplitView {
            VStack(spacing: 4) {
                ForEach(Screen.allCases, id: \.self) { page in
                    let selected = store.screen == page
                    Button {
                        store.screen = page
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: page.icon).frame(width: 20)
                            Text(page.title)
                        }
                        .frame(maxWidth: .infinity, minHeight: 38, alignment: .leading)
                        .padding(.horizontal, 10)
                        .background(
                            selected ? Style.mint(scheme).opacity(0.16) : .clear,
                            in: RoundedRectangle(cornerRadius: 9)
                        )
                        .contentShape(Rectangle())
                    }
                    .accessibilityAddTraits(selected ? .isSelected : [])
                    .accessibilityIdentifier("nav." + page.rawValue)
                }
                Spacer()
                Divider()
                SettingsLink {
                    Label("Settings", systemImage: "gearshape")
                        .frame(maxWidth: .infinity, minHeight: 38, alignment: .leading)
                        .padding(.horizontal, 10)
                }
            }
            .font(Style.body.weight(.medium)).buttonStyle(.plain)
            .padding(12)
            .navigationSplitViewColumnWidth(min: 182, ideal: 198, max: 260)
        } detail: {
            GeometryReader { geometry in
                ScrollView {
                    VStack(alignment: .leading, spacing: Style.inset) {
                        header
                        Divider()
                        notices
                        switch store.screen {
                        case .today: Today(store: store, width: min(1100, geometry.size.width - 48))
                        case .focus: Focus(store: store)
                        case .activities: Activities(store: store, kind: $activityList)
                        case .atlas: Atlas(store: store)
                        case .journal: Journal(store: store)
                        }
                    }
                    .frame(maxWidth: 1100, alignment: .leading)
                    .padding(.horizontal, Style.inset).padding(.bottom, 32).padding(.top, 6)
                    .frame(maxWidth: .infinity)
                }.id(store.screen).environment(\.compactTimer, geometry.size.height < 620)
            }
            .background(Style.surface(scheme).ignoresSafeArea())
            .navigationTitle("")
        }
        .overlay(alignment: .bottomTrailing) {
            if captured != nil && store.error.isEmpty {
                HStack(spacing: 12) {
                    Label("Saved to Inbox", systemImage: "checkmark.circle")
                    Button("View Inbox") {
                        activityList = "Inbox"
                        store.screen = .activities
                        captured = nil
                    }
                    Button("Dismiss", systemImage: "xmark") { captured = nil }.labelStyle(.iconOnly)
                }
                .padding(12).background(.regularMaterial, in: RoundedRectangle(cornerRadius: Style.radius))
                .padding(16)
            }
        }
        .frame(minWidth: 740, minHeight: 540)
        .font(Style.body)
        .tint(Style.mint(scheme))
        .sheet(item: $store.editing) { entry in
            Editor(store: store, item: entry) { captured = entry.id }
        }
        .onChange(of: store.rows.isEmpty) {
            if store.rows.isEmpty { captured = nil }
        }
        .task(id: captured) {
            guard captured != nil else { return }
            do {
                try await Task.sleep(for: .seconds(5))
                captured = nil
            } catch {}
        }
        .alert("Export failed", isPresented: Binding(get: { !exportError.isEmpty }, set: { _ in exportError = "" })) {
            Button("Try again") { export() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(exportError)
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(store.screen.title).font(Style.heading).accessibilityAddTraits(.isHeader)
                if store.screen != .focus || (store.active == nil && store.summary == nil) {
                    Text(store.screen.subtitle(on: store.now)).foregroundStyle(.secondary)
                }
            }
            Spacer()
            Button("Add to Inbox", systemImage: "tray.and.arrow.down") {
                store.editing = Entry("Inbox", "")
            }.help("Save a thought for later (⇧⌘I)").fixedSize()
            Menu {
                Button("Export data as JSON…", systemImage: "square.and.arrow.up") { export() }
            } label: {
                Label("More options", systemImage: "ellipsis.circle").labelStyle(.iconOnly)
            }
            .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
            .help("More options, including export").frame(height: 28)
        }.controlSize(.large).accessibilityElement(children: .contain)
    }

    @ViewBuilder private var notices: some View {
        if !store.error.isEmpty {
            HStack {
                Label("Couldn’t save changes. " + store.error, systemImage: "exclamationmark.triangle")
                Spacer()
                Button("Retry save") { store.save() }
            }.panel()
        }
        if exporting { ProgressView("Exporting data…") }
        if exported {
            HStack {
                Label("JSON export saved", systemImage: "checkmark.circle")
                Spacer()
                Button("Dismiss") { exported = false }
            }.panel()
        }
        if let work = store.prompt, store.active == nil {
            HStack {
                Label("Completed “\(work.title)”", systemImage: "checkmark.circle").lineLimit(2)
                Spacer()
                Button("Add reflection") {
                    let note = Entry("Note", "")
                    note.journey = work.journey
                    note.parent = work.id
                    store.editing = note
                    store.prompt = nil
                }
                Button("Skip") { store.prompt = nil }
            }.panel()
        }
    }

    func export() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "Trailmark.json"
        if panel.runModal() == .OK, let url = panel.url {
            exported = false
            exporting = true
            Task {
                defer { exporting = false }
                do {
                    let data = try Archive(records: store.rows).json()
                    try await Task.detached { try data.write(to: url, options: .atomic) }.value
                    exported = true
                } catch { exportError = error.localizedDescription }
            }
        }
    }
}
struct Archive: Encodable {
    let version = 1
    let records: [Entry]
    func json() throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(self)
    }
}
