---
title: "Lesson 5.1. A query in steps"
---

A row of the calls table is not a day but one case. So the question "how many incidents are there per day on average" cannot be answered with one note: first we need an intermediate table of day totals, and then a question to it. Today we learn to build such steps, to create days that are not in the table, and to find what is not in the table at all.

## What we already know

**Where we are in the book.** Chapter 4 gave our database its structure: the tables are linked by keys, they join without losses, and we change data safely. Now chapter 5 begins: harder queries. The span record sheet that the whole book leads to cannot be put together with one simple note. First we have to count one thing (for example, the calls on storm days), then another (the forest nearby), and then bring everything together into one row. This is work in several steps. And the record sheet also needs the days when nothing happened: without them any "on average" comes out wrong. Today we learn both.

**What we already have.** In the calls table `calls_112` one row is a day, a municipality, a locality and an incident type together, plus the number of incidents. So a municipality can have several rows on one day: different localities, different types. We can pick rows, count them and add them up, sort them into piles (`GROUP BY`), join tables (including the left join, which keeps rows without a match) and replace an empty value with our own (`coalesce`).

**What we cannot do yet.** Answer a question that takes two steps. For example: how many incidents does Lena have per day on average?

**What we do today and why.** We learn to get an intermediate table first and then ask a question of it. We learn to build a calendar so as to count the days without calls. And we learn to find what is not in the table: a municipality without a single call. We will need all of this when we put the span record sheet together.

We write the notes in DBeaver on a new sheet for the `pajares` database (**SQL ▾ → New SQL script**). One note is one grey block and one press of `⌘↩`. Today the notes are long, so there is an important rule: **we leave no blank lines inside a note**. By a blank line DBeaver decides that the note has ended, and it will send the server only its beginning. Between notes we do leave a blank line. All the notes of the lesson only read data; they change nothing.

## 1. How many incidents does Lena have per day on average?

The question seems simple. We take 2025. We know the average function `avg`, so we apply it to the number of incidents:

```sql
SELECT count(*), sum(incidents), round(avg(incidents), 2)
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';
```

`55` rows, `58` incidents, an average of `1.05`.

**First thought:** on average Lena has 1.05 incidents a day.

We stop and ask ourselves: the average **of what** have we worked out? `avg` added up the incidents of all the rows and divided by the number of rows. So 1.05 is the average **per row**. And is a row a day? We check on a real week of Lena: from Monday 8 to Sunday 14 December 2025.

```sql
SELECT incident_date, locality, incident_type, incidents
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-12-08' AND '2025-12-14'
ORDER BY incident_date, locality, incident_type;
```

Eight rows, each with one incident:

| incident_date | locality | incident_type |
|---|---|---|
| 2025-12-08 | MUÑÓN FONDERO | Árbol o rama sobre vía o vehículo |
| 2025-12-08 | MUÑÓN FONDERO | Caída de árbol |
| 2025-12-09 | CAMPAS (LAS) (FELGUERAS) | Caída de árbol |
| 2025-12-09 | CAMPOMANES | Caída de tendido eléctrico o poste |
| 2025-12-09 | MUÑÓN FONDERO | Árbol o rama sobre vía o vehículo |
| 2025-12-09 | MUÑÓN FONDERO | Caída de árbol |
| 2025-12-09 | [NULL] | Árbol o rama sobre vía o vehículo |
| 2025-12-09 | [NULL] | Caída de árbol |

The average over the rows here is 8 incidents over 8 rows, that is, 1. But we look at the days: on 8 December there were 2 incidents, on 9 December 6. A row is not a day but one case: a day, a locality and a type together. A hard day has many rows, an easy day few, and the average over rows mixes them into a mush.

We compare this with school. To find out how many fails a class gets per day on average, it is wrong to divide the fails by the number of entries in the register: one entry in the register is one mark. First we add up the fails of each day, and then take the average over the days.

It is the same for us. First we add up the rows of each day: 8 December, 2; 9 December, 6. Then we take the average of these totals: (2 + 6) / 2 = 4. That is quite a different number from 1.

**Rule.** If the question is about days and the rows are about cases, we first add up the rows by day, and only then take the average of the day totals. It is a total of totals.

## 2. A total of totals: a note inside a note

We know how to do the first step: adding up the rows by day is making piles by date.

```sql
SELECT incident_date, sum(incidents) AS day_total
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-12-08' AND '2025-12-14'
GROUP BY incident_date;
```

Two rows: `2025-12-08`, `2`; `2025-12-09`, `6`. This is an intermediate table: one row is one day.

