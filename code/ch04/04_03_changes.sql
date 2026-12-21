-- Lesson 4.3. Changing data safely
-- The SQL of the lesson, in the lesson's order (built from the lesson text).

-- ===== Section 1

DROP TABLE IF EXISTS calls_lena;

CREATE TABLE calls_lena AS
SELECT *
FROM calls_112
WHERE municipality = 'Lena';

SELECT count(*), sum(incidents)
FROM calls_lena;

-- ===== Section 2

SELECT locality, count(*)
FROM calls_lena
GROUP BY locality
ORDER BY count(*) DESC
LIMIT 6;

SELECT count(*)
FROM calls_lena
WHERE locality = 'CAMPOMANES';

UPDATE calls_lena
SET locality = 'Campumanes'
WHERE locality = 'CAMPOMANES';

SELECT count(*)
FROM calls_lena
WHERE locality = 'Campumanes';

-- ===== Section 3

SELECT count(*)
FROM calls_lena;

BEGIN;

UPDATE calls_lena
SET locality = 'Campumanes';

SELECT count(*)
FROM calls_lena
WHERE locality = 'Campumanes';

ROLLBACK;

SELECT count(*)
FROM calls_lena
WHERE locality = 'Campumanes';

-- ===== Section 4

SELECT count(*)
FROM calls_lena
WHERE locality IS NULL;

BEGIN;

DELETE FROM calls_lena
WHERE locality IS NULL;

SELECT count(*)
FROM calls_lena;

COMMIT;

SELECT count(*), sum(incidents)
FROM calls_lena;

-- ===== Section 5

BEGIN;

-- Fails on purpose: error 22008.
-- UPDATE calls_lena
-- SET incident_date = '2018-10-32'
-- WHERE locality = 'Campumanes';

-- Fails on purpose: error 25P02.
-- SELECT count(*)
-- FROM calls_lena;

ROLLBACK;

SELECT count(*)
FROM calls_lena;

-- ===== Section 6

-- Fails on purpose: error 23505.
-- INSERT INTO municipality_codes (name_112, ine_code)
-- VALUES ('Lena', '33033');

INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Lena', '33033')
ON CONFLICT DO NOTHING;

CREATE TABLE IF NOT EXISTS municipalities (
    ine_code text PRIMARY KEY,
    name     text NOT NULL
);

-- ===== Section 7

DROP TABLE calls_lena;

-- ===== Applying it to any data

BEGIN;

INSERT INTO municipalities (ine_code, name)
VALUES ('33023', 'El Franco')
ON CONFLICT (ine_code) DO UPDATE
SET name = EXCLUDED.name;

ROLLBACK;

-- ===== Programmer's tricks

BEGIN;

UPDATE municipalities
SET name = 'El Franco'
WHERE ine_code = '33023'
RETURNING *;

ROLLBACK;

SELECT * FROM municipalities WHERE ine_code = '33023';
