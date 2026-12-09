---
title: "Lesson 1.1. How a database works"
---

Where in a database will one real number live – and how do we get to it?

We are at the very beginning: we have no database, and the programs are not installed. But we do have a real file – the incidents of the 112 Asturias service related to trees and power lines, from 2012 to 2026. Before installing anything, it is worth understanding where such data are put and how they are queried afterwards. Everything we will do next – create tables, load files, ask questions – is movement on one and the same map. Once the map is in our head, commands stop being magic spells: it is clear where we stand and where we are going.

So that the map is not abstract, we take one number. On 28 October 2018, the day of the early wet snow, the 112 service recorded two "fallen tree" incidents in Campomanes (municipality of Lena). Right now this number lies in a file. We will follow how it will live in a database: who keeps it, at which address it lies, and how to ask for it.

One picture will serve us for the whole lesson: a database is an archive with an archivist. The folders and registers are laid out on shelves, but we do not go to the shelves. We write the archivist a note – "give me this" – and the archivist finds it, checks it and brings back the answer. The archivist is the server; the note is a query in the SQL language.

In this lesson we install nothing. A browser, a pencil and our head are enough.

## A number in a file

The file is called `sepa_112_trees_powerlines_2012_2026.csv` and lies in the `data/` folder of the book's repository. It is an extract that the Asturias emergency service (SEPA) made on request on 19 November 2026: it has 32,847 rows – how many incidents of which type there were on which day, in which municipality (concejo) and in which locality (localidad). They may be used with the attribution «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.», keeping in mind that these are calls to 112, not verified damage.

We open the file straight in the browser:

```text
https://raw.githubusercontent.com/ElviraGD-lab/field-to-code-spatial-sql/main/data/sepa_112_trees_powerlines_2012_2026.csv
```

The browser shows plain text. CSV is exactly that, text: each line is one record, and the values are separated by a sign. Here the sign is a semicolon, and the first line holds the column names:

```text
Fecha;Concejo;Localidad;Tipo de incidencia;Número de incidencias
```

Date, municipality, locality, incident type, number of incidents. We find our day with a search on the page (Cmd + F on Mac, Ctrl + F on Windows and Linux):

```text
28/10/2018;Lena;CAMPOMANES
```

Three lines in a row are found – three different types of incident in Campomanes on that day:

```text
28/10/2018;Lena;CAMPOMANES;Caída de tendido eléctrico o poste;1
28/10/2018;Lena;CAMPOMANES;Caída de árbol;2
28/10/2018;Lena;CAMPOMANES;Árbol o rama sobre vía o vehículo;2
```

Our number is in the second: "fallen tree", 2. Now we search for `28/10/2018;Lena;;`. We find lines where there is nothing between `Lena` and the incident type: the operator did not record the locality. There are many such lines in the file, and this is worth remembering – an empty place is information too, and a database must know how to deal with it.

We found the number in a second, because we knew what to look for. But if we ask the file a harder question, we immediately hit its limits. The file checks nothing: we can write a word into the number column, or "31/02/2019" into the date, and it says nothing, and the error surfaces a month later in a report. The file understands nothing: for it `28/10/2018` is eight digits and two slashes; it does not know that this is a date and that it comes after `27/10/2018`. The question "how many incidents were there in each municipality during the storm" needs us to go through all 32,847 lines and add up, and the question "where is this on the map" also needs a second dataset, with the municipal boundaries. And if two people work with the file, a month later each has their own copy and nobody can say which one is right.

So we need someone who will keep the data, understand them and answer questions. This is the database server.

## Who keeps the data: server and client

The server is a program. In PostgreSQL it is called `postgres`. It runs all the time and waits for questions. Only it opens its data files, and only it writes to them; we never touch these files – just as we do not go to the shelves of the archive. This is why the server can keep its promises: check every record, so that a word does not get into a number column; serve many people at the same time; prevent the data from being damaged.

We, in turn, talk to the server through another program – a client. The client sends a question and shows the answer, and anything can be a client. DBeaver, in which engineers write SQL. QGIS, when it shows a layer from the database. A Python script. Or `psql` – a command-line client that is installed together with PostgreSQL. The conversation is always the same: the client sends a question in SQL, and the server answers.

![Fig. 1. One server and several clients: the clients ask questions in SQL and show the answers; the server stores the databases and answers.](../../images/ch01/01-01-a-server-clients.svg)

The server and the clients can be on different computers: the server in the company's server room, the clients on the engineers' desks. We will have both on one laptop, but this does not change the conversation.

For a client to find the server, it needs to know four things: which computer the server is on (host; our own computer is called `localhost`), which door to knock on (port; for PostgreSQL usually 5432), who is asking (user – what they may do depends on this) and which database we are working with (database). It works the same way on Mac, Windows and Linux.

