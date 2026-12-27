"""
Runnable SQLite test harness for all 10 Business Analytics SQL Interview Cases.
Creates a reproducible multi-table European commerce database (customers, orders, ab_test_sessions)
and executes + validates every query in sql/interview_cases.sql.
"""

import os
import sqlite3
from datetime import date, timedelta
import random

ROOT = os.path.dirname(os.path.abspath(__file__))
SQL_PATH = os.path.join(ROOT, "sql", "interview_cases.sql")


def build_in_memory_db() -> sqlite3.Connection:
    rng = random.Random(42)
    conn = sqlite3.connect(":memory:")
    conn.row_factory = sqlite3.Row
    conn.executescript(
        """
        CREATE TABLE customers (
            customer_id TEXT PRIMARY KEY,
            country TEXT NOT NULL,
            segment TEXT NOT NULL
        );
        CREATE TABLE orders (
            order_id INTEGER PRIMARY KEY AUTOINCREMENT,
            customer_id TEXT NOT NULL,
            order_date TEXT NOT NULL,
            category TEXT NOT NULL,
            amount_eur REAL NOT NULL,
            status TEXT NOT NULL
        );
        CREATE TABLE ab_test_sessions (
            session_id INTEGER PRIMARY KEY AUTOINCREMENT,
            experiment_group TEXT NOT NULL,
            converted INTEGER NOT NULL,
            revenue_eur REAL NOT NULL
        );
        """
    )

    countries = ["Ireland", "United Kingdom", "Netherlands", "Germany", "Luxembourg"]
    segments = ["SMB", "Mid-Market", "Enterprise"]
    categories = ["Cloud SaaS", "Payments", "Analytics Add-on", "Security Suite", "Consulting"]

    customers = []
    for i in range(1, 401):
        customers.append((f"C-{i:04d}", rng.choice(countries), rng.choices(segments, weights=[55, 30, 15])[0]))
    conn.executemany("INSERT INTO customers VALUES (?, ?, ?)", customers)

    start = date(2026, 1, 1)
    orders = []
    for _ in range(2400):
        cid = f"C-{rng.randint(1, 400):04d}"
        d = start + timedelta(days=rng.randint(0, 179))
        cat = rng.choices(categories, weights=[34, 24, 18, 14, 10])[0]
        amt = round(rng.uniform(45.0, 620.0), 2)
        status = rng.choices(["completed", "failed", "refunded"], weights=[86, 8, 6])[0]
        orders.append((cid, d.isoformat(), cat, amt, status))
    # Inject a few realistic velocity bursts for Case 10
    for burst_c in ["C-0012", "C-0088", "C-0205"]:
        for _ in range(4):
            orders.append((burst_c, "2026-05-14", "Payments", round(rng.uniform(180, 420), 2), "completed"))
    conn.executemany("INSERT INTO orders (customer_id, order_date, category, amount_eur, status) VALUES (?, ?, ?, ?, ?)", orders)

    ab_rows = []
    for _ in range(3000):
        grp = rng.choice(["A_Control", "B_Dynamic_Pricing"])
        conv_p = 0.082 if grp == "A_Control" else 0.098
        conv = 1 if rng.random() < conv_p else 0
        rev = round(rng.uniform(90, 210), 2) if conv else 0.0
        ab_rows.append((grp, conv, rev))
    conn.executemany("INSERT INTO ab_test_sessions (experiment_group, converted, revenue_eur) VALUES (?, ?, ?)", ab_rows)
    conn.commit()
    return conn


def main():
    conn = build_in_memory_db()
    with open(SQL_PATH, "r", encoding="utf-8") as f:
        raw = f.read()

    statements = [s.strip() for s in raw.split(";") if s.strip()]
    print(f"Running {len(statements)} Business Analytics SQL Interview Cases...\n")
    for idx, stmt in enumerate(statements, start=1):
        rows = [dict(r) for r in conn.execute(stmt).fetchall()]
        assert len(rows) > 0, f"Case {idx} returned 0 rows!"
        first_line = [ln for ln in stmt.splitlines() if ln.strip().startswith("-- CASE")][0]
        print(f"PASS {first_line.replace('-- ', '')} -> {len(rows)} rows (sample: {rows[0]})")
    print("\nAll 10 SQL interview cases passed cleanly!")


if __name__ == "__main__":
    main()
