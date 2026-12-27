# Database Schema

## Storage

Drift defines schema version 2 in lib/data/database.dart. The companion database-schema.sql is a reference SQLite creation script. Drift creates the runtime database in application storage.

```mermaid
erDiagram
  PATIENTS ||--o{ MEDICINES : owns
  PATIENTS ||--o{ DOSES : owns
  MEDICINES ||--o{ DOSES : schedules
  MEDICINES ||--o{ RESTOCKS : receives
```

| Table | Fields |
| --- | --- |
| patients | id, name |
| medicines | id, patient, name, dose, quantity, unit, stock, low, start, end, frequency, times, instructions, created, archived_at, generated_until |
| doses | dose_key, medicine, patient, name, label, quantity, unit, due, day, time, status, taken_at, deducted |
| restocks | id, medicine, day, amount |

## Rules

Dates are ISO local dates and times are HH:mm. Times is a JSON array. Timestamp fields use epoch milliseconds. Quantity and stock use the same unit. The dose key combines medicine ID, local date and scheduled time.

Foreign keys link patients and medicines. Application validation enforces supported frequencies and nonnegative stock. The dose_day index supports patient/date lookup.

## Transactions

Taken deducts available stock once and stores the actual deduction. Undo restores it. Restore replaces all tables after authenticated decryption and validation.

The Medicines screen displays medicines.stock as Qty. Restock increases it and records the local day and amount in a single transaction. The restock_medicine index supports the history ordered by descending ID, including separate entries on the same day. Edit Qty replaces the total without adding a history entry. Neither operation changes medicines.created.

## Migration

Version 2 creates the restocks table and its index. Version 1 backups restore with an empty restock history. Existing Kotlin app data needs a separate explicit import design.
