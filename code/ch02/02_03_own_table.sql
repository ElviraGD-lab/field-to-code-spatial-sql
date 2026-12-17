-- Lesson 2.3. Our own table
-- Database: pajares, table calls_112_raw from lesson 2.1.
-- The script can be run again: it drops the clean table and builds it anew from calls_112_raw.
-- The raw table is never changed.
DROP TABLE IF EXISTS calls_112;

-- Dates stored as text are compared letter by letter.
SELECT min(fecha) AS first_day, max(fecha) AS last_day FROM calls_112_raw;

SELECT min(to_date(fecha, 'DD/MM/YYYY')) AS first_day,
       max(to_date(fecha, 'DD/MM/YYYY')) AS last_day
FROM calls_112_raw;

CREATE TABLE calls_112 (
    incident_date date    NOT NULL,
    municipality  text    NOT NULL,
    locality      text,
    incident_type text    NOT NULL,
    incidents     integer NOT NULL CHECK (incidents > 0)
);

INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
SELECT to_date(fecha, 'DD/MM/YYYY'),
       concejo,
       NULLIF(localidad, ''),
       tipo_incidencia,
       numero_incidencias
FROM calls_112_raw;

-- Check: 32847 rows, 35461 incidents, 23314 with locality, 2012-06-15, 2026-11-19.
SELECT count(*)              AS n_rows,
       sum(incidents)        AS n_incidents,
       count(locality)       AS with_locality,
       min(incident_date)    AS first_day,
       max(incident_date)    AS last_day
FROM calls_112;

-- Rules at work, kept as comments: the server refuses both rows.
-- CHECK, error 23514:
-- INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
-- VALUES ('2018-10-28', 'Lena', NULL, 'Caída de árbol', 0);
-- NOT NULL, error 23502 (task):
-- INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
-- VALUES (NULL, 'Lena', NULL, 'Caída de árbol', 1);
