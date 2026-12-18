---
title: "Practicum 1. Chapters 1–2"
---

There are no explanations here, only tasks on everything we have covered: server and client, our own database, loading a file, the first questions and our own table. The tasks are mixed, as they are in real work.

## How to use the practicum

We answer without hints and without going back to the lessons: that is how memory works hardest. Questions first in words, our own words. We write the queries on a new DBeaver sheet in the database `pajares`, and before each run we say the expected answer, at least roughly. The answer to each task is hidden under a button. Getting it wrong is normal: an error we have understood stays in memory better than any rule.

## Questions

**1.** What are a server, a client and a query? One sentence for each.

:::{dropdown} Answer

The server is the program that stores the data, looks after it and answers questions (for us, PostgreSQL). The client is the window through which we write questions and read answers (DBeaver, QGIS, a script). The query is the question itself, written in SQL.
:::

**2.** What is port 5432, and what happens if another PostgreSQL is already running on the computer?

:::{dropdown} Answer

The port is the number of the door at which the server waits for clients; for PostgreSQL it is usually 5432. Only one server can work at one door: on a Mac the new server will not start, and on Linux it takes the next door, 5433, which must then be given in the connection.
:::

**3.** Why does the project need its own database if the server has the database `postgres`?

:::{dropdown} Answer

`postgres` is the server's front office: we go into it while we have no database of our own. Project data lives in its own database, with its own tables and extensions.
:::

**4.** How do we check the encoding of the database, and which answer do we need?

:::{dropdown} Answer

`SHOW server_encoding;`: we expect `UTF8`. Only then are letters like `Ó` and `ñ` counted and compared correctly.
:::

**5.** Why do we write `IF NOT EXISTS` in the commands that prepare the database?

:::{dropdown} Answer

So that repeating the command does no harm: "create it if it does not exist yet". The sheet can be run again and again without stopping on an error.
:::

**6.** Why do we check two numbers after loading a file, and not one?

:::{dropdown} Answer

The number of rows checks that all rows arrived, and the sum, that the values went into the right columns. One number can match even when the load is wrong, for example with the wrong delimiter.
:::

**7.** How is `NULL` different from an empty text `''`, and how do we find each of them?

:::{dropdown} Answer

`NULL`: there is no value. `''`: there is a value, a text of zero characters. `NULL` is found with `IS NULL`, the empty text with `= ''`.
:::

**8.** Why does a date stored as text sort wrongly?

:::{dropdown} Answer

Text is compared character by character from left to right. In the form `DD/MM/YYYY` the day comes first, so the server compares days and hardly ever reaches the year.
:::

## Queries

The raw table is `calls_112_raw`; the clean one, `calls_112`.

**9.** How many rows does the municipality of Oviedo have in the raw table, and how many incidents do they add up to?

:::{dropdown} Answer

```sql
SELECT count(*) AS n_rows, sum(numero_incidencias) AS n_incidents
FROM calls_112_raw
WHERE concejo = 'Oviedo';
```

2,143 rows, 2,356 incidents.
:::

**10.** How many rows of Oviedo in the raw table have no locality recorded?

:::{dropdown} Answer

```sql
SELECT count(*) FROM calls_112_raw WHERE concejo = 'Oviedo' AND localidad = '';
```

331 rows.
:::

**11.** The same question in the clean table. Does the answer match?

:::{dropdown} Answer

```sql
SELECT count(*) FROM calls_112 WHERE municipality = 'Oviedo' AND locality IS NULL;
```

331: it matches. When the rows were copied, the empty texts became `NULL`, and no row was lost.
:::

**12.** What are the first and the last day of calls in Oviedo?

:::{dropdown} Answer

```sql
SELECT min(incident_date) AS first_day, max(incident_date) AS last_day
FROM calls_112
WHERE municipality = 'Oviedo';
```

2013-01-25 and 2026-11-19.
:::

**13.** What does this note show? How many incidents are in the first row?

```sql
SELECT * FROM calls_112
WHERE municipality = 'Oviedo'
ORDER BY incidents DESC, incident_date
LIMIT 5;
```

:::{dropdown} Answer

The five rows of Oviedo with the most incidents; with equal numbers, by date. The first row has 8 incidents; there are two such rows: 2019-12-21 and 2023-11-04.
:::

**14.** How many rows does Oviedo have for 3 November 2019?

:::{dropdown} Answer

```sql
SELECT count(*) FROM calls_112
WHERE municipality = 'Oviedo' AND incident_date = '2019-11-03';
```

11 rows.
:::

**15.** How many incidents were there in Oviedo on 3 November 2019?

:::{dropdown} Answer

```sql
SELECT sum(incidents) FROM calls_112 WHERE municipality = 'Oviedo' AND incident_date = '2019-11-03';
```

18 incidents in 11 rows. We add up incidents with `sum` and count rows with `count(*)`.
:::

**16.** How many rows and how many incidents does the clean table have in total? In one note.

:::{dropdown} Answer

```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents FROM calls_112;
```

32,847 rows and 35,461 incidents – the same two numbers as in the data sheet: nothing was lost in the move to the clean table.
:::
