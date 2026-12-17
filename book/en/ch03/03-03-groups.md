---
title: "Lesson 3.3. Totals by group"
---

A database table can hold thousands or millions of rows, but a person needs a short answer: how many, how much in total, how much on average, and all of it for each category separately. For this SQL has aggregate functions, which fold many rows into one number, and `GROUP BY`, which first sorts the rows into groups and then works out a total for each group. In this lesson we see how this works, in which order the server runs such a note, and where the traps are. Then we answer two questions about our data: in which season are there more calls, and which days were the hardest?


## Warm-up

We answer ourselves, without hints; the answers are at the end of the lesson.

**1.** What does `extract(month FROM incident_date)` return, and what does `to_char(incident_date, 'MM')` return: a number or text?

:::{dropdown} Answer
`extract`, a number; `to_char`, text (`02`, with a leading zero).
:::

**2.** What does `coalesce(locality, '(not recorded)')` do, and does it change the table?

:::{dropdown} Answer
It puts `'(not recorded)'` instead of `NULL` in the answer of the note. It does not change the table: the table still holds `NULL`.
:::

**3.** Why does `WHERE locality NOT IN ('PAJARES', NULL)` return no rows at all?

:::{dropdown} Answer
For each row the server also checks "not equal to `NULL`", and a comparison with `NULL` gives "unknown". "Unknown" does not pass `WHERE`.
:::

**4.** Which two numbers proved that the 112 file was loaded complete?

:::{dropdown} Answer
32,847 rows and 35,461 incidents.
:::

## What we will learn

The task this lesson solves comes up in any work with data:

| Data | Question |
|---|---|
| a shop's sales | how much of each product was sold in a month? |
| hospital patients | how many patients are in each ward, and what is the average length of stay? |
| sensors on a bridge | what is the average and the highest reading of each sensor over a day? |
| 112 calls | how many calls of each type, in each month, on each day? |

In every case the question has the same form: **sort the rows by some feature and work out a total for each pile**. In SQL this is solved with one technique, and after the lesson we will be able to:

- fold many rows into one number with the aggregate functions `count`, `sum`, `avg`, `min`, `max`;
- count not all rows but different values: `count(DISTINCT …)`;
- sort rows into groups with `GROUP BY`, by a column or by a calculated value;
- pick groups by their totals with `HAVING`, and understand how this differs from `WHERE`;
- know the order in which the server runs such a note, and avoid the traps: a column without a total, a total in `WHERE`, integer division, `NULL` in totals.

## First without a computer: a total and a group

Imagine a small table of six rows. Let it be a log of calls over two days:

| `incident_date` | `incident_type` | `incidents` |
|---|---|---|
| 2018-10-27 | Caída de árbol | 1 |
| 2018-10-27 | Caída de árbol | 2 |
| 2018-10-27 | Falta de suministro eléctrico | 1 |
| 2018-10-28 | Caída de árbol | 3 |
| 2018-10-28 | Falta de suministro eléctrico | 1 |
| 2018-10-28 | Falta de suministro eléctrico | 1 |

**A total for the whole table.** If we ask "how many rows?", the answer is 6. "How many incidents in total?": 1 + 2 + 1 + 3 + 1 + 1 = 9. Six rows have folded into one number. A function that does this is called an **aggregate function**.

This is how aggregate functions differ from functions that work on a row. `lower` (which makes letters small) or `extract` (which takes the month out of a date) take one value from one row and return one value for that same row. As many rows go in as come out. An aggregate function takes the values of **many rows** and returns **one**.

| Row functions | Aggregate functions |
|---|---|
| one row → one value | many rows → one value |
| `lower`, `extract`, `coalesce`, `round` | `count`, `sum`, `avg`, `min`, `max` |
| as many rows in the answer | one row in the answer for the whole pile |

**A total by group.** Now we ask: "how many incidents of each type?" We sort the rows into two piles, like field cards on a desk:

| Pile | Rows | `count` | `sum(incidents)` |
|---|---|---|---|
| Caída de árbol | 1st, 2nd, 4th | 3 | 1 + 2 + 3 = 6 |
| Falta de suministro eléctrico | 3rd, 5th, 6th | 3 | 1 + 1 + 1 = 3 |

