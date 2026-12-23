---
title: "Lesson 5.3. Saved answers and speed"
---

We have written the same intermediate step, the totals by day, dozens of times already. Today we save it in the database under a name, so that any note can use it. Then we ask the server how much work each answer costs, and learn to make it find the rows it needs without going through the whole table.

## What we already know

**Where we are in the book.** This is the last lesson of the first part. We are building the database of the Pajares project, where every span of the line will have a record sheet: how many calls there were nearby on storm days, what forest is around it, what the terrain is like. A record sheet is put together from many steps, and it will be asked for many times: by us, by QGIS, by a report, by a colleague. So the steps have to be kept in the database under clear names, not rewritten in every note. And in the second part maps will come into the database: thousands of forest plots, hundreds of thousands of points. There it really matters whether the server goes through the whole table or finds what it needs at once. Today we learn both on familiar tables, while they are small and everything can be seen.

**What we already have.** The calls table `calls_112`: one row is a day, a municipality, a locality and an incident type together, and the last column says how many such incidents there were. We can add up rows by day and ask a question of the totals: for this we write the intermediate step after the word `WITH`. We can open a transaction (`BEGIN`), change data in it and undo everything (`ROLLBACK`). And we have put keys on the tables: for example, the `UNIQUE` rule, which does not let the same call row be written twice.

**What we cannot do yet.** Save a step so that all notes can use it, not just one. And find out how the server runs a note: whether it reads the whole table or finds the rows it needs at once.

**What we do today and why.** We learn to save a note under a name (a view), to save a ready answer (a materialized view), to read a note's query plan (`EXPLAIN ANALYZE`) and to set up a pointer for fast searching (an index). All this is the basis of speed and order in any working database, and it always comes up in job interviews.

We run the notes in DBeaver on a new sheet for the `pajares` database: in **Connections** we select **pajares**, then **SQL ▾ → New SQL script**. One note is one grey block and one press of `⌘↩` with the cursor inside it. We leave a blank line between notes, and no blank lines inside a note. This lesson creates three new objects in the database: a view, a materialized view and an index. They stay in the database and will be useful later. The lesson does not change the data in the tables: everything we change to test something is undone in a transaction.

## 1. How do we avoid writing the same day totals again and again?

