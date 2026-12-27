# QA and Testing

## Status

Flutter 3.35.7 on Windows resolved the dependencies and generated Drift code. All 17 automated tests passed. They include a database upgrade from version 1, restoring older backups and preserving dated restocks through an encrypted backup. Backup tests cover an encrypted export and restore through a simulated Android file picker, password mismatch, cancellation and the file size limit. Widget coverage includes medicine entry, dose confirmations, stock changes, language and patient switching, history navigation, and large Marathi text at a width of 320 logical pixels. The tests use an in-memory database and a stand-in for notification scheduling. Check the device matrix below before release.

## Commands

```sh
python3 tool/bootstrap.py
flutter analyze
flutter test
```

## Device matrix

| Test | Expected |
| --- | --- |
| Add two patients | Independent medicine and history views |
| Daily, alternate and weekly | Correct start-anchored dates |
| Add a medicine with a future start date | Date added shows today and the first dose follows the chosen start date |
| Restock twice on the same day | Qty increases by both amounts. Last restock opens two separate dated entries |
| Edit Qty | The total changes and restock history stays unchanged |
| Upgrade from app 1.0.1 | Existing dates and totals remain. Restock history starts empty |
| Repeated Taken | One deduction |
| Undo with insufficient stock | Restore only actual deduction |
| Skip | No stock change |
| Archive | Future requests removed, history retained |
| Permission denied | Test and document actual behavior |
| Android exact alarm denied | Inexact fallback or visible warning |
| Screen off and reboot | Record delivery and timing |
| iOS notification limit | Requests stay within bounded window |
| App closed past horizon | User sees documented limitation during testing |
| Backup wrong password or tampering | No database replacement |
| Save to Google Drive | Choose a Drive folder, verify the dated .ambackup appears on another device and test after Drive finishes uploading |
| Restore from Google Drive | Pick the uploaded file, check the filename in the confirmation and compare the restored profiles, dose statuses, quantities and dated restocks |
| Cancel either picker or lose connectivity | Check for a clear result and verify local records are unchanged |
| Restore valid backup | All profiles and records restored |
| Timezone and DST change | Record scheduling and timestamp behavior |
| TalkBack and VoiceOver | Controls and status understandable |

## Release gate

Test on physical Android and iPhone devices. Record OS, build and permission state. Resolve data-loss and reminder defects before distribution.
