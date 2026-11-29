---
title: "Lesson 1.1. How PostgreSQL works"
---

(en-ch01-l01-lesson)=
## Where we left off

We have a question: which spans of the lines on Puerto de Pajares are most at risk from forest and fire? And we have the project's first data: a table of the towers of the 400 kV lines in a CSV file, 33 rows, one per tower. We don't have a database yet.

## What we want to know

**The key idea of this lesson: we don't open a database like a file, we ask it questions. The data is kept by a server program, and it answers anyone who asks.**

The engineer's question: what is PostgreSQL made of, and where inside it will our towers table live?

Our guess. We write down in one sentence how a database is different from a folder of CSV files. At the end of the lesson, we compare.

The plan:

1. who keeps the data, and who asks the questions;
2. where the table sits inside the server;
3. what a question and an answer look like.

## The input data

| What | Where | Source |
|---|---|---|
| Towers table: the tower label `label`, the line sections `lines`, the tower height in metres `height_m` and five more columns | the file `data/towers.csv` in the book's folder, 33 rows | Pajares project: towers from OpenStreetMap (© OpenStreetMap contributors, ODbL 1.0), heights from PNOA lidar ('PNOA cedido por © Instituto Geográfico Nacional', CC BY 4.0) |

In this lesson we don't load the file yet. We only look at where it's going to go.

## Step 1. Who keeps the data, and who asks the questions

A CSV file sits on the disk and does nothing by itself. A program, QGIS for example, opens it, reads the whole thing and closes it.

PostgreSQL works differently. It's a **server** program: it starts once and then keeps running in the background. It's the server that stores the data, looks after it and answers questions. We never touch its files directly.

The server listens at a numbered 'door'. That door is called a **port**, and for PostgreSQL it's usually **5432**. Anyone who wants to ask something knocks on that door.

A program that knocks on the server's door is called a **client**. We'll have several:

- **psql**, the text client in the Terminal. This is the one we work with most;
- **QGIS**, which shows the database tables on a map;
- **Python**, which reads the database tables into a program.

All clients talk to the server in the same language: **SQL**. The conversation always goes the same way:

```
client (psql)  ──  question in SQL  ──►  PostgreSQL server (port 5432)
client (psql)  ◄──  answer: a table  ──  PostgreSQL server
```

**That's why QGIS, psql and a Python program can all look at the same towers at the same time, and they all see exactly the same thing.**

## Step 2. Where the table sits inside the server

Inside the server, everything fits inside everything else. Let's lay out our towers level by level:

```
PostgreSQL server           (one program on the computer)
└── database spatial_sql    (one database per project)
    └── schema public       (a folder inside the database)
        └── table towers    (the towers)
            ├── row: N01 | N | 28.6
            ├── row: N02 | N | 36.1
            └── ... 33 rows in all
```

Let's go through it from the top down:

1. **Server.** One program. A single server can hold many databases.
2. **Database.** A world of its own: the tables in one database can't see the tables in another. For the project we'll create a database called `spatial_sql`.
3. **Schema.** A folder inside the database. Every new database already has a schema called `public`, and that's where we work.
4. **Table.** A set of rows of the same kind: towers in one table, spans in another.
5. **Row and column.** A row is one tower. A column is one attribute of all the towers, such as height. Every column has a **type**, and the server won't let us put the word 'tall' into the height column. In a CSV file, we can write anything we like.

The full address of a table is written with a dot: `public.towers`. It's like a file path: first the folder, then the name.

And a word about PostGIS straight away. It's an **extension**: an add-on that teaches the server to understand geometry. Without it, a column holds numbers and text. With it, a column can also hold the point of a tower or the line of a span. PostGIS isn't a separate program or a separate server: we switch it on inside the database with a single command, `CREATE EXTENSION postgis`.

## Step 3. What a question and an answer look like

We don't have a server yet, so in this lesson we don't run anything. We just read what a conversation in psql looks like. There's no need to memorise anything.

The question: which towers are taller than 35 metres?

```sql
SELECT label, height_m
FROM towers
WHERE height_m > 35;
```

Let's read it line by line:

- `SELECT label, height_m` means 'show the columns: label and height'. SELECT means 'choose';
- `FROM towers` means 'from the towers table';
- `WHERE height_m > 35;` means 'only the rows where the height is more than 35 metres'. The semicolon means 'the question ends here'.

On our data, the server's answer is a table of 10 rows. Here's how it starts:

```
 label | height_m
-------+----------
 N02   |     36.1
 N06   |     78.9
 A02   |     36.1
```

The server returned a table, and nobody opened a file.

`SELECT` only looks: the data stays as it was afterwards. But some commands do change things:

- `CREATE TABLE` builds a table;
- `INSERT`, `UPDATE` and `DELETE` add, correct and delete rows;
- `GRANT` decides who is allowed to do what.

In the documentation these groups have names made of letters (DDL, DML and others). We don't need to learn them by heart. What matters is the habit: before running a command, we ask ourselves whether it changes anything.

## What we found

- The data lives inside the **server**, and we ask our questions through a **client**.
- The nesting goes: server → database → schema → table → row and column.
- Our future table is `public.towers` in the `spatial_sql` database.

Let's compare with our guess. The main difference from a folder of CSV files: a database is a running program that stores the data itself, checks the types and answers many clients at once.

## If something isn't clear

- **'Is the server a separate computer?'** No, it's a program. It can run on our own computer, and that's how we'll do it. In a company the server usually sits on a separate machine, but it works the same way.
- **'Are a schema and a database the same thing?'** No. A schema is a folder inside a database. From one database we can read tables in different schemas, but we can't read the tables of another database like that.

:::{admonition} Your data
Any table where one row is one object will do for our own project: towers, boreholes, observation points, plots. We list its columns in advance and think about what each one holds: a number, text or 'yes / no'.
:::

## Summary

**Terms:** server, client, port 5432, database, the `public` schema, table, row, column, column type, the PostGIS extension; commands that ask and commands that change.

**Code:** `SELECT … FROM … WHERE …;`, which we've only read so far.

**Key point:** we don't open the data, we ask the server.

## Questions for an engineer

1. *A colleague has opened the towers table in QGIS, and at the same moment we're looking at it in psql. Are we seeing different copies?*

   :::{dropdown} Answer

   No. Both clients are asking the same server, so they see the same rows.
   :::

2. *Why won't the server let us write 'tall' into the height column?*

   :::{dropdown} Answer

   The column has a type (a number), and the server checks every value. That protects the data from mistakes that slip through unnoticed in a CSV file.
   :::

## Exercises

1. **Recall.** Let's put the five levels in order, from largest to smallest: table, server, row, database, schema.

2. **Write a query.** The `towers` table has a column `slope_deg`: the slope of the ground under the tower, in degrees. On paper, we write a query that shows the label and slope of the towers where the slope is more than 20 degrees. We've nowhere to run it yet, so we check the text itself.

3. **Look back.** Why can't we use fire detections from the FIRMS archive without checking them?

[Answers](#en-ch01-l01)

## The open question

We know how a server works, but we don't have one yet. How do we install PostgreSQL on our own computer and make sure the server is running and answering?

## Sources

- PostgreSQL 18 Documentation, 'Architectural Fundamentals' – https://www.postgresql.org/docs/18/tutorial-arch.html (checked 29 November 2026)
- PostgreSQL 18 Documentation, 'Connection Settings', the `port` parameter – https://www.postgresql.org/docs/18/runtime-config-connection.html (checked 29 November 2026)
- PostGIS Manual – https://postgis.net/docs/ (checked 29 November 2026)
