"""Rebuild the database from the CSV and run every analysis query. Standard library only."""
import csv
import sqlite3
from pathlib import Path

ROOT = Path(__file__).parent
db = sqlite3.connect(":memory:")

db.execute("""CREATE TABLE raw_emissions (
    country TEXT, iso_code TEXT, year TEXT, population TEXT,
    gdp TEXT, co2 TEXT, consumption_co2 TEXT)""")
with open(ROOT / "data" / "owid_co2_subset.csv", newline="", encoding="utf-8") as f:
    rows = csv.reader(f)
    next(rows)  # header
    db.executemany("INSERT INTO raw_emissions VALUES (?,?,?,?,?,?,?)", rows)

db.executescript((ROOT / "sql" / "01_model.sql").read_text())

# Every other .sql file holds one query, saved to results/<same name>.csv
(ROOT / "results").mkdir(exist_ok=True)
for path in sorted((ROOT / "sql").glob("*.sql")):
    if path.name == "01_model.sql":
        continue
    cur = db.execute(path.read_text())
    header = [c[0] for c in cur.description]
    result = cur.fetchall()
    with open(ROOT / "results" / f"{path.stem}.csv", "w", newline="", encoding="utf-8") as f:
        out = csv.writer(f)
        out.writerow(header)
        out.writerows(result)
    print(f"\n== {path.stem} ({len(result)} rows)")
    print(header)
    for row in result[:15]:
        print(row)
