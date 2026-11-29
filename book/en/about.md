---
title: "How to work with this book"
---

**This book is the working diary of one project. We learn PostgreSQL and PostGIS from scratch and put them to work straight away on a real task: finding the spans of high-voltage lines most at risk from forest and fire.**

## Who this book is for

It's for engineers and technicians who have worked in the field and want to handle spatial data the way companies do it today. For surveyors, foresters, power engineers and GIS specialists: people who know their own field well but have never worked with a database.

We don't need to know anything beforehand. We start with how PostgreSQL works and how to install it on our own computer. We explain every command in full, and when it comes up again, we explain it again.

## What we learn

The book has four parts. Each part works with its own data, and new data only appears at the start of a new part.

1. **SQL basics.** Tables of the towers and spans of the 400 kV lines on Puerto de Pajares, the mountain pass between Asturias and León. We install PostgreSQL, create our first database and tables, and load the data. Then we learn to ask questions: selecting rows, counting, grouping, joining tables, and breaking a complicated question down into simple steps. And we work out why one query is fast and another is slow.
2. **PostGIS.** We give the same towers a geometry, and add the forests, terrain, roads, municipalities and wildfires of Asturias. We learn to work with coordinate reference systems, distances, intersections and buffers, to load other people's layers, and to read the database tables from Python. At the end of the part we build a risk table for every span.
3. **A storm catalogue.** How to set up a database for a real project: loading data through one repeatable pipeline, finding duplicates, schemas, user permissions, a backup, and a database in a Docker container.
4. **The same queries in other tools.** DuckDB, QGIS and Python. This is where we see that SQL, once learned, works everywhere.

After the first and second parts come two **tests** on unfamiliar data. In them we solve the problems ourselves, with no hints, on real open data that never appeared in the lessons.

What the book doesn't cover: routing (pgRouting), topology, publishing maps with GeoServer, and commercial software such as FME. Those are the next step once we have the basics.

## The tools we use

Only the ones people work with today:

- PostgreSQL, the database server;
- PostGIS, the extension for geometry and rasters;
- psql, the text client in the Terminal;
- VS Code, an editor for our query files, with a built-in Terminal;
- QGIS, to see the database tables on a map;
- ogr2ogr from GDAL, to load ready-made layers;
- later on, Python, Docker and DuckDB.

All the code in the book has been tested on PostgreSQL 18 and PostGIS 3.6. All the software is free and runs on Mac, Windows and Linux. The data is open.

## The project grows with the lessons

From the very first table, we keep a script called `build.sh`. One command creates the database from scratch, builds the tables, loads the data and checks the result. Each chapter adds its own step to it.

**So on any given day, we have a working database that we can rebuild with one command and show to a colleague.**

## How a lesson works

Each lesson answers one engineer's question and introduces one or two new things. If there's more than that, the lesson is split in two. Every lesson has the same structure, so after a few lessons we already know where to find everything:

1. **Where we left off** – what we can already do and what data we have.
2. **What we want to know** – the key idea of the lesson, the engineer's question, our guess and a plan of two to four steps. We write down our guess before we've worked anything out.
3. **The input data** – which tables and columns the lesson needs and where they come from.
4. **Steps.** Each step follows the same pattern: what we're doing → the code → what the server replied → the code explained line by line. We check every important result a second way.
5. **What we found** – the answer to the lesson's question, compared with our guess. If the guess turns out wrong, that's a result too.
6. **If something goes wrong** – the errors we ran into ourselves, and what to do about them.
7. **Your data** – what to change to do the same thing with our own data. **Your computer** – where things are done differently on Mac, Windows and Linux.
8. **Reference code** – the file with all the lesson's queries, and the command that runs it.
9. **Summary** – new terms, new code and the key points.
10. **Questions for an engineer** – two or three questions, each with its answer straight underneath.
11. **Exercises** – exactly three.
12. **The open question** – something we can't answer yet.
13. **Sources** – with the date each one was checked.

## How we work through a lesson

- **One lesson at a time.** A lesson takes about an hour. One lesson a day gets us further than five at the weekend.
- **We type the code ourselves.** Copying is fine, but code typed by hand sticks far better. We run each command as soon as we reach it and compare the server's reply with the one in the lesson.
- **Errors are normal.** The server nearly always tells us what it didn't like. We read the message calmly, look at 'If something goes wrong' and try again. Every error like this teaches us more than a command that works first time.
- **We don't learn names by heart.** What matters is understanding what a command does. The name will come back by itself once we've typed it ten times.

## Exercises

Every lesson ends with three short exercises, always in the same order:

1. **Recall** – the main point of this lesson.
2. **Write a query** – in full, from a blank page, on the same tables. The answer is the number of rows or the value the server should return, plus the query itself.
3. **Look back** – a question on one of the earlier lessons. That way nothing we've learned gets lost.

We solve them ourselves first and only then check the answers. The answers are collected on a separate page.

## Code and data

The code is in the `code` folder of the repository: one file per lesson, and every file can be run in one go. The data, with a description of where it comes from, is in the `data` folder. The text of the book is licensed under CC BY 4.0 and the code under Apache 2.0.

This is the fourth book in the From Field to Code series. It can be read on its own: everything we need for SQL is explained here. In this book Python is only put to use; it's explained from scratch in the first book of the series, *PyQGIS from Scratch*.
