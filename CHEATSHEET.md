---
tags: [mysql, sql, database, cheatsheet]
---

# MySQL Cheat Sheet

## Connect & CLI

```bash
mysql -u root -p                     # local login (prompts for password)
mysql -u user -p -h 10.0.0.5 -P 3306 # remote host/port
mysql -u user -p dbname < file.sql   # run a script
sudo systemctl status mysql          # service status (mariadb on some distros)
```

Inside the client:

| Command | Does |
|---|---|
| `\s` or `STATUS;` | Connection/server info |
| `\G` (instead of `;`) | Vertical output, good for wide rows |
| `\c` | Cancel current statement |
| `SOURCE file.sql;` | Run a script |
| `exit` / `\q` | Quit |

## Databases

```sql
SHOW DATABASES;
CREATE DATABASE shop CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE shop;
SELECT DATABASE();          -- which DB am I in?
DROP DATABASE shop;         -- ⚠️ no undo
```

## Tables

```sql
SHOW TABLES;
DESCRIBE customers;               -- or: SHOW COLUMNS FROM customers;
SHOW CREATE TABLE customers\G     -- full DDL

CREATE TABLE customers (
  id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  email      VARCHAR(255) NOT NULL UNIQUE,
  name       VARCHAR(100) NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE orders (
  id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  customer_id INT UNSIGNED NOT NULL,
  total       DECIMAL(10,2) NOT NULL,
  status      ENUM('new','paid','shipped') DEFAULT 'new',
  FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
);

ALTER TABLE customers ADD COLUMN phone VARCHAR(20) AFTER name;
ALTER TABLE customers MODIFY COLUMN phone VARCHAR(30);
ALTER TABLE customers RENAME COLUMN phone TO mobile;
ALTER TABLE customers DROP COLUMN mobile;
RENAME TABLE customers TO clients;
TRUNCATE TABLE orders;   -- empty table, reset AUTO_INCREMENT
DROP TABLE orders;
```

## Common Data Types

| Type | Use for |
|---|---|
| `INT`, `BIGINT`, `TINYINT` | Whole numbers (`UNSIGNED` = no negatives) |
| `DECIMAL(p,s)` | Money / exact values |
| `FLOAT`, `DOUBLE` | Approximate numbers |
| `VARCHAR(n)` | Variable text up to n chars |
| `TEXT` | Long text |
| `CHAR(n)` | Fixed-length text |
| `DATE`, `DATETIME`, `TIMESTAMP` | Dates/times |
| `BOOLEAN` | Alias for `TINYINT(1)` |
| `ENUM('a','b')` | One of a fixed set |
| `JSON` | JSON documents |

## CRUD

```sql
-- Create
INSERT INTO customers (email, name) VALUES ('a@x.se', 'Anna');
INSERT INTO customers (email, name) VALUES ('b@x.se','Bo'), ('c@x.se','Cia');

-- Read
SELECT * FROM customers;
SELECT name, email FROM customers WHERE id = 1;

-- Update  ⚠️ always use WHERE
UPDATE customers SET name = 'Anna K' WHERE id = 1;

-- Delete  ⚠️ always use WHERE
DELETE FROM customers WHERE id = 3;

-- Upsert
INSERT INTO customers (email, name) VALUES ('a@x.se', 'Anna')
ON DUPLICATE KEY UPDATE name = VALUES(name);
```

## Filtering & Sorting

```sql
SELECT * FROM orders
WHERE total > 100
  AND status IN ('paid', 'shipped')
  AND created_at BETWEEN '2026-01-01' AND '2026-12-31'
ORDER BY total DESC
LIMIT 10 OFFSET 20;

WHERE name LIKE 'A%'        -- starts with A (% = any, _ = one char)
WHERE phone IS NULL         -- never "= NULL"
WHERE NOT status = 'new'
SELECT DISTINCT status FROM orders;
SELECT name AS customer_name FROM customers;   -- alias
```

## Aggregates & Grouping

```sql
SELECT COUNT(*), SUM(total), AVG(total), MIN(total), MAX(total) FROM orders;

SELECT customer_id, COUNT(*) AS n, SUM(total) AS spent
FROM orders
GROUP BY customer_id
HAVING spent > 500          -- filter AFTER grouping (WHERE = before)
ORDER BY spent DESC;
```

**Clause order:** `SELECT → FROM → JOIN → WHERE → GROUP BY → HAVING → ORDER BY → LIMIT`

## Joins

```sql
-- Only matching rows in both
SELECT c.name, o.total
FROM customers c
INNER JOIN orders o ON o.customer_id = c.id;

-- All customers, even with no orders (NULLs on right side)
SELECT c.name, o.total
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id;

-- Customers with NO orders
SELECT c.name FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id
WHERE o.id IS NULL;
```

