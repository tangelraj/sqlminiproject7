-- 1. Airlines Table
CREATE TABLE airlines (
    airline_id INT PRIMARY KEY AUTO_INCREMENT,
    airline_name VARCHAR(100) NOT NULL
);

-- 2. Airports Table
CREATE TABLE airports (
    airport_id INT PRIMARY KEY AUTO_INCREMENT,
    airport_name VARCHAR(100) NOT NULL,
    city VARCHAR(100),
    country VARCHAR(100),
    airport_code VARCHAR(10) UNIQUE
);

-- 3. Flights Table
CREATE TABLE flights (
    flight_id INT PRIMARY KEY AUTO_INCREMENT,
    airline_id INT,
    flight_number VARCHAR(20),
    departure_airport INT,
    arrival_airport INT,
    flight_date DATE,
    departure_time TIME,
    arrival_time TIME,
    FOREIGN KEY (airline_id) REFERENCES airlines(airline_id),
    FOREIGN KEY (departure_airport) REFERENCES airports(airport_id),
    FOREIGN KEY (arrival_airport) REFERENCES airports(airport_id)
);

-- 4. Passengers Table
CREATE TABLE passengers (
    passenger_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100),
    email VARCHAR(100),
    phone_number VARCHAR(15)
);

-- 5. Bookings Table
CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    passenger_id INT,
    flight_id INT,
    booking_date DATE,
    seat_number VARCHAR(10),
    ticket_price DECIMAL(10, 2),
    FOREIGN KEY (passenger_id) REFERENCES passengers(passenger_id),
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id)
);
CREATE INDEX idx_flight_date ON flights(flight_date);
CREATE INDEX idx_departure_airport ON flights(departure_airport);
CREATE INDEX idx_passenger_id ON bookings(passenger_id);
EXPLAIN
SELECT f.flight_number, a1.airport_name AS from_airport, a2.airport_name AS to_airport, f.flight_date
FROM flights f
JOIN airports a1 ON f.departure_airport = a1.airport_id
JOIN airports a2 ON f.arrival_airport = a2.airport_id
WHERE f.departure_airport = 1 AND f.flight_date = '2025-08-10';
SELECT p.passenger_id, p.full_name, total_flights
FROM (
    SELECT passenger_id, COUNT(*) AS total_flights
    FROM bookings
    GROUP BY passenger_id
) AS flight_counts
JOIN passengers p ON p.passenger_id = flight_counts.passenger_id
WHERE total_flights = (
    SELECT MAX(flight_total)
    FROM (
        SELECT COUNT(*) AS flight_total
        FROM bookings
        GROUP BY passenger_id
    ) AS totals
);
CREATE TABLE frequent_flyer_report (
    passenger_id INT,
    full_name VARCHAR(100),
    total_flights INT,
    total_spent DECIMAL(12, 2),
    last_flight_date DATE
);
INSERT INTO frequent_flyer_report (passenger_id, full_name, total_flights, total_spent, last_flight_date)
SELECT 
    p.passenger_id,
    p.full_name,
    COUNT(b.booking_id),
    SUM(b.ticket_price),
    MAX(f.flight_date)
FROM passengers p
JOIN bookings b ON p.passenger_id = b.passenger_id
JOIN flights f ON b.flight_id = f.flight_id
GROUP BY p.passenger_id;
SELECT flight_number, flight_date, departure_time
FROM flights
WHERE flight_date >= CURDATE()
ORDER BY flight_date, departure_time
LIMIT 5;
INSERT INTO airlines (airline_name) VALUES ('SkyAir'), ('JetFly');

INSERT INTO airports (airport_name, city, country, airport_code)
VALUES ('Chennai International', 'Chennai', 'India', 'MAA'),
       ('Indira Gandhi Intl', 'Delhi', 'India', 'DEL');

INSERT INTO flights (airline_id, flight_number, departure_airport, arrival_airport, flight_date, departure_time, arrival_time)
VALUES (1, 'SK123', 1, 2, '2025-08-07', '10:00:00', '12:30:00');

INSERT INTO passengers (full_name, email, phone_number)
VALUES ('Ravi Verma', 'ravi@example.com', '9876543210');

INSERT INTO bookings (passenger_id, flight_id, booking_date, seat_number, ticket_price)
VALUES (1, 1, '2025-08-01', '12A', 4500);
