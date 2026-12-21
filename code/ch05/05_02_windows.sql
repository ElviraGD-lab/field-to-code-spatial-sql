-- Lesson 5.2. Window functions
-- The SQL of the lesson, in the lesson's order (built from the lesson text).

-- ===== Section 1

WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 6;

-- Fails on purpose: error 42803.
-- WITH lena_days AS (
--     SELECT incident_date, sum(incidents) AS day_total
--     FROM calls_112
--     WHERE municipality = 'Lena'
--       AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
--     GROUP BY incident_date
-- )
-- SELECT incident_date, day_total, sum(day_total)
-- FROM lena_days;

WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date,
       day_total,
       sum(day_total) OVER () AS year_total,
       round(day_total * 100.0 / sum(day_total) OVER (), 1) AS share
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 6;

-- ===== Section 2

WITH lena_days AS (
    SELECT incident_date,
           extract(year FROM incident_date) AS year,
           sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2024-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, year, day_total,
       sum(day_total) OVER () AS total
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 5;

WITH lena_days AS (
    SELECT incident_date,
           extract(year FROM incident_date) AS year,
           sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2024-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, year, day_total,
       sum(day_total) OVER () AS total,
       sum(day_total) OVER (PARTITION BY year) AS year_total
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 5;

-- ===== Section 3

WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total,
       row_number() OVER (ORDER BY day_total DESC) AS row_no
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 8;

WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total,
       row_number() OVER (ORDER BY day_total DESC) AS row_no,
       rank() OVER (ORDER BY day_total DESC) AS place
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 8;

-- ===== Section 4

-- Fails on purpose: error 42803.
-- SELECT extract(year FROM incident_date) AS year,
--        max(incidents) AS max_incidents,
--        incident_date
-- FROM calls_112
-- WHERE municipality = 'Lena'
-- GROUP BY extract(year FROM incident_date);

-- Fails on purpose: error 42P20.
-- WITH lena_days AS (
--     SELECT incident_date,
--            extract(year FROM incident_date) AS year,
--            sum(incidents) AS day_total
--     FROM calls_112
--     WHERE municipality = 'Lena'
--     GROUP BY incident_date
-- )
-- SELECT year, incident_date, day_total
-- FROM lena_days
-- WHERE rank() OVER (PARTITION BY year ORDER BY day_total DESC) = 1;

WITH lena_days AS (
    SELECT incident_date,
           extract(year FROM incident_date) AS year,
           sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
    GROUP BY incident_date
),
ranked AS (
    SELECT year, incident_date, day_total,
           rank() OVER (PARTITION BY year ORDER BY day_total DESC) AS place
    FROM lena_days
)
SELECT year, incident_date, day_total
FROM ranked
WHERE place = 1
ORDER BY year, incident_date;

-- ===== Section 5

SELECT extract(year FROM incident_date) AS year,
       sum(incidents) AS incidents
FROM calls_112
WHERE municipality = 'Lena'
GROUP BY extract(year FROM incident_date)
ORDER BY year;

WITH lena_years AS (
    SELECT extract(year FROM incident_date) AS year,
           sum(incidents) AS incidents
    FROM calls_112
    WHERE municipality = 'Lena'
    GROUP BY extract(year FROM incident_date)
)
SELECT year,
       incidents,
       lag(incidents) OVER (ORDER BY year) AS previous_year,
       incidents - lag(incidents) OVER (ORDER BY year) AS change
FROM lena_years
ORDER BY year;

-- ===== Section 6

WITH lena_months AS (
    SELECT extract(month FROM incident_date) AS month,
           sum(incidents) AS incidents
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY extract(month FROM incident_date)
)
SELECT g.month, coalesce(lm.incidents, 0) AS incidents
FROM generate_series(1, 12) AS g(month)
LEFT JOIN lena_months lm ON lm.month = g.month
ORDER BY g.month;

WITH lena_months AS (
    SELECT extract(month FROM incident_date) AS month,
           sum(incidents) AS incidents
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY extract(month FROM incident_date)
)
SELECT g.month,
       coalesce(lm.incidents, 0) AS incidents,
       sum(coalesce(lm.incidents, 0)) OVER (ORDER BY g.month) AS running_total
FROM generate_series(1, 12) AS g(month)
LEFT JOIN lena_months lm ON lm.month = g.month
ORDER BY g.month;

WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total,
       sum(day_total) OVER (ORDER BY day_total DESC) AS running_total
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 6;

WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total,
       sum(day_total) OVER (ORDER BY day_total DESC, incident_date) AS running_total
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 6;

-- ===== Section 7

WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT day_total, count(*) AS n_days
FROM lena_days
GROUP BY day_total
ORDER BY day_total;

WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT round(avg(day_total), 2) AS average,
       percentile_cont(0.5) WITHIN GROUP (ORDER BY day_total) AS median
FROM lena_days;

WITH days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    GROUP BY incident_date
)
SELECT round(avg(day_total), 2) AS average,
       percentile_cont(0.5) WITHIN GROUP (ORDER BY day_total) AS median
FROM days;

-- ===== Applying it to any data

WITH days AS (
    SELECT incident_date,
           extract(year FROM incident_date) AS year,
           sum(incidents) AS day_total
    FROM calls_112
    GROUP BY incident_date
),
ranked AS (
    SELECT year, incident_date, day_total,
           rank() OVER (PARTITION BY year ORDER BY day_total DESC) AS place
    FROM days
)
SELECT year, incident_date, day_total
FROM ranked
WHERE place = 1
ORDER BY year;

-- ===== Programmer's tricks

WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total,
       row_number() OVER w AS row_no,
       rank() OVER w AS place
FROM lena_days
WINDOW w AS (ORDER BY day_total DESC)
ORDER BY day_total DESC, incident_date
LIMIT 8;
