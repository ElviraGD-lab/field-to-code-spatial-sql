---
title: "Lesson 3.1. Filtering in more detail"
---

Real questions about data are broader than one condition with an `=` sign: this or that will do, we need a range of dates, a name must contain a word, there is no value at all. Today we go through four tools for such questions: `OR` and `IN`, `BETWEEN`, `LIKE` and `ILIKE`. And one quiet trap: why we cannot compare with an empty value, `NULL`, using `=`.

## What we already know

**What we already have.** The database `pajares` holds our clean table `calls_112`: 32,847 rows and 35,461 incidents. It has five columns with English names: `incident_date` is a real date (type `date`), `municipality` the municipality, `locality` the locality, `incident_type` the incident type, and `incidents` the number of incidents in the row. Where no locality is recorded there is `NULL`, "there is no value"; there are 9,533 such rows. We can pick rows with `WHERE` and a condition with an `=` sign, and join two conditions with `AND` when both must be true. We can put rows in order (`ORDER BY`), take the first ones (`LIMIT`), count rows (`count(*)`) and add up (`sum()`).

**What we cannot do yet.** Real questions are broader: "Lena **or** Mieres", "any of three types", "the days **from** 27 **to** 29 October", "a name that **contains** a word". A single `=` and `AND` cannot ask this.

**What we do today.** We learn to write such conditions and see why the empty value `NULL` cannot be found with `=`.

## A new sheet

In **Connections** we select **pajares**, then **SQL ▾ → New SQL script**. We write all the notes of the lesson on this sheet, each on a new line.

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

**4,888 rows, 5,037 incidents** from 2012 to 2026. There are more incidents than rows: one row can stand for several cases in one day.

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

We take the heavy snowfall in Asturias at the end of October 2018. We take the three days around 28 October and ask how many records there were from the 27th to the 29th inclusive. For a range there is `BETWEEN … AND …`:

```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE incident_date BETWEEN '2018-10-27' AND '2018-10-29';
```

- `BETWEEN '2018-10-27' AND '2018-10-29'` means "not before the 27th and not after the 29th". Both ends are **included** in the range [3].
- It is the same as `incident_date >= '2018-10-27' AND incident_date <= '2018-10-29'`, only shorter [3]. Here `>=` means "greater than or equal to", and `<=` "less than or equal to".
- We write dates as year-month-day: this way the server understands them without help.
- The word `AND` here is part of `BETWEEN`, not the logical "and". It only separates the start of the range from its end.

`BETWEEN` works correctly because `incident_date` is stored as a date. If we asked the raw table this way, where the date is text, the server would compare letter by letter, and the range would catch quite different days. For example, for the server the text `28/03/2015` lies "between" `27/10/2018` and `29/10/2018`: it compares the first characters, `28` falls between `27` and `29`, and the year at the end of the string hardly takes part. So we ask about date ranges only in a table where the date is stored as a date.

We estimate. The table has 227 rows for 28 October alone. So for three days there will be more than 227 rows.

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

This time we ask not for a count but for the rows themselves, and we put them in date order with `ORDER BY`: the rows will go from the earliest date to the latest.

![Fig. 6. The note with LIKE (1); PAJARES in every row of the locality column (2); 13 rows arrived (3).](../../images/ch03/03-01-06-like-pajares.png)

**13 rows**, all in Lena, and the name is written the same way everywhere: `PAJARES`. The screen shows 11 rows; the other two come into view with scrolling. DBeaver gives the number 13 in the bottom line.

What these rows show. Trees on the road come up most often. There are three records of `Falta de suministro eléctrico`, a loss of power, and one of them, on 3 November 2019, has two incidents. The same day holds the row with the largest number of incidents in the whole table: Gijón, 19 "Caída de árbol" incidents. For a fallen wire or pole in Pajares itself there is one record, on 5 November 2025.

## Letter case: `ILIKE`

For `LIKE`, a capital and a small letter are different characters. We check this by writing the name in small letters:

```sql
SELECT count(*) AS n_rows FROM calls_112 WHERE locality LIKE '%pajares%';
```

![Fig. 7. LIKE with small letters (1): 0 rows (2).](../../images/ch03/03-01-07-like-lower.png)

**0 rows.** This is not an error but an honest answer to our question: there are no rows with `pajares` written in small letters. It is a quiet trap of the same kind as the empty string in the raw table: there `IS NULL` honestly answered 0, because the empty cells held a text of zero letters, not `NULL`. The server is not wrong: it honestly answers the question we wrote, not the one we meant. The answer looks plausible, and if we did not know how the data are written, we might decide that nothing ever happened in Pajares.

PostgreSQL has `ILIKE`: the same as `LIKE`, but without the difference between capital and small letters [4]:

```sql
SELECT count(*) AS n_rows FROM calls_112 WHERE locality ILIKE '%pajares%';
```

![Fig. 8. The note with ILIKE (1): 13 rows (2); a DBeaver hint about the answer column (3).](../../images/ch03/03-01-08-ilike.png)

