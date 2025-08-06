CREATE VIEW view_attendance_summary AS
SELECT 
    m.member_id,
    m.name AS member_name,
    s.session_id,
    s.session_date,
    s.session_type,
    a.attendance_time
FROM 
    members m
JOIN 
    attendance a ON m.member_id = a.member_id
JOIN 
    sessions s ON a.session_id = s.session_id;
DELIMITER $$

CREATE PROCEDURE log_attendance(IN p_member_id INT, IN p_session_id INT)
BEGIN
    INSERT INTO attendance (member_id, session_id, attendance_time)
    VALUES (p_member_id, p_session_id, NOW());
END$$

DELIMITER ;
DELIMITER $$

CREATE FUNCTION get_monthly_visits(p_member_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE visit_count INT;
    SELECT COUNT(*) INTO visit_count
    FROM attendance
    WHERE member_id = p_member_id
      AND MONTH(attendance_time) = MONTH(CURDATE())
      AND YEAR(attendance_time) = YEAR(CURDATE());
    RETURN visit_count;
END$$

DELIMITER ;
DELIMITER $$

CREATE TRIGGER after_attendance
AFTER INSERT ON attendance
FOR EACH ROW
BEGIN
    UPDATE members
    SET points = points + 10
    WHERE member_id = NEW.member_id;
END$$

DELIMITER ;
CREATE VIEW view_active_members AS
SELECT 
    member_id,
    name,
    membership_status,
    points
FROM 
    members
WHERE 
    membership_status = 'active';