This is what `GROUP BY` does: **it sorts the rows into piles by equal value, and then the aggregate functions work out each pile separately**. The answer has one row for each pile [1].

We can sort by another feature, and then we get other piles. By date there will be two piles, the 27th and the 28th, of three rows each, with sums of 4 and 5. The same six rows, a different question, different piles. Choosing the feature is choosing the question.

## Aggregate functions

| Function | What it calculates | In the small table |
|---|---|---|
| `count(*)` | all rows | 6 |
| `count(column)` | rows where the column has a value (not `NULL`) | 6 |
| `count(DISTINCT column)` | how many **different** values; `NULL` is not counted | `count(DISTINCT incident_type)` = 2 |
| `sum(column)` | the sum of the values | `sum(incidents)` = 9 |
| `avg(column)` | the average: the sum divided by the number of values | `avg(incidents)` = 9 / 6 = `1.5` |
| `min(column)`, `max(column)` | the smallest and the largest value | `max(incidents)` = 3 |

Two properties worth remembering for any database:

- **Aggregate functions skip `NULL`** [2]. `count(*)` counts rows, while `count(column)` counts only the rows with a value. `avg` divides the sum by the number of values, not the number of rows: if two of six rows have no value, the average is taken over four. `NULL` means "unknown", and the server does not put zero in its place.
- **If there are no rows at all, `count` gives 0, while `sum`, `avg`, `min` and `max` give `NULL`** [3]. The sum of "nothing" is not zero but "unknown". If we need zero, we put it in with the `coalesce` function (it returns the first known value from a list): `coalesce(sum(incidents), 0)`.

## How `GROUP BY` is written

```sql
SELECT grouping_key,
       aggregate_function(…) AS name
FROM table_name
GROUP BY grouping_key;
```

The main rule: **when a note has `GROUP BY`, its `SELECT` may contain only the grouping key and aggregate functions** [1]. The small table shows why. The "Caída de árbol" pile has three rows with the dates 27th, 27th and 28th. If we ask for `SELECT incident_type, incident_date … GROUP BY incident_type`, the server does not know which of the three dates to show in the one row of the answer, and it refuses:

```text
ERROR: column "calls_112.incident_date" must appear in the GROUP BY clause or be used in an aggregate function
```

The message suggests two ways out: either also group by this column (add it to `GROUP BY`), or fold it with an aggregate function, for example `max(incident_date)` (the latest date in the pile).

We can group not only by a column but also **by a calculated value**: by the month from a date, by a label from `CASE` (a choice by conditions: "when the condition is true, write this, otherwise that") [1].

## On our data: piles by type

Now the same on the table `calls_112`: 32,847 rows of 112 Asturias calls. In **Connections** we select **pajares**, then **SQL ▾ → New SQL script**. We write all the notes of the lesson on this sheet.

The question: how many rows and incidents are there for each incident type?

```sql
SELECT incident_type,
       count(*) AS n_rows,
       sum(incidents) AS n_incidents
FROM calls_112
GROUP BY incident_type
ORDER BY n_incidents DESC;
```

The server sorts the 32,847 rows into piles by the value of `incident_type`. There are as many piles as there are different types. For each one it counts the rows and the sum of incidents. `ORDER BY n_incidents DESC` puts the piles in order from the largest sum to the smallest. We can sort directly by the name `n_incidents` that we gave the total with `AS`.

**Prediction.** We estimate before running it. The answer will have as many rows as there are different incident types in the table. And in each row `n_incidents` is no smaller than `n_rows`: the rule `CHECK (incidents > 0)`, which we put on the table when we created it, requires at least one incident in every row. `⌘↩`:

![Fig. 1. The note with GROUP BY (1); five type piles (2); 5 rows in the answer (3).](../../images/ch03/03-03-01-group-by-type.png)

**Five rows**: the table has five different incident types. In each row `n_incidents` is greater than or equal to `n_rows`, as we expected.

A check that costs nothing: the two types about power lines, `Caída de tendido eléctrico o poste` and `Árbol o rama sobre tendido eléctrico`, are rows 3 and 5, with 4,398 and 490 rows. Earlier we counted them together with `OR` (the "or" condition) and got 4,888. The same sum by another path.