We test ourselves on three cases from an ordinary working week. An engineer opens a layer of municipalities from the company database in QGIS. A colleague writes a query in DBeaver on their laptop to the same database. A Python script picks up new records from it every night. Where is the server here, and where are the clients? There is one server – the company's PostgreSQL. QGIS, DBeaver and the script are three clients. They are different, but they ask the same archivist, and so all three have the same data. That is the whole point: many clients, one truth.

## The address of one number

Now we look inside the server. The data there are arranged in levels, as in a good archive: building, department, cabinet, register, line, column. For our number it will look like this:

```text
server (localhost, port 5432)
└── database: pajares
    └── schema: public
        └── table: calls_112
            ├── row:    incident_date = 2018-10-28, municipality = 'Lena',
            │           locality = 'CAMPOMANES', incident_type = 'Caída de árbol'
            └── column: incidents
                └── value: 2
```

We go through it from top to bottom. The server holds one or more databases. A database is a separate project, and databases on one server are closed off from each other: when we connect to one, we see only that one. We will call our database `pajares`. Inside a database there are divisions – schemas, like departments in an archive. Every new database already has a schema called `public`, and if we do not name a schema, everything is created in it.

Next comes the table, a register of objects of one kind. The table `calls_112` will hold 112 records and only them. A row of the table is one record: how many incidents of one type there were on one day in one place. A column is one property, shared by all the rows, and a column has not only a name but also a type. `incidents` can hold only whole numbers, `incident_date` only dates. This is where the main border between a table and a file runs: a table knows what is in it. Where a row and a column cross stands a value – our number 2.

We will give the columns in the database our own names, in English, in lower case and with underscores. The names in the file have spaces and accents (`Número de incidencias`), and such names are awkward in SQL – we would have to put them in quotes every time. It will come out like this: `Fecha` becomes `incident_date` with the type "date", `Concejo` becomes `municipality`, `Localidad` becomes `locality` (it can be empty), `Tipo de incidencia` becomes `incident_type`, and `Número de incidencias` becomes `incidents`, a whole number.

And one more difference from familiar Excel, perhaps the most important one. In Excel a row has a number: our line in the file is the 9,413th. In a database table there are no row numbers, and the order of the rows means nothing: unless we ask for sorting, the server is free to return the rows in any order. So a row is found not by its place but by its values – "the one where the date is such-and-such and the municipality is such-and-such". A column is found by its name.

We try to write down the full address of our number. The server is our computer, `localhost`, port 5432. The database is `pajares`. The schema is `public`. The table is `calls_112`. The column is `incidents`. And the row?.. This is where it gets interesting. One date is not enough: on 28 October 2018 the table has 227 rows. The date and the municipality are not enough: Lena has 15 rows on that day. Even with the locality, three rows remain – the three incident types we saw in the browser. Only all four values together – date, municipality, locality and type – point to one single row. We remember this observation: the question "by what do we recognise a row" is one of the main ones in the design of any database, and we will come back to it.

## How to ask for the number: a query

The note to the archivist is called a query and is written in the SQL language. Here is the query that returns our number:

```sql
SELECT incidents
FROM calls_112
WHERE incident_date = '2018-10-28'
  AND municipality = 'Lena'
  AND locality = 'CAMPOMANES'
  AND incident_type = 'Caída de árbol';
```

It reads almost like a sentence: "choose (`SELECT`) the number of incidents from (`FROM`) the table `calls_112`, where (`WHERE`) the date is 28 October 2018, and (`AND`) the municipality is Lena, and the locality is Campomanes, and the type is fallen tree". `AND` requires a row to pass all four conditions at once. Text stands in single quotes – this is how the server tells the value `'Lena'` from the name of a column. We write the date as `'2018-10-28'`, year-month-day: this is the convention in SQL, and any server will understand it. The semicolon at the end is like the full stop of a sentence: the command is finished.

We put the query next to the address. `FROM` named the table, `WHERE` the row, `SELECT` the column. And where are the server, the database and the schema? We choose the server and the database once, when we connect, and the server fills in the schema itself: as we did not name it, it is `public`.

What happens when the client sends this query? It travels a path of five steps:

![Fig. 2. The path of one query: from the client to the server and back.](../../images/ch01/01-01-b-query-path.svg)

The client takes the text of the query and sends it to the server – to the address and port we gave when we connected. The server runs the query in the database we connected to and returns the answer: a small table or an error message. The client shows the answer. Every question we ask the database, simple or complex, travels this path.

The server also answers with a table – of one column and one row:

```text
 incidents 
-----------
         2
(1 row)
```

