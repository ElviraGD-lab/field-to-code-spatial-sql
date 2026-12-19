-- Lesson 4.1. Joining tables
-- Data: SEPA - 112 Asturias (calls_112, lesson 2.3) and INE table 2886 (population, lesson 3.4).
-- Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) - 112 Asturias. Extraccion de 19/11/2026.
-- Elaboracion propia con datos extraidos del sitio web del INE: www.ine.es

-- The script can be run again: the dictionary is dropped and built anew.
DROP TABLE IF EXISTS municipality_codes;

-- Join by name only: every call row meets 31 population rows (93 rows here).
SELECT c.incident_date, c.municipality, c.incidents, p.year, p.population
FROM calls_112 c
JOIN population p ON p.municipality = c.municipality
WHERE c.municipality = 'Lena'
  AND c.incident_date = '2018-10-28'
  AND c.locality = 'CAMPOMANES';

-- The whole table, key = name: 1001052 rows, 1081094 incidents.
SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN population p ON p.municipality = c.municipality;

-- Key = name and year: 32292 rows, 34874 incidents.
SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date);

-- Rows without a pair: Franco (El) 365 / 389, Regueras (Las) 190 / 198.
SELECT c.municipality, count(*) AS n_rows, sum(c.incidents) AS n_incidents
FROM calls_112 c
LEFT JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date)
WHERE p.ine_code IS NULL
GROUP BY c.municipality;

-- Dictionary: name in the 112 data -> INE code.
CREATE TABLE municipality_codes (
    name_112 text NOT NULL,
    ine_code text NOT NULL
);

-- Step 1: 76 municipalities with the same name in both tables.
INSERT INTO municipality_codes (name_112, ine_code)
SELECT DISTINCT c.municipality, p.ine_code
FROM calls_112 c
JOIN population p
  ON p.municipality = c.municipality
 AND p.year = 2026;

-- Step 2: two municipalities written differently.
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Franco (El)', '33023'),
       ('Regueras (Las)', '33054');

-- Check: 78, 78, 78.
SELECT count(*), count(DISTINCT name_112), count(DISTINCT ine_code)
FROM municipality_codes;

SELECT * FROM municipality_codes WHERE ine_code IN ('33023', '33054', '33033');

-- Three tables, key = code and year: 32847 rows, 35461 incidents, as in calls_112.
SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN municipality_codes m ON m.name_112 = c.municipality
JOIN population p
  ON p.ine_code = m.ine_code
 AND p.year = extract(year FROM c.incident_date);

-- Incidents per 1000 inhabitants, 2025.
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
