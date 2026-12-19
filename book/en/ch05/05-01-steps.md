---
title: "Lesson 5.1. A query in steps"
site:
  hide_footer_links: true
---

## What we already know

**What we already have.** The calls table: one row is a day, a municipality, a locality and a type together. So a municipality can have several rows on one day. We can pick, count, sort into piles, join, and replace an empty value with our own (`coalesce`).

**What we cannot do yet.** Answer the question "how many incidents does Lena have per day on average?". The same question can be asked about any municipality, any year and the whole of Asturias.

**What we do today.** We learn to answer questions that take two steps: first an intermediate table, then a question to it.

## The wrong picture 1: "a row is a day"

We take a real week of Lena, from Monday 8 to Sunday 14 December 2025. Here are all its rows in the calls table:

| day | locality | type | incidents |
|---|---|---|---|
| 8 December | MUÑÓN FONDERO | Árbol o rama sobre vía o vehículo | 1 |
| 8 December | MUÑÓN FONDERO | Caída de árbol | 1 |
| 9 December | CAMPAS (LAS) (FELGUERAS) | Caída de árbol | 1 |
| 9 December | CAMPOMANES | Caída de tendido eléctrico o poste | 1 |
| 9 December | MUÑÓN FONDERO | Árbol o rama sobre vía o vehículo | 1 |
| 9 December | MUÑÓN FONDERO | Caída de árbol | 1 |
| 9 December | (empty) | Árbol o rama sobre vía o vehículo | 1 |
| 9 December | (empty) | Caída de árbol | 1 |

If we take the average over the rows, we get 8 incidents over 8 rows, that is, 1. But a row is not a day. On 8 December there were 2 incidents, on 9 December 6. The average per day with calls is (2 + 6) / 2 = 4. That is quite a different number.

**First the rows must be added up by day, and only then do we take the average of the day totals.** It is a total of totals.

## The wrong picture 2: "the table has all the days"

The same week has seven days, but the table has only two: 8 and 9 December. Nothing is written in the call log about a quiet day. So 4 is the average only per day **when someone called**. The average per **any** day of the week is 8 incidents over 7 days, that is, 1.14.

Both numbers are correct, but they answer different questions. To work out the second, we need days that are not in the table. We have to create them ourselves: we need a calendar.

## Concept 1. An intermediate table

**In short:** an intermediate table is the answer of one note, to which we ask the next question.

First we write the total of each day on a separate sheet of paper, then we work out the average and the maximum from that sheet. In SQL such a sheet can be put right inside another note, in place of a table. This is a **subquery**: a note in brackets inside a note.

## Concept 2. A name for the intermediate table

**In short:** an intermediate table can be given a name at the start of a note and then used like an ordinary table.

Subqueries inside subqueries quickly become unreadable. It is easier to say first "let `days` be the totals by day", and then calmly ask a question of `days`. This is the word `WITH`. The name lives only inside this note; no such table appears in the database.

## Concept 3. A calendar

**In short:** if the data lack what we are asking about (quiet days), we have to create it.

The function `generate_series` creates a series by itself: all the days from 1 January to 31 December, or all the numbers from 1 to 12. It is a wall calendar with every day on it.

## Concept 4. Empty means zero

**In short:** we join the calendar with the day totals so that all the calendar days stay, and days without calls get a total of zero.

The calendar is the main table here, so we use a left join: days without a match stay, but with an empty total. We ask ourselves what "empty" means for such a day. There were no calls, so it means zero. `coalesce(total, 0)` puts in this zero. Without it the average would skip the empty days and once again count only the days with calls.

## Concept 5. Is there at least one row

**In short:** `EXISTS` checks whether a row has at least one match in another table. `NOT EXISTS` checks that it has none.

The question "which municipalities had not a single call in a year?" is not a count but a check of "yes or no". Lena has hundreds of calls, but for this question only one thing matters: is there at least one or not.

## Writing it in SQL

How we run the notes: one note is one grey block and one press of `⌘↩`. The notes are long, so **we leave no blank lines inside a note**. By a blank line DBeaver decides that the note has ended. All the notes of the lesson only read data.

