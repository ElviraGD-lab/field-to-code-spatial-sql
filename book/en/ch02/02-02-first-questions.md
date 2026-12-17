---
title: "Lesson 2.2. First questions"
---

In lesson 2.1 the table of 112 calls came into the database in full. Now we learn to ask it questions. For this a `SELECT` note has several parts, and each has its own job:

- `SELECT`: which columns to show;
- `FROM`: from which table;
- `WHERE`: which rows to take;
- `ORDER BY`: in what order to put them;
- `LIMIT`: how many rows to show.

We will add them one at a time. At the end of the lesson we ask the table about a real event, 28 October 2018 in Lena, and see where the table can give a wrong answer without a single error.


## Warm-up

We answer ourselves, without hints; the answers are at the end of the lesson.

**1.** Which two control numbers proved that the 112 file was loaded complete?

:::{dropdown} Answer
32,847 rows and 35,461 incidents, the sum of the column `numero_incidencias`.
:::

**2.** What does `count(*)` count, and what does `sum(numero_incidencias)` work out?

:::{dropdown} Answer
`count(*)` counts rows; `sum(numero_incidencias)` adds up the values of the column over all rows.
:::

**3.** Which note do we run first in every new database, and which answer do we expect?

:::{dropdown} Answer
`SHOW server_encoding;`; we expect `UTF8`.
:::

**4.** Why did it take four conditions at once to point to one row of the 112 table?

:::{dropdown} Answer
The server finds a row by its values. On one day in one place there are several incident types, and a municipality has many localities, so only the date, the municipality, the locality and the type together point to one row.
:::

## A new sheet

In **Connections** we select the **pajares** connection, then **SQL ▾ → New SQL script**. The top of the sheet should show `<pajares>`. We write all the notes of this lesson on one sheet, each on a new line.

## A first look: `*` and `LIMIT`

```sql
SELECT * FROM calls_112_raw LIMIT 5;
```

`*` after `SELECT` means "all columns". `LIMIT 5` means "show only five rows". Without it DBeaver would start fetching the whole table in portions of 200 rows. How many columns will the answer have, and what will they be called? Five, with the names we gave them when loading. `⌘↩`:

![Fig. 1. The note (1); the Value panel (2) has taken space on the right, and the fifth column has gone past the edge; 5 rows arrived (3).](../../images/ch02/02-02-01-select-star.png)

There are five columns, but only four are visible on screen: the **Value** panel has taken up space on the right, and the fifth column, `numero_incidencias`, has gone past the edge. There is a scroll bar under the table that moves the answer to the right. At the bottom right is the number 5: that is how many rows arrived.

The first five rows of the file arrived, from 15/06/2012 to 25/07/2012. And here is an important subtlety. **Unless we ask explicitly, SQL promises no order of rows at all** [1]: the server returns them in whatever order is easiest for it to read. Right now this happened to match the order of the file, because the table has only just been loaded, but we cannot rely on it. We will see how to ask for an order a little further on.

## Only the columns we need

The asterisk is good for a quick look at a table. Usually, though, we do not need every column, and then instead of `*` we list them, separated by commas. We write a second note on a new line:

```sql
SELECT fecha, concejo, numero_incidencias FROM calls_112_raw LIMIT 5;
```

There are now two notes on the sheet. Notes are separated by semicolons, and `⌘↩` runs the one where the cursor is. We put the cursor in the second line and run it:

![Fig. 2. The second note (1); type icons in the headers, A-Z for text and 123 for numbers (2); the summary line (3).](../../images/ch02/02-02-02-select-columns.png)

There are three columns, and they stand **in the order we listed them**. `numero_incidencias` is fifth in the table but third in the answer. The order of columns in the answer is set by `SELECT`, not by the table.

The icons in the headers show the column type: `A-Z` for text, `123` for numbers. This is why the numbers are aligned to the right and the text to the left. `fecha` has `A-Z` too: for the database our date is still just text. We will fix this in lesson 2.3.

At the bottom is the summary line: `5 row(s) fetched - 0.002s`.

We do not delete the old notes. The sheet becomes a notebook with all the questions of the lesson, and any of them can be repeated by putting the cursor in it.

## We pick rows: `WHERE`

So far we have been choosing columns. Now we choose rows. This is what `WHERE` is for: after it comes a condition, and the server keeps only the rows for which it is true.

How many rows are there in the table for 28 October 2018, the day of the snowfall from the prologue?

```sql
SELECT count(*) FROM calls_112_raw WHERE fecha = '28/10/2018';
```

