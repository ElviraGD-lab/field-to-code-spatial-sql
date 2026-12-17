---
title: "Lesson 3.1. Filtering in more detail"
---

In lesson 2.2 we learnt to pick rows with `WHERE` and a single `=` sign, and to join two conditions with `AND`. But real questions about data are broader: this or that will do, we need a range of dates, a name must contain a word, there is no value at all. Today we go through four tools for such questions: `OR` and `IN`, `BETWEEN`, `LIKE` and `ILIKE`. And one quiet trap: why we cannot compare with an empty value, `NULL`, using `=`.

We work with our clean table `calls_112` from lesson 2.3.


## Warm-up

We answer ourselves, without hints; the answers are at the end of the lesson.

**1.** How many rows of the clean table `calls_112` does `WHERE locality IS NULL` return, and why did the same question give 0 in the raw table?

:::{dropdown} Answer
9,533. In the raw table the gaps were an empty text `''`, and when we copied the rows into the clean table `NULLIF(localidad, '')` turned them into a real `NULL`.
:::

**2.** Why did we need the function `to_date()`?

:::{dropdown} Answer
In the raw table the date is text, and the server compares it letter by letter: the day comes first, so `min` and `max` gave the wrong days. `to_date()` turns the text into a real date by the pattern `'DD/MM/YYYY'`.
:::

**3.** The server answered with the error `23514`. What does it mean, and did the row get into the table?

:::{dropdown} Answer
A `CHECK` rule was broken: codes starting with `23` are data rule violations. The row did not get into the table, neither whole nor in part.
:::

**4.** Can we rely on the order of the rows in an answer without `ORDER BY`?

:::{dropdown} Answer
No. Without `ORDER BY` the server hands rows back in whatever order suits it, and that order can change.
:::

## A new sheet

In **Connections** we select **pajares**, then **SQL ▾ → New SQL script**. We write all the notes of the lesson on this sheet, each on a new line, as in earlier lessons.

## "Or": `OR`

We are interested in power lines. The table has two types of record about them: `Caída de tendido eléctrico o poste` (fallen wire or pole) and `Árbol o rama sobre tendido eléctrico` (tree or branch on the wires). How many rows and incidents of these two types are there in all?

We cannot ask this with `AND`: `AND` requires both conditions to be true **at the same time**, and a row has only one type. We need **at least one** of the options to be true. This is what `OR` is for:

```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE incident_type = 'Caída de tendido eléctrico o poste'
   OR incident_type = 'Árbol o rama sobre tendido eléctrico';
```

The server goes through the table row by row and asks two questions about each. If the answer to at least one is "yes", the row passes:

| Type in the row | First condition | Second condition | `OR` |
|---|---|---|---|
| `Caída de tendido eléctrico o poste` | yes | no | **yes** |
| `Árbol o rama sobre tendido eléctrico` | no | yes | **yes** |
| `Caída de árbol` | no | no | no |

Here is the full table for `OR` and, for comparison, for `AND`:

| First | Second | `AND` | `OR` |
|---|---|---|---|
| yes | yes | yes | yes |
| yes | no | no | yes |
| no | yes | no | yes |
| no | no | no | no |

`AND` is strict: it lets a row through only if the answer is "yes" both times. `OR` is generous: it holds a row back only if the answer is "no" both times.

Before running it, we estimate. The answer is certainly less than the 32,847 rows of the whole table: it has many other types, for example trees falling on roads. `⌘↩`:

![Fig. 1. The note with OR (1) and the answer: 4,888 rows and 5,037 incidents (2).](../../images/ch03/03-01-01-or.png)

**4,888 rows, 5,037 incidents** from 2012 to 2026. There are more incidents than rows: as we learnt in lesson 2.2, one row can stand for several cases in one day.

We split the note over four lines and put `OR` at the start of a line, under `WHERE`. The server does not care where the line breaks are: it reads the note up to the semicolon. The line breaks are for people, so that each condition stands on its own line.

## Shorter: `IN`

When one and the same field is compared with several values, `OR` makes the note longer: we have to repeat `incident_type =` each time. For such cases there is `IN`, which checks whether a value is in a list:

