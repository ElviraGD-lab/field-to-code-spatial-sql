-- Lesson 5.1. A query in steps: subqueries, WITH, calendars with generate_series, EXISTS.
-- Read-only, except INSERT ... ON CONFLICT DO NOTHING, which inserts nothing. Can be run again.

SELECT incident_date, sum(incidents) AS day_total
FROM calls_112
GROUP BY incident_date
ORDER BY day_total DESC
LIMIT 5;

SELECT round(avg(day_total), 2) AS avg_per_day,
       count(*) AS days_with_calls
FROM (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    GROUP BY incident_date
) AS days;

WITH days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    GROUP BY incident_date
)
SELECT incident_date, day_total
FROM days
WHERE day_total = (SELECT max(day_total) FROM days);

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

SELECT count(*)
FROM generate_series('2025-01-01'::date, '2025-12-31'::date, interval '1 day') AS g;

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

SELECT m.name_112
FROM municipality_codes m
WHERE NOT EXISTS (
    SELECT 1
    FROM calls_112 c
    WHERE c.municipality = m.name_112
      AND c.incident_date BETWEEN '2025-01-01' AND '2025-12-31'
);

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

SELECT count(*) AS days_with_calls,
       sum(day_total) AS incidents,
       round(avg(day_total), 2) AS avg_per_call_day
FROM (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Aller'
      AND incident_date BETWEEN '2024-01-01' AND '2024-12-31'
    GROUP BY incident_date
) AS aller_days;

WITH aller_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Aller'
      AND incident_date BETWEEN '2024-01-01' AND '2024-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total
FROM aller_days
WHERE day_total = (SELECT max(day_total) FROM aller_days)
ORDER BY incident_date;

SELECT count(*)
FROM generate_series('2024-01-01'::date, '2024-12-31'::date, interval '1 day') AS g;

WITH aller_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Aller'
      AND incident_date BETWEEN '2024-01-01' AND '2024-12-31'
    GROUP BY incident_date
),
calendar AS (
    SELECT g::date AS day
    FROM generate_series('2024-01-01'::date, '2024-12-31'::date, interval '1 day') AS g
)
SELECT count(*) AS days_total,
       count(ad.incident_date) AS days_with_calls,
       count(*) - count(ad.incident_date) AS days_without_calls,
       round(avg(coalesce(ad.day_total, 0)), 2) AS avg_per_day
FROM calendar c
LEFT JOIN aller_days ad ON ad.incident_date = c.day;

SELECT m.name_112
FROM municipality_codes m
WHERE NOT EXISTS (
    SELECT 1
    FROM calls_112 c
    WHERE c.municipality = m.name_112
      AND c.incident_date BETWEEN '2019-01-01' AND '2019-12-31'
);

SELECT count(*)
FROM calls_112
WHERE municipality = 'Aller'
  AND locality = 'MOREDA';

INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Aller', '33002')
ON CONFLICT DO NOTHING;

SELECT incident_type, sum(incidents) AS incidents
FROM calls_112
WHERE municipality = 'Aller'
  AND incident_date BETWEEN '2024-01-01' AND '2024-12-31'
GROUP BY incident_type
ORDER BY incidents DESC, incident_type;
