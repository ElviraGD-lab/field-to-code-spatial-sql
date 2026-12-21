---
title: "Lesson 5.2. Window functions"
site:
  hide_footer_links: true
---

`GROUP BY` folds a pile of rows into one row with a total, and the rows themselves disappear from the answer. A window function works out the same total but leaves every row in place and puts the total next to it. This way we find the share of a day in its year, the place of a day among the days of the year, the difference from the year before, the running total and the ordinary day.

## What we already know

**Where we are in the book.** We are building the database of the Pajares project, where every span of the line will have a record sheet. But a record sheet is not yet an answer. An engineer and a company need comparisons: which span is in the list of the worst hit, what share of all the calls came from one day of a storm, whether there were more incidents this year than last, what an ordinary day looks like and what a hard one looks like. Such questions are asked in every report and in almost every SQL job interview. Today we learn to answer them without losing the individual rows: this is the last big tool of the SQL language before the database gets a map.

**What we already have.** The calls table `calls_112`: one row is a day, a municipality, a locality and an incident type together, and the last column says how many such incidents there were. To ask something about days, we first add up the rows by day and get an intermediate table: one row is one day and its total. We name such steps with `WITH` and then ask a question of the last step. We also know sorting into piles with `GROUP BY`: the rows are put into piles, and from each pile **one** row with a total is left in the answer.

**What we cannot do yet.** See a row and the total of its pile at the same time. After `GROUP BY` we see the pile, but not what it is made of. Without `GROUP BY` we see the rows, but not the total. So we cannot yet ask what share of the year's incidents a day gave, or what place it took in its year.

**What we do today and why.** We learn to put next to each row the total of its group, its place, the value of the neighbouring row and the sum built up to that row. And we find out how an ordinary day differs from the average. With these tools we will compare spans, municipalities and years in our project.

We run the notes in DBeaver on a new sheet for the `pajares` database: in **Connections** we select **pajares**, then **SQL ▾ → New SQL script**. One note is one grey block and one press of `⌘↩` with the cursor inside it. We leave a blank line between notes, and no blank lines inside a note: by a blank line DBeaver decides that the note has ended. Two notes end with an error on purpose: this way we see what the server does not allow, and why. All the notes of the lesson only read data; they change nothing.

## 1. What share of the year's incidents did each day give?

We take Lena and 2025. First the familiar step: totals by day. We look at the six hardest days:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 6;
```

Six rows: 12 November `7`, 9 December `6`, 18 December `4`, and then three days with `3` each: 26 January, 20 February and 5 November.

Is 7 incidents in a day a lot or a little? The answer depends on how many there were in the whole year. We know that Lena had 58 incidents in 2025. So 12 November gave 7 of 58, that is, 12%. We would like the server to work out such a share for every day. For this the year's total has to stand next to each day.

**First thought:** simply add `sum(day_total)` to the columns of the note.

We check:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total, sum(day_total)
FROM lena_days;
```

The server answers:

```text
SQL Error [42803]: ERROR: column "lena_days.incident_date" must appear in the GROUP BY clause or be used in an aggregate function
```

Below it DBeaver shows one more line, `Position`, the number of the character in the note where the server noticed the error. In plain words: the column `incident_date` must stand in `GROUP BY` or be inside an aggregate function. We have met this error before, when we learnt to sort rows into piles. Why did the server refuse? The aggregate function `sum` folds all the rows into one. After it the server has one row with the total 58, and nowhere to take a separate date and a separate day total from: there are thirty of them, but only one row. The request "show every row and the total of all the rows" makes no sense for an ordinary aggregate function.

We need a total that **does not fold** the rows: each row stays in place, and next to it appears the total over a group of rows. Such a total is worked out by a **window function** (in Spanish, función de ventana). The word "window" means the set of rows the function looks at when it works out the value for the current row. The window is set with the word `OVER`, right after the function.

**In short:** a window function works out a total over a group of rows but does not fold them: each row stays, and the total stands next to it.

Imagine a class register. `GROUP BY` is a summary note: "the class has 25 pupils, average mark 4.1"; the pupils can no longer be seen in it. A window function is the same register, where each pupil keeps their own row, and a new column next to each one shows the class average. We see both the pupil and the class.

