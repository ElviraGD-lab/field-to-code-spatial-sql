---
title: "Lesson 7.1. What lies where"
site:
  hide_footer_links: true
---

Now all our layers are in one coordinate reference system, and the server is ready to compare them. Today we ask it the first real spatial question: does this point lie in this municipality? It turns out that the word "inside" has several different meanings, and the server tells them apart more strictly than we do in conversation. Especially where a point or a forest patch falls right on a boundary.

## What we already know

**Where we are in the book.** Chapter 7 begins: questions about place. The span record sheet asks: which municipality does a tower stand in, how many fires were there in this municipality, what forest grows in the strip along the line. All such questions start with one: does one shape lie in another, or touch it? Today we learn to ask this question correctly.

**What we already have.** All three layers have a column in system 25830, in metres:

| table | working column | what it holds |
|---|---|---|
| `firms_2025` | `geom_25830` | 30,751 fire points of 2025 |
| `municipalities_ign` | `geom_25830` | 8,132 municipalities of Spain, multipolygons |
| `forest_mfe25` | `geom` | 33,726 forest patches of Asturias |

We can measure the distance between shapes (`ST_Distance`), take the smallest and largest coordinate of a shape (`ST_XMin`, `ST_XMax`) and the coordinates of a point (`ST_X`, `ST_Y`). We can give a name to an intermediate answer in a `WITH` step and put two tables separated by a comma in `FROM`, so that the server makes pairs of their rows. We know that the IGN boundary lines have an uncertainty of about 40 metres.

**What we cannot do yet.** Ask the server "does this point lie inside this municipality" and get the answer yes or no.

**What we do today and why.** We get to know the three main question functions of PostGIS: `ST_Intersects` ("is there a common point"), `ST_Within` ("does it lie entirely inside") and `ST_Contains` ("does it entirely contain"). We see why one and the same point can be "in" three municipalities at once and in none of them. And we check whether a forest patch of Asturias always lies in one municipality. How we count fires and forest by municipality from now on depends on this.

We run the notes in DBeaver on a new sheet for the `pajares` database: in **Connections** we select **pajares**, then **SQL ▾ → New SQL script**. One note is one grey block and one press of `⌘↩` with the cursor inside it; we leave a blank line between notes. The lesson changes nothing in the tables: it only asks.

## 1. Which municipality is the steelworks near Gijón in?

We take a familiar FIRMS point: the first night of the year, the steelworks on the coast. It has the lowest power among the points of the 01:27 pass, `frp = 2.49`, so it is easy to find:

```sql
SELECT acq_date, acq_time, frp, ST_X(geom_25830), ST_Y(geom_25830)
FROM firms_2025
WHERE acq_date = '2025-01-01'
  AND acq_time = '0127'
  AND frp = 2.49;
```

One row: `2025-01-01`, `0127`, `2.49`, `279185.4098028926`, `4823291.243000207`. These are the `x` and `y` of the point in the metres of zone 30.

**First thought:** a point lies in a municipality if its `x` falls between the westernmost and easternmost edges of the municipality, and its `y` between the southernmost and northernmost. We know how to do this: the edges are given by `ST_XMin`, `ST_XMax`, `ST_YMin`, `ST_YMax`.

We check on two neighbours: Gijón and Carreño, the municipality to the west of it:

```sql
SELECT m.nameunit,
       ST_X(p.geom_25830) BETWEEN ST_XMin(m.geom_25830) AND ST_XMax(m.geom_25830)
   AND ST_Y(p.geom_25830) BETWEEN ST_YMin(m.geom_25830) AND ST_YMax(m.geom_25830) AS in_box
FROM municipalities_ign m, firms_2025 p
WHERE m.nameunit IN ('Gijón', 'Carreño')
  AND p.acq_date = '2025-01-01'
  AND p.acq_time = '0127'
  AND p.frp = 2.49;
```

`BETWEEN … AND …` means "between": it is true if the number is not less than the first value and not greater than the second. The answer:

```text
Gijón     true
Carreño   true
```