```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE incident_type IN ('Caída de tendido eléctrico o poste',
                        'Árbol o rama sobre tendido eléctrico');
```

`incident_type IN (…)` means "the type is in this list". The values in brackets are separated by commas, each in single quotes. The PostgreSQL documentation says directly that `IN` is a short way of writing a chain of `=` and `OR` [1]. So the answer must match the previous one exactly.

![Fig. 2. The same task with IN (1); the same answer: 4,888 and 5,037 (2).](../../images/ch03/03-01-02-in.png)

It matches. Two notes of different form ask the server one and the same question. The list can hold five values or twenty, and then `IN` is much easier both to read and to check.

## The trap: `AND` together with `OR`

We narrow the question to the municipality of Lena, where Puerto de Pajares lies. We need the rows where the municipality is Lena **and** the type is one of the two. The most natural thing is to add the condition with `AND`:

```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_type = 'Caída de tendido eléctrico o poste'
   OR incident_type = 'Árbol o rama sobre tendido eléctrico';
```

**Prediction.** We estimate. Asturias has 78 municipalities, and Lena is one of them. Across all of Asturias there were 4,888 rows about lines. So Lena should have noticeably fewer: tens, perhaps a hundred or two. `⌘↩`:

![Fig. 3. The note without brackets (1) and the answer: 544 rows and 553 incidents (2).](../../images/ch03/03-01-03-and-or-trap.png)

**544 rows.** Suspiciously many for one municipality. The server gave no error: the note is grammatically correct. The question is **how** the server read it.

`AND` and `OR` have different strength. `AND` binds more tightly, and the server applies it first, just as in arithmetic multiplication is done before addition [2]. We recall: 2 × 3 + 4 = 10, not 14, because first comes 2 × 3, and then + 4. It is the same here. The server read our note like this:

```text
(municipality = 'Lena' AND incident_type = 'Caída de tendido eléctrico o poste')
OR
incident_type = 'Árbol o rama sobre tendido eléctrico'
```

That is, "line breaks in Lena **or** trees on the wires anywhere in Asturias". We check with two rows:

| Row | Lena and a break? | Tree on the wires? | `OR` |
|---|---|---|---|
| Lena, `Caída de tendido eléctrico o poste` | yes | no | yes |
| Gijón, `Árbol o rama sobre tendido eléctrico` | no | yes | **yes** |

The row from Gijón passed, although we asked for Lena. The server did not do what we meant; it did what we wrote.

We fix it with brackets. As in arithmetic, brackets say "this first":

```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Lena'
  AND (incident_type = 'Caída de tendido eléctrico o poste'
    OR incident_type = 'Árbol o rama sobre tendido eléctrico');
```

Now the server first decides whether the type fits, and then requires it to be Lena.

![Fig. 4. The note with brackets (1) and the answer: 63 rows and 65 incidents (2).](../../images/ch03/03-01-04-parentheses.png)

**63 rows and 65 incidents.** This looks right: tens, as we estimated. We noticed the trap only because we estimated the answer in advance. Without the estimate, 544 would have looked like an ordinary number.

The order of strength of the logical words is: first `NOT`, then `AND`, then `OR` [2]. There is no need to memorise it. One rule is enough: **if a condition has both `AND` and `OR`, always use brackets**, even when it would come out right without them. Brackets cost nothing, and anyone reading the note sees at once what we meant.

With `IN` there is no trap: `municipality = 'Lena' AND incident_type IN (…)` is read correctly, because the whole list is enclosed in its own brackets.

## A range: `BETWEEN`

We go back to the snowfall from the prologue: the end of October 2018. We take the three days around 28 October and ask how many records there were from the 27th to the 29th inclusive. For a range there is `BETWEEN … AND …`:

```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE incident_date BETWEEN '2018-10-27' AND '2018-10-29';
```

