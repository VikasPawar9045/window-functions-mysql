-- Vikas Pawar | Team performance and monthly sales | MySQL 8 | INR
USE sales_performance_db;

-- 1. ROW_NUMBER
-- assign a serial number to each employee ordered by salary
SELECT
    ROW_NUMBER() OVER (ORDER BY salary DESC, emp_id) AS sr_no,
    full_name,
    job_title,
    salary
FROM employees ORDER BY salary DESC, emp_id;

-- 2. RANK
-- rank employees by salary (ties get same rank, next rank skips)
-- e.g. 1, 2, 2, 4
SELECT
    RANK() OVER (ORDER BY salary DESC) AS rnk,
    full_name,
    salary
FROM employees ORDER BY salary DESC, emp_id;

-- 3. DENSE_RANK
-- same as RANK but no gaps after a tie
-- e.g. 1, 2, 2, 3
SELECT
    DENSE_RANK() OVER (ORDER BY salary DESC) AS dense_rnk,
    full_name,
    salary
FROM employees ORDER BY salary DESC, emp_id;

-- 4. Compare tied monthly sales, including two employees on ₹88,000 in February.
SELECT sale_month, emp_id, sale_amount,
       RANK() OVER w AS rank_with_gaps, DENSE_RANK() OVER w AS rank_without_gaps
FROM monthly_sales
WINDOW w AS (PARTITION BY sale_month ORDER BY sale_amount DESC)
ORDER BY sale_month, rank_with_gaps, emp_id;

-- 5. PARTITION BY - rank employees inside each department
-- each dept gets its own ranking starting from 1
SELECT
    d.dept_name,
    e.full_name,
    e.salary,
    RANK() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS rank_in_dept
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
ORDER BY d.dept_name, rank_in_dept;

-- 6. Split employees into four groups by total sales.
WITH totals AS (
    SELECT emp_id, SUM(sale_amount) AS sales_inr FROM monthly_sales GROUP BY emp_id
)
SELECT e.emp_id, e.full_name, t.sales_inr,
       NTILE(4) OVER (ORDER BY t.sales_inr DESC, e.emp_id) AS sales_quartile
FROM totals t JOIN employees e ON e.emp_id = t.emp_id
ORDER BY t.sales_inr DESC, e.emp_id;

-- 7. Running payroll. Advance one row at a time even for equal salaries.
SELECT emp_id, full_name, salary,
       SUM(salary) OVER (ORDER BY salary DESC, emp_id ROWS UNBOUNDED PRECEDING) AS running_payroll
FROM employees ORDER BY salary DESC, emp_id;

-- 8. AVG() OVER (PARTITION BY) - each employee vs their dept average
SELECT
    d.dept_name,
    e.full_name,
    e.salary,
    ROUND(AVG(e.salary) OVER (PARTITION BY e.dept_id), 0) AS dept_avg,
    e.salary - ROUND(AVG(e.salary) OVER (PARTITION BY e.dept_id), 0) AS diff_from_avg
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
ORDER BY d.dept_name, e.salary DESC;

-- 9. Only compare consecutive months. Growth is undefined after a zero month.
WITH history AS (
    SELECT emp_id, sale_month, sale_amount,
           LAG(sale_month) OVER w AS prior_month, LAG(sale_amount) OVER w AS prior_amount
    FROM monthly_sales
    WINDOW w AS (PARTITION BY emp_id ORDER BY sale_month)
), aligned AS (
    SELECT emp_id, sale_month, sale_amount,
           CASE WHEN DATE_ADD(prior_month, INTERVAL 1 MONTH) = sale_month
                THEN prior_amount END AS prior_sales
    FROM history
)
SELECT emp_id, sale_month, sale_amount, prior_sales,
       sale_amount - prior_sales AS change_inr,
       ROUND(100 * (sale_amount - prior_sales) / NULLIF(prior_sales, 0), 2) AS growth_pct
FROM aligned ORDER BY emp_id, sale_month;

-- 10. Next recorded observation, with its actual date.
SELECT emp_id, sale_month, sale_amount,
       LEAD(sale_month) OVER w AS next_recorded_month,
       LEAD(sale_amount) OVER w AS next_recorded_sales
