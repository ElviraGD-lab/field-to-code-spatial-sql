---
title: "Lesson 1.1. How a database works"
---

Where is the height of tower N06 kept, and how do we get to it?

## Where we left off

We are at the very beginning. We have no database yet and the programs are not installed. We have data on the 400 kV line at Puerto de Pajares: a file with 33 towers. And we have a question that is a good place to start: how tall is tower N06?

## What we will do

In this lesson we install nothing and type nothing. We work out how the place where our data will live is organised, and we draw ourselves a map: what a database consists of and how to find one particular number in it.

So that the map is not invented, we look into a database already built on our computer and see its real answers. We will build our own database ourselves, from nothing.

Why the project needs this: all the next steps – create a table, load data, ask a question – are movements on this map. When we know where everything is, commands stop being magic spells.

## Data for this lesson

| What | Value |
|---|---|
| File | `data/towers.csv` in the repository of the book |
| What is in it | the towers of the 400 kV line at Puerto de Pajares, one row – one tower |
| Rows | 33 |
| Columns | 8: `label`, `sections`, `x`, `y`, `ground_z_m`, `height_m`, `slope_deg`, `anchor_candidate` |
| Where from | the Pajares project; tower positions – OpenStreetMap, checked against the PNOA orthophoto and lidar |
| Licence | ODbL 1.0, © OpenStreetMap contributors; «PNOA cedido por © Instituto Geográfico Nacional»; «Obra derivada de MDT02-cob2 2015-2021 CC-BY 4.0 scne.es» |

In this lesson we need four columns:

- `label` – the label of the tower, for example `N06`. Each tower has its own; labels do not repeat.
- `ground_z_m` – the height of the ground at the base of the tower above sea level, in metres.
- `height_m` – the height of the tower itself, in metres.
- `slope_deg` – the slope of the ground under the tower, in degrees.

## Step 1. A number in a file

While the data are in a CSV file, finding the height of N06 is simple: open the file, find the row that starts with `N06`, count across to the right column.

For 33 rows and one person this is enough. The difficulties start later. Anyone can open the file and change it, and nobody checks that a word has not ended up in the height column. Two people cannot edit it at the same time. And the question "which towers are taller than 35 metres in this municipality" already needs two files and manual work.

A database solves this by putting a program between us and the data.

## Step 2. Server and client

This program is called the **server**. In PostgreSQL the server is a program named `postgres`. It runs all the time and waits. Only it opens the files with the data, and only it writes to them. We never open these files.

We work through another program – the **client**. The client sends the server a question and shows the answer. Anything can be a client: `psql`, in which we will type commands; QGIS, when it shows a layer from the database; a program in Python.

The result is a conversation:

```text
client (psql, QGIS, Python)  --- question --->  server (postgres)
client                       <--- answer ----   server
```

The server and the client can be on different computers: the server in the company's server room, the clients on the engineers' desks. We will have both on one computer, our own. This does not change the conversation.

The server has the number of a door on which clients knock – the **port**. For PostgreSQL this is usually 5432. On our computer the server answers on exactly this one.

It works the same way on Mac, Windows and Linux.

## Step 3. What is inside the server

Inside the server the data are arranged in levels, as in a good archive.

```text
server (port 5432)
└── database: spatial_sql
    └── schema: public
        └── table: towers
            ├── row:    label = 'N06'
            └── column: height_m
                └── value: 78.9
```

We go through it from top to bottom.

The **server** holds one or more databases.

A **database** is a separate project. Databases on one server are closed off from each other: when we connect to one, we see only that one. Our database will be called `spatial_sql`.

A **schema** is a division inside a database, like a folder inside a project. Every new database already has a schema called `public`. If we do not name a schema, the table is created in it. For a long time `public` alone will be enough for us.

A **table** is a register of objects of one kind. The table `towers` holds towers and only towers.

A **row** is one object. One row – one tower.

A **column** is one property, shared by all the objects. A column has a name and a type: `height_m` can hold only numbers.

A **value** stands where a row and a column cross.

Now the height of tower N06 has a full address:

| Level | In our case |
|---|---|
| server | our computer, port 5432 |
| database | `spatial_sql` |
| schema | `public` |
| table | `towers` |
| row | the one where `label` equals `N06` |
| column | `height_m` |

## Step 4. A table is not an Excel sheet

Here are the first three towers in alphabetical order and tower N06, as the server shows them:

```text
 label | sections | ground_z_m | height_m | slope_deg 
-------+----------+------------+----------+-----------
 A01   | A        |    1423.75 |     30.8 |       1.8
 A02   | A        |    1393.99 |     36.1 |       8.5
 A03   | A        |     1356.3 |     31.5 |       4.6
(3 rows)
```

And tower N06:

```text
 label | sections | ground_z_m | height_m | slope_deg 
-------+----------+------------+----------+-----------
 N06   | N        |    1139.27 |     78.9 |      10.8
(1 row)
```