We should also be honest about what the numbers themselves say: most calls are about trees on the road. These are calls, not damage. A tree on a road is seen at once and someone calls; a tree on the wires in a forest may be seen by nobody.

## Piles by a calculated value: the month

The question: in which months are there more calls? We take the month out of the date with `extract(month FROM incident_date)`, which returns the month number as a number from 1 to 12. And we group by it:

```sql
SELECT extract(month FROM incident_date) AS month,
       count(*) AS n_rows,
       sum(incidents) AS n_incidents
FROM calls_112
GROUP BY extract(month FROM incident_date)
ORDER BY month;
```

For each row the server first calculates the month: `2018-10-28` gives 10. Then it groups. Pile "10" gets the Octobers of all years at once: 2017, 2018, 2025.

In `GROUP BY` we repeated the whole expression. PostgreSQL allows a shorter form, by the name from `AS`: `GROUP BY month` [4]. But the strict SQL standard does not require other databases to accept it, while the full form works everywhere and shows at once what we are grouping by.

![Fig. 2. Grouping by month (1); 12 piles in calendar order (2).](../../images/ch03/03-03-02-group-by-month.png)

**12 rows**, and the months are in order: the month here is a number, so the sorting is calendar order. The largest piles are November (4,157 rows) and February (4,057); the smallest is April (1,471). October, November, December, January and February are noticeably larger than the summer months.

Here we add a scientific caveat. The data run from 15 June 2012 to 19 November 2026, so the months from June to November appear in the table one year more often than those from December to May, and the first June (the data start on the 15th) and the last November are incomplete. The difference is one year out of fifteen. November is almost three times as large as April, and one year does not explain such a difference. But when we compare groups, we always ask ourselves: **are they built the same way?**

## Piles by a label, and `count(DISTINCT …)`

We split the year into two parts: the months from November to March and all the others. The `CASE` choice puts the label, and we group by this label. At the same time we count how many different months ended up in each pile:

```sql
SELECT CASE
           WHEN extract(month FROM incident_date) IN (11, 12, 1, 2, 3) THEN 'Nov-Mar'
           ELSE 'Apr-Oct'
       END AS season,
       count(DISTINCT extract(month FROM incident_date)) AS n_months,
       count(*) AS n_rows,
       sum(incidents) AS n_incidents
FROM calls_112
GROUP BY CASE
             WHEN extract(month FROM incident_date) IN (11, 12, 1, 2, 3) THEN 'Nov-Mar'
             ELSE 'Apr-Oct'
         END
ORDER BY season;
```

`count(DISTINCT …)` counts not rows but different values [2]. The `Nov-Mar` pile has thousands of rows, but among them there are exactly as many different months as we listed in the rule.

![Fig. 3. Grouping by the CASE label (1); two piles (2).](../../images/ch03/03-03-03-season.png)

**Two rows.** `Apr-Oct` has 7 months and 15,033 rows; `Nov-Mar` has 5 months and 17,814 rows. Fewer months, but more rows.

But comparing piles of different size directly is not fair: it is like comparing the harvest from a 5-hectare field with that from a 7-hectare field. It is fairer to compare the harvest per hectare, that is, rows **per month**. For this we have to divide, and division in SQL has a trap.

## The server as a calculator, and integer division

A note can also work without a table, simply as a calculator:

```sql
SELECT 15033 + 17814 AS total,
       7 / 2 AS seven_halves,
       7.0 / 2 AS seven_halves_exact;
```

- `15033 + 17814`: we check that the two piles together make the whole table. The server does the adding, not us.
- `7 / 2` and `7.0 / 2` are the same division. In the first both numbers are whole; in the second one has a fractional part. In SQL the fractional part is separated by a point.

![Fig. 4. The calculator note (1) and the answer: 32,847, 3 and 3.5 (2).](../../images/ch03/03-03-04-calculator.png)

`15033 + 17814` = 32,847: the piles together make the whole table, and no row has been lost or counted twice.

