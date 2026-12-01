-- =====================================================
-- 03_aggregation.sql : агрегатные функции, GROUP BY, HAVING
-- =====================================================
USE CinemaDB;
GO

-- 1. Количество фильмов
SELECT COUNT(*) AS movies_count FROM Movies;

-- 2. Средняя, минимальная и максимальная длительность
SELECT AVG(duration_min) AS avg_duration,
       MIN(duration_min) AS min_duration,
       MAX(duration_min) AS max_duration
FROM Movies;

-- 3. Средняя цена билета на сеанс
SELECT AVG(price) AS avg_price FROM Showtimes;

-- 4. Общая сумма успешных платежей
SELECT SUM(amount) AS total_revenue FROM Payments WHERE status = N'Success';

-- 5. Количество фильмов в каждом жанре
SELECT genre_id, COUNT(*) AS movies_count FROM Movies GROUP BY genre_id;

-- 6. Количество сеансов в каждом зале
SELECT hall_id, COUNT(*) AS showtimes_count FROM Showtimes GROUP BY hall_id;

-- 7. Количество броней по статусам
SELECT status, COUNT(*) AS bookings_count FROM Bookings GROUP BY status;

-- 8. Сумма платежей по способам оплаты
SELECT method, COUNT(*) AS payments_count, SUM(amount) AS total_amount
FROM Payments
GROUP BY method;

-- 9. HAVING: возрастные рейтинги, у которых больше одного фильма
SELECT age_rating, COUNT(*) AS movies_count
FROM Movies
GROUP BY age_rating
HAVING COUNT(*) > 1;

-- 10. HAVING: сеансы, на которые продано 2 и более билета
SELECT showtime_id, COUNT(*) AS tickets_sold
FROM Tickets
GROUP BY showtime_id
HAVING COUNT(*) >= 2;

-- 11. Количество мест каждого типа в каждом зале
SELECT hall_id, seat_type, COUNT(*) AS seats_count
FROM Seats
GROUP BY hall_id, seat_type
ORDER BY hall_id, seat_type;

-- 12. Количество клиентов, зарегистрированных по месяцам
SELECT FORMAT(created_at, 'yyyy-MM') AS [month], COUNT(*) AS new_customers
FROM Customers
GROUP BY FORMAT(created_at, 'yyyy-MM');

-- 13. Количество уникальных клиентов с бронями
SELECT COUNT(DISTINCT customer_id) AS active_customers FROM Bookings;
GO
