import XCTest
@testable import ExportAppleRemindersLib

final class ModelsTests: XCTestCase {
    func testReminderEncodesToExpectedJSON() throws {
        let reminder = ExportedReminder(
            title: "Buy milk",
            notes: "Oat milk",
            isCompleted: false,
            priority: 1,
            dueDate: nil,
            completionDate: nil,
            creationDate: "2026-03-20T10:00:00Z",
            lastModifiedDate: "2026-03-20T10:00:00Z",
            recurrenceRules: [],
            subtasks: [],
            url: nil,
            location: nil,
            alarms: []
        )

        let data = try JSONEncoder().encode(reminder)
        let dict = try JSONSerialization.jsonObject(with: data) as! [String: Any]

        XCTAssertEqual(dict["title"] as? String, "Buy milk")
        XCTAssertEqual(dict["notes"] as? String, "Oat milk")
        XCTAssertEqual(dict["isCompleted"] as? Bool, false)
        XCTAssertEqual(dict["priority"] as? Int, 1)
    }

    func testExportDataEncodesToExpectedStructure() throws {
        let list = ExportedList(
            title: "Groceries",
            id: "ABC",
            color: "#FF0000",
            reminders: []
        )
        let export = ExportData(
            exportedAt: "2026-03-21T00:00:00Z",
            lists: [list]
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        let data = try encoder.encode(export)
        let dict = try JSONSerialization.jsonObject(with: data) as! [String: Any]

        XCTAssertNotNil(dict["exportedAt"])
        let lists = dict["lists"] as! [[String: Any]]
        XCTAssertEqual(lists.count, 1)
        XCTAssertEqual(lists[0]["title"] as? String, "Groceries")
    }
}