This is the first answer in the book where the column holds not a number or text but "yes" or "no": the type `boolean`. `true` means "yes", `false` "no". DBeaver may show them as the words `true` and `false` or as icons, a ticked box and an empty box; this depends on its settings, and the meaning is the same.

The point "fell" into both municipalities at once. But the steelworks stands on one piece of land, not two. The first thought is wrong. Why?

The four edges are not the boundary of the municipality but the rectangle that the municipality fits into. Such a rectangle is called a **bounding box**. Municipalities are not rectangular, and the box of Carreño takes in a piece of the land of Gijón, where the steelworks stands. It is like a shoebox: a boot fits into the box, but there is a lot of room in the box that is not boot.

**In short:** a bounding box is the smallest rectangle with sides along the `x` and `y` axes that a shape fits into. It is cruder than the shape itself.

We need a check against the boundary itself, not against the box. The function **`ST_Intersects`**, "do they intersect", does this: it is true if two shapes have at least one point in common [1].

```sql
SELECT m.nameunit, ST_Intersects(m.geom_25830, p.geom_25830)
FROM municipalities_ign m, firms_2025 p
WHERE m.nameunit IN ('Gijón', 'Carreño')
  AND p.acq_date = '2025-01-01'
  AND p.acq_time = '0127'
  AND p.frp = 2.49;
```

The answer:

```text
Gijón     true
Carreño   false
```

Now it is honest: the steelworks is in Gijón. The server checked the point against the real boundary, not against the box.

Interestingly, PostGIS itself starts with the same box as our first thought. `ST_Intersects` first quickly compares the bounding boxes, and only for shapes whose boxes overlap does it check the real boundaries [1]. The box is a good, fast first step, but not the answer. How this speeds up searching we will look at when we talk about the spatial index.

**Rule.** Whether a point falls in a shape is decided by `ST_Intersects`, against the real boundary. A comparison with the edges (`ST_XMin`…`ST_YMax`) checks only the bounding box and gives extra matches.

## 2. Are "within" and "contains" the same thing?

`ST_Intersects` answers the widest question: is there a common point? But often we want to ask more strictly: does the point lie **entirely inside** the municipality? For this there are two functions:

- **`ST_Within(A, B)`**: "A lies within B";
- **`ST_Contains(A, B)`**: "A contains B".

**First thought:** these are two different checks, and for a point in a municipality both will answer "yes" in either order.

We ask about the steelworks and Gijón in all combinations at once:

```sql
SELECT ST_Within(p.geom_25830, m.geom_25830)   AS point_within_municipality,
       ST_Contains(m.geom_25830, p.geom_25830) AS municipality_contains_point,
       ST_Within(m.geom_25830, p.geom_25830)   AS municipality_within_point,
       ST_Contains(p.geom_25830, m.geom_25830) AS point_contains_municipality
FROM municipalities_ign m, firms_2025 p
WHERE m.nameunit = 'Gijón'
  AND p.acq_date = '2025-01-01'
  AND p.acq_time = '0127'
  AND p.frp = 2.49;
```

The answer:

```text
true   true   false   false
```

The first two answers are "yes", the last two "no". The first thought is wrong twice. First, `ST_Within` and `ST_Contains` are not two different checks but one and the same, read from different ends: "the point is within the municipality" and "the municipality contains the point" are the same statement. The documentation says exactly this: `ST_Contains` is the converse of `ST_Within`, that is, `ST_Contains(A, B)` is the same as `ST_Within(B, A)` [2]. Second, the order matters: the municipality does not lie within the point, and the point does not contain the municipality.

It is like the sentences "the book is in the box" and "the box contains the book". The meaning is the same, but if we swap the book and the box, the sentence becomes untrue.

For `ST_Intersects` the order does not matter: a common point of A with B is the same as one of B with A.

| function | question | does the order matter? |
|---|---|---|
| `ST_Intersects(A, B)` | do A and B have at least one point in common | no |
| `ST_Within(A, B)` | does A lie entirely within B | yes |
| `ST_Contains(A, B)` | does A entirely contain B; the same as `ST_Within(B, A)` | yes |

