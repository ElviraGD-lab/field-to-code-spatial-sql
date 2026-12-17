---
title: "Lesson 3.2. Calculating in the query"
---

Until now the server has given us values as they lie in the table, or counted whole rows. Today we calculate right in the note, for each row: we take the year and month out of a date, label rows by our own rule with `CASE`, work with text, and put a clear label in place of `NULL`. We get new columns that the table does not have: the server calculates them only for our answer.

We work with the table `calls_112` from lesson 2.3.


## Warm-up

We answer ourselves, without hints; the answers are at the end of the lesson.

**1.** Which of the two words does the server apply first, `AND` or `OR`, and what follows from that?

:::{dropdown} Answer
`AND`: it binds more strongly, like multiplication in arithmetic. That is why a note with both `AND` and `OR` always gets brackets.
:::

**2.** Are the ends of the range included in `BETWEEN '2018-10-27' AND '2018-10-29'`?

:::{dropdown} Answer
Yes, both ends are included: it is the same as `>= '2018-10-27' AND <= '2018-10-29'`.
:::

**3.** Why does the note `WHERE locality = 'VILLANUEVA'` not answer a question about one village?

:::{dropdown} Answer
There are 14 `VILLANUEVA`, in 14 different municipalities. A place is given by the pair "municipality + locality".
:::

**4.** How are `count(*)` and `count(locality)` different?

:::{dropdown} Answer
`count(*)` counts all rows; `count(locality)`, only the rows where `locality` has a value, not `NULL`.
:::

## A new sheet

In **Connections** we select **pajares**, then **SQL ▾ → New SQL script**. We write all the notes of the lesson on this sheet, each on a new line.

## Year and month from a date: `extract`

We go back to the 13 Pajares rows from lesson 3.1 and ask about them in a new way: in which year and which month did it happen? Any part of a date can be taken out of it:

```sql
SELECT incident_date,
       extract(year FROM incident_date) AS year,
       extract(month FROM incident_date) AS month,
       incident_type,
       incidents
FROM calls_112
WHERE locality = 'PAJARES'
ORDER BY incident_date;
```

We go through it word by word:

- **`extract(year FROM incident_date)`** takes the year out of the date. Inside the brackets comes first **what** to take (`year` for the year, `month` for the month, from 1 to 12), then the word `FROM`, then **where from** [1].
- This `FROM` has nothing to do with `FROM calls_112` below. In the same way, in lesson 3.1, the `AND` inside `BETWEEN` was not the logical "and". Words in SQL repeat, and their place in the note gives them their meaning.
- **`AS year`, `AS month`** are the names of the new answer columns.
- **`WHERE locality = 'PAJARES'`**: in lesson 3.1 we found that the name is written exactly like this, so we no longer need `LIKE`; `=` is enough.

How the server works with such a note. For each Pajares row it **calculates** two new values. We take the first row: the date `2016-02-15`. From it `extract(year …)` gives 2016, and `extract(month …)` gives 2. The table has no such columns and will not get them: the server calculated them only for this answer, like `n_rows` in lesson 3.1.

| `incident_date` | `year` | `month` |
|---|---|---|
| 2016-02-15 | 2016 | 2 |
| 2017-10-13 | 2017 | 10 |

`⌘↩`:

![Fig. 1. The note with extract (1); the new columns year and month with the 123 icon (2); 13 rows arrived (3).](../../images/ch03/03-02-01-extract.png)

**13 rows**, the same as in lesson 3.1. `year` and `month` have the `123` icon: `extract` returns a **number** [1], so DBeaver aligned the values to the right.

The year is shown as `2,016`. This is the English thousands comma we know from lesson 3.1: DBeaver puts it into any number above 999. In `23,314` it did no harm, but a year with a comma looks absurd. In a moment we will see how to avoid it.

Now we look at the `month` column. The last, thirteenth row did not fit on the screen, but we saw it in lesson 3.1: 2026-03-03, March. We sort out the months:

| Months | Rows | How many |
|---|---|---|
| November–March (11, 12, 1, 2, 3) | 1, 3, 4, 5, 6, 7, 8, 9, 11, 12, 13 | 11 |
| the rest (10, 6) | 2, 10 | 2 |

