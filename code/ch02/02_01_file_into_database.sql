-- Lesson 2.1. The file comes into the database
-- Database: pajares.
-- The table calls_112_raw is loaded with the DBeaver import wizard (Tables > Import Data, CSV,
-- column delimiter ";", encoding utf-8, header on top) from data/sepa_112_trees_powerlines_2012_2026.csv.
-- Data: Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) - 112 Asturias. Extracción de 19/11/2026.

-- The same table can be built with commands instead of the wizard, for example to rebuild
-- the whole database from these scripts. FORCE_NOT_NULL keeps empty localities as empty
-- text, exactly as the wizard loads them. The path is seen from the server (lesson 3.4).
-- DROP TABLE IF EXISTS calls_112_raw;
-- CREATE TABLE calls_112_raw (
--     fecha              varchar(50),
--     concejo            varchar(50),
--     localidad          varchar(50),
--     tipo_incidencia    varchar(50),
--     numero_incidencias integer
-- );
-- COPY calls_112_raw
-- FROM '/Users/<name>/projects/spatial-sql-lessons/data/sepa_112_trees_powerlines_2012_2026.csv'
-- WITH (FORMAT csv, DELIMITER ';', HEADER true, FORCE_NOT_NULL (localidad));

-- Check against the data sheet: 32847 rows, 35461 incidents.
SELECT count(*) AS n_rows, sum(numero_incidencias) AS n_incidents FROM calls_112_raw;

-- Task: 78 municipalities.
SELECT count(DISTINCT concejo) AS n_concejos FROM calls_112_raw;