- `WHERE fecha = '28/10/2018'` keeps only the rows where `fecha` equals `28/10/2018`.
- The value is in **single quotes**: this is how text is written in SQL. Double quotes are for the names of tables and columns.
- Text is compared character for character. `'28/10/2018'` will be found, but `'28/10/18'` or `'2018-10-28'` will not: the date is written in the file exactly this way.

`count(*)` now counts not the whole table but only the rows that passed `WHERE`. First the filter, then the count.

![Fig. 3. Filtering by date (1) and the answer, 227 rows (2).](../../images/ch02/02-02-03-where-count.png)

227 rows in one day. Is that a lot or a little? So far we can only count the rows of one day, and we cannot yet compare it with the others. In lesson 3.3, "Totals by group", we will see how to count the rows of every day at once and find the hardest days.

The answer column is called `count`: we did not give it a name with `AS`, so the server named it after the function.

## Two conditions: `AND`

We narrow the question: what happened on this day in the municipality of Lena, which Campumanes belongs to? We need the rows where **both** conditions are true, and this is what `AND` is for:

```sql
SELECT * FROM calls_112_raw WHERE fecha = '28/10/2018' AND concejo = 'Lena';
```

`AND` lets a row through only if both the first condition and the second are true. Note `'Lena'`: this is how municipalities are written in the file, with a capital letter. Localities in the `localidad` column are written in capitals: `CAMPOMANES`. Here `'LENA'` would find nothing.

![Fig. 4. Two conditions joined by AND (1); the Campumanes rows (2); fallen wire or pole (3); 15 rows arrived (4).](../../images/ch02/02-02-04-where-and.png)

15 rows, and three of them say `CAMPOMANES`. One of these is `Caída de tendido eléctrico o poste`, a fallen wire or pole. Records like this are exactly what we need for the question about trees and lines. But the record only says what fell, not what caused it: the table cannot tell us whether it was a tree.

Now an important point about how this table is built. **One row is not one call.** A row is a combination of "day + municipality + locality + incident type", and `numero_incidencias` records how many such incidents there were. Row 3 in the figure means four cases of "Árbol o rama sobre vía o vehículo" in Lena with no locality given. So there are 15 rows here, but more incidents. The question "how many incidents were there" is answered by the sum of the `numero_incidencias` column, not by counting rows. So when we check the table against its source, we need both numbers: `count(*)` and `sum()`. And one caveat from the data description: the same case can appear in several rows, so the sum is the number of recorded incidents, not the number of distinct cases.

## Order: `ORDER BY`

We ask for an order of rows with the words `ORDER BY`. We find the rows with the largest number of incidents in the whole table:

```sql
SELECT * FROM calls_112_raw ORDER BY numero_incidencias DESC LIMIT 5;
```

- `ORDER BY numero_incidencias` puts the rows in order by the number of incidents.
- `DESC` (descending) puts them from largest to smallest. Without it the rows would go in ascending order: that is the default, `ASC` [2].
- `LIMIT 5` now means "the first five **after** sorting". This is why the order of parts in a note is strict: `SELECT … FROM … WHERE … ORDER BY … LIMIT`.

![Fig. 5. Sorting in descending order (1): 19, 13, 12, 10, 9 (2).](../../images/ch02/02-02-05-order-by.png)

First comes 03/11/2019, Gijón: 19 "Caída de árbol" incidents in one row.

The top of the list holds large towns, Gijón and Avilés. This is a reminder of what the data are: the table counts **calls to 112**, not damage. Where there are more people and more streets with trees, there are more calls. For Pajares what matters is not the town but the mountain slope under the line, and there one incident can mean more than ten in a town.

## When values are equal

The value 9 appears once in the table, so our top five is clearly defined. But the value 8 appears in three rows. If we asked for `LIMIT 6`, the sixth row would be one of those three, and the server does not promise which one [1]. Today it is one; after changes to the table it may be another.

To make the answer independent of chance, we add a second sort key:

```sql
SELECT * FROM calls_112_raw ORDER BY numero_incidencias DESC, fecha LIMIT 6;
```

First the rows are put in order by the number of incidents, and when the number is equal, by the second column. The sixth row will now always be the one for 02/11/2023 from Gijón. We notice something odd: 21/12/2019 is earlier, yet it ended up behind. Our date is text, and text is sorted by its first characters, and `02` comes before `21`. We will come back to this in lesson 2.3.

## No value: `NULL`

It remains to deal with the empty `localidad` cells we have seen from the start. SQL has a special word for "there is no value": **`NULL`**. It is not zero and not empty text but a mark that says: nothing is written here, the value is unknown.

