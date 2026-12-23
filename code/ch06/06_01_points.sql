-- Lesson 6.1. Points from coordinates
-- The SQL of the lesson, in the lesson's order (built from the lesson text).

-- ===== Section 1

CREATE TABLE firms_raw (
    latitude    text,
    longitude   text,
    bright_ti4  text,
    scan        text,
    track       text,
    acq_date    text,
    acq_time    text,
    satellite   text,
    instrument  text,
    confidence  text,
    version     text,
    bright_ti5  text,
    frp         text,
    daynight    text,
    type        text
);

COPY firms_raw
FROM '/Users/<name>/projects/spatial-sql-lessons/data/viirs-snpp_2025_Spain.csv'
WITH (FORMAT csv, HEADER true);

SELECT count(*)
FROM firms_raw;

SELECT *
FROM firms_raw
LIMIT 3;

SELECT type, count(*)
FROM firms_raw
GROUP BY type
ORDER BY type;

-- ===== Section 2

-- ===== Section 3

SELECT ST_AsText(ST_MakePoint(43.52404, -5.72818));

SELECT ST_AsText(ST_MakePoint(-5.72818, 43.52404));

-- ===== Section 4

SELECT ST_SRID(ST_MakePoint(-5.72818, 43.52404));

SELECT srid, auth_name, auth_srid, srtext
FROM spatial_ref_sys
WHERE srid = 4326;

SELECT ST_AsEWKT(ST_SetSRID(ST_MakePoint(-5.72818, 43.52404), 4326));

-- ===== Section 5

CREATE TABLE firms_2025 AS
SELECT acq_date::date AS acq_date,
       acq_time,
       latitude::double precision AS latitude,
       longitude::double precision AS longitude,
       confidence,
       frp::numeric AS frp,
       type::integer AS type
FROM firms_raw;

ALTER TABLE firms_2025
ADD COLUMN geom geometry(Point, 4326);

UPDATE firms_2025
SET geom = ST_SetSRID(ST_MakePoint(longitude, latitude), 4326);

SELECT count(*), count(geom), min(ST_SRID(geom)), max(ST_SRID(geom))
FROM firms_2025;

SELECT ST_AsText(geom), ST_X(geom), ST_Y(geom), longitude, latitude
FROM firms_2025
WHERE acq_date = '2025-01-01'
  AND acq_time = '0127'
ORDER BY frp
LIMIT 3;

-- Fails on purpose: error 22023.
-- INSERT INTO firms_2025 (acq_date, geom)
-- VALUES ('2025-01-01',
--         ST_SetSRID(ST_MakeLine(ST_MakePoint(-5.7, 43.5), ST_MakePoint(-5.6, 43.4)), 4326));

-- ===== Section 6

SELECT acq_date, acq_time, type, confidence, frp, geom
FROM firms_2025
WHERE acq_date = '2025-01-01'
ORDER BY acq_time;

SELECT ST_SetSRID(ST_MakePoint(43.52404, -5.72818), 4326) AS wrong_point;

-- ===== Applying it to any data

-- ===== Programmer's tricks

SELECT ST_AsEWKT(ST_Point(-5.72818, 43.52404, 4326));
