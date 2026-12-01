-- =====================================================
-- 01_basic_queries.sql : базовые запросы SELECT
-- =====================================================
USE CinemaDB;
GO

-- 1. Все фильмы
SELECT * FROM Movies;

-- 2. Только нужные столбцы
SELECT title, duration_min, age_rating FROM Movies;

-- 3. Псевдонимы столбцов
SELECT title AS [Название], duration_min AS [Длительность (мин)] FROM Movies;

-- 4. Уникальные возрастные рейтинги
SELECT DISTINCT age_rating FROM Movies;

-- 5. Сортировка: самые длинные фильмы первыми
SELECT title, duration_min FROM Movies ORDER BY duration_min DESC;

-- 6. Сортировка по двум столбцам
SELECT title, age_rating, release_date FROM Movies ORDER BY age_rating ASC, release_date DESC;

-- 7. Первые 3 самых дорогих сеанса
SELECT TOP 3 showtime_id, start_time, price FROM Showtimes ORDER BY price DESC;

-- 8. Вычисляемый столбец: длительность в часах и минутах
SELECT title,
       CONCAT(duration_min / 60, N' ч ', duration_min % 60, N' мин') AS duration_text
FROM Movies;

-- 9. Конкатенация строк
SELECT full_name + N' <' + email + N'>' AS contact FROM Customers;

-- 10. Все залы и количество мест (вычисление)
SELECT name, total_rows * seats_per_row AS total_seats FROM Halls;

-- 11. Список клиентов, отсортированный по имени
SELECT customer_id, full_name, email FROM Customers ORDER BY full_name;

-- 12. Пагинация: пропустить 2 записи, взять 2
SELECT movie_id, title FROM Movies ORDER BY movie_id OFFSET 2 ROWS FETCH NEXT 2 ROWS ONLY;
GO
