-- From Field to Code: Spatial SQL from Scratch
-- Chapter 1. Where our data live
-- Lesson 1.2. Our workplace: check that the server answers and that PostGIS is available.
--
-- Run from the Terminal, in the folder of the repository:
--   Mac:     psql -d postgres -f code/ch01/01_02_check_server.sql
--   Windows: psql -U postgres -d postgres -f code/ch01/01_02_check_server.sql
--   Linux:   sudo -u postgres psql -d postgres -f code/ch01/01_02_check_server.sql
-- The script only reads; it can be run any number of times.

-- Stop at the first error; print long answers without the pager
\set ON_ERROR_STOP on
\pset pager off

-- Which database, which user, which port (5432)
\conninfo

-- First question to the server: its version
SELECT version();

-- Is PostGIS installed on this computer? installed_version stays empty
-- until the extension is turned on in a database.
SELECT name, default_version, installed_version
FROM pg_available_extensions
WHERE name IN ('postgis', 'postgis_raster')
ORDER BY name;
