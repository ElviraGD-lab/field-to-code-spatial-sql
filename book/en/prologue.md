---
title: "Prologue. Why an engineer needs a database"
---

## Where this book comes from

This book is the fourth in the series *From Field to Code*. The series is the logbook of an engineer who worked in the field for many years and is now learning modern geospatial engineering from scratch. In each book we learn one tool and use it straight away to build a part of a real project.

The project is called Pajares. It is about forest, storms and power lines in the north of Spain, and it has three parts: how the forest grows along the lines, which storms and outages have already happened here, and where trees are most likely to fall onto the conductors.

The tool of this book is the database: the SQL language, the PostgreSQL server and its extension PostGIS, which can work with points, lines and polygons. Below we look at why the project needs it and why it cannot do without it.

## One day: 28 October 2018

At the end of October 2018 early wet snow fell in Asturias. The trees were still in leaf. The snow settled on the crowns, and trees bent, broke and were uprooted. Fallen trees blocked the roads and got in the way of the crews who were repairing the lines [1].

We have data from the 112 Asturias service on calls related to trees and power lines. For the three days from 27 to 29 October 2018, they record 361 calls. On 28 October alone there were 259, in 39 municipalities out of 78. In the municipality of Lena, where Puerto de Pajares is, there were 20 on that day.

| What is recorded for 27–29 October 2018 | Calls |
|---|---|
| tree or branch on a road or on a car | 180 |
| fallen tree | 107 |
| no electricity | 45 |
| fallen wire or pole | 25 |
| tree or branch on a power line | 4 |

These numbers must be read with care. They are calls, not verified damage. One incident can appear in several rows. "No electricity" covers only the cases where people called 112, not all outages [2].

## The question the project asks

A 400 kV power line runs through Puerto de Pajares, between Asturias and León. On the stretch we work with, it has 33 towers and 34 spans. The line crosses the pass: nine towers stand in Asturias, in the municipality of Lena, one right at the border, and the other 23 already in León. For the database this matters: the data on the two regions come from different sources, and not everything exists for both. The 112 calls, for example, we have only for Asturias.

The Spanish regulation for overhead lines, ITC-LAT 07, requires the removal of trees that could reach the conductors if they lean or fall [3]. This is a question of geometry: the height of the tree and the distance to the conductor. There are many such trees along a mountain line, and the regulation does not say which ones to start with.

To answer, we need to know many things about each span at once: how much forest is nearby, what the slope is there, which municipality it is in, whether there were fires nearby, how many 112 calls came from this municipality on the days of storms. None of these answers is in a single file.

## What data we need

| What | Format | How much |
|---|---|---|
| towers, spans, sections | three CSV files | 33, 34 and 5 rows |
| 100 m strip along the line | GeoPackage | 2 polygons |
| municipalities of Asturias and León | shapefile | 78 and 211 municipalities [6] |
| fire hotspots from satellites, Asturias and León, 2012–2025 | GeoPackage | more than 12,000 points: in Asturias alone there are 12,585 |
| forest and land use on both sides of the pass | GeoPackage | counted in its lesson |
| terrain at 2 m resolution | GeoTIFF | raster |
| 112 calls in Asturias, 2012–2026 | CSV | 32,847 rows |

Seven datasets, four formats. On top of that, the layers are in different coordinate systems: some in degrees, others in metres.

While the data are kept as files, every question is solved by hand: open several layers, join them, save the result to a new file. A month later it is already hard to say which file is the right one and how a number in the report was obtained.

## What a database gives

**The data are in one place and linked.** A span knows its two towers; a tower knows its municipality. The link is stored in the database and does not have to be rebuilt every time.

**The data are checked when they are written.** The database will not accept a word in the height column, or a second tower with the same label.

**A question is text.** A query in SQL takes a few lines. We can save it next to the result, run it a year later on new data and give it to a colleague. The colleague will read how the number was obtained and will get the same number. For science and for engineering this is the main thing: a result that cannot be repeated and checked does not count as a result.

**Space becomes part of the question.** With PostGIS we ask in words: which towers lie inside this municipality, what is closer than 500 metres to a span, how much forest is in the strip along the conductor.

This is why the project cannot do without a database: its questions always involve several datasets at once, and the answers must be checkable.

## Why PostgreSQL and PostGIS

PostgreSQL is an open and free system. In the Stack Overflow developer survey it has been the most used database for three years in a row, from 2023 to 2025 [4]. PostGIS adds geometry and hundreds of spatial functions to it.

