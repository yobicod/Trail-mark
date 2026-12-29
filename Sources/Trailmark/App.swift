import SwiftUI
import SwiftData
import UserNotifications
import Combine
typealias LocalState<Value> = SwiftUI.State<Value>

@MainActor final class Delegate: NSObject, NSApplicationDelegate {
    var store: Store?
    var timer: AnyCancellable?
    func connect(_ store: Store) {
        guard timer == nil else { return }
        self.store = store
        timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect().sink { _ in store.tick() }
        NSWorkspace.shared.notificationCenter.addObserver(self,selector:#selector(sleeping),name:NSWorkspace.willSleepNotification,object:nil)
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps:true)
    }
    @objc func sleeping() { store?.pause() }
    func applicationWillTerminate(_ notification: Notification) {
        store?.pause()
        store?.save()
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication) -> Bool { false }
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
        Window("Trailmark",id:"main") {
            if let store {
                Root(store:store).onAppear { delegate.connect(store) }
            } else { Text("Could not open local data. " + failure).padding() }
        }.defaultSize(width:1080,height:740)
        .commands {
            CommandMenu("Productivity") {
                Button("Start or resume") {
                    if let store {
                        if store.active == nil { store.start(store.task) } else { store.resume() }
                    }
                }.keyboardShortcut("r",modifiers:[.command,.shift])
                Button("Quick capture") { store?.editing = Entry("Inbox","") }
                    .keyboardShortcut("i",modifiers:[.command,.shift])
            }
        }
        MenuBarExtra {
            if let store { MenuControls(store:store) }
        } label: {
            if let store, let s = store.active {
                Label(store.clock(s),systemImage:store.anchor == nil ? "pause.circle" : "timer")
                    .labelStyle(.titleAndIcon)
            } else { Image(systemName:"mountain.2") }
        }
        Settings { Preferences() }
    }
}

struct MenuControls: View {
    @Bindable var store:Store
    @Environment(\.openWindow) var open
    var body: some View {
        if let s = store.active {
            Text(s.title + " · " + store.clock(s))
            SessionButtons(store:store)
        } else {
            ForEach(store.modes,id:\.self) { name in
                Button("Start " + name) { store.mode = name; store.start(show:false) }
            }
        }
        Button("Open Trailmark") { open(id:"main"); NSApp.activate(ignoringOtherApps:true) }
        SettingsLink()
        Button("Quit Trailmark") { NSApp.terminate(nil) }
    }
}

struct Preferences: View {
    @AppStorage("sound") var sound = false
    @AppStorage("alerts") var alerts = false
    @LocalState var denied = false
    var body: some View {
        Form {
            ForEach(["Pomodoro","Deep Work","Momentum","Break"],id:\.self) { name in
                DurationSetting(name:name)
            }
            Toggle("Gentle completion sound",isOn:$sound)
            Toggle("Session notifications",isOn:$alerts).onChange(of:alerts) {
                guard Bundle.main.bundleIdentifier != nil else { alerts = false; denied = true; return }
                if alerts {
                    Task {
                        let ok = try? await UNUserNotificationCenter.current().requestAuthorization(options:[.alert,.sound])
                        denied = ok != true
                        alerts = !denied
                    }
                } else { UNUserNotificationCenter.current().removeAllPendingNotificationRequests() }
            }
            if denied { Text("Notifications unavailable. Timer controls still work.") }
        }.formStyle(.grouped).frame(width:420,height:340)
    }
}
struct DurationSetting: View {
    let name:String
    @AppStorage var value:Int
    init(name:String) {
        self.name = name
        _value = AppStorage(wrappedValue:name == "Pomodoro" ? 25 : name == "Deep Work" ? 60 : 5,name)
    }
    var body: some View { Stepper("\(name) · \(value) min",value:$value,in:1...480) }
}

struct Root: View {
    @Bindable var store:Store
    @LocalState var exportError = ""
    var body: some View {
        NavigationSplitView {
            List(Screen.allCases,id:\.self,selection:$store.screen) { page in
                Label(page.rawValue,systemImage:page.icon).tag(page)
            }.navigationSplitViewColumnWidth(min:155,ideal:186)
            .safeAreaInset(edge:.bottom) {
                HStack {
                    SettingsLink()
                    Spacer()
                    Button("Export",systemImage:"square.and.arrow.up") { export() }
                }.padding()
            }
        } detail: {
            VStack {
                if !store.error.isEmpty {
                    HStack { Text(store.error); Button("Retry save") { store.save() } }.padding()
                }
                if let work = store.prompt, store.active == nil {
                    HStack {
                        Text(work.title).lineLimit(1)
                        Spacer()
                        Button("Add reflection") {
                            let note = Entry("Note","")
                            note.journey = work.journey
                            note.parent = work.id
                            store.editing = note
                            store.prompt = nil
                        }
                        Button("Skip") { store.prompt = nil }
                    }.panel().padding(.horizontal)
                }
                ScrollView {
                    VStack(alignment:.leading,spacing:20) {
                        switch store.screen {
                        case .today: Today(store:store)
                        case .focus: Focus(store:store)
                        case .activities: Activities(store:store)
                        case .atlas: Atlas(store:store)
                        case .journal: Journal(store:store)
                        }
                    }.padding(26).frame(maxWidth:1100)
                }
            }.navigationTitle(store.screen.rawValue)
            .toolbar {
                Button("Quick capture",systemImage:"plus") { store.editing = Entry("Inbox","") }
            }
        }.frame(minWidth:850,minHeight:570)
        .tint(.teal)
        .sheet(item:$store.editing) { entry in Editor(store:store,item:entry) }
        .alert("Export failed",isPresented:Binding(get:{ !exportError.isEmpty },set:{ _ in exportError = "" })) { } message:{ Text(exportError) }
    }
    func export() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "Trailmark.json"
        if panel.runModal() == .OK, let url = panel.url {
            do {
                let encoder = JSONEncoder()
                encoder.dateEncodingStrategy = .iso8601
                encoder.outputFormatting = [.prettyPrinted,.sortedKeys]
                try encoder.encode(Archive(records:store.rows)).write(to:url,options:.atomic)
            } catch { exportError = error.localizedDescription }
        }
    }
}
struct Archive: Encodable {
    let version = 1
    let records:[Entry]
}
