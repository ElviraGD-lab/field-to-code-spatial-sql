-- Lesson 3.3. Totals by group
-- Database: pajares, table calls_112.

-- One group per incident type.
SELECT incident_type,
       count(*) AS n_rows,
       sum(incidents) AS n_incidents
FROM calls_112
GROUP BY incident_type
ORDER BY n_incidents DESC;

-- One group per month (a calculated value).
SELECT extract(month FROM incident_date) AS month,
       count(*) AS n_rows,
       sum(incidents) AS n_incidents
FROM calls_112
GROUP BY extract(month FROM incident_date)
ORDER BY month;

-- Two groups by a CASE label; count(DISTINCT ...) counts different values.
SELECT CASE
           WHEN extract(month FROM incident_date) IN (11, 12, 1, 2, 3) THEN 'Nov-Mar'
           ELSE 'Apr-Oct'
       END AS season,
       count(DISTINCT extract(month FROM incident_date)) AS n_months,
       count(*) AS n_rows,
       sum(incidents) AS n_incidents
FROM calls_112
GROUP BY CASE
             WHEN extract(month FROM incident_date) IN (11, 12, 1, 2, 3) THEN 'Nov-Mar'
             ELSE 'Apr-Oct'
         END
ORDER BY season;

-- The server as a calculator: integer division drops the fraction.
SELECT 15033 + 17814 AS total,
       7 / 2 AS seven_halves,
       7.0 / 2 AS seven_halves_exact;

-- Rows per month in each group (integer division).
SELECT CASE
           WHEN extract(month FROM incident_date) IN (11, 12, 1, 2, 3) THEN 'Nov-Mar'
           ELSE 'Apr-Oct'
       END AS season,
       count(DISTINCT extract(month FROM incident_date)) AS n_months,
       count(*) AS n_rows,
       count(*) / count(DISTINCT extract(month FROM incident_date)) AS rows_per_month
FROM calls_112
GROUP BY CASE
             WHEN extract(month FROM incident_date) IN (11, 12, 1, 2, 3) THEN 'Nov-Mar'
             ELSE 'Apr-Oct'
         END
ORDER BY season;

-- One group per day; the five largest.
SELECT incident_date,
       count(*) AS n_rows,
       sum(incidents) AS n_incidents,
       count(DISTINCT municipality) AS n_municipalities
FROM calls_112
GROUP BY incident_date
ORDER BY n_rows DESC
LIMIT 5;

-- HAVING keeps groups by their totals.
SELECT incident_date,
       count(*) AS n_rows
FROM calls_112
GROUP BY incident_date
HAVING count(*) >= 150
ORDER BY incident_date;

-- Calendar days from the first day of the table to the last: one date minus another gives days.
SELECT max(incident_date) - min(incident_date) + 1 AS calendar_days
FROM calls_112;

-- No GROUP BY: the whole table is one group.
SELECT count(DISTINCT incident_date) AS n_days,
       count(*) AS n_rows,
       round(count(*) * 1.0 / count(DISTINCT incident_date), 1) AS rows_per_day,
       round(avg(incidents), 2) AS avg_incidents_per_row
FROM calls_112;

-- Applying it to any data: WHERE, GROUP BY, HAVING and ORDER BY in one note.
-- Municipalities with calls on more than 50 different days in 2025.
SELECT municipality,
       count(DISTINCT incident_date) AS n_days,
       sum(incidents) AS incidents
FROM calls_112
WHERE incident_date BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY municipality
HAVING count(DISTINCT incident_date) > 50
ORDER BY n_days DESC;
