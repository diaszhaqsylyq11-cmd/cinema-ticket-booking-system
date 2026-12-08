-- =====================================================
-- PostgreSQL / pgAdmin: бір сұранысты белгілеп, F5 басыңыз
-- 03_aggregation.sql : агрегаттық функциялар, GROUP BY, HAVING
-- =====================================================

-- 1. Фильмдер саны
SELECT COUNT(*) AS movies_count FROM Movies;

-- 2. Орташа, ең қысқа және ең ұзақ ұзақтық
SELECT ROUND(AVG(duration_min), 1) AS avg_duration,
       MIN(duration_min) AS min_duration,
       MAX(duration_min) AS max_duration
FROM Movies;

-- 3. Сеанс билетінің орташа бағасы
SELECT ROUND(AVG(price), 2) AS avg_price FROM Showtimes;

-- 4. Сәтті төлемдердің жалпы сомасы
SELECT SUM(amount) AS total_revenue FROM Payments WHERE status = 'Success';

-- 5. Әр жанрдағы фильмдер саны
SELECT genre_id, COUNT(*) AS movies_count FROM Movies GROUP BY genre_id;

-- 6. Әр залдағы сеанстар саны
SELECT hall_id, COUNT(*) AS showtimes_count FROM Showtimes GROUP BY hall_id;

-- 7. Мәртебе бойынша броньдар саны
SELECT status, COUNT(*) AS bookings_count FROM Bookings GROUP BY status;

-- 8. Төлем тәсілдері бойынша сома
SELECT method, COUNT(*) AS payments_count, SUM(amount) AS total_amount
FROM Payments
GROUP BY method;

-- 9. HAVING: бірнеше фильмі бар жас шектеулері
SELECT age_rating, COUNT(*) AS movies_count
FROM Movies
GROUP BY age_rating
HAVING COUNT(*) > 1;

-- 10. HAVING: 2 және одан көп билет сатылған сеанстар
SELECT showtime_id, COUNT(*) AS tickets_sold
FROM Tickets
GROUP BY showtime_id
HAVING COUNT(*) >= 2;

-- 11. Әр залдағы әр түрлі орындар саны
SELECT hall_id, seat_type, COUNT(*) AS seats_count
FROM Seats
GROUP BY hall_id, seat_type
ORDER BY hall_id, seat_type;

-- 12. Айлар бойынша тіркелген клиенттер саны
SELECT TO_CHAR(created_at, 'YYYY-MM') AS month, COUNT(*) AS new_customers
FROM Customers
GROUP BY TO_CHAR(created_at, 'YYYY-MM')
ORDER BY month;

-- 13. Броні бар бірегей клиенттер саны
SELECT COUNT(DISTINCT customer_id) AS active_customers FROM Bookings;