- `BETWEEN '2018-10-27' AND '2018-10-29'` means "not before the 27th and not after the 29th". Both ends are **included** in the range [3].
- It is the same as `incident_date >= '2018-10-27' AND incident_date <= '2018-10-29'`, only shorter [3]. Here `>=` means "greater than or equal to", and `<=` "less than or equal to".
- We write dates as year-month-day: this way the server understands them without help, as we saw in lesson 2.3.
- The word `AND` here is part of `BETWEEN`, not the logical "and". It only separates the start of the range from its end.

`BETWEEN` works correctly because `incident_date` is stored as a date. If we asked the raw table this way, where the date is text, the server would compare letter by letter, and the range would catch quite different days. This is the very trouble we looked at in lesson 2.3.

We estimate. In lesson 2.2 we learnt that the table has 227 rows for 28 October alone. So for three days there will be more than 227 rows.

![Fig. 5. The note with BETWEEN (1) and the answer: 324 rows and 361 incidents (2).](../../images/ch03/03-01-05-between.png)

**324 rows and 361 incidents in three days.** Of the 324 rows, 227 fall on one day, 28 October: most of the calls came on that day.

## Part of a text: `LIKE`

Now we find Pajares itself. The name of the locality is in `locality`. We are not sure exactly how it is written: just `PAJARES`, or, for example, with a note in brackets, as some localities in this table have. So we look not for an exact match but for **part of the text**. This is what `LIKE` is for, with a pattern:

```sql
SELECT incident_date, municipality, locality, incident_type, incidents
FROM calls_112
WHERE locality LIKE '%PAJARES%'
ORDER BY incident_date;
```

The pattern has two special characters [4]:

- `%` means "any characters, any number of them, including none";
- `_` means "exactly one character, any".

The pattern is always compared with the whole text [4]. So `'%PAJARES%'` means: "first anything, then `PAJARES`, then anything". In other words, the word can be anywhere. Examples:

| Value | `LIKE '%PAJARES%'` | `LIKE 'PAJ%'` | `LIKE 'PAJARES'` |
|---|---|---|---|
| `PAJARES` | yes | yes | yes |
| `CAMPOMANES` | no | no | no |

The last column shows that `LIKE` without `%` and `_` looks only for an exact match, like `=`.

This time we ask not for a count but for the rows themselves, and we put them in date order with `ORDER BY` from lesson 2.2.

![Fig. 6. The note with LIKE (1); PAJARES in every row of the locality column (2); 13 rows arrived (3).](../../images/ch03/03-01-06-like-pajares.png)

**13 rows**, all in Lena, and the name is written the same way everywhere: `PAJARES`. The screen shows 11 rows; the other two come into view with scrolling. DBeaver gives the number 13 in the bottom line.

What these rows show. Trees on the road come up most often. There are three records of `Falta de suministro eléctrico`, a loss of power, and one of them, on 3 November 2019, has two incidents. In lesson 2.2 the same day held the row with the largest number of incidents in the whole table: Gijón, 19 "Caída de árbol" incidents. For a fallen wire or pole in Pajares itself there is one record, on 5 November 2025.

## Letter case: `ILIKE`

For `LIKE`, a capital and a small letter are different characters. We check this by writing the name in small letters:

```sql
SELECT count(*) AS n_rows FROM calls_112 WHERE locality LIKE '%pajares%';
```

![Fig. 7. LIKE with small letters (1): 0 rows (2).](../../images/ch03/03-01-07-like-lower.png)

**0 rows.** This is not an error but an honest answer to our question: there are no rows with `pajares` written in small letters. A quiet trap of the same kind as in lesson 2.2: the answer looks plausible, and if we did not know how the data are written, we might decide that nothing ever happened in Pajares.

PostgreSQL has `ILIKE`: the same as `LIKE`, but without the difference between capital and small letters [4]:

```sql
SELECT count(*) AS n_rows FROM calls_112 WHERE locality ILIKE '%pajares%';
```

![Fig. 8. The note with ILIKE (1): 13 rows (2); a DBeaver hint about the answer column (3).](../../images/ch03/03-01-08-ilike.png)

**13 rows**, the same as with `LIKE '%PAJARES%'`.

If we hold the mouse over the answer column, DBeaver shows a hint:

- **`Column: n_rows int8`** is the type of the answer column: `int8`, an 8-byte whole number. `count()` always returns such a large integer, in case of very large tables.
- **`Read-only: No corresponding table column`** means the table has no such column. The server calculated the number 13 rather than taking it from the table, so it cannot be edited in the cell.

`ILIKE` is a convenience of PostgreSQL in particular; it is not in the SQL standard [4]. In other databases, to search without regard to case, the text is first brought to one case. We will see how this is done in lesson 3.2.


## One name, many places

We found Pajares with a single condition on `locality`, and all 13 rows turned out to be in Lena. But we are not always so lucky. Locality names in Asturias repeat: villages with the same name exist in different municipalities. We ask in how many municipalities there is a locality `VILLANUEVA`:

```sql
SELECT count(DISTINCT municipality) AS n_municipalities
FROM calls_112
WHERE locality = 'VILLANUEVA';
```

`count(DISTINCT municipality)` counts the different municipalities among the selected rows.

**Prediction.** One municipality, a few or many?

**14 municipalities.** Behind the single name `VILLANUEVA` there are 14 different villages in different parts of Asturias. The note `WHERE locality = 'VILLANUEVA'` would add them up together, and neither the server nor DBeaver would warn us.

So in the 112 table a place is given not by a name but by a **pair**: the municipality and the locality. The right way to ask about Pajares is this:

```sql
SELECT count(*) AS n_rows
FROM calls_112
WHERE municipality = 'Lena' AND locality = 'PAJARES';
```

The answer is the same, 13 rows: the table has only one Pajares. But the note with two conditions is right for any locality, and the one with a single condition only while the name does not repeat. How to build a table where a place is always given by two columns together we will see when we talk about the keys of a table.

## Why `= NULL` does not work

In lesson 2.3 we turned the empty localities into a real `NULL`, "the value is unknown". There are 9,533 such rows. We try to find them with an ordinary `=` comparison. But first we work out how the server compares with `NULL` at all.

Imagine we are asked: "Is the locality in this row equal to PAJARES?" And the row says "unknown". The honest answer is neither "yes" nor "no" but "I don't know". Perhaps it was Pajares and it was just not recorded. Or perhaps not.

The server reasons the same way. A comparison with `NULL` using `=` gives neither "yes" nor "no" but **a third answer, "unknown"**, and that is `NULL` too [3]. Even `NULL = NULL` is "unknown": two unknown values may be the same, or may not.

For the question "is the value unknown?" there is a special test, `IS NULL`, which we know from lesson 2.2. It does not compare two values; it asks about the value itself, and its answer is always definite: "yes" or "no" [3].

We ask the server directly, without a table:

```sql
SELECT NULL = NULL AS null_equals_null,
       'PAJARES' = NULL AS text_equals_null,
       NULL IS NULL AS null_is_null;
```

![Fig. 9. Three questions (1); boolean icons on the columns (2); the answers: [NULL], [NULL] and [v] (3).](../../images/ch03/03-01-09-null-compare.png)

| Column | Question | Answer |
|---|---|---|
| `null_equals_null` | is unknown equal to unknown? | `[NULL]`, unknown |
| `text_equals_null` | is PAJARES equal to unknown? | `[NULL]`, unknown |
| `null_is_null` | is this value unknown? | `[v]`, yes |

`[v]` is how DBeaver shows **true**, "yes": a tick in brackets.

We look at the icons by the column names: a small box with a tick. This is the **boolean** type, "yes/no", just as `A-Z` means text and `123` a number. The first two columns are boolean too: the server understands that `=` asks a "yes or no" question. But it cannot answer it, and honestly writes "unknown".

So to a "yes or no" question the server has three possible answers: yes, no and unknown. And `WHERE` keeps in the answer only the rows for which the condition gave "yes". Rows with "no" and rows with "unknown" are dropped in the same way [5]:

| The condition's answer for a row | Does it get into the result? |
|---|---|
| yes | yes |
| no | no |
| unknown | **no** |

Now we count the rows of the table in three ways. We write three notes and run them one at a time: cursor on the line, `⌘↩`.

