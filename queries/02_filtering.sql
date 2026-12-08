-- =====================================================
-- PostgreSQL / pgAdmin: бір сұранысты белгілеп, F5 басыңыз
-- 02_filtering.sql : деректерді сүзу (WHERE)
-- =====================================================

-- 1. 100 минуттан ұзақ фильмдер
SELECT title, duration_min FROM Movies WHERE duration_min > 100;

-- 2. Ересектерге арналған фильмдер (18+)
SELECT title, age_rating FROM Movies WHERE age_rating = '18+';

-- 3. AND: 110 минуттан ұзақ драма немесе фантастика
SELECT title, genre_id, duration_min FROM Movies WHERE genre_id IN (3, 4) AND duration_min > 110;

-- 4. OR
SELECT title, age_rating FROM Movies WHERE age_rating = '6+' OR age_rating = '12+';

-- 5. BETWEEN: бағасы 2000-нан 3000-ға дейінгі сеанстар
SELECT showtime_id, start_time, price FROM Showtimes WHERE price BETWEEN 2000 AND 3000;

-- 6. LIKE: «S» әрпінен басталатын атаулар
SELECT title FROM Movies WHERE title LIKE 'S%';

-- 7. LIKE: құрамында «The» бар атаулар
SELECT title FROM Movies WHERE title LIKE '%The%';

-- 8. IS NULL: телефоны жоқ клиенттер
SELECT full_name, email FROM Customers WHERE phone IS NULL;

-- 9. IS NOT NULL: телефоны бар клиенттер
SELECT full_name, phone FROM Customers WHERE phone IS NOT NULL;

-- 10. Күн бойынша сүзу: 2026 жылғы 5 желтоқсандағы сеанстар
SELECT showtime_id, movie_id, start_time
FROM Showtimes
WHERE start_time::date = '2026-12-05';

-- 11. 2010 жылдан кейін шыққан фильмдер
SELECT title, release_date FROM Movies WHERE release_date > '2010-12-31';

-- 12. NOT IN: бас тартылмаған броньдар
SELECT booking_id, customer_id, status FROM Bookings WHERE status NOT IN ('Cancelled');

-- 13. 1-залдағы VIP орындар
SELECT seat_id, row_num, seat_num FROM Seats WHERE hall_id = 1 AND seat_type = 'VIP';

-- 14. Кешкі сеанстар (18:00-ден кейін)
SELECT showtime_id, start_time FROM Showtimes WHERE EXTRACT(HOUR FROM start_time) >= 18;
