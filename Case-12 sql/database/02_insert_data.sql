-- =====================================================
-- 02_insert_data.sql : тестовые данные
-- =====================================================
USE CinemaDB;
GO

INSERT INTO Genres (name) VALUES
(N'Боевик'), (N'Комедия'), (N'Драма'), (N'Фантастика'), (N'Мультфильм');

INSERT INTO Movies (title, genre_id, duration_min, age_rating, release_date, description) VALUES
(N'Interstellar',      4, 169, N'12+', '2014-11-06', N'Путешествие сквозь червоточину в поисках нового дома для человечества'),
(N'John Wick',         1, 101, N'18+', '2014-10-24', N'Бывший киллер мстит за убитого щенка'),
(N'The Intouchables',  3, 112, N'16+', '2011-11-02', N'История дружбы аристократа и его помощника'),
(N'Shrek',             5,  90, N'6+',  '2001-05-18', N'Огр спасает принцессу'),
(N'The Hangover',      2, 100, N'18+', '2009-06-05', N'Холостяцкая вечеринка в Вегасе выходит из-под контроля');

INSERT INTO Halls (name, total_rows, seats_per_row) VALUES
(N'Зал 1', 5, 8),
(N'Зал 2', 4, 6);

-- Генерация мест: 1-й ряд каждого зала — VIP
INSERT INTO Seats (hall_id, row_num, seat_num, seat_type)
SELECT h.hall_id, r.n, s.n,
       CASE WHEN r.n = 1 THEN N'VIP' ELSE N'Standard' END
FROM Halls h
JOIN (VALUES (1),(2),(3),(4),(5)) r(n) ON r.n <= h.total_rows
JOIN (VALUES (1),(2),(3),(4),(5),(6),(7),(8)) s(n) ON s.n <= h.seats_per_row;

INSERT INTO Showtimes (movie_id, hall_id, start_time, price) VALUES
(1, 1, '2026-12-05 18:00', 3000.00),
(2, 1, '2026-12-05 21:30', 2800.00),
(3, 2, '2026-12-05 19:00', 2500.00),
(4, 2, '2026-12-06 12:00', 1800.00),
(5, 1, '2026-12-06 20:00', 2800.00);

INSERT INTO Customers (full_name, email, phone, created_at) VALUES
(N'Алиев Ерлан',      'erlan@mail.com',  '+77011234567', '2026-11-20'),
(N'Серикова Айгерим', 'aigerim@mail.com','+77021234567', '2026-11-21'),
(N'Иванов Максим',    'maxim@mail.com',  '+77031234567', '2026-11-22'),
(N'Нурланова Дана',   'dana@mail.com',   NULL,           '2026-11-25');

INSERT INTO Bookings (customer_id, showtime_id, booking_date, status) VALUES
(1, 1, '2026-12-01 10:00', N'Paid'),
(2, 1, '2026-12-01 11:30', N'Paid'),
(3, 3, '2026-12-01 12:15', N'Pending'),
(4, 4, '2026-12-01 13:00', N'Cancelled');

INSERT INTO Tickets (booking_id, showtime_id, seat_id, price) VALUES
(1, 1, (SELECT seat_id FROM Seats WHERE hall_id=1 AND row_num=3 AND seat_num=4), 3000.00),
(1, 1, (SELECT seat_id FROM Seats WHERE hall_id=1 AND row_num=3 AND seat_num=5), 3000.00),
(2, 1, (SELECT seat_id FROM Seats WHERE hall_id=1 AND row_num=1 AND seat_num=1), 3000.00),
(3, 3, (SELECT seat_id FROM Seats WHERE hall_id=2 AND row_num=2 AND seat_num=3), 2500.00),
(4, 4, (SELECT seat_id FROM Seats WHERE hall_id=2 AND row_num=4 AND seat_num=6), 1800.00);

INSERT INTO Payments (booking_id, amount, method, payment_date, status) VALUES
(1, 6000.00, N'Card', '2026-12-01 10:02', N'Success'),
(2, 3000.00, N'Cash', '2026-12-01 11:35', N'Success'),
(4, 1800.00, N'Card', '2026-12-01 13:02', N'Refunded');
GO