We cannot test for `NULL` with an ordinary `=`. A comparison with something unknown also gives unknown, not "yes" or "no" [3], and such a row will not pass `WHERE`. So `NULL` has a test of its own, `IS NULL`:

```sql
SELECT count(*) FROM calls_112_raw WHERE localidad IS NULL;
```

**Prediction.** How many rows do we expect? We have seen plenty of empty cells.

![Fig. 6. The IS NULL test (1), and the answer 0 (2).](../../images/ch02/02-02-06-is-null.png)

**Zero.** We saw empty cells with our own eyes, and `IS NULL` found none. So these cells are not `NULL`. They hold an **empty string**: a string of zero length, written in SQL as `''`, two single quotes side by side.

For the database these are different things. `NULL` means there is no value. `''` means there is a value: it is text, it just has zero letters. Like a sheet of paper: `NULL` means there is no sheet at all, and `''` means there is a sheet, but it is blank. In the CSV file there was nothing between two `;`, and the import wizard put an empty string into the database, not the mark "no value".

## We see the difference

We ask the server to show both values side by side. No table is needed for this: `SELECT` can also answer without `FROM`: then it simply works out what follows it.

```sql
SELECT NULL AS nothing, '' AS empty_text;
```

![Fig. 7. DBeaver shows NULL as [NULL] (1) and the empty string as an empty cell (2); an answer without FROM has a tab called Results 1 (3).](../../images/ch02/02-02-07-null-vs-empty.png)

DBeaver shows `NULL` with the label `[NULL]` and the empty string as an empty cell. The empty `localidad` cells looked like the second, not like the first. The clue was on the screen from the start; we simply did not yet know where to look.

The answer tab is called `Results 1`: the note has no `FROM`, so DBeaver cannot name the tab after a table. The names after `AS` are in italics in the editor: this is how DBeaver tells names we made up from the names of table columns.

## The right question

Since the empty cells hold an empty string, we find them by comparing with an empty string:

```sql
SELECT count(*) FROM calls_112_raw WHERE localidad = '';
```

![Fig. 8. Comparison with an empty string (1): 9,533 rows without a locality (2).](../../images/ch02/02-02-08-empty-text.png)

9,533 rows, 29% of the table: for almost one row in three, the place is known only to the level of the municipality. The file itself has exactly as many empty `Localidad` fields, so nothing was lost here either.

We compare two answers to what is, in meaning, the same question, "how many rows have no locality":

| Note | Answer |
|---|---|
| `WHERE localidad IS NULL` | 0 |
| `WHERE localidad = ''` | 9,533 |

Both notes are correct SQL, and the server complained about neither. Only the one that takes into account **how the data went into the database** gave the right answer. This is the most dangerous kind of error: it is silent, and the number it produces looks plausible.

In lesson 2.3, when we build the clean table, we will turn these empty strings into a real `NULL`.

## We save the sheet

We save the sheet (`⌘S`) and rename it: right-click the sheet tab → **Rename File** → `02_02_first_questions.sql`. This is the study script of lesson 2.2, and from now on we call it by this name.

![Fig. 9. The sheet saved under the name 02_02_first_questions (1).](../../images/ch02/02-02-09-saved.png)


## Spot the error

Each note ran without an error. But the answer does not answer the question we asked. Let us find why and fix it.

**5.** Question: "do all rows have a locality?". The note returned 0, and we decided that they all do.

```sql
SELECT count(*) FROM calls_112_raw WHERE localidad IS NULL;
```

:::{dropdown} Answer
The empty cells hold not `NULL` but an empty text `''`. `IS NULL` does not see them. The right note is `WHERE localidad = ''`: 9,533 rows without a locality.
:::

**6.** Question: "the five rows with the most incidents". The answer has five rows, each with a single incident.

```sql
SELECT * FROM calls_112_raw ORDER BY numero_incidencias LIMIT 5;
```

:::{dropdown} Answer
Without `DESC` the rows go in ascending order, and the smallest values come first. We add `DESC`: `ORDER BY numero_incidencias DESC`.
:::

**7.** Question: "the five earliest rows of the table". Today the answer starts with 15/06/2012 and looks right.

```sql
SELECT * FROM calls_112_raw LIMIT 5;
```

:::{dropdown} Answer
Without `ORDER BY` the server promises no order; matching the file is a coincidence of a fresh load. We ask for the order explicitly:

```sql
SELECT * FROM calls_112_raw ORDER BY fecha LIMIT 5;
```

But even this does not yet give the earliest dates: see the next question.
:::

**8.** Question: "the three earliest dates". The answer is `01/01/2014` three times, although the data starts in 2012.

