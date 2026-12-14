---
title: "Prologue. Why we need a database"
---

## Snow on trees in leaf

At the end of October 2018 heavy snow fell in Asturias. It was still autumn, the trees were in leaf, and the snow settled right on the crowns. Under its weight hundreds of trees came down. A firefighter said that in all his years of service he had never seen anything like it: the snow bent, broke and uprooted trees as if it were nothing. Somiedo and Teverga were without electricity for a second day, and so was part of Quirós; fallen trees made it hard for the line repair crews and the snowploughs to get through [1].

All of this stayed in the data. We have a table from the 112 Asturias service: all the calls related to trees and power lines, day by day, from June 2012 to November 2026 [2]. For one day, 28 October 2018, it records 259 incidents in 39 municipalities out of 78. In Lena, where Puerto de Pajares lies, there were 20.

And here is the interesting part: this was not the worst day. The table has a day with even more incidents – 3 November 2019, with 423. How did we find out? Not by eye. The table has 32,847 rows, and reading them all, adding them up by day and finding the worst one is impossible. We asked a database, and it answered in a second.

This is what this book is for. We will learn to ask data questions like this ourselves.

## Our project

We learn not on textbook examples but on a real project. It is called Pajares, and it is about forest, storms and power lines in the north of Spain.

A 400 kV power line runs through Puerto de Pajares, between Asturias and León. On our stretch it has 33 towers and 34 spans. In storms like that, villages are left without electricity, and fallen trees block roads and make it hard to reach the lines [1]. So for each span we want to know many things at once: how much forest is nearby, what the slope is there, whether there have been fires nearby, how many 112 calls came from these places on the days of storms.

Each of these answers lies in its own file: the table of calls, the forest map, the fire points, the terrain. While these are separate files, they have to be brought together by hand, and a month later nobody can say which file is the right one. When everything is in one database, we simply ask, and the database answers.

## What a database is, and why PostgreSQL

A database is a program that stores data, makes sure no errors get into them, and answers questions. It is asked questions in a special language, SQL.

We take PostgreSQL. It is an open and free database, one of the most used in the world [3]. It has an add-on, PostGIS, which teaches it to understand points, lines and polygons. Then we can also ask about place: which municipality a fire hotspot is in, what lies closer than 500 metres to a span, how much forest there is along the conductor. PostgreSQL and PostGIS are named directly in job advertisements for geospatial engineers in Spain [4].

## How we will learn

We start from zero. All we need to know beforehand is what any engineer who has worked with maps knows. We do not need to know databases or programming.

"We" means all of us who study this book together: engineers who want to learn to work with data the way companies do.

First we learn the SQL language on the table of 112 calls. Then, with PostGIS, we add the map: municipalities, forest, fires, roads, terrain. Then we build the database of our line at Puerto de Pajares. And at the end we prepare for work in a company and for a job interview.

Each lesson is one idea. First we understand why it is needed, then we do it by hand and look at what we got. All the programs are free and work on Mac, Windows and Linux.

## Sources

1. La Voz del Trubia, 29.10.2018, "Somiedo, Teverga y parte de Quirós siguen sin luz por la nieve" – https://lavozdeltrubia.es/2018/10/29/somiedo-teverga-y-parte-de-quiros-siguen-sin-luz-por-el-temporal/ (checked 14.12.2026).
2. Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026. The numbers were calculated from this table on 10.12.2026. These are calls to 112, not verified damage: one incident can end up in several rows.
3. Stack Overflow Developer Survey 2025, "Technology" – https://survey.stackoverflow.co/2025/technology/ ; summary by year: EDB, "PostgreSQL's incredible trip to the top with developers" – https://enterprisedb.com/blog/postgresqls-incredible-trip-top-developers-0 (checked 01.12.2026).
4. Job advertisements for geospatial engineers in Spain, from public agencies, private companies and universities, checked 01–03.12.2026. We give no links: job advertisements are taken down quickly.

Data on the line: the Pajares project; they contain information from OpenStreetMap, © OpenStreetMap contributors (ODbL 1.0); «Obra derivada de LiDAR-PNOA-cob3 2022-2025 CC-BY 4.0 scne.es».