**Step 1. Day totals for the whole of Asturias:**

```sql
SELECT incident_date, sum(incidents) AS day_total
FROM calls_112
GROUP BY incident_date
ORDER BY day_total DESC
LIMIT 5;
```

The five hardest days. First is `2019-11-03`, with `423` incidents. The day of the heavy snowfall, 28 October 2018, is only fifth: `259`.

**Step 2. The average of the day totals, with a subquery:**

```sql
SELECT round(avg(day_total), 2) AS avg_per_day,
       count(*) AS days_with_calls
FROM (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    GROUP BY incident_date
) AS days;
```

The note in brackets is the sheet of totals, one row per day. `AS days` is its name. The outer note works out the average over the days.

`7.85` and `4515`: on a day with calls there were 7.85 incidents on average, and there were 4,515 such days.

**Step 3. The hardest day, with `WITH`:**

```sql
WITH days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    GROUP BY incident_date
)
SELECT incident_date, day_total
FROM days
WHERE day_total = (SELECT max(day_total) FROM days);
```

First we give the sheet of totals a name, then we ask: which days have a total equal to the largest?

`2019-11-03`, `423`. If several days had the largest total, the note would show them all.

**Step 4. Lena, 2025, days with calls:**

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT count(*) AS days_with_calls,
       sum(day_total) AS incidents,
       round(avg(day_total), 2) AS avg_per_call_day
FROM lena_days;
```

`30`, `58`, `1.93`: on a day when someone called there were 1.93 incidents. But this is the average over only 30 days.

**Step 5. The calendar of 2025:**

```sql
SELECT count(*)
FROM generate_series('2025-01-01'::date, '2025-12-31'::date, interval '1 day') AS g;
```

- `generate_series(start, end, step)` is a series from the start to the end.
- `::date` is the short form of `CAST(… AS date)`: "read the text as a date".
- `interval '1 day'` is a step of one day.

`365`. The calendar has every day of the year.

**Step 6. The calendar and the calls together:**

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
),
calendar AS (
    SELECT g::date AS day
    FROM generate_series('2025-01-01'::date, '2025-12-31'::date, interval '1 day') AS g
)
SELECT count(*) AS days_total,
       count(ld.incident_date) AS days_with_calls,
       count(*) - count(ld.incident_date) AS days_without_calls,
       round(avg(coalesce(ld.day_total, 0)), 2) AS avg_per_day
FROM calendar c
LEFT JOIN lena_days ld ON ld.incident_date = c.day;
```

- Two intermediate answers, separated by a comma: Lena's day totals and the calendar.
- `g::date`: for dates, `generate_series` returns a date with a time, midnight, and we turn it back into a date.
- `LEFT JOIN` keeps all the days of the calendar.
- `count(ld.incident_date)` does not count empty values, so it gives the days with calls.
- `coalesce(…, 0)` turns an empty total into zero.

`365`, `30`, `335`, `0.16`. On an ordinary day of 2025 Lena had 0.16 incidents, that is, about once in six days. On a day with calls, 1.93. A report always says which average it uses.

**Step 7. Municipalities without calls in 2025:**

```sql
SELECT m.name_112
FROM municipality_codes m
WHERE NOT EXISTS (
    SELECT 1
    FROM calls_112 c
    WHERE c.municipality = m.name_112
      AND c.incident_date BETWEEN '2025-01-01' AND '2025-12-31'
);
```

- For each municipality of the dictionary the subquery looks for its 2025 calls.
- `NOT EXISTS` is true if not a single one was found.
- `SELECT 1`: what the subquery selects does not matter; only whether there are rows counts.

`Degaña`.

## Applying it to any data

Every time the data record only events, while the question is about every interval (day, hour, month), we ask ourselves: does the table have the quiet intervals? If not, we build a calendar, join it with `LEFT JOIN` and put in `coalesce(…, 0)`.

`generate_series` also builds a series of ordinary numbers. For example, all 12 months:

```sql
WITH lena_months AS (
    SELECT extract(month FROM incident_date)::int AS month,
           sum(incidents) AS incidents
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY extract(month FROM incident_date)
)
SELECT g.month, coalesce(lm.incidents, 0) AS incidents
FROM generate_series(1, 12) AS g(month)
LEFT JOIN lena_months lm ON lm.month = g.month
ORDER BY g.month;
```

`AS g(month)` is the name of the series and of its column.

12 rows: 6, 4, 5, 5, 2, 1, 1, **0**, 4, 3, 13, 14. August without calls can be seen only thanks to the calendar.

## We save the sheet

`⌘S` → **Rename File** → `05_01_steps.sql`.

## Programmer's tricks

A total can be worked out only over the rows that fit a condition, with the word `FILTER`:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
),
calendar AS (
    SELECT g::date AS day
    FROM generate_series('2025-01-01'::date, '2025-12-31'::date, interval '1 day') AS g
)
SELECT count(*) FILTER (WHERE ld.incident_date IS NULL) AS days_without_calls,
       count(*) FILTER (WHERE ld.day_total >= 3) AS days_with_3_or_more
FROM calendar c
LEFT JOIN lena_days ld ON ld.incident_date = c.day;
```

`335` days without calls and `6` days with three incidents or more. One note can work out any number of such totals.

## Worth knowing

The hardest day of the series, 3 November 2019, coincided with Storm Amelie, the first deep low with its own name in the 2019–2020 season [2]. It formed on 2 November over the North Atlantic by "explosive cyclogenesis": the pressure at its centre fell very fast [2]. On 3 November Asturias had a red warning for coastal phenomena, and at Asturias airport a gust of wind reached 130 km/h [2]. Our table says not a word about the weather, but this day was found with one note using `WITH`.

## Possible errors

**The average "per day" came out too large.** It was worked out only over the days with calls. We need a calendar, `LEFT JOIN` and `coalesce(…, 0)`.

**`syntax error at end of input`, code `42601`.** A blank line was left inside the note, and DBeaver sent the server only its beginning. We remove the blank lines inside the note.

**`more than one row returned by a subquery used as an expression`, code `21000`.** After `=` the subquery returned several rows, while one number was expected. Inside there must be an aggregate function without `GROUP BY`.

**`subquery in FROM must have an alias`.** This is how older versions of PostgreSQL and other databases answer if a subquery has no name. We add `AS name`.

**DBeaver does not show all the rows.** It loads the first 200. We find out how many rows there are in all with `count(*)`.

## What we understood

A table row is not always what we are asking about. If the question is about days and the rows are about cases, we first need an intermediate table of day totals, and then a question to it.
- A subquery puts an intermediate table inside a note.
- `WITH` gives it a name, and the note reads like a sentence.
- If the data have no quiet intervals, `generate_series` creates them. Together with `LEFT JOIN` and `coalesce(…, 0)` it gives the average over every day, not only over the days with events.
- `EXISTS` and `NOT EXISTS` answer the question "is there at least one or not".

## Three questions

**1. Why can the average per day not be taken as `avg(incidents)` over the table?**

:::{dropdown} Answer

A row is not a day but one case: a day, a locality and a type together. First the rows are added up by day, then the average of the day totals is taken.
:::

**2. How do 1.93 and 0.16 for Lena in 2025 differ?**

:::{dropdown} Answer

1.93 is the average over only the 30 days with calls. 0.16 is over all 365 days: the calendar gives every day, and days without calls get zero.
:::

**3. Why does `NOT EXISTS` suit the question "who had not a single call", rather than a count?**

:::{dropdown} Answer

It is a question of "yes or no", not "how many". `NOT EXISTS` is true if the subquery found not a single row. And the rows do not multiply.
:::

## Warm-up

The first five tasks go through the steps of the lesson on the Aller calls for 2024.

**4. How many days with calls and how many incidents did Aller have in 2024, and how many incidents on average per day with calls? With a subquery.**

:::{dropdown} Answer

```sql
SELECT count(*) AS days_with_calls,
       sum(day_total) AS incidents,
       round(avg(day_total), 2) AS avg_per_call_day
