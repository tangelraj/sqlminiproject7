CREATE TABLE flights (
    flight_id INT PRIMARY KEY,
    flight_number VARCHAR(20),
    origin VARCHAR(50),
    destination VARCHAR(50),
    departure_time DATETIME,
    arrival_time DATETIME,
    capacity INT,
    internal_notes TEXT,
    employee_info TEXT
);

CREATE TABLE passengers (
    passenger_id INT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(15)
);

CREATE TABLE reservations (
    reservation_id INT PRIMARY KEY AUTO_INCREMENT,
    flight_id INT,
    passenger_id INT,
    booking_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    pnr VARCHAR(20) UNIQUE,
    checked_in BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id),
    FOREIGN KEY (passenger_id) REFERENCES passengers(passenger_id)
);
CREATE VIEW view_flight_schedule AS
SELECT
    flight_id, flight_number, origin, destination,
    departure_time, arrival_time, capacity
FROM flights;
DELIMITER //
CREATE PROCEDURE book_flight (
    IN in_passenger_id INT,
    IN in_flight_id INT,
    OUT out_pnr VARCHAR(20)
)
BEGIN
    DECLARE temp_pnr VARCHAR(20);

    -- Generate unique PNR
    SET temp_pnr = CONCAT('PNR', in_passenger_id, in_flight_id, UNIX_TIMESTAMP());

    -- Insert into reservations
    INSERT INTO reservations (flight_id, passenger_id, pnr)
    VALUES (in_flight_id, in_passenger_id, temp_pnr);

    SET out_pnr = temp_pnr;
END;
//
DELIMITER ;
DELIMITER //
CREATE FUNCTION get_passenger_count(f_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE count_passengers INT;
    SELECT COUNT(*) INTO count_passengers
    FROM reservations
    WHERE flight_id = f_id;
    RETURN count_passengers;
END;
//
DELIMITER ;
DELIMITER //
CREATE TRIGGER after_checkin
AFTER UPDATE ON reservations
FOR EACH ROW
BEGIN
    IF NEW.checked_in = TRUE THEN
        -- Can add logging or other actions here
        -- For simplicity, just confirmation logic
        SIGNAL SQLSTATE '02000' SET MESSAGE_TEXT = 'Passenger checked in and marked as boarded';
    END IF;
END;
//
DELIMITER ;
CREATE VIEW view_reservation_summary AS
SELECT 
    r.reservation_id, r.pnr, f.flight_number, f.origin, f.destination,
    f.departure_time, f.arrival_time, p.name AS passenger_name
FROM reservations r
JOIN flights f ON r.flight_id = f.flight_id
JOIN passengers p ON r.passenger_id = p.passenger_id;
