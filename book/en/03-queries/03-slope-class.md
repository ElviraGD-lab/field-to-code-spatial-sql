---
title: "Lesson 3.3. Which towers stand on a steep slope"
---

(en-ch03-l03-lesson)=
## Where we left off

We've learned to work out new values right in the answer: we added the ground elevation to the tower height and found the highest points on the line. But numbers aren't always the handiest form. An engineer planning work on site usually needs something simpler than a slope of 18.6°: is the ground gentle, moderate or steep?

## What we want to know

**The key idea of this lesson: the server can turn a number into a class, a word, right in the answer, and the table stays unchanged.**

The engineer's question: which towers stand on a steep slope? For a maintenance crew, the terrain slope under a tower means access, machinery and time on the job.

Our guess: the steep slopes won't be on the crest of the pass, where the three lines run over level ground, but lower down, on lines N and S.

The plan:

1. teach the server the classes on three towers;
2. sort all the towers into classes;
3. keep only the steep ones, and check the answer a second way.

## The input data

| Quantity | Name in the table | Source |
|---|---|---|
| Terrain slope at the foot of the tower, degrees | `slope_deg` | calculated from the MDT02 terrain model, Instituto Geográfico Nacional (CC BY 4.0) |

The class boundaries are our own working choice for a first look at the corridor, not a standard:

- **gentle** (`gentle`): less than 10°;
- **moderate** (`medium`): from 10° to 20°;
- **steep** (`steep`): 20° or more.

In this lesson, what matters is the method, not the boundaries themselves. If we need a standard for working with machinery on slopes, we'll put its figures into the same query.

## Step 1. Turning a number into a class

We connect to the database from the book's folder:

```bash
cd ~/projects/field-to-code-spatial-sql
psql -d spatial_sql
```

Let's take three towers with very different slopes: C01 on the crest, N06 and N03. The query is long, so we write it over several lines. Until there's a semicolon, psql waits for more and shows the prompt `-#`.

```sql
SELECT label, slope_deg,
       CASE
           WHEN slope_deg < 10 THEN 'gentle'
           WHEN slope_deg < 20 THEN 'medium'
           ELSE 'steep'
       END AS slope_class
FROM towers
WHERE label IN ('C01', 'N06', 'N03');
```

What's new:

- `CASE … END` means 'choose a value according to conditions'. It makes one column in the answer, and, like any calculated column, we give it a name with `AS`;
- `WHEN condition THEN value` means 'if the condition is true, use this value'. The server checks the conditions from the top down and takes the **first** one that fits. It doesn't look at the rest;
- `ELSE` means 'in every other case';
- `'gentle'` is text, so it goes in single quotes. We write the class names in English, like everything else in the code.

The reply:

```
 label | slope_deg | slope_class
-------+-----------+-------------
 N03   |      25.2 | steep
 N06   |      10.8 | medium
 C01   |       1.7 | gentle
(3 rows)
```

Let's see how the server decided for N06. Is 10.8 < 10? No, so the first condition doesn't fit. Is 10.8 < 20? Yes: the class is `medium`. That's why the second condition doesn't need to say 'from 10': the first condition has already taken everything below 10.

The rows don't come back in the order we listed the labels. That's normal: unless we ask for an order, the server doesn't promise one.

## Step 2. Classes for all the towers

We drop the line with `WHERE`, and the server sorts the whole table into classes. The easy way is to press the up arrow, delete the last line and put a `;` after `FROM towers`:

```sql
SELECT label, slope_deg,
       CASE
           WHEN slope_deg < 10 THEN 'gentle'
           WHEN slope_deg < 20 THEN 'medium'
           ELSE 'steep'
       END AS slope_class
FROM towers;
```

The reply is 33 rows:

```
 label | slope_deg | slope_class
-------+-----------+-------------
 N01   |       7.5 | gentle
 N02   |      18.0 | medium
 N03   |      25.2 | steep
 N04   |      18.6 | medium
 N05   |      15.5 | medium
 N06   |      10.8 | medium
 N07   |       9.2 | gentle
 N08   |       7.7 | gentle
 N09   |       6.0 | gentle
 N10   |      10.2 | medium
 S01   |       9.2 | gentle
 S02   |      15.7 | medium
 S03   |      13.0 | medium
 S04   |      24.7 | steep
 S05   |      23.2 | steep
 S06   |      14.7 | medium
 A01   |       1.8 | gentle
 A02   |       8.5 | gentle
 A03   |       4.6 | gentle
 A04   |       9.6 | gentle
 A05   |      13.2 | medium
 B01   |       2.0 | gentle
 B02   |       2.6 | gentle
 B03   |       4.1 | gentle
 B04   |      13.8 | medium
 B05   |       7.0 | gentle
 B06   |      14.1 | medium
 C01   |       1.7 | gentle
 C02   |       7.6 | gentle
 C03   |       1.8 | gentle
 C04   |      15.9 | medium
 C05   |      18.5 | medium
 C06   |      11.5 | medium
(33 rows)
```

