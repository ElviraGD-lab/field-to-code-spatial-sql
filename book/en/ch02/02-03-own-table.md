---
title: "Lesson 2.3. Our own table"
---

In the raw table `calls_112_raw` the date is just text, and the server compares it as text, letter by letter, not as time. So when we ask "which day is the first and which is the last", it answers wrongly, without any error. Today we build our own clean table, `calls_112`, where a date is a date, a number is a number and "empty" is a real `NULL`, and we move the data into it with a check.


## Warm-up

We answer ourselves, without hints; the answers are at the end of the lesson.

**1.** What does `SELECT count(*) FROM calls_112_raw WHERE localidad IS NULL;` return, and why?

:::{dropdown} Answer
0. The empty cells of `localidad` in the raw table are not `NULL` but an empty text `''`; the import wizard put it there instead of the mark "no value". They are found with the condition `localidad = ''`.
:::

**2.** In which order do the parts of a note go: `WHERE`, `LIMIT`, `SELECT`, `ORDER BY`, `FROM`?

:::{dropdown} Answer
`SELECT … FROM … WHERE … ORDER BY … LIMIT`.
:::

**3.** Why do we check two numbers after a load, and not one?

:::{dropdown} Answer
The number of rows checks that all rows arrived, and the sum, that the values went into the right columns and were read correctly. One number can match even when the load is wrong.
:::

**4.** What does `IF NOT EXISTS` do in the note `CREATE EXTENSION IF NOT EXISTS postgis;`?

:::{dropdown} Answer
It tells the server "switch it on if it is not on yet". When repeated, the command does not stop on an error; the server only reports that it skips it.
:::

## Where text lies

In **Connections** we select **pajares**, then **SQL ▾ → New SQL script**. We write all the notes of the lesson on this sheet, each on a new line, as in lesson 2.2.

We ask which day in the table is the first and which is the last. There are two functions for this: `min()` returns the smallest value in a column, and `max()` the largest.

```sql
SELECT min(fecha) AS first_day, max(fecha) AS last_day FROM calls_112_raw;
```

Before running it, we recall the data sheet: the calls run from 15 June 2012 to 19 November 2026. These are the two days we expect. `⌘↩`:

![Fig. 1. The note (1) and the answer: 01/01/2014 and 31/12/2025, with A-Z icons that say this is text (2).](../../images/ch02/02-03-01-text-min-max.png)

The server answered: the first day is **01/01/2014** and the last **31/12/2025**. Both dates are wrong: a year and a half has gone missing at the start and almost a year at the end. The server gave no error, and the answer looks plausible.

The icon in the headers tells us why: `A-Z`. For the server `fecha` is text, and it compares it like words in a dictionary: by the first character, then, if those are equal, by the second, and so on.

| We compare | First characters | Which is "smaller" |
|---|---|---|
| `15/06/2012` and `01/01/2014` | `1` and `0` | `01/01/2014`: `0` is smaller than `1` |
| `19/11/2026` and `31/12/2025` | `1` and `3` | `19/11/2026`, so `31/12/2025` comes out as "last" |

Our date starts with the day, so the server compares days, not years. The year, the most important part, comes at the end, and the comparison almost never reaches it. A person reads `15/06/2012` as a date; the server reads it as a string of ten characters.

## We tell the server it is a date

PostgreSQL has a function `to_date()`. It turns text into a real date, but it needs to be told how the text is built, that is, given a **pattern** [1]:

```sql
SELECT min(to_date(fecha, 'DD/MM/YYYY')) AS first_day,
       max(to_date(fecha, 'DD/MM/YYYY')) AS last_day
FROM calls_112_raw;
```

- `to_date(fecha, 'DD/MM/YYYY')` reads the text in `fecha` as a date, following the pattern.
- In the pattern, `DD` is the day in two digits, `MM` the month in two digits, `YYYY` the year in four digits, and `/` are the same slashes as in the text.

First each row is turned into a date, then `min` and `max` compare dates, that is, time, not letters. The note does not fit on one line, so we split it over three: the server reads a note up to the semicolon.

![Fig. 2. The note with to_date (1) and the answer: 2012-06-15 and 2026-11-19, with clock icons (2).](../../images/ch02/02-03-02-to-date.png)

