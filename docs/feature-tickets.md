# Feature Tickets

| ID | Priority | Work | Acceptance | Status |
| --- | --- | --- | --- | --- |
| FL-01 | P0 | Flutter setup | Bootstrap generates both shells and Drift code | Source ready, build pending |
| FL-02 | P0 | Profiles and medicine form | Validated schedules save per patient | In source |
| FL-03 | P0 | Dose marking | Repeated Taken deducts once, Undo restores deduction | In source |
| FL-04 | P0 | Local reminders | Permissions, bounded scheduling and visible horizon | In source, device QA pending |
| FL-05 | P0 | Inventory | Refill, correction and low-stock warning | In source |
| FL-06 | P1 | Encrypted backup | Wrong password fails before restore | In source, testing pending |
| FL-07 | P1 | Localization | Main labels in three languages | Partial |
| FL-08 | P0 | Build verification | Analyze, tests and Android/iOS builds pass | Pending |
| FL-09 | P0 | Device QA | Screen-off, permission and reboot cases documented | Pending |
| FL-10 | P1 | Schedule revisions | Change future schedule while preserving history | Planned |
| FL-11 | P1 | Privacy | Design app lock, database protection and recovery | Planned |
| FL-12 | P0 | Reminder continuity | Evaluate repeating rules and limited-window renewal on both platforms | Planned |

## Definition of done

Review changes, run relevant tests and record physical-device results. Block release on data loss, duplicate deductions or unexplained reminder failures.
