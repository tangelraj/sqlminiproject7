CREATE OR REPLACE VIEW view_patient_summary AS
SELECT 
    p.patient_id,
    p.name,
    p.age,
    a.appointment_date AS latest_appointment
FROM 
    patients p
LEFT JOIN 
    appointments a ON p.patient_id = a.patient_id
WHERE 
    a.appointment_date = (
        SELECT MAX(a2.appointment_date)
        FROM appointments a2
        WHERE a2.patient_id = p.patient_id
    );
DELIMITER $$

CREATE PROCEDURE add_patient_visit(
    IN p_patient_id INT,
    IN p_doctor_id INT,
    IN p_reason VARCHAR(255),
    IN p_visit_date DATE
)
BEGIN
    -- Insert visit
    INSERT INTO visits (patient_id, doctor_id, reason, visit_date)
    VALUES (p_patient_id, p_doctor_id, p_reason, p_visit_date);

    -- Auto-log (in visit_logs table)
    INSERT INTO visit_logs (patient_id, log_message, log_date)
    VALUES (p_patient_id, CONCAT('Visit on ', p_visit_date, ' for ', p_reason), NOW());
END$$

DELIMITER ;
DELIMITER $$

CREATE FUNCTION get_doctor_schedule(p_doctor_id INT)
RETURNS TEXT
DETERMINISTIC
BEGIN
    DECLARE schedule TEXT DEFAULT '';
    DECLARE appt_date DATE;

    DECLARE cur CURSOR FOR
        SELECT appointment_date FROM appointments 
        WHERE doctor_id = p_doctor_id 
        ORDER BY appointment_date;

    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO appt_date;
        IF done THEN 
            LEAVE read_loop;
        END IF;
        SET schedule = CONCAT(schedule, DATE_FORMAT(appt_date, '%Y-%m-%d'), ', ');
    END LOOP;
    CLOSE cur;

    RETURN TRIM(TRAILING ', ' FROM schedule);
END$$

DELIMITER ;
SELECT JSON_ARRAYAGG(appointment_date)
FROM appointments
WHERE doctor_id = 3;
DELIMITER $$

CREATE TRIGGER after_insert_appointment
AFTER INSERT ON appointments
FOR EACH ROW
BEGIN
    UPDATE doctors
    SET availability = 'No'
    WHERE doctor_id = NEW.doctor_id
    AND availability = 'Yes';
END$$

DELIMITER ;
-- Create a new DB user
CREATE USER 'readonly_user'@'%' IDENTIFIED BY 'password';

-- Grant only view access
GRANT SELECT ON view_patient_summary TO 'readonly_user'@'%';

-- Prevent direct access to base tables
REVOKE ALL PRIVILEGES ON patients FROM 'readonly_user'@'%';
REVOKE ALL PRIVILEGES ON appointments FROM 'readonly_user'@'%';
