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

@available(macOS 14.0, *)
public func requestRemindersAccess(_ store: EKEventStore) async throws {
    let granted = try await store.requestFullAccessToReminders()
    guard granted else {
        throw ExporterError.accessDenied
    }
}

public enum ExporterError: Error, CustomStringConvertible {
    case accessDenied
    case fetchFailed(String)

    public var description: String {
        switch self {
        case .accessDenied:
            return "Reminders access denied. Grant access in System Settings > Privacy & Security > Reminders."
        case .fetchFailed(let msg):
            return "Failed to fetch reminders: \(msg)"
        }
    }
}

public func fetchAllReminders(_ store: EKEventStore) async throws -> [EKReminder] {
    let calendars = store.calendars(for: .reminder)
    let predicate = store.predicateForReminders(in: calendars)

    return try await withCheckedThrowingContinuation { continuation in
        store.fetchReminders(matching: predicate) { reminders in
            if let reminders = reminders {
                continuation.resume(returning: reminders)
            } else {
                continuation.resume(throwing: ExporterError.fetchFailed("fetchReminders returned nil"))
            }
        }
    }
}

public func convertReminder(_ ekReminder: EKReminder, formatter: ISO8601DateFormatter) -> ExportedReminder {
    let recurrenceRules: [ExportedRecurrenceRule] = ekReminder.recurrenceRules?.map { rule in
        let freqName: String
        switch rule.frequency {
        case .daily: freqName = "daily"
        case .weekly: freqName = "weekly"
        case .monthly: freqName = "monthly"
        case .yearly: freqName = "yearly"
        @unknown default: freqName = "unknown"
        }
        let endStr: String?
        if let end = rule.recurrenceEnd {
            if let endDate = end.endDate {
                endStr = formatter.string(from: endDate)
            } else {
                endStr = "after \(end.occurrenceCount) occurrences"
            }
        } else {
            endStr = nil
        }
        return ExportedRecurrenceRule(
            frequency: freqName,
            interval: rule.interval,
            end: endStr,
            daysOfTheWeek: rule.daysOfTheWeek?.map { $0.dayOfTheWeek.rawValue }
        )
    } ?? []

    let alarms: [ExportedAlarm] = ekReminder.alarms?.map { alarm in
        ExportedAlarm(
            absoluteDate: alarm.absoluteDate.map { formatter.string(from: $0) },
            relativeOffset: alarm.relativeOffset != 0 ? alarm.relativeOffset : nil
        )
    } ?? []

    let location: ExportedLocation? = ekReminder.alarms?
        .first(where: { $0.structuredLocation != nil })
        .flatMap { (alarm: EKAlarm) -> ExportedLocation? in
            guard let loc = alarm.structuredLocation else { return nil }
            return ExportedLocation(
                title: loc.title,
                radius: loc.radius,
                proximity: alarm.proximity == EKAlarmProximity.enter ? "enter" : "leave"
            )
        }

    let dueDate: String?
    if let comps = ekReminder.dueDateComponents, let date = Calendar.current.date(from: comps) {
        dueDate = formatter.string(from: date)
    } else {
        dueDate = nil
    }

    return ExportedReminder(
        title: ekReminder.title ?? "(untitled)",
        notes: ekReminder.notes,
        isCompleted: ekReminder.isCompleted,
        priority: ekReminder.priority,
        dueDate: dueDate,
        completionDate: ekReminder.completionDate.map { formatter.string(from: $0) },
        creationDate: ekReminder.creationDate.map { formatter.string(from: $0) },
        lastModifiedDate: ekReminder.lastModifiedDate.map { formatter.string(from: $0) },
        recurrenceRules: recurrenceRules,
        subtasks: [],
        url: ekReminder.url?.absoluteString,
        location: location,
        alarms: alarms
    )
}

public func buildFlatReminder(_ ekReminder: EKReminder, formatter: ISO8601DateFormatter) -> FlatReminder {
    let exported = convertReminder(ekReminder, formatter: formatter)
    var parentId: String? = nil
    if ekReminder.responds(to: Selector(("parentCalendarItemIdentifier"))) {
        parentId = ekReminder.value(forKey: "parentCalendarItemIdentifier") as? String
    }
    return FlatReminder(
        id: ekReminder.calendarItemIdentifier,
        parentId: parentId,
        reminder: exported
    )
}
