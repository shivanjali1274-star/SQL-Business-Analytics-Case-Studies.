-- ============================================================================
-- CASE STUDY 1: AIRLINE OPERATIONS & PASSENGER JOURNEY ANALYSIS (PostgreSQL)
-- Schema: bookings, tickets, ticket_flights, flights, airports_data,
--         aircrafts_data, seats, boarding_passes
-- ============================================================================

-- 1. Unboarded Ticket Audit: Identify issued tickets without boarding passes
-- Business Goal: Flag potential passenger no-shows or check-in system discrepancies
SELECT COUNT(DISTINCT t.ticket_no) AS unboarded_tickets
FROM tickets t
WHERE t.ticket_no NOT IN (
    SELECT DISTINCT bp.ticket_no
    FROM boarding_passes bp
    WHERE bp.ticket_no IS NOT NULL
);


-- 2. Booking Financial Summary & Date Standardization
-- Business Goal: Standardize booking timestamps to YYYY-MM-DD for daily revenue reporting
SELECT 
    book_ref,
    TO_CHAR(book_date, 'YYYY-MM-DD') AS formatted_book_date,
    total_amount
FROM bookings
ORDER BY formatted_book_date, book_ref;


-- 3. Airport Departure Traffic Ranking
-- Business Goal: Rank departure airports by total flight volume to evaluate hub utilization
SELECT 
    departure_airport,
    COUNT(flight_id) AS total_flights,
    RANK() OVER (ORDER BY COUNT(flight_id) DESC) AS airport_rank
FROM flights
GROUP BY departure_airport
ORDER BY airport_rank, departure_airport;


-- 4. End-to-End Passenger Journey & Seat Utilization Trace
-- Business Goal: Trace bookings through tickets, flight segments, aircraft, and boarding passes
SELECT 
    b.book_ref,
    TO_CHAR(b.book_date, 'YYYY-MM-DD') AS book_date,
    t.ticket_no,
    f.flight_no,
    f.departure_airport,
    f.arrival_airport,
    tf.fare_conditions,
    tf.amount AS segment_amount,
    bp.boarding_no,
    bp.seat_no
FROM bookings b
INNER JOIN tickets t ON b.book_ref = t.book_ref
INNER JOIN ticket_flights tf ON t.ticket_no = tf.ticket_no
INNER JOIN flights f ON tf.flight_id = f.flight_id
LEFT JOIN boarding_passes bp 
    ON tf.ticket_no = bp.ticket_no 
    AND tf.flight_id = bp.flight_id
ORDER BY b.book_date DESC, b.book_ref;