We recall the intermediate step we have written in almost every note about days:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT count(*), sum(day_total), round(avg(day_total), 2)
FROM lena_days;
```

`30`, `58`, `1.93`: in 2025 Lena had 30 days with calls and 58 incidents, on average 1.93 incidents on such a day.

The step "add up the rows of one day" is always the same. Only the municipality, the years and the name of the step change: `lena_days`, `aller_days`, `days`.

**First thought:** no harm done; we will go on copying this piece into every new note.

While there are ten notes, this is bearable. But we think about what will happen in real work. There will be hundreds of notes with this step: in reports, in the span record sheet, in QGIS projects. One day the rule will change. For example, we decide not to count the type "Falta de suministro eléctrico". Then we will have to find and correct every copy. We forget one, and two reports show different numbers for the same day, and we will not understand why. A copy of code is a copy of a mistake.

We need the step to live in the database in one place, under one name, with all notes taking it from there. For this there is the **view** (in Spanish, vista).

**In short:** a view is a note saved in the database under a name; it is used like a table.

We compare this with a kitchen. A cake recipe is written once in a notebook. Everyone who wants a cake opens the notebook and bakes by the recipe. If the recipe is corrected, all the cakes from then on follow the new recipe. A view is a recipe in the database's notebook.

We save the totals by day for all municipalities at once:

```sql
CREATE VIEW day_totals AS
SELECT incident_date, municipality, sum(incidents) AS day_total
FROM calls_112
GROUP BY incident_date, municipality;
```

- `CREATE VIEW day_totals AS`: "create the view `day_totals` from the note below".
- The note below is the familiar totals, only by the pair "day + municipality": one answer row is one day of one municipality.

`Updated Rows 0`: a view adds no rows; it has only saved the note. In the tree it can be seen like this: in **Connections** we expand **pajares → Databases → pajares → Schemas → public**, select **public** and press `F5`. Next to the **Tables** folder there is a **Views** folder, and `day_totals` is now in it.

Now we ask the view questions, as if it were a table:

```sql
SELECT count(*), sum(day_total)
FROM day_totals;
```

`19460` and `35461`. 19,460 rows: that is how many "day + municipality" pairs had calls. And the sum is 35,461 incidents, exactly as many as in the whole calls table. Nothing has been lost and nothing added.

And the same question about Lena as at the start of the section, but now without the long step:

```sql
SELECT count(*), sum(day_total), round(avg(day_total), 2)
FROM day_totals
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';
```

`30`, `58`, `1.93`, as with `WITH`. The note is half as long and reads like an ordinary question to a table.

**Rule.** A step that many notes need is saved in the database as a view (`CREATE VIEW`). Then it is written once, and all notes count in the same way.

## 2. Does a view hold data?

We use a view as if it were a table. This raises a question: perhaps it really is a table, just one created by a note?

**First thought:** `CREATE VIEW` made a copy of the totals, as `CREATE TABLE … AS` made a copy of the Lena rows.

We test this with an experiment. If the view is a copy, it will stay the same after the calls table changes. If it is a recipe, it will show the change at once. We do not want to spoil the real data, so we open a transaction and undo everything at the end.

In DBeaver a transaction is opened with the note `BEGIN`. The **Auto** field on the DBeaver toolbar does not change: we open the transaction on the server, not with a button.

```sql
BEGIN;
```

`Updated Rows 0`. The transaction is open.

We add an invented row to the calls: 15 August 2025, Lena, CAMPOMANES, a fallen tree, 5 incidents. Lena had no calls in August 2025, so this will be a new day.

```sql
INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
VALUES ('2025-08-15', 'Lena', 'CAMPOMANES', 'Caída de árbol', 5);
```

`Updated Rows 1`.

We ask the view the same question as before:

```sql
SELECT count(*), sum(day_total)
FROM day_totals
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';
```

`31` and `63`. The view saw the new day and the five new incidents at once. So the first thought was wrong: there is no copy. Every time we ask `day_totals`, the server takes the saved note and runs it again on the table `calls_112`, as it is at that minute.

We undo the invented row:

```sql
ROLLBACK;
```

`Updated Rows 0`. We check that everything is back:

```sql
SELECT count(*), sum(day_total)
FROM day_totals
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';
```

`30` and `58`, as before.

**Rule.** A view holds no data; it holds only the note. So the answer of a view is always fresh: it is worked out again at every question.

## 3. How much work does a view's answer cost?

Since a view is worked out again at every question, we would like to know how much work the server does for one answer. The rows of the answer do not show this. But the server can tell us how it ran a note. For this we write `EXPLAIN ANALYZE` before the note.

**In short:** `EXPLAIN ANALYZE` runs the note and, instead of its answer, shows the plan: what steps the server took, how many rows passed through each step and how long it took.

It is like asking a pupil not only for the answer to a problem but also to show the working: what steps they took and in what order.

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM day_totals
WHERE municipality = 'Lena';
```

The answer is a table with one column, `QUERY PLAN`, one row for each line of the plan. Ours came out like this (the times will differ from computer to computer, but the numbers of rows will be the same):

```text
HashAggregate  (cost=760.49..765.98 rows=549 width=21) (actual time=2.250..2.303 rows=371.00 loops=1)
  Group Key: calls_112.incident_date
  Batches: 1  Memory Usage: 73kB
  Buffers: shared hit=347
  ->  Seq Scan on calls_112  (cost=0.00..757.59 rows=581 width=17) (actual time=0.007..2.107 rows=584.00 loops=1)
        Filter: (municipality = 'Lena'::text)
        Rows Removed by Filter: 32263
        Buffers: shared hit=347
Planning Time: 0.063 ms
Execution Time: 2.347 ms
```

A plan is read from the bottom up: the server starts with the deepest line, the one indented furthest to the right, and passes the result to the line above. We go through it step by step.

| step | line of the plan | what the server does | how many rows |
|---|---|---|---|
| 1 | `Seq Scan on calls_112` | reads the calls table in order, from the first row to the last | read them all, kept 584 |
| 2 | `Filter` and `Rows Removed by Filter: 32263` | tests the condition "municipality is Lena" on each row | threw away 32,263 rows |
| 3 | `HashAggregate` | adds up the remaining rows by day | 371 rows, 371 days |

What the other words mean:

- **Seq Scan** is a sequential scan: the server goes through the whole table, row by row.
- **cost** is an estimate of the work in the server's own units, made before running. The server uses it to choose which way to go.
- **rows** in the first brackets is how many rows the server *expected*; **rows** in the second brackets, after `actual`, is how many there *really* were. It expected about 580 and got 584: the server guessed well.
- **Buffers: shared hit=347** is how many pages of the table were read. The server keeps a table in pages of 8 kilobytes; 347 pages is our whole calls table.
- **Execution Time** is the running time in milliseconds.