FROM monthly_sales
WINDOW w AS (PARTITION BY emp_id ORDER BY sale_month)
ORDER BY emp_id, sale_month;

-- 11. FIRST_VALUE - who is the top earner in each department
SELECT
    d.dept_name,
    e.full_name,
    e.salary,
    FIRST_VALUE(e.full_name) OVER (
        PARTITION BY e.dept_id
        ORDER BY e.salary DESC, e.emp_id
    ) AS top_earner
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
ORDER BY d.dept_name, e.salary DESC;

-- 12. Cumulative sales reset for each employee.
SELECT emp_id, sale_month, sale_amount,
       SUM(sale_amount) OVER (PARTITION BY emp_id ORDER BY sale_month
                              ROWS UNBOUNDED PRECEDING) AS cumulative_sales
FROM monthly_sales ORDER BY emp_id, sale_month;

-- 13. PERCENT_RANK - salary percentile of each employee
-- 1.0 = top, 0.0 = bottom
SELECT
    full_name,
    salary,
    ROUND(PERCENT_RANK() OVER (ORDER BY salary) * 100, 1) AS percentile
FROM employees
ORDER BY salary DESC;

-- 14. COUNT() OVER - total employees in each dept without GROUP BY
SELECT
    d.dept_name,
    e.full_name,
    COUNT(e.emp_id) OVER (PARTITION BY e.dept_id) AS total_in_dept
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
ORDER BY d.dept_name;

-- 15. MAX and MIN OVER - highest and lowest salary in dept alongside each row
SELECT
    d.dept_name,
    e.full_name,
    e.salary,
    MAX(e.salary) OVER (PARTITION BY e.dept_id) AS dept_max,
    MIN(e.salary) OVER (PARTITION BY e.dept_id) AS dept_min
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
ORDER BY d.dept_name, e.salary DESC;

-- 16. Return every best month for each person, including ties.
WITH ranked AS (
    SELECT emp_id, sale_month, sale_amount,
           RANK() OVER (PARTITION BY emp_id ORDER BY sale_amount DESC) AS sales_rank
    FROM monthly_sales
)
SELECT e.emp_id, e.full_name, r.sale_month, r.sale_amount AS best_sales
FROM ranked r JOIN employees e ON e.emp_id = r.emp_id
WHERE r.sales_rank = 1 ORDER BY best_sales DESC, e.emp_id, r.sale_month;

-- 17. Rank teams by total and by sales per contributing employee.
WITH teams AS (
    SELECT e.dept_id, COUNT(DISTINCT e.emp_id) AS reps,
           COUNT(*) AS rep_months, SUM(m.sale_amount) AS sales_inr
    FROM monthly_sales m JOIN employees e ON e.emp_id = m.emp_id
    GROUP BY e.dept_id
)
SELECT d.dept_name, t.reps, t.rep_months, t.sales_inr,
       ROUND(t.sales_inr / t.reps, 2) AS sales_per_rep,
       DENSE_RANK() OVER (ORDER BY t.sales_inr DESC) AS total_rank,
       DENSE_RANK() OVER (ORDER BY t.sales_inr / t.reps DESC) AS per_rep_rank
FROM teams t JOIN departments d ON d.dept_id = t.dept_id
ORDER BY total_rank, d.dept_id;

-- 18. Company sales by month with month-over-month growth.
WITH totals AS (
    SELECT sale_month, SUM(sale_amount) AS sales_inr, COUNT(DISTINCT emp_id) AS reps
    FROM monthly_sales GROUP BY sale_month
), monthly AS (
    SELECT *, CASE WHEN DATE_ADD(LAG(sale_month) OVER w, INTERVAL 1 MONTH) = sale_month
                   THEN LAG(sales_inr) OVER w END AS prior_sales
    FROM totals WINDOW w AS (ORDER BY sale_month)
)
SELECT sale_month, reps, sales_inr, prior_sales,
       ROUND(100 * (sales_inr - prior_sales) / NULLIF(prior_sales, 0), 2) AS growth_pct,
       SUM(sales_inr) OVER (ORDER BY sale_month ROWS UNBOUNDED PRECEDING) AS cumulative_inr
FROM monthly ORDER BY sale_month;
