-- Lesson 2.1. The file comes into the database
-- Database: pajares.
-- The table calls_112_raw is loaded with the DBeaver import wizard (Tables > Import Data, CSV,
-- column delimiter ";", encoding utf-8, header on top) from data/sepa_112_trees_powerlines_2012_2026.csv.
-- Data: Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) - 112 Asturias. Extracción de 19/11/2026.

-- Check against the data sheet: 32847 rows, 35461 incidents.
SELECT count(*) AS n_rows, sum(numero_incidencias) AS n_incidents FROM calls_112_raw;

-- Task: 78 municipalities.
SELECT count(DISTINCT concejo) AS n_concejos FROM calls_112_raw;