The main thing we have seen: inside the plan of the view there is `Seq Scan on calls_112`. This is one more proof of what we found in section 2: the view holds no totals, and the server reads the whole calls table and adds it up again each time.

Two milliseconds is fast, because the table is small. But imagine the table a hundred times larger, and a hundred people opening the span record sheet every day. Each time the server will do the same heavy work and get the same answer.

**Rule.** To find out how the server runs a note, we put `EXPLAIN (ANALYZE)` before it and read the plan from the bottom up. We look above all at two things: whether the server reads the whole table (`Seq Scan`) and how many rows it threw away (`Rows Removed by Filter`).

## 4. Can we save the answer itself?

A view is a recipe: the cake is always fresh, but it is baked again every time. Sometimes we need something else: bake once and then take the ready cake out of the fridge many times. For this there is the **materialized view** (in Spanish, vista materializada).

**In short:** a materialized view is a saved note together with its answer; the answer lies in the database like a table.

```sql
CREATE MATERIALIZED VIEW day_totals_saved AS
SELECT *
FROM day_totals;
```

- `CREATE MATERIALIZED VIEW day_totals_saved AS`: "create the materialized view `day_totals_saved`".
- The note below takes everything from the view `day_totals`. The name `day_totals_saved` speaks for itself: these are the saved totals by day.

`Updated Rows 19460`: the server ran the note and wrote all 19,460 answer rows into the database. In the **Connections** tree, after `F5`, it appears in the **Materialized Views** folder next to **Views**.

We look at the plan of the same question about Lena now:

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM day_totals_saved
WHERE municipality = 'Lena';
```

Ours:

```text
Seq Scan on day_totals_saved  (cost=0.00..308.80 rows=72 width=44) (actual time=0.012..1.155 rows=371.00 loops=1)
  Filter: (municipality = 'Lena'::text)
  Rows Removed by Filter: 19089
  Buffers: shared hit=128
Planning Time: 0.019 ms
Execution Time: 1.182 ms
```

The calls table no longer appears in the plan, and there is no adding up by day: the server reads the ready totals, 128 pages instead of 347. The answer is the same: Lena's 371 days.

But a ready answer has a price. We repeat the experiment of section 2, now with both views at once.

```sql
BEGIN;
```

`Updated Rows 0`.

```sql
INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
VALUES ('2025-08-15', 'Lena', 'CAMPOMANES', 'Caída de árbol', 5);
```

`Updated Rows 1`.

**Prediction.** The ordinary view will show 31 days and 63 incidents, as in section 2. And the saved one?

```sql
SELECT count(*), sum(day_total)
FROM day_totals_saved
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';
```

`30` and `58`. The saved view does not see the new day: its answer was written when we created it and has not changed since. It is like a class photo: if a new pupil joins the class, they are not in the old photo.

To update the saved answer, it is worked out again with the command `REFRESH MATERIALIZED VIEW`:

```sql
REFRESH MATERIALIZED VIEW day_totals_saved;
```

The server ran the saved note again and replaced the old answer with the new one.

```sql
SELECT count(*), sum(day_total)
FROM day_totals_saved
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';
```

`31` and `63`. Now the saved view also sees the invented day. We undo everything:

```sql
ROLLBACK;
```

`Updated Rows 0`. The refresh was inside the transaction, so it was undone together with the invented row:

```sql
SELECT count(*), sum(day_total)
FROM day_totals_saved
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';
```

`30` and `58`, as before.

We compare the two ways:

| | view `VIEW` | materialized view `MATERIALIZED VIEW` |
|---|---|---|
| what it keeps | only the note | the note and its answer |
| when it works it out | at every question | when created and at `REFRESH` |
| answer | always fresh | as it was at the last refresh |
| speed | as much as the note costs | like reading a ready table |
| comparison | a recipe in the notebook | a ready cake in the fridge |

When do we choose which? Our calls table changes rarely: SEPA sends a new export every few months. Its totals can be saved and refreshed after each new export. The span record sheet is also put together from heavy steps, and it is opened often: this is a job for a materialized view. But if the data change every minute and the answer must be exact right now, we need an ordinary view.

**Rule.** A materialized view keeps a ready answer: reading it is fast, but it does not change by itself. After every change in the data it is refreshed with the command `REFRESH MATERIALIZED VIEW`. We choose like this: data change rarely but are asked for often, materialized; the answer must always be fresh, ordinary.

## 5. How does the server find the rows of one day?

So far the plan has shown `Seq Scan`: the server went through the whole table. We look at the most common question of our book, the rows of one day:

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM calls_112
WHERE incident_date = '2018-10-28';
```