Now the truth: **2012-06-15** and **2026-11-19**, exactly as in the data sheet. The icon in the headers has become a clock: for the server these are now dates. They are right-aligned, like numbers: a date can be compared, and days can be added to it or subtracted from it.

The date is shown as year-month-day. This is how DBeaver shows any date.

`to_date()` in every note saves the day, but writing it every time is awkward and easy to forget. The better way is to set up, once, a table where the date is **stored** as a date.

## We design our own table

In lesson 2.1 the import wizard designed the table for us: everything is text `varchar(50)`, with names as in the file. Now we design the table ourselves, the way an engineer designs a register: which columns, what goes in each, and which rules apply.

```sql
CREATE TABLE calls_112 (
    incident_date date    NOT NULL,
    municipality  text    NOT NULL,
    locality      text,
    incident_type text    NOT NULL,
    incidents     integer NOT NULL CHECK (incidents > 0)
);
```

We go through the columns:

| Column | Type | Rule | Why |
|---|---|---|---|
| `incident_date` | `date`: a date | `NOT NULL`: cannot be empty | a call without a date makes no sense |
| `municipality` | `text`: text of any length | `NOT NULL` | every row has a municipality |
| `locality` | `text` | no rule, may be empty | 29% of rows have no locality recorded, as we found in lesson 2.2 |
| `incident_type` | `text` | `NOT NULL` | there is always a type |
| `incidents` | `integer`: a whole number | `NOT NULL` and `CHECK (incidents > 0)` | a row only appears if there was at least one incident |

Three more things.

**The names are English,** the same ones we saw in the note in lesson 1.1: `incident_date`, `municipality`, `locality`, `incident_type`, `incidents`. The table is called `calls_112`, without `_raw`: this is our clean table. From now on in the book we work with it, and `calls_112_raw` stays as the original, as we agreed in lesson 2.1.

**`NOT NULL` and `CHECK` are rules the server checks by itself** [2]. `NOT NULL` does not let an empty value in. `CHECK` does not let in a value for which the condition in brackets is false. If someone tries to put in a row without a date or with zero incidents, the server will refuse. A CSV file cannot do this, as we said in lesson 1.1.

**The `text` type is text of any length.** In lesson 2.1 the import wizard chose `varchar(50)`, and the longest value, 43 characters, fitted with only 7 to spare. `text` has no limit, and for names it is the usual choice in PostgreSQL.

For now `CREATE TABLE` only builds an empty table: columns and rules, without a single row. `⌘↩`:

![Fig. 3. The CREATE TABLE command (1); the answer on the Statistics tab: Updated Rows 0 (2).](../../images/ch02/02-03-03-create-table.png)

As in lesson 1.5, DBeaver answered the `CREATE` command with the **Statistics** tab. **`Updated Rows 0`**: no row changed. That is as it should be: the table is empty. In the **Query** line the server repeated our command, which means it accepted it in full.

## We move the data: `INSERT … SELECT`

The move is one note in two parts [3]. `SELECT` takes the rows from the raw table and tidies them up on the way. `INSERT INTO` puts the result into the new table.

```sql
INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
SELECT to_date(fecha, 'DD/MM/YYYY'),
       concejo,
       NULLIF(localidad, ''),
       tipo_incidencia,
       numero_incidencias
FROM calls_112_raw;
```

It reads like this: "insert into `calls_112`, into these five columns, whatever `SELECT` returns from `calls_112_raw`". The columns go in pairs, in order: the first column of `SELECT` goes into `incident_date`, the second into `municipality`, and so on.

What happens to the columns on the way:

| From the raw table | What we do | Into the new table |
|---|---|---|
| `fecha`, the text `28/10/2018` | `to_date(…)` | `incident_date`, the date `2018-10-28` |
| `concejo` | nothing | `municipality` |
| `localidad` | `NULLIF(localidad, '')` | `locality`: an empty string becomes `NULL` |
| `tipo_incidencia` | nothing | `incident_type` |
| `numero_incidencias` | nothing | `incidents` |

