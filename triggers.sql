ALTER DATABASE Monday RENAME TO sqltriggers;


\c sqltriggers;   -- (use \c in psql, not USE like MySQL)

-- Employees table
CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    name VARCHAR(100),
    department VARCHAR(100),
    salary NUMERIC(10,2)
);

-- Audit log table
CREATE TABLE employee_audit_log (
    audit_id SERIAL PRIMARY KEY,
    emp_id INT,
    action_type VARCHAR(10),        -- INSERT, UPDATE, DELETE
    old_name VARCHAR(100),
    new_name VARCHAR(100),
    old_department VARCHAR(100),
    new_department VARCHAR(100),
    old_salary NUMERIC(10,2),
    new_salary NUMERIC(10,2),
    salary_level VARCHAR(10),
    salary_change NUMERIC,
    action_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- 2. AFTER INSERT Trigger
CREATE OR REPLACE FUNCTION log_employee_insert()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO employee_audit_log (
        emp_id, action_type, new_name, new_department, new_salary, salary_level
    ) VALUES (
        NEW.emp_id,
        'INSERT',
        NEW.name,
        NEW.department,
        NEW.salary,
        CASE
            WHEN NEW.salary < 3000 THEN 'Low'
            WHEN NEW.salary BETWEEN 3000 AND 7000 THEN 'Medium'
            ELSE 'High'
        END
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER after_insert_employee
AFTER INSERT ON employees
FOR EACH ROW
EXECUTE FUNCTION log_employee_insert();


-- 3. AFTER UPDATE Trigger
CREATE OR REPLACE FUNCTION log_employee_update()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO employee_audit_log (
        emp_id, action_type, old_name, new_name,
        old_department, new_department,
        old_salary, new_salary,
        salary_change, salary_level
    ) VALUES (
        OLD.emp_id,
        'UPDATE',
        OLD.name, NEW.name,
        OLD.department, NEW.department,
        OLD.salary, NEW.salary,
        NEW.salary - OLD.salary,
        CASE
            WHEN NEW.salary < 3000 THEN 'Low'
            WHEN NEW.salary BETWEEN 3000 AND 7000 THEN 'Medium'
            ELSE 'High'
        END
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER after_update_employee
AFTER UPDATE ON employees
FOR EACH ROW
EXECUTE FUNCTION log_employee_update(); 


-- 4. AFTER DELETE Trigger
CREATE OR REPLACE FUNCTION log_employee_delete()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO employee_audit_log (
        emp_id, action_type, old_name, old_department, old_salary
    ) VALUES (
        OLD.emp_id,
        'DELETE',
        OLD.name,
        OLD.department,
        OLD.salary
    );
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER after_delete_employee
AFTER DELETE ON employees
FOR EACH ROW
EXECUTE FUNCTION log_employee_delete(); 

-- 5. BEFORE Triggers (Validation Rules)

-- Prevent negative salary (BEFORE INSERT)

CREATE OR REPLACE FUNCTION check_salary_before_insert()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.salary < 0 THEN
        RAISE EXCEPTION 'Salary cannot be negative';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER before_insert_employee
BEFORE INSERT ON employees
FOR EACH ROW
EXECUTE FUNCTION check_salary_before_insert();


-- Prevent salary decrease (BEFORE UPDATE)

CREATE OR REPLACE FUNCTION prevent_salary_decrease()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.salary < OLD.salary THEN
        RAISE EXCEPTION 'Salary cannot be decreased';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER before_update_employee
BEFORE UPDATE ON employees
FOR EACH ROW
EXECUTE FUNCTION prevent_salary_decrease();


-- Prevent deletion of HR employees (BEFORE DELETE)

CREATE OR REPLACE FUNCTION prevent_hr_delete()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.department = 'HR' THEN
        RAISE EXCEPTION 'Cannot delete HR department employees';
    END IF;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER before_delete_employee
BEFORE DELETE ON employees
FOR EACH ROW
EXECUTE FUNCTION prevent_hr_delete();

-- Insert
INSERT INTO employees VALUES (1, 'John Doe', 'IT', 5000);

-- Update
UPDATE employees SET salary = 6000 WHERE emp_id = 1;

-- Delete
DELETE FROM employees WHERE emp_id = 1;

-- View logs
SELECT * FROM employee_audit_log;
SELECT * FROM employees;