The second step is the average over this table. But it is not in the database; it is the answer of a note. How do we ask a question of an answer?

We recall the main thing we learnt about databases at the very start of the book: the server always answers with a table. And since the answer is a table, it can be put right in the place of a table in another note, in brackets. This gives a note inside a note, a **subquery** (in Spanish, subconsulta).

**In short:** a subquery is a note in brackets whose answer another note uses as a table.

```sql
SELECT round(avg(day_total), 2) AS avg_per_day
FROM (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-12-08' AND '2025-12-14'
    GROUP BY incident_date
) AS days;
```

- The note in brackets is the very one we have just run: the totals by day.
- `AS days` is a name for its answer. Now the outer note sees it as a table `days` with the columns `incident_date` and `day_total`.
- `SELECT round(avg(day_total), 2) FROM (…) AS days` is the average, now over the days.

The server first runs the inner note, then the outer one:

| step | what the server does | what comes out |
|---|---|---|
| 1 | the note in brackets | the table `days`: 2 rows, 2 and 6 |
| 2 | the outer note | the average over the table `days`: 4 |

The answer is `4.00`, as we worked out by hand.

Now the same for the whole of 2025. We change only the dates:

```sql
SELECT count(*) AS days_with_calls,
       sum(day_total) AS incidents,
       round(avg(day_total), 2) AS avg_per_call_day
FROM (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
) AS days;
```

`30`, `58`, `1.93`. In 2025 Lena had 30 days with calls and 58 incidents, and on such a day there were 1.93 incidents on average. Not 1.05, as the average over rows gave.

## 3. How do we make a long note readable?

A subquery works, but it is awkward to read: we start at the top, while the meaning is in the middle, in the brackets. If there are three or four steps, brackets inside brackets become unreadable.

It is easier to name the intermediate table first, and then calmly ask a question of it. Like a physics problem: first we write "Given", and then we solve. For this there is the word `WITH`: "with the table `lena_days`, which is like this, do the following".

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

- `WITH lena_days AS (…)`: "let `lena_days` be Lena's totals by day".
- Then comes an ordinary note to `lena_days`, as to a table.

**In short:** `WITH` gives a name to an intermediate table, and the note reads from top to bottom, step by step.

The answer is the same: `30`, `58`, `1.93`. The note does the same thing, but it reads from top to bottom, like a sentence. The name `lena_days` lives only inside this note: no such table appears in the database.

## 4. How many incidents are there on an average day of any kind?

We go back to our week. We worked out 4 incidents per day on average. But we ask ourselves: per **what** day? The week has seven days, but the table has only two, 8 and 9 December. The other five days have not a single row in the table. This is not a mistake: nothing is written in the call log about a quiet day.

So 4 is the average only per day **when someone called**. And if we are asked how many incidents there are on an ordinary day of the week, the answer is different: 8 incidents over 7 days, that is, 1.14. Both numbers are correct, but they answer different questions:

| question | we divide by | answer |
|---|---|---|
| how many on a day when someone called? | 2 days with calls | 4 |
| how many on any day of the week? | 7 days | 1.14 |

For the server to work out the second number, it needs days that are not in the table. Where do we get them? We create them ourselves. The function `generate_series` produces a series of values from a start to an end with a given step. It is like a wall calendar with every day on it, even the quietest. We create the calendar of our week:

```sql
SELECT g::date AS day
FROM generate_series('2025-12-08'::date, '2025-12-14'::date, interval '1 day') AS g;
```

- `generate_series(start, end, step)` is a series from the start to the end.
- `'2025-12-08'::date` means "read this text as a date". The two colons are the short form of `CAST(… AS date)`, which turns a value into another type.
- `interval '1 day'` is a step of one day.
- `AS g` is the name of the series. For dates `generate_series` produces a date with a time (midnight), so we write `g::date` to keep only the date.

Seven rows: from 8 to 14 December.

Now we join the calendar with the day totals. The calendar is the main table here: all seven days must stay in the answer, even those that have no match in the totals. This is a job for the left join: the calendar on the left, the totals on the right.

```sql
WITH week_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-12-08' AND '2025-12-14'
    GROUP BY incident_date
),
calendar AS (
    SELECT g::date AS day
    FROM generate_series('2025-12-08'::date, '2025-12-14'::date, interval '1 day') AS g
)
SELECT c.day, wd.day_total
FROM calendar c
LEFT JOIN week_days wd ON wd.incident_date = c.day
ORDER BY c.day;
```

Two intermediate tables are written after one `WITH`, separated by a comma: the day totals of the week and the calendar.

