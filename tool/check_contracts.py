"""Host-side checks of the reference SQL and repository table contract."""
from pathlib import Path
import sqlite3
import re

root = Path(__file__).resolve().parents[1]
db = sqlite3.connect(":memory:")
db.executescript((root / "docs/database-schema.sql").read_text())
assert db.execute("PRAGMA foreign_key_check").fetchall() == []
assert db.execute("SELECT COUNT(*) FROM patients").fetchone()[0] == 1
repo = (root / "lib/data/repository.dart").read_text()
block = repo.split("static const columns", 1)[1].split("Future<Map", 1)[0]
for table, fields in re.findall(r"'(patients|medicines|doses)':\s*\[([^\]]+)\]", block):
    expected = set(re.findall(r"'([^']+)'", fields))
    actual = {row[1] for row in db.execute(f"PRAGMA table_info({table})")}
    assert expected == actual, (table, expected, actual)
    print(table, "columns match")
db.execute("""INSERT INTO medicines(patient,name,dose,quantity,unit,stock,low,start,frequency,times,
    instructions,created) VALUES (1,'Example','1 unit',1,'unit',5,2,'2026-01-01','Daily',
    '["08:00"]','','2026-01-01')""")
db.execute("""INSERT INTO doses(dose_key,medicine,patient,name,label,quantity,unit,due,day,time)
    VALUES ('1|2026-01-01|08:00',1,1,'Example','1 unit',1,'unit',0,'2026-01-01','08:00')""")
try:
    db.execute("INSERT INTO doses SELECT * FROM doses")
except sqlite3.IntegrityError:
    pass
else:
    raise AssertionError("Duplicate dose accepted")
print("Reference SQL and duplicate-key checks passed.")
