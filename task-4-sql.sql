CREATE TABLE Client (
    client_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(30),
    birth_date DATE NOT NULL
);

CREATE TABLE Hotel (
    hotel_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    stars_rating INT,
    source_type VARCHAR(100) NOT NULL
);

CREATE TABLE Room (
    room_id SERIAL PRIMARY KEY,
    hotel_id INT REFERENCES Hotel(hotel_id),
    room_type VARCHAR(100) NOT NULL,
    price_per_night DECIMAL(10, 2) NOT NULL,
    quota_count INT DEFAULT 0
);

CREATE TABLE Booking (
    booking_id SERIAL PRIMARY KEY,
    client_id INT REFERENCES Client(client_id),
    room_id INT REFERENCES Room(room_id),
    check_in_date DATE NOT NULL,
    check_out_date DATE NOT NULL,
    booking_type VARCHAR(100) NOT NULL,
    status VARCHAR(100) NOT NULL,
    total_price DECIMAL(10, 2) NOT NULL
);
INSERT INTO Client (full_name, email, phone, birth_date) VALUES
('Иванов Иван Иванович', 'ivanov@mail.ru', '+79001112233', '1990-05-15'),
('Смирнова Анна Сергеевна', 'anna.sm@yandex.ru', '+79002223344', '1995-08-20'),
('Петров Алексей Дмитриевич', 'petrov@gmail.com', '+79003334455', '1988-11-02'),
('Козлова Елена Викторовна', 'kozlova@mail.ru', '+79004445566', '2001-03-10');

INSERT INTO Hotel (name, city, stars_rating, source_type) VALUES
('Rixos Premium Belek', 'Анталья', 5, 'Собственная квота'),
('Сочи Парк Отель', 'Сочи', 3, 'Собственная квота'),
('Atlantis The Palm', 'Дубай', 5, 'Партнер');

INSERT INTO Room (hotel_id, room_type, price_per_night, quota_count) VALUES
(1, 'Deluxe Garden View', 25000.00, 10),
(1, 'Family Suite', 45000.00, 4),
(2, 'Стандарт двухместный', 6500.00, 25),
(3, 'Ocean King Room', 55000.00, 0);

INSERT INTO Booking (client_id, room_id, check_in_date, check_out_date, booking_type, status, total_price) VALUES
(1, 1, '2026-06-01', '2026-06-08', 'Пакетный тур', 'Оплачено', 175000.00),
(2, 3, '2026-07-10', '2026-07-15', 'Наземное обслуживание', 'Оплачено', 32500.00),
(1, 4, '2026-09-01', '2026-09-06', 'Пакетный тур', 'Ожидает оплаты', 275000.00),
(3, 2, '2026-06-15', '2026-06-22', 'Пакетный тур', 'Оплачено', 315000.00),
(4, 3, '2026-08-01', '2026-08-05', 'Наземное обслуживание', 'Отменено', 26000.00);



SELECT 
    COUNT(booking_id) AS paid_bookings_count,
    SUM(total_price) AS total_revenue,
    ROUND(AVG(total_price), 2) AS average_check
FROM Booking
WHERE status = 'Оплачено';


SELECT 
    c.full_name AS client_name,
    h.name AS hotel_name,
    h.source_type,
    r.room_type,
    b.check_in_date,
    b.total_price,
    b.status
FROM Booking b
JOIN Client c ON b.client_id = c.client_id
JOIN Room r ON b.room_id = r.room_id
JOIN Hotel h ON r.hotel_id = h.hotel_id;


SELECT 
    h.source_type,
    COUNT(b.booking_id) AS bookings_count,
    SUM(b.total_price) AS revenue_by_source
FROM Booking b
JOIN Room r ON b.room_id = r.room_id
JOIN Hotel h ON r.hotel_id = h.hotel_id
WHERE b.status = 'Оплачено'
GROUP BY h.source_type;


SELECT full_name, email, phone
FROM Client
WHERE client_id IN (
    SELECT client_id 
    FROM Booking 
    WHERE total_price > (SELECT AVG(total_price) FROM Booking)
);


SELECT 
    booking_id,
    booking_type,
    total_price,
    CASE 
        WHEN total_price < 50000 THEN 'Бюджетный сегмент'
        WHEN total_price BETWEEN 50000 AND 200000 THEN 'Средний сегмент'
        ELSE 'VIP-сегмент'
    END AS price_category
FROM Booking;