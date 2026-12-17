---
title: "Practicum 2. Chapter 3"
site:
  hide_footer_links: true
---

Tasks on the whole chapter: picking rows, calculating in the query, totals by group and someone else's table in the database. No explanations, all mixed.

## How to use the practicum

We answer without hints and without looking at the lessons. We write the queries on a new sheet in the database `pajares`, and before each run we say the expected answer, at least roughly: more or less, dozens or thousands. The answer to each task is hidden under a button. A wrong prediction is not a failure but the most useful spot in the practicum: that is where what we have not understood yet is hiding.

## Questions

**1.** Why do we put brackets in a condition with both `AND` and `OR`?

:::{dropdown} Answer
`AND` binds more strongly and is applied first. Without brackets the condition often means something other than what we wanted, and the server gives no warning.
:::

**2.** When is `IN` handier, and when `OR`?

:::{dropdown} Answer
`IN`, when we compare one column with several values: it is shorter and has no bracket trap. `OR`, when the conditions are about different columns.
:::

**3.** Are the ends included in `BETWEEN`, and why do we ask for a date range only from a column of the type `date`?

:::{dropdown} Answer
Both ends are included. With text, `BETWEEN` would compare letter by letter and catch other dates; only real dates compare correctly.
:::

**4.** What do `%` and `_` mean in a `LIKE` pattern, and how is `ILIKE` different from `LIKE`?

:::{dropdown} Answer
`%`: any characters in any number; `_`: exactly one character. `ILIKE` does not tell capitals from small letters; `LIKE` does.
:::

**5.** Why does `= NULL` find no rows?

:::{dropdown} Answer
A comparison with `NULL` gives "unknown", and `WHERE` only lets "yes" through. For emptiness there is `IS NULL`.
:::

**6.** How is `extract` different from `to_char`?

:::{dropdown} Answer
`extract` gives a number, for counting, comparing and sorting. `to_char` gives text, for display.
:::

**7.** Why do we put the narrowest condition first in `CASE`?

:::{dropdown} Answer
`CASE` checks the conditions from top to bottom and stops at the first true one. A wide condition at the top would catch rows that should get the narrow label.
:::

**8.** How is `coalesce` different from `NULLIF`?

:::{dropdown} Answer
`coalesce` turns `NULL` into a value; `NULLIF`, a value into `NULL`.
:::

**9.** How is `HAVING` different from `WHERE`?

:::{dropdown} Answer
`WHERE` picks rows before the grouping; `HAVING`, piles after the grouping, by their totals.
:::

**10.** Why is the raw table of someone else's file all text, and what does `CAST('1.476' AS numeric)` do?

:::{dropdown} Answer
Until we have looked at the file, we do not know what is in it; text accepts everything. `CAST('1.476' AS numeric)` returns `1.476`, one and 476 thousandths: the thousands dot was read as a decimal point.
:::

## Queries

The tables are `calls_112` and `population`.

**11.** How many rows and incidents about power lines (two types: `Caída de tendido eléctrico o poste` and `Árbol o rama sobre tendido eléctrico`) does Mieres have?

:::{dropdown} Answer
```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Mieres'
  AND incident_type IN ('Caída de tendido eléctrico o poste',
                        'Árbol o rama sobre tendido eléctrico');
```

127 rows and 131 incidents.
:::

**12.** In which year did Mieres have the most rows, and how many?

:::{dropdown} Answer
```sql
SELECT extract(year FROM incident_date) AS year, count(*) AS n_rows
FROM calls_112
WHERE municipality = 'Mieres'
GROUP BY year
ORDER BY n_rows DESC
LIMIT 1;
```

The year 2024, with 123 rows.
:::

**13.** How many rows of Mieres fall in the months from November to March, and how many in the others?

:::{dropdown} Answer
```sql
SELECT CASE
           WHEN extract(month FROM incident_date) IN (11, 12, 1, 2, 3) THEN 'Nov-Mar'
           ELSE 'Apr-Oct'
       END AS season,
       count(*) AS n_rows
FROM calls_112
WHERE municipality = 'Mieres'
GROUP BY season;
```

`Nov-Mar`, 591 rows; `Apr-Oct`, 491. Together 1082: all the rows of Mieres.
:::

**14.** How many different localities of Mieres start with the word `SAN` followed by a space?

:::{dropdown} Answer
```sql
SELECT count(DISTINCT locality)
FROM calls_112
WHERE municipality = 'Mieres' AND locality LIKE 'SAN %';
```

3 localities.
:::

**15.** On how many days did Mieres have 5 rows or more?

:::{dropdown} Answer
```sql
SELECT incident_date, count(*) AS n_rows
FROM calls_112
WHERE municipality = 'Mieres'
GROUP BY incident_date
HAVING count(*) >= 5;
```

31 days: that is how many rows the answer has.
:::

