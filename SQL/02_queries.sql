use resto;

show tables;

-- sort the menu by price in asc and desc with order by
select item_name , price  from menu_items
order by price asc;

-- check which main course cost more than 15. 
select * from menu_items
where
category_id = 2 and price > 15;

-- Show customers who has gmail account
select * from customers
where
email like '%@gmail.com';

-- Show customers (fname, lname, phone) who did not give a phone number
select first_name, last_name , phone  from customers
where
phone is null;

-- Show tables in Terrace with their capacity
select table_number, capacity   from dining_tables
where 
area = 'Terrace';

-- example of insert, update, delete and item on table
-- first insert: a new customer registers
INSERT INTO Customers (first_name, last_name, email, phone, registration_date)
VALUES ('Arman', 'Test', 'arman.test@gmail.com', '+49 170 0000000', '2026-12-15');

SELECT * FROM Customers WHERE first_name = 'Arman';

-- then update: Arman changes his email
UPDATE Customers
SET email = 'arman.new@gmail.com'
WHERE email = 'arman.test@gmail.com';

SELECT * FROM Customers WHERE first_name = 'Arman';

-- then selete: Arman deletes his account
DELETE FROM Customers
WHERE 
email = 'arman.new@gmail.com';

-- update: all drinks gettin 5% increase in price
select * from menu_items
where
category_id in (4, 5);

update menu_items
set price = ROUND(price *1.05, 2)
where category_id in (4, 5);

-- delete:Error 1 referential integrity ! foreign key protect the data from deleting
-- delete from menu_categories
-- where category_id = 2;

-- update:Error 2 Duplicate entry
select * from customers;

-- update customers
-- set email = 'ali.karimi@gmail.com'
-- where customer_id = 2;

-- update: update two columns once
update customers
set email = 'lena.schmidt@gmail.com', phone = '+49 151 1188888'
where customer_id = 1;


select * from menu_items;

update menu_items
set portions_available = 0
where item_name = 'Tiramisu';

-- aggregations
select * from payments;

select count(*) from payments;

select max(amount) from payments;

select sum(tip) from payments;

select count(*) as total_paid,
		max(amount) as biggest_bill,
		sum(amount) as revenue,
		sum(tip) as total_tip
from payments;

-- how many payments per methods and how much revenue. cash, card
SELECT method, COUNT(*) AS payments, SUM(amount) AS revenue
FROM Payments
GROUP BY method;

-- show waiters with more than 5 orders
SELECT staff_id,  COUNT(*) AS orders_taken
FROM Orders
GROUP BY staff_id
HAVING COUNT(*) > 5;

-- how many items in each category
select category_id ,count(*) as items  from menu_items
group by category_id;

-- JOIN
-- inner join: category name instead of the number
SELECT mc.category_name, COUNT(*) AS items
FROM Menu_Items m
INNER JOIN Menu_Categories mc ON mc.category_id = m.category_id
GROUP BY mc.category_name;

-- left join: include categories with 0 items (Kids Menu)
SELECT mc.category_name, COUNT(m.item_id) AS items
FROM Menu_Categories mc
LEFT JOIN Menu_Items m ON m.category_id = mc.category_id
GROUP BY mc.category_name;

-- join 3 tables: what did order 7 contain?
SELECT o.order_id, m.item_name, oi.quantity, oi.unit_price
FROM Orders o
JOIN Order_Items oi ON oi.order_id = o.order_id
JOIN Menu_Items m   ON m.item_id   = oi.item_id
WHERE o.order_id = 7;

-- right join: which orders have not been paid yet?
SELECT o.order_id, o.status, o.total_amount
FROM Payments p
RIGHT JOIN Orders o ON o.order_id = p.order_id
WHERE p.payment_id IS null;

-- full join: all categories with all items
SELECT mc.category_name, m.item_name
FROM Menu_Categories mc
LEFT JOIN Menu_Items m ON m.category_id = mc.category_id
UNION
SELECT mc.category_name, m.item_name
FROM Menu_Categories mc
RIGHT JOIN Menu_Items m ON m.category_id = mc.category_id;

-- self join: each employee and their manager
SELECT e.first_name AS employee, e.role, b.first_name AS manager
FROM Staff e
LEFT JOIN Staff b ON b.staff_id = e.manager_id;

-- Show only Sobhan's orders
SELECT o.order_id, s.first_name AS waiter
FROM Orders o
INNER JOIN Staff s ON s.staff_id = o.staff_id
where s.first_name = 'Sobhan';

-- classify each bill as low, medium, high
SELECT order_id, total_amount,
CASE
WHEN total_amount < 40 THEN 'LOW'
WHEN total_amount < 80 THEN 'MEDIUM'
ELSE 'HIGH'	END AS bill_size
FROM Orders;

-- using index
CREATE INDEX idx_order_datetime ON Orders (order_datetime);

SELECT * FROM Orders
WHERE order_datetime BETWEEN '2026-12-01' AND '2026-12-31';

-- not exists: customers who never ordered
SELECT *
FROM Customers c
WHERE NOT EXISTS (SELECT 1 FROM Orders o WHERE o.customer_id = c.customer_id);

-- PROCEDURE: all orders of a customer by first name
DELIMITER //
CREATE PROCEDURE getOrdersByCustomerName (IN p_name VARCHAR(50))
BEGIN
    SELECT c.first_name, c.last_name, o.*
    FROM Orders o
    JOIN Customers c ON o.customer_id = c.customer_id
    WHERE c.first_name = p_name;
end //
DELIMITER ;

CALL getOrdersByCustomerName('Lena');

-- Test the trigger 1
SELECT order_id, status FROM Orders WHERE order_id = 22;

-- Change the status
UPDATE Orders SET status = 'cancelled' WHERE order_id = 22;


SELECT * FROM Order_Log;

-- to make the order_log empty
TRUNCATE TABLE Order_Log;
		