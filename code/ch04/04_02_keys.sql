-- Lesson 4.2. How a database is built: keys
-- The SQL of the lesson, in the lesson's order (built from the lesson text).

-- ===== Section 1

CREATE TABLE codes_test (
    name_112 text NOT NULL,
    ine_code text NOT NULL
);

INSERT INTO codes_test (name_112, ine_code)
SELECT name_112, ine_code
FROM municipality_codes;

INSERT INTO codes_test (name_112, ine_code)
SELECT name_112, ine_code
FROM municipality_codes;

SELECT count(*), count(DISTINCT name_112), count(DISTINCT ine_code)
FROM codes_test;

SELECT c.incident_type, c.incidents, t.ine_code
FROM calls_112 c
JOIN codes_test t ON t.name_112 = c.municipality
WHERE c.municipality = 'Lena'
  AND c.incident_date = '2018-10-28'
  AND c.locality = 'CAMPOMANES'
ORDER BY c.incident_type;

DROP TABLE codes_test;

DROP TABLE IF EXISTS towers_practice, calls_lena, population_women;

-- ===== Section 2

ALTER TABLE municipality_codes ADD PRIMARY KEY (name_112);

-- Fails on purpose: error 23505.
-- INSERT INTO municipality_codes (name_112, ine_code)
-- VALUES ('Lena', '33033');

-- ===== Section 3

ALTER TABLE municipality_codes ADD UNIQUE (ine_code);

-- Fails on purpose: error 23505.
-- INSERT INTO municipality_codes (name_112, ine_code)
-- VALUES ('Lena (Asturias)', '33033');

-- ===== Section 4

SELECT count(*)
FROM population
WHERE ine_code = '33033';

SELECT count(*)
FROM population
WHERE year = 2025;

SELECT count(*)
FROM population
WHERE ine_code = '33033'
  AND year = 2025;

SELECT ine_code, year, count(*)
FROM population
GROUP BY ine_code, year
HAVING count(*) > 1;

ALTER TABLE population ADD PRIMARY KEY (ine_code, year);

-- ===== Section 5

-- Fails on purpose: error 42830.
-- ALTER TABLE municipality_codes
--     ADD FOREIGN KEY (ine_code) REFERENCES population (ine_code);

-- ===== Section 6

CREATE TABLE municipalities (
    ine_code text PRIMARY KEY,
    name     text NOT NULL
);

INSERT INTO municipalities (ine_code, name)
SELECT ine_code, municipality
FROM population
WHERE year = 2026;

ALTER TABLE population
    ADD FOREIGN KEY (ine_code) REFERENCES municipalities (ine_code);

ALTER TABLE municipality_codes
    ADD FOREIGN KEY (ine_code) REFERENCES municipalities (ine_code);

ALTER TABLE calls_112
    ADD FOREIGN KEY (municipality) REFERENCES municipality_codes (name_112);

-- Fails on purpose: error 23503.
-- INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
-- VALUES ('2025-12-01', 'Lenna', 'CAMPOMANES', 'Caída de árbol', 1);

-- ===== Section 7

-- Fails on purpose: error 23502.
-- ALTER TABLE calls_112
--     ADD PRIMARY KEY (incident_date, municipality, locality, incident_type);

SELECT count(*)
FROM calls_112
WHERE locality IS NULL;

SELECT NULL = NULL;

SELECT incident_date, municipality, locality, incident_type, count(*)
FROM calls_112
GROUP BY incident_date, municipality, locality, incident_type
HAVING count(*) > 1;

ALTER TABLE calls_112
    ADD UNIQUE NULLS NOT DISTINCT (incident_date, municipality, locality, incident_type);

-- Fails on purpose: error 23505.
-- INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
-- VALUES ('2018-10-28', 'Lena', 'CAMPOMANES', 'Caída de árbol', 2);

-- Fails on purpose: error 23505.
-- INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
-- VALUES ('2025-01-05', 'Franco (El)', NULL, 'Árbol o rama sobre vía o vehículo', 1);

-- ===== Section 8

-- ===== Applying it to any data

-- ===== Programmer's tricks

ALTER TABLE municipalities
    ADD CONSTRAINT ine_code_five_chars CHECK (length(ine_code) = 5);