Seven rows. 8 December has `2`, 9 December `6`, and the other five days `[NULL]`.

We ask ourselves what `[NULL]` means for such a day. An empty value means "unknown". But here we know everything: there were no calls, so there were zero incidents. If we leave the empty value, `avg` simply skips it and again works out the average over only two days. So we turn the empty value into zero with the function `coalesce`: it takes the first value that is not empty.

```sql
WITH week_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-12-08' AND '2025-12-14'
    GROUP BY incident_date
),
calendar AS (
    SELECT g::date AS day
    FROM generate_series('2025-12-08'::date, '2025-12-14'::date, interval '1 day') AS g
)
SELECT round(avg(coalesce(wd.day_total, 0)), 2) AS avg_per_day
FROM calendar c
LEFT JOIN week_days wd ON wd.incident_date = c.day;
```

`1.14`: 8 incidents over 7 days, as we worked out by hand.

Now the whole of 2025. The note is the same; we change the dates and add counts of days:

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

- `count(*)` counts all the rows of the calendar: all the days of the year.
- `count(ld.incident_date)` does not count empty values, so it gives only the days with calls.
- Their difference is the days without calls.

`365`, `30`, `335`, `0.16`. On an ordinary day of 2025 Lena had 0.16 incidents, that is, about one incident in six days. And on a day when someone called, 1.93.

**Rule.** If the data record only events and the question is about every day, we need a calendar: `generate_series`, a left join and `coalesce(…, 0)`. And a report always says which average it uses: per day with events or per any day.

## 5. Which day was the hardest in the whole of Asturias?

The same approach works for another question. First the day totals for the whole of Asturias, then which day has the largest total. We look at the five hardest days:

```sql
SELECT incident_date, sum(incidents) AS day_total
FROM calls_112
GROUP BY incident_date
ORDER BY day_total DESC
LIMIT 5;
```

First is `2019-11-03`, with `423` incidents. The day of the heavy snowfall, 28 October 2018, with which this book begins, is only fifth: `259`.

**First thought:** to find the hardest day, `LIMIT 1` is enough.

But we ask ourselves: what if two days have the largest total at once? `LIMIT 1` will show one of them, whichever comes up, and we will not even learn about the second. The honest question is: "which days have a total equal to the largest?" This again takes two steps: first find the largest total, then pick the days with that total.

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

- `days` is the totals for all the days of the whole of Asturias.
- `(SELECT max(day_total) FROM days)` is a subquery that returns one number: the largest total. It can be put right into the condition, where a number is usually written.

`2019-11-03`, `423`. There is one such day. If there were several, the note would show them all.

And the average per day with calls for the whole of Asturias is the same total of totals:

```sql
WITH days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    GROUP BY incident_date
)
SELECT round(avg(day_total), 2) AS avg_per_day,
       count(*) AS days_with_calls
FROM days;
```

`7.85` and `4515`: on a day with calls the whole of Asturias had 7.85 incidents on average, and the table has 4,515 such days.

## 6. Who had not a single call in a year?

The last question: which municipalities went through 2025 without a single call?

**First thought:** sort the 2025 calls by municipality, count them and find the zeros.

We check. How many different municipalities are there among the 2025 calls?

```sql
SELECT count(DISTINCT municipality)
FROM calls_112
WHERE incident_date BETWEEN '2025-01-01' AND '2025-12-31';
```

`77`, but there are 78 municipalities. So there is one without calls. But in the piles we will not see a zero: a municipality without calls has not a single row, and a pile is made of rows. It simply will not be in the answer. This is the same trouble as with the quiet days: the table lacks what we are asking about.

Imagine the register being taken in class. To find out who is absent, it is not enough to look at those who came: the absent ones are not among them. We need the full class list, and for each pupil on it we ask: "Here?"

It is the same for us. We have to start with the full list of municipalities, the dictionary, and for each one check: does it have at least one call in 2025? This is a question not of "how many" but of "is there or not". For it there is the word `EXISTS`, and for the opposite, `NOT EXISTS`:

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

- The outer note goes through the municipalities of the dictionary: this is our class list.
- For each one the subquery looks for its 2025 calls. The condition `c.municipality = m.name_112` links the subquery to the municipality that the outer note is checking at the moment.
- `NOT EXISTS` is true if the subquery found not a single row.
- `SELECT 1`: what exactly the subquery selects does not matter; the server looks only at whether there are rows.

**In short:** `EXISTS` answers the question "is there at least one row?", `NOT EXISTS` "is there not a single row?".

`Degaña`. In 2025 not a single call about trees and power lines came from there.

