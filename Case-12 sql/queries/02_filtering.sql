-- =====================================================
-- 02_filtering.sql : фильтрация данных (WHERE)
-- =====================================================
USE CinemaDB;
GO

-- 1. Фильмы длиннее 100 минут
SELECT title, duration_min FROM Movies WHERE duration_min > 100;

-- 2. Фильмы для взрослых (18+)
SELECT title, age_rating FROM Movies WHERE age_rating = N'18+';

-- 3. AND: драмы или фантастика длиннее 110 минут
SELECT title, genre_id, duration_min FROM Movies WHERE genre_id IN (3, 4) AND duration_min > 110;

-- 4. OR
SELECT title, age_rating FROM Movies WHERE age_rating = N'6+' OR age_rating = N'12+';

-- 5. BETWEEN: сеансы с ценой от 2000 до 3000
SELECT showtime_id, start_time, price FROM Showtimes WHERE price BETWEEN 2000 AND 3000;

-- 6. LIKE: названия, начинающиеся на «S»
SELECT title FROM Movies WHERE title LIKE 'S%';

-- 7. LIKE: названия, содержащие «The»
SELECT title FROM Movies WHERE title LIKE '%The%';

-- 8. IS NULL: клиенты без телефона
SELECT full_name, email FROM Customers WHERE phone IS NULL;

-- 9. IS NOT NULL: клиенты с телефоном
SELECT full_name, phone FROM Customers WHERE phone IS NOT NULL;

-- 10. Фильтр по дате: сеансы на 5 декабря 2026
SELECT showtime_id, movie_id, start_time
FROM Showtimes
WHERE CAST(start_time AS DATE) = '2026-12-05';

-- 11. Фильмы, вышедшие после 2010 года
SELECT title, release_date FROM Movies WHERE release_date > '2010-12-31';

-- 12. NOT IN: брони, которые не отменены
SELECT booking_id, customer_id, status FROM Bookings WHERE status NOT IN (N'Cancelled');

-- 13. VIP-места в Зале 1
SELECT seat_id, row_num, seat_num FROM Seats WHERE hall_id = 1 AND seat_type = N'VIP';

-- 14. Вечерние сеансы (после 18:00)
SELECT showtime_id, start_time FROM Showtimes WHERE DATEPART(HOUR, start_time) >= 18;
GO