11 of the 13 records fell in the months from November to March. This is an observation from 13 rows of one locality, not a conclusion: there are too few rows to claim anything. But it raises the right question, and we will come back to it when we learn to count by groups across the whole table.

## A date as text: `to_char`

In lesson 2.3 the function `to_date` turned the text `15/06/2012` into a date by the pattern `DD/MM/YYYY`. It has a partner that works the other way round: **`to_char` takes a date and writes it as text by a pattern** [2]. The patterns are the ones we know, plus one new one:

```sql
SELECT incident_date,
       to_char(incident_date, 'YYYY') AS year_text,
       to_char(incident_date, 'MM') AS month_num,
       to_char(incident_date, 'Mon') AS month_name,
       incident_type
FROM calls_112
WHERE locality = 'PAJARES'
ORDER BY incident_date;
```

- **`'YYYY'`** is the year in four digits.
- **`'MM'`** is the month number in two digits, from `01` to `12` [2]. February will be written not `2` but `02`, with a leading zero.
- **`'Mon'`** is the short month name with a capital letter, three letters in English: `Feb`, `Oct`, `Jan` [2].

How this differs from `extract`:

| Date | `extract(month …)` | `to_char(…, 'MM')` | `to_char(…, 'Mon')` |
|---|---|---|---|
| 2016-02-15 | 2, a number | `02`, text | `Feb`, text |
| 2017-10-13 | 10, a number | `10`, text | `Oct`, text |

![Fig. 2. The note with to_char (1); three new columns with the A-Z icon (2).](../../images/ch03/03-02-02-to-char.png)

All three new columns have the `A-Z` icon: `to_char` always returns text. The values are aligned to the left, like any text. The year has no comma: for DBeaver `'2016'` is four characters in a row, like a word, and it puts the thousands comma only into numbers. And `MM` gave the leading zero, as promised: `02`, `01`, `06`.

From this comes a simple rule:

| We need to | We use | We get |
|---|---|---|
| count, compare, add | `extract` | a number |
| read, show in a report | `to_char` | text |

Text has a price. Text months are compared like words, letter by letter: alphabetically `Apr` comes before `Jan`, and `Dec` before `Feb`. This is the same trouble as with dates stored as text in lesson 2.3. So we sort and count by the number or the date, and leave the text for the eye.

## Our own label: `CASE`

We noticed that the Pajares records fall more often in the months from November to March. We ask the server itself to label each row with the period it belongs to. This is what `CASE` is for: a choice by conditions.

```sql
SELECT incident_date,
       extract(month FROM incident_date) AS month,
       CASE
           WHEN extract(month FROM incident_date) IN (11, 12, 1, 2, 3) THEN 'Nov-Mar'
           ELSE 'Apr-Oct'
       END AS season,
       incident_type
FROM calls_112
WHERE locality = 'PAJARES'
ORDER BY incident_date;
```

`CASE` is a small table of rules inside the note. Anyone who has used the IF function in Excel will recognise it, only written in words:

- **`CASE`** opens the choice.
- **`WHEN condition THEN value`**: when the condition is true, write this value. The condition here is a familiar one: the month `IN` a list, from lesson 3.1.
- **`ELSE value`**: in all other cases, write this.
- **`END`** closes the choice, and `AS season` gives the new column its name.

The server goes through this choice for each row:

| Date | Month | Month in the list (11, 12, 1, 2, 3)? | `season` |
|---|---|---|---|
| 2016-02-15 | 2 | yes → `THEN` | `Nov-Mar` |
| 2017-10-13 | 10 | no → `ELSE` | `Apr-Oct` |

Two more things about `CASE` [3]:

- There can be several `WHEN` conditions, one under another. The server checks them **from top to bottom** and stops at the first true one; it does not look at the rest. The order of the conditions matters.
- If there is no `ELSE` and no condition fits, the result is `NULL`, "the value is unknown".

We made up the labels `'Nov-Mar'` and `'Apr-Oct'` ourselves: they are ordinary text in quotes, like `'PAJARES'`. We name the periods by months, not "winter" and "summer", so that the label says exactly what the rule checks.

![Fig. 3. The CASE choice (1); the new column season (2).](../../images/ch03/03-02-03-case.png)

