# Code

From lesson 1.4 on, every lesson with code has its own script here, `chNN/NN_MM_slug.sql`: the same SQL as in the lesson, in the same order. Each script runs top to bottom and is tested on PostgreSQL 18 with PostGIS 3.6.

In the book we write and run SQL in DBeaver: open the script in the SQL editor connected to the book's database and execute it as a script. The same file also runs from the command line:

```bash
psql -d pajares -f code/chNN/NN_MM_slug.sql
```

Commands that load files into the database (`ogr2ogr`, `raster2pgsql`) are given in the lessons for Mac, Windows and Linux.

Scripts are added together with their lessons.
