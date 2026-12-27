# Product Requirements

## Users

Patients and caregivers sharing a device to record prescribed medicine schedules.

## Requirements

| ID | Requirement | Acceptance | Source status |
| --- | --- | --- | --- |
| FR-01 | Profiles | Add and switch patient views | In source |
| FR-02 | Medicine entry | Validate quantity, stock, dates and times | In source |
| FR-03 | Recurrence | Daily, alternate-day and weekly anchored to start | In source |
| FR-04 | Reminders | Schedule local requests and show last scheduled time | In source, device QA pending |
| FR-05 | Intake | Confirm Taken or Skip, then support Undo | In source |
| FR-06 | Stock | Deduct once, restore actual deduction, refill and correct | In source |
| FR-07 | History | Browse a selected date per patient | In source |
| FR-08 | Backup | Password-encrypted export and transactional restore | In source, testing pending |
| FR-09 | Language | Switch main labels among Marathi, Hindi and English | Partial localization |
| FR-10 | Maintenance | Archive and preserve records | In source |

## Rules

Pending past doses display as Not recorded. Stock is never automatically deducted by a notification. A short stock warning appears before recording and only the available stock is deducted. Undo restores the actual deduction.

## Constraints

The reminder window is capped at 48 requests and a 14-day window per schedule from today or its future start date. Opening or resuming the app renews the window. Users must reopen before the last scheduled request. Device settings can suppress reminders.

## Deferred

Schedule revisions, app lock, database encryption, full localization, remote sync and guaranteed background replenishment require further work.
