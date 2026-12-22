import Foundation

public extension Kit {
    /// A time in the past for people: "just now", "3 minutes ago", "yesterday".
    static func ago(_ date: Date, now: Date = .now) -> String {
        guard now.timeIntervalSince(date) >= 60 else { return "just now" }
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        formatter.dateTimeStyle = .named
        return formatter.localizedString(for: date, relativeTo: now)
    }
}

public extension String {
    /// "just now" → "Just now", for a value that starts a line.
    var capitalizedFirst: String { prefix(1).uppercased() + dropFirst() }
}
