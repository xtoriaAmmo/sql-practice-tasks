-- ============================================
-- ЗАДАНИЕ 2: INSERT — заполнение данными
-- ============================================

INSERT INTO Departments (DepartmentName) VALUES
('IT'), ('HR'), ('Sales'), ('Finance');

INSERT INTO Employees (EmployeeName, Salary, HireDate, DepartmentId, ManagerId) VALUES
('Алексей Иванов',   55000, '2023-01-15', 1, NULL),
('Анна Петрова',     65000, '2022-06-20', 1, 1),
('Андрей Сидоров',   45000, '2023-03-10', 2, 1),
('Мария Кузнецова',  70000, '2021-05-05', 2, NULL),
('Алексей Смирнов',  48000, '2023-08-12', 1, 1),
('Ольга Волкова',    52000, '2022-11-30', 3, NULL),
('Дмитрий Морозов',  38000, '2024-02-14', 3, 6),
('Елена Новикова',   58000, '2020-09-01', 4, NULL),
('Сергей Козлов',    42000, '2024-04-20', 4, 8),
('Анна Лебедева',    61000, '2021-07-15', 2, 4);

INSERT INTO Projects (ProjectName) VALUES
('Проект Альфа'), ('Проект Бета'), ('Проект Гамма'),
('Проект Дельта'), ('Проект Эпсилон');

INSERT INTO EmployeeProjects (EmployeeId, ProjectId, Hours) VALUES
(1, 1, 100), (1, 2, 50),
(2, 1, 80),  (2, 3, 60),
(3, 2, 40),  (3, 5, 20),
(4, 3, 120), (4, 4, 90),
(5, 1, 70),
(6, 2, 30),
(7, 4, 55),
(8, 5, 100), (8, 3, 45);

-- Проверка
SELECT 'Departments'      AS tbl, COUNT(*) FROM Departments
UNION ALL SELECT 'Employees',        COUNT(*) FROM Employees
UNION ALL SELECT 'Projects',         COUNT(*) FROM Projects
UNION ALL SELECT 'EmployeeProjects', COUNT(*) FROM EmployeeProjects;