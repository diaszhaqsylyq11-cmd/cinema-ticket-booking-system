-- =====================================================
-- 06_business_analysis.sql : бизнес-аналитика кинотеатра
-- =====================================================
USE CinemaDB;
GO

-- 1. Выручка по фильмам (успешные платежи)
SELECT m.title, SUM(p.amount) AS revenue
FROM Payments p
JOIN Bookings  b ON b.booking_id  = p.booking_id
JOIN Showtimes s ON s.showtime_id = b.showtime_id
JOIN Movies    m ON m.movie_id    = s.movie_id
WHERE p.status = N'Success'
GROUP BY m.title
ORDER BY revenue DESC;

-- 2. Выручка по дням
SELECT CAST(p.payment_date AS DATE) AS [day], SUM(p.amount) AS revenue
FROM Payments p
WHERE p.status = N'Success'
GROUP BY CAST(p.payment_date AS DATE)
ORDER BY [day];

-- 3. Заполняемость каждого сеанса (%)
SELECT s.showtime_id, m.title, s.start_time,
       COUNT(t.ticket_id) AS sold,
       h.total_rows * h.seats_per_row AS capacity,
       CAST(100.0 * COUNT(t.ticket_id) / (h.total_rows * h.seats_per_row) AS DECIMAL(5,2)) AS occupancy_pct
FROM Showtimes s
JOIN Movies m ON m.movie_id = s.movie_id
JOIN Halls  h ON h.hall_id  = s.hall_id
LEFT JOIN Bookings b ON b.showtime_id = s.showtime_id AND b.status <> N'Cancelled'
LEFT JOIN Tickets  t ON t.booking_id  = b.booking_id
GROUP BY s.showtime_id, m.title, s.start_time, h.total_rows, h.seats_per_row
ORDER BY occupancy_pct DESC;

-- 4. Топ клиентов по потраченной сумме
SELECT TOP 3 c.full_name, SUM(p.amount) AS total_spent
FROM Customers c
JOIN Bookings b ON b.customer_id = c.customer_id
JOIN Payments p ON p.booking_id  = b.booking_id
WHERE p.status = N'Success'
GROUP BY c.full_name
ORDER BY total_spent DESC;

-- 5. Самые популярные фильмы по числу проданных билетов
SELECT m.title, COUNT(t.ticket_id) AS tickets_sold
FROM Movies m
JOIN Showtimes s ON s.movie_id    = m.movie_id
JOIN Bookings  b ON b.showtime_id = s.showtime_id AND b.status <> N'Cancelled'
JOIN Tickets   t ON t.booking_id  = b.booking_id
GROUP BY m.title
ORDER BY tickets_sold DESC;

-- 6. Доля отменённых броней (%)
SELECT CAST(100.0 * SUM(CASE WHEN status = N'Cancelled' THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS cancel_rate_pct
FROM Bookings;

-- 7. Выручка по жанрам
SELECT g.name AS genre, SUM(p.amount) AS revenue
FROM Payments p
JOIN Bookings  b ON b.booking_id  = p.booking_id
JOIN Showtimes s ON s.showtime_id = b.showtime_id
JOIN Movies    m ON m.movie_id    = s.movie_id
JOIN Genres    g ON g.genre_id    = m.genre_id
WHERE p.status = N'Success'
GROUP BY g.name
ORDER BY revenue DESC;

-- 8. Сравнение способов оплаты (доля от общей суммы)
SELECT method, SUM(amount) AS total,
       CAST(100.0 * SUM(amount) / SUM(SUM(amount)) OVER () AS DECIMAL(5,2)) AS share_pct
FROM Payments
WHERE status = N'Success'
GROUP BY method;

-- 9. Рейтинг сеансов по цене внутри каждого зала (оконная функция)
SELECT h.name AS hall, m.title, s.price,
       RANK() OVER (PARTITION BY s.hall_id ORDER BY s.price DESC) AS price_rank
FROM Showtimes s
JOIN Halls  h ON h.hall_id  = s.hall_id
JOIN Movies m ON m.movie_id = s.movie_id;

-- 10. Нарастающий итог выручки по дням
WITH daily AS (
    SELECT CAST(payment_date AS DATE) AS [day], SUM(amount) AS revenue
    FROM Payments WHERE status = N'Success'
    GROUP BY CAST(payment_date AS DATE)
)
SELECT [day], revenue, SUM(revenue) OVER (ORDER BY [day]) AS running_total
FROM daily;

-- 11. Сеансы, на которые не продано ни одного билета
SELECT s.showtime_id, m.title, s.start_time
FROM Showtimes s
JOIN Movies m ON m.movie_id = s.movie_id
WHERE NOT EXISTS (
    SELECT 1 FROM Bookings b JOIN Tickets t ON t.booking_id = b.booking_id
    WHERE b.showtime_id = s.showtime_id AND b.status <> N'Cancelled');

-- 12. Бронь, ожидающая оплаты, дольше суток (для напоминаний)
SELECT b.booking_id, c.full_name, c.email, b.booking_date
FROM Bookings b
JOIN Customers c ON c.customer_id = b.customer_id
WHERE b.status = N'Pending' AND b.booking_date < DATEADD(DAY, -1, SYSDATETIME());
GO
