---
title: "How to work with this book"
---

## What this book gives

By the end of the book we can do what a geospatial engineer who works with a database does:

- design tables for our own task and link them to each other;
- load data into the database from CSV, GeoPackage, shapefile and raster;
- ask the data a question in SQL: filter rows, calculate totals by group, join several tables;
- ask a spatial question in PostGIS: what is inside what, what is near what, how many metres and how many hectares;
- understand why a query is slow and speed it up with an index;
- rebuild the whole database with one command on any computer;
- pass the result on: to QGIS, to Python, to a file;
- explain any of our decisions in words – to a colleague or at a job interview.

We do all of this on one database: the 400 kV line at Puerto de Pajares, its 33 towers and 34 spans, and the layers around it.

## What this book does not give

The book does not turn anyone into a server administrator: we do not touch replication, cloud databases or server performance tuning. It does not cover network routing (pgRouting), topology or publishing maps on the web.

It also does not teach what the other books of the series teach: programming in Python, satellite images, statistics, lidar. Where such knowledge is needed, we name the book that covers it.

And it is not a reference manual. Out of the hundreds of PostGIS functions we take the ones our database needs, but we work through each of them completely.

## What we need to know beforehand

Three things are enough.

- Work confidently with files and folders on our own computer.
- Know QGIS as a user: what a layer, an attribute table and a coordinate system are.
- Read simple English. Commands, function names and server error messages are in English; we translate and explain each one, but we will see them every day.

We do not need to know databases, SQL or programming. We also learn to work in the terminal from the first step.

## What we need to install

All the programs are free.

| Program | What for |
|---|---|
| PostgreSQL 18 with the PostGIS 3.6 extension | the database server and its spatial part |
| `psql` | the program through which we talk to the server; it is installed together with PostgreSQL |
| Terminal | the window where we run commands |
| VS Code | the editor in which we write and keep the files with code |
| QGIS | to see the layers from the database on a map |

Later, in their own chapters, we will need Python, Docker and DuckDB. There is no need to install them in advance.

How to install and check everything is covered in lesson 1.2, separately for Mac, Windows and Linux. We work on a Mac; where the other systems differ, this is said at the same place in the lesson. The book has been tested on PostgreSQL 18 and PostGIS 3.6.

## How a lesson is organised

Each lesson covers one topic and answers one question about our database. The sections always come in the same order, so that in any lesson it is easy to find what we need.

| Section | What is in it |
|---|---|
| Where we left off | what is in the database now and what we can already do |
| What we will do | the whole picture: what we want to get and why |
| Data for this lesson | what we take, from where, how many rows, which licence |
| Steps | one at a time: the code, an explanation of every word, the server's answer, what it means |
| Worth knowing | something lively on the topic of the lesson |
| Programmer's tricks | techniques that save time at work |
| New terms | the words of the lesson with a short explanation |
| Possible errors | the server message, the cause, the fix |
| What we can do now | what we can now do ourselves and what has been added to the database |
| With your own data | where to put in your own files and what the result should be |
| Three questions to think about | on the most important things in the lesson; the answer is under a button |
| Three exercises | one on the topic of the lesson and two for revision; the answers are under a button |
| Sources | everything we used, with links |

A lesson does not rely on what we remember from earlier lessons. Everything needed to understand it is explained again: what each word in a command means and why it is there. This is deliberate. Repetition while working is the way to remember.

## How the code in a lesson is organised

A code block holds only what we type. It can be copied as a whole and pasted into Terminal or into `psql`. There are no prompt signs in the blocks: the `%` at the start of a Terminal line or `postgres=#` in `psql` is written by the program itself, and we do not type it. If we copy `%` together with a command, Terminal answers with a confusing error.

What the computer or the server answers is shown below, in a separate block under the word "Answer:". We do not copy this block; we compare it with what we see on our own screen. Where it matters what is on the screen together with the prompt, the block is labelled "On screen:".

Before each block it is said where to type it: in Terminal or in `psql`.

## How to learn so that it works

**Run every command ourselves.** A query we only read is forgotten; a query we ran stays. After each command we compare the server's answer with what is printed in the lesson. If they match, we go on. If they do not, this is the most useful place in the lesson: we have to find out why.

**Read the errors.** The server almost always says directly what it did not like and in which line. The "Possible errors" section shows the most common ones.

**One lesson – one file.** We save the code of each lesson in a separate file in our own folder. How to do this is shown in lesson 1.3. In a month these files will be our own reference book.

**Do not skip the revision exercises.** Two exercises out of three go back to earlier topics. They take a few minutes, and they are what turns knowledge from "I read it" into "I can do it".

**Think first, then open the answer.** This is exactly why the answers are hidden under a button.

**Try it on your own data.** Every lesson has a "With your own data" section. Any table of your own with objects and coordinates will do: wells, chainage points, poles, plots.

**Go in order.** Each lesson adds something to the database that the next one stands on.

## The files of the book and what we may do with them

The book, the code and the data are in an open repository: https://github.com/ElviraGD-lab/field-to-code-spatial-sql

| Folder | What is in it | Licence |
|---|---|---|
| `book/` | the text of the lessons in Spanish and English | CC BY 4.0 |
| `code/` | the code of each lesson: `code/chNN/NN_MM_slug.sql`, the same as in the lesson, in the same order | Apache-2.0 |
| `data/` | the small data files that the lessons load, and `README.md` – the data sheet | each dataset has its own, given in the data sheet |

The text may be used and adapted as long as the author is credited. The code may be taken into your own projects, including projects at work. The data need more care: each dataset has its own source and its own attribution line, and all of this is written in `data/README.md`. For example, the towers file contains information from OpenStreetMap and is distributed under the ODbL licence.

Large datasets are not in the repository. The data sheet says where to get each of them.

The script of each lesson runs as a whole, from top to bottom. The exact command to run it on Mac, Windows and Linux is in the lesson itself. If the lesson writes its own file, the script in `code/` is that same file, line for line, so the line number in an error message matches the lesson.

## Where to report errors

If there is an error in the text or the code does not work, write to us through an issue: https://github.com/ElviraGD-lab/field-to-code-spatial-sql/issues/new

So that we can sort it out quickly, please give:

1. a link to the lesson and the language in which you are reading it;
2. what is wrong: the phrase, the number or the line of code;
3. what it should be, if you know;
4. if the code does not work: the exact command, the full text of the error, your system and your versions of PostgreSQL and PostGIS. The queries `SELECT version();` and `SELECT postgis_full_version();` show them.

We make the corrections ourselves, based on these reports: the Spanish and English versions are made from one text and must stay the same. Questions about the content and ideas can be sent the same way.

## Sources

1. The repository of the book – https://github.com/ElviraGD-lab/field-to-code-spatial-sql ; the rules for error reports – the file `CONTRIBUTING.md` in it.
2. The data sheet of the book – the file `data/README.md` in the repository.
3. Licences: CC BY 4.0 – https://creativecommons.org/licenses/by/4.0/ ; Apache License 2.0 – https://www.apache.org/licenses/LICENSE-2.0 ; Open Database Licence 1.0 – https://opendatacommons.org/licenses/odbl/1-0/
4. PostgreSQL, supported versions – https://www.postgresql.org/support/versioning/ ; PostGIS – https://postgis.net/ (checked 01.12.2026).
