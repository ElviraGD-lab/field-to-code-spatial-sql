-- Lesson 5.3. Saved answers and speed: views and indexes
-- The SQL of the lesson, in the lesson's order (built from the lesson text).

-- ===== Section 1

WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT count(*), sum(day_total), round(avg(day_total), 2)
FROM lena_days;

CREATE VIEW day_totals AS
SELECT incident_date, municipality, sum(incidents) AS day_total
FROM calls_112
GROUP BY incident_date, municipality;

SELECT count(*), sum(day_total)
FROM day_totals;

SELECT count(*), sum(day_total), round(avg(day_total), 2)
FROM day_totals
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';

-- ===== Section 2

BEGIN;

INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
VALUES ('2025-08-15', 'Lena', 'CAMPOMANES', 'Caída de árbol', 5);

SELECT count(*), sum(day_total)
FROM day_totals
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';

ROLLBACK;

SELECT count(*), sum(day_total)
FROM day_totals
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';

-- ===== Section 3

EXPLAIN (ANALYZE)
SELECT *
FROM day_totals
WHERE municipality = 'Lena';

-- ===== Section 4

CREATE MATERIALIZED VIEW day_totals_saved AS
SELECT *
FROM day_totals;

EXPLAIN (ANALYZE)
SELECT *
FROM day_totals_saved
WHERE municipality = 'Lena';

BEGIN;

INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
VALUES ('2025-08-15', 'Lena', 'CAMPOMANES', 'Caída de árbol', 5);

SELECT count(*), sum(day_total)
FROM day_totals_saved
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';

REFRESH MATERIALIZED VIEW day_totals_saved;

SELECT count(*), sum(day_total)
FROM day_totals_saved
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';

ROLLBACK;

SELECT count(*), sum(day_total)
FROM day_totals_saved
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';

-- ===== Section 5

EXPLAIN (ANALYZE)
SELECT *
FROM calls_112
WHERE incident_date = '2018-10-28';

-- ===== Section 6

EXPLAIN (ANALYZE)
SELECT *
FROM calls_112
WHERE municipality = 'Lena';

CREATE INDEX calls_112_municipality_idx
ON calls_112 (municipality);

EXPLAIN (ANALYZE)
SELECT *
FROM calls_112
WHERE municipality = 'Lena';

-- ===== Section 7

SELECT count(*)
FROM calls_112
WHERE extract(year FROM incident_date) = 2025;

EXPLAIN (ANALYZE)
SELECT count(*)
FROM calls_112
WHERE extract(year FROM incident_date) = 2025;

EXPLAIN (ANALYZE)
SELECT count(*)
FROM calls_112
WHERE incident_date BETWEEN '2025-01-01' AND '2025-12-31';

SELECT count(*)
FROM calls_112
WHERE incident_date BETWEEN '2025-01-01' AND '2025-12-31';

-- ===== Applying it to any data

EXPLAIN (ANALYZE)
SELECT *
FROM population
WHERE year = 2025;

EXPLAIN (ANALYZE)
SELECT *
FROM population
WHERE ine_code = '33002';

-- ===== Programmer's tricks

BEGIN;

EXPLAIN (ANALYZE)
DELETE FROM calls_112
WHERE municipality = 'Lena';

ROLLBACK;

SELECT count(*)
FROM calls_112
WHERE municipality = 'Lena';