**16.** How many rows of Mieres are there on average per day with calls? We round to one decimal.

:::{dropdown} Answer
```sql
SELECT round(count(*) * 1.0 / count(DISTINCT incident_date), 1) AS rows_per_day
FROM calls_112
WHERE municipality = 'Mieres';
```

`1.8`.
:::

**17.** How many inhabitants did Mieres have in 1996, 2025 and 2026?

:::{dropdown} Answer
```sql
SELECT year, population
FROM population
WHERE municipality = 'Mieres' AND year IN (1996, 2025, 2026)
ORDER BY year;
```

1996, 51,423; 2025, 36,373; 2026, 37,023.
:::

**18.** How many municipalities of Asturias had 20,000 inhabitants or more in 2026?

:::{dropdown} Answer
```sql
SELECT count(*) FROM population WHERE year = 2026 AND population >= 20000;
```

7 municipalities.
:::

## Spot the error

The server ran every note without an error. Let us find why the answer is not the right one.

**19.** Question: "how many rows about power lines are there in Mieres?". The answer is 606.

```sql
SELECT count(*)
FROM calls_112
WHERE municipality = 'Mieres'
  AND incident_type = 'Caída de tendido eléctrico o poste'
   OR incident_type = 'Árbol o rama sobre tendido eléctrico';
```

:::{dropdown} Answer
Without brackets `AND` was applied first: "line breaks in Mieres **or** trees on the wires anywhere". The right form uses brackets or `IN`:

```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Mieres'
  AND incident_type IN ('Caída de tendido eléctrico o poste',
                        'Árbol o rama sobre tendido eléctrico');
```

127 rows.
:::

**20.** Question: "how many rows are there in each month, in calendar order?". The answer starts with `Apr`.

```sql
SELECT to_char(incident_date, 'Mon') AS month_name, count(*) AS n_rows
FROM calls_112
WHERE municipality = 'Mieres'
GROUP BY month_name
ORDER BY month_name;
```

:::{dropdown} Answer
`to_char(…, 'Mon')` is text, and it was sorted alphabetically. We sort by the month number:

```sql
SELECT extract(month FROM incident_date) AS month,
       to_char(incident_date, 'Mon') AS month_name,
       count(*) AS n_rows
FROM calls_112
WHERE municipality = 'Mieres'
GROUP BY month, month_name
ORDER BY month;
```
:::

**21.** Question: "how many incidents per 1,000 inhabitants did Mieres have in 2025?". We took the inhabitants from the INE table for 2025: 36,373. The answer is 0.

```sql
SELECT sum(incidents) / 36373 * 1000 AS per_1000
FROM calls_112
WHERE municipality = 'Mieres'
  AND extract(year FROM incident_date) = 2025;
```

:::{dropdown} Answer
The sum of incidents and the number of inhabitants are whole numbers, and `88 / 36373` as whole numbers gives 0; multiplying by 1,000 no longer helps. We make the division fractional and multiply before dividing:

```sql
SELECT round(sum(incidents) * 1000.0 / 36373, 2) AS per_1000
FROM calls_112
WHERE municipality = 'Mieres'
  AND extract(year FROM incident_date) = 2025;
```

`2.42` incidents per 1,000 inhabitants.
:::

## A task like at work

**22.** Our manager asks for a short note for tomorrow's meeting on the 112 calls about trees and power lines in Mieres: how many rows and incidents of each type over all the years, the hardest day, what share of the rows has no locality recorded, and how many incidents there were per 1,000 inhabitants in 2025. We write the notes and three or four sentences of report.

A good answer: every number is the answer of a note; the division keeps decimals; it says clearly that these are 112 calls and not verified damage; it names the source of both tables (SEPA and INE) and the period of the data.

:::{dropdown} Answer
The notes can be these:

```sql
SELECT incident_type, count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Mieres'
GROUP BY incident_type
ORDER BY n_rows DESC;

SELECT incident_date, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Mieres'
GROUP BY incident_date
ORDER BY n_incidents DESC, incident_date
LIMIT 1;

SELECT count(*) AS n_rows,
       count(*) - count(locality) AS without_locality,
       round((count(*) - count(locality)) * 100.0 / count(*), 1) AS pct_without
FROM calls_112
WHERE municipality = 'Mieres';
```

And one more, the one from "Spot the error" above, per 1,000 inhabitants.

Report: "From 15.06.2012 to 19.11.2026 Mieres has 1,082 rows of 112 calls about trees and power lines, with 1,154 incidents; the most frequent are trees and branches on the road (543 rows). The hardest day was 28.10.2018, with 25 incidents. 248 rows (22.9%) have no locality recorded. In 2025 there were 2.42 incidents per 1,000 inhabitants (INE population on 1.1.2025: 36,373). These are 112 calls, not verified damage. Sources: SEPA – 112 Asturias, extraction of 19.11.2026; INE, table 2886."
:::