Every tower has a class. Nothing has changed in the table: the `slope_class` column exists only in this answer.

## Step 3. Only the steep ones

A list of 33 rows is awkward to read. Let's keep only the steep slopes. We write the condition on the number, as we already know how to do, and keep the class in the answer so we can see it:

```sql
SELECT label, slope_deg,
       CASE
           WHEN slope_deg < 10 THEN 'gentle'
           WHEN slope_deg < 20 THEN 'medium'
           ELSE 'steep'
       END AS slope_class
FROM towers
WHERE slope_deg >= 20;
```

`>=` means 'greater than or equal to'. The reply:

```
 label | slope_deg | slope_class
-------+-----------+-------------
 N03   |      25.2 | steep
 S04   |      24.7 | steep
 S05   |      23.2 | steep
(3 rows)
```

**Let's check it a second way:** we count the same towers and compare with the long list in Step 2, where `steep` comes up three times.

```sql
SELECT count(*) FROM towers WHERE slope_deg >= 20;
```

```
 count
-------
     3
(1 row)
```

Three and three: they match.

## What we found

Our guess was right. Three towers stand on a steep slope: N03, S04 and S05, all on lines N and S. On the crest the ground is almost level: A01, B01 and C01 have slopes of no more than 2°.

The server turned a number into a class, gave it a name and showed it next to the number. The table stayed as it was.

## If something goes wrong

- **`ERROR: syntax error at or near "FROM"`** after `CASE`. Most likely we forgot `END`: every `CASE` is closed with the word `END`.
- **`ERROR: column "gentle" does not exist`.** The text was written without single quotes, and the server took it for a column name. We write `'gentle'`.
- **Some rows have an empty class.** We forgot `ELSE`: rows that don't fit any of the conditions are left with no value. We add `ELSE`.
- **The `-#` prompt won't go away.** The server is waiting for the end of the query. We type `;` and press Enter.

## Your data

We make classes for our own table in the same way: `CASE`, conditions from the smallest value to the largest, always an `ELSE`, and a name with `AS`. We take the class boundaries from our own task, or from the standard we work to, and we note down next to them where they came from.

## Reference code

All the queries from this lesson are in the file `code/ch03/03_03_slope_class.sql` in the book's folder. To run it from the book's folder:

```bash
psql -d spatial_sql -f code/ch03/03_03_slope_class.sql
```

The second-to-last query in the file should return three rows: N03, S04, S05. The last one should return the number 3.

## Summary

**Terms:** a class instead of a number, conditions checked from the top down.

**Code:** `CASE WHEN … THEN … ELSE … END`, `>=`.

**Key point:** `CASE` takes the first condition that fits, so the conditions go from the smallest value to the largest, and `ELSE` catches everything else.

## Questions for an engineer

1. *N06 has a slope of 10.8°. Why did it get the class `medium`, even though the second condition doesn't say 'from 10'?*

   :::{dropdown} Answer

   The server checks the conditions from the top down and takes the first one that fits. The first condition has already taken everything below 10. Only rows with a slope of 10° or more get as far as the second one.
   :::

2. *What happens if we swap the two `WHEN` lines, so that `< 20` comes first and `< 10` second?*

   :::{dropdown} Answer

   Every tower with a slope under 20° gets `medium`, and not one is left with `gentle`. The first condition, `< 20`, is true for them too, and the server never gets to the second one.
   :::

## Exercises

1. **Recall.** Which word closes a `CASE`?

2. **Complete.** Let's finish the query so that towers taller than 35 metres get the class `tall` and the rest get `normal`: `SELECT label, height_m, CASE WHEN height_m > 35 THEN 'tall' ____ 'normal' END AS height_class FROM towers;`

3. **Look back.** Which psql command did we use to load the towers file into the table?

[Answers](#en-ch03-l03)

## The open question

The long list of 33 rows came back in no particular order. But an engineer wants a list 'from the steepest slope down', or just the five tallest towers. How do we ask the server to sort the answer and show only the top of the list?

## Sources

- PostgreSQL 18 Documentation, Conditional Expressions (`CASE`) – https://www.postgresql.org/docs/18/functions-conditional.html (checked 29 November 2026)
- Slope: calculated from MDT02, 'PNOA cedido por © IGN', CC BY 4.0; towers: © OpenStreetMap contributors, ODbL 1.0 (`data/towers.csv`).