**Rule.** `ST_Within` and `ST_Contains` are one check from different ends. We read the call as a sentence, "the first shape is within the second" or "the first shape contains the second", and make sure the sentence is true.

## 3. How many hotspots lie in one municipality?

Now not one point but all of them. How many FIRMS points of 2025 lie in Lena? We need one shape, Lena, and all the points inside it. First, in a `WITH` step, we take the shape of Lena and give it a name, then we put it next to the table of points:

```sql
WITH lena AS (
    SELECT geom_25830 AS g
    FROM municipalities_ign
    WHERE nameunit = 'Lena'
)
SELECT p.acq_date, p.type, p.confidence
FROM firms_2025 p, lena
WHERE ST_Within(p.geom_25830, lena.g)
ORDER BY p.acq_date;
```

The step `lena` has one row, so the pairs "point + Lena" are simply all the points, and `WHERE` keeps those that lie inside. The answer is three rows:

```text
2025-04-01   0   n
2025-04-01   0   n
2025-04-01   0   n
```

**First thought:** three points are three fires in Lena in the year.

We look at the rows themselves: all three are on one day, 1 April, type `0` (vegetation), nominal confidence. FIRMS pixels are about 375 metres, and one patch of fire often lights up several neighbouring pixels in one pass. Three points on one day are most likely one fire, seen by three pixels. The first thought is wrong: the number of points is not the number of fires. How to gather neighbouring points into groups we will learn later; for now we remember that what we are counting is pixels.

And where are there many? We take Cangas del Narcea, the largest municipality of Asturias:

```sql
WITH cangas AS (
    SELECT geom_25830 AS g
    FROM municipalities_ign
    WHERE nameunit = 'Cangas del Narcea'
)
SELECT count(*)
FROM firms_2025 p, cangas
WHERE ST_Within(p.geom_25830, cangas.g);
```

`328` points.

**Rule.** The points inside one shape are picked with `WHERE ST_Within(point, shape)`. The number of FIRMS points is the number of pixels with heat, not the number of fires.

## 4. What if a point lies right on a boundary?

So far the points have lain somewhere in the middle of a municipality. But what if a point stands exactly on the boundary line? We take such a point on purpose: the first vertex of the boundary of Siero. To get it out takes three steps, and each is done by its own function [4]:

1. `ST_GeometryN(geom_25830, 1)` is the first part of the multipolygon. Siero has only one, but the function is still needed: the next function works only with a single polygon.
2. `ST_ExteriorRing(…)` is the outer boundary of the polygon, a closed line.
3. `ST_PointN(…, 1)` is the first point of this line.

```sql
SELECT ST_AsText(ST_PointN(ST_ExteriorRing(ST_GeometryN(geom_25830, 1)), 1))
FROM municipalities_ign
WHERE nameunit = 'Siero';
```

`POINT(271570.9999840148 4810703.000034133)`: a point on the boundary of Siero.

**First thought:** a vertex of the boundary of Siero is a point of Siero, so it lies in Siero, and only in Siero.

We ask, for this point, all the municipalities of Asturias that have a point in common with it, and what `ST_Within` and `ST_Contains` say about it:

```sql
WITH v AS (
    SELECT ST_PointN(ST_ExteriorRing(ST_GeometryN(geom_25830, 1)), 1) AS pt
    FROM municipalities_ign
    WHERE nameunit = 'Siero'
)
SELECT m.nameunit,
       ST_Intersects(m.geom_25830, v.pt) AS intersects,
       ST_Within(v.pt, m.geom_25830)     AS within,
       ST_Contains(m.geom_25830, v.pt)   AS contains
FROM municipalities_ign m, v
WHERE m.codnut2 = 'ES12'
  AND ST_Intersects(m.geom_25830, v.pt);
```

The answer:

```text
Siero     true   false   false
Llanera   true   false   false
Oviedo    true   false   false
```

