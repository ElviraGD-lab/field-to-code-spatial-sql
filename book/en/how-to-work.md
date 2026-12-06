---
title: "How to work with this book"
---

## What we will get and what we will not

The book has one goal: that after it we can walk into a company and work with a spatial database on our own, without prompting. That means installing PostgreSQL with PostGIS, bringing data into the database from CSV, shapefile, GeoPackage and raster, designing tables for the task, asking the data questions in SQL and PostGIS, checking that an answer can be trusted, doing all this quickly and repeatably, and passing the result on to QGIS, to a file, to Python and to colleagues. And being able to explain any of our decisions in words – to a colleague or at a job interview.

We learn the basics on large, real data from Asturias: 112 incidents, municipalities, the forest map, fire hotspots, roads, power lines, terrain. Once the basics are in place, we build on them the database of the Pajares project – the 400 kV line at Puerto de Pajares and everything we know about each of its spans.

It is also worth saying straight away what the book does not cover. It does not turn us into server administrators: we do not touch replication, cloud databases or fine-tuning of the server. It does not cover network routing (pgRouting), topology, programming inside the database (triggers, PL/pgSQL) or publishing maps on the web. All of this stands on the same basics and can be learnt on the job when it is needed. Nor does the book teach what the other books of the series teach – Python, satellite images, statistics, lidar; where such knowledge is needed, we name the book that covers it. And it is not a reference manual: out of the hundreds of PostGIS functions we take the ones that no job can do without, but we understand each of them completely.

## What to bring

We need to work confidently with files and folders on our own computer, know QGIS as a user – what a layer, an attribute table and a coordinate system are – and not be afraid of simple English: commands, function names, program buttons and server messages will be in English, and we will go through each of them. We do not need to know databases, SQL or programming.

## What to install

All the programs are free and work on Mac, Windows and Linux.

| Program | What we need it for |
|---|---|
| PostgreSQL 18 with PostGIS 3.6 | the database server and its spatial part |
| DBeaver Community | our working program: here we write and run SQL, and see the tables, the links between them and the geometry on a map |
| QGIS | we look at the database layers on a map and check the result |
| `ogr2ogr` (from the GDAL suite) | brings files into the database – CSV, shapefile, GeoPackage – with one and the same command |

We will need Terminal for just two jobs: bringing a file into the database and running the script that builds the whole database. Everything else happens in DBeaver. This is how companies work too: queries are written in a client like DBeaver or straight in QGIS, files are loaded with `ogr2ogr`, and the command line lives in scripts. Python and Docker will be needed towards the end of the book; there is no need to install them in advance. How to install everything on each system we cover in the lesson on the workplace. The book has been tested on PostgreSQL 18 and PostGIS 3.6.

## How a lesson goes

Each lesson is one topic, covered completely. We start with where we are now and what we are missing, and we look at the task from above: what the task is, why it is needed at work, how it is solved in general. Then the lesson goes part by part. In each part we first work out how the thing is built, then do it by hand and look at the real answer of the server, and then briefly agree on what follows from it. At the end of the lesson we bring together what we have learnt, which commands we have learnt and what is worth remembering for good.

After that come a few regular sections. Techniques that save time at work. Something lively on the topic of the lesson. The most common errors – with the text of the server message and how to get out of them. The new words of the lesson. How to repeat the lesson on your own data. And three questions to think about and three exercises – one on the topic of the lesson and two for revision of earlier ones; the answers are hidden under a button.

Each lesson stands on the earlier ones and adds something new. If we need something from before, we recall it in one sentence, and we explain each word in the code where it stands.

## What the code looks like

Before each code block it is said where to type it: in DBeaver it is SQL, in Terminal it is a command to the computer. The block holds only what we type, and it can be copied as a whole. There are no signs like `%` or `$` at the start of a line: the program draws them itself, and if we copy them together with a command, Terminal answers with a confusing error.

The server's answer stands below, in a separate block after the word "Answer:". We do not copy it; we compare it with our own. Where Windows or Linux differ from Mac, their versions stand right next to it.

## How to learn so that it works

The main thing is to run every command ourselves. A query we only read is forgotten by evening; a query we ran stays. After each command we compare our answer with the one in the lesson. If they match, we go on. If they do not, this is the most useful place in the lesson: it is worth stopping to find out why. The server almost always says directly what it did not like and where – its messages are worth reading to the end.

We save the code of each lesson in a separate `.sql` file in our working folder. In a month these files will be our own reference book, and at the end of the book the whole database will be built from them.

The revision exercises are worth not skipping: they take a few minutes, and they are what turns knowledge from "I read it" into "I can do it". It is better to open the answer after thinking it through ourselves. And if you have your own data at hand – wells, chainage points, towers, plots – it is worth trying them in every lesson: that way the knowledge becomes working knowledge at once.

## The files of the book

The text, the code and the data are in an open repository: https://github.com/ElviraGD-lab/field-to-code-spatial-sql

| Folder | What is in it | Licence |
|---|---|---|
| `book/` | the text of the lessons in Spanish and English | CC BY 4.0 |
| `code/` | the code of each lesson, `code/chNN/NN_MM_slug.sql`, the same as in the lesson | Apache-2.0 |
| `data/` | small data files and `README.md` – the data sheet | each dataset has its own |

The text may be used and adapted as long as the author is credited; the code may be taken into your own projects, including projects at work. The data need more care: each dataset has its own source and its own attribution line, and all of this is written in `data/README.md`. The 112 Asturias data, for example, may only be used with the source attribution and the extraction date, and OpenStreetMap data are distributed under the ODbL licence. Large datasets are not in the repository – we download them in the lesson itself, from the official source.

## If you find an error

If there is an error in the text or the code does not work, write to us through an issue: https://github.com/ElviraGD-lab/field-to-code-spatial-sql/issues/new

To sort it out quickly, we need a link to the lesson and the language in which you are reading it; what exactly is wrong – the phrase, the number or the line of code; what it should be, if you know. If the code does not work – the exact command, the full text of the error, your system and your versions of PostgreSQL and PostGIS: the queries `SELECT version();` and `SELECT postgis_full_version();` show them. We make the corrections ourselves, so that the Spanish and English versions stay the same. Questions about the content and ideas can be sent the same way.

## Sources

1. The repository of the book – https://github.com/ElviraGD-lab/field-to-code-spatial-sql ; the rules for error reports – the file `CONTRIBUTING.md` in it.
2. The data sheet of the book – the file `data/README.md` in the repository.
3. Licences: CC BY 4.0 – https://creativecommons.org/licenses/by/4.0/ ; Apache License 2.0 – https://www.apache.org/licenses/LICENSE-2.0 ; Open Database Licence 1.0 – https://opendatacommons.org/licenses/odbl/1-0/
4. PostgreSQL, supported versions – https://www.postgresql.org/support/versioning/ ; PostGIS – https://postgis.net/ (checked 01.12.2026).
5. DBeaver Community – https://dbeaver.io/ ; GDAL, `ogr2ogr` – https://gdal.org/programs/ogr2ogr.html (checked 06.12.2026).
