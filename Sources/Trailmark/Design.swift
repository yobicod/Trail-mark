import SwiftUI

extension EnvironmentValues {
    @Entry var compactTimer = false
}

enum Style {
    static let heading = Font.system(size: 29, weight: .bold)
    static let section = Font.system(size: 19, weight: .semibold)
    static let body = Font.system(size: 14)
    static let inset: CGFloat = 24
    static let radius: CGFloat = 12
    static let gap: CGFloat = 16

    static func mint(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.58, green: 0.88, blue: 0.76)
            : Color(red: 0, green: 0.40, blue: 0.30)
    }
    static func surface(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.095, green: 0.10, blue: 0.115)
            : Color(nsColor: .textBackgroundColor)
    }
}

struct PrimaryAction: ButtonStyle {
    @Environment(\.isEnabled) private var enabled
    @Environment(\.colorScheme) private var scheme
    @Environment(\.isFocused) private var focused
    var wide = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: wide ? 16 : 14, weight: .semibold))
            .foregroundStyle(scheme == .dark ? Color.black : Color.white)
            .padding(.horizontal, 18)
            .frame(maxWidth: wide ? .infinity : nil, minHeight: wide ? 46 : 34)
            .background(Style.mint(scheme), in: Capsule())
            .opacity(enabled ? (configuration.isPressed ? 0.7 : 1) : 0.5)
            .overlay(
                Capsule().inset(by: -3).stroke(
                    focused ? Color(nsColor: .keyboardFocusIndicatorColor) : .clear, lineWidth: 3)
            )
            .contentShape(Capsule())
    }
}

extension View {
    func panel() -> some View {
        padding(Style.gap)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: Style.radius))
    }

    func fieldSurface() -> some View {
        padding(.horizontal, 12).frame(minHeight: 40)
            .background(.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 9).stroke(.primary.opacity(0.13)))
    }
}

struct EmptyHint: View {
    let icon: String
    let title: String
    let detail: String
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon).font(.title2).foregroundStyle(.secondary).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.headline)
                Text(detail).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
        }.padding(.vertical, 14)
    }
}

extension Screen {
    var title: String {
        switch self {
        case .activities: "Tasks & Habits"
        case .atlas: "Journeys"
        default: rawValue
        }
    }
    func subtitle(on date: Date) -> String {
        switch self {
        case .today: date.formatted(.dateTime.weekday(.wide).month(.wide).day())
        case .focus: "Choose a timer or use Flow to count up."
        case .activities: "Organize ideas, plan tasks and build routines."
        case .atlas: "Track goals through milestones and linked work."
        case .journal: "Review sessions, accomplishments and reflections."
        }
    }
}

extension Entry {
    var planDate: Date? {
        let parts = day.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return Calendar(identifier: .gregorian).date(
            from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }
    var planDateLabel: String {
        guard let date = planDate else { return day }
        if Calendar.current.isDateInToday(date) { return "Today" }
        if Calendar.current.isDateInTomorrow(date) { return "Tomorrow" }
        return date.formatted(date: .abbreviated, time: .omitted)
    }
    var elapsedText: String { "\(Int(elapsed) / 60) min \(Int(elapsed) % 60) sec" }
    var symbol: String {
        switch kind {
        case "Note": "note.text"
        case "Task": "checkmark.circle"
        case "Check", "Habit": "repeat"
        case "Session": "timer"
        case "Break": "cup.and.saucer"
        case "Milestone": "flag"
        case "Journey": "mountain.2"
        default: "tray"
        }
    }
}
