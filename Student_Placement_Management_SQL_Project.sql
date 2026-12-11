-- Student Placement Management System
-- Mini SQL project for MySQL 8.0
-- Created as a practice/demo project. Run this script in MySQL Workbench.

CREATE DATABASE IF NOT EXISTS placement_management;
USE placement_management;

DROP TABLE IF EXISTS applications;
DROP TABLE IF EXISTS jobs;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS companies;

CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    department VARCHAR(50) NOT NULL,
    graduation_year INT NOT NULL,
    cgpa DECIMAL(3,2) CHECK (cgpa BETWEEN 0 AND 10),
    email VARCHAR(120) UNIQUE NOT NULL
);

CREATE TABLE companies (
    company_id INT PRIMARY KEY AUTO_INCREMENT,
    company_name VARCHAR(100) NOT NULL UNIQUE,
    industry VARCHAR(60)
);

CREATE TABLE jobs (
    job_id INT PRIMARY KEY AUTO_INCREMENT,
    company_id INT NOT NULL,
    job_title VARCHAR(100) NOT NULL,
    minimum_cgpa DECIMAL(3,2) DEFAULT 0,
    package_lpa DECIMAL(6,2),
    FOREIGN KEY (company_id) REFERENCES companies(company_id)
);

CREATE TABLE applications (
    application_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    job_id INT NOT NULL,
    application_date DATE NOT NULL,
    application_status ENUM('Applied', 'Shortlisted', 'Selected', 'Rejected')
        DEFAULT 'Applied',
    UNIQUE (student_id, job_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (job_id) REFERENCES jobs(job_id)
);

INSERT INTO students (full_name, department, graduation_year, cgpa, email) VALUES
('Aarav Sharma', 'CSE', 2027, 8.40, 'aarav@example.com'),
('Diya Nair', 'CSE', 2027, 9.10, 'diya@example.com'),
('Kabir Mehta', 'IT', 2027, 7.80, 'kabir@example.com'),
('Meera Iyer', 'AIML', 2027, 8.75, 'meera@example.com'),
('Rohan Das', 'ECE', 2027, 7.20, 'rohan@example.com');

INSERT INTO companies (company_name, industry) VALUES
('TechNova', 'Information Technology'),
('DataBridge', 'Analytics'),
('CloudAxis', 'Cloud Services');

INSERT INTO jobs (company_id, job_title, minimum_cgpa, package_lpa) VALUES
(1, 'Graduate Engineer Trainee', 7.50, 5.50),
(2, 'Junior Data Analyst', 8.00, 6.00),
(3, 'Cloud Support Associate', 7.00, 4.80),
(1, 'Software Developer Trainee', 8.50, 7.00);

INSERT INTO applications
(student_id, job_id, application_date, application_status) VALUES
(1, 1, '2026-12-01', 'Shortlisted'),
(1, 2, '2026-12-02', 'Applied'),
(2, 2, '2026-12-01', 'Selected'),
(2, 4, '2026-12-03', 'Shortlisted'),
(3, 1, '2026-12-04', 'Rejected'),
(4, 2, '2026-12-05', 'Applied'),
(5, 3, '2026-12-05', 'Applied');

-- 1. Display all students.
SELECT * FROM students;

-- 2. Find students with CGPA of at least 8.00.
SELECT full_name, department, cgpa
FROM students
WHERE cgpa >= 8.00
ORDER BY cgpa DESC;

-- 3. Join applications with student, job and company details.
SELECT s.full_name, c.company_name, j.job_title, a.application_status
FROM applications AS a
JOIN students AS s ON a.student_id = s.student_id
JOIN jobs AS j ON a.job_id = j.job_id
JOIN companies AS c ON j.company_id = c.company_id;

-- 4. Count applications for each job (LEFT JOIN includes jobs with zero applications).
SELECT j.job_title, COUNT(a.application_id) AS total_applications
FROM jobs AS j
LEFT JOIN applications AS a ON j.job_id = a.job_id
GROUP BY j.job_id, j.job_title
ORDER BY total_applications DESC;

-- 5. Find the average CGPA in each department.
SELECT department, ROUND(AVG(cgpa), 2) AS average_cgpa
FROM students
GROUP BY department;

-- 6. Find students who have at least one selected application.
SELECT DISTINCT s.student_id, s.full_name
FROM students AS s
JOIN applications AS a ON s.student_id = a.student_id
WHERE a.application_status = 'Selected';

-- 7. Find jobs whose package is above the overall average package.
SELECT job_title, package_lpa
FROM jobs
WHERE package_lpa > (SELECT AVG(package_lpa) FROM jobs);

-- 8. Count applications by status.
SELECT application_status, COUNT(*) AS application_count
FROM applications
GROUP BY application_status;

-- 9. Update an application status (example transaction).
START TRANSACTION;
UPDATE applications
SET application_status = 'Shortlisted'
WHERE application_id = 2;
COMMIT;

-- 10. View: student application summary.
CREATE OR REPLACE VIEW student_application_summary AS
SELECT s.student_id, s.full_name,
       COUNT(a.application_id) AS total_applications,
       SUM(CASE WHEN a.application_status = 'Selected' THEN 1 ELSE 0 END)
           AS selected_applications
FROM students AS s
LEFT JOIN applications AS a ON s.student_id = a.student_id
GROUP BY s.student_id, s.full_name;

SELECT * FROM student_application_summary;
