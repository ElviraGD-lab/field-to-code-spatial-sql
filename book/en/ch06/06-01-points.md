---
title: "Lesson 6.1. Points from coordinates"
site:
  hide_footer_links: true
---

Until now a place in our database has been only a name: the municipality of Lena, the locality CAMPOMANES. The server did not know where this is on the Earth and could not say what is near and what is far. Today the first data with coordinates come into the database: points where a satellite saw heat. We learn to turn two numbers, latitude and longitude, into a point that the server understands as a place, and for the first time we see our data on a map.

## What we already know

**Where we are in the book.** The second part of the book begins: space in the database. The span record sheet that the whole book leads to is made up entirely of questions about place: how many calls there were near the span, what forest is around it, how far the road is, whether there was a fire in the strip along the line. Such questions cannot be answered with names: "near" and "inside" are about coordinates. So first we need the server to be able to store a place. The simplest place is a point. We start with it: later, lines (our power line) and polygons (municipalities, forest plots) are built from points.

**What we already have.** The `pajares` database with the PostGIS extension: we installed it when we created the database, and at that time we also saw the table of coordinate reference systems, `spatial_ref_sys`. We can load someone else's file with the command `COPY` into a raw table where everything is text, and then build a clean table with the right types from it. We can create a table from the answer of a note (`CREATE TABLE … AS`), add a column (`ALTER TABLE`) and fill it (`UPDATE`).

**What we cannot do yet.** Tell the server that two numbers are one place on the Earth. Without this it will not answer a single question about "where".

**What we do today and why.** We load the heat hotspots that a satellite saw over Spain in 2025. We find out what a geometry is, how to make a point from latitude and longitude without swapping them, what a coordinate reference system (SRID) is and how to read a point by eye (WKT). At the end we make a column that holds only points, and look at them on a map.

We run the notes in DBeaver on a new sheet for the `pajares` database: in **Connections** we select **pajares**, then **SQL ▾ → New SQL script**. One note is one grey block and one press of `⌘↩` with the cursor inside it. We leave a blank line between notes, and no blank lines inside a note. The lesson creates two new tables in the database: the raw `firms_raw` and the clean `firms_2025` with a column of points. It does not change the tables of earlier lessons.

## Preparing the data

Our points come from NASA's **FIRMS** system (Fire Information for Resource Management System). It collects the heat hotspots that satellites see and gives them out free of charge. We take the yearly file for Spain for 2025 from the VIIRS instrument on the Suomi NPP satellite.

1. We open the address https://firms.modaps.eosdis.nasa.gov/data/country/viirs-snpp/2025/viirs-snpp_2025_Spain.csv in the browser. The browser will not show a page but will download the file `viirs-snpp_2025_Spain.csv` straight into the **Downloads** folder. Its size is about 2.4 megabytes.
2. In Finder we move the file to the book's data folder, `~/projects/spatial-sql-lessons/data/`. We do not change the name: from now on in the book this file is called only `viirs-snpp_2025_Spain.csv`. The name shows everything: the instrument (VIIRS), the satellite (S-NPP), the year and the country.
3. We get the full path to the file, as we did for the population file: we select the file in Finder, right-click it and hold down `⌥` (Option). The menu gains the item **Copy "viirs-snpp_2025_Spain.csv" as Pathname**. The path goes to the clipboard; we will need it in section 1.

The file is a CSV table: the columns are separated by commas, and the first line holds the column names. If we open it in any text editor, the first lines look like this:

```text
latitude,longitude,bright_ti4,scan,track,acq_date,acq_time,satellite,instrument,confidence,version,bright_ti5,frp,daynight,type
43.52404,-5.72818,300.72,0.41,0.61,2025-01-01,0127,N,VIIRS,n,2,276.45,3.89,N,2
43.52613,-5.73577,347.92,0.41,0.61,2025-01-01,0127,N,VIIRS,n,2,280.28,11.24,N,2
```

## 1. What does one line of the file record?

