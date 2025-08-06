CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    email VARCHAR(100) UNIQUE,
    join_date DATE
);
CREATE TABLE instructors (
    instructor_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    email VARCHAR(100) UNIQUE
);
CREATE TABLE courses (
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255),
    description TEXT,
    instructor_id INT,
    created_date DATE,
    FOREIGN KEY (instructor_id) REFERENCES instructors(instructor_id)
);
CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    course_id INT,
    enroll_date DATE,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);
CREATE TABLE completions (
    completion_id INT PRIMARY KEY AUTO_INCREMENT,
    enrollment_id INT,
    completion_date DATE,
    FOREIGN KEY (enrollment_id) REFERENCES enrollments(enrollment_id)
);
CREATE INDEX idx_course_id ON courses(course_id);
CREATE INDEX idx_user_id ON users(user_id);
CREATE INDEX idx_completion_date ON completions(completion_date);
EXPLAIN
SELECT u.name, c.title, cp.completion_date
FROM users u
JOIN enrollments e ON u.user_id = e.user_id
JOIN completions cp ON e.enrollment_id = cp.enrollment_id
JOIN courses c ON e.course_id = c.course_id
WHERE cp.completion_date >= '2025-01-01';
SELECT u.user_id, u.name
FROM users u
WHERE (
    SELECT COUNT(*)
    FROM enrollments e
    JOIN completions c ON e.enrollment_id = c.enrollment_id
    WHERE e.user_id = u.user_id
) > 3;
CREATE TABLE leaderboard (
    user_id INT,
    user_name VARCHAR(100),
    total_completed INT
);
INSERT INTO leaderboard (user_id, user_name, total_completed)
SELECT u.user_id, u.name, COUNT(c.completion_id) AS total_completed
FROM users u
JOIN enrollments e ON u.user_id = e.user_id
JOIN completions c ON e.enrollment_id = c.enrollment_id
GROUP BY u.user_id, u.name;
SELECT co.course_id, co.title, COUNT(c.completion_id) AS completed_count
FROM courses co
JOIN enrollments e ON co.course_id = e.course_id
JOIN completions c ON e.enrollment_id = c.enrollment_id
GROUP BY co.course_id, co.title
ORDER BY completed_count DESC
LIMIT 5;
