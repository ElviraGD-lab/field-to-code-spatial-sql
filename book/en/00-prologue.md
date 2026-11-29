---
title: "Prologue. One question and a lot of files"
---

**To decide which spans of a line to inspect first, we need data from a dozen different files. A database brings them together in one place and keeps every question we ask as text that can be checked and run again.**

## October 2018 in the mountains of Asturias

In the last days of October 2018, winter came early to the mountains of Asturias, a region in the north of Spain. Heavy snow settled on trees that were still in leaf. Hundreds of trees came down under its weight. They blocked the roads and kept out both the repair crews and the snowploughs [1].

On the third day, 30 October, the 112 emergency service was still counting 4,679 people without power. Among them were 679 Viesgo customers, 384 of them in Pajares [2].

Puerto de Pajares is a mountain pass between Asturias and León. A road, a railway and high-voltage lines all run across it.

**In the mountains, a fault on a line and a blocked road to it often happen on the same day.**

## An engineer's question

A 400 kV line corridor runs across Puerto de Pajares. In our project, that means five line sections: 33 towers and 34 spans, about 9.5 km in all. A span is the stretch of conductors between two neighbouring towers.

Before winter, there aren't enough people or hours to do everything. The engineer in charge of the lines has to decide which spans to inspect first.

The regulation for overhead lines, ITC-LAT 07, requires in section 5.12.1 that trees be felled if they could reach the conductors when they fall [3]. So the regulation is asking a question about **distance**: how close is the tree to the conductor, and how tall is it?

But distance alone isn't enough. For each span, we also need to know:

- what kind of forest grows along it, and how tall it is;
- how steep the slope beneath it is;
- whether that forest has burned in recent years: burnt trees are weaker and can fall on the line [4];
- whether there's a road nearby that a crew can use to reach the tower;
- which municipality the span is in.

**So the answer to one question is built from five different datasets.**

## Where the answers are

All this data exists, and all of it is open. But each dataset lives in its own file, in its own format, and often in its own coordinate reference system:

- towers and spans in CSV tables and GeoPackage files;
- land use and forest in a separate layer;
- terrain in a raster with a 2-metre cell size;
- municipalities and roads from OpenStreetMap;
- satellite fire detections from the NASA FIRMS archive [5].

With two files, we can open them in QGIS and look at them by eye. With ten, the trouble starts:

1. **We repeat everything by hand.** Every time, we open the files again and go through the same steps.
2. **New data means starting over.** A new survey comes out, and the whole calculation has to be done again.
3. **Copies drift apart.** A colleague works on their own copy of a file, and we end up with different numbers.
4. **Checking is hard.** The steps aren't written down anywhere, so we have to reconstruct someone else's result from memory.

**The trouble isn't the data itself. It's that the data is scattered, and what we do with it isn't written down anywhere.**

## Data can mislead us too

There's a second problem: the data itself needs checking. The FIRMS archive stores fire detections, the points where a satellite picked up strong heat. But heat isn't always a fire. Every detection in the archive has a type, and one of the types is a persistent ground heat source, such as a factory [5]. If we don't remove those detections, factories will turn up on the fire map.

**So before we answer the question, we need to check the data. And we need to do it in a way that lets us repeat the check.**

## What a database gives us

A database solves both problems at once:

- **All the data in one place.** Towers, forest, terrain, roads and fires sit side by side, in one coordinate reference system, and everyone can see them: psql, QGIS, Python and our colleague.
- **The server keeps things in order.** It won't let us write text into a height column, or lose the link between a span and its towers.
- **The question is written down as text.** An SQL query is itself the record of what we did. We can reread it, hand it to a colleague and run it again on new data.
- **Geometry inside SQL.** With the PostGIS extension, the question 'which trees are closer to the conductor than their own height?' becomes a single query.

## Our question

**Which spans of the lines on Puerto de Pajares are most at risk from forest and fire, and how does a database help us find them and check the answer?**

## Questions for an engineer

1. *What question does the ITC-LAT 07 regulation ask, and why is it a question about distance?*

   :::{dropdown} Answer

   Whether a tree could reach the conductor when it falls. To answer it, we need to know how far the tree is from the conductor and how tall it is.

   :::

2. *Why are ten files awkward, even if each of them is good?*

   :::{dropdown} Answer

   Every time, we have to open everything and repeat the steps by hand, colleagues' copies drift apart, and checking a result is hard because the steps aren't written down anywhere.

   :::

3. *What happens if we take all the FIRMS detections without checking them?*

   :::{dropdown} Answer

   Persistent heat sources, such as factories, will end up on the map as fires.

   :::

## Sources

1. La Voz del Trubia, 29 October 2018, 'Somiedo, Teverga y parte de Quirós siguen sin luz por el temporal'. https://lavozdeltrubia.es/2018/10/29/somiedo-teverga-y-parte-de-quiros-siguen-sin-luz-por-el-temporal/ (checked 29 November 2026)
2. OKDiario, 30 October 2018. https://okdiario.com/espana/temporal-deja-sin-luz-tres-dias-mas-4-500-personas-asturias-3291859 (checked 29 November 2026)
3. ITC-LAT 07 (RD 223/2008), section 5.12.1. https://normatia.com/es/normativa/reglamento-lineas-alta-tension/2025/instruccion-tecnica-complementaria-itc-lat-07-lineas-aereas-con-conductores/ (checked 29 November 2026)
4. BPA (Bonneville Power Administration), Wildfires & Public Safety. https://www.bpa.gov/learn-and-participate/community-education/wildfires-and-public-safety (checked 29 November 2026)
5. NASA FIRMS, VIIRS S-NPP 375 m archive; field TYPE: 2 – persistent ground heat source. https://firms.modaps.eosdis.nasa.gov/download/ (checked 29 November 2026)