**13 rows**, the same as with `LIKE '%PAJARES%'`.

If we hold the mouse over the answer column, DBeaver shows a hint:

- **`Column: n_rows int8`** is the type of the answer column: `int8`, an 8-byte whole number. `count()` always returns such a large integer, in case of very large tables.
- **`Read-only: No corresponding table column`** means the table has no such column. The server calculated the number 13 rather than taking it from the table, so it cannot be edited in the cell.

`ILIKE` is a convenience of PostgreSQL in particular; it is not in the SQL standard [4]. In other databases, to search without regard to case, the text is first brought to one case. We will see how this is done when we learn to work with text inside a note.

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

In the clean table the empty localities are a real `NULL`, "the value is unknown". There are 9,533 such rows. We try to find them with an ordinary `=` comparison. But first we work out how the server compares with `NULL` at all.

Imagine we are asked: "Is the locality in this row equal to PAJARES?" And the row says "unknown". The honest answer is neither "yes" nor "no" but "I don't know". Perhaps it was Pajares and it was just not recorded. Or perhaps not.

The server reasons the same way. A comparison with `NULL` using `=` gives neither "yes" nor "no" but **a third answer, "unknown"**, and that is `NULL` too [3]. Even `NULL = NULL` is "unknown": two unknown values may be the same, or may not.

For the question "is the value unknown?" there is a special test, `IS NULL`. It does not compare two values; it asks about the value itself, and its answer is always definite: "yes" or "no" [3].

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
```

`0`: not a single row.

```sql
SELECT count(*) AS n_rows FROM calls_112 WHERE locality IS NULL;
```

9,533 rows.

```sql
SELECT count(*) AS n_rows FROM calls_112 WHERE locality IS NOT NULL;
```

23,314 rows. The new thing here is `IS NOT NULL`: "the value is known", that is, the locality is recorded. `NOT` turns the question round.

We go through two rows the way the server does. We take the row of 5 November 2025 from Pajares and any row where the locality is not recorded:

| Condition | Row with `PAJARES` | Row with `NULL` |
|---|---|---|
| `locality = NULL` | unknown → not taken | unknown → not taken |
| `locality IS NULL` | no → not taken | **yes → taken** |
| `locality IS NOT NULL` | **yes → taken** | no → not taken |

`= NULL` will not take a single row. But `IS NULL` and `IS NOT NULL` split the table into two parts with nothing left over: every row goes into exactly one.

We estimate: the table has 32,847 rows in all, and 9,533 of them have no locality recorded. So the first note should return 0, the second 9,533, and the third all the other rows.

![Fig. 10. Three notes (1); the answer to the third: 23,314 (2); en, DBeaver's English settings (3).](../../images/ch03/03-01-10-is-not-null.png)

The answers are **0**, **9,533** and **23,314**. We check: 9,533 + 23,314 = 32,847, exactly all the rows of the table. `IS NULL` and `IS NOT NULL` really do split the table with nothing left over, and `= NULL` found none of the 9,533 rows we were looking for.

One more detail in the figure: the number is shown as `23,314`. The comma here is not a decimal comma. DBeaver works with English settings (the status bar at the bottom says `en`), and in English a comma separates thousands. In many countries, Spain among them, a comma separates the fractional part, so such numbers are easy to misread. This English edition also uses the comma for thousands: 23,314 means twenty-three thousand three hundred and fourteen.

## We save the sheet

We save the sheet (`⌘S`) and rename it: right-click the sheet tab → **Rename File** → `03_01_filters.sql`.

![Fig. 11. The sheet saved under the name 03_01_filters (1).](../../images/ch03/03-01-11-saved.png)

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

**`BETWEEN` on the raw table returns the wrong days.** In `calls_112_raw` the date is text, and `BETWEEN` compares it by its first characters: the range `'27/10/2018'`…`'29/10/2018'` also catches `28/03/2015`. We ask about date ranges only in the clean table `calls_112`.

**`NOT IN` returns 0 rows.** The `NOT IN` list contains `NULL`, for example `locality NOT IN ('PAJARES', NULL)`. For every row the server checks "not equal to `PAJARES` and not equal to `NULL`", but a comparison with `NULL` gives "unknown", and the row does not pass. We do not put `NULL` in the list: `locality NOT IN ('PAJARES')`. Rows without a locality will not pass this condition either, because for them the comparison gives the same "unknown". If we want them in the answer, we add them explicitly: `locality NOT IN ('PAJARES') OR locality IS NULL`.

## What we understood

`OR` lets a row through if at least one condition is true; `AND` only if both are. `IN (…)` is a short way of writing a chain of `=` and `OR` for one column. `AND` binds more tightly than `OR` and is applied first, like multiplication before addition; so when a condition has both `AND` and `OR`, we use brackets. `BETWEEN … AND …` sets a range, and both ends are included in it; for dates this works correctly only if the column stores dates. `LIKE` searches by a pattern: `%` is any characters in any number, `_` is one character; `LIKE` tells capital and small letters apart, `ILIKE` does not. A comparison with `NULL` using `=` gives "unknown", and `WHERE` drops such rows just as it drops rows with "no". We find an empty value only with `IS NULL` and `IS NOT NULL`. These conditions work in any SQL database and with any data: only the column names and the values change.

## Three questions

**1. Why did the first note about Lena return 544 rows, when we expected tens?**

:::{dropdown} Answer

`AND` binds more tightly than `OR`. The server read the condition as "(Lena and a line break) or a tree on the wires anywhere", so trees on the wires from all of Asturias got into the answer. Brackets round the part with `OR` fix the meaning: 63 rows.
:::

**2. What is the difference between `locality LIKE '%PAJARES%'` and `locality LIKE 'PAJARES'`?**

:::{dropdown} Answer

The first pattern finds `PAJARES` anywhere in the text: any characters may stand before and after the word. The second pattern, without `%`, matches only text that is exactly `PAJARES`, so it works like `=`. In our table both return the same 13 rows, because the name is only ever written this way. But if somewhere it said, for example, `PAJARES (LOS)`, only the first pattern would find it.
:::

**3. Why did `WHERE locality = NULL` return 0 rows, but `WHERE locality IS NULL` 9,533?**

:::{dropdown} Answer

A comparison with `NULL` using `=` gives "unknown" for every row, and `WHERE` drops such rows just as it drops rows whose answer is "no". `IS NULL` asks whether the value itself is unknown, and for the 9,533 rows with no locality it answers "yes".
:::

## Warm-up

The first five tasks go through the steps of the lesson in order with two neighbouring municipalities: Mieres and Aller.

**4. How many rows are there for Mieres or Aller? We write it with `OR`.**

:::{dropdown} Answer

```sql
SELECT count(*) FROM calls_112 WHERE municipality = 'Mieres' OR municipality = 'Aller';
```

1,377 rows. `OR` lets a row through if at least one condition is true.
:::

**5. We write the same thing more briefly, with `IN`. How many rows?**

:::{dropdown} Answer

```sql
SELECT count(*) FROM calls_112 WHERE municipality IN ('Mieres', 'Aller');
```

The same 1,377: `IN` is a short way of writing a chain of `=` and `OR` for one column.
:::

**6. How many rows are there for Mieres or Aller in 2019? What happens if we forget the brackets?**

:::{dropdown} Answer

```sql
SELECT count(*) FROM calls_112
WHERE (municipality = 'Mieres' OR municipality = 'Aller')
  AND incident_date BETWEEN '2019-01-01' AND '2019-12-31';
