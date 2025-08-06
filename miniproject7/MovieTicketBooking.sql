CREATE VIEW view_now_showing AS
SELECT 
    m.movie_id,
    m.title,
    s.show_id,
    s.show_time,
    t.theater_name
FROM 
    movies m
JOIN 
    shows s ON m.movie_id = s.movie_id
JOIN 
    theaters t ON s.theater_id = t.theater_id
WHERE 
    s.show_time >= NOW(); -- only upcoming shows
DELIMITER $$

CREATE PROCEDURE book_ticket(
    IN p_show_id INT,
    IN p_member_id INT,
    IN p_seat_no VARCHAR(10)
)
BEGIN
    DECLARE seat_taken INT;

    START TRANSACTION;

    -- Check if seat already booked
    SELECT COUNT(*) INTO seat_taken 
    FROM bookings 
    WHERE show_id = p_show_id AND seat_no = p_seat_no;

    IF seat_taken = 0 THEN
        -- Insert booking
        INSERT INTO bookings (show_id, member_id, seat_no, booking_time)
        VALUES (p_show_id, p_member_id, p_seat_no, NOW());

        -- Update availability
        UPDATE shows 
        SET available_seats = available_seats - 1 
        WHERE show_id = p_show_id;

        COMMIT;
    ELSE
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Seat already booked!';
    END IF;
END$$

DELIMITER ;
CREATE FUNCTION get_available_seats(p_show_id INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE seats INT;
    SELECT available_seats INTO seats 
    FROM shows 
    WHERE show_id = p_show_id;
    RETURN seats;
END;
DELIMITER $$

CREATE TRIGGER before_booking
BEFORE INSERT ON bookings
FOR EACH ROW
BEGIN
    DECLARE seats_left INT;
    
    SELECT available_seats INTO seats_left
    FROM shows 
    WHERE show_id = NEW.show_id;

    IF seats_left <= 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Show is houseful. Booking denied.';
    END IF;
END$$

DELIMITER ;
-- Restrict SELECT on internal tables
REVOKE SELECT ON bookings FROM 'public_user'@'%';
REVOKE SELECT ON shows FROM 'public_user'@'%';

-- Allow SELECT on abstracted view
GRANT SELECT ON view_now_showing TO 'public_user'@'%';
CREATE TABLE movies (
    movie_id INT PRIMARY KEY,
    title VARCHAR(100)
);

CREATE TABLE theaters (
    theater_id INT PRIMARY KEY,
    theater_name VARCHAR(100)
);

CREATE TABLE shows (
    show_id INT PRIMARY KEY,
    movie_id INT,
    theater_id INT,
    show_time DATETIME,
    available_seats INT,
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id),
    FOREIGN KEY (theater_id) REFERENCES theaters(theater_id)
);

CREATE TABLE bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    show_id INT,
    member_id INT,
    seat_no VARCHAR(10),
    booking_time DATETIME,
    FOREIGN KEY (show_id) REFERENCES shows(show_id)
);
