-- Lesson 4.1. Joining tables
-- The SQL of the lesson, in the lesson's order (built from the lesson text).

-- ===== Section 1

SELECT municipality, sum(incidents) AS incidents
FROM calls_112
WHERE municipality IN ('Gijón', 'Lena')
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY municipality;

SELECT municipality, population
FROM population
WHERE municipality IN ('Gijón', 'Lena')
  AND year = 2025;

SELECT round(241 * 1000.0 / 269894, 2) AS gijon_per_1000,
       round(58 * 1000.0 / 10382, 2) AS lena_per_1000;

-- ===== Section 2

SELECT incident_date, municipality, locality, incident_type, incidents
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date = '2018-10-28'
  AND locality = 'CAMPOMANES'
ORDER BY incident_type;

SELECT municipality, year, population
FROM population
WHERE municipality = 'Lena'
  AND year BETWEEN 2016 AND 2020
ORDER BY year;

-- ===== Section 3

SELECT c.incident_type, c.incidents, p.year, p.population
FROM calls_112 c
JOIN population p ON p.municipality = c.municipality
WHERE c.municipality = 'Lena'
  AND c.incident_date = '2018-10-28'
  AND c.locality = 'CAMPOMANES'
ORDER BY p.year, c.incident_type;

SELECT c.incident_type, c.incidents, p.year, p.population
FROM calls_112 c
JOIN population p ON p.municipality = c.municipality
                 AND p.year = extract(year FROM c.incident_date)
WHERE c.municipality = 'Lena'
  AND c.incident_date = '2018-10-28'
  AND c.locality = 'CAMPOMANES';

-- ===== Section 4

SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN population p ON p.municipality = c.municipality;

SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date);

-- ===== Section 5

SELECT incident_date, municipality, locality, incident_type, incidents
FROM calls_112
WHERE municipality = 'Franco (El)'
  AND incident_date = '2025-01-05';

SELECT c.incident_date, c.locality, c.incidents, p.year, p.population
FROM calls_112 c
JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date)
WHERE c.municipality = 'Franco (El)'
  AND c.incident_date = '2025-01-05';

SELECT c.incident_date, c.locality, c.incidents, p.year, p.population
FROM calls_112 c
LEFT JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date)
WHERE c.municipality = 'Franco (El)'
  AND c.incident_date = '2025-01-05';

SELECT DISTINCT municipality, ine_code
FROM population
WHERE municipality ILIKE '%franco%';

SELECT c.municipality, count(*) AS n_rows, sum(c.incidents) AS n_incidents
FROM calls_112 c
LEFT JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date)
WHERE p.ine_code IS NULL
GROUP BY c.municipality;

-- ===== Section 6

CREATE TABLE municipality_codes (
    name_112 text NOT NULL,
    ine_code text NOT NULL
);

INSERT INTO municipality_codes (name_112, ine_code)
SELECT DISTINCT c.municipality, p.ine_code
FROM calls_112 c
JOIN population p
  ON p.municipality = c.municipality
 AND p.year = 2026;

INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Franco (El)', '33023'),
       ('Regueras (Las)', '33054');

SELECT count(*), count(DISTINCT name_112), count(DISTINCT ine_code)
FROM municipality_codes;

-- ===== Section 7

SELECT c.incident_date, c.locality, c.incidents, p.year, p.population
FROM calls_112 c
JOIN municipality_codes m ON m.name_112 = c.municipality
JOIN population p
  ON p.ine_code = m.ine_code
 AND p.year = extract(year FROM c.incident_date)
WHERE c.municipality = 'Franco (El)'
  AND c.incident_date = '2025-01-05';

SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN municipality_codes m ON m.name_112 = c.municipality
JOIN population p
  ON p.ine_code = m.ine_code
 AND p.year = extract(year FROM c.incident_date);

-- ===== Section 8

SELECT p.municipality,
       p.population,
       sum(c.incidents) AS incidents,
       round(sum(c.incidents) * 1000.0 / p.population, 2) AS per_1000
FROM calls_112 c
JOIN municipality_codes m ON m.name_112 = c.municipality
JOIN population p
  ON p.ine_code = m.ine_code
 AND p.year = extract(year FROM c.incident_date)
WHERE c.incident_date BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY p.municipality, p.population
ORDER BY per_1000 DESC;

SELECT incident_type, sum(incidents) AS incidents
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY incident_type
ORDER BY incidents DESC;

-- ===== Applying it to any data

-- ===== Programmer's tricks

SELECT municipality, year, count(*)
FROM population
GROUP BY municipality, year
HAVING count(*) > 1;
