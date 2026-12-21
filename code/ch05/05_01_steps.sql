-- Lesson 5.1. A query in steps
-- The SQL of the lesson, in the lesson's order (built from the lesson text).

-- ===== Section 1

SELECT count(*), sum(incidents), round(avg(incidents), 2)
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';

SELECT incident_date, locality, incident_type, incidents
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-12-08' AND '2025-12-14'
ORDER BY incident_date, locality, incident_type;

-- ===== Section 2

SELECT incident_date, sum(incidents) AS day_total
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-12-08' AND '2025-12-14'
GROUP BY incident_date;

SELECT round(avg(day_total), 2) AS avg_per_day
FROM (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-12-08' AND '2025-12-14'
    GROUP BY incident_date
) AS days;

SELECT count(*) AS days_with_calls,
       sum(day_total) AS incidents,
       round(avg(day_total), 2) AS avg_per_call_day
FROM (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
) AS days;

-- ===== Section 3

WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT count(*) AS days_with_calls,
       sum(day_total) AS incidents,
       round(avg(day_total), 2) AS avg_per_call_day
FROM lena_days;

-- ===== Section 4

SELECT g::date AS day
FROM generate_series('2025-12-08'::date, '2025-12-14'::date, interval '1 day') AS g;

WITH week_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-12-08' AND '2025-12-14'
    GROUP BY incident_date
),
calendar AS (
    SELECT g::date AS day
    FROM generate_series('2025-12-08'::date, '2025-12-14'::date, interval '1 day') AS g
)
SELECT c.day, wd.day_total
FROM calendar c
LEFT JOIN week_days wd ON wd.incident_date = c.day
ORDER BY c.day;

WITH week_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-12-08' AND '2025-12-14'
    GROUP BY incident_date
),
calendar AS (
    SELECT g::date AS day
    FROM generate_series('2025-12-08'::date, '2025-12-14'::date, interval '1 day') AS g
)
SELECT round(avg(coalesce(wd.day_total, 0)), 2) AS avg_per_day
FROM calendar c
LEFT JOIN week_days wd ON wd.incident_date = c.day;

WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
),
calendar AS (
    SELECT g::date AS day
    FROM generate_series('2025-01-01'::date, '2025-12-31'::date, interval '1 day') AS g
)
SELECT count(*) AS days_total,
       count(ld.incident_date) AS days_with_calls,
       count(*) - count(ld.incident_date) AS days_without_calls,
       round(avg(coalesce(ld.day_total, 0)), 2) AS avg_per_day
FROM calendar c
LEFT JOIN lena_days ld ON ld.incident_date = c.day;

-- ===== Section 5

SELECT incident_date, sum(incidents) AS day_total
FROM calls_112
GROUP BY incident_date
ORDER BY day_total DESC
LIMIT 5;

WITH days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    GROUP BY incident_date
)
SELECT incident_date, day_total
FROM days
WHERE day_total = (SELECT max(day_total) FROM days);

WITH days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    GROUP BY incident_date
)
SELECT round(avg(day_total), 2) AS avg_per_day,
       count(*) AS days_with_calls
FROM days;

-- ===== Section 6

SELECT count(DISTINCT municipality)
FROM calls_112
WHERE incident_date BETWEEN '2025-01-01' AND '2025-12-31';

SELECT m.name_112
FROM municipality_codes m
WHERE NOT EXISTS (
    SELECT 1
    FROM calls_112 c
    WHERE c.municipality = m.name_112
      AND c.incident_date BETWEEN '2025-01-01' AND '2025-12-31'
);

-- ===== Applying it to any data

WITH lena_months AS (
    SELECT extract(month FROM incident_date)::int AS month,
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

-- ===== Programmer's tricks

WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
),
calendar AS (
    SELECT g::date AS day
    FROM generate_series('2025-01-01'::date, '2025-12-31'::date, interval '1 day') AS g
)
SELECT count(*) FILTER (WHERE ld.incident_date IS NULL) AS days_without_calls,
       count(*) FILTER (WHERE ld.day_total >= 3) AS days_with_3_or_more
FROM calendar c
LEFT JOIN lena_days ld ON ld.incident_date = c.day;
