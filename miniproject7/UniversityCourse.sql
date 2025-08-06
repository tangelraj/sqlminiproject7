-- 1. Departments Table
CREATE TABLE departments (
    department_id INT PRIMARY KEY AUTO_INCREMENT,
    department_name VARCHAR(100) NOT NULL
);

-- 2. Faculty Table
CREATE TABLE faculty (
    faculty_id INT PRIMARY KEY AUTO_INCREMENT,
    faculty_name VARCHAR(100) NOT NULL,
    department_id INT,
    email VARCHAR(100),
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

-- 3. Courses Table
CREATE TABLE courses (
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(100) NOT NULL,
    department_id INT,
    faculty_id INT,
    credits INT,
    FOREIGN KEY (department_id) REFERENCES departments(department_id),
    FOREIGN KEY (faculty_id) REFERENCES faculty(faculty_id)
);

-- 4. Students Table
CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    enrollment_year INT,
    major_department_id INT,
    email VARCHAR(100),
    FOREIGN KEY (major_department_id) REFERENCES departments(department_id)
);

-- 5. Enrollments Table (Many-to-Many: Students <-> Courses)
CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT,
    course_id INT,
    enrollment_date DATE,
    grade VARCHAR(2),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);
CREATE INDEX idx_student_id ON enrollments(student_id);
CREATE INDEX idx_course_id ON enrollments(course_id);
CREATE INDEX idx_faculty_id ON courses(faculty_id);
EXPLAIN
SELECT s.full_name, c.course_name, e.grade
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN courses c ON e.course_id = c.course_id
WHERE s.student_id = 101;
SELECT student_id, full_name
FROM students
WHERE student_id IN (
    SELECT student_id
    FROM enrollments
    GROUP BY student_id
    HAVING COUNT(course_id) > 3
);
CREATE TABLE student_performance_summary (
    student_id INT,
    full_name VARCHAR(100),
    total_courses INT,
    avg_grade VARCHAR(2),
    department_name VARCHAR(100)
);
INSERT INTO student_performance_summary (student_id, full_name, total_courses, avg_grade, department_name)
SELECT 
    s.student_id,
    s.full_name,
    COUNT(e.course_id) AS total_courses,
    ROUND(AVG(CASE
        WHEN e.grade = 'A' THEN 4
        WHEN e.grade = 'B' THEN 3
        WHEN e.grade = 'C' THEN 2
        WHEN e.grade = 'D' THEN 1
        ELSE 0 END), 2) AS avg_grade_numeric,
    d.department_name
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN departments d ON s.major_department_id = d.department_id
GROUP BY s.student_id;
-- Page 1, 10 courses per page
SELECT course_id, course_name, credits
FROM courses
ORDER BY course_name ASC
LIMIT 10 OFFSET 0;

-- Page 2
LIMIT 10 OFFSET 10;
INSERT INTO departments (department_name) VALUES ('Computer Science'), ('Mathematics');

INSERT INTO faculty (faculty_name, department_id, email) VALUES
('Dr. Meera Rao', 1, 'meera@university.edu');

INSERT INTO courses (course_name, department_id, faculty_id, credits) VALUES
('Data Structures', 1, 1, 4),
('Algorithms', 1, 1, 3);

INSERT INTO students (full_name, enrollment_year, major_department_id, email) VALUES
('Arun Sharma', 2022, 1, 'arun@univ.edu');

INSERT INTO enrollments (student_id, course_id, enrollment_date, grade) VALUES
(1, 1, '2025-07-01', 'A'),
(1, 2, '2025-07-01', 'B');
