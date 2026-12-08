-- 03_constraints.sql: байланыстар, шектеулер, әдепкі мәндер, индекстер. 02-ден кейін бір рет іске қосу
-- PostgreSQL / pgAdmin 4 (Query Tool). Файлды ашып, F5 басыңыз.

-- FOREIGN KEY
ALTER TABLE movies ADD CONSTRAINT fk_movies_genres FOREIGN KEY (genre_id) REFERENCES genres(genre_id);
ALTER TABLE seats ADD CONSTRAINT fk_seats_halls FOREIGN KEY (hall_id) REFERENCES halls(hall_id);
ALTER TABLE showtimes ADD CONSTRAINT fk_showtimes_movies FOREIGN KEY (movie_id) REFERENCES movies(movie_id);
ALTER TABLE showtimes ADD CONSTRAINT fk_showtimes_halls FOREIGN KEY (hall_id) REFERENCES halls(hall_id);
ALTER TABLE bookings ADD CONSTRAINT fk_bookings_customers FOREIGN KEY (customer_id) REFERENCES customers(customer_id);
ALTER TABLE bookings ADD CONSTRAINT fk_bookings_showtimes FOREIGN KEY (showtime_id) REFERENCES showtimes(showtime_id);
ALTER TABLE tickets ADD CONSTRAINT fk_tickets_seats FOREIGN KEY (seat_id) REFERENCES seats(seat_id);
ALTER TABLE payments ADD CONSTRAINT fk_payments_bookings FOREIGN KEY (booking_id) REFERENCES bookings(booking_id);

-- Билет өз броні тиесілі сеансқа ғана жатуы керек
ALTER TABLE bookings ADD CONSTRAINT uq_bookings_id_show UNIQUE (booking_id, showtime_id);
ALTER TABLE tickets  ADD CONSTRAINT fk_tickets_bookings FOREIGN KEY (booking_id, showtime_id)
    REFERENCES bookings (booking_id, showtime_id) ON DELETE CASCADE;

-- UNIQUE
ALTER TABLE genres    ADD CONSTRAINT uq_genres_name     UNIQUE (name);
ALTER TABLE halls     ADD CONSTRAINT uq_halls_name      UNIQUE (name);
ALTER TABLE customers ADD CONSTRAINT uq_customers_email UNIQUE (email);
ALTER TABLE seats     ADD CONSTRAINT uq_seats_place     UNIQUE (hall_id, row_num, seat_num);
ALTER TABLE showtimes ADD CONSTRAINT uq_showtimes_slot  UNIQUE (hall_id, start_time);
-- Бір сеанста бір орын екі рет сатылмайды (бас тартылған билеттер есептелмейді)
CREATE UNIQUE INDEX uq_tickets_active_seat ON tickets (showtime_id, seat_id) WHERE status = 'Active';

-- CHECK
ALTER TABLE movies ADD CONSTRAINT ck_movies_duration CHECK (duration_min > 0);
ALTER TABLE halls ADD CONSTRAINT ck_halls_size CHECK (total_rows > 0 AND seats_per_row > 0);
ALTER TABLE seats ADD CONSTRAINT ck_seats_type CHECK (seat_type IN ('Standard','VIP'));
ALTER TABLE seats ADD CONSTRAINT ck_seats_positive CHECK (row_num > 0 AND seat_num > 0);
ALTER TABLE showtimes ADD CONSTRAINT ck_showtimes_price CHECK (price >= 0);
ALTER TABLE customers ADD CONSTRAINT ck_customers_email CHECK (email LIKE '%_@_%._%');
ALTER TABLE bookings ADD CONSTRAINT ck_bookings_status CHECK (status IN ('Pending','Paid','Cancelled'));
ALTER TABLE tickets ADD CONSTRAINT ck_tickets_price CHECK (price >= 0);
ALTER TABLE tickets ADD CONSTRAINT ck_tickets_status CHECK (status IN ('Active','Cancelled'));
ALTER TABLE payments ADD CONSTRAINT ck_payments_amount CHECK (amount > 0);
ALTER TABLE payments ADD CONSTRAINT ck_payments_method CHECK (method IN ('Card','Cash','Kaspi'));
ALTER TABLE payments ADD CONSTRAINT ck_payments_status CHECK (status IN ('Success','Failed','Refunded'));

-- DEFAULT
ALTER TABLE seats ALTER COLUMN seat_type SET DEFAULT 'Standard';
ALTER TABLE customers ALTER COLUMN created_at SET DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE bookings ALTER COLUMN booking_date SET DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE bookings ALTER COLUMN status SET DEFAULT 'Pending';
ALTER TABLE tickets ALTER COLUMN status SET DEFAULT 'Active';
ALTER TABLE payments ALTER COLUMN payment_date SET DEFAULT CURRENT_TIMESTAMP;

-- INDEX біріктіруді жылдамдату үшін
CREATE INDEX ix_showtimes_movie  ON showtimes (movie_id);
CREATE INDEX ix_bookings_customer ON bookings (customer_id);
CREATE INDEX ix_tickets_booking  ON tickets (booking_id);
CREATE INDEX ix_payments_booking ON payments (booking_id);

-- TRIGGER: броньнан бас тартқанда орындар босайды
CREATE OR REPLACE FUNCTION cancel_tickets() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    UPDATE tickets SET status = 'Cancelled' WHERE booking_id = NEW.booking_id;
    RETURN NEW;
END $$;

CREATE TRIGGER trg_booking_cancel
AFTER UPDATE OF status ON bookings
FOR EACH ROW WHEN (NEW.status = 'Cancelled')
EXECUTE FUNCTION cancel_tickets();