But `7 / 2` gave **3**. When both numbers are whole, the server divides **as integers**: the fractional part is thrown away, not rounded [5]. There is no error and no warning. `7.0 / 2` gave `3.5`: one number has a fractional part, and the division is exact. (The server returns `3.5` with a long tail of zeros; DBeaver drops them when displaying it.)

`count` always returns a whole number. So `count(*) / count(…)` is integer division too. We calculate rows per month and see what we get:

```sql
SELECT CASE
           WHEN extract(month FROM incident_date) IN (11, 12, 1, 2, 3) THEN 'Nov-Mar'
           ELSE 'Apr-Oct'
       END AS season,
       count(DISTINCT extract(month FROM incident_date)) AS n_months,
       count(*) AS n_rows,
       count(*) / count(DISTINCT extract(month FROM incident_date)) AS rows_per_month
FROM calls_112
GROUP BY CASE
             WHEN extract(month FROM incident_date) IN (11, 12, 1, 2, 3) THEN 'Nov-Mar'
             ELSE 'Apr-Oct'
         END
ORDER BY season;
```

Here one aggregate function is divided by another. For each pile the server takes its number of rows and divides it by its number of months.

![Fig. 5. Dividing totals (1): rows per month (2).](../../images/ch03/03-03-05-rows-per-month.png)

`Apr-Oct` has 2,147 rows per month, `Nov-Mar` **3,562**. Now the comparison is fair: a month from November to March gets noticeably more calls.

Both numbers were divided as integers, with the fractional part thrown away. For comparing two piles this loss (less than one row per month) changes nothing. But in another task, for example a share in per cent, integer division can give 0 where it should give `0.4`. So when we divide whole numbers, we always make one of them fractional: we multiply it by `1.0`.

## A pile for every day, and `LIMIT`

Which days were the hardest? We group by date: every day with at least one call becomes a pile.

```sql
SELECT incident_date,
       count(*) AS n_rows,
       sum(incidents) AS n_incidents,
       count(DISTINCT municipality) AS n_municipalities
FROM calls_112
GROUP BY incident_date
ORDER BY n_rows DESC
LIMIT 5;
```

- `count(DISTINCT municipality)` is how many different municipalities called on that day: how widely the bad weather spread.
- `ORDER BY n_rows DESC` and `LIMIT 5` (take only the first five rows of the answer) keep the five largest piles.

`LIMIT` acts after grouping and sorting, so it cuts off five **days**, not five rows of the table. We will go through the order of execution below; here it decides everything.

![Fig. 6. A pile for every day (1); the five largest (2).](../../images/ch03/03-03-06-hardest-days.png)

First comes **3 November 2019: 306 rows, 423 incidents, 48 municipalities**. Second, **28 October 2018: 227 rows, 259 incidents, 39 municipalities**, the day of the snowfall this book begins with. All five days fell in October, November and December.

We look at `n_incidents` too. 4 November 2023 has 275 incidents, more than the 259 of 28 October 2018, yet by rows this day stands lower. Which day is "harder" depends on the measure: rows (how many different places and types) or incidents (how many cases in all). We sorted by rows. The measure is part of the answer, and a report always names it.

## Picking piles: `HAVING`

Five days are only the top. How many days in all had 150 rows or more? We are tempted to write `WHERE count(*) >= 150`, but the server refuses:

```text
ERROR: aggregate functions are not allowed in WHERE
```

The reason lies in the order in which the server runs the note [6]:

| Step | Part of the note | What happens |
|---|---|---|
| 1 | `FROM` | the rows of the table are taken |
| 2 | `WHERE` | **rows** are picked, one at a time; there are no piles yet |
| 3 | `GROUP BY` | the rows are sorted into piles, and the totals are calculated |
| 4 | `HAVING` | **piles** are picked by their totals |
| 5 | `SELECT` | the columns of the answer are put together |
| 6 | `ORDER BY` | the answer is sorted |
| 7 | `LIMIT` | the start of the answer is cut off |

We write in one order, and the server runs in another. At the `WHERE` step the server looks at one row, and has nothing to calculate `count(*)` over. A condition on a pile's total goes in **`HAVING`**, after `GROUP BY` [6]:

```sql
SELECT incident_date,
       count(*) AS n_rows
FROM calls_112
GROUP BY incident_date
HAVING count(*) >= 150
ORDER BY incident_date;
```

