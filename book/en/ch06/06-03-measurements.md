---
title: "Lesson 6.3. Coordinates and measurements"
---

The database already holds three layers: fire points, municipalities and forest. But each layer is written in its own coordinate reference system, and the server refuses to compare them with each other. Today we learn to transform coordinates from one system into another, to measure areas and lengths in real metres, and we choose one system in which the whole of our Asturias will be counted in the same way.

## What we already know

**Where we are in the book.** The span record sheet is made up entirely of measurements: how many metres it is from a tower to the forest, what area of forest lies in the strip along the line, how far away a fire was. The answer to such questions is a number in metres or hectares. Until now we have only put layers into the database; today we start measuring. This is the last step of preparation: after it we start asking what lies where and what is near.

**What we already have.** Three layers in the `pajares` database:

| table | what it holds | column | system |
|---|---|---|---|
| `firms_2025` | 30,751 fire points of 2025 | `geom` | 4326, degrees, WGS 84 |
| `municipalities_ign` | 8,132 municipalities of Spain | `geom` | 4258, degrees, ETRS89 |
| `forest_mfe25` | 33,726 forest patches of Asturias | `geom` | 25830, metres, ETRS89, UTM zone 30 |

We know that the SRID is the number of a coordinate reference system, and we check it in `geometry_columns`. We know that `ST_SetSRID` only writes the number on a shape and does not recalculate the coordinates. We have seen the server refuse to work out the distance between shapes with different numbers: the error `Operation on mixed SRID geometries`. And we remember that one degree of latitude is about 111 kilometres.

**What we cannot do yet.** Get the area of a municipality in square kilometres or a distance in metres. And compare two layers that have different coordinate reference systems.

**What we do today and why.** We find out what the server measures when the coordinates are in degrees. We learn to transform coordinates with the function `ST_Transform` and to measure with the functions `ST_Area`, `ST_Length` and `ST_Perimeter`. We see why it was agreed to count the whole of Asturias in system 25830, although its west lies in another zone, and what this costs in per cent. We get to know the type `geography`, which measures directly on the ellipsoid of the Earth, and compare its numbers with the official statistics of Asturias. At the end we add columns in system 25830 to the layers, and for the first time the server can compare a municipality with the forest.

We run the notes in DBeaver on a new sheet for the `pajares` database: in **Connections** we select **pajares**, then **SQL ▾ → New SQL script**. One note is one grey block and one press of `⌘↩` with the cursor inside it; we leave a blank line between notes. The lesson adds a new column to each of the tables `municipalities_ign` and `firms_2025`; it does not change the old columns.

## 1. What is the area of Siero?

We start with the simplest question. The area of a shape is worked out by the function `ST_Area` [1].

**First thought:** `ST_Area` will return the area of Siero in square metres or kilometres.

```sql
SELECT ST_Area(geom)
FROM municipalities_ign
WHERE nameunit = 'Siero';
```

The answer:

```text
0.023437814540591222
```

Two hundredths of what? The server does not know what the Earth is or what metres are. It sees a shape whose vertices are written as numbers `x` and `y`, and honestly works out the area in the same units. The units of the layer `municipalities_ign` are degrees. So the answer is 0.023 "square degrees". The first thought is wrong: there are no metres or kilometres here.

**In short:** a measuring function answers in the units of the shape's coordinate reference system. If the shape is in degrees, the answer is in degrees.

**Rule.** Before measuring, we look at the units of the shape. A measurement in degrees is not an area or a length on the ground.

## 2. Can degrees be turned into metres with one multiplier?

Perhaps multiplying is enough? One degree of latitude is about 111 kilometres.

**First thought:** a square degree is a square of 111 by 111 kilometres. We multiply 0.023 by 111 · 111 and get square kilometres.

We picture a globe. The lines of latitude, the parallels, run across, and the distance between neighbouring parallels is almost the same everywhere: about 111 kilometres per degree. But the lines of longitude, the meridians, meet at the poles, like the segments of an orange. At the equator there are 111 kilometres between neighbouring meridians, at the pole zero. At the latitude of Asturias, about 43 degrees, it is somewhere in between. How much exactly? The distance between meridians shrinks with the cosine of the latitude. We ask the server, our calculator:

