import SwiftUI

extension View {
    func panel() -> some View {
        padding(18).frame(maxWidth:.infinity,alignment:.leading)
            .background(.background,in:RoundedRectangle(cornerRadius:20))
            .overlay(RoundedRectangle(cornerRadius:20).stroke(.primary.opacity(0.08)))
    }
}
struct Landscape: View {
    #if SWIFT_PACKAGE
    private static let artwork = Bundle.module
    #else
    private static let artwork = Bundle.main
    #endif

    private static let cabin = load("AlpineCabin")
    private static let panorama = load("AlpinePanorama")

    private static func load(_ name: String) -> NSImage {
        guard let url = artwork.url(forResource: name, withExtension: "png"),
              let image = NSImage(contentsOf: url) else {
            return NSImage(imageLiteralResourceName: NSImage.cautionName)
        }
        return image
    }

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let compact = size.width < size.height * 2.2
            Image(nsImage: compact ? Self.cabin : Self.panorama)
                .resizable()
                .scaledToFill()
                .frame(width: size.width, height: size.height)
                .clipShape(RoundedRectangle(cornerRadius: 20))
        }
        .accessibilityHidden(true)
    }
}

struct SessionButtons:View {
    let store:Store
    var body: some View {
        Button(store.anchor == nil ? "Resume" : "Pause") {
            if store.anchor == nil { store.resume() } else { store.pause() }
        }
        Button("Finish") { store.finish() }
    }
}
struct Start:View {
    @Bindable var store:Store
    var body: some View {
        if let s = store.active {
            Text(s.title).font(.title2.bold())
            Button("Open Focus · " + store.clock(s)) { store.screen = .focus }.buttonStyle(.glassProminent)
        } else {
            Picker("Mode",selection:$store.mode) {
                ForEach(store.modes,id:\.self) { Text($0) }
            }.pickerStyle(.segmented).labelsHidden()
            if let task = store.task {
                HStack {
                    Text(task.title).font(.title2.bold())
                    Button("Unlink") { store.task = nil }
                }
                if let journey = store.find(task.journey) { Text(journey.title) }
            } else {
                TextField("What will you work on?",text:$store.intention).textFieldStyle(.roundedBorder)
            }
            Button(store.mode == "Flow" ? "Start Focus" : "Start Focus · \(store.duration(store.mode)) min") {
                store.start(store.task)
            }.buttonStyle(.glassProminent).controlSize(.large)
        }
    }
}
struct Focus:View {
    @Bindable var store:Store
    var body: some View {
        VStack(spacing:20) {
            Landscape().frame(height:155)
            if let s = store.active {
                Text(s.title).font(.largeTitle.bold())
                Text(s.mode + (store.anchor == nil ? " · Paused" : "")).foregroundStyle(.secondary)
                Text(store.clock(s)).font(.system(size:84,weight:.medium,design:.rounded)).monospacedDigit()
                HStack {
                    SessionButtons(store:store)
                    if s.minutes > 0 {
                        Button("+5 min") { s.minutes += 5; store.save(); store.schedule() }
                    }
                }.buttonStyle(.glass).controlSize(.large)
                if store.recovery {
                    Text("Interrupted session · \(Int(s.elapsed)) seconds saved")
                    HStack {
                        Stepper("\(store.adjustment) min",value:$store.adjustment,in:0...100000)
                        Button("Apply adjustment") {
                            s.elapsed = Double(store.adjustment * 60)
                            s.minutes = s.minutes == 0 ? 0 : max(s.minutes,store.adjustment)
                            store.save()
                        }
                        Button("Discard",role:.destructive) {
                            store.active = nil
                            store.recovery = false
                            store.remove(s)
                        }
                    }
                }
                Button("Quick capture") { store.editing = Entry("Inbox","") }
            } else if let s = store.summary {
                Reflection(store:store,session:s).id(s.id)
            } else { Start(store:store) }
        }.frame(maxWidth:.infinity)
    }
}
struct Reflection:View {
    @Bindable var store:Store
    let session:Entry
    @Environment(\.accessibilityReduceMotion) var reduced
    var body: some View {
        Text(session.title).font(.title.bold())
        Text("\(Int(session.elapsed)/60)m \(Int(session.elapsed)%60)s · " + session.mode)
        if session.kind == "Session" {
            if store.reflectionSaved == session.id && store.error.isEmpty {
                if let journey = store.find(session.journey) {
                    Trail(store:store,journey:journey).frame(maxWidth:360).transition(reduced ? .identity : .opacity.combined(with:.scale(scale:0.94)))
                    Label("Saved to Journal and Atlas",systemImage:"point.topleft.down.to.point.bottomright.curvepath")
                        .transition(reduced ? .identity : .move(edge:.leading).combined(with:.opacity))
                    Button("View Journey") { store.selected = journey.id; store.screen = .atlas }
                } else { Text("Saved to Journal") }
            } else {
                TextField("What moved forward?",text:$store.draft)
                TextField("Next step (optional)",text:$store.nextStep)
                if store.find(session.parent) != nil { Toggle("Mark task complete",isOn:$store.markedComplete) }
                HStack {
                    Button("Skip") { store.summary = nil; store.screen = .today }
                    Button("Save reflection") {
                        withAnimation(reduced ? nil : .easeOut) { store.record(session) }
                    }.disabled(store.draft.isEmpty && store.nextStep.isEmpty && !store.markedComplete)
                }
            }
        }
        HStack {
            if session.kind == "Session" { Button("Take a break") { store.start(rest:true) } }
            Button("Continue") { store.continueWork() }
            Button("Today") { store.summary = nil; store.screen = .today }
        }.buttonStyle(.glass).controlSize(.large)
    }
}