| | What it picks | When | Example |
|---|---|---|---|
| `WHERE` | rows | before grouping | `WHERE municipality = 'Lena'`: only the Lena rows |
| `HAVING` | piles | after grouping and counting | `HAVING count(*) >= 150`: only the big days |

One note can have both: first `WHERE` picks the rows, then the piles are made from them, then `HAVING` picks the piles.

![Fig. 7. Picking piles with HAVING (1); 11 days in date order (2).](../../images/ch03/03-03-07-having.png)

**11 days** with 150 rows or more. The five days from the previous answer are here: they have more than 150 rows. The months in order: December, February, October, November, December, December, January, November, November, November, February. **All 11 days fall in the months from October to February**, and they are spread over the years, from 2013 to 2026. This is not one unlucky year but something that repeats every autumn and winter.

## The whole table as one pile

If we do not write `GROUP BY`, the server treats the whole table as one pile, and the answer has one row:

```sql
SELECT count(DISTINCT incident_date) AS n_days,
       count(*) AS n_rows,
       round(count(*) * 1.0 / count(DISTINCT incident_date), 1) AS rows_per_day,
       round(avg(incidents), 2) AS avg_incidents_per_row
FROM calls_112;
```

- `count(DISTINCT incident_date)` is how many different days the table has.
- `count(*) * 1.0 / …` is rows per day; multiplying by `1.0` makes the division exact, with a fractional part.
- `avg(incidents)` is the average number of incidents per row. `avg` divides with a fractional part by itself [2].
- `round(value, 1)` rounds to one digit after the point. Unlike integer division, `round` really rounds; if the digit is exactly half way, it rounds away from zero [5].

**Prediction.** From 15 June 2012 to 19 November 2026 there are 5,271 calendar days. Will `n_days` match that number?

![Fig. 8. The whole table as one pile (1); one row of answer (2).](../../images/ch03/03-03-08-avg.png)

**4,515 days** with at least one call, **`7.3` rows per day with calls** on average, and **`1.08` incidents per row**. An average always answers the question "what per what": rows per day, incidents per row. "An average of `7.3`" means nothing without it.

The prediction did not match, and that matters. `n_days` is 4,515, not 5271: the server counts only the days that are in the table, and a day without a single call never gets into the table. There are 756 such days. So `7.3` is rows **per day with calls**. Per calendar day it would be less: 32,847 rows over 5,271 days, `6.2`. How to add the empty days to the answer we will see when we learn to build a calendar with a query.

And one more property of the average: one large value pulls it up. The record of 306 rows in a day is far above `7.3`, and there are few such days. So the average does not tell us what an "ordinary" day was like. For that there is another measure, the median: the value in the middle when all the days are put in order.

## Applying it to any data

The technique is the same on any data. Suppose a shop's database has a table `sales` with the columns `product`, `sale_date`, `amount`:

```sql
-- How much of each product was sold, and the average sale.
SELECT product,
       count(*) AS n_sales,
       sum(amount) AS total_amount,
       round(avg(amount), 2) AS avg_amount
FROM sales
GROUP BY product
ORDER BY total_amount DESC;

-- Products that sold on more than 20 different days in 2026.
SELECT product,
       count(DISTINCT sale_date) AS n_days
FROM sales
WHERE sale_date BETWEEN '2026-01-01' AND '2026-12-31'
GROUP BY product
HAVING count(DISTINCT sale_date) > 20;
```

The second note puts everything together: `WHERE` picks the 2026 sales, `GROUP BY` sorts them by product, and `HAVING` keeps only the products that sold on more than 20 different days. The table and the columns change; the order of work stays the same.

## We save the sheet

We save the sheet (`⌘S`) and rename it: right-click the sheet tab → **Rename File** → `03_03_groups.sql`.

![Fig. 9. The sheet saved under the name 03_03_groups (1).](../../images/ch03/03-03-09-saved.png)


## Spot the error

The server ran every note. Let us find why the answer is not the right one.

**5.** We wanted to know how many rows there are on average per day with calls. The answer is `7`.

```sql
SELECT count(*) / count(DISTINCT incident_date) AS rows_per_day FROM calls_112;
```

