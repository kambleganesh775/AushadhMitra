# User Flow

```mermaid
flowchart TD
  A[Open app] --> B[Load local profiles]
  B --> C[Today]
  C --> D[Add medicine]
  D --> E[Validate schedule]
  E -->|Valid| F[Save and renew reminders]
  E -->|Invalid| D
  F --> C
  C --> G[Choose dose]
  G --> H[Confirm Taken or Skip]
  H --> I[Update status and stock]
  I --> C
  C --> J[History and Undo]
  J --> C
```

## Settings journey

Settings provides language, permission request, test notification, backup export and restore. The first launch uses English. For manual backups the user sets a password and selects Google Drive or a local folder in the file picker. For restore the user selects the file first, checks the displayed filename and confirms replacement by entering the password and pressing Restore backup. Authentication and validation precede the database replacement. Cancellation leaves the records unchanged.

## Reminder journey

```mermaid
sequenceDiagram
  participant App
  participant DB as Local database
  participant OS as Notification service
  App->>DB: Read schedules
  App->>OS: Schedule next requests
  OS-->>App: Open when user taps notification
  App->>DB: Select patient and date history
```

A notification does not record intake. The user confirms the action in the app. Reopening renews the scheduling window.
