-- Aushadh Mitra Flutter reference SQLite schema version 2

PRAGMA foreign_keys = ON;

BEGIN;

CREATE TABLE patients (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL);

CREATE TABLE medicines (
            id INTEGER PRIMARY KEY AUTOINCREMENT, patient INTEGER NOT NULL,
            name TEXT NOT NULL, dose TEXT NOT NULL, quantity REAL NOT NULL,
            unit TEXT NOT NULL, stock REAL NOT NULL, low REAL NOT NULL,
            start TEXT NOT NULL, end TEXT, frequency TEXT NOT NULL, times TEXT NOT NULL,
            instructions TEXT NOT NULL, created TEXT NOT NULL, archived_at INTEGER, generated_until TEXT,
            FOREIGN KEY(patient) REFERENCES patients(id));

CREATE TABLE doses (
            dose_key TEXT PRIMARY KEY, medicine INTEGER NOT NULL, patient INTEGER NOT NULL,
            name TEXT NOT NULL, label TEXT NOT NULL, quantity REAL NOT NULL, unit TEXT NOT NULL,
            due INTEGER NOT NULL, day TEXT NOT NULL, time TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'Pending', taken_at INTEGER, deducted REAL NOT NULL DEFAULT 0,
            FOREIGN KEY(medicine) REFERENCES medicines(id), FOREIGN KEY(patient) REFERENCES patients(id));

CREATE INDEX dose_day ON doses(patient, day, due);

CREATE TABLE restocks (
            id INTEGER PRIMARY KEY AUTOINCREMENT, medicine INTEGER NOT NULL REFERENCES medicines(id),
            day TEXT NOT NULL, amount REAL NOT NULL);

CREATE INDEX restock_medicine ON restocks(medicine, id);

INSERT INTO patients(name) VALUES ('My profile');

PRAGMA user_version = 2;

COMMIT;