It looks like a familiar table, but there is an important difference. In an Excel sheet a row has a number: "the sixth row". In a database table there are no row numbers, and the order of the rows means nothing. The server can return them in any order unless we ask otherwise.

So a row is found not by its place but by a value. We do not need "the sixth row"; we need "the row where `label` equals `N06`". This is what a column with values that do not repeat is for.

A column is found by its name. Note how ours are named: the name includes the unit. `height_m` is a height in metres, `slope_deg` is a slope in degrees. The number 78.9 on its own does not say whether it is metres or feet; the column name does.

## Step 5. What a question looks like

A question to the server is called a **query** and is written in the **SQL** language. Here is ours:

```sql
SELECT height_m
FROM towers
WHERE label = 'N06';
```

We go through it word by word.

- `SELECT` – "choose". After it comes the name of the column we want to see: `height_m`.
- `FROM` – "from". After it comes the name of the table: `towers`.
- `WHERE` – "where". After it comes the condition the server uses to filter rows: `label = 'N06'`, that is, "the label equals N06".
- `'N06'` is in single quotes because it is text, not the name of a column or a table.
- `;` at the end is the full stop of the sentence. It tells the server that the command has ended.

Answer:

```text
 height_m 
----------
     78.9
(1 row)
```

At the top is the column name, under the line is the value, and in brackets is the number of rows in the answer. Tower N06 is 78.9 m tall. It is the tallest tower on our stretch, more than twice as tall as its neighbours.

We compare the query with the address from step 3. `FROM` named the table, `WHERE` the row, `SELECT` the column. And where are the server, the database and the schema? We choose the server and the database once, when we connect. The server fills in the schema itself: as nothing else is said, it is `public`.

We can also name the schema explicitly. The answer is the same:

```sql
SELECT height_m
FROM public.towers
WHERE label = 'N06';
```

Answer:

```text
 height_m 
----------
     78.9
(1 row)
```

## Step 6. Four kinds of commands

Everything we will say to the server falls into four kinds. It is useful to know from the first day which of them are safe.

| Kind | What it does | Main words | Does it change anything? |
|---|---|---|---|
| data definition (DDL for short) | creates, alters and drops tables | `CREATE`, `ALTER`, `DROP` | yes, the structure of the database |
| data manipulation (DML for short) | adds, edits and deletes rows | `INSERT`, `UPDATE`, `DELETE` | yes, the contents of the tables |
| query | asks | `SELECT` | no |
| privileges | decides who may do what | `GRANT`, `REVOKE` | yes, the privileges of the users |

The main consequence: `SELECT` only reads. A query cannot damage anything. We can ask the database as often as we like, without fear.

## Worth knowing

PostgreSQL grew out of a university project. Work on the POSTGRES system began in 1986 at the University of California at Berkeley, led by Professor Michael Stonebraker. It had no SQL language then: two graduate students, Andrew Yu and Jolly Chen, added it in 1994. This is where today's name comes from: Postgres and SQL.

And one more detail that is pleasant for us: among the first uses of POSTGRES, the PostgreSQL documentation names several geographic information systems. Geodata and this database have known each other from the very beginning.

## Programmer's tricks

- **Look where we are standing.** In `psql`, before every command, we see the name of the database we are connected to: `spatial_sql=#`. The habit of glancing at it before a command saves us from half of all misunderstandings.
- **The unit in the column name.** `height_m`, `slope_deg`, `length_m`. A year later we will not have to guess what the unit was.
- **Names in lower case, words joined by underscores.** `ground_z_m`, not `GroundZ`. This is the convention, and it means fewer errors with upper and lower case.
- **`SELECT` first.** Before changing anything, an experienced engineer first uses a query to look at the rows that are about to be changed.

## New terms

| Term | What it is |
|---|---|
| server | the program that stores the data and answers questions |
| client | a program that asks the server questions and shows the answers |
| port | the number by which a client finds the server on a computer; for PostgreSQL usually 5432 |
| database | a separate set of data on the server, one project |
| schema | a division inside a database; `public` by default |
| table | a set of objects of one kind |
| row | one object |
| column | one property, with a name and a type |
| value | what stands where a row and a column cross |
| query | a question to the server in the SQL language |
| SQL | the language used to talk to a database |

## Possible errors

All four cases were obtained on our server.

**We connected to the wrong database.** The table is in one database, and we ask in another:

```text
ERROR:  relation "towers" does not exist
LINE 1: SELECT height_m FROM towers WHERE label = 'N06';
                             ^
```

`relation` is what the server calls a table. It is saying: there is no such table here. The arrow `^` shows the place. The fix: look at which database we are connected to, and connect to the right one.

**An attempt to look into a neighbouring database.** Databases are closed off from each other, and the full name with the database does not help:

```text
ERROR:  cross-database references are not implemented: "spatial_sql.public.towers"
```

The fix is the same: connect to the database where the table is.

**A mistake in the column name.** We wrote `height` instead of `height_m`:

```text
ERROR:  column "height" does not exist
LINE 1: SELECT height FROM towers WHERE label = 'N06';
               ^
HINT:  Perhaps you meant to reference the column "towers.height_m".
```

The server not only showed the place; in the `HINT` line it also suggested which column we probably meant. Server messages are worth reading to the end.

**An error with no message.** We wrote the label in lower case, `'n06'`:

```text
 height_m 
----------
(0 rows)
```

There is no error, but there is no answer either: zero rows. For the server `N06` and `n06` are different text. This is the most treacherous case, because the server does not complain about anything. The rule: an empty answer is a reason to check the condition, not to conclude that "there are no such towers".

## What we can do now

- Give the full address of any value in the database: server → database → schema → table → row and column → value.
- Find a row by a value, not by its place: "the row where `label` equals `N06`", not "the sixth row".
- Read a simple query word by word: `SELECT` – which column, `FROM` – from which table, `WHERE` – which rows.
- Tell a query that only reads (`SELECT`) from commands that change the database (`CREATE`, `INSERT`, `UPDATE`, `DELETE`, `DROP`, `GRANT`).

This lesson has added nothing to the database or to the record sheet of each span: we do not have our own database yet.

## With your own data

Take any table of your own: wells, chainage points, poles, plots. Fill in the same address for one value from it.

| Level | In your case |
|---|---|
| server | your computer |
| database | the name of your project, in lower case, for example `my_project` |
| schema | `public` |
| table | the name of the kind of object, in the plural: `wells`, `plots` |
| row | by which column do you recognise an object? Its values must not repeat |
| column | the name of the property with its unit: `depth_m` |

If your data have no column by which an object can be recognised without error, this is the first thing to fix before loading them into a database.

## Three questions to think about

**1. Why do we not open the database files ourselves, as we open a CSV?**

:::{dropdown} Answer
Because only the server works with them. This way it can check every record, serve many clients at the same time and take responsibility for the data not being damaged. If anyone could edit the files, none of these promises could be kept.
:::

**2. The query `SELECT height_m FROM towers WHERE label = 'N06';` names neither the server, nor the database, nor the schema. How does the server know where to look?**

:::{dropdown} Answer
We chose the server and the database earlier, when we connected: a client connects to one server and to one database. The server filled in the schema itself: if it is not named, it is `public`.
:::

**3. Why can we not ask for "the sixth row of the table"?**

:::{dropdown} Answer
In a database table the rows have no numbers and no fixed order. A row is found by a value: "the one where `label` equals `N06`". This is why a table needs a column with values that do not repeat.
:::

## Three exercises

Our programs are not installed yet, so all three exercises are on paper.

**1. What is the slope of the ground under tower S04? Write down the full address of this value and the query that returns it.**

:::{dropdown} Answer
Address: server – our computer, port 5432; database `spatial_sql`; schema `public`; table `towers`; the row where `label` equals `S04`; column `slope_deg`.

```sql
SELECT slope_deg
FROM towers
WHERE label = 'S04';
```

Answer:

```text
 slope_deg 
-----------
      24.7
(1 row)
```

The slope is 24.7°.
:::

**2. Sort these commands into the four kinds: `CREATE TABLE`, `SELECT`, `UPDATE`, `GRANT`, `DROP TABLE`, `INSERT`. Which of them changes nothing?**

:::{dropdown} Answer
Data definition: `CREATE TABLE`, `DROP TABLE`. Data manipulation: `UPDATE`, `INSERT`. Query: `SELECT`. Privileges: `GRANT`. Only `SELECT` changes nothing.
:::

**3. Using the table from step 4, find the height of the ground at the base of tower A02. Which word of the query is responsible for choosing the row, and which for choosing the column?**

:::{dropdown} Answer
1393.99 m: the row where `label` equals `A02`, the column `ground_z_m`. `WHERE` chooses the row, `SELECT` the column.
:::

## Sources

1. PostgreSQL 18 Documentation, "1.2. Architectural Fundamentals" – https://www.postgresql.org/docs/18/tutorial-arch.html
2. PostgreSQL Documentation, "Managing Databases: Overview" – https://www.postgresql.org/docs/18/manage-ag-overview.html
3. PostgreSQL Documentation, chapter "Data Definition", sections "Schemas" and "Privileges" – https://www.postgresql.org/docs/current/ddl-schemas.html ; https://www.postgresql.org/docs/18/ddl-priv.html
4. PostgreSQL 18 Documentation, "A Brief History of PostgreSQL" – https://www.postgresql.org/docs/18/history.html

Pages checked 01.12.2026. The server's answers were obtained on PostgreSQL 18.6.

Data on towers: the Pajares project; they contain information from OpenStreetMap, © OpenStreetMap contributors (ODbL 1.0); «PNOA cedido por © Instituto Geográfico Nacional». Ground heights and slopes: «Obra derivada de MDT02-cob2 2015-2021 CC-BY 4.0 scne.es».