`season` has the `A-Z` icon: the labels are text. `Apr-Oct` is in rows 2 (October) and 10 (June), and `Nov-Mar` in all the others. Rows 12 and 13 are off the screen; they are November and March. In total, 11 rows `Nov-Mar` and 2 rows `Apr-Oct`, as we counted in the first step.

The month in this answer is shown without a comma: `2`, `10`. The thousands comma appears only in numbers above 999.

The main point of this step. A moment ago we labelled the rows by eye, from a screenshot. Now the server puts the labels, by a rule we wrote for it. By eye we can sort out 13 rows, but not 32,847, and the rule does not care how many rows there are.

## We work with text

We take the day of the snowfall, 28 October 2018, in Lena: in lesson 2.2 we saw that there are 15 rows for that day. We look at the names of the localities and ask the server to rework them in three ways:

```sql
SELECT locality,
       initcap(locality) AS locality_title,
       length(locality) AS n_letters,
       municipality || ' / ' || locality AS place,
       incident_type
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date = '2018-10-28'
ORDER BY locality;
```

- **`initcap(locality)`** gives each word a capital first letter and makes the other letters small: `CAMPOMANES` → `Campomanes`. The name comes from *initial capitals*. The function treats as a word any run of letters and digits between other characters [4].
- **`length(locality)`** is how many characters the text has [4]. Spaces and brackets count too.
- **`||`**, two vertical bars, **joins** texts [4]. `municipality || ' / ' || locality` means: the municipality, then the text `' / '`, then the locality. On a Mac keyboard the bar `|` is typed with `⌥` + `1` on the Spanish layout and `⇧` + `\` on the English one.

**Prediction.** What will the column `place` show in the rows with no locality, that is, with `NULL`? Just `Lena / `, an empty cell or something else?

For one row:

| `locality` | `initcap` | `length` | `municipality \|\| ' / ' \|\| locality` |
|---|---|---|---|
| `CAMPOMANES` | `Campomanes` | 10 | `Lena / CAMPOMANES` |

![Fig. 4. The note with text functions (1); initcap does not know Spanish rules (2); in rows without a locality everything is [NULL] (3).](../../images/ch03/03-02-04-text.png)

**15 rows.** We go through the columns.

**`initcap`** managed almost everywhere: `Campomanes`, `Frecha (La)`, `San Martino`. But rows 6 and 7 say `Llanos De Somerón`. In Spanish the small word `de` is written with a small letter, but the function does not know the language: it capitalises the first letter of every word. For a report, such a result has to be checked by eye.

**`length`** gives numbers with the `123` icon. `CAMPOMANES` is 10 characters. `LLANOS DE SOMERÓN` is 17: six letters, a space, two letters, a space and seven more letters. The accented letter `Ó` counts as one character.

**`||`** joined the texts: `Lena / CAMPOMANES`. But in rows 13–15, where the locality is not recorded, `place` shows **`[NULL]`**: the whole text has gone, although these rows do have `Lena`.

The logic is the same as with `NULL = NULL` in lesson 3.1. We ask: "attach an unknown text to `Lena / `". If we attach something unknown, the result is unknown too. The server does not guess and does not skip the empty place; it honestly answers `NULL`. Almost all calculations behave this way: **if even one part is unknown, the whole result is unknown.**

The rows with `NULL` went to the end. We sorted the rows by `locality`, and by default an unknown value goes after all the known ones when sorting in ascending order [5].

| `locality` | `length` | `place` |
|---|---|---|
| `CAMPOMANES` | 10 | `Lena / CAMPOMANES` |
| `NULL` | `NULL` | `NULL`: `Lena` has gone too |

## A label instead of `NULL`: `coalesce`

For a report, a row without a place is bad. We need to tell the server: "if the locality is unknown, write a clear label in its place". This is what `coalesce` is for [3]:

```sql
SELECT locality,
       coalesce(locality, '(not recorded)') AS locality_filled,
       municipality || ' / ' || coalesce(locality, '(not recorded)') AS place
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date = '2018-10-28'
ORDER BY locality;
```

- **`coalesce(locality, '(not recorded)')`** takes `locality`, and if it is `NULL`, takes `'(not recorded)'` instead. The server looks at the values in the brackets from left to right and returns the first one that is not `NULL` [3].
- We write the label ourselves, in quotes. `'(not recorded)'` says the place was not recorded; the brackets make sure the label cannot be taken for the name of a real place.

In the documentation `coalesce` stands next to `NULLIF` from lesson 2.3, and they are opposite operations:

| Function | What it does | Example |
|---|---|---|
| `NULLIF(a, b)` | turns a value into `NULL` | empty string `''` → `NULL` |
| `coalesce(a, b)` | turns `NULL` into a value | `NULL` → `'(not recorded)'` |

![Fig. 5. The note with coalesce (1); the table still has [NULL] (2); the answer has the label (3).](../../images/ch03/03-02-05-coalesce.png)

In rows 13–15, `locality_filled` shows `(not recorded)`, and `place` shows `Lena / (not recorded)`. Rows 1–12 have not changed: there `locality` is known, and `coalesce` takes it first.

The order matters here. The server works out the expression from the inside out, like arithmetic with brackets: first `coalesce(locality, '(not recorded)')` turns `NULL` into text, and only then `||` attaches this text to `Lena / `.

The `locality` column still shows `[NULL]`. `coalesce` changes nothing in the table: `calls_112` holds `NULL`, and `IS NULL` still finds 9,533 rows. That is the idea: in the table we keep the truth ("we don't know"), and in the report we write a clear label for the eye. The documentation describes this as the usual use of `coalesce`: putting a value in place of `NULL` when data are retrieved for display [3].

## Searching without regard to case in any database: `lower`

In lesson 3.1 we found Pajares with `ILIKE` and noted that `ILIKE` exists only in PostgreSQL. Here is a way that works in any SQL database: **first bring the text to one case, then compare.**

```sql
SELECT count(*) AS n_rows
FROM calls_112
WHERE lower(locality) LIKE '%pajares%';
```

- **`lower(locality)`** is the same text, but with all letters small: `PAJARES` → `pajares`, `LLANOS DE SOMERÓN` → `llanos de somerón`. The opposite function, `upper`, makes all letters capitals [4].
- The function stands **inside `WHERE`**. Until now we calculated new columns in `SELECT`, but we can also calculate in a condition: for each row the server first turns `locality` into small letters and only then compares it with the pattern.

| `locality` | `lower(locality)` | `LIKE '%pajares%'` |
|---|---|---|
| `PAJARES` | `pajares` | yes |
| `CAMPOMANES` | `campomanes` | no |
| `NULL` | `NULL` | unknown → not taken |

We write the pattern in small letters, because the left side now always has small letters. With the pattern `'%PAJARES%'` the answer would again be 0.

![Fig. 6. The note with lower (1): 13 rows (2).](../../images/ch03/03-02-06-lower.png)

**13 rows**, exactly as with `ILIKE` in lesson 3.1:

| Method | Where it works | How the server thinks |
|---|---|---|
| `locality ILIKE '%pajares%'` | PostgreSQL only | compare without looking at case |
| `lower(locality) LIKE '%pajares%'` | any SQL database | make all letters small, then compare |

The match is a check too: two independent paths led to the same number.

## We save the sheet

We save the sheet (`⌘S`) and rename it: right-click the sheet tab → **Rename File** → `03_02_expressions.sql`.

![Fig. 7. The sheet saved under the name 03_02_expressions (1); a DBeaver hint about a table column (2).](../../images/ch03/03-02-07-saved.png)

The screenshot still shows a DBeaver hint that appeared when the mouse rested over the `locality` column in one of the answers. Its first two lines are clear to us: the column `locality`, the type `text`, the table `pajares.public.calls_112`. The third, `Read-only: No unique key. Row modification is not available.`, says that the rows of this table cannot be edited directly in the DBeaver grid: the table has no **unique key**, a column by which each row can be told apart from all the others. Without one, DBeaver does not know which row to change. We will look at keys in lesson 4.2.


## Spot the error

The server ran every note without an error. Let us find why the answer is not the right one.

**5.** We wanted to label the rows with three or more incidents as `'three or more'`. But no row has that label, not even the row with 19 incidents.

```sql
SELECT incidents,
       CASE
           WHEN incidents >= 1 THEN 'one or more'
           WHEN incidents >= 3 THEN 'three or more'
       END AS size
