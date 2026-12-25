-- ============================================
-- ЗАДАНИЕ 3: SELECT + WHERE
-- ============================================

-- 1. Зарплата > 50000
SELECT * FROM Employees WHERE Salary > 50000;

-- 2. Нанятые в 2023
SELECT * FROM Employees WHERE EXTRACT(YEAR FROM HireDate) = 2023;

-- 3. Имя начинается на «А»
SELECT * FROM Employees WHERE EmployeeName LIKE 'А%';

-- 4. Из отдела 2
SELECT * FROM Employees WHERE DepartmentId = 2;

-- 5. Зарплата 40000–60000
SELECT * FROM Employees WHERE Salary BETWEEN 40000 AND 60000;

-- ============================================
-- ЗАДАНИЕ 4: ORDER BY + LIMIT
-- ============================================

-- Топ-3 по зарплате
SELECT * FROM Employees ORDER BY Salary DESC LIMIT 3;

-- Топ-5 самых давних по HireDate
SELECT * FROM Employees ORDER BY HireDate ASC LIMIT 5;

-- Сортировка: отдел ↑, зарплата ↓
SELECT * FROM Employees ORDER BY DepartmentId ASC, Salary DESC;

-- ============================================
-- ЗАДАНИЕ 5: Агрегация
-- ============================================

SELECT
    COUNT(*)                               AS TotalEmployees,
    SUM(Salary)                            AS TotalSalary,
    ROUND(AVG(Salary), 2)                  AS AvgSalary,
    MIN(Salary)                            AS MinSalary,
    MAX(Salary)                            AS MaxSalary,
    COUNT(*) FILTER (WHERE Salary > 50000) AS Above50k
FROM Employees;

-- ============================================
-- ЗАДАНИЕ 6: GROUP BY по отделам
-- ============================================

SELECT
    DepartmentId,
    COUNT(*)             AS EmpCount,
    ROUND(AVG(Salary),2) AS AvgSalary,
    SUM(Salary)          AS SumSalary
FROM Employees
GROUP BY DepartmentId
ORDER BY AvgSalary DESC;

-- ============================================
-- ЗАДАНИЕ 7: GROUP BY + HAVING
-- ============================================

-- Отделы с >2 сотрудниками
SELECT DepartmentId, COUNT(*) AS cnt
FROM Employees GROUP BY DepartmentId HAVING COUNT(*) > 2;

-- Отделы со средней зарплатой > 55000
SELECT DepartmentId, ROUND(AVG(Salary),2) AS avg
FROM Employees GROUP BY DepartmentId HAVING AVG(Salary) > 55000;

-- Отделы с суммой > 150000
SELECT DepartmentId, SUM(Salary) AS total
FROM Employees GROUP BY DepartmentId HAVING SUM(Salary) > 150000;

-- ============================================
-- ЗАДАНИЕ 8: INNER JOIN
-- ============================================

SELECT e.EmployeeName, d.DepartmentName, e.Salary
FROM Employees e
INNER JOIN Departments d ON e.DepartmentId = d.DepartmentId
ORDER BY d.DepartmentName, e.Salary DESC;

-- ============================================
-- ЗАДАНИЕ 9: LEFT JOIN — сотрудники без проектов
-- ============================================

SELECT e.EmployeeId, e.EmployeeName
FROM Employees e
LEFT JOIN EmployeeProjects ep ON e.EmployeeId = ep.EmployeeId
WHERE ep.EmployeeId IS NULL;

-- ============================================
-- ЗАДАНИЕ 10: Множественный JOIN
-- ============================================

SELECT e.EmployeeName, d.DepartmentName, p.ProjectName, ep.Hours
FROM Employees e
INNER JOIN Departments      d  ON e.DepartmentId = d.DepartmentId
INNER JOIN EmployeeProjects ep ON e.EmployeeId   = ep.EmployeeId
INNER JOIN Projects         p  ON ep.ProjectId   = p.ProjectId
ORDER BY d.DepartmentName, e.EmployeeName, p.ProjectName;