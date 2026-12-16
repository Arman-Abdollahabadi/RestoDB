-- First create database
-- I name it resto
create schema resto;
use resto;

-- start to create the tables
CREATE TABLE Customers(
customer_id INT AUTO_INCREMENT PRIMARY KEY,
first_name VARCHAR(50)  NOT NULL,
last_name VARCHAR(50)  NOT NULL,
email VARCHAR(100) UNIQUE,
phone VARCHAR(20),
registration_date DATE
);

CREATE TABLE Staff (
staff_id INT AUTO_INCREMENT PRIMARY KEY,
first_name VARCHAR(50) NOT NULL,
last_name VARCHAR(50) NOT NULL,
role ENUM('Manager','Waiter','Chef','Bartender') NOT NULL,
hire_date DATE NOT NULL,
manager_id INT,
FOREIGN KEY (manager_id) REFERENCES Staff(staff_id)
);

CREATE TABLE Dining_Tables (
table_id INT AUTO_INCREMENT PRIMARY KEY,
table_number INT NOT NULL UNIQUE,
capacity  INT NOT NULL,
area ENUM('Indoor','Terrace','Bar') NOT NULL DEFAULT 'Indoor'
);

CREATE TABLE Menu_Categories (
category_id INT AUTO_INCREMENT PRIMARY KEY,
category_name VARCHAR(50) NOT NULL UNIQUE,
description VARCHAR(255)
);

CREATE TABLE Menu_Items (
item_id INT AUTO_INCREMENT PRIMARY KEY,
item_name VARCHAR(100) NOT NULL UNIQUE,
category_id INT NOT NULL,
price DECIMAL(8,2) NOT NULL,
portions_available INT NOT NULL DEFAULT 0,
is_active BOOLEAN NOT NULL DEFAULT TRUE,
FOREIGN KEY (category_id) REFERENCES Menu_Categories(category_id)
);