```sql
SELECT round((111 * cos(radians(43)))::numeric, 1);
```

- `radians(43)` turns 43 degrees into radians: the function `cos` expects the angle in radians.
- `cos(…)` is the cosine.
- `::numeric` and `round(…, 1)` round to one decimal place. The function `round` with a number of places works only with the type `numeric`, so we first cast to it.

The answer is `81.2`. In Asturias one degree of longitude is about 81 kilometres, not 111. So our "square degree" is not a square but a rectangle of 111 by 81 kilometres. In Madrid, further south, it is wider, in Paris narrower. The first thought is wrong: there is no single multiplier for the whole Earth, and even for Asturias alone it would be inaccurate.

**Rule.** Degrees cannot be turned into metres with one number: the length of a degree of longitude depends on the latitude. To measure in metres, the coordinates have to be transformed.

## 3. How do we transform coordinates into metres?

Coordinates are transformed from one system into another by the function **`ST_Transform`** [2]. We give it a shape and the number of the new system. We take the FIRMS point at the steelworks in Gijón, whose degrees we know:

```sql
SELECT ST_AsText(geom), ST_AsText(ST_Transform(geom, 25830))
FROM firms_2025
WHERE acq_date = '2025-01-01'
  AND acq_time = '0127'
ORDER BY frp
LIMIT 1;
```

The answer:

```text
POINT(-5.73265 43.52991)    POINT(279185.4098028926 4823291.243000207)
```

The same point on the ground, but different numbers. In system 25830 it stands at 279,185 metres in `x` and 4,823,291 metres in `y`. What metres are these? System 25830 is the **UTM** projection (Universal Transverse Mercator), zone 30. The Earth is cut into strips, zones, 6 degrees of longitude wide, and each strip is unrolled onto a flat sheet. Zone 30 runs from 6 degrees west longitude to zero, and its middle is the meridian 3 degrees west [3]. To avoid negative numbers on the sheet, the middle of the zone was given `x` = 500,000 metres. And `y` is metres from the equator.

We check this. A point at the same latitude but exactly on the meridian 3 degrees west should get `x` = 500,000:

```sql
SELECT ST_AsText(ST_Transform(ST_SetSRID(ST_MakePoint(-3, 43.52991), 4326), 25830));
```

The answer:

```text
POINT(499999.9999999993 4819663.135777954)
```

500,000 metres, to within millionths. Our point in Gijón lies west of the middle of the zone: 279,185 is 220 kilometres to the left. Everything agrees.

Now the area of Siero. We transform the shape into 25830 and only then measure:

```sql
SELECT ST_Area(ST_Transform(geom, 25830)) / 1000000 AS km2
FROM municipalities_ign
WHERE nameunit = 'Siero';
```

`ST_Area` in metres gave square metres; we divide by a million, because a square kilometre is 1,000 × 1,000 = 1,000,000 square metres. The answer is `211.04724992556334`: about 211 square kilometres. This looks right: the municipality itself says its area is 211.23 km² [10].

**In short:** `ST_Transform(shape, SRID)` recalculates the coordinates of every vertex into another system. The shape stays the same on the ground; the numbers change.

And what happens if we take the familiar `ST_SetSRID` by mistake instead of `ST_Transform`?

```sql
SELECT ST_Area(ST_SetSRID(geom, 25830))
FROM municipalities_ign
WHERE nameunit = 'Siero';
```

`0.023437814540591222`, the same number as in section 1. Only now the server is sure these are square metres: "the area of Siero is two hundredths of a square metre". There is no error, but the answer is meaningless. `ST_SetSRID` recalculated not a single vertex; it only swapped the label: the degrees stayed degrees, while the label says "metres".

| function | what it does to the coordinates | when it is needed |
|---|---|---|
| `ST_SetSRID(shape, SRID)` | nothing, it only writes the number of the system | the shape has no number or a wrong one, while the coordinates are already in that system |
| `ST_Transform(shape, SRID)` | recalculates every vertex | the shape has to be brought from one system into another |

**Rule.** To measure in metres, a shape in degrees is transformed with `ST_Transform` into a system in metres. `ST_SetSRID` will not do for this: it changes the label, not the coordinates.