```

140 rows. Without brackets the answer is 1,110: `AND` is applied before `OR`, and the server reads the condition as "all the rows of Mieres for every year **or** Aller in 2019".
:::

**7. We look for the rows of Aller whose locality name contains the word `PUERTO`, without worrying about capital and small letters.**

:::{dropdown} Answer

```sql
SELECT * FROM calls_112 WHERE municipality = 'Aller' AND locality ILIKE '%puerto%';
```

One row: PUERTO SAN ISIDRO. `ILIKE` does not tell capital and small letters apart, and `%` means "any characters". With `LIKE '%puerto%'` the answer would be empty: in the data the names are in capitals.
:::

**8. How many rows of Mieres have no locality recorded? We check with `= NULL`, `IS NULL` and `IS NOT NULL`.**

:::{dropdown} Answer

```sql
SELECT count(*) FROM calls_112 WHERE municipality = 'Mieres' AND locality = NULL;
```

0 rows.

```sql
SELECT count(*) FROM calls_112 WHERE municipality = 'Mieres' AND locality IS NULL;
```

248 rows.

```sql
SELECT count(*) FROM calls_112 WHERE municipality = 'Mieres' AND locality IS NOT NULL;
```

0, 248 and 834. A comparison with `NULL` using `=` gives "unknown", and `WHERE` lets no row through. 248 + 834 = 1,082: exactly all the rows of Mieres.
:::

The last three tasks are on what we covered earlier and will need in all our future work.

**9. What does `to_date(fecha, 'DD/MM/YYYY')` do?**

:::{dropdown} Answer

It turns text into a date by a pattern: `DD` is the day, `MM` the month, `YYYY` the year. The text `28/10/2018` becomes the date 2018-10-28, and the server compares it as time.
:::

**10. What does `NULLIF(localidad, '')` do?**

:::{dropdown} Answer

If `localidad` equals the empty string `''`, it returns `NULL`; otherwise it returns the value itself. This way an empty string becomes a real "there is no value".
:::

**11. What do the rules `NOT NULL` and `CHECK (incidents > 0)` on the `incidents` column forbid?**

:::{dropdown} Answer

`NOT NULL` forbids a row without a number of incidents, and `CHECK (incidents > 0)` forbids zero and negative numbers. The server checks these rules on every insert and refuses a row that breaks them.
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
