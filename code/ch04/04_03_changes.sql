-- Lesson 4.3. Changing data safely
-- Works on a copy only: calls_112 and the other tables keep their rows.
-- Can be run again: the copy is dropped first if it exists.

DROP TABLE IF EXISTS calls_lena;

-- A working copy of the Lena calls: 584 rows, 617 incidents.
CREATE TABLE calls_lena AS
SELECT *
FROM calls_112
WHERE municipality = 'Lena';

SELECT count(*), sum(incidents) FROM calls_lena;

-- UPDATE with a forecast: 32 rows.
SELECT count(*) FROM calls_lena WHERE locality = 'CAMPOMANES';

UPDATE calls_lena
SET locality = 'Campumanes'
WHERE locality = 'CAMPOMANES';

SELECT count(*) FROM calls_lena WHERE locality = 'Campumanes';

-- A mistake undone: UPDATE without WHERE changes all 584 rows, ROLLBACK brings back 32.
BEGIN;
UPDATE calls_lena
SET locality = 'Campumanes';
SELECT count(*) FROM calls_lena WHERE locality = 'Campumanes';
ROLLBACK;
SELECT count(*) FROM calls_lena WHERE locality = 'Campumanes';

-- A change kept: 185 rows without locality deleted, 399 rows and 407 incidents left.
SELECT count(*) FROM calls_lena WHERE locality IS NULL;
BEGIN;
DELETE FROM calls_lena
WHERE locality IS NULL;
SELECT count(*) FROM calls_lena;
COMMIT;
SELECT count(*), sum(incidents) FROM calls_lena;

-- An error inside a transaction (22008), then every statement fails (25P02) until ROLLBACK:
-- BEGIN;
-- UPDATE calls_lena SET incident_date = '2018-10-32' WHERE locality = 'Campumanes';
-- SELECT count(*) FROM calls_lena;
-- ROLLBACK;

-- A repeated row: without ON CONFLICT error 23505, with it 0 rows and no error.
-- INSERT INTO municipality_codes (name_112, ine_code) VALUES ('Lena', '33033');
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Lena', '33033')
ON CONFLICT DO NOTHING;

DROP TABLE calls_lena;

-- A new delivery of names: ON CONFLICT ... DO UPDATE, undone.
BEGIN;
INSERT INTO municipalities (ine_code, name)
VALUES ('33023', 'El Franco')
ON CONFLICT (ine_code) DO UPDATE
SET name = EXCLUDED.name;
ROLLBACK;

-- RETURNING inside a transaction, undone.
BEGIN;
UPDATE municipalities
SET name = 'El Franco'
WHERE ine_code = '33023'
RETURNING *;
ROLLBACK;

SELECT * FROM municipalities WHERE ine_code = '33023';