CREATE TABLE Orders (
order_id INT AUTO_INCREMENT PRIMARY KEY,
table_id INT NOT NULL,
staff_id INT NOT NULL,
customer_id INT,
order_datetime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
status ENUM('Open','Served','Paid','Cancelled') NOT NULL DEFAULT 'Open',
total_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
FOREIGN KEY (table_id) REFERENCES Dining_Tables(table_id),
FOREIGN KEY (staff_id) REFERENCES Staff(staff_id),
FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

-- Junction table between Orders and menu_items
CREATE TABLE Order_Items (
order_id INT NOT NULL,
item_id INT NOT NULL,
quantity INT NOT NULL,
unit_price DECIMAL(8,2) NOT NULL,
PRIMARY key (order_id, item_id),
FOREIGN key (order_id) REFERENCES Orders(order_id),
FOREIGN key (item_id) REFERENCES Menu_Items(item_id)
);

CREATE TABLE Payments (
payment_id INT AUTO_INCREMENT PRIMARY KEY,
order_id INT NOT NULL UNIQUE,
amount DECIMAL(10,2) NOT NULL,
tip DECIMAL(8,2) NOT NULL DEFAULT 0,
method ENUM('Cash','Card') NOT NULL,
paid_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);

CREATE TABLE Order_Log (
log_id INT AUTO_INCREMENT PRIMARY KEY,
order_id INT NOT NULL,
old_status VARCHAR(20),
new_status VARCHAR(20),
logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Trigger 1: automatically records every change order's status in Order_Log
DELIMITER //
CREATE TRIGGER trg_log_status_change
AFTER UPDATE ON Orders
FOR EACH ROW
BEGIN
    IF NEW.status <> OLD.status THEN
        INSERT INTO Order_Log (order_id, old_status, new_status)
        VALUES (NEW.order_id, OLD.status, NEW.status);
    END IF;
end //
DELIMITER ;

-- Inserting data to tables
INSERT INTO Customers (first_name, last_name, email, phone, registration_date) 
VALUES
('Lena',    'Schmidt',  'lena.schmidt@gmail.com',   '+49 151 1111111', '2026-09-03'),
('Jonas',   'Müller',   'jonas.mueller@web.de',     '+49 152 2222222', '2026-09-10'),
('Sara',    'Ahmadi',   'sara.ahmadi@gmail.com',    '+49 160 3333333', '2026-09-21'),
('Tom',     'Becker',   'tom.becker@gmx.de',        '+49 170 4444444', '2026-10-02'),
('Mia',     'Wagner',   'mia.wagner@gmail.com',     '+49 171 5555555', '2026-10-11'),
('Lukas',   'Hoffmann', 'lukas.hoffmann@web.de',    NULL,              '2026-10-15'),
('Emma',    'Fischer',  'emma.fischer@outlook.com', '+49 176 7777777', '2026-10-28'),
('Noah',    'Weber',    'noah.weber@gmail.com',     '+49 157 8888888', '2026-11-05'),
('Hannah',  'Klein',    'hannah.klein@gmx.de',      '+49 159 9999999', '2026-11-12'),
('Ali',     'Karimi',   'ali.karimi@gmail.com',     '+49 162 1010101', '2026-11-19'),
('Sophie',  'Wolf',     'sophie.wolf@web.de',       '+49 163 1212121', '2026-11-26'),
('Felix',   'Schulz',   'felix.schulz@gmail.com',   '+49 173 1313131', '2026-12-01');

INSERT INTO Staff (first_name, last_name, role, hire_date, manager_id)
VALUES
('Arman',   'La',     'Manager',   '2022-03-01', NULL),
('Sobhan','Bahmani',  'Waiter',    '2023-05-15', 1),
('Laura',  'Zimmer',  'Waiter',    '2024-02-01', 1),
('David',  'Krigen',  'Waiter',    '2024-08-20', 1),
('Julia',  'Hartmann','Waiter',    '2025-04-10', 1),
('Marco',  'Rossi',   'Chef',      '2022-06-01', 1),
('Kemal',  'Yilmaz',  'Chef',      '2023-11-01', 1),
('Nina',   'Lange',   'Bartender', '2024-06-15', 1);

INSERT INTO Dining_Tables (table_number, capacity, area)
VALUES
(1, 2, 'Indoor'), (2, 4, 'Indoor'), (3, 4, 'Indoor'), (4, 6, 'Indoor'),
(5, 2, 'Terrace'), (6, 4, 'Terrace'), (7, 6, 'Terrace'),
(8, 2, 'Bar'), (9, 8, 'Indoor'), (10, 4, 'Terrace');

INSERT INTO Menu_Categories (category_name, description)
VALUES
('Starters',         'Small dishes served before the main course'),
('Main Courses',     'Main dishes: meat, fish and vegetarian'),
('Desserts',         'Sweet dishes served after the main course'),
('Soft Drinks',      'Non-alcoholic beverages'),
('Alcoholic Drinks', 'Beer, wine and cocktails'),
('Kids Menu',        'Smaller portions for children');

-- 1 = Starter, 2= main course, 3 = Dessert, Soft drinks = 4, Alcoholic drinks = 5, Kids menu = 6
INSERT INTO Menu_Items (item_name, category_id, price, portions_available, is_active) VALUES
('Halim',            1,  7.50,  60, TRUE),   -- 1
('Tomato Soup',           1,  6.90,  50, TRUE),   -- 2
('Caesar Salad',          1,  9.50,  40, TRUE),   -- 3
('Gheyme',      2, 21.90,  40, TRUE),   -- 4
('Beef Burger',           2, 16.50,  50, TRUE),   -- 5
('Zereshk Polo',      2, 17.80,  35, TRUE),   -- 6
('Salmon',        2, 23.50,  30, TRUE),   -- 7
('Spaghetti',   2, 14.90,  45, TRUE),   -- 8
('Apple pie',         3,  7.20,  30, TRUE),   -- 9
('Chocolate Cake',   3,  8.50,  25, TRUE),   -- 10
('Tiramisu',              3,  7.90,   3, TRUE),   -- 11
('Mineral Water',         4,  3.50, 200, TRUE),   -- 12
('Cola',                  4,  3.90, 150, TRUE),   -- 13
('Fresh Orange Juice',    4,  4.80,  80, TRUE),   -- 14
('Berliner Pilsner',      5,  4.60, 150, TRUE),   -- 15
('House Red Wine',        5,  6.50, 100, TRUE),   -- 16
('Aperol Spritz',         5,  8.90,  80, TRUE),   -- 17
('Lobster Bisque',        1, 14.50,  20, TRUE),   -- 18
('Pumpkin Soup',          1,  6.50,   0, FALSE);  -- 19

INSERT INTO Orders (table_id, staff_id, customer_id, order_datetime, status, total_amount)
VALUES
(1, 2, 1, '2026-11-20 12:15:00', 'Paid', 36.40),   -- order 1
(3, 3, NULL, '2026-11-20 13:05:00', 'Paid', 40.80),   -- order 2
(5, 2, 2, '2026-11-20 19:30:00', 'Paid', 54.50),   -- order 3
(2, 4, 3, '2026-11-21 18:45:00', 'Paid', 85.80),   -- order 4
(7, 5, NULL, '2026-11-21 20:10:00', 'Paid', 25.70),   -- order 5
(4, 3, 4, '2026-11-22 12:40:00', 'Paid', 39.40),   -- order 6
(6, 2, 5, '2026-11-22 19:15:00', 'Paid', 82.00),   -- order 7
(8, 4, NULL, '2026-11-27 21:00:00', 'Paid', 71.80),   -- order 8
(1, 5, 6, '2026-11-28 13:20:00', 'Paid', 25.30),   -- order 9
(9, 3, 7, '2026-11-28 19:50:00', 'Paid', 100.90),   -- order 10
(2, 2, 1, '2026-11-29 18:30:00', 'Paid', 67.40),   -- order 11
(3, 4, 8, '2026-12-04 12:10:00', 'Paid', 22.60),   -- order 12
(5, 5, NULL, '2026-12-04 20:30:00', 'Paid', 50.80),   -- order 13
(6, 3, 9, '2026-12-05 19:00:00', 'Paid', 71.50),   -- order 14
(7, 2, 10, '2026-12-05 19:45:00', 'Paid', 91.30),   -- order 15
(4, 4, 2, '2026-12-06 13:30:00', 'Paid', 51.40),   -- order 16
(8, 5, NULL, '2026-12-11 20:15:00', 'Paid', 93.60),   -- order 17
(1, 3, 3, '2026-12-12 18:50:00', 'Paid', 52.70),   -- order 18
(9, 2, 11, '2026-12-12 20:05:00', 'Paid', 87.20),   -- order 19
(2, 4, 1, '2026-12-13 12:30:00', 'Cancelled', 50.80),   -- order 20
(3, 5, 5, '2026-12-13 19:10:00', 'Served', 53.70),   -- order 21
(5, 3, NULL, '2026-12-13 20:40:00', 'Open', 21.10);   -- order 22

INSERT INTO Order_Items (order_id, item_id, quantity, unit_price) VALUES
(1, 1, 1, 7.50), (1, 4, 1, 21.90), (1, 12, 2, 3.50),
(2, 5, 2, 16.50), (2, 13, 2, 3.90),
(3, 3, 1, 9.50), (3, 7, 1, 23.50), (3, 16, 2, 6.50), (3, 10, 1, 8.50),
(4, 2, 2, 6.90), (4, 4, 2, 21.90), (4, 15, 3, 4.60), (4, 9, 2, 7.20),
(5, 5, 1, 16.50), (5, 15, 2, 4.60),
(6, 8, 2, 14.90), (6, 14, 2, 4.80),
(7, 1, 2, 7.50), (7, 6, 1, 17.80), (7, 7, 1, 23.50), (7, 17, 2, 8.90), (7, 11, 1, 7.90),
(8, 5, 3, 16.50), (8, 15, 4, 4.60), (8, 13, 1, 3.90),
(9, 2, 1, 6.90), (9, 8, 1, 14.90), (9, 12, 1, 3.50),
(10, 3, 2, 9.50), (10, 4, 1, 21.90), (10, 7, 1, 23.50), (10, 16, 3, 6.50), (10, 10, 2, 8.50),
(11, 4, 2, 21.90), (11, 15, 2, 4.60), (11, 9, 2, 7.20),
(12, 6, 1, 17.80), (12, 14, 1, 4.80),
(13, 5, 2, 16.50), (13, 17, 2, 8.90),
(14, 1, 1, 7.50), (14, 4, 2, 21.90), (14, 16, 2, 6.50), (14, 9, 1, 7.20),
(15, 3, 1, 9.50), (15, 7, 2, 23.50), (15, 17, 2, 8.90), (15, 10, 2, 8.50),
(16, 8, 2, 14.90), (16, 13, 2, 3.90), (16, 2, 2, 6.90),
(17, 5, 4, 16.50), (17, 15, 6, 4.60),
(18, 4, 1, 21.90), (18, 6, 1, 17.80), (18, 16, 2, 6.50),
(19, 1, 2, 7.50), (19, 7, 1, 23.50), (19, 5, 1, 16.50), (19, 17, 2, 8.90), (19, 9, 2, 7.20),
(20, 4, 2, 21.90), (20, 12, 2, 3.50),
(21, 6, 2, 17.80), (21, 14, 2, 4.80), (21, 10, 1, 8.50),
(22, 5, 1, 16.50), (22, 15, 1, 4.60);

INSERT INTO Payments (order_id, amount, tip, method, paid_at) VALUES
(1, 36.40, 3.00, 'Card', '2026-11-20 13:25:00'),
(2, 40.80, 2.00, 'Cash', '2026-11-20 14:15:00'),
(3, 54.50, 6.00, 'Card', '2026-11-20 20:40:00'),
(4, 85.80, 8.00, 'Card', '2026-11-21 19:55:00'),
(5, 25.70, 0.00, 'Cash', '2026-11-21 21:20:00'),
(6, 39.40, 4.00, 'Card', '2026-11-22 13:50:00'),
(7, 82.00, 10.00, 'Card', '2026-11-22 20:25:00'),
(8, 71.80, 5.00, 'Cash', '2026-11-27 22:10:00'),
(9, 25.30, 2.50, 'Card', '2026-11-28 14:30:00'),
(10, 100.90, 12.00, 'Card', '2026-11-28 21:00:00'),
(11, 67.40, 5.00, 'Card', '2026-11-29 19:40:00'),
(12, 22.60, 1.50, 'Cash', '2026-12-04 13:20:00'),
(13, 50.80, 3.00, 'Card', '2026-12-04 21:40:00'),
(14, 71.50, 7.00, 'Card', '2026-12-05 20:10:00'),
(15, 91.30, 9.00, 'Card', '2026-12-05 20:55:00'),
(16, 51.40, 4.00, 'Cash', '2026-12-06 14:40:00'),
(17, 93.60, 0.00, 'Cash', '2026-12-11 21:25:00'),
(18, 52.70, 5.00, 'Card', '2026-12-12 20:00:00'),
(19, 87.20, 10.00, 'Card', '2026-12-12 21:15:00');