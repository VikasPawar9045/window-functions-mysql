# Sales Performance - MySQL Window Functions

I created this project to practice **Window Functions** in MySQL.  
It uses a simple sales team dataset with 3 tables so the focus stays entirely on the queries.

---

## Tables

```
departments  →  4 rows   (North, South, West, East teams)
employees    →  15 rows  (sales staff with salaries)
monthly_sales → 90 rows  (Jan–Jun 2026 sales data)
```

## ER Diagram

```mermaid
erDiagram
    DEPARTMENTS ||--o{ EMPLOYEES : has
    EMPLOYEES ||--o{ MONTHLY_SALES : records
```

---

## Window Functions Covered

| Function | Query | What it does |
|---|---|---|
| `ROW_NUMBER()` | Q1 | Unique serial number per row |
| `RANK()` | Q2 | Ranking with gaps on ties |
| `DENSE_RANK()` | Q3 | Ranking without gaps on ties |
| `RANK vs DENSE_RANK` | Q4 | Side by side comparison |
| `PARTITION BY` | Q5 | Rank inside each department |
| `NTILE(4)` | Q6 | Split into performance quartiles |
| `SUM() OVER()` | Q7 | Running total |
| `AVG() OVER()` | Q8 | Dept average next to each row |
| `LAG()` | Q9 | Compare with previous month |
| `LEAD()` | Q10 | Preview next month's sale |
| `FIRST_VALUE()` | Q11 | Top earner in each dept |
| `SUM() cumulative` | Q12 | Monthly running total per employee |
| `PERCENT_RANK()` | Q13 | Salary percentile |
| `COUNT() OVER()` | Q14 | Row count without GROUP BY |
| `MAX() MIN() OVER()` | Q15 | Dept range alongside each row |
| `RANK() best month` | Q16 | Each employee's best sales month |

---

## How to Run

```bash
mysql -u root -p < schema/01_create_database.sql
mysql -u root -p < schema/02_create_tables.sql
mysql -u root -p < data/sample_data.sql
mysql -u root -p sales_performance_db < queries/window_functions_queries.sql
```

---

## Project Structure

```
window-functions-mysql/
├── schema/
│   ├── 01_create_database.sql
│   └── 02_create_tables.sql
├── data/
│   └── sample_data.sql
└── queries/
    └── window_functions_queries.sql
```

---

## Tech Used

MySQL 8.0

## Author

Vikas — practicing SQL for Data Analyst roles