At the top is the column name, under the line the value, and at the bottom the number of rows in the answer. This is the same number we found by eye. The difference is that now the server found it, by a condition – and it will find any other one among the 32,847 rows in the same way. And if there are no such rows? We ask about the same day and the same place, but about the type "tree or branch on a power line" – `'Árbol o rama sobre tendido eléctrico'`. In the browser there is no such line for Campomanes, and the server honestly answers with an empty table:

```text
 incidents 
-----------
(0 rows)
```

This is not an error. It is an answer: there are no matching rows. But an empty answer is always worth checking again. If we write `'LENA'` instead of `'Lena'`, the answer will be just as empty – for the server this is different text – even though there were incidents in Lena.

A query only asks. But we talk to the server not only with questions, and it is useful to tell four kinds of commands apart from the first day. Some describe the structure of the database – they create, alter and drop tables: `CREATE`, `ALTER`, `DROP`. Others change the contents – they add, edit and delete rows: `INSERT`, `UPDATE`, `DELETE`. Others again hand out privileges – who may do what: `GRANT`, `REVOKE`. And only the fourth kind, `SELECT` queries, changes nothing. From this follows a simple and very useful consequence: we can ask the database as often as we like, without fear – a query cannot damage it. But `DROP TABLE calls_112;` drops the whole table, with all its rows – commands like that are run only when we are sure we want it.

## What we know now

A file stores data but does not understand them or check them. A database puts a server between us and the data – an archivist who keeps, checks and answers. We talk to it through clients: DBeaver, QGIS, Python – and to connect, a client needs the address, the port, the user and the database.

Every value in a database has a full address: server → database → schema → table → row → column. A column is found by its name, a row by its values, and sometimes this takes several columns together. A question to the database is an SQL query, and it only reads.

The words we learnt today:

| Command | What it does | Example |
|---|---|---|
| `SELECT` | which columns to show in the answer | `SELECT incidents` |
| `FROM` | from which table | `FROM calls_112` |
| `WHERE` | which rows to keep | `WHERE municipality = 'Lena'` |
| `AND` | joins conditions: all of them must be met | `AND locality = 'CAMPOMANES'` |

We write text and dates in single quotes, and end a command with a semicolon.

And three things worth remembering for good. A row is found by its values, not by its number – there is no "ninth row" in a database. `SELECT` is safe; care is needed with `DROP`, `DELETE` and `UPDATE`. An empty answer does not mean "there is no such thing"; it is a reason to check the condition.

## Programmer's tricks

Before running a command, it is worth glancing at which database the client is connected to. Half of all beginners' misunderstandings are a query sent "to the wrong database".

Names in a database are in lower case, with words joined by underscores: `incident_date`, not `Fecha de incidente`. Without spaces, accents and capital letters there are noticeably fewer errors. And if a number has a unit, it is written right in the name: `height_m`, `area_ha`, `length_km` – a year later we will not have to guess what it was measured in.

And a habit that marks an experienced engineer: before changing or deleting anything, first look with a `SELECT` query at the rows it will touch.

## Worth knowing

PostgreSQL grew out of a university project. Work on the POSTGRES system began in 1986 at the University of California at Berkeley, led by Professor Michael Stonebraker. It had no SQL language then – two graduate students, Andrew Yu and Jolly Chen, added it in 1994. This is where today's name comes from: Postgres plus SQL. And among the first uses of POSTGRES the documentation names several geographic information systems, so geodata and this database have known each other from the very beginning.

## Possible errors

The PostgreSQL server reports errors itself, and any client shows their text. Here are the ones that come up most often in the first days.

If there is no such table – we are connected to the wrong database or made a mistake in the name – the server says:

```text
ERROR:  relation "calls_112" does not exist
LINE 1: SELECT incidents FROM calls_112 WHERE municipality = 'Lena';
                              ^
```

`relation` is what the server calls a table, and the arrow `^` shows where it stumbled. We check which database we are connected to, and the table name.

If we try to reach a neighbouring database by writing its name in front of the table, the server refuses – databases are closed off from each other:

```text
ERROR:  cross-database references are not implemented: "pajares.public.calls_112"
```

There is only one way out – connect to the database where the table is.

If we make a mistake in a column name, for example write `incident` instead of `incidents`, the server not only shows the place but also suggests what we most likely meant:

```text
ERROR:  column "incident" does not exist
LINE 1: SELECT incident FROM calls_112 WHERE municipality = 'Lena';
               ^
HINT:  Perhaps you meant to reference the column "calls_112.incidents".
```

So server messages are worth reading to the end, to the `HINT` line.

