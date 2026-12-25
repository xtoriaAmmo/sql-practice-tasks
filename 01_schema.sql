-- ============================================
-- ЗАДАНИЕ 1: Создание базы и таблиц
-- ============================================

-- ВАЖНО: CREATE DATABASE выполнять, подключившись к базе postgres,
-- и ВНЕ транзакции (autocommit ON).
CREATE DATABASE "PracticeDB";

-- Далее подключиться к PracticeDB и выполнить:

CREATE TABLE Departments (
    DepartmentId   SERIAL PRIMARY KEY,
    DepartmentName VARCHAR(100) NOT NULL
);

CREATE TABLE Employees (
    EmployeeId   SERIAL PRIMARY KEY,
    EmployeeName VARCHAR(100) NOT NULL,
    Salary       DECIMAL(10,2),
    HireDate     DATE,
    DepartmentId INT REFERENCES Departments(DepartmentId),
    ManagerId    INT REFERENCES Employees(EmployeeId)
);

CREATE TABLE Projects (
    ProjectId   SERIAL PRIMARY KEY,
    ProjectName VARCHAR(100) NOT NULL
);

CREATE TABLE EmployeeProjects (
    EmployeeProjectId SERIAL PRIMARY KEY,
    EmployeeId        INT NOT NULL REFERENCES Employees(EmployeeId),
    ProjectId         INT NOT NULL REFERENCES Projects(ProjectId),
    Hours             INT NOT NULL
);

-- Проверка: список созданных таблиц
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;