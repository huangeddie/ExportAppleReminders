import EventKit
import Foundation

public struct FlatReminder {
    public let id: String
    public let parentId: String?
    public let reminder: ExportedReminder
    public init(id: String, parentId: String?, reminder: ExportedReminder) {
        self.id = id; self.parentId = parentId; self.reminder = reminder
    }
}

public func nestSubtasks(_ flat: [FlatReminder]) -> [ExportedReminder] {
    let lookup = Dictionary(uniqueKeysWithValues: flat.map { ($0.id, $0) })
    var childrenByParent: [String: [String]] = [:]

    for item in flat {
        if let pid = item.parentId {
            childrenByParent[pid, default: []].append(item.id)
        }
    }

    func buildNested(_ id: String) -> ExportedReminder {
        let item = lookup[id]!
        let childIds = childrenByParent[id] ?? []
        let subtasks = childIds.map { buildNested($0) }
        return ExportedReminder(
            title: item.reminder.title,
            notes: item.reminder.notes,
            isCompleted: item.reminder.isCompleted,
            priority: item.reminder.priority,
            dueDate: item.reminder.dueDate,
            completionDate: item.reminder.completionDate,
            creationDate: item.reminder.creationDate,
            lastModifiedDate: item.reminder.lastModifiedDate,
            recurrenceRules: item.reminder.recurrenceRules,
            subtasks: subtasks,
            url: item.reminder.url,
            location: item.reminder.location,
            alarms: item.reminder.alarms
        )
    }

    let rootIds = flat.filter { item in
        guard let pid = item.parentId else { return true }
        return lookup[pid] == nil
    }.map { $0.id }

    return rootIds.map { buildNested($0) }
}
