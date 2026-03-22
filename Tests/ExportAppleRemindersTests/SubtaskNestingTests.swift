import XCTest
@testable import ExportAppleRemindersLib

final class SubtaskNestingTests: XCTestCase {
    func testFlatRemindersWithNoParents_returnedAsIs() {
        let reminders = [
            FlatReminder(id: "1", parentId: nil, reminder: makeReminder(title: "Task 1")),
            FlatReminder(id: "2", parentId: nil, reminder: makeReminder(title: "Task 2")),
        ]
        let nested = nestSubtasks(reminders)
        XCTAssertEqual(nested.count, 2)
        XCTAssertEqual(nested[0].subtasks.count, 0)
    }

    func testChildReminder_nestedUnderParent() {
        let reminders = [
            FlatReminder(id: "parent", parentId: nil, reminder: makeReminder(title: "Parent")),
            FlatReminder(id: "child", parentId: "parent", reminder: makeReminder(title: "Child")),
        ]
        let nested = nestSubtasks(reminders)
        XCTAssertEqual(nested.count, 1)
        XCTAssertEqual(nested[0].title, "Parent")
        XCTAssertEqual(nested[0].subtasks.count, 1)
        XCTAssertEqual(nested[0].subtasks[0].title, "Child")
    }

    func testGrandchild_nestedRecursively() {
        let reminders = [
            FlatReminder(id: "root", parentId: nil, reminder: makeReminder(title: "Root")),
            FlatReminder(id: "child", parentId: "root", reminder: makeReminder(title: "Child")),
            FlatReminder(id: "grandchild", parentId: "child", reminder: makeReminder(title: "Grandchild")),
        ]
        let nested = nestSubtasks(reminders)
        XCTAssertEqual(nested.count, 1)
        XCTAssertEqual(nested[0].subtasks.count, 1)
        XCTAssertEqual(nested[0].subtasks[0].subtasks.count, 1)
        XCTAssertEqual(nested[0].subtasks[0].subtasks[0].title, "Grandchild")
    }

    func testOrphanedChild_includedAtTopLevel() {
        let reminders = [
            FlatReminder(id: "child", parentId: "missing", reminder: makeReminder(title: "Orphan")),
        ]
        let nested = nestSubtasks(reminders)
        XCTAssertEqual(nested.count, 1)
        XCTAssertEqual(nested[0].title, "Orphan")
    }

    private func makeReminder(title: String) -> ExportedReminder {
        ExportedReminder(
            title: title, notes: nil, isCompleted: false, priority: 0,
            dueDate: nil, completionDate: nil, creationDate: nil,
            lastModifiedDate: nil, recurrenceRules: [], subtasks: [],
            url: nil, location: nil, alarms: []
        )
    }
}