```sql
SELECT count(*) AS n_rows FROM calls_112 WHERE locality = NULL;
SELECT count(*) AS n_rows FROM calls_112 WHERE locality IS NULL;
SELECT count(*) AS n_rows FROM calls_112 WHERE locality IS NOT NULL;
```

The new thing here is `IS NOT NULL`: "the value is known", that is, the locality is recorded. `NOT` turns the question round.

We go through two rows the way the server does. We take the row of 5 November 2025 from Pajares and any row where the locality is not recorded:

| Condition | Row with `PAJARES` | Row with `NULL` |
|---|---|---|
| `locality = NULL` | unknown → not taken | unknown → not taken |
| `locality IS NULL` | no → not taken | **yes → taken** |
| `locality IS NOT NULL` | **yes → taken** | no → not taken |

`= NULL` will not take a single row. But `IS NULL` and `IS NOT NULL` split the table into two parts with nothing left over: every row goes into exactly one.

We estimate from lesson 2.3: the table has 32,847 rows in all, and 9,533 of them have no locality recorded. So the first note should return 0, the second 9,533, and the third all the other rows.

![Fig. 10. Three notes (1); the answer to the third: 23,314 (2); en, DBeaver's English settings (3).](../../images/ch03/03-01-10-is-not-null.png)

The answers are **0**, **9,533** and **23,314**. We check: 9,533 + 23,314 = 32,847, exactly all the rows of the table. `IS NULL` and `IS NOT NULL` really do split the table with nothing left over, and `= NULL` found none of the 9,533 rows we were looking for.

One more detail in the figure: the number is shown as `23,314`. The comma here is not a decimal comma. DBeaver works with English settings (the status bar at the bottom says `en`), and in English a comma separates thousands. In many countries, Spain among them, a comma separates the fractional part, so such numbers are easy to misread. This English edition also uses the comma for thousands: 23,314 means twenty-three thousand three hundred and fourteen.

## We save the sheet

We save the sheet (`⌘S`) and rename it, as in earlier lessons: right-click the sheet tab → **Rename File** → `03_01_filters.sql`.

![Fig. 11. The sheet saved under the name 03_01_filters (1).](../../images/ch03/03-01-11-saved.png)


## Spot the error

All four notes ran without an error, but the answer is not the right one. Let us find why.

**5.** Question: "how many rows are there from 27 to 29 October 2018?". The raw table answered 2530, although the clean table has 324 rows for those days.

```sql
SELECT count(*) FROM calls_112_raw WHERE fecha BETWEEN '27/10/2018' AND '29/10/2018';
```

:::{dropdown} Answer
In the raw table `fecha` is text, and `BETWEEN` compares it letter by letter: any text that falls alphabetically between `27/10/2018` and `29/10/2018` gets in, for example `28/03/2015` (`28` lies between `27` and `29`). We ask for date ranges only from the clean table:

```sql
SELECT count(*) FROM calls_112 WHERE incident_date BETWEEN '2018-10-27' AND '2018-10-29';
```

324 rows.
:::

**6.** Question: "how many rows have a locality recorded and are not Pajares?". The answer is 0.

```sql
SELECT count(*) FROM calls_112 WHERE locality NOT IN ('PAJARES', NULL);
```

:::{dropdown} Answer
The `NOT IN` list contains `NULL`. For each row the server checks "not equal to `PAJARES` and not equal to `NULL`", and a comparison with `NULL` gives "unknown". "Unknown" does not pass `WHERE`, so no row passes. We do not put `NULL` into the list, and we drop the empty values separately:

```sql
SELECT count(*) FROM calls_112 WHERE locality IS NOT NULL AND locality <> 'PAJARES';
```
:::

**7.** Question: "how many calls were there in the village of Villanueva?". The answer is 101 rows.

```sql
SELECT count(*), sum(incidents) FROM calls_112 WHERE locality = 'VILLANUEVA';
```

:::{dropdown} Answer
The table has the name `VILLANUEVA` 14 times, in 14 different municipalities. The note added up the calls of all fourteen villages. A place is given by the pair "municipality + locality"; for example, for Villanueva in the municipality of Llanes:

```sql
SELECT count(*), sum(incidents)
FROM calls_112
WHERE municipality = 'Llanes' AND locality = 'VILLANUEVA';
```

22 rows and 22 incidents. First we find out which Villanueva we need, and only then do we count.
:::

**8.** The same question as in the lesson: three days around the snowfall. The answer is 0.

```sql
SELECT count(*) FROM calls_112 WHERE incident_date BETWEEN '2018-10-29' AND '2018-10-27';
```

:::{dropdown} Answer
The ends of the range are the wrong way round. `BETWEEN a AND b` means "not less than `a` and not more than `b`", and there are no dates that are not earlier than the 29th and not later than the 27th. The smaller value goes first: `BETWEEN '2018-10-27' AND '2018-10-29'`.
:::

## Practice

**9.** How many rows and incidents of "Falta de suministro eléctrico" (power cut) does Lena have over all the years?

:::{dropdown} Answer
```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_type = 'Falta de suministro eléctrico';
```

26 rows and 27 incidents.
:::

**10.** How many rows and incidents does Lena have from 1 to 5 November 2019, both days included?

:::{dropdown} Answer
```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2019-11-01' AND '2019-11-05';
```

2 rows and 3 incidents.
:::

**11.** How many different localities of Lena start with the word `SAN` followed by a space?

:::{dropdown} Answer
```sql
SELECT count(DISTINCT locality)
FROM calls_112
WHERE municipality = 'Lena' AND locality LIKE 'SAN %';
```

4 localities. The space in the pattern matters: without it, `'SAN%'` would also find names where `SAN` is the start of a word, like `SANTA …`.
:::

**12.** How many different incident types contain the word "árbol" if we do not tell capitals from small letters? And if we do?

:::{dropdown} Answer
```sql
SELECT count(DISTINCT incident_type) FROM calls_112 WHERE incident_type ILIKE '%árbol%';
SELECT count(DISTINCT incident_type) FROM calls_112 WHERE incident_type LIKE '%árbol%';
```

With `ILIKE`, 3 types: "Caída de árbol", "Árbol o rama sobre vía o vehículo" and "Árbol o rama sobre tendido eléctrico". With `LIKE`, 1: in the other two types the word starts with a capital `Á`.
:::

**13.** What does the pattern `LIKE 'P_JARES'` find, and how many rows does it return?

:::{dropdown} Answer
```sql
SELECT count(*) FROM calls_112 WHERE locality LIKE 'P_JARES';
```

`_` is exactly one character of any kind, so the pattern finds `PAJARES`, and would also find `POJARES` or `PUJARES` if they existed. The table has none: 13 rows, the same as for Pajares.
:::

**14.** How many rows of Lena in 2018 have no locality recorded?

:::{dropdown} Answer
```sql
SELECT count(*)
FROM calls_112
WHERE municipality = 'Lena'
  AND locality IS NULL
  AND incident_date BETWEEN '2018-01-01' AND '2018-12-31';
```

26 rows.
:::

**15.** How many rows and incidents about power lines (the two types from the lesson) are there in two municipalities together, Lena and Mieres? We write the note without the `AND` and `OR` trap.

:::{dropdown} Answer
```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality IN ('Lena', 'Mieres')
  AND incident_type IN ('Caída de tendido eléctrico o poste',
                        'Árbol o rama sobre tendido eléctrico');
```

190 rows and 196 incidents. `IN` keeps each list in its own brackets, so there is no trap.
:::

**16.** The condition `NOT (incidents > 1)`: which rows does it keep, and how many are there?

:::{dropdown} Answer
```sql
SELECT count(*) FROM calls_112 WHERE NOT (incidents > 1);
```

The rows with exactly one incident: `NOT` turns "more than one" into "not more than one", and a row with zero incidents is forbidden by the table's rule. There are 30,768 such rows, the same that `WHERE incidents = 1` returns.
:::

## Explain it in your own words

**17.** Why do we always put brackets in a note that has both `AND` and `OR`, even when we are sure of the order?

:::{dropdown} Answer
`AND` binds more strongly than `OR`, and the server applies it first. Without brackets a note often means something other than what we had in mind, and the server gives no warning. Brackets make the order clear for the server and for whoever reads the note later.
:::

**18.** Why does `= NULL` not find empty values, while `IS NULL` does?

:::{dropdown} Answer
A comparison with something unknown gives "unknown", and `WHERE` only lets through rows whose answer is "yes". `IS NULL` does not compare two values; it asks about the value itself, "is it known?", and that question always has the answer "yes" or "no".
:::

## What we understood

`OR` lets a row through if at least one condition is true; `AND` only if both are. `IN (…)` is a short way of writing a chain of `=` and `OR` for one column. `AND` binds more tightly than `OR` and is applied first, like multiplication before addition; so when a condition has both `AND` and `OR`, we use brackets. `BETWEEN … AND …` sets a range, and both ends are included in it; for dates this works correctly only if the column stores dates. `LIKE` searches by a pattern: `%` is any characters in any number, `_` is one character; `LIKE` tells capital and small letters apart, `ILIKE` does not. A comparison with `NULL` using `=` gives "unknown", and `WHERE` drops such rows just as it drops rows with "no". We find an empty value only with `IS NULL` and `IS NOT NULL`.

## Programmer's tricks

Before every run we estimate the answer: more or less than the previous number, tens or thousands. We caught the `AND` and `OR` trap only because we expected tens and got 544. The server does not know what we meant; only we know.

When a condition has both `AND` and `OR`, we always use brackets, even if it would come out right without them. A month later neither we nor a colleague will remember which word is stronger.

We never compare with `NULL` using `=` or `<>`, only `IS NULL` and `IS NOT NULL`. The server will not warn us: it silently returns zero, and that zero looks like an honest answer.

Before searching by text, we look at how it is written: in capitals, in small letters, with accents. In our table localities are written in capitals, municipalities with a capital first letter, and the incident types have accented letters: `Árbol`, `Caída`. `'Arbol o rama sobre tendido eléctrico'` without the accent finds nothing.

To check how many rows have been left out, it is handy to split the table into parts with nothing left over, as we did with `IS NULL` and `IS NOT NULL`. If the parts do not add up to the whole table, there is an error in the condition.

## Worth knowing

The `= NULL` error is so common that PostgreSQL has a special setting for it, `transform_null_equals`. If it is switched on, the server replaces `x = NULL` with `x IS NULL` by itself [6]. It is off by default, because by the SQL standard `x = NULL` always gives "unknown". So why was it added? The documentation gives the reason: filtered forms in Microsoft Access generate queries with `= NULL`, and people who work with the database through Access may need the setting [6]. The same page says it is no cure for bad code: the setting only changes the exact form `= NULL`, and other comparisons, for example with `IN`, stay as they were [6]. We do not switch it on; we write the query correctly.

## Possible errors

**Lena came out with suspiciously many rows.** The condition has `AND` and `OR` without brackets. We put brackets round the part with `OR`.

**`syntax error at end of input`, code `42601`.** A bracket is not closed: the server read the note to the end and did not find its pair [7]. We count the opening and closing brackets.

**`unterminated quoted string`, the same code `42601`.** A quote is not closed: a value has one single quote instead of two [7].

**`BETWEEN` returned 0 rows, although there are data for those days.** The ends are swapped: `BETWEEN '2018-10-29' AND '2018-10-27'`. The smaller value comes first, then the larger.

**`LIKE` returned 0, although the value is certainly there.** We check the letter case (or write `ILIKE`) and the `%` characters: without them `LIKE` looks for an exact match.

**A search by incident type found nothing.** The value is not written character for character: an accent is missing, there is an extra space, a different first letter. The safest way is to copy the value from the server's answer.

**`= NULL` or `<> NULL` returned 0.** That is as it should be: a comparison with `NULL` always gives "unknown" [3]. We write `IS NULL` or `IS NOT NULL`.

## Three questions

**19. Why did the first note about Lena return 544 rows, when we expected tens?**

:::{dropdown} Answer
`AND` binds more tightly than `OR`. The server read the condition as "(Lena and a line break) or a tree on the wires anywhere", so trees on the wires from all of Asturias got into the answer. Brackets round the part with `OR` fix the meaning: 63 rows.
:::

**20. What is the difference between `locality LIKE '%PAJARES%'` and `locality LIKE 'PAJARES'`?**

:::{dropdown} Answer
The first pattern finds `PAJARES` anywhere in the text: any characters may stand before and after the word. The second pattern, without `%`, matches only text that is exactly `PAJARES`, so it works like `=`. In our table both return the same 13 rows, because the name is only ever written this way. But if somewhere it said, for example, `PAJARES (LOS)`, only the first pattern would find it.
:::

**21. Why did `WHERE locality = NULL` return 0 rows, but `WHERE locality IS NULL` 9,533?**

:::{dropdown} Answer
A comparison with `NULL` using `=` gives "unknown" for every row, and `WHERE` drops such rows just as it drops rows whose answer is "no". `IS NULL` asks whether the value itself is unknown, and for the 9,533 rows with no locality it answers "yes".
:::

## Exercise

**22.** We work out what the 544 rows of the trap were made of. We said the server read the condition as two parts joined by `OR`. We count each part separately: how many rows and incidents of "fallen wire or pole" there are in Lena, and how many rows and incidents of "tree or branch on the wires" there are in all of Asturias. Does the sum match 544 and 553?

:::{dropdown} Answer
The notes:

```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_type = 'Caída de tendido eléctrico o poste';

SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE incident_type = 'Árbol o rama sobre tendido eléctrico';
```

The first returns 54 rows and 55 incidents, the second 490 rows and 498 incidents. 54 + 490 = 544 rows, 55 + 498 = 553 incidents: exactly the answer of the note without brackets. The parts do not overlap: a row has only one type, so the sums add up without counting anything twice. Of the 544 rows, only 54 belong to Lena; the other 490 came from all of Asturias.
:::

## Sources

1. PostgreSQL 18 Documentation, 9.25. Row and Array Comparisons, `IN`: a shorthand for `expression = value1 OR expression = value2 OR …` – https://www.postgresql.org/docs/18/functions-comparisons.html (checked 15.12.2026).
2. PostgreSQL 18 Documentation, 4.1.6. Operator Precedence, Table 4.2: `NOT`, then `AND`, then `OR` – https://www.postgresql.org/docs/18/sql-syntax-lexical.html (checked 15.12.2026).
3. PostgreSQL 18 Documentation, 9.2. Comparison Functions and Operators: `BETWEEN` includes both ends and equals `a >= x AND a <= y`; ordinary comparison operators give `NULL` if one of the values is `NULL` (`7 = NULL` and `7 <> NULL`); `IS NULL`, `IS NOT NULL` – https://www.postgresql.org/docs/18/functions-comparison.html (checked 15.12.2026).
4. PostgreSQL 18 Documentation, 9.7.1. `LIKE`: `%` and `_`; the pattern is compared with the whole string; `ILIKE` ignores case and is not in the SQL standard – https://www.postgresql.org/docs/18/functions-matching.html (checked 15.12.2026).
5. PostgreSQL 18 Documentation, 7.2.2. The `WHERE` Clause: a row is kept if the condition is true; if it is false or `NULL`, the row is dropped – https://www.postgresql.org/docs/18/queries-table-expressions.html (checked 15.12.2026).
6. PostgreSQL 18 Documentation, 19.13.2. Platform and Client Compatibility, `transform_null_equals`: `off` by default; Microsoft Access – https://www.postgresql.org/docs/18/runtime-config-compatible.html (checked 15.12.2026).
7. PostgreSQL 18 Documentation, Appendix A. PostgreSQL Error Codes: `42601` syntax_error – https://www.postgresql.org/docs/18/errcodes-appendix.html (checked 15.12.2026).
8. The book's data sheet, `data/README.md` – https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md. Data: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» All the numbers in the lesson are answers to queries to the table `calls_112` on 15.12.2026.