It is also the working tool of the geospatial engineer. In job advertisements for GIS specialists in Spain, PostgreSQL and PostGIS are named directly in the text of the advertisements: this is the case at Agencia de Medio Ambiente y Agua de Andalucía, at Xcalibur MPH Spain in Madrid, and in the DIVERSE research project of Pompeu Fabra University in Barcelona [5].

The Pajares project itself stores its data in open files and computes in DuckDB, a database without a server. The language is the same – SQL. We learn on a PostgreSQL server because that is how companies work, and at the end of the book we move the same queries to DuckDB.

## How we will learn

We build one database, from empty to finished, and we learn only what is needed for that.

1. **Tables and questions.** Towers, spans, sections. The basics of SQL: create a table, load data, select rows, calculate totals, join tables.
2. **Space.** Towers become points, spans become lines; municipalities, terrain and fire hotspots come into the database. The basics of PostGIS. At the end the whole database is built with one command.
3. **Deeper.** Complex queries, speed, work along the line, forest near the conductor. Here we put together a table: what we know about each span.
4. **The catalogue of 112 calls.** Dates, loading with checks, a map of the calls.
5. **The database in a company.** Privileges, backups, automation, Python, QGIS, DuckDB and a review of interview questions.

Each lesson covers one topic completely. We run every command ourselves and show the real answer of the server. Errors that teach something stay in the text. We work on a Mac; where Windows and Linux differ, this is said at the same place. At the end of each lesson there are questions and exercises with answers.

All we need to know beforehand is what an engineer who has worked with maps and QGIS knows. We do not need to know databases or programming.

## Sources

1. La Voz del Trubia, 29.10.2018, "Somiedo, Teverga y parte de Quirós siguen sin luz por el temporal" – https://lavozdeltrubia.es/2018/10/29/somiedo-teverga-y-parte-de-quiros-siguen-sin-luz-por-el-temporal/
2. Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026. The numbers for 27–29.10.2018 were calculated from this table on 01.12.2026; how to read the data follows the accompanying SEPA report.
3. Real Decreto 223/2008, ITC-LAT 07, point 5.12.1 – https://normatia.com/es/normativa/reglamento-lineas-alta-tension/2025/instruccion-tecnica-complementaria-itc-lat-07-lineas-aereas-con-conductores/
4. Stack Overflow Developer Survey 2025, "Technology" – https://survey.stackoverflow.co/2025/technology/ ; summary by year: EDB, "PostgreSQL's incredible trip to the top with developers" – https://enterprisedb.com/blog/postgresqls-incredible-trip-top-developers-0 (checked 01.12.2026).
5. Job advertisements: Agencia de Medio Ambiente y Agua de Andalucía, "Técnico Facultativo desarrollador SIG" – https://www.juntadeandalucia.es/organismos/amaya/estructura/transparencia/empleo-publico/ofertas-empleo/detalle/657082.html (checked 01.12.2026); Xcalibur MPH Spain, "Junior GIS Technician", Madrid – https://www.simplyhired.es/job/trDGcJi0RY_53QHdQzSh0KFqade3LUERGn6gcXJnaRszWS4qUbu2_g (checked 03.12.2026); Universitat Pompeu Fabra, ERC project DIVERSE, "Database and GIS Specialist", Barcelona, 01.04.2026 – https://www.upf.edu/web/diverse/news/-/asset_publisher/Ts1ogjdM2g42/content/research-position-open-database-and-gis-specialist/maximized (checked 03.12.2026).
6. INE, "Número de municipios por provincias, comunidades autónomas e islas" – https://ine.es/daco/daco42/codmun/cod_num_muni_provincia_ccaa.htm (checked 03.12.2026).

Data on towers and spans: the Pajares project; they contain information from OpenStreetMap, © OpenStreetMap contributors (ODbL 1.0); «PNOA cedido por © Instituto Geográfico Nacional». Fire hotspots: NASA FIRMS: «We acknowledge the use of data and/or imagery from NASA's Fire Information for Resource Management System (FIRMS) (https://earthdata.nasa.gov/firms), part of NASA's Earth Science Data and Information System (ESDIS).» Municipalities: «BDLJE CC-BY 4.0 ign.es» (Instituto Geográfico Nacional, Divisiones Administrativas de España). Forest and land use: © OpenStreetMap contributors (ODbL 1.0). Terrain: «Obra derivada de MDT02-cob2 2015-2021 CC-BY 4.0 scne.es».