:::{dropdown} Answer
Both numbers are whole, and the server divides them as whole numbers: the remainder is dropped. To get a fractional part, we multiply by `1.0`:

```sql
SELECT round(count(*) * 1.0 / count(DISTINCT incident_date), 1) AS rows_per_day FROM calls_112;
```

`7.3`.
:::

**6.** We wanted to know in how many different places each incident type happened. For "Caída de árbol" the answer is 7,300.

```sql
SELECT incident_type, count(locality) AS n_places
FROM calls_112
GROUP BY incident_type;
```

:::{dropdown} Answer
`count(locality)` counts the rows that have a locality, not the different places: the same place appears in many rows over the years. Different values are counted by `count(DISTINCT …)`:

```sql
SELECT incident_type, count(DISTINCT locality) AS n_names
FROM calls_112
GROUP BY incident_type;
```

For "Caída de árbol", 2015 different names. Names repeat, so this number too counts names, not places.
:::

**7.** We wanted to know in how many different places of Asturias there were calls. The answer is 2,939.

```sql
SELECT count(DISTINCT locality) AS n_places FROM calls_112;
```

:::{dropdown} Answer
2,939 is the number of different **names**. One name appears in several municipalities (`VILLANUEVA`, in 14), so a place is the pair "municipality + locality":

```sql
SELECT count(DISTINCT (municipality, locality)) AS n_places
FROM calls_112
WHERE locality IS NOT NULL;
```

3,477 different places. `count(DISTINCT (a, b))` counts different pairs; the brackets around the two columns join them into one value.
:::

**8.** We wanted to find the hardest day in Lena, the day with the most incidents. The answer is 2026-11-08.

```sql
SELECT incident_date, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Lena'
GROUP BY incident_date
ORDER BY incident_date DESC
LIMIT 1;
```

:::{dropdown} Answer
The note sorted the days by date, not by the number of incidents, and returned the last day with calls. We sort by the sum:

```sql
ORDER BY n_incidents DESC, incident_date
```

Then the answer is 2018-10-28, with 20 incidents.
:::

## Practice

**9.** How many rows does each incident type have? Which type is the most frequent?

:::{dropdown} Answer
```sql
SELECT incident_type, count(*) AS n_rows
FROM calls_112
GROUP BY incident_type
ORDER BY n_rows DESC;
```

Five rows. The most frequent is "Árbol o rama sobre vía o vehículo", with 15,588 rows; then "Caída de árbol", 10,902; "Caída de tendido eléctrico o poste", 4,398; "Falta de suministro eléctrico", 1,469; and "Árbol o rama sobre tendido eléctrico", 490.
:::

**10.** In which year did Lena have the most rows, and how many?

:::{dropdown} Answer
```sql
SELECT extract(year FROM incident_date) AS year, count(*) AS n_rows
FROM calls_112
WHERE municipality = 'Lena'
GROUP BY year
ORDER BY n_rows DESC
LIMIT 1;
```

The year 2018, with 84 rows.
:::

**11.** Which municipalities have 1,000 rows or more? How many are there?

:::{dropdown} Answer
```sql
SELECT municipality, count(*) AS n_rows
FROM calls_112
GROUP BY municipality
HAVING count(*) >= 1000
ORDER BY n_rows DESC;
```

Seven municipalities: Gijón, 2,219; Oviedo, 2,143; Valdés, 1,651; Llanes, 1,634; Siero, 1,631; Villaviciosa, 1,136; Mieres, 1,082.
:::

**12.** How many incidents are there on average in one row of Lena? We round to two decimals.

:::{dropdown} Answer
```sql
SELECT round(avg(incidents), 2) FROM calls_112 WHERE municipality = 'Lena';
```

`1.06`.
:::

**13.** On how many different days were there calls in Lena?

:::{dropdown} Answer
```sql
SELECT count(DISTINCT incident_date) FROM calls_112 WHERE municipality = 'Lena';
```

371 days.
:::

**14.** Which was the hardest day in Lena by the sum of incidents, and how many were there?

:::{dropdown} Answer
```sql
SELECT incident_date, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Lena'
GROUP BY incident_date
ORDER BY n_incidents DESC, incident_date
LIMIT 1;
```