First we put the file into the database as it is, guessing nothing: a raw table with all columns as text. We take the column names from the first line of the file.

```sql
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
```

`Updated Rows 0`: the table is created and has no rows yet.

Now we ask the server to read the file. In place of `<name>` we paste the whole path from the clipboard, between single quotes.

```sql
COPY firms_raw
FROM '/Users/<name>/projects/spatial-sql-lessons/data/viirs-snpp_2025_Spain.csv'
WITH (FORMAT csv, HEADER true);
```

- `FORMAT csv`: "this is a CSV file". The default delimiter for CSV is a comma, as in our file, so there is no need to write `DELIMITER`.
- `HEADER true`: "the first line is the column names, not data".

`Updated Rows 30751`. We check against the rows of the table:

```sql
SELECT count(*)
FROM firms_raw;
```

`30751`. We look at the first rows:

```sql
SELECT *
FROM firms_raw
LIMIT 3;
```

Three rows, the same as in the file: latitude `43.52404`, longitude `-5.72818`, date `2025-01-01`, time `0127` and so on.

What does one row mean? A satellite flies over Spain and looks at the Earth in small squares, **pixels**, about 375 by 375 metres. If a pixel is much hotter than its surroundings, the instrument marks it as a hotspot. One line of the file is one such pixel in one pass. We go through the columns we will need [3]:

| column | what it means |
|---|---|
| `latitude`, `longitude` | latitude and longitude of the **centre of the pixel**, not of the exact place of the fire |
| `acq_date` | date of the pass |
| `acq_time` | time of the pass in Coordinated Universal Time (UTC): `0127` is 01:27 |
| `confidence` | how sure the instrument is: `l` low confidence, `n` nominal, `h` high |
| `frp` | the radiative power of the fire in the pixel, in megawatts |
| `daynight` | `D` by day, `N` by night |
| `type` | what it is, according to the service: `0` probably burning vegetation; `2` another static heat source on land; `3` over water [4] |

The last column matters. Not every point is a forest fire. We count:

```sql
SELECT type, count(*)
FROM firms_raw
GROUP BY type
ORDER BY type;
```

`0` 27,444, `2` 3,292, `3` 15. About one point in ten is not vegetation but a static heat source: this is how the instrument sees places that are hot all the time, for example large industrial furnaces. We will remember this: when we count fires near the line, such points will have to be set apart.

**Rule.** One line of a FIRMS file is a pixel of about 375 metres in which the satellite saw heat in one pass. The coordinates are the centre of the pixel, not the place of the fire. And not every line is a fire: the column `type` says so.

## 2. Are two numbers already a place?

Each row has a latitude and a longitude. It seems that this is enough.

**First thought:** we already have the place. We make the columns numbers, and the server will be able to work with the coordinates.

We think about what we will ask in the project: which hotspots lie *inside* the municipality of Lena, which are *closer than 500 metres* to the line, *how many metres* it is from a hotspot to a tower. For the server, `43.52404` and `-5.72818` are two separate numbers, like a pupil's age and height. It can add and compare them, but it does not know that together they mean one place on the globe. It does not know that `-5.7` is degrees and not metres. It has no words "inside" and "near" for two numbers.

We need a data type in which one value is a whole place. In PostGIS it is called **geometry**.

**In short:** a geometry is one value that describes a shape in space: a point, a line or a polygon.

We compare this with an address on an envelope. A street, a house number and a town written on three separate scraps of paper are not yet an address: the postman will not understand that they go together. An address is all of it together on one envelope. A geometry is such an envelope for coordinates.

The type `geometry` and the functions for working with it appeared in the database when we installed the PostGIS extension. The names of these functions start with `ST_` (spatial type).

**Rule.** Two columns of numbers are not yet a place. A place in the database is a value of the type `geometry`.

## 3. How do we make a point from two numbers?

A point is made from two numbers by the function `ST_MakePoint`. We take the first line of the file: latitude 43.52404, longitude -5.72818.

**First thought:** we always say "latitude and longitude", so that is how we write it: latitude first.