Three municipalities, and in none of them does the point lie "inside". The first thought is wrong in both directions. This vertex is the place where three boundaries meet: Siero, Llanera and Oviedo. `ST_Intersects` says "yes" to all three: each of them has the point. And `ST_Within` and `ST_Contains` say "no" to all three.

Why? For the server every shape has three parts: the **interior**, everything strictly inside; the **boundary**, the line itself; and the **exterior**, everything else. By the rules of PostGIS, "contains" means two things: no point of B lies outside A, and the interiors of A and B have at least one point in common [2]. For a point on the boundary line, its interior is the point itself, and it does not fall into the interior of the municipality. The documentation warns directly: a polygon does not contain points that lie only on its boundary [2].

It is like the fence between two plots. A fence post stands on the boundary. Whose is it? By `ST_Intersects`, both neighbours'; by `ST_Within`, nobody's.

For our work this gives two conclusions, and both matter:

- If we count by `ST_Intersects`, a point on a boundary is counted for each neighbour: two or three times.
- If we count by `ST_Within`, it is counted nowhere.

For FIRMS points, landing exactly on the line is very unlikely. But in the project we will have the towers of the line and the vertices of spans, and lines and polygons are often drawn through the same points. There, boundaries are an everyday matter.

**Rule.** A point on a boundary line intersects all the shapes that meet at it, but lies within none of them. Counting by `ST_Intersects`, we risk counting it several times; counting by `ST_Within`, we risk losing it.

## 5. Does a forest patch always lie in one municipality?

A point is either inside or on the boundary. But a polygon can lie in two municipalities at once. We check on the first patch of the forest map, in the west of Asturias.

**First thought:** the forest map of Asturias was drawn for Asturias, so each of its patches lies within one municipality of Asturias.

```sql
SELECT m.nameunit, m.codnut3, ST_Within(f.geom, m.geom_25830) AS within
FROM forest_mfe25 f, municipalities_ign m
WHERE f.ogc_fid = 1
  AND ST_Intersects(f.geom, m.geom_25830);
```

The answer:

```text
Navia de Suarna   ES112   false
Ibias             ES120   false
```

The patch intersects two municipalities and lies entirely in neither. Ibias is in Asturias (`ES120`). But Navia de Suarna is a municipality of the province of Lugo, in Galicia (`ES112`). A patch of the Asturias forest map, according to the IGN boundaries, lies partly in Galicia. The first thought is wrong.

How can that be? The forest map was drawn by the ministry, and the boundaries by IGN, from different materials and at different times. The boundaries have an uncertainty of about 40 metres, and a patch of 2.17 hectares easily crosses such a line. This does not mean that one of the maps is wrong: it always happens when layers from different sources are laid over each other.

How many such patches does one municipality have? We count the forest patches that intersect Lena:

```sql
WITH lena AS (
    SELECT geom_25830 AS g
    FROM municipalities_ign
    WHERE nameunit = 'Lena'
)
SELECT count(*)
FROM forest_mfe25 f, lena
WHERE ST_Intersects(f.geom, lena.g);
```

`1224`. And now those that lie entirely within Lena:

```sql
WITH lena AS (
    SELECT geom_25830 AS g
    FROM municipalities_ign
    WHERE nameunit = 'Lena'
)
SELECT count(*)
FROM forest_mfe25 f, lena
WHERE ST_Within(f.geom, lena.g);
```

`1077`. The difference is 147 patches: they cross the boundary of Lena. If we count the forest of Lena by `ST_Intersects`, these 147 patches will be counted in full both for Lena and for its neighbours. If by `ST_Within`, nobody will have them.

Neither answer will do when we need the area of forest in a municipality. The right way is to cut the patch along the boundary and take the piece that lies inside. We will learn to do this when we get to overlaying layers. For now the main thing is to know that such patches exist and how many there are.

**Rule.** A polygon can intersect several shapes and lie entirely in none of them. Before counting polygons by other polygons, we check how many of them cross the boundaries: `ST_Intersects` minus `ST_Within`.

## Applying it to any data