And the most treacherous error is the one the server says nothing about. We wrote `'lena'` in lower case and got an empty answer, `(0 rows)`, without a single word of reproach. For the server `Lena` and `lena` are different text.

## New terms

| Term | What it is |
|---|---|
| server | the program that stores the data and answers questions |
| client | a program that asks the server questions and shows the answers |
| host | the computer the server runs on; our own computer is `localhost` |
| port | the number by which a client finds the server; for PostgreSQL usually 5432 |
| database | a separate project on the server |
| schema | a division inside a database; `public` by default |
| table | a set of records of one kind |
| row | one record |
| column | one property, with a name and a type |
| data type | which values a column can store: numbers, dates, text |
| value | what stands where a row and a column cross |
| query | a question to the server in the SQL language |

## With your own data

Take any table of your own – wells, chainage points, towers, plots, a measurement log – and write down the full address of one of its values: what you would call the database (`my_project`), the table (in the plural: `wells`, `plots`), the column (with its unit, if it has one: `depth_m`). And then the most interesting part: by which columns do you recognise one record without error? If this takes many columns, or there are not enough of them at all, that is the first thing to think about before putting the data into a database.

## Three questions to think about

**1. Why do we never open the database files ourselves, as we open a CSV?**

:::{dropdown} Answer
Because only the server works with them. Only this way can it check every record, serve many clients at the same time and take responsibility for the data not being damaged. If anyone could edit the files, none of these promises could be kept.
:::

**2. The query names neither the server, nor the database, nor the schema. How does the server know where to look?**

:::{dropdown} Answer
We chose the server and the database when we connected: a client connects to one server and to one database. The server filled in the schema itself – if it is not named, it is `public`.
:::

**3. Why did it take four columns to point to one row of the 112 table?**

:::{dropdown} Answer
A row is found by its values. On one day in one place there can be several incident types, and one municipality has many localities. Only the date, the municipality, the locality and the type together point to one row.
:::

## Three exercises

We have no programs yet, so the exercises are on paper and with the file in the browser.

**1. Find in the file how many "Caída de tendido eléctrico o poste" (fallen wire or pole) incidents are recorded in Campomanes on 28.10.2018. Write down the full address of this value and the query that returns it.**

:::{dropdown} Answer
In the file it is the line `28/10/2018;Lena;CAMPOMANES;Caída de tendido eléctrico o poste;1` – one incident. Address: our computer, port 5432; database `pajares`; schema `public`; table `calls_112`; the row where the date is 28.10.2018, the municipality Lena, the locality CAMPOMANES, the type Caída de tendido eléctrico o poste; column `incidents`.

```sql
SELECT incidents
FROM calls_112
WHERE incident_date = '2018-10-28'
  AND municipality = 'Lena'
  AND locality = 'CAMPOMANES'
  AND incident_type = 'Caída de tendido eléctrico o poste';
```

The server returns one row with the value 1.
:::

**2. Sort these commands into the four kinds: `CREATE TABLE`, `SELECT`, `UPDATE`, `GRANT`, `DROP TABLE`, `INSERT`. Which of them changes nothing?**

:::{dropdown} Answer
`CREATE TABLE` and `DROP TABLE` describe the structure of the database, `UPDATE` and `INSERT` change its contents, `GRANT` hands out privileges, and `SELECT` is a query. Only `SELECT` changes nothing.
:::

**3. What does this query return, and why?**

```sql
SELECT incidents
FROM calls_112
WHERE municipality = 'LENA';
```

:::{dropdown} Answer
An empty table, `(0 rows)`. In the data the municipality is written as `Lena`, and for the server `LENA` is different text. Here an empty answer means not "nothing happened in Lena" but "the condition is written wrongly".
:::

## Sources

1. PostgreSQL 18 Documentation, "1.2. Architectural Fundamentals" – https://www.postgresql.org/docs/18/tutorial-arch.html
2. PostgreSQL 18 Documentation, "Managing Databases: Overview" – https://www.postgresql.org/docs/18/manage-ag-overview.html
3. PostgreSQL 18 Documentation, "Data Definition": "Schemas" and "Privileges" – https://www.postgresql.org/docs/18/ddl-schemas.html ; https://www.postgresql.org/docs/18/ddl-priv.html
4. PostgreSQL 18 Documentation, "A Brief History of PostgreSQL" – https://www.postgresql.org/docs/18/history.html
5. Harvard, CS50's Introduction to Databases with SQL, Lecture 0: Querying – https://cs50.harvard.edu/sql/notes/0/
6. *Introduction to PostGIS*, "2. Introduction" – https://postgis.net/workshops/postgis-intro/introduction.html

Pages checked 06.12.2026. Server messages – PostgreSQL 18.7.

Data: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.»
