# Technical Architecture

```mermaid
flowchart TD
  UI[Flutter Material UI] --> State[Riverpod controller]
  State --> Repo[Repository]
  Repo --> Drift[Drift SQLite]
  State --> Reminders[Reminder service]
  Reminders --> OS[Android and iOS notifications]
  State --> Backup[Encrypted backup service]
  Backup --> Repo
  Backup --> Files[System file picker]
```

## Components

| Component | Responsibility |
| --- | --- |
| UI | Dashboard, medicine form, inventory, history and settings |
| Riverpod | Selected patient, language and refresh coordination |
| Repository | Recurrence, dose materialization, transactional stock and restore |
| Drift | SQLite schema, queries and migrations |
| Reminder service | Device timezone, permission requests and bounded notification scheduling |
| Backup service | PBKDF2 key derivation and AES-GCM authenticated encryption |

## Scheduling

Schedules use local calendar dates and HH:mm times. Recurrence is anchored to the start date. A generated-until watermark limits historical materialization. Notification candidates are sorted globally across patients, limited to 48 requests and 14 days per schedule from today or its future start date, then scheduled with unique per-refresh IDs.

The app replaces pending requests on launch, resume and relevant changes. No reliable background replenishment is implemented. A closed app can run out of reminders. Test timezone changes, daylight saving transitions and platform limits before release.

## Data integrity

Mark and Undo run inside SQLite transactions. Dose keys prevent duplicate materialization. A repeated mark does not deduct twice. Restore validates data and replaces records transactionally.

## Integration

No network API is exposed. The OpenAPI file is a proposed optional adapter contract for future design work. The prior Kotlin database and plaintext backups are not automatically migrated.