2018-10-28, with 20 incidents: the day of the snowfall.
:::

**15.** How many rows of Lena fall in the months from November to March, and how many in the others? We use the `CASE` label as the grouping key.

:::{dropdown} Answer
```sql
SELECT CASE
           WHEN extract(month FROM incident_date) IN (11, 12, 1, 2, 3) THEN 'Nov-Mar'
           ELSE 'Apr-Oct'
       END AS season,
       count(*) AS n_rows
FROM calls_112
WHERE municipality = 'Lena'
GROUP BY season;
```

`Nov-Mar`, 299 rows; `Apr-Oct`, 285. Together 584: all the rows of Lena.
:::

**16.** In how many different municipalities did the type "Falta de suministro eléctrico" happen?

:::{dropdown} Answer
```sql
SELECT count(DISTINCT municipality)
FROM calls_112
WHERE incident_type = 'Falta de suministro eléctrico';
```

74 municipalities.
:::

## Explain it in your own words

**17.** What does the server do with the rows when it sees `GROUP BY`? We explain it with piles.

:::{dropdown} Answer
The server sorts the rows into piles: each pile gets the rows with the same value of the key. Then it works out a total for each pile (`count`, `sum`, `avg`) and returns one row per pile.
:::

**18.** Why is a condition on a total (`count(*) >= 150`) written in `HAVING` and not in `WHERE`?

:::{dropdown} Answer
`WHERE` picks single rows before the server sorts them into piles; at that moment there is no total yet. `HAVING` works after the grouping and picks piles by their totals.
:::

## What we understood

Aggregate functions (`count`, `sum`, `avg`, `min`, `max`) fold many rows into one value and skip `NULL`. `count(*)` counts rows, `count(column)` rows with a value, and `count(DISTINCT column)` different values. `GROUP BY` sorts rows into piles by a column or by a calculated value, and the totals are calculated for each pile; `SELECT` may then contain only the grouping key and totals. Without `GROUP BY` the whole table is one pile. The server runs a note in the order `FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT`, so `WHERE` picks rows before grouping, and `HAVING` picks piles after it. A whole number divided by a whole number gives a whole number with the fractional part thrown away; multiplying by `1.0` makes the division exact, and `round` rounds. On our data: a month from November to March gets 3,562 rows, and one from April to October 2,147, and all 11 days with 150 rows or more fell in the months from October to February.

## Programmer's tricks

Before writing `GROUP BY`, we say the question out loud: "a total for each *what*?" Whatever comes after "each" goes into `GROUP BY`. Everything else in `SELECT` must be a total.

The piles we compare must be built the same way: the same number of months, the same length of period, the same area. If they are not, we divide by the size of the pile and compare "per unit".

Every time we divide, we ask ourselves: are both numbers whole? If so, we multiply one by `1.0`.

The totals of the piles must add up to the total for the whole table. This is the cheapest check that no row has been lost or counted twice.

In a report we always name an average or a sum in full: "rows per day", "incidents per row", "by rows", "by incidents".

## Worth knowing

The sum of an empty set in SQL is not zero but `NULL`, and the PostgreSQL documentation warns about this specially [3]. If we ask for `sum(incidents)` with a condition that no row meets, the answer is `NULL`, while `count(*)` with the same condition gives 0. Mathematically, zero feels more natural. But SQL reasons like this: only what exists has a sum. If a report needs zero, it is put in explicitly: `coalesce(sum(incidents), 0)`.

## Possible errors

**`column "…" must appear in the GROUP BY clause or be used in an aggregate function`, code `42803`.** `SELECT` has a column that is not in `GROUP BY` and is not folded by an aggregate function [7]. We add it to `GROUP BY` or fold it: `max(…)`, `count(…)`.

**`aggregate functions are not allowed in WHERE`, the same code `42803`.** A condition on a total (`count(*) >= 150`) is written in `WHERE`. We move it to `HAVING` [7].

**The division gave 0 or a "suspiciously round" number.** Both numbers are whole, and the server divided as integers. We multiply one of them by `1.0`.