FROM calls_112
ORDER BY incidents DESC
LIMIT 5;
```

:::{dropdown} Answer
`CASE` checks the conditions from top to bottom and stops at the first true one. For the row with 19 incidents the first condition, `>= 1`, is already true, and the server never reaches the second. The narrowest condition goes first:

```sql
CASE
    WHEN incidents >= 3 THEN 'three or more'
    WHEN incidents >= 1 THEN 'one or more'
END
```
:::

**6.** We wanted the list of months in calendar order. The answer starts with `Apr`, `Aug`, `Dec`.

```sql
SELECT DISTINCT to_char(incident_date, 'Mon') AS month_name
FROM calls_112
ORDER BY month_name;
```

:::{dropdown} Answer
`to_char(…, 'Mon')` is text, and `ORDER BY` sorts it alphabetically. We sort by the month number and keep the name for display:

```sql
SELECT DISTINCT extract(month FROM incident_date) AS month,
       to_char(incident_date, 'Mon') AS month_name
FROM calls_112
ORDER BY month;
```
:::

**7.** We wanted to find Pajares without minding capitals, in a way that works in any database. The answer is 0.

```sql
SELECT count(*) FROM calls_112 WHERE lower(locality) LIKE '%PAJARES%';
```

:::{dropdown} Answer
On the left, `lower(locality)` is always in small letters, while the pattern is in capitals. `pajares` is never equal to `PAJARES`. The pattern goes in small letters: `'%pajares%'`, 13 rows.
:::

**8.** We wanted to count the rows for the months from November to March. The answer is 0.

```sql
SELECT count(*)
FROM calls_112
WHERE extract(month FROM incident_date) BETWEEN 11 AND 3;
```

:::{dropdown} Answer
`BETWEEN 11 AND 3` means "not less than 11 and not more than 3", and there are no such numbers. A range across the end of the year cannot be written with numbers; we need a list:

```sql
WHERE extract(month FROM incident_date) IN (11, 12, 1, 2, 3)
```
:::

## Practice

**9.** How many rows of Lena fall in the months from November to March?

:::{dropdown} Answer
```sql
SELECT count(*)
FROM calls_112
WHERE municipality = 'Lena'
  AND extract(month FROM incident_date) IN (11, 12, 1, 2, 3);