```sql
SELECT ST_AsText(ST_MakePoint(43.52404, -5.72818));
```

`ST_AsText` shows a geometry as text that a person can read. The answer:

```text
POINT(43.52404 -5.72818)
```

This is the **WKT** (well-known text) form: the word `POINT` and, in brackets, two numbers separated by a space, `x` and `y`.

**In short:** WKT is the text form of a geometry: the type of shape and its coordinates, for example `POINT(x y)`.

We recall a graph at school. `x` is the horizontal axis, right and left. `y` is the vertical one, up and down. On a world map right and left are east and west, that is, **longitude**. Up and down are north and south, that is, **latitude**. So `x` is longitude and `y` is latitude. The PostGIS documentation says exactly this [1].

But we put the latitude in the place of `x`. The server honestly built a point at 43.5 degrees east longitude and 5.7 degrees south latitude. That is not Asturias but the Indian Ocean, east of the coast of Africa. The server gave no error: for it this is an ordinary point. The first thought was wrong, and this is one of the most common mistakes in working with maps.

The right way is longitude first:

```sql
SELECT ST_AsText(ST_MakePoint(-5.72818, 43.52404));
```

The answer:

```text
POINT(-5.72818 43.52404)
```

The minus in the longitude means "west of Greenwich": Asturias lies west of the prime meridian.

**Rule.** In `ST_MakePoint` the first value is `x`, the longitude, and the second is `y`, the latitude. We say "latitude and longitude", but we write them the other way round.

## 4. Does the server know these are degrees on the Earth?

We have a point. But numbers alone are not enough: `-5.72818` could be degrees, metres or squares in an exercise book. We ask the server which coordinate reference system our point is in. The function `ST_SRID` tells us:

```sql
SELECT ST_SRID(ST_MakePoint(-5.72818, 43.52404));
```

`0`. Zero means "unknown". The server does not know which Earth these numbers refer to, or in what units.

The number of a coordinate reference system is called the **SRID** (spatial reference identifier). We have met such a number before: 25830, metres in zone 30 for Spain. The FIRMS coordinates are degrees of latitude and longitude in the **WGS 84** system [3]. This is the same system GPS works in. Its number is 4326. We look it up in the table of coordinate reference systems:

```sql
SELECT srid, auth_name, auth_srid, srtext
FROM spatial_ref_sys
WHERE srid = 4326;
```

One row: `4326`, `EPSG`, `4326`, and the description `srtext` starts with the words `GEOGCS["WGS 84"`. `GEOGCS` means "geographic coordinate system": degrees on the ellipsoid of the Earth. `EPSG` is the organisation that keeps the common list of such systems; all programs know the systems by its numbers.

**In short:** an SRID is the number of a coordinate reference system; it says on which Earth and in what units the coordinates of a point are written.

It is like units in a physics problem. The answer "15" without units means nothing: 15 metres, 15 kilometres or 15 seconds? The SRID is the units and the starting point for coordinates.

We tell the server that our point is in system 4326. `ST_SetSRID` does this:

```sql
SELECT ST_AsEWKT(ST_SetSRID(ST_MakePoint(-5.72818, 43.52404), 4326));
```

`ST_AsEWKT` is the same WKT text, but together with the SRID (the E stands for extended):

```text
SRID=4326;POINT(-5.72818 43.52404)
```

Now the point has everything: its coordinates and the system in which to read them.

`ST_SetSRID` does not recalculate the coordinates. It only writes the number of the system on the point. If we give the wrong number, the server will believe us and calculate wrongly. So we always take the SRID from the description of the data, and never guess it.

**Rule.** A point without an SRID is numbers without units. We set the number of the system with `ST_SetSRID` as soon as we make the point, and take it from the description of the data: for the latitude and longitude of GPS and satellites it is 4326.

## 5. How do we store points in a table?

Now we make the clean table. First the ordinary columns with the right types, as we did for the population:

```sql
CREATE TABLE firms_2025 AS
SELECT acq_date::date AS acq_date,
       acq_time,
       latitude::double precision AS latitude,
       longitude::double precision AS longitude,
       confidence,
       frp::numeric AS frp,
       type::integer AS type
FROM firms_raw;
```

- `::date`, `::numeric`, `::integer`: "read this text as a date, a number, a whole number".
- `double precision` is a floating-point number. This is the form in which PostGIS takes coordinates.

`Updated Rows 30751`.

Now we add a column for the points:

```sql
ALTER TABLE firms_2025
ADD COLUMN geom geometry(Point, 4326);
```

- `geom` is the name of the column. Many databases call the geometry column this, and we will call it so throughout the book.
- `geometry(Point, 4326)` is not just any geometry but **only points** and **only in system 4326**. This is a rule of the column, like `NOT NULL` or `CHECK`: the server will not let a line, or a point in another system, into the column.

`Updated Rows 0`: the column has appeared but is still empty. We fill it with points from the latitude and longitude of each row:

```sql
UPDATE firms_2025
SET geom = ST_SetSRID(ST_MakePoint(longitude, latitude), 4326);
```

Longitude first, latitude second, system 4326. `Updated Rows 30751`.

We check that every row has a point and that they are all in one system:

```sql
SELECT count(*), count(geom), min(ST_SRID(geom)), max(ST_SRID(geom))
FROM firms_2025;
```

`30751`, `30751`, `4326`, `4326`: there are no empty points, and all are in system 4326.

And we read the points back. `ST_X` returns the `x` of a point, `ST_Y` the `y`:

```sql
SELECT ST_AsText(geom), ST_X(geom), ST_Y(geom), longitude, latitude
FROM firms_2025
WHERE acq_date = '2025-01-01'
  AND acq_time = '0127'
ORDER BY frp
LIMIT 3;
```

In each row `ST_X` equals the longitude and `ST_Y` the latitude. For example, the first row: `POINT(-5.73265 43.52991)`, `-5.73265`, `43.52991`, `-5.73265`, `43.52991`. The points have been made correctly.

We test the rule of the column. We try to put into it a line, a geometry made of two points (`ST_MakeLine`):

```sql
INSERT INTO firms_2025 (acq_date, geom)
VALUES ('2025-01-01',
        ST_SetSRID(ST_MakeLine(ST_MakePoint(-5.7, 43.5), ST_MakePoint(-5.6, 43.4)), 4326));
```

The server answers:

```text
SQL Error [22023]: ERROR: Geometry type (LineString) does not match column type (Point)
```

In plain words: the geometry type, a line, does not match the column type, a point. The row is not added: the column protects us from mix-ups.

**Rule.** We store points in a column `geometry(Point, 4326)`: it holds only points and only in one coordinate reference system. Once the column is made, we check at once that every row has a point and that `ST_X` and `ST_Y` agree with the longitude and the latitude.

## 6. Where are these points on the map?

The numbers have been checked. But the main check of a place is by eye, on a map. We take the points of the first day of the year:

```sql
SELECT acq_date, acq_time, type, confidence, frp, geom
FROM firms_2025
WHERE acq_date = '2025-01-01'
ORDER BY acq_time;
```

14 rows. The first five have the time `0127`, type `2`, and almost the same coordinates: about 43.52 degrees latitude and -5.73 degrees longitude.

DBeaver can show geometry on a map [5]. DBeaver shows the answer of a note in one of several views: **Grid**, a table, and **Text**, plain text. When the answer has a geometry column, a third view appears: **Spatial**, a map. The views are switched with the vertical tabs **Grid**, **Text** and **Spatial** at the left edge of the answer panel. We click **Spatial**: a map appears instead of the table, and our points are on it. Below the map there is a list of basemaps, the background maps on which DBeaver puts the points; ours is set to **OpenStreetMap**. Next to it is the coordinate reference system of the map: **EPSG:4326**, the same as that of our points. We go back to the table with the **Grid** tab.

