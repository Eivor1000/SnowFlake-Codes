-- Use environment
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE COMPUTE_WH;
USE SCHEMA MYDB.SCHEMA1;

--------------------------------------------------
-- 1️⃣ Create source table
--------------------------------------------------
CREATE OR REPLACE TABLE source_table1 (
    id INT,
    name VARCHAR,
    created_date DATE
);

--------------------------------------------------
-- 2️⃣ Insert initial records
--------------------------------------------------
INSERT INTO source_table1 VALUES
(1, 'Chaos',  '2023-12-11'),
(2, 'Genius', '2023-12-11');

--------------------------------------------------
-- 3️⃣ Create a standard stream
--------------------------------------------------
CREATE OR REPLACE STREAM standard_stream
ON TABLE source_table1;

--------------------------------------------------
-- 4️⃣ View base table
--------------------------------------------------
SELECT * FROM source_table1;

--------------------------------------------------
-- 5️⃣ Stream should be EMPTY initially
--------------------------------------------------
SELECT * FROM standard_stream;

--------------------------------------------------
-- 6️⃣ Insert new record
--------------------------------------------------
INSERT INTO source_table1 VALUES
(3, 'Johnny', '2023-12-11');

--------------------------------------------------
-- 7️⃣ Table after insert
--------------------------------------------------
SELECT * FROM source_table1;

--------------------------------------------------
-- 8️⃣ Stream captures the INSERT
--------------------------------------------------
SELECT * FROM standard_stream;

--------------------------------------------------
-- 9️⃣ Update a record
--------------------------------------------------
UPDATE source_table1
SET name = 'Mastermind'
WHERE id = 1;

--------------------------------------------------
-- 🔟 Stream captures UPDATE (as DELETE + INSERT)
--------------------------------------------------
SELECT * FROM standard_stream;

--------------------------------------------------
-- 1️⃣1️⃣ Delete a record
--------------------------------------------------
DELETE FROM source_table1
WHERE id = 2;

--------------------------------------------------
-- 1️⃣2️⃣ Table after delete
--------------------------------------------------
SELECT * FROM source_table1;

--------------------------------------------------
-- 1️⃣3️⃣ Stream captures DELETE
--------------------------------------------------
SELECT * FROM standard_stream;

--------------------------------------------------
-- 1️⃣4️⃣ Consume the stream (load into another table)
--------------------------------------------------
CREATE OR REPLACE TABLE target_table1 (
    id INT,
    name VARCHAR,
    created_date DATE
);

INSERT INTO target_table1
SELECT id, name, created_date
FROM standard_stream
WHERE METADATA$ACTION = 'INSERT';

--------------------------------------------------
-- 1️⃣5️⃣ Stream is now empty after consumption
--------------------------------------------------
SELECT * FROM standard_stream;

--------------------------------------------------
-- 1️⃣6️⃣ Final target table
--------------------------------------------------
SELECT * FROM target_table1;