**First thought:** the server will again read all 32,847 rows and throw away the ones it does not need, as with Lena.

Ours:

```text
Index Scan using calls_112_incident_date_municipality_locality_incident_type_key on calls_112  (cost=0.41..312.54 rows=219 width=56) (actual time=0.019..0.074 rows=227.00 loops=1)
  Index Cond: (incident_date = '2018-10-28'::date)
  Index Searches: 1
  Buffers: shared hit=13
Planning Time: 0.236 ms
Execution Time: 0.130 ms
```

The first thought is wrong. Instead of `Seq Scan` there is `Index Scan`, a search through an index. There is no `Rows Removed by Filter` line at all: the server threw nothing away. It found the 227 rows of that day at once and read only 13 pages out of 347.

**In short:** an index is a separate list of a column's values, put in order, with a note next to each value of where the rows with it lie.

It is like the index at the back of a thick textbook. To find the pages on photosynthesis, we do not leaf through the whole book: we open the index, where the words stand in alphabetical order, quickly find "photosynthesis" and see the page numbers.

But where did our index come from? We did not create it. We look at the long name in the plan: `calls_112_incident_date_municipality_locality_incident_type_key`. This is the `UNIQUE` rule we put on the calls table so that one row cannot get into it twice. To check quickly at every new row whether the same row already exists, the server itself built an index on the four columns of this rule. PostgreSQL does this for every primary key and every `UNIQUE` rule [3].

Such an index is called a **B-tree**. It is the kind of index PostgreSQL builds unless asked for another [3]. It suits questions of "equal", "greater", "less" and "between" (`BETWEEN`): anything that can be put in order.

**Rule.** A primary key and a `UNIQUE` rule create an index by themselves. If the plan shows `Index Scan`, the server found the rows through the index and did not go through the table.

## 6. Why did the index not help for Lena?

Our index also has the municipality column. So why did the server look for Lena in section 3 by going through the whole table? We ask it again, now directly on the table:

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM calls_112
WHERE municipality = 'Lena';
```

Ours:

```text
Seq Scan on calls_112  (cost=0.00..757.59 rows=581 width=56) (actual time=0.007..2.126 rows=584.00 loops=1)
  Filter: (municipality = 'Lena'::text)
  Rows Removed by Filter: 32263
  Buffers: shared hit=347
Planning Time: 0.049 ms
Execution Time: 2.169 ms
```

`Seq Scan` again: all 347 pages read, 32,263 rows thrown away.

We recall how the index is built. Its values are put in order by the first column, the date. Within one date, by municipality; within a municipality, by locality, and so on. It is like a phone book, where people are listed by surname, and with the same surname by first name. Finding all the Garcías is easy. But to find everyone called María the phone book does not help: the Marías are scattered across all the surnames, and it is easier to leaf through the whole book. It is the same for us: the municipality is second in the index, and the Lena rows are scattered all over the index, among 4,515 different dates.

The PostgreSQL documentation puts it like this: an index of several columns works best when the condition contains its first, leftmost columns [4].

So for questions by municipality we need an index of its own, with the municipality first. We create it:

```sql
CREATE INDEX calls_112_municipality_idx
ON calls_112 (municipality);
```

- `CREATE INDEX calls_112_municipality_idx`: "create an index named `calls_112_municipality_idx`". We make up the name ourselves; it is handy when it shows the table and the column, and `idx` at the end stands for index.
- `ON calls_112 (municipality)`: "on the table `calls_112`, on the column `municipality`".

`Updated Rows 0`. The server went through the table once and built a list of the municipalities in alphabetical order, with the addresses of the rows. The same question:

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM calls_112
WHERE municipality = 'Lena';
```

Ours:

```text
Bitmap Heap Scan on calls_112  (cost=8.79..375.09 rows=581 width=56) (actual time=0.076..0.285 rows=584.00 loops=1)
  Recheck Cond: (municipality = 'Lena'::text)
  Heap Blocks: exact=230
  ->  Bitmap Index Scan on calls_112_municipality_idx  (cost=0.00..8.65 rows=581 width=0) (actual time=0.047..0.047 rows=584.00 loops=1)
        Index Cond: (municipality = 'Lena'::text)
Execution Time: 0.334 ms
```

(On screen there will be more lines, `Buffers`, `Index Searches` and `Planning`; they are left out here to keep the plan short.)