```

299 rows.
:::

**10.** How many rows does the whole table have for the year 2019? We take the year from the date.

:::{dropdown} Answer
```sql
SELECT count(*) FROM calls_112 WHERE extract(year FROM incident_date) = 2019;
```

3054 rows.
:::

**11.** How many characters does the longest locality name in the table have? (A hint: `max()` also works with a calculated value.)

:::{dropdown} Answer
```sql
SELECT max(length(locality)) FROM calls_112;
```

43 characters: `BARCENA (LA) (SAMTA EULALIA DE LAS DORIGAS)`.
:::

**12.** What does `initcap('BARCENA (LA)')` return?

:::{dropdown} Answer
`Barcena (La)`.
:::

**13.** What does `coalesce(NULL, NULL, 'x')` return?

:::{dropdown} Answer
`x`: `coalesce` returns the first value from the left that is not `NULL`.
:::

**14.** We label each row by its number of incidents: 1, `'single'`; 2 or 3, `'few'`; 4 or more, `'many'`. How many rows will get the label `'many'`? We count them with a separate note with `WHERE`.

:::{dropdown} Answer
```sql
SELECT incidents,
       CASE
           WHEN incidents = 1 THEN 'single'
           WHEN incidents <= 3 THEN 'few'
           ELSE 'many'
       END AS size
FROM calls_112;

