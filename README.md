# RestoDB: A Relational Database for Restaurant Order, Table & Billing Management

A MariaDB database for a restaurant. It manages customers, staff, dining tables, the menu, orders and payments.
It was built for the _Databases and Big Data_ module at Gisma University of Applied Sciences.

- **Video demonstration:** _add link_
- **Project report:** `RestoDB_Report.pdf`

## ERD

![ERD](ERD/RestoDB_ERD.drawio.png)

## Database design

| Table           | Purpose                        | Key design point                                             |
| --------------- | ------------------------------ | ------------------------------------------------------------ |
| Customers       | Registered guests              | `email` UNIQUE                                               |
| Staff           | Employees                      | Self-referencing FK `manager_id` (unary relationship)        |
| Dining_Tables   | Physical tables                | `table_number` UNIQUE, ENUM `area`                           |
| Menu_Categories | Starters, mains, desserts, ... | Separate table to reach 3NF                                  |
| Menu_Items      | Dishes and drinks              | FK to Menu_Categories (1:M)                                  |
| Orders          | One table visit                | 3 FKs. `customer_id` is NULL for walk-in guests.             |
| Order_Items     | Lines of an order              | Junction table (M:M) with composite PK `(order_id, item_id)` |
| Payments        | Bill payment and tip           | UNIQUE `order_id` gives a 1:1 relationship                   |
| Order_Log       | Status history                 | Filled automatically by a trigger                            |

## How to run

1. Open `sql/01_schema_and_data.sql` in DBeaver (or another MariaDB client) and run it as a script (Alt+X).
   It creates the database `resto`, all tables, the trigger and the sample data.
2. Open `sql/02_queries.sql` and run it (Alt+X), or run single queries with Ctrl+Enter.

Tested on Windows with MariaDB and DBeaver.

## Contents of the queries file

- SELECT with WHERE, ORDER BY, LIKE and IS NULL
- INSERT, UPDATE and DELETE, including referential-integrity and UNIQUE error demos
- Aggregations: COUNT, SUM, MAX, GROUP BY, HAVING
- JOINs: INNER, LEFT, RIGHT, FULL (with UNION), a 3-table join and a self join
- Subquery, NOT EXISTS, CASE, a VIEW, an INDEX, a stored procedure and the trigger test

## Repository structure

```
RestoDB/
├── README.md
├── RestoDB_Report.pdf
├── sql/
│   ├── 01_schema_and_data.sql
│   └── 02_queries.sql
├── ERD/
│   └── RestoDB_ERD.png
```
