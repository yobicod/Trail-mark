import SwiftUI

struct Landscape: View {
    var trail = false
    #if SWIFT_PACKAGE
        private static let artwork = Bundle.module
    #else
        private static let artwork = Bundle.main
    #endif

    private static let cabin = load("AlpineCabin")
    private static let panorama = load("AlpinePanorama")

    private static func load(_ name: String) -> NSImage {
        guard let url = artwork.url(forResource: name, withExtension: "png"),
            let image = NSImage(contentsOf: url)
        else {
            return NSImage(imageLiteralResourceName: NSImage.cautionName)
        }
        return image
    }

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            Image(nsImage: trail ? Self.panorama : Self.cabin)
                .resizable()
                .scaledToFill()
                .frame(width: size.width, height: size.height)
                .clipShape(RoundedRectangle(cornerRadius: Style.radius))
        }
        .accessibilityHidden(true)
    }
}

struct SessionButtons: View {
    let store: Store
    var body: some View {
        Button(store.anchor == nil ? "Resume" : "Pause") {
            if store.anchor == nil { store.resume() } else { store.pause() }
        }
        Button("Finish") { store.finish() }
    }
}
struct TimerDisplay: View {
    let time: String
    var large = false
    var body: some View {
        Text(time)
            .font(.system(size: large ? 92 : 72, weight: .light))
            .monospacedDigit().lineLimit(1).minimumScaleFactor(0.5)
            .accessibilityLabel("Timer, " + time)
    }
}

struct Start: View {
    @Bindable var store: Store
    var large = false
    @Environment(\.compactTimer) private var compact
    @FocusState private var writing: Bool
    @Environment(\.colorScheme) private var scheme
    @AppStorage("Pomodoro") private var pomodoro = 25
    @AppStorage("Deep Work") private var deepWork = 60
    @AppStorage("Momentum") private var momentum = 5

    private var modes: [(String, String)] {
        [
            ("Pomodoro", "\(pomodoro) min"), ("Deep Work", "\(deepWork) min"),
            ("Momentum", "\(momentum) min"), ("Flow", "No time limit"),
        ]
    }

    var body: some View {
        VStack(spacing: compact ? 12 : 20) {
            if !compact { Landscape().aspectRatio(3, contentMode: .fit) }
            if let s = store.active {
                Text(s.title).font(Style.section).multilineTextAlignment(.center)
                TimerDisplay(time: store.clock(s))
                Text(store.anchor == nil ? "Paused" : s.mode + " in progress").foregroundStyle(.secondary)
                Button("Open Focus", systemImage: "timer") { store.screen = .focus }
                    .buttonStyle(PrimaryAction(wide: true))
            } else {
                Picker("Focus mode", selection: $store.mode) {
                    ForEach(modes, id: \.0) { name, duration in
                        Text(name + " · " + duration).tag(name)
                    }
                }.labelsHidden().fixedSize().controlSize(.large)
                    .help("Change timer lengths in Settings")
                TimerDisplay(
                    time: store.mode == "Flow" ? "00:00" : String(format: "%02d:00", store.duration(store.mode)),
                    large: large)
                if store.mode == "Flow" { Text("Counts up until you finish.").foregroundStyle(.secondary) }
                HStack {
                    if let task = store.task {
                        Text(task.title).lineLimit(2)
                        Spacer()
                        Button("Unlink task", systemImage: "xmark.circle") { store.task = nil }
                            .labelStyle(.iconOnly).help("Unlink task")
                    } else {
                        TextField("Intention (optional)", text: $store.intention)
                            .textFieldStyle(.plain).focused($writing)
                            .accessibilityLabel("Intention (optional)")
                            .onSubmit { store.start(store.task) }
                    }
                    let tasks = store.list("Task").filter { !$0.paused && !$0.done }
                    if !tasks.isEmpty {
                        Divider().frame(height: 18)
                        Menu {
                            ForEach(tasks) { task in
                                Button(task.title) { store.task = task }
                            }
                        } label: {
                            Label("Choose task", systemImage: "checklist")
                                .labelStyle(.iconOnly)
                        }.menuStyle(.borderlessButton).fixedSize().help("Choose task")
                    }
                }
                .buttonStyle(.plain).fieldSurface()
                .overlay(RoundedRectangle(cornerRadius: 9).stroke(writing ? Style.mint(scheme) : .clear, lineWidth: 2))
                if let journey = store.find(store.task?.journey) {
                    Label(journey.title, systemImage: "mountain.2").foregroundStyle(.secondary)
                }
                Button("Start focus", systemImage: "play") { store.start(store.task) }
                    .buttonStyle(PrimaryAction(wide: true)).help("Start focus (⇧⌘R)")
            }
        }
    }
}