![Fig. 1. The Spatial tab (1), the points of the first day in Gijón (2), the list of basemaps (3). Basemap © OpenStreetMap contributors.](../../images/ch06/06-01-01-spatial.png)

The map shows that eight points of the first day lie almost in one place: in Gijón, not far from the coast. The satellite saw this place twice in the night, at 01:27 and at 03:08. On the basemap this place is labelled "Acería de Veriña – ArcelorMittal": it is a steelworks, not a forest. Here it is, that type `2`, a static heat source: the furnaces of the works are hot all the time, so the satellite marks this place again and again. The other six points are in the centre and south of Spain; to see them, we zoom out with the **−** button.

And now we look on the map at the mistake from section 3, the point with latitude and longitude swapped:

```sql
SELECT ST_SetSRID(ST_MakePoint(43.52404, -5.72818), 4326) AS wrong_point;
```

On the map the point appears in the Indian Ocean, far from Spain. The map shows at once what the numbers hide.

**Rule.** Once we have made points, we look at them on a map. A point in the ocean or on another continent almost always means that latitude and longitude have been swapped.

## Applying it to any data

Every time the data have coordinates, we ask ourselves:

1. **Which columns hold the coordinates, and what do they mean?** We read the description of the data: the centre of a pixel, the position of an instrument, an address. How exact the point is depends on this.
2. **Which coordinate reference system?** We take it from the description of the data and do not guess. Degrees of latitude and longitude from GPS and satellites are 4326.
3. **Which is `x` and which is `y`?** `x` is longitude, `y` is latitude: `ST_SetSRID(ST_MakePoint(longitude, latitude), 4326)`.
4. **Where do we store them?** In a column `geometry(Point, SRID)`, so that nothing foreign gets in.
5. **How do we check?** The number of points, `ST_SRID`, `ST_X` and `ST_Y` against the source columns, and the map.

## We save the sheet

`⌘S` → right-click the tab → **Rename File** → `06_01_points.sql`.

## Programmer's tricks

Since PostGIS 3.2 a point with a coordinate reference system can be made with one function: `ST_Point(x, y, srid)` [2]. It is the same as `ST_SetSRID(ST_MakePoint(x, y), srid)`, only shorter:

```sql
SELECT ST_AsEWKT(ST_Point(-5.72818, 43.52404, 4326));
```

`SRID=4326;POINT(-5.72818 43.52404)`: the same point. We have PostGIS 3.6, so this form works. In older databases, with PostGIS below 3.2, there is only `ST_SetSRID(ST_MakePoint(…))`, so it is useful to know both. The order is the same: longitude first.

## Worth knowing

The VIIRS instrument on the Suomi NPP satellite first saw fires on 19 January 2012, the day it was put into service [6]. Our table of 112 calls starts in the summer of that same year, 2012. So for every year of our calls table there are also hotspots from this satellite: two independent records of what happened in Asturias, from the people who called and from orbit.

## Possible errors

**`function st_makepoint(text, text) does not exist`, code `42883`.** The columns of the raw table were passed to `ST_MakePoint`, and everything there is text. First we turn the text into a number: `latitude::double precision`.

**A point in the ocean or at the other end of the world.** Latitude and longitude have been swapped. In `ST_MakePoint` the longitude comes first.

**`ST_SRID` returns `0`.** The point was made without `ST_SetSRID`. The server does not know its coordinate reference system.

**`Geometry type (LineString) does not match column type (Point)`, code `22023`.** Someone is trying to put another shape into a column for points. We check that we are putting in a point.

**`Geometry SRID (25830) does not match column SRID (4326)`.** The point is in a different coordinate reference system from the column. The number of the system must match the number in the column's type.

**`could not open file … for reading: No such file or directory`.** The path in `COPY` is wrong. We take the path from Finder with **Copy … as Pathname**, whole, between single quotes.

## What we understood

A place in the database is not two numbers but one value of the type `geometry`.

