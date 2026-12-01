-- =====================================================
-- 04_joins.sql : соединения таблиц (JOIN) и подзапросы
-- =====================================================
USE CinemaDB;
GO

-- 1. INNER JOIN: фильмы с названием жанра
SELECT m.title, g.name AS genre
FROM Movies m
INNER JOIN Genres g ON g.genre_id = m.genre_id;

-- 2. Расписание: фильм, зал, время, цена
SELECT m.title, h.name AS hall, s.start_time, s.price
FROM Showtimes s
JOIN Movies m ON m.movie_id = s.movie_id
JOIN Halls  h ON h.hall_id  = s.hall_id
ORDER BY s.start_time;

-- 3. Брони клиентов с фильмом и статусом
SELECT c.full_name, m.title, s.start_time, b.status
FROM Bookings b
JOIN Customers c ON c.customer_id = b.customer_id
JOIN Showtimes s ON s.showtime_id = b.showtime_id
JOIN Movies    m ON m.movie_id    = s.movie_id;

-- 4. Билеты с местами: клиент, фильм, зал, ряд, место
SELECT c.full_name, m.title, h.name AS hall, st.row_num, st.seat_num, t.price
FROM Tickets t
JOIN Bookings  b  ON b.booking_id  = t.booking_id
JOIN Customers c  ON c.customer_id = b.customer_id
JOIN Showtimes s  ON s.showtime_id = t.showtime_id
JOIN Movies    m  ON m.movie_id    = s.movie_id
JOIN Seats     st ON st.seat_id    = t.seat_id
JOIN Halls     h  ON h.hall_id     = st.hall_id
ORDER BY c.full_name;

-- 5. LEFT JOIN: все фильмы, включая те, на которые нет сеансов
SELECT m.title, COUNT(s.showtime_id) AS showtimes_count
FROM Movies m
LEFT JOIN Showtimes s ON s.movie_id = m.movie_id
GROUP BY m.title;

-- 6. LEFT JOIN: клиенты без броней
SELECT c.full_name
FROM Customers c
LEFT JOIN Bookings b ON b.customer_id = c.customer_id
WHERE b.booking_id IS NULL;

-- 7. LEFT JOIN: брони без платежа
SELECT b.booking_id, b.status
FROM Bookings b
LEFT JOIN Payments p ON p.booking_id = b.booking_id
WHERE p.payment_id IS NULL;

-- 8. Платежи с именем клиента
SELECT c.full_name, p.amount, p.method, p.status
FROM Payments p
JOIN Bookings  b ON b.booking_id  = p.booking_id
JOIN Customers c ON c.customer_id = b.customer_id;

-- 9. Свободные места на сеанс №1 (NOT EXISTS)
SELECT st.row_num, st.seat_num, st.seat_type
FROM Showtimes s
JOIN Seats st ON st.hall_id = s.hall_id
WHERE s.showtime_id = 1
  AND NOT EXISTS (
      SELECT 1 FROM Tickets t
      JOIN Bookings b ON b.booking_id = t.booking_id
      WHERE t.showtime_id = s.showtime_id
        AND t.seat_id = st.seat_id
        AND b.status <> N'Cancelled')
ORDER BY st.row_num, st.seat_num;

-- 10. Подзапрос: фильмы дороже средней цены сеанса
SELECT DISTINCT m.title
FROM Movies m
JOIN Showtimes s ON s.movie_id = m.movie_id
WHERE s.price > (SELECT AVG(price) FROM Showtimes);

-- 11. Подзапрос IN: клиенты, у которых есть оплаченные брони
SELECT full_name FROM Customers
WHERE customer_id IN (SELECT customer_id FROM Bookings WHERE status = N'Paid');

-- 12. CROSS JOIN: все комбинации «зал — тип места»
SELECT h.name, t.seat_type
FROM Halls h
CROSS JOIN (VALUES (N'Standard'), (N'VIP')) t(seat_type);
GO