The new thing here is the function **`NULLIF(a, b)`**. If `a` equals `b`, it returns `NULL`; otherwise it returns `a` [4]. For `CAMPOMANES` it returns `CAMPOMANES`, and for an empty string `''` it returns `NULL`. This way the "text of zero letters" from lesson 2.2 becomes what it meant all along: "there is no value".

The server moves all the rows at once and checks our rules for each one. If even one row breaks a rule, it moves nothing. How many rows do we expect? As many as in the raw table: 32,847.

![Fig. 4. The INSERT … SELECT move (1); Updated Rows 32847 (2); a yellow DBeaver triangle by the note (3).](../../images/ch02/02-03-04-insert-select.png)

**`Updated Rows 32847`**: all the rows were moved, and none broke the rules.

To the left of the note DBeaver has put a yellow triangle, and `calls_112` is underlined in red. We hover the mouse over the triangle:

![Fig. 5. The triangle (1) and the DBeaver hint "Table calls_112 not found" (2).](../../images/ch02/02-03-05-table-not-found.png)

**"Table calls_112 not found"**. But the server did find it: the move went through. This remark comes not from the server but from the DBeaver editor. It checks notes against the list of tables it read before we created the new one. It does not affect how the notes run.

## Checking the new table

As after the load in lesson 2.1, we first prove that the move lost nothing. Only now we also check what we built the table for: the dates and the empty localities.

```sql
SELECT count(*)              AS n_rows,
       sum(incidents)        AS n_incidents,
       count(locality)       AS with_locality,
       min(incident_date)    AS first_day,
       max(incident_date)    AS last_day
FROM calls_112;
```

The new thing here is **`count(locality)`**. The asterisk in `count(*)` means "all rows". With a column name, `count` counts only the rows where that column has a value, that is, is not `NULL` [5]. If `NULLIF` worked, there are no empty strings left in `locality`, only `NULL` in their place, and `count(locality)` will skip them.

**Prediction.** We name all five numbers in advance. Rows: 32,847; incidents: 35,461, as in the data sheet. Rows with a locality: 32,847 − 9,533 = 23,314. Dates: 2012-06-15 and 2026-11-19.

![Fig. 6. The check note (1) and the answer: all five numbers match what we expected (2).](../../images/ch02/02-03-06-check-new-table.png)

| | Expected | Got |
|---|---|---|
| `n_rows` | 32,847 | 32,847 |
| `n_incidents` | 35,461 | 35,461 |
| `with_locality` | 23,314 | 23,314 |
| `first_day` | 2012-06-15 | 2012-06-15 |
| `last_day` | 2026-11-19 | 2026-11-19 |

The move lost nothing. The dates have become dates, and `min` and `max` tell the truth. And the 9,533 empty strings have become a real `NULL`.

We find the new table in the tree. In **Connections** we expand **pajares → Databases → pajares → Schemas → public**, click the **Tables** folder itself so that it is selected, and press `F5`. It is the folder where the table appeared that needs refreshing: if a neighbouring table is selected, DBeaver refreshes only that table.

![Fig. 7. The refreshed Tables folder (1) with the new table calls_112 in it (2).](../../images/ch02/02-03-07-tree-new-table.png)

The label on `calls_112` says `2.8M`, and on `calls_112_raw` `3M`. Same number of rows, but a smaller table: a date is stored in 4 bytes [6], while the text `28/10/2018` is ten characters.

## We check that the rules work

We said the server itself would not let a wrong row into the table. We check: we try to insert a row with zero incidents.

```sql
INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
VALUES ('2018-10-28', 'Lena', NULL, 'Caída de árbol', 0);
```

The new thing here is **`VALUES`**: instead of a `SELECT` from another table, we give the values right in the note, one for each column, in the same order. We write the date the way the server understands without `to_date`: year, month, day.

Which rule does this row break? `CHECK (incidents > 0)`: there are zero incidents.

