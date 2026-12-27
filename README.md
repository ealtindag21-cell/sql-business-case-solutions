# SQL Business Case & Interview Solutions (Amazon / Stripe / Booking / Big 4)

A runnable library of **10 real-world Business Analytics & Data Analyst SQL interview cases** covering **CTEs, Window Functions (`LAG`, `LEAD`, `DENSE_RANK`, Rolling Averages, Cumulative Sums), Cohort Retention, Pareto 80/20 Revenue Share, A/B Test Lift, and Fraud Velocity Detection**.

Every query is automatically executed and verified against an in-memory multi-table European commerce SQLite database (`customers`, `orders`, `ab_test_sessions`).

---

## Included SQL Cases (`sql/interview_cases.sql`)

| # | Company Pattern | Analytical Topic | Key SQL Concepts |
|---|---|---|---|
| **01** | Amazon | Month-over-Month (MoM) Revenue Growth % | `CTE`, `LAG()`, `NULLIF()` |
| **02** | Amazon | Top 2 Highest-Spending Customers per Country | `JOIN`, `DENSE_RANK() OVER (PARTITION BY)` |
| **03** | Stripe | Rolling 7-Day Moving Average Payment Volume | `AVG() OVER (ROWS BETWEEN 6 PRECEDING...)` |
| **04** | Booking.com | Repeat Purchase Rate & AOV by Segment | Nested Aggregation, Conditional `SUM(CASE)` |
| **05** | Stripe | Payment Failure & Refund Loss Rate by Market | Multi-status KPI Aggregation |
| **06** | Deloitte | Cumulative Revenue Share (Pareto 80/20) | Running `SUM() OVER ()` |
| **07** | Amazon | Acquisition Cohort Multi-Month Retention | First-Order Cohort CTE + Self-Join |
| **08** | Meta / Google | A/B Pricing Experiment Conversion & RPV Lift | Experiment Group Funnel Metrics |
| **09** | Amazon | Average Days Between Consecutive Orders | `LEAD()`, `JULIANDAY()` Date Math |
| **10** | FinTech | Same-Day High-Velocity Burst Detection | `GROUP BY` + `HAVING COUNT(*) >= 3` |

---

## Run & Verify All 10 SQL Cases Locally

```bash
python3 run_tests.py
```

*Zero external dependencies — runs on Python 3.10+ standard library.*

**Author:** Efe Altindag — BSc (Hons) Computer Science, UWE Bristol | [Portfolio Website](https://ealtindag21-cell.github.io)
