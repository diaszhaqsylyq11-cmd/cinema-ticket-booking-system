-- =====================================================
-- PostgreSQL / pgAdmin: бір сұранысты белгілеп, F5 басыңыз
-- 01_basic_queries.sql : SELECT негізгі сұраныстары
-- =====================================================

-- 1. Барлық фильмдер
SELECT * FROM Movies;

-- 2. Тек қажетті бағандар
SELECT title, duration_min, age_rating FROM Movies;

-- 3. Бағандардың бүркеншік аттары
SELECT title AS "Атауы", duration_min AS "Ұзақтығы (мин)" FROM Movies;

-- 4. Қайталанбайтын жас шектеулері
SELECT DISTINCT age_rating FROM Movies;

-- 5. Сұрыптау: ең ұзақ фильмдер бірінші
SELECT title, duration_min FROM Movies ORDER BY duration_min DESC;

-- 6. Екі баған бойынша сұрыптау
SELECT title, age_rating, release_date FROM Movies ORDER BY age_rating ASC, release_date DESC;

-- 7. Ең қымбат 3 сеанс
SELECT showtime_id, start_time, price FROM Showtimes ORDER BY price DESC, start_time LIMIT 3;

-- 8. Есептелетін баған: ұзақтығы сағат пен минутпен
SELECT title,
       CONCAT(duration_min / 60, ' сағ ', duration_min % 60, ' мин') AS duration_text
FROM Movies;

-- 9. Жолдарды біріктіру
SELECT full_name || ' <' || email || '>' AS contact FROM Customers;

-- 10. Барлық залдар және орын саны (есептеу)
SELECT name, total_rows * seats_per_row AS total_seats FROM Halls;

-- 11. Аты бойынша сұрыпталған клиенттер тізімі
SELECT customer_id, full_name, email FROM Customers ORDER BY full_name;

-- 12. Беттеу: 2 жазбаны өткізіп, 2 жазба алу
SELECT movie_id, title FROM Movies ORDER BY movie_id LIMIT 2 OFFSET 2;
