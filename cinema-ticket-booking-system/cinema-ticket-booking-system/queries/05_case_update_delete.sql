-- =====================================================
-- PostgreSQL / pgAdmin: бір сұранысты белгілеп, F5 басыңыз
-- 05_case_update_delete.sql : CASE, UPDATE, DELETE, ALTER
-- BEGIN ... ROLLBACK блогын толық белгілеп іске қосыңыз.
-- Деректерді өзгертетін сұраныстар ROLLBACK бар транзакцияда,
-- сондықтан базадағы деректер өзгермейді. Өзгерісті сақтау
-- үшін ROLLBACK орнына COMMIT жазыңыз.
-- =====================================================

-- ---------- CASE ----------
-- 1. Фильмнің ұзақтық бойынша санаты
SELECT title, duration_min,
       CASE WHEN duration_min < 95  THEN 'Қысқа'
            WHEN duration_min <= 120 THEN 'Орташа'
            ELSE 'Ұзақ' END AS length_category
FROM Movies;

-- 2. Сеанс бағасының санаты
SELECT showtime_id, price,
       CASE WHEN price >= 2800 THEN 'Премиум'
            WHEN price >= 2000 THEN 'Стандарт'
            ELSE 'Үнемді' END AS price_category
FROM Showtimes;

-- 3. Бронь мәртебелерінің қазақша атауы
SELECT booking_id,
       CASE status WHEN 'Paid'      THEN 'Төленді'
                   WHEN 'Pending'   THEN 'Төлем күтілуде'
                   WHEN 'Cancelled' THEN 'Бас тартылды' END AS status_kz
FROM Bookings;

-- 4. Агрегациядағы CASE: мәртебе бойынша броньдар бір жолда
SELECT SUM(CASE WHEN status = 'Paid'      THEN 1 ELSE 0 END) AS paid,
       SUM(CASE WHEN status = 'Pending'   THEN 1 ELSE 0 END) AS pending,
       SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled
FROM Bookings;

-- ---------- UPDATE ----------
BEGIN;

-- 5. Кешкі сеанстардың бағасын 10%-ға көтеру
UPDATE Showtimes
SET price = price * 1.10
WHERE EXTRACT(HOUR FROM start_time) >= 18;

-- 6. Төлем күтіп тұрған бірінші броньды төленді деп белгілеу
UPDATE Bookings SET status = 'Paid'
WHERE booking_id = (SELECT MIN(booking_id) FROM Bookings WHERE status = 'Pending');

-- 7. Клиентке телефон қосу
UPDATE Customers SET phone = '+77041234567' WHERE customer_id = 9;

-- 8. JOIN бар UPDATE: билет бағасын сеанс бағасымен қайта есептеу
UPDATE Tickets t
SET price = s.price + CASE WHEN st.seat_type = 'VIP' THEN 1000 ELSE 0 END
FROM Showtimes s, Seats st
WHERE s.showtime_id = t.showtime_id AND st.seat_id = t.seat_id;

SELECT * FROM Showtimes;   -- нәтижені тексеру
ROLLBACK;

-- ---------- DELETE ----------
BEGIN;

-- 9. Қайтарылған төлемдерді жою
DELETE FROM Payments WHERE status = 'Refunded';

-- 10. Бас тартылған броньдардың билеттерін жою
DELETE FROM Tickets t
USING Bookings b
WHERE b.booking_id = t.booking_id AND b.status = 'Cancelled';

-- 11. Броні жоқ клиенттерді жою
DELETE FROM Customers
WHERE customer_id NOT IN (SELECT customer_id FROM Bookings);

SELECT * FROM Tickets;     -- нәтижені тексеру
ROLLBACK;

-- ---------- ALTER / DROP (бөлек оқу кестесінде) ----------
-- 12. Кесте құру, өзгерту және жою
CREATE TABLE Promo (promo_id INT PRIMARY KEY, code VARCHAR(20) NOT NULL);
ALTER TABLE Promo ADD discount_percent INT NOT NULL DEFAULT 0;
ALTER TABLE Promo ADD CONSTRAINT CK_Promo_Discount CHECK (discount_percent BETWEEN 0 AND 100);
DROP TABLE Promo;