Every time we ask "what lies where", we ask ourselves:

1. **Are both shapes in one system?** We take the working columns `geom_25830`.
2. **What question are we really asking?** Is there a common point: `ST_Intersects`. Does it lie entirely inside: `ST_Within(what, where)` or, from the other end, `ST_Contains(where, what)`.
3. **Is the order right?** We read the call aloud as a sentence.
4. **What about the boundary?** A point on the line intersects all its neighbours and lies within none. We decide in advance how to count it.
5. **What about polygons on the boundary?** We count how many of them cross the boundary (`ST_Intersects` minus `ST_Within`). If we need an area, they will have to be cut.
6. **Are we comparing only boxes?** A comparison with `ST_XMin`…`ST_YMax` is the bounding box, not the shape.

## We save the sheet

`⌘S` → right-click the tab → **Rename File** → `07_01_where_things_are.sql`.

## Programmer's tricks

For the case of "a point on the boundary" PostGIS has one more function, **`ST_Covers(A, B)`**, "A covers B": the documentation calls it a more inclusive relationship than `ST_Contains` [2]. For it the boundary belongs to the shape. We ask it about the same vertex of Siero:

```sql
WITH v AS (
    SELECT ST_PointN(ST_ExteriorRing(ST_GeometryN(geom_25830, 1)), 1) AS pt
    FROM municipalities_ign
    WHERE nameunit = 'Siero'
)
SELECT m.nameunit, ST_Covers(m.geom_25830, v.pt) AS covers
FROM municipalities_ign m, v
WHERE m.codnut2 = 'ES12'
  AND ST_Intersects(m.geom_25830, v.pt);
```

`Siero`, `Llanera`, `Oviedo`: all `true`. Unlike `ST_Contains`, `ST_Covers` counts a point on the boundary as its own. So when we need "inside or on the boundary", we take `ST_Covers`, not `ST_Contains`. But it does not solve the "whose post" problem either: a post on the boundary of three municipalities it gives to all three.

## Worth knowing

All these functions, `ST_Intersects`, `ST_Within`, `ST_Contains`, `ST_Covers`, answer questions about one and the same picture: how the interior, boundary and exterior of two shapes intersect. If we write out all the pairs, the interior, boundary and exterior of one shape against the same three parts of the other, we get a table of three by three. In each cell we write what the intersection gives: nothing, a point, a line or an area. This table is called **DE-9IM** (Dimensionally Extended 9-Intersection Model). The approach itself, comparing shapes by the intersections of their interiors, boundaries and exteriors, comes from the Simple Features standard of the OGC consortium, which also defines ready-made questions such as "contains" and "intersects" [3]. A ready-made function is a short name for a frequent question, and the full table for any pair of shapes is given by the function `ST_Relate` [3].

## Possible errors

**`Operation on mixed SRID geometries`, code `XX000`.** The original `geom` columns in different systems have met in the note. We take the working columns `geom_25830`.

**A point "fell" into two neighbouring municipalities.** The coordinates were compared with the edges (`ST_XMin`, `ST_XMax`…), that is, with the bounding box. We check against the shape: `ST_Intersects`.

**`ST_Within` returned `false`, although on the map everything is inside.** We check the order: `ST_Within(what, where)`. If the order is right, the shape may lie on the boundary or go beyond it by a few metres.

**A point on the boundary was counted for nobody.** `ST_Within` and `ST_Contains` do not count the boundary as part of the shape. For "inside or on the boundary" we need `ST_Covers`.

**The sum over the municipalities is greater than the total number of objects.** Objects on boundaries were counted for each neighbour by `ST_Intersects`.

## What we understood

The server answers the question "what lies where" against the real boundaries, and the word "inside" has several exact meanings.

