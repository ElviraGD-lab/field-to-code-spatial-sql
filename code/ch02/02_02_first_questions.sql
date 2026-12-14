-- Lesson 2.2. First questions
-- Database: pajares, table calls_112_raw from lesson 2.1.

SELECT * FROM calls_112_raw LIMIT 5;

SELECT fecha, concejo, numero_incidencias FROM calls_112_raw LIMIT 5;

SELECT count(*) FROM calls_112_raw WHERE fecha = '28/10/2018';

SELECT * FROM calls_112_raw WHERE fecha = '28/10/2018' AND concejo = 'Lena';

SELECT * FROM calls_112_raw ORDER BY numero_incidencias DESC LIMIT 5;

-- Equal values: a second sort key fixes the order.
SELECT * FROM calls_112_raw ORDER BY numero_incidencias DESC, fecha LIMIT 6;

-- NULL and the empty string are different things.
SELECT count(*) FROM calls_112_raw WHERE localidad IS NULL;

SELECT NULL AS nothing, '' AS empty_text;

SELECT count(*) FROM calls_112_raw WHERE localidad = '';

-- Task
SELECT sum(numero_incidencias) AS n_incidents
FROM calls_112_raw
WHERE fecha = '28/10/2018' AND concejo = 'Lena' AND localidad = 'CAMPOMANES';
