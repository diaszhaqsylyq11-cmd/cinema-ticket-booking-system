-- =====================================================
-- 03_constraints.sql : внешние ключи, UNIQUE, CHECK, DEFAULT
-- =====================================================
USE CinemaDB;
GO

-- ---------- FOREIGN KEY ----------
ALTER TABLE Movies    ADD CONSTRAINT FK_Movies_Genres      FOREIGN KEY (genre_id)    REFERENCES Genres(genre_id);
ALTER TABLE Seats     ADD CONSTRAINT FK_Seats_Halls        FOREIGN KEY (hall_id)     REFERENCES Halls(hall_id);
ALTER TABLE Showtimes ADD CONSTRAINT FK_Showtimes_Movies   FOREIGN KEY (movie_id)    REFERENCES Movies(movie_id);
ALTER TABLE Showtimes ADD CONSTRAINT FK_Showtimes_Halls    FOREIGN KEY (hall_id)     REFERENCES Halls(hall_id);
ALTER TABLE Bookings  ADD CONSTRAINT FK_Bookings_Customers FOREIGN KEY (customer_id) REFERENCES Customers(customer_id);
ALTER TABLE Bookings  ADD CONSTRAINT FK_Bookings_Showtimes FOREIGN KEY (showtime_id) REFERENCES Showtimes(showtime_id);
ALTER TABLE Tickets   ADD CONSTRAINT FK_Tickets_Bookings   FOREIGN KEY (booking_id)  REFERENCES Bookings(booking_id) ON DELETE CASCADE;
ALTER TABLE Tickets   ADD CONSTRAINT FK_Tickets_Showtimes  FOREIGN KEY (showtime_id) REFERENCES Showtimes(showtime_id);
ALTER TABLE Tickets   ADD CONSTRAINT FK_Tickets_Seats      FOREIGN KEY (seat_id)     REFERENCES Seats(seat_id);
ALTER TABLE Payments  ADD CONSTRAINT FK_Payments_Bookings  FOREIGN KEY (booking_id)  REFERENCES Bookings(booking_id);

-- ---------- UNIQUE ----------
ALTER TABLE Genres    ADD CONSTRAINT UQ_Genres_Name        UNIQUE (name);
ALTER TABLE Halls     ADD CONSTRAINT UQ_Halls_Name         UNIQUE (name);
ALTER TABLE Customers ADD CONSTRAINT UQ_Customers_Email    UNIQUE (email);
ALTER TABLE Seats     ADD CONSTRAINT UQ_Seats_Place        UNIQUE (hall_id, row_num, seat_num);
-- Одно место на один сеанс нельзя продать дважды
ALTER TABLE Tickets   ADD CONSTRAINT UQ_Tickets_Showtime_Seat UNIQUE (showtime_id, seat_id);

-- ---------- CHECK ----------
ALTER TABLE Movies    ADD CONSTRAINT CK_Movies_Duration    CHECK (duration_min > 0);
ALTER TABLE Halls     ADD CONSTRAINT CK_Halls_Size         CHECK (total_rows > 0 AND seats_per_row > 0);
ALTER TABLE Seats     ADD CONSTRAINT CK_Seats_Type         CHECK (seat_type IN (N'Standard', N'VIP'));
ALTER TABLE Seats     ADD CONSTRAINT CK_Seats_Positive     CHECK (row_num > 0 AND seat_num > 0);
ALTER TABLE Showtimes ADD CONSTRAINT CK_Showtimes_Price    CHECK (price >= 0);
ALTER TABLE Customers ADD CONSTRAINT CK_Customers_Email    CHECK (email LIKE '%_@_%._%');
ALTER TABLE Bookings  ADD CONSTRAINT CK_Bookings_Status    CHECK (status IN (N'Pending', N'Paid', N'Cancelled'));
ALTER TABLE Tickets   ADD CONSTRAINT CK_Tickets_Price      CHECK (price >= 0);
ALTER TABLE Payments  ADD CONSTRAINT CK_Payments_Amount    CHECK (amount > 0);
ALTER TABLE Payments  ADD CONSTRAINT CK_Payments_Method    CHECK (method IN (N'Card', N'Cash'));
ALTER TABLE Payments  ADD CONSTRAINT CK_Payments_Status    CHECK (status IN (N'Success', N'Failed', N'Refunded'));

-- ---------- DEFAULT ----------
ALTER TABLE Customers ADD CONSTRAINT DF_Customers_Created  DEFAULT SYSDATETIME() FOR created_at;
ALTER TABLE Bookings  ADD CONSTRAINT DF_Bookings_Date      DEFAULT SYSDATETIME() FOR booking_date;
ALTER TABLE Bookings  ADD CONSTRAINT DF_Bookings_Status    DEFAULT N'Pending'    FOR status;
ALTER TABLE Payments  ADD CONSTRAINT DF_Payments_Date      DEFAULT SYSDATETIME() FOR payment_date;
ALTER TABLE Seats     ADD CONSTRAINT DF_Seats_Type         DEFAULT N'Standard'   FOR seat_type;
GO