**The sum over the piles does not equal the total for the table.** Either the condition in `WHERE` dropped some rows, or the piles overlap. We check the conditions.

**`sum` returned `[NULL]` where we expected 0.** No row met the condition. We put in zero: `coalesce(sum(…), 0)`.

## Three questions

**19. What is the difference between `count(*)`, `count(locality)` and `count(DISTINCT locality)`?**

:::{dropdown} Answer
`count(*)` counts all rows. `count(locality)` counts only the rows where the locality is recorded, that is, not `NULL`. `count(DISTINCT locality)` counts how many different localities there are, without repeats and without `NULL`.
:::

**20. Why can the condition `count(*) >= 150` not be written in `WHERE`?**

:::{dropdown} Answer
`WHERE` runs before `GROUP BY` and looks at one row; there are no piles yet, so there is nothing to count. A condition on a pile's total goes in `HAVING`, which runs after grouping.
:::

**21. Why does `7 / 2` give 3, but `7.0 / 2` give `3.5`?**

:::{dropdown} Answer
When both numbers are whole, the server divides as integers and throws away the fractional part. If one of the numbers has a fractional part, the division keeps it.
:::

## Exercise

**22.** How many different municipalities and how many different localities appear in the table for each incident type? We put the types in order by the number of municipalities, from the largest to the smallest.

:::{dropdown} Answer
The note:

```sql
SELECT incident_type,
       count(DISTINCT municipality) AS n_municipalities,
       count(DISTINCT locality) AS n_localities
FROM calls_112
GROUP BY incident_type
ORDER BY n_municipalities DESC;
```

The answer has five rows, one per type. `count(DISTINCT locality)` skips the rows without a locality (`NULL`), so it counts only the recorded names. No type has more than 78 municipalities: that is how many municipalities there are in Asturias and in our table. And one caveat: locality names repeat in different municipalities, so `n_localities` is the number of different **names**, not places. The whole table has 2,939 different names but 3,477 different pairs of "municipality + locality".
:::

## Sources

1. PostgreSQL 18 Documentation, 7.2.3. The `GROUP BY` and `HAVING` Clauses: `GROUP BY` combines rows with the same values into one group row; columns not in `GROUP BY` may be referred to only inside aggregate functions; grouping by expressions – https://www.postgresql.org/docs/18/queries-table-expressions.html (checked 16.12.2026).
2. PostgreSQL 18 Documentation, 4.2.7. Aggregate Expressions: most aggregate functions ignore `NULL`; `count(*)`, `count(f1)` and `count(distinct f1)` – https://www.postgresql.org/docs/18/sql-expressions.html (checked 16.12.2026).
3. PostgreSQL 18 Documentation, 9.21. Aggregate Functions: `avg`, `count`, `sum`, `min`, `max`; except for `count`, aggregate functions return `NULL` when there are no rows; the `sum` of an empty set is `NULL`, not zero – https://www.postgresql.org/docs/18/functions-aggregate.html (checked 16.12.2026).
4. PostgreSQL 18 Documentation, SELECT: `GROUP BY` can refer to output columns by name – https://www.postgresql.org/docs/18/sql-select.html (checked 16.12.2026).
5. PostgreSQL 18 Documentation, 9.3. Mathematical Functions and Operators: `/` on integers truncates the fractional part; `round(v, s)` rounds to `s` decimal places, with halves away from zero – https://www.postgresql.org/docs/18/functions-math.html (checked 16.12.2026).
6. PostgreSQL 18 Documentation, SELECT, Description: the order of processing is `FROM`, `WHERE`, `GROUP BY` and `HAVING`, the `SELECT` output, `ORDER BY`, `LIMIT`; `WHERE` picks rows before `GROUP BY`, `HAVING` picks groups after it – https://www.postgresql.org/docs/18/sql-select.html (checked 16.12.2026).
7. PostgreSQL 18 Documentation, Appendix A. PostgreSQL Error Codes: `42803` grouping_error – https://www.postgresql.org/docs/18/errcodes-appendix.html (checked 16.12.2026).
8. The book's data sheet, `data/README.md` – https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md. Data: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» All the numbers in the lesson on the 112 data are answers to queries to the table `calls_112` on 16.12.2026.
