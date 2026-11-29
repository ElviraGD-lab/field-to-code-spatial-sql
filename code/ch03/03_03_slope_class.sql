-- From Field to Code: Spatial SQL from Scratch
-- Chapter 3. Asking the table
-- Lesson 3.3. Which towers stand on a steep slope: CASE.
--
-- Needs the table towers loaded in chapter 2 (code/ch02_towers.sql).
-- Run from the Terminal, in the folder of the repository:
--   Mac:     psql -d spatial_sql -f code/ch03/03_03_slope_class.sql
--   Windows: psql -U postgres -d spatial_sql -f code/ch03/03_03_slope_class.sql
--   Linux:   sudo -u postgres psql -d spatial_sql -f code/ch03/03_03_slope_class.sql
-- The queries only read the table; the script can be run any number of times.

\set ON_ERROR_STOP on
\pset pager off

-- Step 1. Three towers, three classes (N03 steep, N06 medium, C01 gentle)
SELECT label, slope_deg,
       CASE
           WHEN slope_deg < 10 THEN 'gentle'
           WHEN slope_deg < 20 THEN 'medium'
           ELSE 'steep'
       END AS slope_class
FROM towers
WHERE label IN ('C01', 'N06', 'N03');

-- Step 2. All towers with their class (33 rows, 3 of them steep)
SELECT label, slope_deg,
       CASE
           WHEN slope_deg < 10 THEN 'gentle'
           WHEN slope_deg < 20 THEN 'medium'
           ELSE 'steep'
       END AS slope_class
FROM towers;

-- Step 3. Only the steep ones (3 rows: N03, S04, S05)
SELECT label, slope_deg,
       CASE
           WHEN slope_deg < 10 THEN 'gentle'
           WHEN slope_deg < 20 THEN 'medium'
           ELSE 'steep'
       END AS slope_class
FROM towers
WHERE slope_deg >= 20;

-- Check a second way: count the same towers (3)
SELECT count(*) FROM towers WHERE slope_deg >= 20;
