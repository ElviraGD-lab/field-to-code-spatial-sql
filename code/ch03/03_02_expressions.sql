-- Lesson 3.2. Calculating in a query
-- Database: pajares, table calls_112 from lesson 2.3.

-- extract: a part of a date as a number.
SELECT incident_date,
       extract(year FROM incident_date) AS year,
       extract(month FROM incident_date) AS month,
       incident_type,
       incidents
FROM calls_112
WHERE locality = 'PAJARES'
ORDER BY incident_date;

-- to_char: a date written as text by a pattern.
SELECT incident_date,
       to_char(incident_date, 'YYYY') AS year_text,
       to_char(incident_date, 'MM') AS month_num,
       to_char(incident_date, 'Mon') AS month_name,
       incident_type
FROM calls_112
WHERE locality = 'PAJARES'
ORDER BY incident_date;

-- CASE: our own label for each row; conditions are checked from top to bottom.
SELECT incident_date,
       extract(month FROM incident_date) AS month,
       CASE
           WHEN extract(month FROM incident_date) IN (11, 12, 1, 2, 3) THEN 'Nov-Mar'
           ELSE 'Apr-Oct'
       END AS season,
       incident_type
FROM calls_112
WHERE locality = 'PAJARES'
ORDER BY incident_date;

-- Text functions; || with NULL gives NULL.
SELECT locality,
       initcap(locality) AS locality_title,
       length(locality) AS n_letters,
       municipality || ' / ' || locality AS place,
       incident_type
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date = '2018-10-28'
ORDER BY locality;

-- coalesce: a label instead of NULL, only in the answer.
SELECT locality,
       coalesce(locality, '(not recorded)') AS locality_filled,
       municipality || ' / ' || coalesce(locality, '(not recorded)') AS place
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date = '2018-10-28'
ORDER BY locality;

-- lower: case-insensitive search that works in any SQL database.
SELECT count(*) AS n_rows
FROM calls_112
WHERE lower(locality) LIKE '%pajares%';
