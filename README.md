# From Field to Code: Spatial SQL from Scratch

**Del campo al código: SQL espacial desde cero**

An open book on **SQL, PostgreSQL and PostGIS**, written for engineers and field specialists who have never worked with a database. It teaches the solid base that companies ask for: loading real data, designing tables that refuse mistakes, asking questions in SQL, and spatial SQL with PostGIS (points, lines and polygons, distances, overlays, spatial joins and indexes), up to a complete spatial database built with one command. We work the way companies do: SQL in DBeaver, maps in QGIS, files loaded with DBeaver and `ogr2ogr`.

Book 4 of the *From Field to Code* series. Written in Spanish, English and Russian.

**Read the book:** https://elviragd-lab.github.io/field-to-code-spatial-sql/ · [Español](https://elviragd-lab.github.io/field-to-code-spatial-sql/es/) · [English](https://elviragd-lab.github.io/field-to-code-spatial-sql/en/) · [Russian](https://elviragd-lab.github.io/field-to-code-spatial-sql/ru/)

> Status: work in progress (started November 2026). Lessons are published as the project moves forward.

## The data

Every chapter works on real data from Asturias and León (Spain): 112 incidents related to trees and power lines, municipal population (INE), municipal boundaries, the forest map, wildfire detections, roads and power lines, elevation models. The last part builds the database of the Pajares project on forests, storms and power lines: the 400 kV line at the Pajares pass and what we know about each of its spans. Sources and licences are listed in [`data/README.md`](data/README.md).

## Run the code

From lesson 1.4 on, every lesson with code has its own script in [`code/`](code/), `code/chNN/NN_MM_slug.sql`, with the same SQL as the lesson, in the same order; scripts are added together with their lessons. Each script is run top to bottom before it is published. The book is tested on PostgreSQL 18 with PostGIS 3.6.

## The series

*From Field to Code* is a series of open books for engineers and field specialists who want to work with spatial data the way the industry does today. All books: https://elviragd-lab.github.io

## Read and build

The book is written in [MyST Markdown](https://mystmd.org). To build it locally:

```bash
npm install -g mystmd@1.12.0
cd book
myst start
```

## Found a mistake?

Please tell us through an issue. How to do it: [`CONTRIBUTING.md`](CONTRIBUTING.md).

## Licence

- Code: Apache License 2.0 (`LICENSE`)
- Text and figures: CC BY 4.0 (`LICENSE-docs`)
- Data attributions: see `data/README.md`

© 2026 Elvira Gayanova
