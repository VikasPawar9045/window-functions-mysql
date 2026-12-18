# Sales team performance with MySQL window functions

**[Vikas Pawar](https://github.com/VikasPawar9045) · MySQL 8 · January–June 2026**

Would the same team lead if I adjusted for headcount? I compared six months of simulated sales for 15 employees across four teams. **West led on both total sales and sales per person.** The gap between North and East narrowed after accounting for East’s smaller team.

[Explore all 18 queries](queries/window_functions_queries.sql) · [View the source data](data/sample_data.sql)

## Six-month results

| Team | Sales reps | Total sales | Sales per rep |
|---|---:|---:|---:|
| West | 4 | ₹20,05,000 | ₹5,01,250 |
| South | 4 | ₹18,81,000 | ₹4,70,250 |
| North | 4 | ₹17,79,000 | ₹4,44,750 |
| East | 3 | ₹12,82,000 | ₹4,27,333.33 |

Sales rose from ₹10,96,000 in January to ₹12,52,000 in June. June had the largest monthly increase at **4.68%**. All 15 employees have a record in each month, so the change reflects sales by the same group.

## What the queries show

| Question | Queries | Method |
|---|---|---|
| How do tied results affect a leaderboard? | 1–5 | Compare row numbers, ranks and dense ranks. |
| How do earnings and sales vary? | 6–8, 11, 13–15 | Use quartiles, team averages, percentiles and ranges. |
| What changed since the previous month? | 9–10, 12 | Compare adjacent months and track running totals. |
| When did each employee achieve their best result? | 16 | Retain every month tied for first place. |
| Who led overall and per person? | 17 | Rank team totals alongside sales per rep. |
| What was the sales trend? | 18 | Compare months and accumulate ₹69,47,000 across six months. |

**A tie in the sample** · In February, two people sold ₹88,000 each. Both ranked fourth. The next seller ranked sixth with `RANK()` and fifth with `DENSE_RANK()`. Query 4 shows both results side by side.

## Run in MySQL Workbench

Use MySQL 8.0.16 or later. If `sales_performance_db` already exists, choose a fresh name in all four scripts first. Run each file in full once, in order.

1. [Create the database](schema/01_create_database.sql)
2. [Create the tables](schema/02_create_tables.sql)
3. [Load 4 departments, 15 employees and 90 monthly records](data/sample_data.sql)
4. [Run the window queries](queries/window_functions_queries.sql)

I checked the sample on MySQL 8.0.46. The schema enforces one row per employee per month. Queries 9 and 18 leave growth blank if the preceding calendar month is missing or its sales were zero.
