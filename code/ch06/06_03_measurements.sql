-- Lesson 6.3. Coordinates and measurements
-- The SQL of the lesson, in the lesson's order (built from the lesson text).

-- ===== Section 1

SELECT ST_Area(geom)
FROM municipalities_ign
WHERE nameunit = 'Siero';

-- ===== Section 2

SELECT round((111 * cos(radians(43)))::numeric, 1);

-- ===== Section 3

SELECT ST_AsText(geom), ST_AsText(ST_Transform(geom, 25830))
FROM firms_2025
WHERE acq_date = '2025-01-01'
  AND acq_time = '0127'
ORDER BY frp
LIMIT 1;

SELECT ST_AsText(ST_Transform(ST_SetSRID(ST_MakePoint(-3, 43.52991), 4326), 25830));

SELECT ST_Area(ST_Transform(geom, 25830)) / 1000000 AS km2
FROM municipalities_ign
WHERE nameunit = 'Siero';

SELECT ST_Area(ST_SetSRID(geom, 25830))
FROM municipalities_ign
WHERE nameunit = 'Siero';

-- ===== Section 4

SELECT min(ST_XMin(geom))
FROM municipalities_ign
WHERE codnut2 = 'ES12';

SELECT nameunit,
       round((ST_Area(ST_Transform(geom, 25830)) / 1000000)::numeric, 3) AS zone_30,
       round((ST_Area(ST_Transform(geom, 25829)) / 1000000)::numeric, 3) AS zone_29,
       round((ST_Area(geom::geography) / 1000000)::numeric, 3) AS ellipsoid
FROM municipalities_ign
WHERE nameunit IN ('Taramundi', 'Llanes')
ORDER BY nameunit;

SELECT nameunit,
       round(((ST_Area(ST_Transform(geom, 25830)) - ST_Area(geom::geography))
              / ST_Area(geom::geography) * 100)::numeric, 2) AS error_pct
FROM municipalities_ign
WHERE nameunit IN ('Taramundi', 'Llanes')
ORDER BY nameunit;

SELECT superficie, ST_Area(geom) / 10000 AS area_ha
FROM forest_mfe25
WHERE ogc_fid = 1;

-- ===== Section 5

SELECT round((sum(ST_Area(ST_Transform(geom, 25830))) / 1000000)::numeric, 2) AS zone_30,
       round((sum(ST_Area(geom::geography)) / 1000000)::numeric, 2) AS ellipsoid
FROM municipalities_ign
WHERE codnut2 = 'ES12';

SELECT ST_Area(geom::geography) / 1000000 AS km2
FROM municipalities_ign
WHERE nameunit = 'Siero';

-- ===== Section 6

WITH points AS (
    SELECT ST_SetSRID(ST_MakePoint(-4.85648, 43.11369), 4326) AS fire,
           ST_SetSRID(ST_MakePoint(-5.73265, 43.52991), 4326) AS plant
)
SELECT ST_Length(ST_MakeLine(fire, plant)) AS degrees,
       ST_Length(ST_Transform(ST_MakeLine(fire, plant), 25830)) AS zone_30_m,
       ST_Length(ST_MakeLine(fire, plant)::geography) AS ellipsoid_m
FROM points;

SELECT ST_Length(ST_Transform(geom, 25830))
FROM municipalities_ign
WHERE nameunit = 'Siero';

SELECT ST_Perimeter(ST_Transform(geom, 25830)) / 1000 AS km
FROM municipalities_ign
WHERE nameunit = 'Siero';

SELECT 94 * 0.04;

-- ===== Section 7

ALTER TABLE municipalities_ign
ADD COLUMN geom_25830 geometry(MultiPolygon, 25830);

UPDATE municipalities_ign
SET geom_25830 = ST_Transform(geom, 25830);

ALTER TABLE firms_2025
ADD COLUMN geom_25830 geometry(Point, 25830);

UPDATE firms_2025
SET geom_25830 = ST_Transform(geom, 25830);

SELECT f_table_name, f_geometry_column, srid, type
FROM geometry_columns
ORDER BY f_table_name, f_geometry_column;

SELECT ST_Area(geom_25830) / 1000000 AS km2
FROM municipalities_ign
WHERE nameunit = 'Siero';

SELECT ST_Distance(m.geom_25830, f.geom)
FROM municipalities_ign m, forest_mfe25 f
WHERE m.nameunit = 'Siero'
  AND f.ogc_fid = 1;

-- ===== Applying it to any data

-- ===== Programmer's tricks
