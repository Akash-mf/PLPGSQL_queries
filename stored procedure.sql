CREATE TABLE employees (
    emp_id SERIAL PRIMARY KEY,      -- auto-generated integer
    emp_name VARCHAR(100),          -- stores employee name (text)
    department VARCHAR(50),         -- stores department name
    salary NUMERIC(10,2)            -- stores salary (decimal)
);


INSERT INTO employees (emp_name, department, salary) VALUES
('John Doe', 'IT', 60000),
('Jane Smith', 'HR', 50000),
('Alice Brown', 'Finance', 70000),
('Bob White', 'IT', 55000);

SELECT * FROM employees;

CREATE OR REPLACE PROCEDURE increase_it_salary()
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE employees
    SET salary = salary * 1.10
    WHERE department = 'IT';
    
    RAISE NOTICE 'Salaries in IT department increased by 10%%';
END;
$$;


CALL increase_it_salary();


SELECT * FROM employees;


CREATE OR REPLACE PROCEDURE increase_salary_by_dept(
    dept_name VARCHAR,
    percent_increase NUMERIC
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE employees
    SET salary = salary * (1 + percent_increase / 100)
    WHERE department = dept_name;

    RAISE NOTICE 'Salaries in department % increased by %%%', dept_name, percent_increase;
END;
$$;

CALL increase_salary_by_dept('HR', 15);


SELECT * FROM employees;


-- IN parameter


CREATE OR REPLACE PROCEDURE increase_emp_salary(
    emp_id_in INT,         -- IN parameter
    percent_in NUMERIC     -- IN parameter
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE employees
    SET salary = salary * (1 + percent_in / 100)
    WHERE emp_id = emp_id_in;

    RAISE NOTICE 'Salary of employee % increased by %%%', emp_id_in, percent_in;
END;
$$;

CALL increase_emp_salary(1, 20);  -- Increases salary of emp_id = 1 by 20%

--OUT
CREATE OR REPLACE PROCEDURE count_employees_in_dept(
    dept_name IN VARCHAR,
    emp_count OUT INT
)
LANGUAGE plpgsql
AS $$
BEGIN
    SELECT COUNT(*) INTO emp_count
    FROM employees
    WHERE department = dept_name;
END;
$$;

CALL count_employees_in_dept('IT', NULL);

-- INOUT 

CREATE OR REPLACE PROCEDURE adjust_salary(
    INOUT emp_salary NUMERIC
)
LANGUAGE plpgsql
AS $$
BEGIN
    emp_salary := emp_salary * 1.10;
END;
$$;

CALL adjust_salary(50000);