## 4. Why is the whole of Asturias counted in zone 30 if its west is in zone 29?

Zone 30 starts at 6 degrees west longitude. And where does Asturias end in the west? The smallest longitude of a shape is returned by the function `ST_XMin`:

```sql
SELECT min(ST_XMin(geom))
FROM municipalities_ign
WHERE codnut2 = 'ES12';
```

`-7.182488914`. The west of Asturias reaches almost 7.2 degrees west longitude, that is, well beyond the edge of zone 30. Everything west of 6 degrees, Taramundi, Vegadeo, Castropol, the Oscos and other municipalities by the river Eo, belongs by the rules of UTM to zone 29 (system 25829).

**First thought:** so western Asturias must be counted in 25829 and the rest in 25830, each part in its own zone.

Before splitting Asturias in two, we measure how much the error costs. Why is there an error beyond the edge of a zone at all? A flat sheet cannot lie exactly on the curved Earth. UTM is built so that in the middle of a zone the map is slightly smaller than the Earth, with a scale of 0.9996, and the scale grows towards the edges [3]; beyond the edge of the zone the map is already stretched. We take two municipalities: Taramundi in the far west and Llanes in the east. We work out the area of each in zone 30, in zone 29 and, for comparison, on the ellipsoid, as if the map had never been unrolled onto a plane at all. What `::geography` is we will look at in the next section; for now we take this number as the area "on the real Earth".

```sql
SELECT nameunit,
       round((ST_Area(ST_Transform(geom, 25830)) / 1000000)::numeric, 3) AS zone_30,
       round((ST_Area(ST_Transform(geom, 25829)) / 1000000)::numeric, 3) AS zone_29,
       round((ST_Area(geom::geography) / 1000000)::numeric, 3) AS ellipsoid
FROM municipalities_ign
WHERE nameunit IN ('Taramundi', 'Llanes')
ORDER BY nameunit;
```

The answer:

```text
Llanes      262.867   263.462   262.934
Taramundi    82.319    82.148    82.164
```

We read it row by row.

- **Taramundi** (west, zone 29): in zone 30 the area is larger than the real one by 0.155 km², in its own zone 29 it is almost exact.
- **Llanes** (east, zone 30): in zone 30 it is almost exact, while in the other zone, 29, it is larger by half a square kilometre.

How much is this in per cent? We work out, for Taramundi and Llanes, how much the area in zone 30 differs from the area on the ellipsoid:

```sql
SELECT nameunit,
       round(((ST_Area(ST_Transform(geom, 25830)) - ST_Area(geom::geography))
              / ST_Area(geom::geography) * 100)::numeric, 2) AS error_pct
FROM municipalities_ign
WHERE nameunit IN ('Taramundi', 'Llanes')
ORDER BY nameunit;
```

`Llanes` `-0.03`, `Taramundi` `0.19`. In the far west of Asturias zone 30 is wrong by two tenths of a per cent, in the east by three hundredths.

And what would the first thought, two zones, give us? Two pieces of one Asturias in two different systems. Then a forest patch by the river Eo and the municipality next to it would again be in different systems, and the server would again refuse to compare them. Every question that crosses the meridian of 6 degrees would turn into transformations back and forth. The price of such accuracy is complication in all our work, and the gain is two tenths of a per cent. The first thought is wrong not because it is inaccurate, but because it breaks the main thing: one layer, one system.

So for Asturias it was agreed to count everything in one system: 25830, zone 30. The ministry did the same: the MFE25 forest map of the whole of Asturias, from the Eo to the Deva, is in 25830; we saw this when we loaded it. And the ministry worked out the area of the patches in the column `superficie` in this same system. We check on the first patch of the table, which lies in the far west, by the border with Galicia:

```sql
SELECT superficie, ST_Area(geom) / 10000 AS area_ha
FROM forest_mfe25
WHERE ogc_fid = 1;
```

`2.17009115006` and `2.1700911500625137`: the area in hectares (a hectare is 10,000 square metres) that the ministry wrote into the file agrees with the area in 25830 to the eleventh decimal place.

