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

**15.** How many different localities are recorded in Oviedo?

:::{dropdown} Answer
```sql
SELECT count(DISTINCT locality) FROM calls_112 WHERE municipality = 'Oviedo';
```

147 different localities. Within one municipality the locality name and the place are the same thing.
:::

**16.** How many rows does the clean table have in total, and how many different municipalities are in it? In one note.

:::{dropdown} Answer
```sql
SELECT count(*) AS n_rows, count(DISTINCT municipality) AS n_municipalities FROM calls_112;
```

32,847 rows and 78 municipalities.
:::

## Spot the error

The server ran every note without an error. Let us find why the result is not the right one.

**17.** Question: "how many rows are there in Oviedo?". The answer is 0.

```sql
SELECT count(*) FROM calls_112 WHERE municipality = 'oviedo';
```

:::{dropdown} Answer
In the data the municipality is written `Oviedo`, with a capital letter. Text is compared letter for letter: `'oviedo'` finds nothing. The right form is `municipality = 'Oviedo'`: 2,143 rows.
:::

**18.** Question: "the first day of calls in Oviedo". The answer is `01/01/2018`.

```sql
SELECT min(fecha) AS first_day FROM calls_112_raw WHERE concejo = 'Oviedo';
```

:::{dropdown} Answer
`fecha` in the raw table is text, and `min` picks the "smallest" text by its first characters. We take the date from the clean table:

```sql
SELECT min(incident_date) AS first_day FROM calls_112 WHERE municipality = 'Oviedo';
```

2013-01-25.
:::

**19.** A table of water level readings. The server accepted a row without a reading, although we thought `CHECK` would not let it in.

```sql
CREATE TABLE readings (
    station  text    NOT NULL,
    read_on  date    NOT NULL,
    level_cm integer CHECK (level_cm >= 0)
);
```

:::{dropdown} Answer
`CHECK` refuses a row only when the condition is **false**. For `NULL`, the condition `level_cm >= 0` gives "unknown", and the row gets through. If the reading is required, `NOT NULL` is added to `CHECK`:

```sql
level_cm integer NOT NULL CHECK (level_cm >= 0)
```
:::

**20.** Question: "how many rows are there in Oviedo?". The answer is 1,812.

```sql
SELECT count(locality) AS n_rows FROM calls_112 WHERE municipality = 'Oviedo';
```

:::{dropdown} Answer
`count(locality)` counts only the rows that have a locality. The rows without one, 331, were left out. The number of rows comes from `count(*)`: 2,143.
:::

## A task like at work

A colleague has sent a piece of the log of the water level sensors on the river Nalón and asks us to set up a table for it in the database. The data is invented for the task, but it is shaped the way real data often is:

```text
station;date;level_cm
NAL-01;03/11/2019;212
NAL-01;04/11/2019;
NAL-02;03/11/2019;-5
NAL-02;03/11/2019;198
```

**21.** We design the table: column names, types and rules. We decide what to do with the empty reading and with the negative number, and what to do with two readings of one station on one day. We write `CREATE TABLE` and one note `INSERT … VALUES` for the first line of the log.

A good answer: the date is stored as `date`, the station and the date are required, every decision about the empty and the negative reading has a reason, and the question about two readings on one day is not lost: it is put to the colleague.

:::{dropdown} Answer
For example:

```sql
CREATE TABLE water_levels (
    station  text    NOT NULL,
    read_on  date    NOT NULL,
    level_cm integer
);

INSERT INTO water_levels (station, read_on, level_cm)
VALUES ('NAL-01', '2019-11-03', 212);
```

The empty reading is `NULL`: the sensor gave no value, and that is more honest than a zero. So `level_cm` has no `NOT NULL`. The negative number can be a sensor error or a legitimate level below the zero of the gauge: that is a question for the colleague, not for us; until there is an answer, we do not add the rule `CHECK (level_cm >= 0)`, or we would lose a row that may be right. The two readings of station `NAL-02` on 03/11/2019 are also a question: a repeat, two measurements at different times, or an error? If there are several measurements a day, the table needs a column with the time.
:::
