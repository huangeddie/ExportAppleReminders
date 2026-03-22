import Foundation

public struct ExportData: Codable {
    public let exportedAt: String
    public let lists: [ExportedList]
    public init(exportedAt: String, lists: [ExportedList]) {
        self.exportedAt = exportedAt; self.lists = lists
    }
}

public struct ExportedList: Codable {
    public let title: String
    public let id: String
    public let color: String?
    public let reminders: [ExportedReminder]
    public init(title: String, id: String, color: String?, reminders: [ExportedReminder]) {
        self.title = title; self.id = id; self.color = color; self.reminders = reminders
    }
}

public struct ExportedReminder: Codable {
    public let title: String
    public let notes: String?
    public let isCompleted: Bool
    public let priority: Int
    public let dueDate: String?
    public let completionDate: String?
    public let creationDate: String?
    public let lastModifiedDate: String?
    public let recurrenceRules: [ExportedRecurrenceRule]
    public let subtasks: [ExportedReminder]
    public let url: String?
    public let location: ExportedLocation?
    public let alarms: [ExportedAlarm]
    public init(title: String, notes: String?, isCompleted: Bool, priority: Int,
                dueDate: String?, completionDate: String?, creationDate: String?,
                lastModifiedDate: String?, recurrenceRules: [ExportedRecurrenceRule],
                subtasks: [ExportedReminder], url: String?, location: ExportedLocation?,
                alarms: [ExportedAlarm]) {
        self.title = title; self.notes = notes; self.isCompleted = isCompleted
        self.priority = priority; self.dueDate = dueDate; self.completionDate = completionDate
        self.creationDate = creationDate; self.lastModifiedDate = lastModifiedDate
        self.recurrenceRules = recurrenceRules; self.subtasks = subtasks; self.url = url
        self.location = location; self.alarms = alarms
    }
}

public struct ExportedRecurrenceRule: Codable {
    public let frequency: String
    public let interval: Int
    public let end: String?
    public let daysOfTheWeek: [Int]?
    public init(frequency: String, interval: Int, end: String?, daysOfTheWeek: [Int]?) {
        self.frequency = frequency; self.interval = interval; self.end = end
        self.daysOfTheWeek = daysOfTheWeek
    }
}

public struct ExportedLocation: Codable {
    public let title: String?
    public let radius: Double
    public let proximity: String
    public init(title: String?, radius: Double, proximity: String) {
        self.title = title; self.radius = radius; self.proximity = proximity
    }
}

public struct ExportedAlarm: Codable {
    public let absoluteDate: String?
    public let relativeOffset: Double?
    public init(absoluteDate: String?, relativeOffset: Double?) {
        self.absoluteDate = absoluteDate; self.relativeOffset = relativeOffset
    }
}