**Rule.** For the whole of Asturias we use one system, 25830, ETRS89 / UTM zone 30, even for the west in zone 29. The area error there is about 0.2%, and one layer in one system matters more than this accuracy. We measured the price of this convention rather than guessing it.

## 5. How do we measure directly on the Earth, without a flat map?

In the last section we took the "real" area with `::geography`. What is it?

PostGIS has a second type for shapes, **`geography`** [4]. Its coordinates are stored in degrees of latitude and longitude, as in 4326 or 4258. But measurements are made not on a plane but on the ellipsoid, a surface that follows the shape of the Earth. And the answer is always in metres: area in square metres, length and distance in metres [4]. `geom::geography` is the familiar `::` form, "read as another type": read this geometry as geography.

**In short:** `geography` is a shape in degrees that the server measures on the ellipsoid of the Earth, answering in metres.

**First thought:** if `geography` measures on the real Earth, and 25830 on an unrolled sheet, then `geography` should agree with the official areas.

The official areas of the municipalities of Asturias are published by SADEI, the regional statistics service [11]. We work out the area of the whole of Asturias in two ways:

```sql
SELECT round((sum(ST_Area(ST_Transform(geom, 25830))) / 1000000)::numeric, 2) AS zone_30,
       round((sum(ST_Area(geom::geography)) / 1000000)::numeric, 2) AS ellipsoid
FROM municipalities_ign
WHERE codnut2 = 'ES12';
```

`10612.85` and `10605.23`. SADEI gives the area of Asturias as 10,605.234 km² [11]. It agrees with the ellipsoid to a hundredth of a square kilometre, while zone 30 gives 7.6 km² more. The municipalities agree in the same way: SADEI gives Taramundi as 82.164 km² and Llanes as 262.934 km² [11], exactly what we got on the ellipsoid in the last section. The first thought is confirmed: the `geography` numbers agree with the official statistics. How exactly SADEI works them out is not written on its page, but the answers are the same to the thousandth.

We should also say honestly what did not agree. For Siero SADEI gives 211.241 km² [11], while on the ellipsoid we get less:

```sql
SELECT ST_Area(geom::geography) / 1000000 AS km2
FROM municipalities_ign
WHERE nameunit = 'Siero';
```

`210.9703967548809`: 0.27 km² less. Why Siero did not agree when the others agreed to the metre, we do not know; most likely SADEI and our layer have different versions of the Siero boundary. We have not checked this.

Then why use 25830 at all, if `geography` is more accurate? `geography` has its own price. There are fewer functions for it than for ordinary geometry, and it is slower [4]. The PostGIS documentation advises: for a small local area, ordinary geometry in a suitable projection; `geography` for data covering a whole country, a continent or the whole world [4]. Asturias is a small local area.

| | `geometry` in 25830 | `geography` |
|---|---|---|
| coordinates | metres on the flat sheet of zone 30 | degrees |
| where it measures | on a plane | on the ellipsoid of the Earth |
| units of the answer | metres | always metres |
| accuracy in Asturias | up to 0.2% in the west | like the official statistics |
| functions | all PostGIS functions | fewer |
| speed | faster | slower |

**Rule.** For everyday work in Asturias we use `geometry` in 25830: all functions, metres, one system. When we need an area or length "as in the official statistics", or the data cover a huge territory, we take `geography`.

## 6. How do we measure a length?

The length of a line is measured by the function **`ST_Length`** [5]. Our tables have no lines yet, but we know how to make a line from two points, with the function `ST_MakeLine`. We join two FIRMS points: the one at the steelworks in Gijón, and the most powerful hotspot of 2025, 1,147 megawatts.

We have already seen the coordinates of both points: the hotspot `POINT(-4.85648 43.11369)`, the steelworks `POINT(-5.73265 43.52991)`.

```sql
WITH points AS (
    SELECT ST_SetSRID(ST_MakePoint(-4.85648, 43.11369), 4326) AS fire,
           ST_SetSRID(ST_MakePoint(-5.73265, 43.52991), 4326) AS plant
)
SELECT ST_Length(ST_MakeLine(fire, plant)) AS degrees,
       ST_Length(ST_Transform(ST_MakeLine(fire, plant), 25830)) AS zone_30_m,
       ST_Length(ST_MakeLine(fire, plant)::geography) AS ellipsoid_m
FROM points;
```

