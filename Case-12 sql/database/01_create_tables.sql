-- =====================================================
-- Cinema Ticket Booking System
-- 01_create_tables.sql : создание базы данных и таблиц
-- СУБД: Microsoft SQL Server (T-SQL)
-- =====================================================
IF DB_ID('CinemaDB') IS NULL
    CREATE DATABASE CinemaDB;
GO
USE CinemaDB;
GO

CREATE TABLE Genres (
    genre_id   INT IDENTITY(1,1) PRIMARY KEY,
    name       NVARCHAR(50) NOT NULL
);

CREATE TABLE Movies (
    movie_id      INT IDENTITY(1,1) PRIMARY KEY,
    title         NVARCHAR(150) NOT NULL,
    genre_id      INT NOT NULL,
    duration_min  INT NOT NULL,
    age_rating    NVARCHAR(10) NULL,
    release_date  DATE NULL,
    description   NVARCHAR(500) NULL
);

CREATE TABLE Halls (
    hall_id        INT IDENTITY(1,1) PRIMARY KEY,
    name           NVARCHAR(50) NOT NULL,
    total_rows     INT NOT NULL,
    seats_per_row  INT NOT NULL
);

CREATE TABLE Seats (
    seat_id    INT IDENTITY(1,1) PRIMARY KEY,
    hall_id    INT NOT NULL,
    row_num    INT NOT NULL,
    seat_num   INT NOT NULL,
    seat_type  NVARCHAR(20) NOT NULL
);

CREATE TABLE Showtimes (
    showtime_id  INT IDENTITY(1,1) PRIMARY KEY,
    movie_id     INT NOT NULL,
    hall_id      INT NOT NULL,
    start_time   DATETIME2 NOT NULL,
    price        DECIMAL(10,2) NOT NULL
);

CREATE TABLE Customers (
    customer_id  INT IDENTITY(1,1) PRIMARY KEY,
    full_name    NVARCHAR(100) NOT NULL,
    email        NVARCHAR(100) NOT NULL,
    phone        NVARCHAR(20) NULL,
    created_at   DATETIME2 NOT NULL
);

CREATE TABLE Bookings (
    booking_id    INT IDENTITY(1,1) PRIMARY KEY,
    customer_id   INT NOT NULL,
    showtime_id   INT NOT NULL,
    booking_date  DATETIME2 NOT NULL,
    status        NVARCHAR(20) NOT NULL
);

CREATE TABLE Tickets (
    ticket_id    INT IDENTITY(1,1) PRIMARY KEY,
    booking_id   INT NOT NULL,
    showtime_id  INT NOT NULL,
    seat_id      INT NOT NULL,
    price        DECIMAL(10,2) NOT NULL
);

CREATE TABLE Payments (
    payment_id    INT IDENTITY(1,1) PRIMARY KEY,
    booking_id    INT NOT NULL,
    amount        DECIMAL(10,2) NOT NULL,
    method        NVARCHAR(20) NOT NULL,
    payment_date  DATETIME2 NOT NULL,
    status        NVARCHAR(20) NOT NULL
);
GO