- A FIRMS row is a pixel of about 375 metres in which the satellite saw heat; the coordinates are the centre of the pixel, and the column `type` says whether it is a fire or a static heat source.
- A point is made by `ST_MakePoint(x, y)`: `x` is longitude, `y` is latitude. If we swap them, the point moves to the ocean without any error.
- The SRID is the number of a coordinate reference system. Without it a point is numbers without units. We set it with `ST_SetSRID` and take it from the description of the data: the latitude and longitude of GPS and satellites are 4326 (WGS 84).
- WKT is the text of a geometry that a person can read: `POINT(-5.72818 43.52404)`. `ST_AsText` shows it, and `ST_AsEWKT` shows it together with the SRID.
- We store points in a column `geometry(Point, 4326)` and check them: the number of points, the SRID, `ST_X` and `ST_Y`, and the map.

Next we will bring municipal boundaries and other map layers into the database, and will be able to ask how many hotspots there were inside Lena and what lies near the line.

## Three questions

**1. Why does the longitude come first in `ST_MakePoint`?**

:::{dropdown} Answer

`ST_MakePoint(x, y)` takes `x` first, then `y`. On a map `x` is the east–west direction, that is, longitude, and `y` is north–south, that is, latitude.
:::

**2. What changes if we make a point without `ST_SetSRID`?**

:::{dropdown} Answer

The point will have SRID 0, "unknown". The coordinates stay the same, but the server will not know that they are degrees of latitude and longitude on the Earth, and will not be able to work out distances correctly or compare the point with points in other systems.
:::

**3. Why is a column `geometry(Point, 4326)` better than a column of plain `geometry`?**

:::{dropdown} Answer

It has two rules: only points, and only system 4326. The server will not let a line, or a point in another coordinate reference system, into it, and things that cannot be compared will not end up in one column.
:::

## Warm-up

The first five tasks go through the steps of the lesson on the same table, `firms_2025`.

**4. How many points are there in which the instrument has high confidence (`confidence = 'h'`)?**

:::{dropdown} Answer

```sql
SELECT count(*)
FROM firms_2025
WHERE confidence = 'h';
```

`3020`.
:::

**5. Where and when did the satellite see the most powerful hotspot of the year? Show the point as WKT text.**

:::{dropdown} Answer

```sql
SELECT acq_date, acq_time, frp, ST_AsText(geom)
FROM firms_2025
ORDER BY frp DESC NULLS LAST
LIMIT 1;
```

`2025-08-18`, `0316`, `1147.04`, `POINT(-4.85648 43.11369)`: in the night of 18 August, with a power of 1,147 megawatts.
:::

**6. Check this point: do `ST_X` and `ST_Y` agree with the longitude and latitude, and what is its SRID?**

:::{dropdown} Answer

```sql
SELECT ST_X(geom), ST_Y(geom), longitude, latitude, ST_SRID(geom)
FROM firms_2025
WHERE acq_date = '2025-08-18'
  AND acq_time = '0316'
  AND frp = 1147.04;
```

`-4.85648`, `43.11369`, `-4.85648`, `43.11369`, `4326`: everything agrees.
:::

**7. What will `ST_AsEWKT` show if latitude and longitude are swapped in this point?**

:::{dropdown} Answer

```sql
SELECT ST_AsEWKT(ST_SetSRID(ST_MakePoint(latitude, longitude), 4326))
FROM firms_2025
WHERE acq_date = '2025-08-18'
  AND acq_time = '0316'
  AND frp = 1147.04;
```

`SRID=4326;POINT(43.11369 -4.85648)`: 43 degrees east longitude, the Indian Ocean. The server does not object; only the map, or we ourselves, can check it.
:::

**8. How many points are there in each month of 2025?**

:::{dropdown} Answer

```sql
SELECT extract(month FROM acq_date)::int AS month, count(*)
FROM firms_2025
GROUP BY month
ORDER BY month;
```

12 rows. The most are in August: `21161` points. That is more than two thirds of the whole year.
:::

The last three tasks are on what we learnt earlier.

**9. On which day of 2025 did the satellite see the most hotspots?**