SELECT count(*) FROM calls_112 WHERE incidents >= 4;
```

111 rows get the label `'many'`. To check: `'single'`, 30,768 rows; `'few'`, 1968; together with `'many'`, all 32,847.
:::

**15.** How do we use `to_char` to show the date `2018-10-28` as `28.10.2018`?

:::{dropdown} Answer
```sql
SELECT to_char(DATE '2018-10-28', 'DD.MM.YYYY');
```

`DATE '2018-10-28'` is how we write a date directly in a note, without a table.
:::

**16.** How many rows and how many different incident types does `WHERE lower(incident_type) LIKE '%tendido%'` find?

:::{dropdown} Answer
```sql
SELECT count(*), count(DISTINCT incident_type)
FROM calls_112
WHERE lower(incident_type) LIKE '%tendido%';
```

4888 rows and 2 types: both power line types. These are the same rows the two types give when we list them with `IN`.
:::

## Explain it in your own words

**17.** When do we use `extract` and when `to_char`? We explain it with the example of the month.

:::{dropdown} Answer
`extract` gives a number: we compare it, add it up and sort by it correctly, 2 before 10. `to_char` gives text for reading: `Feb`, `02`. Sorting by it is dangerous: `Apr` will come before `Jan`.
:::

**18.** Why did `Lena / ` disappear completely in the rows without a locality, and why does `coalesce` not change the table?

:::{dropdown} Answer
Gluing text to an unknown value gives something unknown: `'Lena / ' || NULL` gives `NULL`. `coalesce` puts the label only into the answer of the note; the table still holds `NULL`, and that is right: the table keeps the truth, and the report shows it clearly.
:::

## What we understood

The server can calculate right in the note, for each row, and return the result as new columns that the table does not have. `extract` takes the year or month out of a date as a number we can count with. `to_char` writes a date as text by a pattern (`YYYY`, `MM`, `Mon`); it is the partner of `to_date`. `CASE WHEN … THEN … ELSE … END` labels rows by our rule; the conditions are checked from top to bottom, and without `ELSE` the rows that fit no condition get `NULL`. `initcap`, `length`, `lower` and `upper` work with text, and `||` joins texts. If `NULL` takes part in a calculation, the whole result becomes unknown. `coalesce` puts our label in place of `NULL` without touching the table. `lower(…) LIKE` searches without regard to case in any database.

## Programmer's tricks

For counting we keep and use numbers and dates; for the eye, text. Sorting by `to_char(…, 'Mon')` puts the months in alphabetical order, not calendar order; sorting by the date or by `extract` gets it right.

In the table we keep the truth, in the report a label. `NULL` in `locality` means "we don't know", and we must not turn it into `'(not recorded)'` in the table: then `IS NULL` would stop finding these rows, and `count(locality)` would start counting the labels as real places. We put the label in with `coalesce` at the moment of display.

In `CASE` the order of `WHEN` is part of the meaning. We write the narrowest conditions first, then the broad ones: the server stops at the first true one.

We name the labels we make up ourselves (`'Nov-Mar'`, `'(not recorded)'`) after what they really mean. The label "winter" would promise more than the rule checks.

Two notes that reach the same number by different paths are a cheap and reliable check. We have already done this with `OR` and `IN`, with `IS NULL` and `IS NOT NULL`, and now with `ILIKE` and `lower(…) LIKE`.

## Worth knowing

PostgreSQL has two ways of joining texts, and they behave differently with `NULL`. The `||` operator gives `NULL` when a part is unknown, as we saw in Fig. 4. But for the `concat` function the documentation says plainly that `NULL` arguments are skipped: `concat('abcde', 2, NULL, 22)` gives `abcde222` [4]. Convenient? Not always. `concat(municipality, ' / ', locality)` for a row without a locality would give `Lena / `, with a slash at the end and no sign at all that the place is unknown. The `||` operator at least honestly shows `NULL`, and `coalesce` gives a label that is visible and clear. When we choose a tool, we also choose how not knowing will look in the report.

## Possible errors

**The year is shown as `2,016`.** This is not an error but the English thousands comma in a number from `extract`. To show a year, we use `to_char(…, 'YYYY')`.

**The months came out in non-calendar order.** We sorted by the text `to_char(…, 'Mon')`. We sort by the date or by `extract(month …)`.

**`syntax error at or near "AS"`, code `42601`.** The `CASE` has no closing `END`, and the server reached `AS season` without finding the end of the choice [6].

**`operator does not exist: text | unknown`, code `42883`.** One bar `|` was written instead of two, `||`. The word `unknown` here stands for the quoted text `' / '`: the server has not yet decided its type [6].

**`COALESCE types text and integer cannot be matched`, code `42804`.** The label is of a different type from the column: `coalesce(locality, 0)`. For a text column the label must be text too, in quotes [6].

**`lower(…) LIKE` returned 0.** The pattern is written in capitals. After `lower` the left side is always in small letters, so we write the pattern in small letters too.

**`place` is empty in some rows.** One of the joined parts is `NULL`. We wrap that part in `coalesce`.

## Three questions

**19. What is the difference between `extract(month FROM incident_date)` and `to_char(incident_date, 'MM')`?**

:::{dropdown} Answer
`extract` returns a number (2 for February), which we can count with and sort correctly. `to_char` returns text by a pattern (`02` for February, with a leading zero); it is handy for display, but it is compared letter by letter.
:::

**20. Why did `municipality || ' / ' || locality` give `NULL` in the rows without a locality, although `municipality` is known?**

:::{dropdown} Answer
If even one part of a calculation is unknown, the whole result is unknown. Having joined a known text to an unknown one, the server cannot know what came out, and answers `NULL`.
:::

**21. What will the `season` column show if we remove the line `ELSE 'Apr-Oct'` from our `CASE`?**

:::{dropdown} Answer
For the 11 rows with months from November to March, still `Nov-Mar`. For the two rows from October and June, no condition fits, and without `ELSE` the server puts `NULL`.
:::

## Exercise

**22.** We label the Pajares rows not by months but by incident type. We ask the server to add a column `group_name`: `'line'` for `Caída de tendido eléctrico o poste` and `Árbol o rama sobre tendido eléctrico`, `'no power'` for `Falta de suministro eléctrico`, and `'other'` for all the rest. How many Pajares rows get each label?

:::{dropdown} Answer
The note:

```sql
SELECT incident_date,
       incident_type,
       CASE
           WHEN incident_type IN ('Caída de tendido eléctrico o poste',
                                  'Árbol o rama sobre tendido eléctrico') THEN 'line'
           WHEN incident_type = 'Falta de suministro eléctrico' THEN 'no power'
           ELSE 'other'
       END AS group_name
