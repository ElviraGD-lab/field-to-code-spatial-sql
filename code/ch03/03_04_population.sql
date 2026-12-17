-- Lesson 3.4. A table from someone else in the database
-- Data: INE, "Asturias: Poblacion por municipios y sexo" (table 2886), CC BY 4.0.
-- Elaboracion propia con datos extraidos del sitio web del INE: www.ine.es
-- File: https://www.ine.es/jaxiT3/files/t/es/csv_bdsc/2886.csv
--   saved as ine_population_asturias.csv in ~/projects/spatial-sql-lessons/data/
-- A copy of the file downloaded on 16.12.2026 is in data/ine_population_asturias.csv.

-- The script can be run again: both tables are dropped and built anew from the file.
DROP TABLE IF EXISTS population;
DROP TABLE IF EXISTS population_raw;

-- Step 2. Raw table: every column is text, nothing is guessed
CREATE TABLE population_raw (
    municipio text,
    sexo      text,
    periodo   text,
    total     text
);

-- Step 3. The server reads the file itself.
-- Change the path to the full path of the file on your computer.
COPY population_raw
FROM '/Users/<name>/projects/spatial-sql-lessons/data/ine_population_asturias.csv'
WITH (FORMAT csv, DELIMITER ';', HEADER true);
-- expected: 7347 rows

-- Step 4. Look at the table with totals
SELECT sexo, count(*) AS n_rows
FROM population_raw
GROUP BY sexo
ORDER BY sexo;

SELECT count(DISTINCT periodo) AS n_years,
       min(periodo) AS first_year,
       max(periodo) AS last_year,
       count(DISTINCT municipio) AS n_municipios
FROM population_raw;

-- Step 5. Traps
-- total row: code that is not five characters long
SELECT municipio, count(*) AS n_rows
FROM population_raw
WHERE length(split_part(municipio, ' ', 1)) <> 5
GROUP BY municipio;

-- empty text instead of a number
SELECT periodo, count(*) AS n_rows
FROM population_raw
WHERE total = ''
GROUP BY periodo;

-- dot as thousands separator
-- SELECT CAST('1.476' AS integer) AS as_integer;   -- ERROR 22P02: invalid input syntax for type integer
SELECT CAST('1.476' AS numeric) AS as_numeric;      -- 1.476, no error, wrong number

SELECT replace('1.021.412', '.', '') AS no_dots,
       CAST(replace('1.021.412', '.', '') AS integer) AS as_integer;

-- Step 6. Code and name in one cell
SELECT split_part('33023 Franco, El', ' ', 1) AS ine_code,
       substr('33023 Franco, El', 7) AS name;

-- Step 7. Clean table
CREATE TABLE population (
    ine_code     text    NOT NULL,
    municipality text    NOT NULL,
    year         integer NOT NULL,
    population   integer CHECK (population >= 0)
);

SELECT 78 * 31 AS expected_rows;

INSERT INTO population (ine_code, municipality, year, population)
SELECT split_part(municipio, ' ', 1),
       substr(municipio, 7),
       CAST(periodo AS integer),
       CAST(replace(NULLIF(total, ''), '.', '') AS integer)
FROM population_raw
WHERE sexo = 'Total'
  AND length(split_part(municipio, ' ', 1)) = 5;
-- expected: 2418 rows

-- Step 8. Check against the source
SELECT count(*) AS n_rows,
       count(population) AS with_population,
       count(DISTINCT ine_code) AS n_municipalities,
       min(year) AS first_year,
       max(year) AS last_year
FROM population;

SELECT sum(population) AS sum_of_municipalities
FROM population
WHERE year = 2026;

SELECT total AS province_total
FROM population_raw
WHERE municipio = '33 Asturias'
  AND sexo = 'Total'
  AND periodo = '2026';

SELECT year, population
FROM population
WHERE municipality = 'Lena'
  AND year IN (1996, 2026)
ORDER BY year;

-- Exercise: men + women = total for Lena, 2026
SELECT sexo,
       CAST(replace(total, '.', '') AS integer) AS people
FROM population_raw
WHERE municipio = '33033 Lena'
  AND periodo = '2026'
ORDER BY sexo;

SELECT 5096 + 5464 AS men_plus_women;