- A comparison with the edges of a shape is the bounding box, a crude box: the steelworks point "fell" into both Gijón and Carreño.
- `ST_Intersects` asks whether there is a common point; the order does not matter. With it the steelworks is only in Gijón.
- `ST_Within(A, B)` and `ST_Contains(B, A)` are one check, "A entirely within B", from different ends; the order matters.
- The number of FIRMS points is the number of pixels, not fires: Lena's three points are one day.
- A point on a boundary line intersects all its neighbours (the Siero vertex: three municipalities), but lies within none of them. `ST_Covers` counts the boundary as part of the shape.
- A polygon can lie in several shapes at once: a forest patch of Asturias lies partly in Galicia; 147 of Lena's 1,224 patches cross its boundary.

Next we will ask this question not for one municipality but for all of them at once, and count the fires in every municipality of Asturias.

## Three questions

**1. Why does comparing the coordinates of a point with `ST_XMin`, `ST_XMax`, `ST_YMin` and `ST_YMax` of a municipality not tell us whether the point lies in the municipality?**

:::{dropdown} Answer

These four numbers give the bounding box, the box the municipality fits into. A municipality is not rectangular, and the box takes in other land. The steelworks point fell into both the box of Gijón and the box of Carreño. The answer against the real boundary is given by `ST_Intersects`.
:::

**2. How do `ST_Within(p, m)` and `ST_Contains(m, p)` differ?**

:::{dropdown} Answer

They do not: it is one check, "point p lies entirely within municipality m", written from different ends. What matters is not to mix up the order: `ST_Within(m, p)` asks whether the municipality lies within the point, and will answer "no".
:::

**3. The vertex where the boundaries of Siero, Llanera and Oviedo meet: which municipality is it in?**

:::{dropdown} Answer

By `ST_Intersects`, in all three: each of them has it. By `ST_Within` and `ST_Contains`, in none: it lies on the boundary, not in the interior. So, counting by `ST_Intersects`, it will be counted three times, and by `ST_Within` not at all. How to count such points we decide in advance.
:::

## Warm-up

The first five tasks go through the steps of the lesson on other data: on the most powerful hotspot of 2025 (`frp = 1147.04`), on Somiedo and on Lena.

**4. Which municipality does the most powerful hotspot of 2025 lie in? Check with `ST_Intersects`.**

:::{dropdown} Answer

```sql
SELECT m.nameunit, m.codnut3
FROM municipalities_ign m, firms_2025 p
WHERE p.frp = 1147.04
  AND ST_Intersects(m.geom_25830, p.geom_25830);
```

`Posada de Valdeón`, `ES413`: the province of León.
:::

**5. Does this hotspot lie within Posada de Valdeón? Ask `ST_Within` and, from the other end, `ST_Contains`. What will `ST_Contains` answer if the order is mixed up?**

:::{dropdown} Answer

```sql
SELECT ST_Within(p.geom_25830, m.geom_25830)   AS point_within,
       ST_Contains(m.geom_25830, p.geom_25830) AS municipality_contains,
       ST_Contains(p.geom_25830, m.geom_25830) AS point_contains
FROM municipalities_ign m, firms_2025 p
WHERE m.nameunit = 'Posada de Valdeón'
  AND p.frp = 1147.04;
```

`true`, `true`, `false`: the point is within the municipality, the municipality contains it, but the point does not contain the municipality.
:::

**6. How many FIRMS points of 2025 lie in Somiedo?**

:::{dropdown} Answer

```sql
WITH somiedo AS (
    SELECT geom_25830 AS g
    FROM municipalities_ign
    WHERE nameunit = 'Somiedo'
)
SELECT count(*)
FROM firms_2025 p, somiedo
WHERE ST_Within(p.geom_25830, somiedo.g);
```

`196`.
:::

**7. Take the first vertex of the boundary of Lena. Which municipalities does it lie in by `ST_Intersects` and by `ST_Within`?**

:::{dropdown} Answer

```sql
WITH v AS (
    SELECT ST_PointN(ST_ExteriorRing(ST_GeometryN(geom_25830, 1)), 1) AS pt
    FROM municipalities_ign
    WHERE nameunit = 'Lena'
)
SELECT m.nameunit, ST_Within(v.pt, m.geom_25830) AS within
FROM municipalities_ign m, v
WHERE ST_Intersects(m.geom_25830, v.pt);
```