In the step `points` we make two points and name them `fire` and `plant`, and in the next step we join them with a line and measure it in three ways. The answer:

```text
0.9700066789976247    84790.97082392244    84788.40696378102
```

The same picture as with area. In degrees, `0.97`, a meaningless number. In zone 30, 84,790.97 metres; on the ellipsoid, 84,788.41. About 85 kilometres, and the two ways differ by 2.6 metres.

And if we ask a polygon for its length?

```sql
SELECT ST_Length(ST_Transform(geom, 25830))
FROM municipalities_ign
WHERE nameunit = 'Siero';
```

`0`. For a polygon `ST_Length` always answers zero: an area has no length [5]. The length of a polygon's boundary is measured by another function, **`ST_Perimeter`**, the perimeter [6]:

```sql
SELECT ST_Perimeter(ST_Transform(geom, 25830)) / 1000 AS km
FROM municipalities_ign
WHERE nameunit = 'Siero';
```

`93.97993923010961`: the boundary of Siero is about 94 kilometres long.

This number helps us understand the disagreement with SADEI in the last section. The boundary lines have an uncertainty of about 40 metres. A strip 40 metres wide along a boundary 94 kilometres long: how many square kilometres is that?

```sql
SELECT 94 * 0.04;
```

`3.76` km². The inaccuracy of the boundary itself can shift the area of Siero by several square kilometres, and the difference of 0.27 km² lies within this inaccuracy.

**Rule.** The length of a line is measured by `ST_Length`, the length of a polygon's boundary by `ST_Perimeter`; both answer in the units of the system, so first we move to metres. `ST_Length` of a polygon is always zero.

## 7. How do we bring all the layers into one system?

We agreed to work in 25830. But our municipalities are in 4258, and the points in 4326. We could write `ST_Transform` in the note every time, but that is awkward: it is long, easy to forget, and the server would transform thousands of shapes at every question.

**First thought:** we overwrite the column `geom` straight into 25830, and then everything will be in one system.

That is not a good idea. The column `geom` is the data as the source gave them. If we overwrite it, we lose the original coordinates, and we can no longer check them against the IGN file. It is better to leave the original column as it is and add a working column next to it, `geom_25830`. This is how any original data are treated: we do not touch the original, we work with a copy.

We add the column to the municipalities. The rule of the column: only multipolygons and only in 25830:

```sql
ALTER TABLE municipalities_ign
ADD COLUMN geom_25830 geometry(MultiPolygon, 25830);
```

`Updated Rows 0`: the column has appeared, empty. We fill it with the transformed shapes:

```sql
UPDATE municipalities_ign
SET geom_25830 = ST_Transform(geom, 25830);
```

`Updated Rows 8132`. The same for the FIRMS points, only with a column rule for points:

```sql
ALTER TABLE firms_2025
ADD COLUMN geom_25830 geometry(Point, 25830);
```

`Updated Rows 0`.

```sql
UPDATE firms_2025
SET geom_25830 = ST_Transform(geom, 25830);
```

`Updated Rows 30751`. The forest is already in 25830, so nothing needs to be added to it. We check in the list of geometry columns:

```sql
SELECT f_table_name, f_geometry_column, srid, type
FROM geometry_columns
ORDER BY f_table_name, f_geometry_column;
```

Five rows:

```text
firms_2025          geom         4326   POINT
firms_2025          geom_25830   25830  POINT
forest_mfe25        geom         25830  POLYGON
municipalities_ign  geom         4258   MULTIPOLYGON
municipalities_ign  geom_25830   25830  MULTIPOLYGON
```

Each layer now has a column in 25830. We make sure the transformation has kept the area: the area of Siero from the new column, without any `ST_Transform` in the note:

```sql
SELECT ST_Area(geom_25830) / 1000000 AS km2
FROM municipalities_ign
WHERE nameunit = 'Siero';
```

`211.04724992556334`, the same number as in section 3.

And finally, the question the server once refused to answer: how far from Siero is the first forest patch? Then the municipality was in 4258 and the forest in 25830. Now we take the working column:

