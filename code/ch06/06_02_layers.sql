-- Lesson 6.2. Layers come into the database
-- The SQL of the lesson, in the lesson's order (built from the lesson text).
-- The layers are loaded in Terminal with ogr2ogr: see 06_02_layers.sh.
-- Each block below follows the Terminal command of the same section.

-- ===== Section 1

-- ===== Section 2

-- ===== Section 3

-- ===== Section 4

SELECT count(*)
FROM municipalities_ign;

SELECT f_table_name, f_geometry_column, srid, type
FROM geometry_columns;

SELECT natcode, nameunit, codnut2, codnut3, ST_NPoints(geom)
FROM municipalities_ign
WHERE nameunit = 'Siero';

SELECT nameunit, ST_NumGeometries(geom) AS parts
FROM municipalities_ign
WHERE codnut2 = 'ES12'
ORDER BY parts DESC
LIMIT 3;

SELECT right('34033333066', 5);

SELECT count(*) AS ign_asturias, count(m.ine_code) AS found
FROM municipalities_ign g
LEFT JOIN municipalities m
  ON m.ine_code = right(g.natcode, 5)
WHERE g.codnut2 = 'ES12';

-- ===== Section 5

SELECT count(*), count(DISTINCT natcode)
FROM municipalities_ign;

SELECT count(*), count(DISTINCT natcode)
FROM municipalities_ign;

-- ===== Section 6

SELECT 43 * 111;

-- ===== Section 7

-- Fails on purpose: error 42P01.
-- SELECT count(*)
-- FROM forest_mfe25;

SELECT count(*)
FROM forest_mfe25;

SELECT f_table_name, f_geometry_column, srid, type
FROM geometry_columns;

-- ===== Section 8

-- Fails on purpose: error XX000.
-- SELECT ST_Distance(m.geom, f.geom)
-- FROM municipalities_ign m, forest_mfe25 f
-- WHERE m.nameunit = 'Siero'
--   AND f.ogc_fid = 1;

-- ===== Section 9

-- ===== Applying it to any data

-- ===== Programmer's tricks
