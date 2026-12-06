---
title: "Prologue. Why an engineer needs a database"
---

This book is the fourth in the series *From Field to Code*. The series grew out of a simple story: many years of work in the field, and then a decision to learn modern geospatial engineering from scratch, in order to make things that are useful to people. Each book teaches one tool, and we apply it straight away to a real project.

The project is called Pajares. It is about forest, storms and power lines in the north of Spain, and it rests on three questions: how the forest grows along the lines, which storms and outages have already happened here, and where trees are most likely to fall onto the conductors.

The tool of this book is the database. In practice it is three things that work together. SQL is the language in which we ask the data questions. PostgreSQL is the server that stores the data and answers. PostGIS is the extension that teaches PostgreSQL to understand points, lines and polygons. This combination is named explicitly in job advertisements for geospatial engineers; we give a few examples below. But it is better to start not with advertisements but with one day.

## 28 October 2018

At the end of October 2018 early wet snow fell in Asturias. The trees were still in leaf, and the snow settled right on the crowns. Trunks bent and broke, trees were uprooted and fell onto roads and conductors – and got in the way of the crews driving out to repair the lines [1].

What happened in those days can be seen in the data of the 112 Asturias service. We have a table of all the incidents related to trees and power lines. For the three days from 27 to 29 October, it records 361 incidents. On 28 October alone there were 259, in 39 municipalities out of 78. In Lena, where Puerto de Pajares lies, there were 20.

| What is recorded for 27–29 October 2018 | Incidents |
|---|---|
| tree or branch on a road or on a car | 180 |
| fallen tree | 107 |
| no electricity | 45 |
| fallen wire or pole | 25 |
| tree or branch on a power line | 4 |

These numbers must be read honestly. They are calls to 112, not verified damage: one and the same incident can end up in several rows, and "no electricity" covers only those who called 112, not all outages [2].

Now imagine the question is not about one day. The 112 table runs from June 2012 to November 2026 and has 32,847 rows. Which days were storms? In which municipalities do trees fall most often – and is it not because there is more forest there? How many times was the line at the pass affected? We cannot find this by eye in such a file, and a pivot table in Excel will answer the first question and break on the second, which needs a map and a second dataset. This is exactly where a database is needed.

## The question behind all of this

A 400 kV power line runs through Puerto de Pajares, between Asturias and León. On our stretch it has 33 towers and 34 spans. The line crosses the mountain ridge: nine towers stand in Asturias, in the municipality of Lena, one right at the border, and the other 23 already in León.

The Spanish regulation for overhead lines, ITC-LAT 07, requires the removal of trees that could reach the conductors if they lean or fall [3]. In essence this is geometry: the height of the tree and the distance to the conductor. But along a mountain line there are very many such trees, and the regulation does not say which ones to start with.

To decide which ones, we need to know many things about each span at once: how much forest is nearby, what the slope is, which municipality it stands in, whether there have been fires nearby, how many 112 incidents there were there on the days of storms. Each of these answers lies in its own dataset, in its own format and often in its own coordinate system. The answer to the project's question appears only when all the datasets are brought together and can be queried.

## What a database changes

While the data are kept as files, every question is solved by hand: open several layers, join them, save the result to a new file. A month later nobody can say which file is the right one or where a number in the report came from.

A database works differently. The data are in one place and linked to each other: a span knows its two towers, an incident knows its municipality, and this link does not have to be rebuilt every time. The data are checked when they are written: the database will not accept a word in a number column, 31 February, or a reference to a municipality that does not exist. A question to the database is a few lines of text in SQL. We can save it next to the result, run it a year later on new data and give it to a colleague, and the colleague will get the same number. For an engineer and a scientist this is the main thing: a result that cannot be repeated and checked does not count as a result.

And with PostGIS, space becomes part of the question. We ask directly: which municipality each fire hotspot is in, what lies closer than 500 metres to a span, how much forest is in the strip along the conductor. The project cannot do without this: all its questions involve several datasets at once, and the answers must be checkable.

## Why PostgreSQL and PostGIS

