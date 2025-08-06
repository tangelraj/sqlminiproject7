CREATE TABLE members (
    member_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    phone VARCHAR(15) UNIQUE,
    email VARCHAR(100) UNIQUE,
    join_date DATE
);
CREATE TABLE trainers (
    trainer_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    specialty VARCHAR(100)
);
CREATE TABLE plans (
    plan_id INT PRIMARY KEY AUTO_INCREMENT,
    plan_name VARCHAR(100),
    duration_months INT,
    price DECIMAL(10,2)
);
CREATE TABLE sessions (
    session_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT,
    trainer_id INT,
    session_date DATE,
    duration_minutes INT,
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (trainer_id) REFERENCES trainers(trainer_id)
);
CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT,
    plan_id INT,
    payment_date DATE,
    amount DECIMAL(10,2),
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (plan_id) REFERENCES plans(plan_id)
);
CREATE TABLE plan_trainers (
    plan_id INT,
    trainer_id INT,
    PRIMARY KEY (plan_id, trainer_id),
    FOREIGN KEY (plan_id) REFERENCES plans(plan_id),
    FOREIGN KEY (trainer_id) REFERENCES trainers(trainer_id)
);
CREATE INDEX idx_session_date ON sessions(session_date);
CREATE INDEX idx_member_id ON sessions(member_id);
CREATE INDEX idx_trainer_id ON sessions(trainer_id);
EXPLAIN
SELECT trainer_id, COUNT(*) AS total_sessions, SUM(duration_minutes) AS total_minutes
FROM sessions
GROUP BY trainer_id;
SELECT member_id, COUNT(*) AS attendance_count
FROM sessions
GROUP BY member_id
HAVING attendance_count = (
    SELECT MAX(session_count) FROM (
        SELECT COUNT(*) AS session_count
        FROM sessions
        GROUP BY member_id
    ) AS counts
);
CREATE VIEW trainer_session_summary AS
SELECT 
    t.trainer_id,
    t.name AS trainer_name,
    COUNT(s.session_id) AS total_sessions,
    SUM(s.duration_minutes) AS total_minutes,
    COUNT(DISTINCT s.member_id) AS unique_members
FROM trainers t
LEFT JOIN sessions s ON t.trainer_id = s.trainer_id
GROUP BY t.trainer_id, t.name;
SELECT m.member_id, m.name, COUNT(*) AS attendance_count
FROM sessions s
JOIN members m ON s.member_id = m.member_id
GROUP BY m.member_id, m.name
ORDER BY attendance_count DESC
LIMIT 5;
