---
title: "Lesson 1.1. What a database is"
site:
  hide_footer_links: true
---

In this lesson we install nothing. All we need is a browser. We will understand one thing: what a database is and how we talk to it. Everything else in the book will grow out of this picture.

## First, an ordinary file

All our lives we have worked with files: CSV, shapefile, a survey table. We take our real file – the 112 Asturias calls about trees and power lines. We open it straight in the browser:

```text
https://raw.githubusercontent.com/ElviraGD-lab/field-to-code-spatial-sql/main/data/sepa_112_trees_powerlines_2012_2026.csv
```

The browser shows plain text. CSV is exactly that, text: one line is one record, and the values inside a line are separated by a sign. Here it is a semicolon. The first line holds the column names:

```text
Fecha;Concejo;Localidad;Tipo de incidencia;Número de incidencias
```

Date, municipality, locality, incident type and how many such incidents there were.

We find one day on the page – 28 October 2018, when the snow was breaking trees. Search on the page is Cmd + F on Mac, Ctrl + F on Windows and Linux. We search for:

```text
28/10/2018;Lena;CAMPOMANES
```

Three lines are found. This is Campumanes in the municipality of Lena; in the data its name is written as `CAMPOMANES`.

```text
28/10/2018;Lena;CAMPOMANES;Caída de tendido eléctrico o poste;1
28/10/2018;Lena;CAMPOMANES;Caída de árbol;2
28/10/2018;Lena;CAMPOMANES;Árbol o rama sobre vía o vehículo;2
```

In the second line: on that day trees fell in Campumanes, and 2 incidents were recorded. This number will be our example for the whole lesson.

We found it in a second, because we knew what to look for. Now imagine a harder question: on which day, over all the years, were there the most incidents? For this we need to go through all 32,847 lines, add up the numbers by day and compare the days with each other. By eye this is impossible.

And this is not the file's only trouble. The file checks nothing: we can write a word into the number column, or 31 February into the date, and it says nothing. The file understands nothing: for it `28/10/2018` is just eight digits and two slashes; it does not know that this is a date. And if two people work with the file, a month later each has their own copy, and nobody can say which one is right.

We need someone who will keep the data, look after them and answer questions.

## The archive and the archivist

Imagine an archive. The folders and registers lie on shelves, but we do not go to the shelves ourselves. We write the archivist a note: "Please bring me this." The archivist finds what is needed, checks it and brings back the answer.

A database works in exactly the same way.

- **The archivist is the server.** A program that runs all the time and waits for questions. Our server is called PostgreSQL. It has no window; it works unseen, in the background. Only it opens its data files, and so it can take responsibility for them: it checks every record and does not let the data be damaged.
- **The note is a query.** It is written in the SQL language.
- **The answer** comes back as a small table.

We never open the database files ourselves, just as we do not go to the shelves of the archive.

## A window to the archivist: the client

To write the note and read the answer, we need one more program. It is called a client. The client itself stores nothing; it is just a window to the server.

There can be many clients, and they all talk to the server in the same way – in SQL:

- **DBeaver** – the window in which engineers write queries and see answers. We will work with it most of all.
- **QGIS** – it is a client too when it shows a layer from the database.
- **Python** – a script can ask the database by itself.
- **psql** – a command-line client, installed together with PostgreSQL.

![Fig. 1. One server and several clients. The clients ask questions in SQL and show the answers; the server stores the databases and answers.](../../images/ch01/01-01-a-server-clients.svg)

In a company the server usually stands on a separate computer, and the clients on the engineers' desks. An engineer opens a layer in QGIS, a colleague writes a query in DBeaver, and at night a Python script picks up the new records. There are three clients and one archivist, so everyone has the same data. We will have the server and the client on one laptop, but this does not change the conversation.

## A note in SQL

Here is the note that returns our number – 2 fallen trees in Campumanes on 28 October 2018:

```sql
SELECT incidents
FROM calls_112
WHERE incident_date = '2018-10-28'
  AND municipality = 'Lena'
  AND locality = 'CAMPOMANES'
  AND incident_type = 'Caída de árbol';
```

It reads almost like an ordinary sentence. We go through it word by word.

- `SELECT incidents` – "show the column `incidents`", that is, the number of incidents.
- `FROM calls_112` – "from the table `calls_112`". This is what we will call the table of 112 calls when we put it in the database.
- `WHERE` – "where". Next come the conditions: which rows we need.
- `incident_date = '2018-10-28'` – the date equals 28 October 2018. In SQL a date is written like this: year, month, day.
- `AND` – "and". A row must pass all the conditions at once.
- Text and dates stand in single quotes: `'Lena'`. This is how the server tells a value from the name of a column.
- `;` at the end – like the full stop of a sentence: the note is finished.

We will give the columns in the database our own names, in English: `incident_date` instead of `Fecha`, `incidents` instead of `Número de incidencias`. Names with spaces and accents are awkward to work with; more on this in the lesson where we load the file.

What happens when we send the note? It always travels the same path:

![Fig. 2. The path of one query: from the client to the server and back.](../../images/ch01/01-01-b-query-path.svg)