```sql
SELECT fecha FROM calls_112_raw ORDER BY fecha LIMIT 3;
```

:::{dropdown} Answer
Our date is text, and text is sorted by its first characters: `01/01/2014` starts with `01` and comes before `15/06/2012`. Dates can only be sorted properly once the column has the type `date`, which we will do when we build the clean table.
:::

## Practice

We write all the notes on the same sheet, under the notes of the lesson.

**9.** How many rows and how many incidents does the table have for 3 November 2019?

:::{dropdown} Answer
```sql
SELECT count(*) AS n_rows, sum(numero_incidencias) AS n_incidents
FROM calls_112_raw
WHERE fecha = '03/11/2019';
```

306 rows and 423 incidents.
:::

**10.** And how many of them are in Lena?

:::{dropdown} Answer
```sql
SELECT count(*) AS n_rows, sum(numero_incidencias) AS n_incidents
FROM calls_112_raw
WHERE fecha = '03/11/2019' AND concejo = 'Lena';
```

2 rows and 3 incidents.
:::

**11.** We show the five rows of Lena with the most incidents. So that the answer does not depend on chance, we add a second sort key. How many incidents are in the first row?

:::{dropdown} Answer
```sql
SELECT * FROM calls_112_raw
WHERE concejo = 'Lena'
ORDER BY numero_incidencias DESC, fecha
LIMIT 5;
```

The first row has 4 incidents. Lena has three such rows (04/02/2018, 05/02/2018 and 28/10/2018), followed by two rows with 3.
:::

**12.** How many rows of Lena have no locality recorded?

:::{dropdown} Answer
```sql
SELECT count(*) FROM calls_112_raw WHERE concejo = 'Lena' AND localidad = '';
```

185 rows.
:::

**13.** How many rows of the type "Caída de árbol" are there for 28/10/2018 in the whole table?

:::{dropdown} Answer
```sql
SELECT count(*) FROM calls_112_raw
WHERE fecha = '28/10/2018' AND tipo_incidencia = 'Caída de árbol';
```

72 rows.
:::

**14.** What does the note `SELECT NULL = NULL;` return, and why?

:::{dropdown} Answer
`[NULL]`: comparing with something unknown gives something unknown. The server cannot say whether two values it does not know are equal. That is why emptiness has its own check, `IS NULL`.
:::

**15.** We put the parts of the note in the right order: `LIMIT 5`, `FROM calls_112_raw`, `ORDER BY fecha`, `WHERE concejo = 'Lena'`, `SELECT *`.

:::{dropdown} Answer
```sql
SELECT * FROM calls_112_raw WHERE concejo = 'Lena' ORDER BY fecha LIMIT 5;
```

The order is strict: `SELECT … FROM … WHERE … ORDER BY … LIMIT`.
:::

**16.** Apart from the number of columns, how do the answers to `SELECT * FROM calls_112_raw LIMIT 5;` and `SELECT fecha, concejo FROM calls_112_raw LIMIT 5;` differ?

:::{dropdown} Answer
In nothing but the columns: the rows are the same if the server returns them in the same order. But without `ORDER BY` the order is not promised, and the five rows of the two answers can be different.
:::

## Explain it in your own words

**17.** How is `NULL` different from an empty text `''`? We explain it with a sheet of paper.

:::{dropdown} Answer
`NULL`: there is no sheet at all; the value is unknown. `''`: there is a sheet, but it is blank; the value exists and is a text of zero letters. So `IS NULL` finds the first and `= ''` the second.
:::

**18.** Why can we not rely on the order of rows without `ORDER BY`, even when it looks right?

:::{dropdown} Answer
The server hands back rows in whatever order is easiest for it to read them. After a load this matches the file, but after some changes or on another server the order can differ. Only `ORDER BY` gives an order we can rely on.
:::

## What we understood

A `SELECT` note is assembled from parts in a strict order: `SELECT` chooses the columns, `FROM` the table, `WHERE` picks the rows, `ORDER BY` puts them in order, and `LIMIT` cuts off the number we need. Text is written in single quotes and compared character for character. `AND` requires both conditions to be true. Without `ORDER BY` no order of rows is promised, and when values are equal the order is fixed with a second sort key. In our table a row is not a call but a group of identical incidents, so incidents are summed, not counted. `NULL` is the absence of a value, and we find it with `IS NULL`. The empty string `''` is a value, and we find it with `= ''`.

## Programmer's tricks

Before asking a table questions, we find out how it writes "nothing": `NULL`, an empty string, zero, `-`, `N/A`. One check, `count(*)` with `IS NULL` and with `= ''`, saves days of hunting for a wrong conclusion.

