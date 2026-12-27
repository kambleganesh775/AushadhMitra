# API Specification

## Current interface

The app calls Dart methods in process. No HTTP server or network API is shipped.

| Method | Purpose |
| --- | --- |
| Repository.patients() | List profiles |
| Repository.addPatient(name) | Create profile |
| Repository.medicines(patient) | List medicines |
| Repository.addMedicine(...) | Validate and save schedule |
| Repository.ensureToday() | Materialize scheduled doses |
| Repository.doses(patient, day) | Read daily history |
| Repository.mark(key, status) | Taken, Skipped or Pending with stock transaction |
| Repository.inventory(patient) | List medicines with the latest restock date and amount |
| Repository.restocksFor(medicine) | Return dated additions in reverse entry order |
| Repository.stock(id, value, replace) | Add a dated restock or replace the current Qty when replace is true |
| Repository.archive(id) | Stop future scheduling |
| BackupService.export(password) | Encrypt a local backup |
| BackupService.restore(bytes, password) | Authenticate, decrypt and restore |

## Proposed HTTP adapter

openapi.yaml retains a proposed device-local contract for future integration. It is unimplemented. Some operations, including editing medicine details, require new repository methods. Do not expose a listening service by default.

Use patient authorization, short-lived credentials and loopback-only binding if an adapter is approved. Return 400 for validation errors, 401 or 403 for access failures, 404 for missing records and 409 for conflicting dose state. Treat refill as additive and avoid blind retries.
