-- Lesson 7.1. Where things are
-- The SQL of the lesson, in the lesson's order (built from the lesson text).

-- ===== Section 1

SELECT acq_date, acq_time, frp, ST_X(geom_25830), ST_Y(geom_25830)
FROM firms_2025
WHERE acq_date = '2025-01-01'
  AND acq_time = '0127'
  AND frp = 2.49;

SELECT m.nameunit,
       ST_X(p.geom_25830) BETWEEN ST_XMin(m.geom_25830) AND ST_XMax(m.geom_25830)
   AND ST_Y(p.geom_25830) BETWEEN ST_YMin(m.geom_25830) AND ST_YMax(m.geom_25830) AS in_box
FROM municipalities_ign m, firms_2025 p
WHERE m.nameunit IN ('Gijón', 'Carreño')
  AND p.acq_date = '2025-01-01'
  AND p.acq_time = '0127'
  AND p.frp = 2.49;

SELECT m.nameunit, ST_Intersects(m.geom_25830, p.geom_25830)
FROM municipalities_ign m, firms_2025 p
WHERE m.nameunit IN ('Gijón', 'Carreño')
  AND p.acq_date = '2025-01-01'
  AND p.acq_time = '0127'
  AND p.frp = 2.49;

-- ===== Section 2

SELECT ST_Within(p.geom_25830, m.geom_25830)   AS point_within_municipality,
       ST_Contains(m.geom_25830, p.geom_25830) AS municipality_contains_point,
       ST_Within(m.geom_25830, p.geom_25830)   AS municipality_within_point,
       ST_Contains(p.geom_25830, m.geom_25830) AS point_contains_municipality
FROM municipalities_ign m, firms_2025 p
WHERE m.nameunit = 'Gijón'
  AND p.acq_date = '2025-01-01'
  AND p.acq_time = '0127'
  AND p.frp = 2.49;

-- ===== Section 3

WITH lena AS (
    SELECT geom_25830 AS g
    FROM municipalities_ign
    WHERE nameunit = 'Lena'
)
SELECT p.acq_date, p.type, p.confidence
FROM firms_2025 p, lena
WHERE ST_Within(p.geom_25830, lena.g)
ORDER BY p.acq_date;

WITH cangas AS (
    SELECT geom_25830 AS g
    FROM municipalities_ign
    WHERE nameunit = 'Cangas del Narcea'
)
SELECT count(*)
FROM firms_2025 p, cangas
WHERE ST_Within(p.geom_25830, cangas.g);

-- ===== Section 4

SELECT ST_AsText(ST_PointN(ST_ExteriorRing(ST_GeometryN(geom_25830, 1)), 1))
FROM municipalities_ign
WHERE nameunit = 'Siero';

WITH v AS (
    SELECT ST_PointN(ST_ExteriorRing(ST_GeometryN(geom_25830, 1)), 1) AS pt
    FROM municipalities_ign
    WHERE nameunit = 'Siero'
)
SELECT m.nameunit,
       ST_Intersects(m.geom_25830, v.pt) AS intersects,
       ST_Within(v.pt, m.geom_25830)     AS within,
       ST_Contains(m.geom_25830, v.pt)   AS contains
FROM municipalities_ign m, v
WHERE m.codnut2 = 'ES12'
  AND ST_Intersects(m.geom_25830, v.pt);

-- ===== Section 5

SELECT m.nameunit, m.codnut3, ST_Within(f.geom, m.geom_25830) AS within
FROM forest_mfe25 f, municipalities_ign m
WHERE f.ogc_fid = 1
  AND ST_Intersects(f.geom, m.geom_25830);

WITH lena AS (
    SELECT geom_25830 AS g
    FROM municipalities_ign
    WHERE nameunit = 'Lena'
)
SELECT count(*)
FROM forest_mfe25 f, lena
WHERE ST_Intersects(f.geom, lena.g);

WITH lena AS (
    SELECT geom_25830 AS g
    FROM municipalities_ign
    WHERE nameunit = 'Lena'
)
SELECT count(*)
FROM forest_mfe25 f, lena
WHERE ST_Within(f.geom, lena.g);

-- ===== Applying it to any data

-- ===== Programmer's tricks

WITH v AS (
    SELECT ST_PointN(ST_ExteriorRing(ST_GeometryN(geom_25830, 1)), 1) AS pt
    FROM municipalities_ign
    WHERE nameunit = 'Siero'
)
SELECT m.nameunit, ST_Covers(m.geom_25830, v.pt) AS covers
FROM municipalities_ign m, v
WHERE m.codnut2 = 'ES12'
  AND ST_Intersects(m.geom_25830, v.pt);
