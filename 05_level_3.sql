-- ============================================
-- ЗАДАНИЕ 21: Хранимые процедуры/функции
-- ============================================

-- Аналог процедуры: функция, возвращающая таблицу
CREATE OR REPLACE FUNCTION sp_GetEmployeesByDepartment(p_deptid INT)
RETURNS TABLE (
    EmployeeId INT, EmployeeName VARCHAR, Salary DECIMAL,
    HireDate DATE, DepartmentId INT, ManagerId INT
)
LANGUAGE plpgsql AS $$
BEGIN
    RETURN QUERY
        SELECT e.EmployeeId, e.EmployeeName, e.Salary,
               e.HireDate, e.DepartmentId, e.ManagerId
        FROM Employees e
        WHERE e.DepartmentId = p_deptid;
END $$;

SELECT * FROM sp_GetEmployeesByDepartment(1);

-- Вторая с OUTPUT-параметром (OUT)
CREATE OR REPLACE FUNCTION sp_GetAvgSalaryByDepartment(
    p_deptid INT,
    OUT avg_salary DECIMAL
)
LANGUAGE plpgsql AS $$
BEGIN
    SELECT AVG(Salary) INTO avg_salary
    FROM Employees WHERE DepartmentId = p_deptid;
END $$;

SELECT * FROM sp_GetAvgSalaryByDepartment(1);

-- ============================================
-- ЗАДАНИЕ 22: Скалярная и табличная функции
-- ============================================

CREATE OR REPLACE FUNCTION fn_GetAnnualSalary(p_monthly DECIMAL)
RETURNS DECIMAL LANGUAGE sql AS $$
    SELECT p_monthly * 12;
$$;

CREATE OR REPLACE FUNCTION fn_GetEmployeesBySalaryRange(p_min DECIMAL, p_max DECIMAL)
RETURNS TABLE (EmployeeId INT, EmployeeName VARCHAR, Salary DECIMAL)
LANGUAGE sql AS $$
    SELECT EmployeeId, EmployeeName, Salary
    FROM Employees
    WHERE Salary BETWEEN p_min AND p_max;
$$;

-- Скалярная в SELECT
SELECT EmployeeName, Salary, fn_GetAnnualSalary(Salary) AS AnnualSalary
FROM Employees;

-- Табличная в FROM
SELECT * FROM fn_GetEmployeesBySalaryRange(40000, 60000);

-- ============================================
-- ЗАДАНИЕ 23: Оконные функции ROW_NUMBER, RANK, DENSE_RANK
-- ============================================

SELECT
    EmployeeName,
    DepartmentId,
    Salary,
    ROW_NUMBER() OVER (ORDER BY Salary DESC)                            AS rn,
    RANK()       OVER (PARTITION BY DepartmentId ORDER BY Salary DESC) AS rnk,
    DENSE_RANK() OVER (PARTITION BY DepartmentId ORDER BY Salary DESC) AS drnk
FROM Employees
ORDER BY DepartmentId, Salary DESC;

-- ============================================
-- ЗАДАНИЕ 24: Оконные агрегаты SUM OVER, AVG OVER
-- ============================================

SELECT
    EmployeeName,
    DepartmentId,
    Salary,
    SUM(Salary) OVER (PARTITION BY DepartmentId) AS DeptSum,
    AVG(Salary) OVER (PARTITION BY DepartmentId) AS DeptAvg,
    ROUND(Salary - AVG(Salary) OVER (PARTITION BY DepartmentId), 2) AS DiffFromAvg
FROM Employees
ORDER BY DepartmentId, Salary DESC;

-- ============================================
-- ЗАДАНИЕ 25: CTE
-- ============================================

-- Через CTE (аналог задания 12)
WITH AvgSalary AS (
    SELECT AVG(Salary) AS avgsal FROM Employees
)
SELECT e.*
FROM Employees e, AvgSalary
WHERE e.Salary > AvgSalary.avgsal;

-- Топ-3 отдела по средней зарплате
WITH DeptAvg AS (
    SELECT DepartmentId, AVG(Salary) AS avgsal
    FROM Employees GROUP BY DepartmentId
),
Top3 AS (
    SELECT DepartmentId, avgsal
    FROM DeptAvg ORDER BY avgsal DESC LIMIT 3
)
SELECT d.DepartmentName, ROUND(t.avgsal, 2) AS AvgSalary
FROM Top3 t
JOIN Departments d ON d.DepartmentId = t.DepartmentId;

-- ============================================
-- ЗАДАНИЕ 26: CASE
-- ============================================

SELECT
    EmployeeName,
    Salary,
    CASE
        WHEN Salary > 60000 THEN 'High'
        WHEN Salary >= 40000 THEN 'Medium'
        ELSE 'Low'
    END AS SalaryLevel,
    HireDate,
    CASE
        WHEN HireDate < DATE '2020-01-01' THEN 'Senior'
        WHEN HireDate BETWEEN DATE '2020-01-01' AND DATE '2022-12-31' THEN 'Mid'
        ELSE 'Junior'
    END AS Tenure
FROM Employees
ORDER BY EmployeeId;

-- ============================================
-- ЗАДАНИЕ 27: Работа с датами
-- ============================================

SELECT
    EmployeeName,
    EXTRACT(YEAR  FROM AGE(CURRENT_DATE, HireDate))::INT AS FullYears,
    EXTRACT(MONTH FROM AGE(CURRENT_DATE, HireDate))::INT AS MonthsPart,
    (EXTRACT(YEAR  FROM AGE(CURRENT_DATE, HireDate))::INT * 12 +
     EXTRACT(MONTH FROM AGE(CURRENT_DATE, HireDate))::INT) AS TotalMonths,
    (HireDate + INTERVAL '1 year')::DATE AS HireDatePlus1Y,
    TO_CHAR(HireDate, 'DD.MM.YYYY')      AS FormattedHireDate
FROM Employees
ORDER BY EmployeeId;