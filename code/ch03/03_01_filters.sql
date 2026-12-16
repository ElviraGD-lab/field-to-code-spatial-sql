-- Lesson 3.1. Filtering in more detail
-- Database: pajares, table calls_112 from lesson 2.3.

-- OR: at least one condition is true.
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE incident_type = 'Caída de tendido eléctrico o poste'
   OR incident_type = 'Árbol o rama sobre tendido eléctrico';

-- IN: the same question, shorter.
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE incident_type IN ('Caída de tendido eléctrico o poste',
                        'Árbol o rama sobre tendido eléctrico');

-- Trap: AND binds tighter than OR, so this counts line trees in all of Asturias.
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_type = 'Caída de tendido eléctrico o poste'
   OR incident_type = 'Árbol o rama sobre tendido eléctrico';

-- Fixed with parentheses.
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Lena'
  AND (incident_type = 'Caída de tendido eléctrico o poste'
    OR incident_type = 'Árbol o rama sobre tendido eléctrico');

-- BETWEEN: both ends are included.
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE incident_date BETWEEN '2018-10-27' AND '2018-10-29';

-- LIKE: % is any text, _ is one character; case matters.
SELECT incident_date, municipality, locality, incident_type, incidents
FROM calls_112
WHERE locality LIKE '%PAJARES%'
ORDER BY incident_date;

SELECT count(*) AS n_rows FROM calls_112 WHERE locality LIKE '%pajares%';
SELECT count(*) AS n_rows FROM calls_112 WHERE locality ILIKE '%pajares%';

-- Comparing with NULL gives NULL (unknown); IS NULL gives true or false.
SELECT NULL = NULL AS null_equals_null,
       'PAJARES' = NULL AS text_equals_null,
       NULL IS NULL AS null_is_null;

SELECT count(*) AS n_rows FROM calls_112 WHERE locality = NULL;
SELECT count(*) AS n_rows FROM calls_112 WHERE locality IS NULL;
SELECT count(*) AS n_rows FROM calls_112 WHERE locality IS NOT NULL;

-- Task: the two parts of the trap.
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_type = 'Caída de tendido eléctrico o poste';

SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE incident_type = 'Árbol o rama sobre tendido eléctrico';
