import Charts
import SwiftUI

enum TrendMetric: String, CaseIterable {
    case focus = "Focus time"
    case sessions = "Focus sessions"
    case tasks = "Completed tasks"
    case habits = "Habit check-ins"
    case milestones = "Milestones reached"

    var hint: String {
        switch self {
        case .focus, .sessions: "Finish a focus session to see it here. Breaks are excluded."
        case .tasks: "Check off a task to see it here."
        case .habits: "Check off a habit on Today to see it here."
        case .milestones: "Complete a milestone in Journeys to see it here."
        }
    }

    func event(_ entry: Entry) -> (Date, Double)? {
        switch self {
        case .focus, .sessions:
            guard entry.kind == "Session", entry.state == "finished" else { return nil }
            return (entry.created, self == .focus ? entry.elapsed / 60 : 1)
        case .tasks, .milestones:
            guard entry.kind == (self == .tasks ? "Task" : "Milestone"), entry.done else { return nil }
            return (entry.updated, 1)
        case .habits:
            guard entry.kind == "Check" else { return nil }
            return (entry.created, 1)
        }
    }

    func display(_ value: Double) -> String {
        guard self == .focus else { return Int(value).formatted() }
        if value > 0 && value * 60 < 1 { return "<1 sec" }
        let seconds = Int(value * 60 + 0.000001)
        let hours = seconds / 3600
        let minutes = seconds / 60 % 60
        if hours > 0 { return "\(hours) hr \(minutes) min" }
        if seconds % 60 == 0 { return "\(minutes) min" }
        return (minutes == 0 ? "" : "\(minutes) min ") + "\(seconds % 60) sec"
    }
}

enum TrendRange: String, CaseIterable {
    case week = "7 days"
    case month = "30 days"
    case all = "All time"
}

struct TrendSeries {
    struct Point: Identifiable {
        let id: Int
        let date: Date
        let value: Double
    }
    let points: [Point]
    let unit: Calendar.Component
    var total: Double { points.reduce(0) { $0 + $1.value } }

    init(_ records: [Entry], metric: TrendMetric, range: TrendRange, today: Date, calendar: Calendar = .current) {
        let end = calendar.startOfDay(for: today)
        let events = records.compactMap(metric.event)
        let start: Date
        switch range {
        case .week, .month:
            start = calendar.date(byAdding: .day, value: range == .week ? -6 : -29, to: end) ?? end
        case .all:
            start = calendar.startOfDay(for: min(events.map(\.0).min() ?? end, end))
        }
        let days = calendar.dateComponents([.day], from: start, to: end).day ?? 0
        let interval: Calendar.Component = days < 31 ? .day : days < 730 ? .month : .year
        unit = interval
        let first = calendar.dateInterval(of: interval, for: start)?.start ?? start
        let last = calendar.dateInterval(of: interval, for: end)?.start ?? end
        let count = calendar.dateComponents([interval], from: first, to: last).value(for: interval) ?? 0
        var totals: [Date: Double] = [:]
        for (date, value) in events where date >= start && calendar.startOfDay(for: date) <= end {
            if let bucket = calendar.dateInterval(of: interval, for: date)?.start {
                totals[bucket, default: 0] += value
            }
        }
        points = (0...max(0, count)).compactMap { index in
            guard let day = calendar.date(byAdding: interval, value: index, to: first) else { return nil }
            return Point(id: index, date: day, value: totals[day, default: 0])
        }
    }

    func label(_ date: Date, short: Bool = false) -> String {
        switch unit {
        case .year: date.formatted(.dateTime.year())
        case .month: date.formatted(.dateTime.month(.abbreviated).year(.twoDigits))
        default:
            short && points.count == 7
                ? date.formatted(.dateTime.weekday(.abbreviated)) : date.formatted(.dateTime.month(.abbreviated).day())
        }
    }
}

struct Trends: View {
    let records: [Entry]
    let today: Date
    @LocalState private var metric = TrendMetric.focus
    @LocalState private var range = TrendRange.week
    @LocalState private var selection: Int?
    @FocusState private var focused: Bool
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let series = TrendSeries(records, metric: metric, range: range, today: today)
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Picker("Graph metric", selection: $metric) {
                    ForEach(TrendMetric.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }.labelsHidden().fixedSize().accessibilityIdentifier("graph.metric")
                Spacer()
                Picker("Graph period", selection: $range) {
                    ForEach(TrendRange.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }.labelsHidden().pickerStyle(.segmented).fixedSize()
            }
            if series.total > 0 {
                HStack(alignment: .firstTextBaseline) {
                    Text(metric.display(series.total)).font(Style.section).monospacedDigit()
                        .accessibilityIdentifier("graph.total")
                    Text("total").foregroundStyle(.secondary)
                    Spacer()
                    if let selection, series.points.indices.contains(selection) {
                        let point = series.points[selection]
                        Text(series.label(point.date) + " · " + metric.display(point.value)).monospacedDigit()
                    } else {
                        Text(series.unit == .day ? "By day" : series.unit == .month ? "By month" : "By year")
                            .foregroundStyle(.secondary)
                    }
                }
                GeometryReader { bounds in
                    graph(series, width: bounds.size.width)
                }.frame(height: 142)
            } else {
                EmptyHint(
                    icon: "chart.bar", title: "No \(metric.rawValue.lowercased()) in this period",
                    detail: metric.hint)
            }
        }
        .panel()
        .onChange(of: metric) { selection = nil }
        .onChange(of: range) { selection = nil }
        .onChange(of: series.points.first?.date) { selection = nil }
    }

    private func graph(_ series: TrendSeries, width: CGFloat) -> some View {
        let points = series.points
        let step = points.count <= 7 ? 1 : (points.count + 4) / 5
        let seconds = metric == .focus && points.allSatisfy { $0.value < 1 }
        let unit = seconds ? "sec" : "min"
        return Chart(points) { point in
            BarMark(
                x: .value("Period", point.id),
                y: .value(metric == .focus ? unit : metric.rawValue, seconds ? point.value * 60 : point.value),
                width: .fixed(min(58, max(1, (width - 60) * 0.58 / CGFloat(points.count))))
            )
            .cornerRadius(4)
            .foregroundStyle(Style.mint(scheme).opacity(selection == nil || selection == point.id ? 1 : 0.48))
            .accessibilityLabel(series.label(point.date))
            .accessibilityValue(metric.display(point.value))
            if selection == point.id {
                RuleMark(x: .value("Selected", point.id)).foregroundStyle(.secondary)
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 4]))
            }
        }
        .chartXScale(domain: -0.5...(Double(points.count) - 0.5))
        .chartXAxis {
            AxisMarks(values: Array(stride(from: 0, to: points.count, by: step))) { tick in
                if let index = tick.as(Int.self), points.indices.contains(index) {
                    AxisValueLabel { Text(series.label(points[index].date, short: true)) }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: .automatic(minimumStride: 1.0, desiredCount: 4)) { tick in
                AxisGridLine()
                AxisValueLabel {
                    if let value = tick.as(Double.self) {
                        Text(value.formatted() + (metric == .focus ? " " + unit : ""))
                    }
                }
            }
        }
        .chartXSelection(value: $selection)
        .focusable().focused($focused)
        .onMoveCommand { direction in
            if direction == .left || direction == .right {
                let next = (selection ?? points.count - 1) + (direction == .left ? -1 : 1)
                selection = min(points.count - 1, max(0, next))
            }
        }
        .onChange(of: focused) { if !focused { selection = nil } }
        .help("Point at a bar or use the left and right arrow keys to inspect values.")
    }
}
