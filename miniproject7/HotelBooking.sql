-- 1. Room Types Table
CREATE TABLE room_types (
    room_type_id INT PRIMARY KEY AUTO_INCREMENT,
    type_name VARCHAR(50),
    price_per_night DECIMAL(10, 2)
);

-- 2. Rooms Table
CREATE TABLE rooms (
    room_id INT PRIMARY KEY AUTO_INCREMENT,
    room_number VARCHAR(10) UNIQUE,
    room_type_id INT,
    status VARCHAR(20) DEFAULT 'available',
    FOREIGN KEY (room_type_id) REFERENCES room_types(room_type_id)
);

-- 3. Guests Table
CREATE TABLE guests (
    guest_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100),
    email VARCHAR(100),
    phone_number VARCHAR(15)
);

-- 4. Bookings Table
CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    guest_id INT,
    room_id INT,
    check_in DATE,
    check_out DATE,
    total_amount DECIMAL(10, 2),
    status VARCHAR(20),
    FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);

-- 5. Payments Table
CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT,
    payment_date DATE,
    amount DECIMAL(10, 2),
    payment_method VARCHAR(50),
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);
CREATE INDEX idx_room_type_id ON rooms(room_type_id);
CREATE INDEX idx_check_in ON bookings(check_in);
CREATE INDEX idx_guest_id ON bookings(guest_id);
EXPLAIN
SELECT b.booking_id, b.check_in, b.check_out, r.room_number, rt.type_name
FROM bookings b
JOIN rooms r ON b.room_id = r.room_id
JOIN room_types rt ON r.room_type_id = rt.room_type_id
WHERE b.guest_id = 101
ORDER BY b.check_in DESC;
SELECT
    g.full_name,
    r.room_number,
    b.check_in,
    b.check_out,
    p.amount
FROM guests g
JOIN bookings b ON g.guest_id = b.guest_id
JOIN rooms r ON b.room_id = r.room_id
JOIN payments p ON b.booking_id = p.booking_id
WHERE b.status = 'completed'
ORDER BY b.check_in DESC;
CREATE TABLE daily_revenue_report (
    report_date DATE PRIMARY KEY,
    total_bookings INT,
    total_revenue DECIMAL(12, 2)
);
INSERT INTO daily_revenue_report (report_date, total_bookings, total_revenue)
SELECT
    payment_date,
    COUNT(DISTINCT booking_id),
    SUM(amount)
FROM payments
GROUP BY payment_date;
SELECT g.full_name, SUM(p.amount) AS total_paid
FROM guests g
JOIN bookings b ON g.guest_id = b.guest_id
JOIN payments p ON b.booking_id = p.booking_id
GROUP BY g.guest_id
ORDER BY total_paid DESC
LIMIT 10;
INSERT INTO room_types (type_name, price_per_night)
VALUES ('Standard', 1000), ('Deluxe', 1800), ('Suite', 3000);

INSERT INTO rooms (room_number, room_type_id) VALUES
('101', 1), ('102', 2), ('201', 3);

INSERT INTO guests (full_name, email, phone_number)
VALUES ('Anil Kumar', 'anil@example.com', '9876543210');

INSERT INTO bookings (guest_id, room_id, check_in, check_out, total_amount, status)
VALUES (1, 1, '2025-08-10', '2025-08-12', 2000, 'completed');

INSERT INTO payments (booking_id, payment_date, amount, payment_method)
VALUES (1, '2025-08-10', 2000, 'Credit Card');