**Rule.** A question of "is there at least one or not?" is solved with `EXISTS` and `NOT EXISTS`, starting from the full list, not from the table of events.

## Applying it to any data

Every time the data record only events and the question is asked about every interval (day, hour, month), we ask ourselves:

1. **What does one row mean?** If a row is a case and the question is about intervals, we first add up the rows by interval.
2. **Does the table have the quiet intervals?** If not, we build a calendar, join it with a left join and put in `coalesce(…, 0)`.
3. **Does the answer take several steps?** We name each step with `WITH` and ask a question of the last one.

`generate_series` also builds a series of ordinary numbers. For example, all 12 months of the year:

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

- `extract(month FROM incident_date)::int` is the month number from the date, as a whole number.
- `generate_series(1, 12) AS g(month)` is a series of numbers from 1 to 12; `g` is the name of the series, `month` the name of its column.

12 rows: 6, 4, 5, 5, 2, 1, 1, **0**, 4, 3, 13, 14. August without calls can be seen only thanks to the calendar. Without it the answer would have 11 rows, and the gap would be easy to miss.

## We save the sheet

`⌘S` → right-click the tab → **Rename File** → `05_01_steps.sql`.

## Programmer's tricks

A total can be worked out only over the rows that fit a condition, with the word `FILTER`. This way one note gives several different counts at once:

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

`335` days without calls and `6` days with three incidents or more.

## Worth knowing

The hardest day of the series, 3 November 2019, coincided with Storm Amelie, the first named storm of the 2019–2020 season [2]. The low formed on 2 November over the North Atlantic by "explosive cyclogenesis": the pressure at its centre fell very fast [2]. On 3 November Asturias had a red warning for coastal phenomena, and at Asturias airport a gust of wind reached 130 km/h [2]. Our table says not a word about the weather, but this day was found with one note using `WITH`.

## Possible errors

**The average "per day" came out too small, about one.** It was worked out over rows, not over days. First we add up the rows by day, then take the average of the totals.

**The average "per day" came out too large.** It was worked out only over the days with calls. We need a calendar, a left join and `coalesce(…, 0)`.

**`syntax error at end of input`, code `42601`.** A blank line was left inside the note, and DBeaver sent the server only its beginning. We remove the blank lines inside the note.

**`more than one row returned by a subquery used as an expression`, code `21000`.** The subquery after `=` returned several rows, while one number was expected. Inside there must be an aggregate function (`max`, `sum`) without `GROUP BY`.

**`subquery in FROM must have an alias`.** This is how older versions of PostgreSQL and other databases answer if a subquery has no name. We add `AS name`.

**DBeaver does not show all the rows.** It loads the first 200. We find out how many rows there are in all with `count(*)`.

## What we understood

A table row is not always what we are asking about. We saw this on a real week of Lena: 8 rows, 8 incidents, but two days, with 2 and with 6 incidents, and five quiet days that are not in the table at all.

- If the question is about days and the rows are about cases, we first need an intermediate table of day totals, and then a question to it.
- A subquery puts an intermediate table inside a note, and `WITH` gives it a name, so the note reads from top to bottom.
- If the data have no quiet intervals, `generate_series` creates them. Together with a left join and `coalesce(…, 0)` it gives the average over every day, not only over the days with events.
- `EXISTS` and `NOT EXISTS` answer the question "is there at least one row or not". We start from the full list, because what is missing cannot be seen in a table of events.

Step by step like this, we will also put together the span record sheet: each step its own intermediate table under its own name.

## Three questions

**1. Why can the average per day not be taken as `avg(incidents)` over the table?**

:::{dropdown} Answer

A row is not a day but one case: a day, a locality and a type together. In the week of 8–14 December 2025 Lena had 8 rows with one incident each, but 8 December had 2 incidents and 9 December 6. First the rows are added up by day, then the average of the day totals is taken.
:::

**2. How do 1.93 and 0.16 for Lena in 2025 differ?**

:::{dropdown} Answer

1.93 is the average over only the 30 days with calls. 0.16 is over all 365 days: the calendar gives every day, and days without calls get zero.
:::

**3. Why can a municipality without calls not be found by sorting the calls into piles?**

:::{dropdown} Answer

It has not a single call row, and a pile is made of rows, so it is simply not in the answer. We have to start with the full list of municipalities and for each one check with `NOT EXISTS` whether it has at least one call.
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
:::

The last three tasks are on what we learnt earlier.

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
3. The book's data sheet, `data/README.md` – https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md (checked 20.12.2026). «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» All the numbers in the lesson come from queries to the database.
