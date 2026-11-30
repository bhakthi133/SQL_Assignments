/*

Q4 
Topic: Bulk Loading: COPY Command & Performance 

You need to load 10 million rows from a CSV file into PostgreSQL efficiently: 

(a) Write the COPY command to load orders_2024.csv (header row, comma-separated). 
Show both server-side COPY and client-side \copy versions and explain the difference. 

(b) Load only specific columns (customer_id, order_date, total_amount) from the CSV, skipping the rest. 

(c) List 5 best practices for bulk loading performance (e.g., disabling indexes, UNLOGGED tables, TRUNCATE before load). 

(d) After bulk loading, which maintenance commands should you run (ANALYZE, VACUUM, REINDEX) and in what order? Explain what each does. 

(e) Predict the result: -- orders table is empty before COPY -- orders_2024.csv contains 3 rows COPY orders FROM 
'/tmp/orders_2024.csv' CSV HEADER; SELECT COUNT(*), MAX(total_amount), MIN(total_amount) FROM orders; 

*/

--a 
/*(server side)*/
LOAD DATA INFILE "orders_2024.csv"
INTO table orders
feilds terminated by ','
enclosed by '"'
lines terminated by '\r\n'
IGNORE 1 ROWS;

*/client side*/
LOAD DATA LOCAL INFILE "orders_2024.csv"
INTO table orders
feilds terminated by ','
enclosed by '"'
lines terminated by '\r\n'
IGNORE 1 ROWS;

/*
INFILE-Server reads the file,Client reads the file,Server-side path	
LOCAL INFILE - Client-side path ,Subject to secure_file_priv restrictions,Requires LOCAL loading to be enabled*/

--b
LOAD DATA INFILE 'C:/path/orders_2024.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(order_id, customer_id, order_date, total_amount, status);

--c
/*
1. Disable indexes: Indexes need to be updated whenever records are inserted. Dropping secondary indexes before loading and 
   recreating them afterwards can improve performance for large loads.
2. Use bulk loading: Use LOAD DATA INFILE instead of inserting records one by one.
3. TRUNCATE before loading: If performing a full reload, use TRUNCATE TABLE to remove existing records quickly.
    TRUNCATE TABLE orders;
4. Load data in batches: Divide very large files into smaller batches when necessary.
5. Use transactions: For transactional tables such as InnoDB, transactions help control commits and rollbacks.
   Avoid committing every individual row.
*/

--d
/*
1. ANALYZE TABLE
ANALYZE TABLE orders;
Updates table statistics that MySQL uses to choose efficient query execution plans.\

2. OPTIMIZE TABLE
OPTIMIZE TABLE orders;
Reorganizes the table and indexes and can reclaim unused space. It is useful when substantial fragmentation or
space waste exists, but is not required after every load.

3. REBUILD INDEX
MySQL doesn't have a direct REINDEX command like PostgreSQL.
For InnoDB, one way to rebuild the table and its indexes is:
ALTER TABLE orders ENGINE = InnoDB;
*/

--e
/*
orders table is empty before COPY 
-- orders_2024.csv contains 3 rows 
COPY orders FROM '/tmp/orders_2024.csv' CSV HEADER; 
SELECT COUNT(*), MAX(total_amount), MIN(total_amount) FROM orders; 
COUNT(*)	MAX(total_amount)	MIN(total_amount)
3	         Highest amount	     Lowest amount
*/