| Join | Returns |
|---|---|
| `INNER JOIN` | Rows matching in both |
| `LEFT JOIN` | All left + matches from right |
| `RIGHT JOIN` | All right + matches from left |
| `CROSS JOIN` | Every combination |
| FULL OUTER | ❌ Not in MySQL — `LEFT JOIN … UNION … RIGHT JOIN` |

## Subqueries & CTEs

```sql
SELECT name FROM customers
WHERE id IN (SELECT customer_id FROM orders WHERE total > 1000);

WITH big_spenders AS (
  SELECT customer_id, SUM(total) AS spent
  FROM orders GROUP BY customer_id HAVING spent > 1000
)
SELECT c.name, b.spent
FROM big_spenders b JOIN customers c ON c.id = b.customer_id;
```

## Useful Functions

| Function | Example |
|---|---|
| `CONCAT(a, b)` | `CONCAT(first, ' ', last)` |
| `UPPER()` / `LOWER()` | `LOWER(email)` |
| `LENGTH()` / `CHAR_LENGTH()` | Bytes / characters |
| `SUBSTRING(s, pos, len)` | `SUBSTRING(name, 1, 3)` |
| `TRIM()` | Strip whitespace |
| `IFNULL(x, alt)` / `COALESCE(...)` | Default for NULL |
| `ROUND(x, d)` | `ROUND(total, 2)` |
| `NOW()` / `CURDATE()` | Current datetime / date |
| `DATE_FORMAT(d, fmt)` | `DATE_FORMAT(created_at, '%Y-%m')` |
| `DATEDIFF(a, b)` | Days between |
| `DATE_ADD(d, INTERVAL 7 DAY)` | Date math |
| `CASE WHEN … THEN … ELSE … END` | Conditional value |

## Indexes

```sql
SHOW INDEX FROM orders;
CREATE INDEX idx_orders_status ON orders(status);
CREATE UNIQUE INDEX idx_email ON customers(email);
DROP INDEX idx_orders_status ON orders;
EXPLAIN SELECT * FROM orders WHERE status = 'paid';   -- is the index used?
```

## Transactions

```sql
START TRANSACTION;
UPDATE accounts SET balance = balance - 100 WHERE id = 1;
UPDATE accounts SET balance = balance + 100 WHERE id = 2;
COMMIT;      -- or ROLLBACK; to undo
```
InnoDB only. DDL (`CREATE`, `ALTER`, `DROP`) auto-commits.

## Views

```sql
CREATE VIEW paid_orders AS
  SELECT * FROM orders WHERE status = 'paid';
SELECT * FROM paid_orders;
DROP VIEW paid_orders;
```

## Users & Privileges

```sql
SELECT user, host FROM mysql.user;
CREATE USER 'app'@'%' IDENTIFIED BY 'S3cret!';         -- % = any host
CREATE USER 'app'@'192.168.1.%' IDENTIFIED BY 'S3cret!'; -- subnet only
GRANT SELECT, INSERT, UPDATE, DELETE ON shop.* TO 'app'@'%';
GRANT ALL PRIVILEGES ON shop.* TO 'admin'@'localhost';
SHOW GRANTS FOR 'app'@'%';
REVOKE DELETE ON shop.* FROM 'app'@'%';
ALTER USER 'app'@'%' IDENTIFIED BY 'NewPass!';
DROP USER 'app'@'%';
FLUSH PRIVILEGES;   -- only needed after editing grant tables directly
```

> Remote access also needs `bind-address = 0.0.0.0` in `/etc/mysql/mysql.conf.d/mysqld.cnf` (path varies) and port **3306/tcp** open in the firewall.

## Backup & Restore

```bash
mysqldump -u root -p shop > shop.sql                    # one DB
mysqldump -u root -p --all-databases > all.sql          # everything
mysqldump -u root -p --single-transaction shop > shop.sql  # consistent InnoDB dump, no locks
mysqldump -u root -p shop customers > customers.sql     # one table
mysql -u root -p shop < shop.sql                        # restore (DB must exist)
```

## Server Info & Troubleshooting

```sql
SELECT VERSION();
SHOW PROCESSLIST;                 -- running queries
KILL 123;                         -- kill a query by Id
SHOW VARIABLES LIKE 'port';
SHOW VARIABLES LIKE 'bind_address';
SHOW STATUS LIKE 'Threads_connected';
SHOW ENGINE INNODB STATUS\G
```

```bash
sudo journalctl -u mysql -f           # live logs (systemd)
sudo ss -tlnp | grep 3306             # is it listening?
```

## Gotchas

- `NULL` never equals anything — use `IS NULL` / `IS NOT NULL`.
- `UPDATE`/`DELETE` without `WHERE` hits every row. Run it as a `SELECT` first.
- Use `utf8mb4`, not `utf8` (MySQL's `utf8` is 3-byte and can't store emoji).
- Single quotes for strings `'text'`; backticks for identifiers `` `order` `` (reserved words).
- `WHERE` filters rows, `HAVING` filters groups.
- `COUNT(*)` counts rows; `COUNT(col)` skips NULLs.