FROM calls_112
WHERE locality = 'PAJARES'
ORDER BY incident_date;
```

The answer is 13 rows: `line` for one row (2025-11-05, `Caída de tendido eléctrico o poste`), `no power` for three (2019-11-03, 2021-01-04, 2023-03-13), and `other` for the remaining nine. These are the same rows we went through in lesson 3.1; now the server puts the labels, not us.
:::

## Sources

1. PostgreSQL 18 Documentation, 9.9. Date/Time Functions and Operators, `EXTRACT`: returns a value of type `numeric`; `YEAR` is the year, `MONTH` the month number 1–12 – https://www.postgresql.org/docs/18/functions-datetime.html (checked 15.12.2026).
2. PostgreSQL 18 Documentation, 9.8. Data Type Formatting Functions: `to_char`; the patterns `YYYY`, `MM` (01–12), `Mon` (abbreviated month name, three letters in English) – https://www.postgresql.org/docs/18/functions-formatting.html (checked 15.12.2026).
3. PostgreSQL 18 Documentation, 9.18. Conditional Expressions: `CASE`, where conditions are checked in order up to the first true one and the result is `NULL` without `ELSE`; `COALESCE`, the first value that is not `NULL`, often used to substitute a value when data are retrieved for display – https://www.postgresql.org/docs/18/functions-conditional.html (checked 15.12.2026).
4. PostgreSQL 18 Documentation, 9.4. String Functions and Operators: `||`, `initcap`, `length` (number of characters), `lower`, `upper`, `concat` (`NULL` arguments are ignored) – https://www.postgresql.org/docs/18/functions-string.html (checked 15.12.2026).
5. PostgreSQL 18 Documentation, 7.5. Sorting Rows (`ORDER BY`): by default `NULL` comes last when sorting in ascending order – https://www.postgresql.org/docs/18/queries-order.html (checked 15.12.2026).
6. PostgreSQL 18 Documentation, Appendix A. PostgreSQL Error Codes: `42601` syntax_error, `42883` undefined_function, `42804` datatype_mismatch – https://www.postgresql.org/docs/18/errcodes-appendix.html (checked 15.12.2026).
7. The book's data sheet, `data/README.md` – https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md. Data: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» All the numbers in the lesson are answers to queries to the table `calls_112` on 15.12.2026.
