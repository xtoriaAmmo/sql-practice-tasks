-- ============================================
-- ЗАДАНИЕ 11: Self-join — иерархия руководителей
-- ============================================

SELECT e.EmployeeName,
       m.EmployeeName AS ManagerName
FROM Employees e
LEFT JOIN Employees m ON e.ManagerId = m.EmployeeId
ORDER BY e.EmployeeId;

-- ============================================
-- ЗАДАНИЕ 12: Подзапросы в WHERE
-- ============================================

-- Зарплата выше средней
SELECT * FROM Employees
WHERE Salary > (SELECT AVG(Salary) FROM Employees);

-- С максимальной зарплатой
SELECT * FROM Employees
WHERE Salary = (SELECT MAX(Salary) FROM Employees);

-- ============================================
-- ЗАДАНИЕ 13: Скалярный подзапрос в SELECT
-- ============================================

SELECT
    e.EmployeeName,
    e.Salary,
    e.DepartmentId,
    (SELECT ROUND(AVG(e2.Salary), 2)
       FROM Employees e2
      WHERE e2.DepartmentId = e.DepartmentId) AS DeptAvg,
    ROUND(e.Salary - (SELECT AVG(e2.Salary)
                        FROM Employees e2
                       WHERE e2.DepartmentId = e.DepartmentId), 2) AS DiffFromAvg
FROM Employees e
ORDER BY e.DepartmentId, e.EmployeeName;

-- ============================================
-- ЗАДАНИЕ 14: EXISTS / NOT EXISTS
-- ============================================

-- Есть хотя бы один проект
SELECT e.EmployeeId, e.EmployeeName
FROM Employees e
WHERE EXISTS (
    SELECT 1 FROM EmployeeProjects ep WHERE ep.EmployeeId = e.EmployeeId
);

-- Нет проектов
SELECT e.EmployeeId, e.EmployeeName
FROM Employees e
WHERE NOT EXISTS (
    SELECT 1 FROM EmployeeProjects ep WHERE ep.EmployeeId = e.EmployeeId
);

-- ============================================
-- ЗАДАНИЕ 15: UNION / UNION ALL
-- ============================================

-- UNION (уникальные)
SELECT EmployeeId, EmployeeName FROM Employees WHERE Salary > 60000
UNION
SELECT EmployeeId, EmployeeName FROM Employees WHERE HireDate < '2022-01-01';

-- UNION ALL (с дубликатами)
SELECT EmployeeId, EmployeeName FROM Employees WHERE Salary > 60000
UNION ALL
SELECT EmployeeId, EmployeeName FROM Employees WHERE HireDate < '2022-01-01';

-- Сравнение количества строк
SELECT 'UNION' AS variant, COUNT(*) FROM (
    SELECT EmployeeId FROM Employees WHERE Salary > 60000
    UNION
    SELECT EmployeeId FROM Employees WHERE HireDate < '2022-01-01'
) t
UNION ALL
SELECT 'UNION ALL', COUNT(*) FROM (
    SELECT EmployeeId FROM Employees WHERE Salary > 60000
    UNION ALL
    SELECT EmployeeId FROM Employees WHERE HireDate < '2022-01-01'
) t;

-- ============================================
-- ЗАДАНИЕ 16: UPDATE
-- ============================================

-- 1) +10% отделу 1
SELECT EmployeeId, EmployeeName, Salary FROM Employees WHERE DepartmentId = 1;
UPDATE Employees SET Salary = Salary * 1.10 WHERE DepartmentId = 1;
SELECT EmployeeId, EmployeeName, Salary FROM Employees WHERE DepartmentId = 1;

-- 2) +5000 нанятым до 2022
SELECT EmployeeId, HireDate, Salary FROM Employees WHERE HireDate < '2022-01-01';
UPDATE Employees SET Salary = Salary + 5000 WHERE HireDate < '2022-01-01';
SELECT EmployeeId, HireDate, Salary FROM Employees WHERE HireDate < '2022-01-01';

-- 3) Обновить HireDate одного сотрудника
SELECT EmployeeId, EmployeeName, HireDate FROM Employees WHERE EmployeeId = 1;
UPDATE Employees SET HireDate = '2023-02-01' WHERE EmployeeId = 1;
SELECT EmployeeId, EmployeeName, HireDate FROM Employees WHERE EmployeeId = 1;

-- ============================================
-- ЗАДАНИЕ 17: DELETE
-- ============================================

-- Демонстрация: добавляем назначение с Hours = 0
INSERT INTO EmployeeProjects (EmployeeId, ProjectId, Hours) VALUES (10, 5, 0);

SELECT COUNT(*) AS before_hours0 FROM EmployeeProjects WHERE Hours = 0;
DELETE FROM EmployeeProjects WHERE Hours = 0;
SELECT COUNT(*) AS after_hours0 FROM EmployeeProjects WHERE Hours = 0;

-- Удаление сотрудника: сначала его назначения (FK)
DELETE FROM EmployeeProjects WHERE EmployeeId = 10;
DELETE FROM Employees WHERE EmployeeId = 10;
SELECT COUNT(*) FROM Employees;

-- DELETE без WHERE на тестовой копии
CREATE TABLE EmployeeProjects_Copy AS SELECT * FROM EmployeeProjects;
SELECT COUNT(*) AS copy_before FROM EmployeeProjects_Copy;
DELETE FROM EmployeeProjects_Copy;
SELECT COUNT(*) AS copy_after FROM EmployeeProjects_Copy;
DROP TABLE EmployeeProjects_Copy;

-- ============================================
-- ЗАДАНИЕ 18: Транзакции
-- ============================================

-- ROLLBACK
BEGIN;
UPDATE Employees SET Salary = Salary + 1000 WHERE EmployeeId = 1;
SELECT EmployeeId, Salary FROM Employees WHERE EmployeeId = 1;   -- изменено
ROLLBACK;
SELECT EmployeeId, Salary FROM Employees WHERE EmployeeId = 1;   -- исходное

-- COMMIT
BEGIN;
UPDATE Employees SET Salary = Salary + 1000 WHERE EmployeeId = 1;
SELECT EmployeeId, Salary FROM Employees WHERE EmployeeId = 1;   -- изменено
COMMIT;
SELECT EmployeeId, Salary FROM Employees WHERE EmployeeId = 1;   -- сохранилось

-- ============================================
-- ЗАДАНИЕ 19: VIEW
-- ============================================

CREATE OR REPLACE VIEW vw_EmployeeDetails AS
SELECT e.EmployeeName, d.DepartmentName, p.ProjectName, ep.Hours
FROM Employees e
INNER JOIN Departments      d  ON e.DepartmentId = d.DepartmentId
INNER JOIN EmployeeProjects ep ON e.EmployeeId   = ep.EmployeeId
INNER JOIN Projects         p  ON ep.ProjectId   = p.ProjectId;

SELECT * FROM vw_EmployeeDetails;

DROP VIEW vw_EmployeeDetails;

-- ============================================
-- ЗАДАНИЕ 20: Индексы и анализ плана
-- ============================================

-- План до индексов
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM Employees WHERE DepartmentId = 1 AND Salary > 50000;

-- Создаём индексы
CREATE INDEX idx_employees_department ON Employees(DepartmentId);
CREATE INDEX idx_employees_salary     ON Employees(Salary);

-- План после индексов
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM Employees WHERE DepartmentId = 1 AND Salary > 50000;

-- (опционально) составной индекс для полного покрытия предиката
CREATE INDEX idx_employees_dept_salary ON Employees(DepartmentId, Salary);
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM Employees WHERE DepartmentId = 1 AND Salary > 50000;