We write this for our days:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date,
       day_total,
       sum(day_total) OVER () AS year_total,
       round(day_total * 100.0 / sum(day_total) OVER (), 1) AS share
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 6;
```

- `sum(day_total) OVER ()` is the sum of `day_total`, not instead of the rows but next to each row.
- Empty brackets after `OVER` mean: the window is all the rows of the answer. For each day the function looks at all 30 days and adds up their totals.
- `day_total * 100.0 / sum(day_total) OVER ()` is the share of the day in per cent. We write `100.0` with a fractional part so that the division does not throw away the fraction.

Six rows, and each has `58` in the column `year_total`. The shares: 12 November `12.1`, 9 December `10.3`, 18 December `6.9`, the three days with 3 incidents `5.2` each. The rows have not disappeared: there are still six of them, and the year's total stands next to each.

**Rule.** An ordinary aggregate function folds the rows into one. The same function with the word `OVER` works out the total over a window of rows and puts it next to each row, folding nothing.

## 2. And if the answer has several years?

Now we take two years, 2024 and 2025, and leave the window as it was: all the rows of the answer:

```sql
WITH lena_days AS (
    SELECT incident_date,
           extract(year FROM incident_date) AS year,
           sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2024-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, year, day_total,
       sum(day_total) OVER () AS total
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 5;
```

`extract(year FROM incident_date)` is the year from the date; we have added it to the intermediate table.

Five rows, and all have `101` in the column `total`. That is the 43 incidents of 2024 and the 58 incidents of 2025 together. This number is no good for the share of a day in its year: 12 November 2025 must be divided by 58, not by 101.

**First thought:** make two notes, one for each year.

For two years we could, but we have fifteen years and 78 municipalities. We need each row to have its own window: only the days **of the same year**. For this we write `PARTITION BY` inside `OVER`:

```sql
WITH lena_days AS (
    SELECT incident_date,
           extract(year FROM incident_date) AS year,
           sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2024-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, year, day_total,
       sum(day_total) OVER () AS total,
       sum(day_total) OVER (PARTITION BY year) AS year_total
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 5;
```

`PARTITION BY year` sorts the rows by year, like `GROUP BY`. But the rows are not folded: for each row the window is only the rows of its year.

**In short:** `PARTITION BY` divides the rows into groups, and each row sees only its own group.

Like a school with several classes: the average mark next to a pupil is the average of their class, not of the whole school.

The same five rows. The column `total` still has `101`, while in the column `year_total` the days of 2025 have `58` and the days of 2024 have `43`. Each day sees the total of its own year.

**Rule.** `PARTITION BY` inside `OVER` divides the rows into groups, and the window of each row is only its own group. It is like `GROUP BY`, except that the rows stay in place.

## 3. What place did this day take in its year?

The next question: what place does a day take among the days of the year by number of incidents? The hardest is first, the next second, and so on.

For this there is the function `row_number()`, the row number. It numbers the rows of the window in order: 1, 2, 3… The order in which to number is given inside `OVER` with the words `ORDER BY`. We go back to one year, 2025:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total,
       row_number() OVER (ORDER BY day_total DESC) AS row_no
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 8;
```

- `ORDER BY day_total DESC` inside `OVER`: number from the hardest day to the easiest.
- `ORDER BY` at the end of the note: how to order the answer itself. These are two different `ORDER BY`: one for the window, the other for the answer table.

Eight rows. 12 November `1`, 9 December `2`, 18 December `3`. Then come three days with 3 incidents: 26 January, 20 February and 5 November. They got the numbers 4, 5 and 6, but in what order the server decided by itself. In one run 20 February may come fourth, in another, or on another computer, sixth: these days have the same total, and we did not give the server any order within the window.

We stop and ask ourselves: is this right? Of three days with the same number of incidents, which is "fourth"? None. They share fourth place. The row number tells an untruth here: it invents a difference that is not in the data.

For places there is another function, `rank()`. It puts equal values in one place, and the next place skips as many numbers as there were rows sharing the place:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total,
       row_number() OVER (ORDER BY day_total DESC) AS row_no,
       rank() OVER (ORDER BY day_total DESC) AS place
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 8;
```

In the column `place`: `1`, `2`, `3`, then `4` three times, and the next days, with 2 incidents, get place `7`: places 5 and 6 are taken by those who shared fourth. This is how places are counted in sport: if two runners finish second at the same time, the one after them is fourth, and there is no third place.

**In short:** `row_number()` gives a number in order, `rank()` gives a place, and equal values share one place.

**Rule.** `row_number()` numbers rows one after another and, with equal values, puts them in whatever order comes. `rank()` gives equal values one place. If a fair place matters, we use `rank()`.

## 4. Which day was the hardest in each year?

Now the question all this is needed for: on which day of each year did Lena have the most incidents?

**First thought:** sort the rows by year, take the largest total and show the date next to it.

We check on the call rows themselves:

```sql
SELECT extract(year FROM incident_date) AS year,
       max(incidents) AS max_incidents,
       incident_date
FROM calls_112
WHERE municipality = 'Lena'
GROUP BY extract(year FROM incident_date);
```

The server answers:

```text
SQL Error [42803]: ERROR: column "calls_112.incident_date" must appear in the GROUP BY clause or be used in an aggregate function
```

The same error as in the first section. And for the same reason: one row is left from the pile of a year, but the pile holds many dates. The server cannot guess which of them to show. There is a second, quieter problem too: `max(incidents)` takes the largest **row**, not the largest **day**, and Lena sometimes has several rows on one day.

So we need another path. First the totals by day. Then each day gets a place in its year: the window is the days of the same year (`PARTITION BY year`), the order from hard to easy (`ORDER BY day_total DESC`). And we keep the days in place 1.

**Second thought:** write the condition on the place straight into `WHERE`.

We check:

```sql
WITH lena_days AS (
    SELECT incident_date,
           extract(year FROM incident_date) AS year,
           sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
    GROUP BY incident_date
)
SELECT year, incident_date, day_total
FROM lena_days
WHERE rank() OVER (PARTITION BY year ORDER BY day_total DESC) = 1;
```

The server answers:

```text
SQL Error [42P20]: ERROR: window functions are not allowed in WHERE
```

In plain words: window functions cannot be written in `WHERE`. Why? We recall the order in which the server runs a note: first `FROM`, then `WHERE` picks the rows, then `GROUP BY` and `HAVING`, and only then are the window functions and `SELECT` worked out. The place of a day depends on which rows are left in the window. When the server runs `WHERE`, there are no windows yet: it does not even know which rows will go into them.

So the places have to be worked out in one step and picked in the next. This is a job for `WITH`: the first step is the totals by day, the second the places, the third a question to the places.

```sql
WITH lena_days AS (
    SELECT incident_date,
           extract(year FROM incident_date) AS year,
           sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
    GROUP BY incident_date
),
ranked AS (
    SELECT year, incident_date, day_total,
           rank() OVER (PARTITION BY year ORDER BY day_total DESC) AS place
    FROM lena_days
)
SELECT year, incident_date, day_total
FROM ranked
WHERE place = 1
ORDER BY year, incident_date;
```

- `ranked` is an intermediate table in which each day already has a place in its year. For it the place is an ordinary column.
- `WHERE place = 1` is now a condition on an ordinary column, and the server accepts it.

26 rows, although there are only 15 years. Why more? We look at 2014: it has eight days, each with 2 incidents. The hardest day of 2014 is eight days at once, and `rank()` honestly puts them all in first place. In 2017 there are two such days, in 2023 four. The most striking day of the series is 28 October 2018, `20` incidents, the day of the heavy snowfall. With `row_number()` instead of `rank()` we would get exactly 15 rows, but for 2014 only one day out of eight would be left, chosen at random.

One more caveat about the data. 2012 starts in June, and Lena has only one day with a call in it. 2026 has not finished yet in the data: the last day of the table is 19 November 2026. So the very first and the very last years should be compared with the others with care.

**Rule.** A window function cannot be written in `WHERE`: windows are worked out after the rows are picked. First we work out the window value in one `WITH` step, then pick by it in the next.

## 5. More or fewer than last year?

We add up the Lena incidents by year:

```sql
SELECT extract(year FROM incident_date) AS year,
       sum(incidents) AS incidents
FROM calls_112
WHERE municipality = 'Lena'
GROUP BY extract(year FROM incident_date)
ORDER BY year;
```

15 rows. For example, 2017 `31`, 2018 `98`, 2019 `54`.

We would like to see the previous year and the difference next to each year. By eye we simply look at the row above. But the server, as we know, has no "row above": the rows of a table have no order until we give one. So we have to tell the server in what order the rows go, and ask for the value from the **previous** row in that order.

For this there is the function `lag` (to lag behind): `lag(column) OVER (ORDER BY …)` is the value of the column from the previous row of the window:

```sql
WITH lena_years AS (
    SELECT extract(year FROM incident_date) AS year,
           sum(incidents) AS incidents
    FROM calls_112
    WHERE municipality = 'Lena'
    GROUP BY extract(year FROM incident_date)
)
SELECT year,
       incidents,
       lag(incidents) OVER (ORDER BY year) AS previous_year,
       incidents - lag(incidents) OVER (ORDER BY year) AS change
FROM lena_years
ORDER BY year;
```

- `lag(incidents) OVER (ORDER BY year)` is the number of incidents in the previous year in order.
- `incidents - lag(…)` is the difference from last year.

**In short:** `lag` takes the value from the previous row of the window, as if we glanced at the row above in a register.

15 rows. 2012 has `[NULL]` in the columns `previous_year` and `change`: there is no earlier row, and the server honestly answers "unknown". 2018: `98`, previous year `31`, difference `67`. 2019: `54`, previous year `98`, difference `-44`. The 2018 snowfall shows as a sharp jump upwards, and the next year as a fall.

The opposite function is `lead` (to go ahead): the value from the **next** row of the window.

**Rule.** Rows have no order of their own. To compare a row with its neighbour, we give an order inside `OVER (ORDER BY …)` and take the neighbour with the function `lag` or `lead`.

## 6. How did the incidents build up over the year?

The question: by which month of 2025 had Lena built up half of the year's incidents? For this we need a **running total** (in Spanish, suma acumulada): January has January's incidents, February January's and February's together, March the three months', and so on.

**In short:** a running total is how much has built up from the start to this row, like a piggy bank to which coins are added every month.

We start with the totals by month. We also need the months without calls, so we take a calendar of 12 numbers and a left join, as we have done before:

```sql
WITH lena_months AS (
    SELECT extract(month FROM incident_date) AS month,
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

12 rows: 6, 4, 5, 5, 2, 1, 1, 0, 4, 3, 13, 14.

Now the running total. We already know `sum(…) OVER ()`, the sum over all the rows of the window. What happens if we give an order inside `OVER`?

```sql
WITH lena_months AS (
    SELECT extract(month FROM incident_date) AS month,
           sum(incidents) AS incidents
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY extract(month FROM incident_date)
)
SELECT g.month,
       coalesce(lm.incidents, 0) AS incidents,
       sum(coalesce(lm.incidents, 0)) OVER (ORDER BY g.month) AS running_total
FROM generate_series(1, 12) AS g(month)
LEFT JOIN lena_months lm ON lm.month = g.month
ORDER BY g.month;
```

In the column `running_total`: 6, 10, 15, 20, 22, 23, 24, 24, 28, 31, 44, 58.

Why did this happen? When there is `ORDER BY` inside `OVER`, the window of each row is not all the rows but the rows **from the first to the current one** in that order. For March the window is January, February and March, and the sum is 6 + 4 + 5 = 15. For December the window is the whole year, and the sum is 58, the year's total. This is also a check: the last number of the running total must agree with the total.

Now the answer to the question. Half of 58 is 29. By the end of October 31 had built up, by the end of September 28. So half was reached only in October. And November and December together gave 27 incidents, almost half the year.

**And if the order has equal values?** The months have different numbers, 1, 2, 3 and so on, and for each month it is clear which rows come before it. But a window can also be ordered by a column whose values repeat. We ask this: how many incidents did Lena's hardest days of 2025 build up, if we go from the hardest day to the easier ones?

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total,
       sum(day_total) OVER (ORDER BY day_total DESC) AS running_total
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 6;
```

**Prediction.** If the window is "from the first row to the current one", the column `running_total` should have 7, 13, 17, 20, 23, 26: each day adds its total.

The server answers differently: `7`, `13`, `17`, and then `26` three times in a row. 26 January, 20 February and 5 November have the same running total.

The prediction did not come true, and it is important to understand why. The three days with 3 incidents stand in one place in the order of the window: by the column `day_total` the server cannot say which of them comes first. So it does not split them, but takes all three days into the window of each of these rows at once: 17 + 3 + 3 + 3 = 26. The rule, put more exactly, is this: **the window is from the first row to the current one, plus all the rows with the same order value**. The PostgreSQL documentation calls such rows *peers*, rows that are equal in the order [1]. With the months we did not see this, because month numbers do not repeat.

To give each row its own place in the order of the window, we add a second order column, as we added one to the `ORDER BY` of the answer. Here, the date:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total,
       sum(day_total) OVER (ORDER BY day_total DESC, incident_date) AS running_total
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 6;
```

`7`, `13`, `17`, `20`, `23`, `26`, as predicted. Now, among the three days with 3 incidents, the one with the earlier date comes first, and each row gets its own sum.

**Rule.** `OVER (ORDER BY …)` makes the window grow: from the first row to the current one, plus all the rows with the same order value. This gives a running total. Its last value must equal the total. If the order values repeat and each row needs its own sum, we add a second column to the order.

## 7. What was an ordinary day like?

The last question. On average, on a day with calls Lena had 1.93 incidents in 2025. Is that an "ordinary" day?

We look at how many days of 2025 had one incident, how many had two, and so on. This is familiar sorting into piles, only now the piles are by day total:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT day_total, count(*) AS n_days
FROM lena_days
GROUP BY day_total
ORDER BY day_total;
```

Six rows:

| day_total | n_days |
|---|---|
| 1 | 16 |
| 2 | 8 |
| 3 | 3 |
| 4 | 1 |
| 6 | 1 |
| 7 | 1 |

Of the 30 days with calls, 16 days had one incident and 8 had two. There were only three days with 4, 6 and 7 incidents. It is these few hard days that pull the average up to 1.93: one large value shifts the average, while the ordinary day does not change.

For the "ordinary" value there is another measure, the **median** (in Spanish, mediana). We put all the days in order by number of incidents, from smallest to largest. The median is the value in the middle: half the days have no more, half no less. If the number of days is even, two days stand in the middle, and the median is the average of their two values.

**In short:** the median is the value in the middle of a series put in order from smallest to largest.

Imagine a class in which all the pupils are about 160 cm tall, and one is a basketball player 2 metres tall. The average height of the class jumps because of one person. But the median, the height of the pupil in the middle of the line, stays at about 160: the basketball player hardly moves it.

We find the median by eye from our table. There are 30 days, so the 15th and 16th days stand in the middle. The first 16 days in order from smallest to largest are the days with one incident. So both the 15th and the 16th day have one incident each, and the median is 1.

In PostgreSQL the median is worked out by the function `percentile_cont(0.5)`. The number `0.5` is a share: "the value below which half lies". The order in which to arrange the values is written after the words `WITHIN GROUP`:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT round(avg(day_total), 2) AS average,
       percentile_cont(0.5) WITHIN GROUP (ORDER BY day_total) AS median
FROM lena_days;
```

`percentile_cont` is not a window function but an aggregate one: it folds all the rows into one number, like `avg`. So `OVER` is not needed here.

`1.93` and `1`. The server found the same median as we did by eye. On an ordinary day with calls Lena had one incident, while the average is almost twice as high because of a few hard days.

For the whole of Asturias the difference is even more striking:

```sql
WITH days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    GROUP BY incident_date
)
SELECT round(avg(day_total), 2) AS average,
       percentile_cont(0.5) WITHIN GROUP (ORDER BY day_total) AS median
FROM days;
```

`7.85` and `4`. The average is almost twice the median: it is pulled up by storm days, like 3 November 2019 with 423 incidents.

**Rule.** The average feels every large value; the median does not. To describe an ordinary day we use the median, and a report says which measure it uses.

## Applying it to any data

Every time we need to see a row and, next to it, something about its group, we ask ourselves:

1. **Do we need the rows themselves in the answer?** If we need only the total of the group, `GROUP BY` is enough. If we need the rows and the total next to them, a window function with `OVER`.
2. **What is the window of a row?** All the rows: `OVER ()`. Only the rows of the same group: `PARTITION BY`. The rows up to the current one in order, and those equal to it: `ORDER BY` inside `OVER`.
3. **Do we need to pick rows by a window value?** Then we work out the window in one `WITH` step and pick in the next.

We ask the whole of Asturias the same question we asked Lena: which day was the hardest in each year?

```sql
WITH days AS (
    SELECT incident_date,
           extract(year FROM incident_date) AS year,
           sum(incidents) AS day_total
    FROM calls_112
    GROUP BY incident_date
),
ranked AS (
    SELECT year, incident_date, day_total,
           rank() OVER (PARTITION BY year ORDER BY day_total DESC) AS place
    FROM days
)
SELECT year, incident_date, day_total
FROM ranked
WHERE place = 1
ORDER BY year;
```

15 rows, one day per year: in no year is first place shared. The hardest days of the series: 3 November 2019, `423`; 4 November 2023, `275`; 28 October 2018, `259`; 11 February 2026, `244`. The note is the same as for Lena, only without the condition on the municipality.

## We save the sheet

`⌘S` → right-click the tab → **Rename File** → `05_02_windows.sql`.

## Programmer's tricks

If a note has several window functions with the same window, the window can be described once and given a name with the word `WINDOW`:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total,
       row_number() OVER w AS row_no,
       rank() OVER w AS place
FROM lena_days
WINDOW w AS (ORDER BY day_total DESC)
ORDER BY day_total DESC, incident_date
LIMIT 8;
```

`WINDOW w AS (…)` is written after `FROM` and `WHERE`, and in the functions, instead of brackets, simply `OVER w`. The answer is the same as in the third section, but the window is described once: if it has to change, we change it in one place.

## Worth knowing

Window functions did not come to PostgreSQL at once. They were added in version 8.4, which came out on 1 July 2009; in the list of changes for that version they stand among the main new features [3]. Today almost no report does without them: places, shares, running totals and comparisons with last year are all worked out with them.

## Possible errors

**`column "…" must appear in the GROUP BY clause or be used in an aggregate function`, code `42803`.** The note has an aggregate function without `OVER`, and next to it a column that the function has folded. If we need the rows and the total next to them, we write `OVER`. If we need only the total, we add the column to `GROUP BY` or remove it.

**`window functions are not allowed in WHERE`, code `42P20`.** A window function was written in `WHERE`. We work it out in a `WITH` step and write the condition in the next step.

**Places with equal values change from run to run.** This is `row_number()`: it gives equal values numbers in whatever order comes. For a fair place we use `rank()`. If we really need a number, we add a second column to the `ORDER BY` of the window, for example the date.

**The running total is the same in every row and equals the total.** There is no `ORDER BY` inside `OVER`, and the window is all the rows. We add an order: `OVER (ORDER BY month)`.

**Several rows in a row have the same running total.** These rows have the same value in the order of the window, and the server takes them all into the window at once. We add a second column to the order of the window, for example the date: `OVER (ORDER BY day_total DESC, incident_date)`.

**The share in each year was worked out from the total of all the years.** There is no `PARTITION BY year` inside `OVER`.

**The first row of `lag` has `[NULL]`.** That is as it should be: the first row has no previous one.

## What we understood

An ordinary aggregate function folds the rows into one, and the rows disappear from the answer. A window function, the same function with the word `OVER`, works out a value over a window of rows and puts it next to each row, folding nothing.

- `OVER ()` is a window of all the rows: this is how the year's total came to stand next to each day, and we worked out the shares.
- `PARTITION BY` is a window of the rows of the same group: each day sees the total of its own year.
- `ORDER BY` inside `OVER` gives an order in the window: `row_number()` numbers, `rank()` gives a fair place with equal values, `lag` and `lead` take the neighbouring row, and `sum` becomes a running total. The window is then from the first row to the current one, plus all the rows with the same order value.
- Window functions are worked out after `WHERE`, so we can pick by them only in the next `WITH` step.
- The median `percentile_cont(0.5) WITHIN GROUP (ORDER BY …)` describes an ordinary day better than the average when there are a few very large values.

With these tools we will compare the spans of the Pajares line: which span comes first by number of events, how the number of events changed from year to year, what an ordinary year was like and what an exceptional one was like.

## Three questions

**1. How does `sum(day_total)` differ from `sum(day_total) OVER ()`?**

:::{dropdown} Answer

`sum(day_total)` folds all the rows into one row with the total, and the individual days disappear from the answer. `sum(day_total) OVER ()` works out the same total but puts it next to each row: there are as many rows as there were.
:::

**2. Why is Lena's hardest day of 2014 eight rows?**

:::{dropdown} Answer

In 2014 eight days have the same largest total, 2 incidents each. `rank()` puts equal values in one place, so all eight days got place 1. `row_number()` would have kept one of them, chosen at random.
:::

**3. Why can the place of a day not be checked straight in `WHERE`?**

:::{dropdown} Answer

The server runs `WHERE` before it works out the window functions: when the rows are being picked, there are no windows yet. So the place is worked out in one `WITH` step and the rows are picked by it in the next.
:::

## Warm-up

The first five tasks go through the steps of the lesson on the Aller calls.

**4. What share of the year's incidents did Aller get from each day of 2024? Which days gave the most?**

:::{dropdown} Answer

```sql
WITH aller_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Aller'
      AND incident_date BETWEEN '2024-01-01' AND '2024-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total,
       sum(day_total) OVER () AS year_total,
       round(day_total * 100.0 / sum(day_total) OVER (), 1) AS share
FROM aller_days
ORDER BY day_total DESC, incident_date;
```

10 rows, year total `12`. The most came from 6 April and 4 December: 2 incidents each, `16.7`% each.
:::

**5. We take the Aller days for 2023 and 2024. What year total will each day see if the window is divided by year?**

:::{dropdown} Answer

```sql
WITH aller_days AS (
    SELECT incident_date,
           extract(year FROM incident_date) AS year,
           sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Aller'
      AND incident_date BETWEEN '2023-01-01' AND '2024-12-31'
    GROUP BY incident_date
)
SELECT incident_date, year, day_total,
       sum(day_total) OVER () AS total,
       sum(day_total) OVER (PARTITION BY year) AS year_total
FROM aller_days
ORDER BY year, incident_date;
```

29 rows. Without the division all have `36`; with it, the days of 2023 have `24` and the days of 2024 have `12`.
:::

**6. Which day was the hardest in each year for Aller? How many rows do we get, and which day is the hardest of all the years?**

:::{dropdown} Answer

```sql
WITH aller_days AS (
    SELECT incident_date,
           extract(year FROM incident_date) AS year,
           sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Aller'
    GROUP BY incident_date
),
ranked AS (
    SELECT year, incident_date, day_total,
           rank() OVER (PARTITION BY year ORDER BY day_total DESC) AS place
    FROM aller_days
)
SELECT year, incident_date, day_total
FROM ranked
WHERE place = 1
ORDER BY year, incident_date;
```

18 rows for 14 years: in some years several days share first place. The hardest day is 28 October 2018, `14` incidents.
:::

**7. In which year did Aller have the biggest jump compared with the year before?**

:::{dropdown} Answer

```sql
WITH aller_years AS (
    SELECT extract(year FROM incident_date) AS year,
           sum(incidents) AS incidents
    FROM calls_112
    WHERE municipality = 'Aller'
    GROUP BY extract(year FROM incident_date)
)
SELECT year,
       incidents,
       lag(incidents) OVER (ORDER BY year) AS previous_year,
       incidents - lag(incidents) OVER (ORDER BY year) AS change
FROM aller_years
ORDER BY year;
```

14 rows, from 2013 to 2026. The biggest jump is 2018: `56` against `12`, a difference of `44`. The next year there is a fall: `29`, a difference of `-27`.
:::

**8. How did Aller's incidents build up over 2024?**

:::{dropdown} Answer

```sql
WITH aller_months AS (
    SELECT extract(month FROM incident_date) AS month,
           sum(incidents) AS incidents
    FROM calls_112
    WHERE municipality = 'Aller'
      AND incident_date BETWEEN '2024-01-01' AND '2024-12-31'
    GROUP BY extract(month FROM incident_date)
)
SELECT g.month,
       coalesce(am.incidents, 0) AS incidents,
       sum(coalesce(am.incidents, 0)) OVER (ORDER BY g.month) AS running_total
FROM generate_series(1, 12) AS g(month)
LEFT JOIN aller_months am ON am.month = g.month
ORDER BY g.month;
```

The running total: 1, 1, 1, 4, 4, 4, 5, 6, 6, 8, 9, 12. The last number is 12, the year's total.
:::

The last three tasks are on what we learnt earlier.

**9. How many days with calls did Aller have over all the years, and how many incidents on average on such a day?**

:::{dropdown} Answer

```sql
WITH aller_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Aller'
    GROUP BY incident_date
)
SELECT count(*) AS days_with_calls,
       sum(day_total) AS incidents,
       round(avg(day_total), 2) AS avg_per_call_day
FROM aller_days;
```

`197` days, `306` incidents, `1.55` per day with calls.
:::

**10. Inside a transaction one note ended with an error. What do we do so that the server answers again?**

:::{dropdown} Answer

Run `ROLLBACK;`. After an error the server runs no note in this transaction, not even a simple count, until the transaction is closed. All the changes of this transaction are rubbed out as well.
:::

**11. How many incidents per 1,000 residents did Aller have in 2024?**

:::{dropdown} Answer

```sql
SELECT sum(c.incidents) AS incidents,
       p.population,
       round(sum(c.incidents) * 1000.0 / p.population, 2) AS per_1000
FROM calls_112 c
JOIN municipality_codes m ON m.name_112 = c.municipality
JOIN population p ON p.ine_code = m.ine_code
                 AND p.year = extract(year FROM c.incident_date)
WHERE c.municipality = 'Aller'
  AND c.incident_date BETWEEN '2024-01-01' AND '2024-12-31'
GROUP BY p.population;
```

12 incidents for 10,012 residents, `1.20` per 1,000.
:::

## Sources

1. PostgreSQL 18 Documentation, 3.5. Window Functions – https://www.postgresql.org/docs/18/tutorial-window.html; 9.22. Window Functions (`row_number`, `rank`, `lag`, `lead`) – https://www.postgresql.org/docs/18/functions-window.html; 4.2.8. Window Function Calls (`PARTITION BY`, `ORDER BY`, the window from the first row to the current one, `WINDOW`) – https://www.postgresql.org/docs/18/sql-expressions.html (checked 20.12.2026).
2. PostgreSQL 18 Documentation, 9.21. Aggregate Functions, Ordered-Set Aggregate Functions (`percentile_cont`, `WITHIN GROUP`) – https://www.postgresql.org/docs/18/functions-aggregate.html (checked 20.12.2026). Error codes `42803`, `42P20`: Appendix A. PostgreSQL Error Codes, https://www.postgresql.org/docs/18/errcodes-appendix.html (checked 20.12.2026).
3. PostgreSQL, Release 8.4: released on 1 July 2009; "Add support for WINDOW functions" – https://www.postgresql.org/docs/release/8.4.0/ (checked 20.12.2026).
4. INE, "Asturias: Población por municipios y sexo" (table 2886) – https://www.ine.es/jaxiT3/Tabla.htm?t=2886 (checked 20.12.2026). CC BY 4.0, «Elaboración propia con datos extraídos del sitio web del INE: www.ine.es».
5. The book's data sheet, `data/README.md` – https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md (checked 20.12.2026). «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» All the numbers in the lesson come from queries to the database.