struct Focus: View {
    @Bindable var store: Store
    @LocalState private var discard = false
    @Environment(\.compactTimer) private var compact
    var body: some View {
        VStack(spacing: 22) {
            if let s = store.active {
                if !store.recovery && !compact { Landscape().aspectRatio(3, contentMode: .fit) }
                VStack(spacing: 6) {
                    Text(s.title).font(Style.section).multilineTextAlignment(.center)
                    Text(
                        (s.title == s.mode ? "" : s.mode + " · ")
                            + (store.anchor == nil ? "Paused" : s.minutes == 0 ? "Elapsed time" : "Time remaining")
                    )
                    .foregroundStyle(.secondary)
                }
                TimerDisplay(time: store.clock(s), large: true)
                HStack(spacing: 14) {
                    Button(
                        store.anchor == nil ? "Resume" : "Pause", systemImage: store.anchor == nil ? "play" : "pause"
                    ) {
                        if store.anchor == nil { store.resume() } else { store.pause() }
                    }.buttonStyle(PrimaryAction())
                    if s.minutes > 0 {
                        Button("+5 min") {
                            s.minutes += 5
                            store.save()
                            store.schedule()
                        }
                    }
                    Button("Finish") { store.finish() }
                }.controlSize(.large)
                if store.recovery {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Session interrupted", systemImage: "pause.circle").font(.headline)
                        Text("\(s.elapsedText) recorded. Review this time before resuming.")
                        Stepper("Recorded time · \(store.adjustment) min", value: $store.adjustment, in: 0...100000)
                        HStack {
                            Button("Apply adjustment") {
                                s.elapsed = Double(store.adjustment * 60)
                                s.minutes = s.minutes == 0 ? 0 : max(s.minutes, store.adjustment)
                                store.save()
                            }
                            Spacer()
                            Button("Discard session", role: .destructive) { discard = true }
                        }
                    }.panel()
                        .confirmationDialog("Discard this session?", isPresented: $discard, titleVisibility: .visible) {
                            Button("Discard session", role: .destructive) {
                                store.active = nil
                                store.recovery = false
                                store.remove(s)
                            }
                        }
                }
            } else if let s = store.summary {
                Reflection(store: store, session: s).id(s.id)
            } else {
                Start(store: store, large: true)
            }
        }
        .frame(maxWidth: 450).frame(maxWidth: .infinity)
    }
}

struct Reflection: View {
    @Bindable var store: Store
    let session: Entry
    var body: some View {
        VStack(spacing: 8) {
            Label(session.kind == "Break" ? "Break finished" : "Session finished", systemImage: "checkmark.circle")
                .foregroundStyle(.secondary)
            Text(session.title).font(Style.section).multilineTextAlignment(.center)
            Text(session.elapsedText + " · " + session.mode).foregroundStyle(.secondary)
        }
        if session.kind == "Session" {
            if store.reflectionSaved == session.id {
                if store.error.isEmpty {
                    if let journey = store.find(session.journey) {
                        Trail(store: store, journey: journey)
                        Label("Saved to Journal and Journeys", systemImage: "checkmark")
                        Button("View journey") {
                            store.selected = journey.id
                            store.screen = .atlas
                        }
                    } else {
                        Label("Saved to Journal", systemImage: "checkmark").accessibilityIdentifier("reflection.saved")
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Reflection").font(.headline)
                    TextField("What moved forward?", text: $store.draft, axis: .vertical).lineLimit(1...4)
                        .accessibilityIdentifier("reflection.draft")
                    TextField("Next step (optional)", text: $store.nextStep)
                    if store.find(session.parent) != nil { Toggle("Mark task complete", isOn: $store.markedComplete) }
                    HStack {
                        Button("Skip") {
                            store.summary = nil
                            store.screen = .today
                        }
                        Spacer()
                        Button("Save reflection") { store.record(session) }
                            .buttonStyle(PrimaryAction())
                            .disabled(store.draft.isEmpty && store.nextStep.isEmpty && !store.markedComplete)
                    }
                }.textFieldStyle(.roundedBorder).controlSize(.large).panel()
            }
        }
        HStack {
            if session.kind == "Session" { Button("Take a break") { store.start(rest: true) } }
            Button("Continue working") { store.continueWork() }
            if session.kind == "Break" || store.reflectionSaved == session.id {
                Button("Back to Today") {
                    store.summary = nil
                    store.screen = .today
                }.buttonStyle(PrimaryAction())
            }
        }.controlSize(.large)
    }
}
