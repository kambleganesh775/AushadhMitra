# Frontend Specification

## UI

Flutter Material 3 screens use a teal theme and scrollable layouts. Riverpod holds the selected patient and language.

| Screen | Content | Action |
| --- | --- | --- |
| Today | Patient, reminder horizon, progress and dose cards | Taken, Skip, Undo |
| Medicines | Name, instructions, Date added, Qty, Low Qty and Last restock | Restock, view restock history, Edit Qty, archive |
| Add medicine | Name, Date added, dose text, per-dose amount, unit, Qty, schedule dates, frequency and times | Save |
| History | Date picker and dose records | Review and undo |
| Settings | Language, notification permissions, test and backup | Enable, export, restore |

## States

Today shows pending doses first and retains time order within each group. History lists the selected day's doses chronologically. Pending doses past due display Not recorded. Confirm changes to intake and archive. Show a warning for insufficient stock. Empty inventory and failed loading have visible states.

## Accessibility

Use system text scaling, visible labels and text status alongside color. Validate TalkBack, VoiceOver, large fonts and keyboard behavior on devices.

## Gaps

Flutter date and time pickers follow the selected language. Some system dialogs and notifications may still appear in English. Schedule editing and complete form restoration after process death remain planned.
