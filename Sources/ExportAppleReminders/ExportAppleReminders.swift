import EventKit
import Foundation
import ExportAppleRemindersLib

@main
struct ExportAppleReminders {
    static func main() async {
        let store = EKEventStore()

        do {
            try await requestRemindersAccess(store)
        } catch {
            fputs("Error: \(error)\n", stderr)
            exit(1)
        }

        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]

        let allReminders: [EKReminder]
        do {
            allReminders = try await fetchAllReminders(store)
        } catch {
            fputs("Error: \(error)\n", stderr)
            exit(1)
        }

        let calendars = store.calendars(for: .reminder)
        var lists: [ExportedList] = []

        for calendar in calendars {
            let calReminders = allReminders.filter { $0.calendar.calendarIdentifier == calendar.calendarIdentifier }
            let flatReminders = calReminders.map { buildFlatReminder($0, formatter: formatter) }
            let nested = nestSubtasks(flatReminders)

            lists.append(ExportedList(
                title: calendar.title,
                id: calendar.calendarIdentifier,
                color: cgColorToHex(calendar.cgColor),
                reminders: nested
            ))
        }

        let export = ExportData(
            exportedAt: formatter.string(from: Date()),
            lists: lists
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        let jsonData: Data
        do {
            jsonData = try encoder.encode(export)
        } catch {
            fputs("Error encoding JSON: \(error)\n", stderr)
            exit(1)
        }

        let outputPath = (NSHomeDirectory() as NSString).appendingPathComponent("Desktop/reminders-export.json")

        do {
            try jsonData.write(to: URL(fileURLWithPath: outputPath))
        } catch {
            fputs("Error writing file: \(error)\n", stderr)
            exit(1)
        }

        func countReminders(_ reminders: [ExportedReminder]) -> Int {
            reminders.reduce(0) { $0 + 1 + countReminders($1.subtasks) }
        }
        let reminderCount = lists.reduce(0) { $0 + countReminders($1.reminders) }
        print("Exported \(reminderCount) reminders from \(lists.count) lists to \(outputPath)")

        func filterIncomplete(_ reminders: [ExportedReminder]) -> [ExportedReminder] {
            reminders.compactMap { r in
                let filteredSubtasks = filterIncomplete(r.subtasks)
                guard !r.isCompleted else { return nil }
                return ExportedReminder(
                    title: r.title, notes: r.notes, isCompleted: r.isCompleted,
                    priority: r.priority, dueDate: r.dueDate,
                    completionDate: r.completionDate, creationDate: r.creationDate,
                    lastModifiedDate: r.lastModifiedDate, recurrenceRules: r.recurrenceRules,
                    subtasks: filteredSubtasks, url: r.url, location: r.location,
                    alarms: r.alarms
                )
            }
        }

        let incompleteLists = lists.map { list in
            ExportedList(title: list.title, id: list.id, color: list.color,
                         reminders: filterIncomplete(list.reminders))
        }.filter { !$0.reminders.isEmpty }

        let incompleteExport = ExportData(
            exportedAt: formatter.string(from: Date()),
            lists: incompleteLists
        )

        let incompleteData: Data
        do {
            incompleteData = try encoder.encode(incompleteExport)
        } catch {
            fputs("Error encoding JSON: \(error)\n", stderr)
            exit(1)
        }

        let incompletePath = (NSHomeDirectory() as NSString).appendingPathComponent("Desktop/reminders-incomplete.json")

        do {
            try incompleteData.write(to: URL(fileURLWithPath: incompletePath))
        } catch {
            fputs("Error writing file: \(error)\n", stderr)
            exit(1)
        }

        let incompleteCount = incompleteLists.reduce(0) { $0 + countReminders($1.reminders) }
        print("Exported \(incompleteCount) incomplete reminders from \(incompleteLists.count) lists to \(incompletePath)")
    }
}
