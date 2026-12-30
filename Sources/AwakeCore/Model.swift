import Foundation

/// One power assertion: a process saying "don't let this Mac sleep".
public struct Assertion: Equatable, Identifiable {
    public let pid: Int32
    public let name: String
    public let type: String
    public let level: Int32

    public init(pid: Int32, name: String, type: String, level: Int32) {
        self.pid = pid
        self.name = name
        self.type = type
        self.level = level
    }

    public var id: String { "\(pid)-\(type)-\(name)" }

    /// the assertion is on (kIOPMAssertionLevelOn is 255)
    public var active: Bool { level != 0 }
}

public func summary(_ items: [Assertion]) -> String {
    if items.isEmpty { return "nothing is keeping this Mac awake" }
    let first = items[0].name
    if items.count == 1 { return "\(first) is keeping this Mac awake" }
    return "\(first) and \(items.count - 1) more are keeping this Mac awake"
}

private func pad(_ s: String, _ width: Int) -> String {
    s.count >= width ? s : s + String(repeating: " ", count: width - s.count)
}

/// The plain text table that `awake --dump` prints.
public func formatTable(_ items: [Assertion]) -> String {
    if items.isEmpty { return "nothing is keeping this Mac awake\n" }

    let sorted = items.sorted {
        ($0.name, $0.pid, $0.type) < ($1.name, $1.pid, $1.type)
    }
    let nameWidth = max(7, sorted.map { $0.name.count }.max() ?? 7)
    let pidWidth = max(3, sorted.map { String($0.pid).count }.max() ?? 3)

    var lines: [String] = []
    lines.append("awake — " + summary(sorted))
    lines.append("")
    lines.append("  " + pad("PROCESS", nameWidth) + "  " + pad("PID", pidWidth) + "  ASSERTION")
    lines.append("  " + String(repeating: "-", count: nameWidth) + "  "
                 + String(repeating: "-", count: pidWidth) + "  " + String(repeating: "-", count: 9))
    for it in sorted {
        lines.append("  " + pad(it.name, nameWidth) + "  " + pad(String(it.pid), pidWidth) + "  " + it.type)
    }
    return lines.joined(separator: "\n") + "\n"
}
