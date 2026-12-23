
CREATE DATABASE IF NOT EXISTS AirlineBookingDay8_Set2_J8;
USE AirlineBookingDay8_Set2_J8;

DROP PROCEDURE IF EXISTS book_airline_seat;

DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS flight_seats;
DROP TABLE IF EXISTS passengers;

CREATE TABLE passengers (
    passenger_id INT PRIMARY KEY,
    passenger_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE flight_seats (
    flight_id INT NOT NULL,
    seat_no VARCHAR(10) NOT NULL,
    seat_status VARCHAR(20) NOT NULL DEFAULT 'AVAILABLE',
    PRIMARY KEY (flight_id, seat_no)
) ENGINE=InnoDB;

CREATE TABLE bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    flight_id INT NOT NULL,
    seat_no VARCHAR(10) NOT NULL,
    passenger_id INT NOT NULL,
    fare DECIMAL(10,2) NOT NULL,
    booking_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_airline_passenger
        FOREIGN KEY (passenger_id) REFERENCES passengers(passenger_id),
    CONSTRAINT fk_airline_seat
        FOREIGN KEY (flight_id, seat_no)
        REFERENCES flight_seats(flight_id, seat_no),
    CONSTRAINT uq_flight_seat UNIQUE (flight_id, seat_no)
) ENGINE=InnoDB;

INSERT INTO passengers VALUES
(1, 'Arun'),
(2, 'Bala'),
(3, 'Charan'),
(4, 'Divya'),
(5, 'Esha'),
(6, 'Farhan');

INSERT INTO flight_seats VALUES
(101, '1A', 'AVAILABLE'),
(101, '1B', 'AVAILABLE'),
(101, '1C', 'BOOKED'),
(101, '1D', 'BOOKED'),
(101, '1E', 'BOOKED'),
(101, '1F', 'AVAILABLE');

INSERT INTO bookings
(flight_id, seat_no, passenger_id, fare, booking_time)
VALUES
(101, '1C', 2, 500.00, '2026-12-01 09:00:00'),
(101, '1D', 3, 500.00, '2026-12-01 09:15:00'),
(101, '1E', 4, 400.00, '2026-12-01 09:30:00');

DELIMITER $$

CREATE PROCEDURE book_airline_seat(
    IN p_flight_id INT,
    IN p_seat_no VARCHAR(10),
    IN p_passenger_id INT,
    IN p_fare DECIMAL(10,2)
)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_passenger INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT seat_status
    INTO v_status
    FROM flight_seats
    WHERE flight_id = p_flight_id
      AND seat_no = p_seat_no
    FOR UPDATE;

    IF v_status IS NULL OR v_status <> 'AVAILABLE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Seat is not available';
    END IF;

    SELECT COUNT(*)
    INTO v_passenger
    FROM passengers
    WHERE passenger_id = p_passenger_id;

    IF v_passenger = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Passenger does not exist';
    END IF;

    INSERT INTO bookings
    (flight_id, seat_no, passenger_id, fare)
    VALUES
    (p_flight_id, p_seat_no, p_passenger_id, p_fare);

    UPDATE flight_seats
    SET seat_status = 'BOOKED'
    WHERE flight_id = p_flight_id
      AND seat_no = p_seat_no;

    COMMIT;
END$$

DELIMITER ;

CALL book_airline_seat(101, '1A', 1, 700.00);

SELECT * FROM flight_seats
WHERE flight_id = 101
ORDER BY seat_no;

SELECT * FROM bookings
ORDER BY booking_id;

SELECT
    p.passenger_name,
    b.flight_id,
    b.seat_no,
    b.fare
FROM bookings b
JOIN passengers p
    ON b.passenger_id = p.passenger_id
ORDER BY b.flight_id, b.fare DESC;

SELECT
    p.passenger_name,
    b.flight_id,
    b.fare,
    RANK() OVER (
        PARTITION BY b.flight_id
        ORDER BY b.fare DESC
    ) AS fare_rank,
    DENSE_RANK() OVER (
        PARTITION BY b.flight_id
        ORDER BY b.fare DESC
    ) AS dense_fare_rank
FROM bookings b
JOIN passengers p
    ON b.passenger_id = p.passenger_id
ORDER BY b.flight_id, b.fare DESC;

WITH FlightRevenue AS (
    SELECT
        b.booking_id,
        b.flight_id,
        b.seat_no,
        p.passenger_name,
        b.fare,
        b.booking_time
    FROM bookings b
    JOIN passengers p
        ON b.passenger_id = p.passenger_id
)
SELECT
    booking_id,
    flight_id,
    seat_no,
    passenger_name,
    fare,
    booking_time,
    SUM(fare) OVER (
        PARTITION BY flight_id
        ORDER BY booking_time, booking_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_revenue
FROM FlightRevenue
ORDER BY flight_id, booking_time, booking_id;