```sql
SELECT ST_Distance(m.geom_25830, f.geom)
FROM municipalities_ign m, forest_mfe25 f
WHERE m.nameunit = 'Siero'
  AND f.ogc_fid = 1;
```

`96028.97430430951`: about 96 kilometres. The server has answered: both shapes are in one system, and the answer is in metres. Patch number 1 lies in the far west of Asturias, so it is a long way from Siero.

**Rule.** We do not touch the original geometry column. Next to it we add a working column in 25830 (`ADD COLUMN geom_25830 geometry(type, 25830)`, then `UPDATE … SET geom_25830 = ST_Transform(geom, 25830)`) and check it in `geometry_columns`. From then on we compare all layers by their columns in 25830.

## Applying it to any data

Every time we need to measure something, we ask ourselves:

1. **What units is the shape in?** The SRID in `geometry_columns`. Degrees cannot be measured; first we transform.
2. **Which system do we transform into?** Into the metric system of our territory, one for all layers: for Asturias, 25830. For another territory, its UTM zone or national system, and we write the convention down.
3. **Transform or relabel?** `ST_Transform` transforms. `ST_SetSRID` only when the number has been lost and the coordinates are already in the right system.
4. **What do we measure with?** Area, `ST_Area`; length of a line, `ST_Length`; boundary of a polygon, `ST_Perimeter`; distance, `ST_Distance`. The answer is in metres: we divide area by 1,000,000 for km² or by 10,000 for hectares.
5. **How accurate is it?** In the middle of a UTM zone almost exact; towards the edges and beyond them the error grows; we measure the price by comparing with `geography`. For numbers "as in the official statistics" and for huge territories, `geography`.
6. **How do we store it?** We keep the original column, and next to it a working column in the common system.

## We save the sheet

`⌘S` → right-click the tab → **Rename File** → `06_03_measurements.sql`.

## Programmer's tricks

A layer can be transformed right when it is loaded. `ogr2ogr` has the switch `-t_srs`, target spatial reference system: the system to transform into [7]. For example, this is how the municipalities would have come into the database straight in 25830:

```bash
ogr2ogr -f PostgreSQL PG:"host=localhost port=5432 dbname=pajares user=postgres" lineas_limite.gpkg recintos_municipales_inspire_peninbal_etrs89 -nln municipalities_ign_25830 -t_srs EPSG:25830
```

We do not run this command: we already have a working column. But in a project this is often done: the original file stays untouched in the data folder, and the layer comes into the database already in the common system. We must not confuse it with the similar switch `-a_srs`: like `ST_SetSRID`, it only assigns the number of the system, without transforming anything [7].

## Worth knowing

The most powerful hotspot of 2025 in our FIRMS table, 1,147 megawatts, is not in Asturias. If we find the municipality that this point lies in (we will learn how very soon), we get Posada de Valdeón, a municipality of the province of León in the Picos de Europa. In the file for the whole of Spain for the year there is no more powerful pixel: in the night of 18 August, at 03:16 Coordinated Universal Time, the satellite recorded it as the strongest hotspot in the country. The border of Asturias on a map is a line, but fire knows no borders: so in the part of the book about the project we will also look at the León side of the line.

## Possible errors

**The area of Siero is `0.023`.** The shape is in degrees, and the answer is in "square degrees". Before `ST_Area` we transform the shape: `ST_Area(ST_Transform(geom, 25830))`.

**The area in "square metres" came out tiny, although the SRID is 25830.** `ST_SetSRID` was taken instead of `ST_Transform`: the number changed, but the coordinates stayed degrees.

**`function round(double precision, integer) does not exist`, code `42883`.** `round` with a number of places works only with `numeric`, while PostGIS functions answer with a `double precision` number. We cast the type: `round((ST_Area(...) / 1000000)::numeric, 2)`.

**`ST_Length` of a polygon returned `0`.** A polygon has no length. The length of its boundary is measured by `ST_Perimeter`.

**`Operation on mixed SRID geometries`, code `XX000`.** The shapes in one note are in different systems. We take the working columns `geom_25830`, or transform one shape into the system of the other.