We read from the bottom up:

| step | line of the plan | what the server does |
|---|---|---|
| 1 | `Bitmap Index Scan on calls_112_municipality_idx` | finds the word "Lena" in the new index and all the addresses of its rows: 584 |
| 2 | `Bitmap Heap Scan on calls_112` | goes to the table only for the pages where these rows lie: 230 pages |

There is no more `Rows Removed by Filter`. Our time is about a third of a millisecond instead of two.

Why are there still 230 pages out of 347? The Lena rows lie mixed with the rows of other municipalities, on many different pages of the table, and the server still has to fetch each of these pages. So on a small table the gain is modest. But on a table of millions of rows the difference is seconds against minutes.

An index also has a price:

- It takes up space. This index takes about 250 kilobytes for us.
- It has to be kept up to date: every `INSERT`, `UPDATE` and `DELETE` on the table also changes all its indexes. So indexes are put on the columns that are often searched, not on every column.
- The server may not use it. If a large part of the table fits the condition, reading it in order is cheaper than jumping from address to address. The PostgreSQL documentation shows this with examples: when 7,000 rows out of 10,000 fit, the server chooses `Seq Scan` even though there is an index [5].

**Rule.** An index helps to search by its first column. For frequent questions by another column we set up an index of its own (`CREATE INDEX`) and check in the plan that the server uses it.

## 7. When there is an index but the server does not see it

We count the rows of 2025. We have had a note by date before:

```sql
SELECT count(*)
FROM calls_112
WHERE extract(year FROM incident_date) = 2025;
```

`2959` rows.

**First thought:** the condition is on the date, and there is an index on the date, so the server will find the rows through the index.

We check:

```sql
EXPLAIN (ANALYZE)
SELECT count(*)
FROM calls_112
WHERE extract(year FROM incident_date) = 2025;
```

Ours (without the `Buffers` and `Planning` lines):

```text
Aggregate  (cost=840.11..840.12 rows=1 width=8) (actual time=5.091..5.092 rows=1.00 loops=1)
  ->  Seq Scan on calls_112  (cost=0.00..839.70 rows=164 width=0) (actual time=3.263..4.888 rows=2959.00 loops=1)
        Filter: (EXTRACT(year FROM incident_date) = '2025'::numeric)
        Rows Removed by Filter: 29888
Execution Time: 5.126 ms
```

`Seq Scan`, 29,888 rows thrown away. The index was not used.

Why? The index holds dates: `2025-01-03`, `2025-01-04` and so on. But in the condition we asked not about the date but about *the result of a calculation on the date*, the year. To find out the year of each row, the server had to work out `extract` for all 32,847 rows. The index of a textbook has the word "photosynthesis", but not a list of "all the words with nine letters". To answer such a question we would have to read every word.

The same question can be asked so that the condition holds the column itself, not a calculation on it. "The year 2025" is the same as "the date between 1 January and 31 December 2025":

```sql
EXPLAIN (ANALYZE)
SELECT count(*)
FROM calls_112
WHERE incident_date BETWEEN '2025-01-01' AND '2025-12-31';
```

Ours:

```text
Aggregate  (cost=192.23..192.24 rows=1 width=8) (actual time=0.726..0.727 rows=1.00 loops=1)
  ->  Index Only Scan using calls_112_incident_date_municipality_locality_incident_type_key on calls_112  (cost=0.41..184.84 rows=2958 width=0) (actual time=0.020..0.509 rows=2959.00 loops=1)
        Index Cond: ((incident_date >= '2025-01-01'::date) AND (incident_date <= '2025-12-31'::date))
        Heap Fetches: 0
Execution Time: 0.743 ms
```

The same 2,959 rows, but through the index. `Index Only Scan` means that the server tries to manage with the index alone: to count rows, it does not need the table rows themselves. `Heap Fetches` is how many times it still had to look into the table; ours was 0, and on another computer the number may differ, which is not an error. Our time is noticeably shorter, although on such a small table both are fractions of a millisecond and milliseconds.

We check that the answer really is the same:

```sql
SELECT count(*)
FROM calls_112
WHERE incident_date BETWEEN '2025-01-01' AND '2025-12-31';
```

`2959`.

**Rule.** An index works only when the condition holds the column itself. A function on the column (`extract`, `lower`, `to_char`) hides it from the index. So conditions on dates are written as a range (`BETWEEN`), not through the year or the month.

## Applying it to any data

Every time a query repeats or runs slowly, we ask ourselves:

1. **Do many notes need this step?** We save it as a view (`CREATE VIEW`), so that it is written once.
2. **Is the step heavy, asked for often, while the data change rarely?** We save the answer as a materialized view and refresh it (`REFRESH MATERIALIZED VIEW`) after every change in the data.
3. **Does the note run slowly?** We look at the plan (`EXPLAIN (ANALYZE)`): if it shows `Seq Scan` and almost everything was thrown away (`Rows Removed by Filter`), we look for the column that needs an index.
4. **Is there an index, but the plan shows `Seq Scan`?** We check that the index column comes first in the condition and has no function on it.

The same order of checks works in any database. We take the population table: its primary key has two columns, the municipality code and the year. So it has an index with the code first. We ask by year:

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM population
WHERE year = 2025;
```

Ours: `Seq Scan on population`, `Rows Removed by Filter: 2340`, 78 rows found. The year is second in the index, and the server reads the table in order.

And by municipality code:

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM population
WHERE ine_code = '33002';
```

Ours: `Bitmap Index Scan on population_pkey`, 31 rows, all the years of Aller, with no rows thrown away. The code is first in the index, and the server finds it at once. The phone book again: by surname, fast; by first name, page by page.

## We save the sheet

`⌘S` → right-click the tab → **Rename File** → `05_03_views_indexes.sql`.

## Programmer's tricks

`EXPLAIN ANALYZE` not only shows the plan: it **runs** the note. For `SELECT` this does no harm. But if we put it before `UPDATE` or `DELETE`, the data really do change, although we see the answer only as a plan [5]. So the plan of a changing note is looked at inside a transaction, which is then undone:

```sql
BEGIN;
```

```sql
EXPLAIN (ANALYZE)
DELETE FROM calls_112
WHERE municipality = 'Lena';
```

The plan shows `Delete on calls_112`, and below it how the server found the 584 Lena rows (through our new index).

```sql
ROLLBACK;
```

We check that the rows are in place:

```sql
SELECT count(*)
FROM calls_112
WHERE municipality = 'Lena';
```

`584`. Without `BEGIN` and `ROLLBACK` there would be `0` here.

## Worth knowing

The B-tree was invented in 1970 by Rudolf Bayer and Edward McCreight, who were working at the research laboratories of the Boeing company. Their report is called "Organization and Maintenance of Large Ordered Indices" [6]. They tested their trees on an IBM 360/44 machine with disks and built indexes of up to 100,000 keys [6]. Our calls table, 32,847 rows, would be a medium-sized index by the standards of that experiment. Today the B-tree is the index PostgreSQL builds unless asked for another [3].

## Possible errors

**`relation "day_totals" already exists`, code `42P07`.** A view with this name already exists: the note was run a second time. If the note of the view needs to change, we write `CREATE OR REPLACE VIEW day_totals AS …`; then the old note is replaced with the new one.

**`cannot drop view day_totals because other objects depend on it`, code `2BP01`.** We are trying to drop the view on which `day_totals_saved` is built. The server does not let us break what depends on it. For the same reason, because of the views, the table `calls_112` itself cannot be dropped either. First the dependent object is dropped (`DROP MATERIALIZED VIEW day_totals_saved;`), then the one it depends on.

**The materialized view shows old numbers.** The data have changed, and `REFRESH MATERIALIZED VIEW` has not been run since. We run it.

**`cannot change materialized view "day_totals_saved"`.** We are trying to change the rows of a materialized view with `INSERT`, `UPDATE` or `DELETE`. This is not allowed: it changes only through `REFRESH` [2]. We change the source table and refresh the view.

**There is an index, but the plan shows `Seq Scan`.** Three reasons: the index column is not the first (section 6), there is a function on the column (section 7), or a large part of the table fits the condition, and the server honestly chose to read in order.

**The index has gone.** It was created inside a transaction, and then `ROLLBACK` was run. `CREATE INDEX` is undone together with the transaction too. We create the index again outside a transaction.

**After `EXPLAIN (ANALYZE)` for `UPDATE` or `DELETE` the data have changed.** That is as it should be: `EXPLAIN ANALYZE` runs the note. We look at such plans only inside `BEGIN` … `ROLLBACK`.

## What we understood

A step that many notes need is not copied but kept in the database under a name. And we do not guess about speed: we ask the server itself.