The client sends the text to the server. The server searches its data and returns the answer. The client shows it to us. The answer always looks like a table:

```text
 incidents
-----------
         2
(1 row)
```

At the top is the column name, under the line the value, and at the bottom the number of rows in the answer. This is the same number we found by eye. Only now the server found it, by a condition, and it will find any other one among the 32,847 rows just as quickly.

And if there are no matching rows? Then the answer is empty:

```text
 incidents
-----------
(0 rows)
```

This is not an error; it is an honest answer: there are no such rows. But an empty answer is always worth checking again. If we write `'LENA'` instead of `'Lena'`, the answer is empty too, even though there were incidents in Lena. For the server this is simply different text.

## How the server finds a row

There is one important difference from Excel here. In Excel every row has a number. In a database table there are no row numbers, and the order of the rows means nothing. The server finds a row by its values: "the one where the date is such-and-such and the municipality is such-and-such".

We look at how many values our row needs:

| What we gave | How many rows match |
|---|---|
| only the date, 28.10.2018 | 227 |
| the date and the municipality Lena | 15 |
| the date, Lena and CAMPOMANES | 3 |
| the date, Lena, CAMPOMANES and the type "Caída de árbol" | 1 |

Only all four values together point to one single row. This is why our note has four conditions. We remember this: the question "by what do we recognise a row" is one of the main ones in the design of any database, and we will come back to it.

## What we understood

A database is an archive with an archivist. The archivist is the PostgreSQL server: it keeps the data, looks after them and answers. We talk to it through a client, for example DBeaver. We write our questions in the SQL language, and the answer always comes as a table. The server finds a row not by its number but by its values.

A `SELECT` note only reads. We can ask the database as often as we like: a question cannot damage it.

## Programmer's tricks

Names in a database are written in small letters, with words joined by underscores: `incident_date`, not `Fecha de incidente`. Without spaces, accents and capital letters there are far fewer errors.

If a number has a unit, it is written right in the column name: `height_m`, `area_ha`, `length_km`. A year later nobody will have to guess whether it is metres or feet.

And the main habit of an experienced engineer: before changing or deleting anything, first look with a `SELECT` query at the rows it will touch.

## Worth knowing

PostgreSQL grew out of a university project. Work on the POSTGRES system began in 1986 at the University of California at Berkeley, led by Professor Michael Stonebraker. It had no SQL language then. Two graduate students, Andrew Yu and Jolly Chen, added it in 1994. This is where today's name comes from: Postgres plus SQL.

And among the first uses of POSTGRES the documentation names several geographic information systems. Geodata and this database have known each other from the very beginning [1].

## Possible errors

The server reports errors itself, and any client shows their text. Here are the two that come up most often in the first days.

**No such table.** The server says:

```text
ERROR:  relation "calls_112" does not exist
```

`relation` is what the server calls a table. So we made a mistake in the name or connected to the wrong database.

**An empty answer without a single word.** We wrote `'lena'` in small letters and got `(0 rows)`. The server does not complain, because from the point of view of SQL the query is correct. There is simply no such text in the data. This error is the most treacherous, because nothing is said about it.

## Three questions

**1. Why do we never open the database files ourselves, as we open a CSV?**

:::{dropdown} Answer
Only the server works with them. Only this way can it check every record, serve many clients at once and take responsibility for the data not being damaged.
:::

**2. QGIS, DBeaver and a Python script ask the same database. Why do all three have the same data?**

:::{dropdown} Answer
Because all three are clients of one server. Only the server stores the data, and the clients only ask questions and show answers. There are no copies; there is one truth.
:::

**3. Why did it take four conditions to point to one row of the 112 table?**

:::{dropdown} Answer
The server finds a row by its values, not by a number. On one day in one place there can be several incident types, and one municipality has many localities. Only the date, the municipality, the locality and the type together point to one row.
:::

## Exercise

We find in the file how many "Caída de tendido eléctrico o poste" (fallen wire or pole) incidents are recorded in Campumanes on 28 October 2018, and we write a note that returns this number.

:::{dropdown} Answer
In the file it is the line `28/10/2018;Lena;CAMPOMANES;Caída de tendido eléctrico o poste;1` – one incident. The note:

```sql
SELECT incidents
FROM calls_112
WHERE incident_date = '2018-10-28'
  AND municipality = 'Lena'
  AND locality = 'CAMPOMANES'
  AND incident_type = 'Caída de tendido eléctrico o poste';
```

The server returns one row with the value 1. Only the last condition is different – the incident type.
:::

## Sources

1. PostgreSQL 18 Documentation, "A Brief History of PostgreSQL" – https://www.postgresql.org/docs/18/history.html
2. PostgreSQL 18 Documentation, "Architectural Fundamentals" – https://www.postgresql.org/docs/18/tutorial-arch.html
3. Harvard, CS50's Introduction to Databases with SQL, Lecture 0: Querying – https://cs50.harvard.edu/sql/notes/0/
4. *Introduction to PostGIS*, "Introduction" – https://postgis.net/workshops/postgis-intro/introduction.html

Data: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» The numbers in the lesson were calculated from this table on 10.12.2026.