**`Geometry SRID (4258) does not match column SRID (25830)`, code `22023`.** `ST_Transform` was forgotten in the `UPDATE`, and a shape in 4258 is being put into a 25830 column. The rule of the column does not let it in: we write `SET geom_25830 = ST_Transform(geom, 25830)`.

**`column "geom_25830" of relation "municipalities_ign" already exists`, code `42701`.** The column has already been added; for example, the `ALTER TABLE` note was run a second time. Nothing is broken: we go on to the `UPDATE`.

## What we understood

We can measure only in metres, and `ST_Transform` turns degrees into metres.

- A measuring function answers in the units of the shape's system: in 4258 the area of Siero is 0.023 "square degrees".
- A degree of longitude in Asturias is about 81 kilometres, not 111: there is no single multiplier for degrees.
- `ST_Transform` recalculates every vertex; `ST_SetSRID` only changes the label.
- We count the whole of Asturias in 25830 (ETRS89 / UTM 30), even the west in zone 29: the area error there is about 0.2%, and one system for all layers matters more. The ministry did the same in MFE25.
- `geography` measures on the ellipsoid and always answers in metres; its areas agreed with SADEI's official statistics. For local work `geometry` in a projection is handier.
- `ST_Area` is area, `ST_Length` the length of a line, `ST_Perimeter` the boundary of a polygon.
- We keep the original column, and next to it the working column `geom_25830`. With it the server finally compared a municipality with the forest.

Now all our layers can be compared with each other. Next we start asking what lies where: which points are inside which municipality.

## Three questions

**1. Why does `ST_Area` of a municipality in 4258 answer with a small number rather than square kilometres?**

:::{dropdown} Answer

The server works out the area in the units in which the coordinates of the shape are written. In 4258 these are degrees, and the answer is in "square degrees". And a square degree cannot be turned into km² with one multiplier: a degree of longitude in Asturias is shorter than a degree of latitude (about 81 and 111 kilometres). The shape has to be transformed with `ST_Transform` into a system in metres.
:::

**2. How does `ST_Transform(geom, 25830)` differ from `ST_SetSRID(geom, 25830)`?**

:::{dropdown} Answer

`ST_Transform` recalculates the coordinates of every vertex, and the same shape on the ground gets new numbers, in the metres of zone 30. `ST_SetSRID` does not change the coordinates: it only writes a new system number. The degrees stay degrees, but the server thinks they are metres, and all measurements come out meaningless.
:::

**3. The west of Asturias lies in zone 29. Why do we still count the whole of Asturias in 25830?**

:::{dropdown} Answer

Because layers that have to be compared must be in one system: otherwise, at every question near the meridian of 6 degrees, the server would refuse or demand transformations. We measured the price: in the far west the area in zone 30 is larger than the real one by about 0.2%, in the east by hundredths of a per cent. The ministry did the same in the MFE25 forest map.
:::

## Warm-up

The first five tasks go through the steps of the lesson on another municipality: Lena.

**4. What does `ST_Area` answer for Lena on the original column `geom`? In what units is that?**

:::{dropdown} Answer

```sql
SELECT ST_Area(geom)
FROM municipalities_ign
WHERE nameunit = 'Lena';
```

`0.03516780867355304`, "square degrees": the column `geom` is in system 4258.
:::

**5. What is the area of Lena in square kilometres in system 25830?**

:::{dropdown} Answer

```sql
SELECT round((ST_Area(ST_Transform(geom, 25830)) / 1000000)::numeric, 3)
FROM municipalities_ign
WHERE nameunit = 'Lena';
```

`318.355` km².
:::

**6. What is the area of Lena on the ellipsoid, and what does SADEI give?**

:::{dropdown} Answer

```sql
SELECT round((ST_Area(geom::geography) / 1000000)::numeric, 3)
FROM municipalities_ign
WHERE nameunit = 'Lena';
```

`318.196` km². SADEI gives 318.197 km² [11]: it agrees to the thousandth. Zone 30 gives 0.16 km² more.
:::

**7. How long is the boundary of Lena in kilometres?**

:::{dropdown} Answer

```sql
SELECT round((ST_Perimeter(geom_25830) / 1000)::numeric, 1)
FROM municipalities_ign
WHERE nameunit = 'Lena';
```

`95.2` kilometres. We take the working column `geom_25830`: it is already in metres.
:::