- A view (`CREATE VIEW`) keeps only the note and works it out again at every question: the answer is always fresh. It is a recipe in the notebook.
- A materialized view (`CREATE MATERIALIZED VIEW`) keeps both the note and the answer: reading it is fast, but after the data change it is refreshed (`REFRESH MATERIALIZED VIEW`). It is a ready cake in the fridge.
- `EXPLAIN (ANALYZE)` runs the note and shows the plan. We read it from the bottom up: `Seq Scan` means the server goes through the whole table, `Index Scan` means it finds the rows through an index; `Rows Removed by Filter` is how much was read for nothing.
- A B-tree index is a pointer in which the values stand in order. A primary key and `UNIQUE` create one by themselves. We set up our own index with the command `CREATE INDEX`.
- An index helps when the condition holds its first column, with no function on it, and when a small part of the table fits the condition.

With these tools we will put the span record sheet together: each step a view with a clear name, the finished record sheet a materialized view, and the searches on the maps of the second part sped up by indexes.

## Three questions

**1. How does a view differ from a materialized view?**

:::{dropdown} Answer

A view keeps only the note and runs it again at every question, so its answer is always fresh. A materialized view also keeps the answer: reading it is faster, but after the data change the answer is out of date until it is refreshed with the command `REFRESH MATERIALIZED VIEW`.
:::

**2. Why did the calls table already have an index, although we had not created one?**

:::{dropdown} Answer

We put a `UNIQUE` rule on four of its columns. To check quickly whether such a row already exists, the server itself built a B-tree index on these columns. It does this for every primary key and every `UNIQUE` rule.
:::

**3. Why does the condition `extract(year FROM incident_date) = 2025` not use the index on the date, while `incident_date BETWEEN '2025-01-01' AND '2025-12-31'` does?**

:::{dropdown} Answer

The index holds the dates themselves. The first condition has a calculation on the date, and to find out the year the server has to work it out for every row, so it reads the whole table. The second condition has the column itself, and the server finds the range of dates in the index at once.
:::

## Warm-up

The first five tasks go through the steps of the lesson on totals by year.

**4. Create the view `municipality_years`: the incidents of each municipality in each year. How many rows does it have, what is the sum, and how many incidents did Aller have in 2024?**

:::{dropdown} Answer

```sql
CREATE VIEW municipality_years AS
SELECT municipality,
       extract(year FROM incident_date)::int AS year,
       sum(incidents) AS incidents
FROM calls_112
GROUP BY municipality, extract(year FROM incident_date);
```

`Updated Rows 0`.

```sql
SELECT count(*), sum(incidents)
FROM municipality_years;
```

`1097` rows, `35461` incidents, as many as in the whole calls table.

```sql
SELECT incidents
FROM municipality_years
WHERE municipality = 'Aller'
  AND year = 2024;
```

`12`.
:::

**5. Prove by experiment that `municipality_years` holds no data: in a transaction, add an Aller row for 15 August 2024 (MOREDA, "Caída de árbol", 3 incidents), look at Aller's total for 2024 and undo everything.**

:::{dropdown} Answer

```sql
BEGIN;
```

```sql
INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
VALUES ('2024-08-15', 'Aller', 'MOREDA', 'Caída de árbol', 3);
```

```sql
SELECT incidents
FROM municipality_years
WHERE municipality = 'Aller'
  AND year = 2024;
```

`15`: the view saw the three new incidents at once.

```sql
ROLLBACK;
```

After `ROLLBACK` the same note gives `12` again.
:::

**6. Save the answer of `municipality_years` as the materialized view `municipality_years_saved`. Repeat the experiment of task 5: what do the two views show before and after `REFRESH`?**

:::{dropdown} Answer

```sql
CREATE MATERIALIZED VIEW municipality_years_saved AS
SELECT *
FROM municipality_years;
```

`Updated Rows 1097`.

```sql
BEGIN;
```

```sql
INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
VALUES ('2024-08-15', 'Aller', 'MOREDA', 'Caída de árbol', 3);
```

```sql
SELECT (SELECT incidents FROM municipality_years
        WHERE municipality = 'Aller' AND year = 2024) AS view_now,
       (SELECT incidents FROM municipality_years_saved
        WHERE municipality = 'Aller' AND year = 2024) AS saved;
```

`15` and `12`: the ordinary view is fresh, the saved one is not.

```sql
REFRESH MATERIALIZED VIEW municipality_years_saved;
```

After the refresh the saved view also shows `15`.

```sql
ROLLBACK;
```

After `ROLLBACK` both show `12` again.
:::

**7. Of the two conditions, `year = 2024` and `ine_code = '33002'`, which makes the server search the population table through an index, and which makes it go through the table? Check with the plan.**