PostgreSQL is an open and free system. In the Stack Overflow developer survey it has been the most used database for three years in a row, from 2023 to 2025 [4]. PostGIS adds geometry and hundreds of spatial functions to it.

And it is a working tool of the geospatial engineer, not a teaching toy. In job advertisements in Spain, PostgreSQL and PostGIS are named in so many words – at Agencia de Medio Ambiente y Agua de Andalucía, at Xcalibur MPH Spain in Madrid, in the DIVERSE research project of Pompeu Fabra University in Barcelona [5].

## What we will learn and how

By the end of the book we do on our own, without prompting, what a geospatial engineer with a database does in a company. We install PostgreSQL with PostGIS. We bring CSV, shapefile, GeoPackage and raster into the database. We set up tables so that the database itself lets no errors through and itself keeps track of the links. We ask the data questions in SQL – from simple filtering to complex reports – and spatial questions in PostGIS. We check that an answer can be trusted, do everything quickly and repeatably, and pass the result on to QGIS, to a file, to Python and to colleagues. This is a solid foundation: anything beyond it is learnt quickly, from the documentation, at work, when it is needed.

We go in four steps, and after each one we have a working database that we can see on a map. First, the SQL language on the real 112 file: we load it, turn text into proper tables, ask, count and link. Then PostGIS: municipalities, the forest map, fire hotspots from satellites, roads, lines, terrain, and at the end the whole Asturias database is built with one command. Then the database of the Pajares project itself: the 400 kV line at the pass and everything we know about each of its spans. And finally, what no job in a company goes without: privileges, backups, Python, containers and interview questions.

We work the way companies work: we write queries in DBeaver, look at layers in QGIS, and bring files into the database with the program `ogr2ogr`. All the programs are free and available for Mac, Windows and Linux.

Each lesson is one topic, covered completely. First we look at the task from above and understand why it is needed. Then we go part by part: we work out how it is built, do it by hand, look at the result and agree on what follows from it. At the end we bring together what we have learnt, and after that come questions and exercises with answers.

All we need to know beforehand is what any engineer who has worked with maps and QGIS knows. We do not need to know databases or programming.

## Sources

1. La Voz del Trubia, 29.10.2018, "Somiedo, Teverga y parte de Quirós siguen sin luz por el temporal" – https://lavozdeltrubia.es/2018/10/29/somiedo-teverga-y-parte-de-quiros-siguen-sin-luz-por-el-temporal/
2. Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026. The numbers for 27–29.10.2018 were calculated from this table (checked 06.12.2026); how to read the data follows the accompanying SEPA report.
3. Real Decreto 223/2008, ITC-LAT 07, point 5.12.1 – https://normatia.com/es/normativa/reglamento-lineas-alta-tension/2025/instruccion-tecnica-complementaria-itc-lat-07-lineas-aereas-con-conductores/
4. Stack Overflow Developer Survey 2025, "Technology" – https://survey.stackoverflow.co/2025/technology/ ; summary by year: EDB, "PostgreSQL's incredible trip to the top with developers" – https://enterprisedb.com/blog/postgresqls-incredible-trip-top-developers-0 (checked 01.12.2026).
5. Job advertisements: Agencia de Medio Ambiente y Agua de Andalucía, "Técnico Facultativo desarrollador SIG" – https://www.juntadeandalucia.es/organismos/amaya/estructura/transparencia/empleo-publico/ofertas-empleo/detalle/657082.html (checked 01.12.2026); Xcalibur MPH Spain, "Junior GIS Technician", Madrid – https://www.simplyhired.es/job/trDGcJi0RY_53QHdQzSh0KFqade3LUERGn6gcXJnaRszWS4qUbu2_g (checked 03.12.2026); Universitat Pompeu Fabra, ERC project DIVERSE, "Database and GIS Specialist", Barcelona, 01.04.2026 – https://www.upf.edu/web/diverse/news/-/asset_publisher/Ts1ogjdM2g42/content/research-position-open-database-and-gis-specialist/maximized (checked 03.12.2026).

112 data: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» Data on towers and spans: the Pajares project; they contain information from OpenStreetMap, © OpenStreetMap contributors (ODbL 1.0); «PNOA cedido por © Instituto Geográfico Nacional».
