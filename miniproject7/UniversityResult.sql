CREATE VIEW view_student_grades AS
SELECT 
    s.student_id,
    s.student_name,
    sub.subject_name,
    m.marks
FROM students s
JOIN marks m ON s.student_id = m.student_id
JOIN subjects sub ON m.subject_id = sub.subject_id;
CREATE TABLE grade_audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT,
    subject_id INT,
    old_marks INT,
    new_marks INT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
DELIMITER $$

CREATE PROCEDURE update_grade(
    IN p_student_id INT,
    IN p_subject_id INT,
    IN p_new_marks INT
)
BEGIN
    DECLARE v_old_marks INT;

    SELECT marks INTO v_old_marks
    FROM marks
    WHERE student_id = p_student_id AND subject_id = p_subject_id;

    UPDATE marks
    SET marks = p_new_marks
    WHERE student_id = p_student_id AND subject_id = p_subject_id;

    INSERT INTO grade_audit(student_id, subject_id, old_marks, new_marks)
    VALUES (p_student_id, p_subject_id, v_old_marks, p_new_marks);
END $$

DELIMITER ;
DELIMITER $$

CREATE FUNCTION calculate_gpa(p_student_id INT)
RETURNS DECIMAL(4,2)
DETERMINISTIC
BEGIN
    DECLARE gpa DECIMAL(4,2);

    SELECT AVG(marks)/10 INTO gpa
    FROM marks
    WHERE student_id = p_student_id;

    RETURN gpa;
END $$

DELIMITER ;
ALTER TABLE marks ADD COLUMN is_locked BOOLEAN DEFAULT FALSE;
DELIMITER $$

CREATE TRIGGER before_update_grades
BEFORE UPDATE ON marks
FOR EACH ROW
BEGIN
    IF OLD.is_locked = TRUE THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Grade is locked and cannot be updated.';
    END IF;
END $$

DELIMITER ;
CREATE VIEW view_final_results AS
SELECT 
    s.student_id,
    s.student_name,
    ROUND(AVG(m.marks), 2) AS final_percentage,
    calculate_gpa(s.student_id) AS gpa
FROM students s
JOIN marks m ON s.student_id = m.student_id
GROUP BY s.student_id, s.student_name;
CREATE TABLE students (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(100)
);

CREATE TABLE subjects (
    subject_id INT PRIMARY KEY,
    subject_name VARCHAR(100)
);

CREATE TABLE marks (
    student_id INT,
    subject_id INT,
    marks INT,
    is_locked BOOLEAN DEFAULT FALSE,
    PRIMARY KEY (student_id, subject_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
);