Three rows: `Lena`, `Quirós`, `San Emiliano`, all `false`. This is a place where three municipalities meet, and San Emiliano is already in León. Like the Siero vertex, the point intersects all of them and lies within none.
:::

**8. How many forest patches intersect Somiedo, and how many lie entirely within it? How many patches cross its boundary?**

:::{dropdown} Answer

```sql
WITH somiedo AS (
    SELECT geom_25830 AS g
    FROM municipalities_ign
    WHERE nameunit = 'Somiedo'
)
SELECT count(*)
FROM forest_mfe25 f, somiedo
WHERE ST_Intersects(f.geom, somiedo.g);
```

`809`.

```sql
WITH somiedo AS (
    SELECT geom_25830 AS g
    FROM municipalities_ign
    WHERE nameunit = 'Somiedo'
)
SELECT count(*)
FROM forest_mfe25 f, somiedo
WHERE ST_Within(f.geom, somiedo.g);
```

`686`. The difference: 123 patches cross the boundary of Somiedo.
:::

The last three tasks are on what we learnt earlier.

**9. What is the area of Cangas del Narcea in square kilometres (in system 25830, to one decimal place)?**

:::{dropdown} Answer

```sql
SELECT round((ST_Area(geom_25830) / 1000000)::numeric, 1)
FROM municipalities_ign
WHERE nameunit = 'Cangas del Narcea';
```

`824.6` km².
:::

**10. How many residents did the whole of Asturias have in 2026?**

:::{dropdown} Answer

```sql
SELECT sum(population)
FROM population
WHERE year = 2026;
```

`1021412`.
:::

**11. How many municipalities does the province of León (`codnut3 = 'ES413'`) have in the IGN layer?**

:::{dropdown} Answer

```sql
SELECT count(*)
FROM municipalities_ign
WHERE codnut3 = 'ES413';
```

`215`.
:::

## Sources

1. PostGIS Documentation, ST_Intersects: "Geometries intersect if they have any point in common"; comparison of bounding boxes and the spatial index – https://postgis.net/docs/ST_Intersects.html (checked 25.12.2026).
2. PostGIS Documentation, ST_Contains: definition through interior, boundary and exterior; "polygons and lines do not contain lines and points lying fully in their boundary"; "ST_Contains is the converse of ST_Within"; ST_Covers, "a more inclusive relationship" – https://postgis.net/docs/ST_Contains.html; ST_Within – https://postgis.net/docs/ST_Within.html; ST_Covers – https://postgis.net/docs/ST_Covers.html (checked 25.12.2026).
3. PostGIS Documentation, 5.1 Determining Spatial Relationships: DE-9IM, OGC Simple Features, ST_Relate – https://postgis.net/docs/using_postgis_query.html (checked 25.12.2026).
4. PostGIS Documentation, ST_GeometryN, ST_ExteriorRing, ST_PointN – https://postgis.net/docs/ST_GeometryN.html, https://postgis.net/docs/ST_ExteriorRing.html, https://postgis.net/docs/ST_PointN.html (checked 25.12.2026).
5. Data: CNIG, Límites municipales, provinciales y autonómicos, GeoPackage, version 26/11/2026 – https://centrodedescargas.cnig.es/CentroDescargas/limites-municipales-provinciales-autonomicos. «BDLJE CC-BY 4.0 ign.es».
6. Data: MITECO, Mapa Forestal de España 1:25,000 (MFE25), Principado de Asturias – https://www.miteco.gob.es/es/cartografia-y-sig/ide/descargas/biodiversidad/mfe_asturias.html. «© Ministerio para la Transición Ecológica y el Reto Demográfico».
7. Data: NASA FIRMS, VIIRS S-NPP, yearly file for Spain for 2025 – https://firms.modaps.eosdis.nasa.gov/data/country/viirs-snpp/2025/viirs-snpp_2025_Spain.csv. FIRMS acknowledgement: as in the lesson on points.