![Fig. 8. The note with the rule-breaking row (1) and the server's refusal: error 23514 (2).](../../images/ch02/02-03-08-check-violation.png)

The full text of the error:

```text
SQL Error [23514]: ERROR: new row for relation "calls_112" violates check constraint "calls_112_incidents_check"
  Detail: Failing row contains (2018-10-28, Lena, null, Caída de árbol, 0).
```

We take it apart, as in lesson 1.4:

- **`23514`** is the error code. Codes starting with `23` are violations of data rules; `23514` means a `CHECK` rule was broken [7].
- **"new row … violates check constraint"**: the new row breaks the `CHECK` rule.
- **`calls_112_incidents_check`** is the name of the rule. We did not give it one; the server made it up itself from the table, the column and the word `check`.
- **`Detail`** is the row the server did not let in. The last value is `0`, and the rule requires more than zero.

The server inserted neither the whole row nor any part of it: the table still has 32,847 rows. A CSV file would have swallowed such a row without a word.

## We save the sheet

We save the sheet (`⌘S`) and rename it, as in lesson 1.5: right-click the sheet tab → **Rename File** → `02_03_own_table.sql`. This is the study script of lesson 2.3: our clean table from design to the check of its rules. From now on until the end of the book we call it by this name.

![Fig. 9. The sheet saved under the name 02_03_own_table (1).](../../images/ch02/02-03-09-saved.png)


## Spot the error

The server ran every note below without a single error. Let us find what is wrong with them.

**5.** The copy worked: `Updated Rows 32847`. But the check gave `with_locality` 32,847, not 23,314.

```sql
INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
SELECT to_date(fecha, 'DD/MM/YYYY'), concejo, localidad, tipo_incidencia, numero_incidencias
FROM calls_112_raw;
```

:::{dropdown} Answer
`NULLIF(localidad, '')` is missing: the empty text came across as empty text, and `count(locality)` counted it as a value. The right form is `NULLIF(localidad, '')` in place of `localidad`. The table is emptied before the copy is repeated, otherwise there would be twice as many rows.
:::

**6.** Question: "how many rows of the clean table have no locality?". The answer is 0.

```sql
SELECT count(*) FROM calls_112 WHERE locality = '';
```

:::{dropdown} Answer
The clean table no longer has empty texts: `NULLIF` turned them into `NULL`, and `NULL` is not equal even to an empty text. The right condition is `WHERE locality IS NULL`: 9,533 rows.
:::

**7.** The copy worked, and the check of rows, sum and dates matched. But the column `municipality` now holds `Caída de árbol` and `Árbol o rama sobre vía o vehículo`.

```sql
INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
SELECT to_date(fecha, 'DD/MM/YYYY'), tipo_incidencia, NULLIF(localidad, ''), concejo, numero_incidencias
FROM calls_112_raw;
```

:::{dropdown} Answer
The columns of `SELECT` go into the columns of `INSERT` by position, not by meaning. The incident type and the municipality swapped places. Both columns are text and required, so the rules did not help, and a check with numbers does not see this error. We look at a few rows and count distinct values: `count(DISTINCT municipality)` must give 78, not 5.
:::

**8.** A colleague built the same table but wrote the rule of the column `incidents` like this. The server accepted a row with zero incidents without complaint.

```sql
incidents integer NOT NULL CHECK (incidents >= 0)
```

:::{dropdown} Answer
`>=` means "greater than or equal to", so zero gets through. By the meaning of a row, a row only appears if there was at least one incident: the rule must be `CHECK (incidents > 0)`.
:::

## Practice

Now we ask all the questions of the clean table `calls_112`.

**9.** How many rows are there for 28 October 2018? We write the date the way the server understands it.

:::{dropdown} Answer
```sql
SELECT count(*) FROM calls_112 WHERE incident_date = '2018-10-28';
```

227 rows, as many as in the raw table with `fecha = '28/10/2018'`.
:::

**10.** What are the first and the last day of calls in Lena?

:::{dropdown} Answer
```sql
SELECT min(incident_date) AS first_day, max(incident_date) AS last_day
FROM calls_112
WHERE municipality = 'Lena';
```

2012-07-02 and 2026-11-08.
:::

**11.** How many rows of Lena have no locality recorded? We write the condition for the clean table.

:::{dropdown} Answer
```sql
SELECT count(*) FROM calls_112 WHERE municipality = 'Lena' AND locality IS NULL;
```

185 rows.
:::

**12.** What does this note return, and which icon will the heading of the answer column have?

```sql
SELECT to_date('03/11/2019', 'DD/MM/YYYY');
```

:::{dropdown} Answer
The date 2019-11-03; the heading shows the clock icon: it is now the type `date`, not text.
:::

**13.** What does this note return in the columns `a` and `b`?

```sql
SELECT NULLIF('Lena', 'Lena') AS a, NULLIF('Lena', '') AS b;
```

:::{dropdown} Answer
```sql
SELECT NULLIF('Lena', 'Lena') AS a, NULLIF('Lena', '') AS b;
```

`a`: `[NULL]`, because the values are equal and `NULLIF` returned `NULL`. `b`: `Lena`, because the values differ and the first one comes back.
:::

**14.** Let us apply the same to other data. We design a table of sensor readings: which sensor, on which day and which reading, a whole number not below zero. All three values are required.

:::{dropdown} Answer
For example:

```sql
CREATE TABLE sensor_readings (
    sensor_id    text    NOT NULL,
    reading_date date    NOT NULL,
    reading      integer NOT NULL CHECK (reading >= 0)
);
```
:::

**15.** Which error code will the server answer if we insert into `calls_112` a row with no municipality, `NULL` in its place?

:::{dropdown} Answer
`23502`, a `NOT NULL` violation. The row will not be inserted.
:::

**16.** How many rows does the table have for its very last day? First we find that day, then we count.

:::{dropdown} Answer
```sql
SELECT max(incident_date) FROM calls_112;
SELECT count(*) FROM calls_112 WHERE incident_date = '2026-11-19';
```

The last day is 2026-11-19, with 4 rows. Later we will learn to ask such questions in a single note.
:::

## Explain it in your own words

**17.** Why does a date stored as text "lie" when compared, while a date of the type `date` does not?

:::{dropdown} Answer
Text is compared character by character from left to right, and in our form the day comes first: the server compares days and hardly ever reaches the year. The type `date` stores the time itself, and dates are compared as dates.
:::

**18.** Why write the rules `NOT NULL` and `CHECK` into the table itself, if we could simply check the data carefully before loading it?

:::{dropdown} Answer
People make mistakes, while the server checks the rule on every row, always and for every client: DBeaver, QGIS, a script. A wrong row simply does not get into the table, and a year from now we will not have to hunt for where a row with zero incidents came from.
:::

## What we understood

The column type decides how the server understands values. A date written as text is compared letter by letter, and `min` and `max` give a wrong answer without any error. `to_date()` turns text into a date by a pattern. We design our own table with the `CREATE TABLE` command: a name, a type and rules for each column. `NOT NULL` forbids an empty value, `CHECK` forbids a value for which the condition is false, and the server checks these rules on every insert. `INSERT INTO … SELECT` moves data from one table to another and tidies it up on the way. `NULLIF` turns an empty string into `NULL`. `count(*)` counts all rows, `count(column)` only the rows with a value in that column. After a move comes a check, just as after a load.

## Programmer's tricks

We do not edit the raw table; we build a clean one next to it. Then any cleaning step can be checked against the original, and if something goes wrong, the clean table can be built again.

We write the `NOT NULL` and `CHECK` rules as soon as we design the table. They are not a formality but knowledge about the data, written so that the server keeps watch over it. A year from now someone will load a new file with an error, and the server will stop it, rather than us, after the conclusions have been drawn.

We store dates in the `date` type and numbers in `integer` or other numeric types, never in text. Text only "looks like" a date to a person.

We run the `INSERT … SELECT` note once. If it runs a second time, the rows are added again, and the table will have 65,694 rows. The check will show this at once: twice as many rows as in the data sheet.

## Worth knowing

We look once more at how DBeaver writes the date: `2012-06-15`. This is the international standard ISO 8601: year, month, day, from the largest unit to the smallest. PostgreSQL shows dates this way by default too, and the SQL standard requires exactly this form [6]. Such a format has a nice property: even when stored as text, sorting by characters matches sorting by time. Years are compared first, then months, then days. Our trouble at the start of the lesson happened because the file writes the date the other way round, day first. So when we write a date ourselves, in a file name or in a table, we put the year first: `2026-12-15`, not `15/12/2026`.

## Possible errors

**`relation "calls_112" already exists`, code `42P07`.** The `CREATE TABLE` command was run a second time, and the table already exists [7]. Nothing is broken: the table and the data are in place. There is no need to run this command again.

**The table has 65,694 rows instead of 32,847.** The `INSERT … SELECT` note was run twice. The command `TRUNCATE calls_112;` empties the table but keeps its structure; then we run the move once. Before `TRUNCATE` we check that we are in the right table: the command deletes all its rows.

**`null value in column "incident_date" of relation "calls_112" violates not-null constraint`, code `23502`.** A row has no value where `NOT NULL` stands [7]. We look for where the empty value came from.

**A yellow triangle and "Table … not found", although the table exists.** This is a remark from the DBeaver editor, not the server: the editor does not yet know about the new table. The note still runs.

**The new table does not show in the tree.** We select the **Tables** folder itself and press `F5`.

## Three questions

**19. Why did `max(fecha)` in the raw table return 31/12/2025, although the data run to November 2026?**

:::{dropdown} Answer
In the raw table `fecha` is text, and text is compared character by character from left to right. The day comes first in the date, and `31` is larger than `19`, so `31/12/2025` came out as "last". The comparison never reached the year.
:::

**20. Why does the `locality` column have no `NOT NULL` rule?**

:::{dropdown} Answer
Because 9,533 rows have no locality recorded. With a `NOT NULL` rule the server would refuse to move those rows, and the whole move would fail.
:::

**21. What is the difference between `count(*)` and `count(locality)`?**

:::{dropdown} Answer
`count(*)` counts all rows. `count(locality)` counts only the rows where `locality` has a value, that is, is not `NULL`. In our table that is 32,847 and 23,314.
:::

## Exercise

**22.** We check the second rule, `NOT NULL`. We try to insert a row without a date: in place of the date we write `NULL`, and we set incidents to 1 so as not to break `CHECK`. Before running it, we think: which rule will be broken, and which error code will the server answer with?

:::{dropdown} Answer
The note:

```sql
INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
VALUES (NULL, 'Lena', NULL, 'Caída de árbol', 1);
```

The server refuses:

```text
SQL Error [23502]: ERROR: null value in column "incident_date" of relation "calls_112" violates not-null constraint
  Detail: Failing row contains (null, Lena, null, Caída de árbol, 1).
```

This is code `23502`, a `NOT NULL` violation. The row was not inserted: the table still has 32,847 rows.
:::

## Sources

1. PostgreSQL 18 Documentation, 9.8. Data Type Formatting Functions: `to_date` and the patterns `DD`, `MM`, `YYYY` – https://www.postgresql.org/docs/18/functions-formatting.html (checked 15.12.2026).
2. PostgreSQL 18 Documentation, 5.5. Constraints: `CHECK` and `NOT NULL` – https://www.postgresql.org/docs/18/ddl-constraints.html (checked 15.12.2026).
3. PostgreSQL 18 Documentation, INSERT: inserting rows from `VALUES` or from `SELECT` – https://www.postgresql.org/docs/18/sql-insert.html (checked 15.12.2026).
4. PostgreSQL 18 Documentation, 9.18. Conditional Expressions: `NULLIF` returns `NULL` if the two values are equal, otherwise the first value – https://www.postgresql.org/docs/18/functions-conditional.html (checked 15.12.2026).
5. PostgreSQL 18 Documentation, 9.21. Aggregate Functions: `count(*)` and `count(expression)` – https://www.postgresql.org/docs/18/functions-aggregate.html (checked 15.12.2026).
6. PostgreSQL 18 Documentation, 8.5. Date/Time Types: the `date` type takes 4 bytes; the default output is ISO, and the SQL standard requires the ISO 8601 format – https://www.postgresql.org/docs/18/datatype-datetime.html (checked 15.12.2026).
7. PostgreSQL 18 Documentation, Appendix A. PostgreSQL Error Codes: class `23`, Integrity Constraint Violation; `23514` check_violation, `23502` not_null_violation, `42P07` duplicate_table – https://www.postgresql.org/docs/18/errcodes-appendix.html (checked 15.12.2026).
8. The book's data sheet, `data/README.md` – https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md. Data: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» All the numbers in the lesson were obtained with queries to the tables `calls_112_raw` and `calls_112` on 15.12.2026.
