USE sales_performance_db;

-- departments table
CREATE TABLE departments (
    dept_id    INT AUTO_INCREMENT PRIMARY KEY,
    dept_name  VARCHAR(100) NOT NULL,
    city       VARCHAR(50)
);

-- employees table
CREATE TABLE employees (
    emp_id     INT AUTO_INCREMENT PRIMARY KEY,
    full_name  VARCHAR(100) NOT NULL,
    dept_id    INT,
    job_title  VARCHAR(100),
    salary     DECIMAL(10,2),
    hire_date  DATE,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

-- monthly sales data for each employee
CREATE TABLE monthly_sales (
    sale_id     INT AUTO_INCREMENT PRIMARY KEY,
    emp_id      INT NOT NULL,
    sale_month  DATE NOT NULL,
    sale_amount DECIMAL(10,2) NOT NULL,
    UNIQUE KEY uq_employee_month (emp_id, sale_month),
    CHECK (DAYOFMONTH(sale_month) = 1),
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);