**8. How far in kilometres from Lena was the most powerful hotspot of 2025 (`frp = 1147.04`)?**

:::{dropdown} Answer

```sql
SELECT round((ST_Distance(m.geom_25830, p.geom_25830) / 1000)::numeric, 1)
FROM municipalities_ign m, firms_2025 p
WHERE m.nameunit = 'Lena'
  AND p.frp = 1147.04;
```

`67.9` kilometres. Both shapes are in the working columns in 25830, so the server compares them without refusing.
:::

The last three tasks are on what we learnt earlier.

**9. How many incidents in all are recorded in the 112 calls for 2018?**

:::{dropdown} Answer

```sql
SELECT sum(incidents)
FROM calls_112
WHERE extract(year FROM incident_date) = 2018;
```

`2705`.
:::

**10. How did the population of Lena change from 2025 to 2026?**

:::{dropdown} Answer

```sql
SELECT year, population
FROM population
WHERE municipality = 'Lena'
  AND year IN (2025, 2026)
ORDER BY year;
```

2025 `10382`, 2026 `10560`: 178 residents more.
:::

**11. On which day of 2025 did the satellite see the most static heat sources (`type = 2`)?**

:::{dropdown} Answer

```sql
SELECT acq_date, count(*) AS points
FROM firms_2025
WHERE type = 2
GROUP BY acq_date
ORDER BY points DESC
LIMIT 1;
```

`2025-06-18`, `30` points.
:::

## Sources

1. PostGIS Documentation, ST_Area – https://postgis.net/docs/ST_Area.html (checked 25.12.2026).
2. PostGIS Documentation, ST_Transform – https://postgis.net/docs/ST_Transform.html (checked 25.12.2026).
3. EPSG:25830, ETRS89 / UTM zone 30N: area of use "Europe between 6°W and 0°W", central meridian −3°, scale factor 0.9996 – https://epsg.io/25830 (checked 25.12.2026).
4. PostGIS Documentation, 4.3 Geography Data Type: measurements in metres on the spheroid, fewer functions, slower, when to choose geography – https://postgis.net/docs/using_postgis_dbmanagement.html (checked 25.12.2026).
5. PostGIS Documentation, ST_Length – https://postgis.net/docs/ST_Length.html (checked 25.12.2026).
6. PostGIS Documentation, ST_Perimeter – https://postgis.net/docs/ST_Perimeter.html (checked 25.12.2026).
7. GDAL Documentation, ogr2ogr: `-t_srs`, `-a_srs` – https://gdal.org/en/stable/programs/ogr2ogr.html (checked 25.12.2026).
8. Data: CNIG, Límites municipales, provinciales y autonómicos, GeoPackage, version 26/11/2026 – https://centrodedescargas.cnig.es/CentroDescargas/limites-municipales-provinciales-autonomicos. «BDLJE CC-BY 4.0 ign.es».
9. Data: MITECO, Mapa Forestal de España 1:25,000 (MFE25), Principado de Asturias – https://www.miteco.gob.es/es/cartografia-y-sig/ide/descargas/biodiversidad/mfe_asturias.html. «© Ministerio para la Transición Ecológica y el Reto Demográfico».
10. Ayuntamiento de Siero, "Siero en cifras. Resumen general": "Tiene una superficie total de 211,23 km2" – https://www.ayto-siero.es/descarga/65/resumen-general/4325/resumen-general.pdf (checked 25.12.2026).
11. SADEI, Superficie según estratos de altura – Asturias (table 01020406): Asturias 10,605.234 km², Taramundi 82.164, Llanes 262.934, Lena 318.197, Siero 211.241 – https://www.sadei.es/sadei/Resources/PX/Databases/01/02/04/01020406.xlsx; description of the dataset – https://datos.gob.es/es/catalogo/a03002951-superficie-segun-estratos-de-altura-asturias (downloaded 25.12.2026).
12. Data: NASA FIRMS, VIIRS S-NPP, yearly file for Spain for 2025 – https://firms.modaps.eosdis.nasa.gov/data/country/viirs-snpp/2025/viirs-snpp_2025_Spain.csv. FIRMS acknowledgement: as in the lesson on points.
