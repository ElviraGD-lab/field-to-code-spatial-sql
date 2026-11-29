-- From Field to Code: Spatial SQL from Scratch
-- Chapter 3. Asking the table
-- Lesson 3.2. How high above sea level is the top of a tower: expressions, AS, round.
--
-- Needs the table towers loaded in chapter 2 (code/ch02_towers.sql).
-- Run from the Terminal, in the folder of the repository:
--   Mac:     psql -d spatial_sql -f code/ch03/03_02_top_height.sql
--   Windows: psql -U postgres -d spatial_sql -f code/ch03/03_02_top_height.sql
--   Linux:   sudo -u postgres psql -d spatial_sql -f code/ch03/03_02_top_height.sql
-- The queries only read the table; the script can be run any number of times.

\set ON_ERROR_STOP on
\pset pager off

-- Step 1. Add two columns in the answer (3 rows; header ?column?)
SELECT label, ground_z_m, height_m, ground_z_m + height_m
FROM towers
WHERE label IN ('N01', 'N06', 'A01');

-- Step 2. Name the result with AS (3 rows; N01 1152.75)
SELECT label, ground_z_m, height_m, ground_z_m + height_m AS top_z_m
FROM towers
WHERE label IN ('N01', 'N06', 'A01');

-- Step 3. Round to the metre (1153, 1218, 1455) and to 0.1 m (1152.8, 1218.2, 1454.6)
SELECT label, round(ground_z_m + height_m) AS top_z_m
FROM towers
WHERE label IN ('N01', 'N06', 'A01');

SELECT label, round(ground_z_m + height_m, 1) AS top_z_m
FROM towers
WHERE label IN ('N01', 'N06', 'A01');

-- Step 4. Filter on the computed value: repeat the expression in WHERE,
-- because the alias top_z_m does not exist yet when WHERE runs.
-- Expected: 3 rows, A01 1454.55, B01 1453.41, C01 1455.61
SELECT label, ground_z_m, height_m, ground_z_m + height_m AS top_z_m
FROM towers
WHERE ground_z_m + height_m > 1450;