:::{dropdown} Answer

```sql
SELECT acq_date, count(*) AS points
FROM firms_2025
GROUP BY acq_date
ORDER BY points DESC
LIMIT 1;
```

`2025-08-17`, `3520` points.
:::

**10. What share of all the year's points came from August? Work it out with a window function.**

:::{dropdown} Answer

We work out the window in one step and pick August in the next: `WHERE` runs before the window, and if we picked August straight away, the window would see only August.

```sql
WITH months AS (
    SELECT extract(month FROM acq_date)::int AS month, count(*) AS points
    FROM firms_2025
    GROUP BY month
),
shares AS (
    SELECT month, points,
           round(points * 100.0 / sum(points) OVER (), 1) AS share
    FROM months
)
SELECT month, points, share
FROM shares
WHERE month = 8;
```

`8`, `21161`, `68.8`: August gave 68.8% of all the points of the year.
:::

**11. How does the server look for the points of one day, 1 January? Look at the plan, set up an index on the date and look again.**

:::{dropdown} Answer

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM firms_2025
WHERE acq_date = '2025-01-01';
```

`Seq Scan on firms_2025`, 14 rows found, `Rows Removed by Filter: 30737`: there is no index, and the server goes through the whole table.

```sql
CREATE INDEX firms_2025_acq_date_idx
ON firms_2025 (acq_date);
```

`Updated Rows 0`.

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM firms_2025
WHERE acq_date = '2025-01-01';
```

Now the plan shows `Bitmap Index Scan on firms_2025_acq_date_idx`, the same 14 rows and not one thrown away.
:::

## Sources

1. PostGIS Documentation, ST_MakePoint – https://postgis.net/docs/ST_MakePoint.html (checked 23.12.2026).
2. PostGIS Documentation, ST_Point – https://postgis.net/docs/ST_Point.html (checked 23.12.2026).
3. NASA LANCE, VIIRS (S-NPP) I Band 375 m Active Fire Product, VNP14IMGTDL_NRT: description of the columns – https://modaps.modaps.eosdis.nasa.gov/services/about/products/viirs-land-c2-nrt/vnp14imgtdl_nrt.html; NASA Earthdata, Active Fire Data Attributes for MODIS and VIIRS – https://www.earthdata.nasa.gov/data/tools/firms/active-fire-data-attributes-modis-viirs; LANCE FIRMS, Active Fire Text Files Readme: "If adding data to a GIS, please use the WGS84 coordinate system" – https://nrt3.modaps.eosdis.nasa.gov/archive/FIRMS/README.pdf (checked 23.12.2026).
4. NASA LANCE, VIIRS (NOAA-21) 375 m Active Fire, VJ214IMGTDL_NRT: values of the Type column – https://www.earthdata.nasa.gov/learn/find-data/near-real-time/firms/vj214imgtdlnrt (checked 23.12.2026).
5. DBeaver Documentation, Working with Spatial/GIS data – https://dbeaver.com/docs/dbeaver/Working-with-Spatial-GIS-data/ (checked 23.12.2026).
6. W. Schroeder, L. Giglio, VIIRS Collection 2 Active Fire 375 m Product User's Guide, version 1.2, June 2025 – https://www.earthdata.nasa.gov/s3fs-public/2025-06/VIIRS_C2_AF-375m_User_Guide_1.2.pdf (checked 23.12.2026).
7. Data: NASA FIRMS, VIIRS S-NPP, yearly file for Spain for 2025 – https://firms.modaps.eosdis.nasa.gov/data/country/viirs-snpp/2025/viirs-snpp_2025_Spain.csv (downloaded 23.12.2026; 30,751 rows). «We acknowledge the use of data and/or imagery from NASA's Fire Information for Resource Management System (FIRMS) (https://earthdata.nasa.gov/firms), part of NASA's Land, Atmosphere Near real-time Capability for Earth observations (LANCE) (https://earthdata.nasa.gov/lance) and NASA's Earth Science Data and Information System (ESDIS).»
