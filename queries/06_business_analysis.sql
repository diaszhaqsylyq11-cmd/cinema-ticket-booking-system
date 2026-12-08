-- =====================================================
-- PostgreSQL / pgAdmin: бір сұранысты белгілеп, F5 басыңыз
-- 06_business_analysis.sql : кинотеатрдың бизнес-талдауы
-- =====================================================

-- 1. Фильмдер бойынша түсім (сәтті төлемдер)
SELECT m.title, SUM(p.amount) AS revenue
FROM Payments p
JOIN Bookings  b ON b.booking_id  = p.booking_id
JOIN Showtimes s ON s.showtime_id = b.showtime_id
JOIN Movies    m ON m.movie_id    = s.movie_id
WHERE p.status = 'Success'
GROUP BY m.title
ORDER BY revenue DESC;

-- 2. Күндер бойынша түсім
SELECT p.payment_date::date AS day, SUM(p.amount) AS revenue
FROM Payments p
WHERE p.status = 'Success'
GROUP BY p.payment_date::date
ORDER BY day;

-- 3. Әр сеанстың толуы (%)
SELECT s.showtime_id, m.title, s.start_time,
       COUNT(t.ticket_id) AS sold,
       h.total_rows * h.seats_per_row AS capacity,
       CAST(100.0 * COUNT(t.ticket_id) / (h.total_rows * h.seats_per_row) AS NUMERIC(5,2)) AS occupancy_pct
FROM Showtimes s
JOIN Movies m ON m.movie_id = s.movie_id
JOIN Halls  h ON h.hall_id  = s.hall_id
LEFT JOIN Bookings b ON b.showtime_id = s.showtime_id AND b.status <> 'Cancelled'
LEFT JOIN Tickets  t ON t.booking_id  = b.booking_id
GROUP BY s.showtime_id, m.title, s.start_time, h.total_rows, h.seats_per_row
ORDER BY occupancy_pct DESC;

-- 4. Ең көп ақша жұмсаған клиенттер
SELECT c.full_name, SUM(p.amount) AS total_spent
FROM Customers c
JOIN Bookings b ON b.customer_id = c.customer_id
JOIN Payments p ON p.booking_id  = b.booking_id
WHERE p.status = 'Success'
GROUP BY c.customer_id, c.full_name
ORDER BY total_spent DESC, c.full_name
LIMIT 10;

-- 5. Сатылған билет саны бойынша танымал фильмдер
SELECT m.title, COUNT(t.ticket_id) AS tickets_sold
FROM Movies m
JOIN Showtimes s ON s.movie_id    = m.movie_id
JOIN Bookings  b ON b.showtime_id = s.showtime_id AND b.status <> 'Cancelled'
JOIN Tickets   t ON t.booking_id  = b.booking_id
GROUP BY m.title
ORDER BY tickets_sold DESC;

-- 6. Бас тартылған броньдардың үлесі (%)
SELECT CAST(100.0 * SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*) AS NUMERIC(5,2)) AS cancel_rate_pct
FROM Bookings;

-- 7. Жанрлар бойынша түсім
SELECT g.name AS genre, SUM(p.amount) AS revenue
FROM Payments p
JOIN Bookings  b ON b.booking_id  = p.booking_id
JOIN Showtimes s ON s.showtime_id = b.showtime_id
JOIN Movies    m ON m.movie_id    = s.movie_id
JOIN Genres    g ON g.genre_id    = m.genre_id
WHERE p.status = 'Success'
GROUP BY g.name
ORDER BY revenue DESC;

-- 8. Төлем тәсілдерін салыстыру (жалпы сомадағы үлес)
SELECT method, SUM(amount) AS total,
       CAST(100.0 * SUM(amount) / SUM(SUM(amount)) OVER () AS NUMERIC(5,2)) AS share_pct
FROM Payments
WHERE status = 'Success'
GROUP BY method;

-- 9. Әр залдағы сеанстардың баға рейтингі (терезелік функция)
SELECT h.name AS hall, m.title, s.price,
       RANK() OVER (PARTITION BY s.hall_id ORDER BY s.price DESC) AS price_rank
FROM Showtimes s
JOIN Halls  h ON h.hall_id  = s.hall_id
JOIN Movies m ON m.movie_id = s.movie_id;

-- 10. Түсімнің күндер бойынша өсу қорытындысы
WITH daily AS (
    SELECT payment_date::date AS day, SUM(amount) AS revenue
    FROM Payments WHERE status = 'Success'
    GROUP BY payment_date::date
)
SELECT day, revenue, SUM(revenue) OVER (ORDER BY day) AS running_total
FROM daily;

-- 11. Бірде-бір билет сатылмаған сеанстар
SELECT s.showtime_id, m.title, s.start_time
FROM Showtimes s
JOIN Movies m ON m.movie_id = s.movie_id
WHERE NOT EXISTS (
    SELECT 1 FROM Bookings b JOIN Tickets t ON t.booking_id = b.booking_id
    WHERE b.showtime_id = s.showtime_id AND b.status <> 'Cancelled');

-- Нәтиже қайталануы үшін есеп күні бекітілген (08.12.2026)
-- 12. Бір тәуліктен артық төлем күткен броньдар (еске салу үшін)
SELECT b.booking_id, c.full_name, c.email, b.booking_date
FROM Bookings b
JOIN Customers c ON c.customer_id = b.customer_id
WHERE b.status = 'Pending' AND b.booking_date < TIMESTAMP '2026-12-08 10:00' - INTERVAL '1 day';
