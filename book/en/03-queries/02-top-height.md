---
title: "Lesson 3.2. How high above sea level is the top of a tower"
---

(en-ch03-l02-lesson)=
## Where we left off

The `towers` table holds 33 towers of the 400 kV lines on the Puerto de Pajares, the mountain pass between Asturias and León. We can already choose the columns we need and keep only the rows that meet a condition: that's how we found the ten towers taller than 35 metres. But so far, we've only looked at what's already in the table.

## What we want to know

**The key idea of this lesson: the server can do more than show what's in the table. It can work out new values right in the answer, without changing anything in the table itself.**

The engineer's question: what is the elevation above sea level of the top of each tower, and where are the highest points on the line? We need that elevation, for example, to compare the towers with the cloud base, or with forecast winds at different heights. But the table doesn't have it. It has the ground elevation at the foot of each tower, and the height of the tower itself.

Our guess: the highest points won't be at the tallest towers, but wherever the ground is highest, that is, on the crest of the pass.

The plan:

1. add two columns together right in the query;
2. give the result a clear name;
3. round it to the nearest metre;
4. keep only the towers whose top is higher than 1,450 metres.

## The input data

| Quantity | Name in the table | Source |
|---|---|---|
| Ground elevation at the foot of the tower, m above sea level | `ground_z_m` | MDT02 terrain model with a 2 m grid, Instituto Geográfico Nacional (CC BY 4.0) |
| Height of the tower from the ground to the top, m | `height_m` | object height model from PNOA lidar, Pajares project |

Elevation of the top of the tower = ground elevation + tower height. There are no other figures in this lesson.

The two quantities come from different sources, so the result is an estimate, good to within a few tens of centimetres, not an exact spot height.

## Step 1. Adding two columns together

We connect to the database from the book's folder:

```bash
cd ~/projects/field-to-code-spatial-sql
psql -d spatial_sql
```

To keep the answer short, let's start with three towers: N01 at the start of line N, the oddly tall N06, and A01 near the top of the pass.

```sql
SELECT label, ground_z_m, height_m, ground_z_m + height_m FROM towers WHERE label IN ('N01', 'N06', 'A01');
```

What's new:

- `ground_z_m + height_m`: the column list has an expression in it, not a column name. For each row, the server takes the two numbers and adds them up;
- `label IN ('N01', 'N06', 'A01')` means 'the label is in this list'. It's a short way of writing three conditions joined with `OR`.

The reply:

```
 label | ground_z_m | height_m | ?column?
-------+------------+----------+----------
 N01   |    1124.15 |     28.6 |  1152.75
 N06   |    1139.27 |     78.9 |  1218.17
 A01   |    1423.75 |     30.8 |  1454.55
(3 rows)
```

The server worked out the sum for each row. And nothing changed in the table: the new column exists only in this answer.

**Let's check it a second way, by hand:** for N01, 1,124.15 + 28.6 = 1,152.75. It matches.

## Step 2. Giving the result a name

The heading `?column?` means 'a column with no name': the server doesn't know what to call the sum. Let's name it ourselves:

```sql
SELECT label, ground_z_m, height_m, ground_z_m + height_m AS top_z_m FROM towers WHERE label IN ('N01', 'N06', 'A01');
```

`AS top_z_m` means 'call this `top_z_m`', that is, the elevation of the top in metres. A name like this is called a column alias. The naming rule is the same as for columns: lower-case Latin letters, with `_` between the words. The reply:

```
 label | ground_z_m | height_m | top_z_m
-------+------------+----------+---------
 N01   |    1124.15 |     28.6 | 1152.75
 N06   |    1139.27 |     78.9 | 1218.17
 A01   |    1423.75 |     30.8 | 1454.55
(3 rows)
```

## Step 3. Rounding

Hundredths of a metre mean nothing here: the estimate is only good to a few tens of centimetres. Let's round to the nearest metre:

```sql
SELECT label, round(ground_z_m + height_m) AS top_z_m FROM towers WHERE label IN ('N01', 'N06', 'A01');
```

`round(...)` is a function that rounds to a whole number. The reply:

```
 label | top_z_m
-------+---------
 N01   |    1153
 N06   |    1218
 A01   |    1455
(3 rows)
```

If we want one decimal place, we give the function a second number: how many decimal places to keep. `round(ground_z_m + height_m, 1)` gives 1,152.8, 1,218.2 and 1,454.6.

## Step 4. Filtering on a calculated value

Now for the question of the whole lesson: where on the line is the top of a tower higher than 1,450 metres?

```sql
SELECT label, ground_z_m, height_m, ground_z_m + height_m AS top_z_m FROM towers WHERE ground_z_m + height_m > 1450;
```

In the `WHERE` condition, we wrote the same expression as in the column list. The reply:

```
 label | ground_z_m | height_m | top_z_m
-------+------------+----------+---------
 A01   |    1423.75 |     30.8 | 1454.55
 B01   |    1422.31 |     31.1 | 1453.41
 C01   |    1424.41 |     31.2 | 1455.61
(3 rows)
```

Three towers, one each on lines A, B and C. Their height is ordinary, about 31 metres, but the ground beneath them is above 1,420 metres. This is the crest of the pass, where the three lines run side by side.

Why didn't we just write `top_z_m > 1450` in the `WHERE`? Let's try it:

```sql
SELECT label, ground_z_m + height_m AS top_z_m FROM towers WHERE top_z_m > 1450;
```

```
ERROR:  column "top_z_m" does not exist
LINE 1: ...round_z_m + height_m AS top_z_m FROM towers WHERE top_z_m > ...
                                                             ^
```

The server even pointed with an arrow at the word it tripped over. It doesn't work through a query in the order we read it. First it takes the table (`FROM`), then it picks out the rows (`WHERE`), and only after that does it work out the columns of the answer and give them their names (`SELECT … AS`). While `WHERE` is running, the name `top_z_m` doesn't exist yet. So in the condition we write the expression itself.

## What we found

Let's compare with our guess. It was right: the highest points on the line are A01, B01 and C01 (1,453–1,456 m), and they aren't the tallest towers, but the towers on the highest ground. The tallest tower, N06 (78.9 m), stands low down: its top is at only 1,218 metres.

The server worked out a new quantity for each tower, gave it a name, rounded it and picked out rows by it. And the table stayed exactly as it was.

## If something goes wrong

- **The column heading is `?column?`.** We didn't give the expression a name. We add `AS name`.
- **`ERROR: column "top_z_m" does not exist`** in the `WHERE` condition. A name given with `AS` doesn't exist yet in `WHERE`. We write the expression itself in the condition.
- **`ERROR: function round(numeric, numeric) does not exist`.** The second number in `round` must be a whole number: `round(x, 1)`, not `round(x, 1.5)`.
- **The sum came out as something strange.** We check that we're adding the right columns: the ground elevation and the tower height, not, say, the `y` coordinate.

## Your data

In our own table we work things out the same way: the expression built from columns goes in the list after `SELECT`, the name comes with `AS`, and the same expression goes in the `WHERE` condition. It only makes sense to add quantities in the same units: metres to metres.

## Reference code

All the queries from this lesson are in the file `code/ch03/03_02_top_height.sql` in the book's folder. To run it from the book's folder:

```bash
psql -d spatial_sql -f code/ch03/03_02_top_height.sql
```

The last query in the file should return three rows: A01, B01, C01.

## Summary

**Terms:** an expression in the column list, a name for the result (column alias), rounding, the order in which the server works through a query.

**Code:** `ground_z_m + height_m`, `AS top_z_m`, `round(...)`, `round(..., 1)`, `IN (...)`.

**Key point:** the server works out new values right in the answer, without touching the table. The name from `AS` only appears after `WHERE`, so in the condition we write the whole expression.

## Questions for an engineer

1. *After the query with `ground_z_m + height_m AS top_z_m`, does the `towers` table have a `top_z_m` column?*

   :::{dropdown} Answer

   No. The calculated column exists only in that answer. The table stays as it was.
   :::

2. *Why isn't the highest point on the line at the tallest tower?*

   :::{dropdown} Answer

   The elevation of the top above sea level is the ground elevation plus the tower height. The towers on the crest of the pass are ordinary, about 31 metres, but the ground beneath them is above 1,420 metres. N06 is more than twice as tall, but it stands at 1,139 metres.
   :::

## Exercises

1. **Recall.** Which word in a query gives a calculated column its name?

2. **Fix.** A colleague writes `SELECT label, ground_z_m + height_m AS top_z_m FROM towers WHERE top_z_m > 1400;` and gets an error. How should the condition be fixed?

3. **Look back.** Which word keeps a row in the answer only if both conditions are met at once?

[Answers](#en-ch03-l02)

## The open question

We can work out numbers now. But an engineer often needs a class rather than a slope in degrees: gentle, moderate, steep. How do we ask the server to sort the towers into classes like these, right in the answer?

## Sources

- PostgreSQL 18 Documentation, Mathematical Functions and Operators (`round`) – https://www.postgresql.org/docs/18/functions-math.html (checked 29 November 2026)
- PostgreSQL 18 Documentation, SELECT: the SELECT List, column aliases – https://www.postgresql.org/docs/18/sql-select.html (checked 29 November 2026)
- Ground elevation: MDT02, Instituto Geográfico Nacional, CC BY 4.0; tower heights: PNOA lidar, 'PNOA cedido por © IGN'; towers: © OpenStreetMap contributors, ODbL 1.0 (`data/towers.csv`).
