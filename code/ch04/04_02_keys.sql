-- Lesson 4.2. How a database is built: keys
-- Run once, after 04_01_joins.sql. The script changes how the tables are built,
-- not their rows. After it, 04_01_joins.sql cannot be run again as it is:
-- calls_112 refers to municipality_codes (error 2BP01 on DROP TABLE).

-- Primary key of the dictionary: one row per 112 name.
ALTER TABLE municipality_codes ADD PRIMARY KEY (name_112);
-- Refused, error 23505 (Lena is already there):
-- INSERT INTO municipality_codes (name_112, ine_code) VALUES ('Lena', '33033');

-- One INE code, one 112 name.
ALTER TABLE municipality_codes ADD UNIQUE (ine_code);
-- Refused, error 23505 (code 33033 is already there):
-- INSERT INTO municipality_codes (name_112, ine_code) VALUES ('Lena (Asturias)', '33033');

-- Population: one row per municipality and year. Check first: 0 rows.
SELECT ine_code, year, count(*)
FROM population
GROUP BY ine_code, year
HAVING count(*) > 1;

ALTER TABLE population ADD PRIMARY KEY (ine_code, year);

-- Reference table: every municipality once.
CREATE TABLE municipalities (
    ine_code text PRIMARY KEY,
    name     text NOT NULL
);

INSERT INTO municipalities (ine_code, name)
SELECT ine_code, municipality
FROM population
WHERE year = 2026;

-- Foreign keys.
ALTER TABLE population
    ADD FOREIGN KEY (ine_code) REFERENCES municipalities (ine_code);

ALTER TABLE municipality_codes
    ADD FOREIGN KEY (ine_code) REFERENCES municipalities (ine_code);

ALTER TABLE calls_112
    ADD FOREIGN KEY (municipality) REFERENCES municipality_codes (name_112);

-- Refused, error 23503 (Lenna is not in the dictionary):
-- INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
-- VALUES ('2025-12-01', 'Lenna', 'CAMPOMANES', 'Caída de árbol', 1);

-- A call row: day, municipality, locality and type. Locality can be NULL, so no primary key:
-- ALTER TABLE calls_112 ADD PRIMARY KEY (incident_date, municipality, locality, incident_type);  -- error 23502
-- Check first: 0 rows (GROUP BY puts empty localities in one pile).
SELECT incident_date, municipality, locality, incident_type, count(*)
FROM calls_112
GROUP BY incident_date, municipality, locality, incident_type
HAVING count(*) > 1;

ALTER TABLE calls_112
    ADD UNIQUE NULLS NOT DISTINCT (incident_date, municipality, locality, incident_type);

-- The rows did not change: 32847 | 35461, 2418, 78, 78.
SELECT count(*), sum(incidents) FROM calls_112;
SELECT count(*) FROM population;
SELECT count(*) FROM municipality_codes;
SELECT count(*) FROM municipalities;

-- A rule with its own name: the number of inhabitants is never negative.
ALTER TABLE population
    ADD CONSTRAINT population_not_negative CHECK (population >= 0);
-- Refused, error 23514:
-- INSERT INTO population (ine_code, municipality, year, population) VALUES ('33033', 'Lena', 2030, -5);
