-- Lesson 2.1. A table that will not accept a mistake

-- Stop at the first error
\set ON_ERROR_STOP on

-- Start from an empty table every time we run this file
DROP TABLE IF EXISTS towers;

-- One row per tower of the 400 kV line at Puerto de Pajares
-- x, y: ETRS89 / UTM zone 30N (EPSG:25830), metres
CREATE TABLE towers (
    label            text PRIMARY KEY,  -- tower label, e.g. N06; never repeated
    sections         text,              -- section(s) of the line: N, A, B, C, S
    x                numeric,           -- easting, m
    y                numeric,           -- northing, m
    ground_z_m       numeric,           -- ground elevation at the tower base, m
    height_m         numeric,           -- tower height, m
    slope_deg        numeric,           -- terrain slope under the tower, degrees
    anchor_candidate boolean            -- may be an anchor tower: true or false
);

-- The description of the new table
\d towers
