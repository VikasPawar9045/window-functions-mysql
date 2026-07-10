USE sales_performance_db;

-- ================================================
-- Window Functions Practice Queries
-- ================================================
-- Window functions let you do calculations across
-- rows without collapsing them like GROUP BY does.
-- Syntax: function() OVER (PARTITION BY .. ORDER BY ..)
-- ================================================


-- 1. ROW_NUMBER
-- assign a serial number to each employee ordered by salary
SELECT
    ROW_NUMBER() OVER (ORDER BY salary DESC) AS sr_no,
    full_name,
    job_title,
    salary
FROM employees;


-- 2. RANK
-- rank employees by salary (ties get same rank, next rank skips)
-- e.g. 1, 2, 2, 4
SELECT
    RANK() OVER (ORDER BY salary DESC) AS rnk,
    full_name,
    salary
FROM employees;


-- 3. DENSE_RANK
-- same as RANK but no gaps after a tie
-- e.g. 1, 2, 2, 3
SELECT
    DENSE_RANK() OVER (ORDER BY salary DESC) AS dense_rnk,
    full_name,
    salary
FROM employees;


-- 4. RANK vs DENSE_RANK side by side
-- useful to understand the difference clearly
SELECT
    RANK()       OVER (ORDER BY salary DESC) AS rank_with_gap,
    DENSE_RANK() OVER (ORDER BY salary DESC) AS rank_no_gap,
    full_name,
    salary
FROM employees;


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


-- 6. NTILE(4) - divide employees into 4 groups based on salary
-- 1 = top 25%, 4 = bottom 25%
SELECT
    full_name,
    salary,
    NTILE(4) OVER (ORDER BY salary DESC) AS quartile
FROM employees;


-- 7. SUM() OVER - running total of salaries
SELECT
    full_name,
    salary,
    SUM(salary) OVER (ORDER BY salary DESC) AS running_total
FROM employees;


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


-- 9. LAG() - compare each month's sale with previous month
-- LAG(col, 1) gives the value 1 row behind
SELECT
    e.full_name,
    DATE_FORMAT(ms.sale_month, '%b %Y') AS month,
    ms.sale_amount,
    LAG(ms.sale_amount, 1) OVER (
        PARTITION BY ms.emp_id
        ORDER BY ms.sale_month
    ) AS prev_month,
    ms.sale_amount - LAG(ms.sale_amount, 1) OVER (
        PARTITION BY ms.emp_id
        ORDER BY ms.sale_month
    ) AS change_vs_prev
FROM monthly_sales ms
JOIN employees e ON ms.emp_id = e.emp_id
WHERE e.emp_id IN (1, 5, 9)
ORDER BY e.full_name, ms.sale_month;


-- 10. LEAD() - see what the next month's sale will be
SELECT
    e.full_name,
    DATE_FORMAT(ms.sale_month, '%b %Y') AS month,
    ms.sale_amount,
    LEAD(ms.sale_amount, 1) OVER (
        PARTITION BY ms.emp_id
        ORDER BY ms.sale_month
    ) AS next_month_sale
FROM monthly_sales ms
JOIN employees e ON ms.emp_id = e.emp_id
WHERE e.emp_id IN (1, 5, 9)
ORDER BY e.full_name, ms.sale_month;


-- 11. FIRST_VALUE - who is the top earner in each department
SELECT
    d.dept_name,
    e.full_name,
    e.salary,
    FIRST_VALUE(e.full_name) OVER (
        PARTITION BY e.dept_id
        ORDER BY e.salary DESC
    ) AS top_earner
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
ORDER BY d.dept_name, e.salary DESC;


-- 12. Cumulative sales per employee month by month
SELECT
    e.full_name,
    DATE_FORMAT(ms.sale_month, '%b %Y') AS month,
    ms.sale_amount,
    SUM(ms.sale_amount) OVER (
        PARTITION BY ms.emp_id
        ORDER BY ms.sale_month
    ) AS cumulative_sales
FROM monthly_sales ms
JOIN employees e ON ms.emp_id = e.emp_id
WHERE e.emp_id IN (9, 5, 1)
ORDER BY e.full_name, ms.sale_month;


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


-- 16. Best sales month for each employee
SELECT full_name, month, best_sale
FROM (
    SELECT
        e.full_name,
        DATE_FORMAT(ms.sale_month, '%b %Y') AS month,
        ms.sale_amount AS best_sale,
        RANK() OVER (
            PARTITION BY ms.emp_id
            ORDER BY ms.sale_amount DESC
        ) AS rnk
    FROM monthly_sales ms
    JOIN employees e ON ms.emp_id = e.emp_id
) ranked
WHERE rnk = 1
ORDER BY best_sale DESC;
