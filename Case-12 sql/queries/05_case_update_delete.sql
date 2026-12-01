-- =====================================================
-- 05_case_update_delete.sql : CASE, UPDATE, DELETE, ALTER
-- Изменяющие запросы обёрнуты в транзакцию с ROLLBACK,
-- поэтому данные в базе не меняются. Замените ROLLBACK
-- на COMMIT, если хотите сохранить изменения.
-- =====================================================
USE CinemaDB;
GO

-- ---------- CASE ----------
-- 1. Категория фильма по длительности
SELECT title, duration_min,
       CASE WHEN duration_min < 95  THEN N'Короткий'
            WHEN duration_min <= 120 THEN N'Средний'
            ELSE N'Длинный' END AS length_category
FROM Movies;

-- 2. Категория цены сеанса
SELECT showtime_id, price,
       CASE WHEN price >= 2800 THEN N'Премиум'
            WHEN price >= 2000 THEN N'Стандарт'
            ELSE N'Эконом' END AS price_category
FROM Showtimes;

-- 3. Русские названия статусов броней
SELECT booking_id,
       CASE status WHEN N'Paid'      THEN N'Оплачено'
                   WHEN N'Pending'   THEN N'Ожидает оплаты'
                   WHEN N'Cancelled' THEN N'Отменено' END AS status_ru
FROM Bookings;

-- 4. CASE в агрегации: сколько броней по статусам в одной строке
SELECT SUM(CASE WHEN status = N'Paid'      THEN 1 ELSE 0 END) AS paid,
       SUM(CASE WHEN status = N'Pending'   THEN 1 ELSE 0 END) AS pending,
       SUM(CASE WHEN status = N'Cancelled' THEN 1 ELSE 0 END) AS cancelled
FROM Bookings;

-- ---------- UPDATE ----------
BEGIN TRANSACTION;

-- 5. Повысить цену всех вечерних сеансов на 10%
UPDATE Showtimes
SET price = price * 1.10
WHERE DATEPART(HOUR, start_time) >= 18;

-- 6. Подтвердить бронь №3 как оплаченную
UPDATE Bookings SET status = N'Paid' WHERE booking_id = 3;

-- 7. Добавить телефон клиенту
UPDATE Customers SET phone = N'+77041234567' WHERE full_name = N'Нурланова Дана';

-- 8. UPDATE с JOIN: пересчитать цену билетов по цене сеанса
UPDATE t
SET t.price = s.price
FROM Tickets t
JOIN Showtimes s ON s.showtime_id = t.showtime_id;

SELECT * FROM Showtimes;   -- проверка результата
ROLLBACK TRANSACTION;
GO

-- ---------- DELETE ----------
BEGIN TRANSACTION;

-- 9. Удалить платежи с возвратом
DELETE FROM Payments WHERE status = N'Refunded';

-- 10. Удалить билеты отменённых броней
DELETE t
FROM Tickets t
JOIN Bookings b ON b.booking_id = t.booking_id
WHERE b.status = N'Cancelled';

-- 11. Удалить клиентов без броней
DELETE FROM Customers
WHERE customer_id NOT IN (SELECT customer_id FROM Bookings);

SELECT * FROM Tickets;     -- проверка результата
ROLLBACK TRANSACTION;
GO

-- ---------- ALTER / DROP (на временной таблице) ----------
-- 12. Создать таблицу, изменить и удалить
CREATE TABLE Promo (promo_id INT PRIMARY KEY, code NVARCHAR(20) NOT NULL);
ALTER TABLE Promo ADD discount_percent INT NOT NULL DEFAULT 0;
ALTER TABLE Promo ADD CONSTRAINT CK_Promo_Discount CHECK (discount_percent BETWEEN 0 AND 100);
DROP TABLE Promo;
GO