We write all our questions on one sheet and do not delete the old ones. A week later we can see how we reached the answer, and any step can be repeated.

`LIMIT` without `ORDER BY` is only good for looking at a table. If anything depends on the answer, we set the order explicitly.

Before running a note we say the expected answer, at least roughly. Then an unexpected number, like the zero from `IS NULL`, stands out at once.

## Worth knowing

In PostgreSQL the empty string and `NULL` are different things, as the SQL standard requires. But not every database works this way. Oracle Database, one of the most widely used databases in large companies, stores a zero-length string as `NULL` [4]. There our note `WHERE localidad IS NULL` would find all 9,533 rows, and `WHERE localidad = ''` none. The same question, the same data, but opposite answers in different databases. So when we move to a new database, the first thing we find out is how it stores "empty".

## Possible errors

**The query found no rows, although they are certainly there.** Most likely the text is not written character for character: different case (`'LENA'` instead of `'Lena'`), an extra space, a different date format. We look at how the value appears in the table itself and copy it from there.

**`syntax error at or near "WHERE"`** (or `"ORDER"`). The parts of the note are in the wrong order. The right order is `SELECT … FROM … WHERE … ORDER BY … LIMIT`.

**The wrong note ran.** `⌘↩` runs the note where the cursor is. We put the cursor in the right line.

**`column "Lena" does not exist` or `column "lena" does not exist`.** The text is written in double quotes (`"Lena"`) or with no quotes at all (`Lena`): the server took it for a column name. Without quotes it also turns the name into lower case. Text goes in single quotes.

**`WHERE localidad = NULL` returned 0 rows.** This is not how `NULL` is found: a comparison with something unknown is never true. We need `IS NULL`.

## Three questions

**19. Why can we not rely on the order of rows in the answer without `ORDER BY`, even if today it matches the order of the file?**

:::{dropdown} Answer
SQL promises no order of rows at all unless we ask for one explicitly. The server returns rows in whatever order is easiest for it to read, and after changes to the table this order can change.
:::

**20. The table has 15 rows for Lena on 28/10/2018. Can we say there were 15 incidents?**

:::{dropdown} Answer
No. A row is a group of identical incidents: day, municipality, locality and type. How many there were is recorded in `numero_incidencias`. The number of incidents is the sum of this column, not the count of rows.
:::

**21. Why did `WHERE localidad IS NULL` return 0, although the table has empty cells?**

:::{dropdown} Answer
The empty cells hold an empty string `''`, not `NULL`. An empty string is a value, and `IS NULL` does not find it. Such rows can be found with `WHERE localidad = ''`.
:::

## Exercise

**22.** How many **incidents** (not rows) were there in Campumanes on 28 October 2018? Before running the note, we recall: which column records the number of incidents, and how is the locality called in the data?

:::{dropdown} Answer
```sql
SELECT sum(numero_incidencias) AS n_incidents
FROM calls_112_raw
WHERE fecha = '28/10/2018' AND concejo = 'Lena' AND localidad = 'CAMPOMANES';
```

The server returns **5**: 1 "Caída de tendido eléctrico o poste", 2 "Caída de árbol" and 2 "Árbol o rama sobre vía o vehículo". There are three rows. `WHERE` can have as many conditions as we like, each added with `AND`. A note can be split over several lines: the server reads it up to the semicolon.
:::

## Sources

1. PostgreSQL 18 Documentation, 7.6. LIMIT and OFFSET: without `ORDER BY` the order of rows is unknown, and `LIMIT` returns an unpredictable subset of rows – https://www.postgresql.org/docs/18/queries-limit.html (checked 14.12.2026).
2. PostgreSQL 18 Documentation, 7.5. Sorting Rows (ORDER BY): without sorting, rows are returned in an unspecified order; `ASC` is the default – https://www.postgresql.org/docs/18/queries-order.html (checked 14.12.2026).
3. PostgreSQL 18 Documentation, 9.2. Comparison Functions and Operators: `IS NULL`; a comparison with `NULL` gives `NULL`, that is, "unknown" – https://www.postgresql.org/docs/18/functions-comparison.html (checked 14.12.2026).
4. Oracle Database SQL Language Reference, Nulls: Oracle stores a zero-length string as `NULL` – https://docs.oracle.com/en/database/oracle/oracle-database/26/sqlrf/Nulls.html (checked 14.12.2026).
5. The book's data sheet, `data/README.md` – https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md. Data: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» All the numbers in the lesson were obtained with queries to the table `calls_112_raw` on 14.12.2026.