FROM (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Aller'
      AND incident_date BETWEEN '2024-01-01' AND '2024-12-31'
    GROUP BY incident_date
) AS aller_days;
```

`10`, `12`, `1.20`.
:::

**5. On which days were there the most incidents? With `WITH`.**

:::{dropdown} Answer

```sql
WITH aller_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Aller'
      AND incident_date BETWEEN '2024-01-01' AND '2024-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total
FROM aller_days
WHERE day_total = (SELECT max(day_total) FROM aller_days)
ORDER BY incident_date;
```

`2024-04-06` and `2024-12-04`, with `2` each. `LIMIT 1` would have shown only one of them.
:::

**6. How many days are there in the calendar of 2024?**

:::{dropdown} Answer

```sql
SELECT count(*)
FROM generate_series('2024-01-01'::date, '2024-12-31'::date, interval '1 day') AS g;
```

`366`: it is a leap year.
:::

**7. How many days without calls were there, and how many incidents per any day?**

:::{dropdown} Answer

```sql
WITH aller_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Aller'
      AND incident_date BETWEEN '2024-01-01' AND '2024-12-31'
    GROUP BY incident_date
),
calendar AS (
    SELECT g::date AS day
    FROM generate_series('2024-01-01'::date, '2024-12-31'::date, interval '1 day') AS g
)
SELECT count(*) AS days_total,
       count(ad.incident_date) AS days_with_calls,
       count(*) - count(ad.incident_date) AS days_without_calls,
       round(avg(coalesce(ad.day_total, 0)), 2) AS avg_per_day
FROM calendar c
LEFT JOIN aller_days ad ON ad.incident_date = c.day;
```

`366`, `10`, `356`, `0.03`. Per day with calls 1.20, per any day 0.03.
:::

**8. Which municipalities had no calls in 2019?**

:::{dropdown} Answer

```sql
SELECT m.name_112
FROM municipality_codes m
WHERE NOT EXISTS (
    SELECT 1
    FROM calls_112 c
    WHERE c.municipality = m.name_112
      AND c.incident_date BETWEEN '2019-01-01' AND '2019-12-31'
);
```

`Yernes y Tameza`.

The last three tasks are on what we learnt earlier.
:::

**9. How many rows would a note that corrects `MOREDA` in Aller change? We change nothing.**

:::{dropdown} Answer

```sql
SELECT count(*)
FROM calls_112
WHERE municipality = 'Aller'
  AND locality = 'MOREDA';
```

`16`. This is the prediction with the same condition that the `UPDATE` would have.
:::

**10. How do we write Aller into the dictionary so that the note can be repeated?**

:::{dropdown} Answer

```sql
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Aller', '33002')
ON CONFLICT DO NOTHING;
```

`Updated Rows 0`: Aller is already there, and there is no error.
:::

**11. How many incidents of each type did Aller have in 2024?**

:::{dropdown} Answer

```sql
SELECT incident_type, sum(incidents) AS incidents
FROM calls_112
WHERE municipality = 'Aller'
  AND incident_date BETWEEN '2024-01-01' AND '2024-12-31'
GROUP BY incident_type
ORDER BY incidents DESC, incident_type;
```

Three types with 3 incidents each ("Árbol o rama sobre vía o vehículo", "Caída de árbol", "Falta de suministro eléctrico"), "Caída de tendido eléctrico o poste" with 2, "Árbol o rama sobre tendido eléctrico" with 1. 12 in all.
:::

## Sources

1. PostgreSQL 18 Documentation, 7.2.1.3. Subqueries; 7.8. WITH Queries; 9.24. Subquery Expressions; 9.26. Set Returning Functions; 4.2.7. Aggregate Expressions (FILTER) – https://www.postgresql.org/docs/18/ (checked 19.12.2026).
2. AEMET, "Borrasca Amelie": formed on 2 November 2019 by explosive cyclogenesis; on 3 November a red warning for coastal phenomena in Asturias; a gust of 130 km/h at Asturias airport – https://repositorio.aemet.es/bitstream/20.500.11765/17022/1/Borrasca_Amelie.pdf (checked 19.12.2026).
3. The book's data sheet, `data/README.md` – https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md. All the numbers in the lesson come from queries to the database on 19.12.2026.
