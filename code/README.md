# Code

From lesson 1.4 on, every lesson with code has its own script here, `chNN/NN_MM_slug.sql`: the same SQL as in the lesson, in the same order. The scripts were run on PostgreSQL 18.7 with PostGIS 3.6 (Postgres.app, Mac) and checked again on PostgreSQL 18.7 with PostGIS 3.7 (Linux).

In the book we write and run SQL in DBeaver: open the script in the SQL editor connected to the book's database `pajares` and execute it as a script. The same file also runs from the command line:

```bash
psql -d pajares -f code/chNN/NN_MM_slug.sql
```

## What to know before running a script

- **Order.** Scripts build on each other: run them in the order of the lessons.
- **One step is done by hand.** In lesson 2.1 the raw table `calls_112_raw` is loaded with the DBeaver import wizard. The script `02_01_file_into_database.sql` also has the same load as commented-out SQL (`CREATE TABLE` and `COPY`), for those who rebuild the database from the scripts.
- **File paths.** `COPY` reads a file on the server's computer: replace `/Users/<name>/` with the real path (lesson 3.4 explains it for Mac, Windows and Linux). The file of lesson 6.1, `viirs-snpp_2025_Spain.csv`, is not kept in this repository: it is downloaded from NASA FIRMS, as the lesson shows (see `data/README.md`).
- **Running again.** The scripts that build tables (`02_03_own_table.sql`, `03_04_population.sql`) start with `DROP TABLE IF EXISTS` and can be run again; `04_03_changes.sql` and `05_01_steps.sql` can be run again too. `04_02_keys.sql` adds keys and links and is run once, after `04_01_joins.sql`; after it, `04_01_joins.sql` cannot be run again as it is, because `calls_112` refers to `municipality_codes` (error 2BP01 on `DROP TABLE`). `05_03_views_indexes.sql` creates a view, a materialized view and an index and is run once; after it the views depend on `calls_112`, so `02_03_own_table.sql` cannot drop that table any more (error 2BP01) until `DROP MATERIALIZED VIEW day_totals_saved;` and `DROP VIEW day_totals;` are run first. `06_01_points.sql` creates the tables `firms_raw` and `firms_2025` and is run once. `06_03_measurements.sql` adds the working column `geom_25830` (EPSG:25830) to `municipalities_ign` and `firms_2025` and is run once; the lessons of chapters 7 and 8 use this column. The other scripts only ask questions.
- **Terminal commands.** Lesson 6.2 loads the layers with `ogr2ogr` in Terminal, not in DBeaver. Its commands are in `ch06/06_02_layers.sh`, in the lesson's order, for Mac with Postgres.app; run them from the folder with the downloaded files (`lineas_limite.gpkg`, `mfe_principadodeasturias/`, see `data/README.md`). The second load of section 5 is there on purpose: without `-overwrite` it doubles the table, and the next command with `-overwrite` puts it right. The SQL checks of the lesson are in `ch06/06_02_layers.sql`.
- **Statements that fail on purpose.** Some lessons run a statement to show that the server refuses it (a duplicate key, a missing reference). In the scripts these statements are commented out, with the expected error code.
- **Warm-up tasks.** The scripts hold the SQL of the lesson itself; the warm-up tasks and their answers are on the lesson page.
- **Practice tables.** The warm-ups of lessons 2.1, 2.3 and 3.4 leave practice tables (`towers_practice`, `calls_lena`, `population_women`); `04_02_keys.sql` drops them if they exist.

## Script names in the lessons

In DBeaver each lesson saves its sheet under a short name. The repository keeps the lesson's slug:

| Lesson | Sheet in the lesson | Script here |
|---|---|---|
| 1.4 | `Script.sql` | `ch01/01_04_connection.sql` |
| 1.5 | `01_05_postgis.sql` | `ch01/01_05_our_database.sql` |
| 2.1 | `02_01_import_check.sql` | `ch02/02_01_file_into_database.sql` |
| 2.2 | `02_02_first_questions.sql` | `ch02/02_02_first_questions.sql` |
| 2.3 | `02_03_own_table.sql` | `ch02/02_03_own_table.sql` |
| 3.1 | `03_01_filters.sql` | `ch03/03_01_filters.sql` |
| 3.2 | `03_02_expressions.sql` | `ch03/03_02_expressions.sql` |
| 3.3 | `03_03_groups.sql` | `ch03/03_03_groups.sql` |
| 3.4 | `03_04_population.sql` | `ch03/03_04_population.sql` |
| 4.1 | `04_01_joins.sql` | `ch04/04_01_joins.sql` |
| 4.2 | `04_02_keys.sql` | `ch04/04_02_keys.sql` |
| 4.3 | `04_03_changes.sql` | `ch04/04_03_changes.sql` |
| 5.1 | `05_01_steps.sql` | `ch05/05_01_steps.sql` |
| 5.2 | `05_02_windows.sql` | `ch05/05_02_windows.sql` |
| 5.3 | `05_03_views_indexes.sql` | `ch05/05_03_views_indexes.sql` |
| 6.1 | `06_01_points.sql` | `ch06/06_01_points.sql` |
| 6.2 | Terminal commands; `06_02_layers.sql` | `ch06/06_02_layers.sh`, `ch06/06_02_layers.sql` |
| 6.3 | `06_03_measurements.sql` | `ch06/06_03_measurements.sql` |
| 7.1 | `07_01_where_things_are.sql` | `ch07/07_01_where_things_are.sql` |

Commands that load files into the database (`ogr2ogr`, `raster2pgsql`) are given in the lessons for Mac, Windows and Linux. Scripts are added together with their lessons.
