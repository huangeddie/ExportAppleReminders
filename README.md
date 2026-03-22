# ExportAppleReminders

A fast Swift CLI tool that exports all your Apple Reminders data to JSON using EventKit.

## Why?

The AppleScript/osascript interface to Reminders is painfully slow. This tool uses EventKit directly, which talks to the Reminders database natively — exporting thousands of reminders in under a second.

## What it exports

Two JSON files to your Desktop:

- `reminders-export.json` — full dump of all reminders (completed and incomplete)
- `reminders-incomplete.json` — only incomplete reminders

Each reminder includes every field EventKit exposes:

| Field | Description |
|-------|-------------|
| title | Reminder title |
| notes | Body text |
| isCompleted | Completion status |
| priority | 0 (none), 1 (high), 5 (medium), 9 (low) |
| dueDate | Due date if set |
| completionDate | When it was completed |
| creationDate | When it was created |
| lastModifiedDate | Last modification timestamp |
| recurrenceRules | Frequency, interval, end conditions |
| subtasks | Nested child reminders |
| url | Attached URL |
| location | Location-based trigger info |
| alarms | Alarm configurations |

Reminders are grouped by list, with each list including its title, ID, and color.

## Usage

```bash
swift run ExportAppleReminders
```

On first run, macOS will prompt you to grant Reminders access.

## Output structure

```json
{
  "exportedAt": "2026-03-21T22:30:00Z",
  "lists": [
    {
      "title": "Groceries",
      "id": "...",
      "color": "#83D754",
      "reminders": [
        {
          "title": "Buy milk",
          "notes": "Oat milk preferred",
          "isCompleted": false,
          "priority": 1,
          "dueDate": "2026-03-22T09:00:00Z",
          "subtasks": [],
          ...
        }
      ]
    }
  ]
}
```

## Requirements

- macOS 14 (Sonoma) or later
- Swift 5.9+

## Building

```bash
swift build
```

The built binary is at `.build/debug/ExportAppleReminders`.

## Limitations

- Reminder list sections (groupings within a list) are not exported — Apple does not expose sections through the EventKit API.
- Subtask parent-child relationships use an undocumented EventKit property. If it's unavailable on your macOS version, subtasks will appear at the top level of their respective lists.

## License

MIT