:::{dropdown} Answer

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM population
WHERE year = 2024;
```

`Seq Scan on population`, 78 rows found, `Rows Removed by Filter: 2340`: the year is second in the primary key.

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM population
WHERE ine_code = '33002';
```

`Bitmap Index Scan on population_pkey`, 31 rows: the code is first in the primary key.
:::

**8. Count the call rows for November 2019 in two ways: with `to_char(incident_date, 'YYYY-MM') = '2019-11'` and with a range of dates. Which one uses the index?**

:::{dropdown} Answer

```sql
EXPLAIN (ANALYZE)
SELECT count(*)
FROM calls_112
WHERE to_char(incident_date, 'YYYY-MM') = '2019-11';
```

`Seq Scan`, 828 rows found, `Rows Removed by Filter: 32019`: the function on the column hides the date from the index.

```sql
EXPLAIN (ANALYZE)
SELECT count(*)
FROM calls_112
WHERE incident_date BETWEEN '2019-11-01' AND '2019-11-30';
```

`Index Only Scan` through the index of the `UNIQUE` rule, the same 828 rows.
:::

The last three tasks are on what we learnt earlier, now with the view `municipality_years`.

**9. In which years did Aller have the most incidents? Show the first three places.**

:::{dropdown} Answer

```sql
WITH aller_places AS (
    SELECT year, incidents,
           rank() OVER (ORDER BY incidents DESC) AS place
    FROM municipality_years
    WHERE municipality = 'Aller'
)
SELECT year, incidents, place
FROM aller_places
WHERE place <= 3
ORDER BY place, year;
```

Four rows: 2018 with `56`, place 1; 2022 with `30`, place 2; 2015 and 2019 with `29` each, both in place 3. With `LIMIT 3` instead of the condition on the place, one of the two third-place years would have disappeared, and the server would have decided which.
:::

**10. How did the number of incidents in Lena change in 2019 compared with 2018?**

:::{dropdown} Answer

```sql
WITH lena AS (
    SELECT year, incidents,
           incidents - lag(incidents) OVER (ORDER BY year) AS change
    FROM municipality_years
    WHERE municipality = 'Lena'
)
SELECT year, incidents, change
FROM lena
WHERE year = 2019;
```

`2019`, `54`, `-44`: 44 incidents fewer than in 2018 (98).
:::

**11. How many incidents per 1,000 residents did Aller have in 2024? Take the totals from the view.**

:::{dropdown} Answer

```sql
SELECT my.incidents,
       p.population,
       round(my.incidents * 1000.0 / p.population, 2) AS per_1000
FROM municipality_years my
JOIN municipality_codes m ON m.name_112 = my.municipality
JOIN population p ON p.ine_code = m.ine_code
                 AND p.year = my.year
WHERE my.municipality = 'Aller'
  AND my.year = 2024;
```

`12` incidents, `10012` residents, `1.20` per 1,000. The answer is the same as from the calls table, but the note is shorter: there is no need to add up by year, because the view has already done it.
:::

## Sources

1. PostgreSQL 18 Documentation, CREATE VIEW – https://www.postgresql.org/docs/18/sql-createview.html (checked 21.12.2026).
2. PostgreSQL 18 Documentation, 39.3. Materialized Views – https://www.postgresql.org/docs/18/rules-materializedviews.html; REFRESH MATERIALIZED VIEW – https://www.postgresql.org/docs/18/sql-refreshmaterializedview.html (checked 21.12.2026).
3. PostgreSQL 18 Documentation, 11.2. Index Types – https://www.postgresql.org/docs/18/indexes-types.html; 11.6. Unique Indexes – https://www.postgresql.org/docs/18/indexes-unique.html (checked 21.12.2026).
4. PostgreSQL 18 Documentation, 11.3. Multicolumn Indexes – https://www.postgresql.org/docs/18/indexes-multicolumn.html (checked 21.12.2026).
5. PostgreSQL 18 Documentation, 14.1. Using EXPLAIN – https://www.postgresql.org/docs/18/using-explain.html (checked 21.12.2026).
6. R. Bayer, E. McCreight, "Organization and Maintenance of Large Ordered Indices", Boeing Scientific Research Laboratories, Mathematical and Information Sciences Report No. 20, July 1970 – https://infolab.usc.edu/csci585/Spring2010/den_ar/indexing.pdf (checked 21.12.2026).
7. The book's data sheet, `data/README.md` – https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md (checked 21.12.2026). «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» Population: «Elaboración propia con datos extraídos del sitio web del INE: www.ine.es».
