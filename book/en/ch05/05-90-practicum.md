---
title: "Practicum 3. Chapters 4 and 5"
---

Tasks on the two chapters that end the first part of the book: linked tables, keys, safe changes, queries in steps, window functions, views and indexes. No explanations, and in mixed order.

## How to use the practicum

We answer without hints and without looking at the lessons. We write the queries on a new sheet in the `pajares` database, and before each run we say the answer we expect, at least roughly: more or less, tens or thousands, which word will appear in the plan. The answer to each task is hidden under a button. A wrong prediction is not a failure but the most useful moment of the practicum: that is where what we have not yet understood is hiding.

All the queries only read data. Where something changes, we undo it in a transaction.

## Questions

**1. Why did joining the calls with the population by municipality name alone, without the year, give more than a million rows?**

:::{dropdown} Answer

Each municipality has one row per year in the population table. Each call row found a match in every year of its municipality, and the rows multiplied. The join key must point to exactly one row: the municipality and the year together.
:::

**2. How do we find rows that found no match in another table?**

:::{dropdown} Answer

A left join (`LEFT JOIN`) keeps all the rows of the left table, and in rows without a match the columns of the right table are empty. We pick them with the condition `… IS NULL` on the key of the right table.
:::

**3. How does a primary key differ from a `UNIQUE` rule?**

:::{dropdown} Answer

Both forbid repeats. A primary key also forbids empty values, and a table has only one: it is the table's main way of telling one row from another. A table can have several `UNIQUE` rules, and in their ordinary form they do not compare empty values; to make empty values count as the same, we write `UNIQUE NULLS NOT DISTINCT`.
:::

**4. What does a foreign key check?**

:::{dropdown} Answer

That the value in the column exists in the column of the other table that it refers to. The server will not let in a row with a name that is not in the reference table, and answers with a foreign key violation error (code `23503`).
:::

**5. Why do we try changes inside `BEGIN` … `ROLLBACK`?**

:::{dropdown} Answer

Inside a transaction we see the result of the change and can check it, and `ROLLBACK` undoes everything at once. The change stays in the database only if we ourselves say `COMMIT`.
:::

**6. What does `ON CONFLICT DO NOTHING` do?**

:::{dropdown} Answer

If the new row breaks a key or a `UNIQUE` rule, the server does not give an error but simply does not add it. Such a note can be run again and again.
:::

**7. Why does an average "per day" need the calendar `generate_series`?**

:::{dropdown} Answer

A table of events has no days without events. Without a calendar the average is worked out only over the days when something happened. The calendar gives every day, the left join keeps the empty days, and `coalesce(…, 0)` turns their empty value into zero.
:::

**8. How does `row_number()` differ from `rank()`?**

:::{dropdown} Answer

`row_number()` numbers the rows one after another, and equal values get different numbers, in whatever order comes. `rank()` puts equal values in one place and skips the next places.
:::

**9. Why can a window function not be written in `WHERE`?**

:::{dropdown} Answer

The server runs `WHERE` before it works out the window functions: when the rows are being picked, there are no windows yet. We work out the window value in one `WITH` step and pick by it in the next.
:::

**10. How does a view differ from a materialized view, and when does an index not help?**

:::{dropdown} Answer

A view keeps only the note and works it out again at every question. A materialized view also keeps the answer, and it is updated with the command `REFRESH MATERIALIZED VIEW`. An index does not help if the column is not the first one in the index, if the condition puts a function on the column, or if a large part of the table fits the condition.
:::

## Queries

The tables are `calls_112`, `population`, `municipality_codes` and the view `day_totals`. The municipality is Siero almost everywhere.

**11. How many incidents per 1,000 residents did Siero have in 2025?**

:::{dropdown} Answer

```sql
SELECT sum(c.incidents) AS incidents,
       p.population,
       round(sum(c.incidents) * 1000.0 / p.population, 2) AS per_1000
FROM calls_112 c
JOIN municipality_codes m ON m.name_112 = c.municipality
JOIN population p ON p.ine_code = m.ine_code
                 AND p.year = extract(year FROM c.incident_date)
WHERE c.municipality = 'Siero'
  AND c.incident_date BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY p.population;
```

173 incidents, 53,049 residents, `3.26` per 1,000.
:::

**12. Which municipalities had not a single call in 2015?**

:::{dropdown} Answer

```sql
SELECT m.name_112
FROM municipality_codes m
WHERE NOT EXISTS (
    SELECT 1
    FROM calls_112 c
    WHERE c.municipality = m.name_112
      AND c.incident_date BETWEEN '2015-01-01' AND '2015-12-31'
)
ORDER BY m.name_112;
```

Two: Grandas de Salime and Yernes y Tameza.
:::

**13. Write Siero into the dictionary with the code `33066` so that the note can be repeated without an error. What will the server answer?**

:::{dropdown} Answer

```sql
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Siero', '33066')
ON CONFLICT DO NOTHING;
```

`Updated Rows 0`: Siero is already in the dictionary, the row is not added, and there is no error.
:::

**14. How many days with calls did Siero have in 2025, and how many incidents are there on average per day with calls and per any day of the year?**

:::{dropdown} Answer

```sql
WITH siero_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Siero'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
),
calendar AS (
    SELECT g::date AS day
    FROM generate_series('2025-01-01'::date, '2025-12-31'::date, interval '1 day') AS g
)
SELECT count(sd.incident_date) AS days_with_calls,
       round(avg(sd.day_total), 2) AS avg_per_call_day,
       round(avg(coalesce(sd.day_total, 0)), 2) AS avg_per_day
FROM calendar c
LEFT JOIN siero_days sd ON sd.incident_date = c.day;
```

76 days with calls, `2.28` incidents per day with calls, `0.47` per any day.
:::

**15. Which three days were the hardest in Siero over all the years? Take the totals from the view `day_totals`.**

:::{dropdown} Answer

```sql
WITH ranked AS (
    SELECT incident_date, day_total,
           rank() OVER (ORDER BY day_total DESC) AS place
    FROM day_totals
    WHERE municipality = 'Siero'
)
SELECT incident_date, day_total, place
FROM ranked
WHERE place <= 3
ORDER BY place, incident_date;
```

24 November 2024 with 29 incidents, 11 February 2026 with 26, 21 December 2019 with 24.
:::

**16. In which year did Siero's incidents grow most compared with the year before?**

:::{dropdown} Answer

```sql
WITH siero_years AS (
    SELECT extract(year FROM incident_date)::int AS year,
           sum(incidents) AS incidents
    FROM calls_112
    WHERE municipality = 'Siero'
    GROUP BY extract(year FROM incident_date)
)
SELECT year, incidents,
       incidents - lag(incidents) OVER (ORDER BY year) AS change
FROM siero_years
ORDER BY change DESC NULLS LAST
LIMIT 1;
```

2023: 217 incidents, 117 more than in 2022. `NULLS LAST` is needed because the first year has no difference, and without it the empty value would come first.
:::

**17. How many days did Siero have with five incidents or more?**

:::{dropdown} Answer

```sql
SELECT count(*)
FROM day_totals
WHERE municipality = 'Siero'
  AND day_total >= 5;
```

59 days.
:::

**18. How does the server find the Siero rows? Look at the plan.**

:::{dropdown} Answer

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM calls_112
WHERE municipality = 'Siero';
```

`Bitmap Index Scan on calls_112_municipality_idx`, then `Bitmap Heap Scan on calls_112`: 1,631 rows, not one thrown away. The server found them through the municipality index.
:::
