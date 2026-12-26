---
title: "Lesson 6.2. Layers come into the database"
---

We were able to make a point ourselves: two numbers, latitude and longitude, and one function. But a municipal boundary is not two numbers but more than a thousand points joined in order, and the forest map of Asturias is tens of thousands of such shapes. Nobody types them in by hand: they come as ready-made files in map formats. Today we learn to move such files into the database with the program `ogr2ogr`, to check the coordinate reference system of each layer, and for the first time we open our database in QGIS.

## What we already know

**Where we are in the book.** We are in the second part of the book: space in the database. The span record sheet that the whole book leads to asks about place: which municipality the span stands in, what forest is around it, whether there was a fire nearby. We already have the fire points. To answer "which municipality" and "what forest", the server needs polygons: municipal boundaries and forest patches. Today they come into the database.

**What we already have.** The `pajares` database with the PostGIS extension. The table `firms_2025`: 30,751 points where a satellite saw heat in 2025, in the column `geom` of type `geometry(Point, 4326)`. We know that a geometry is one value that describes a shape: a point, a line or a polygon. We know that the SRID is the number of a coordinate reference system, and that without it coordinates are numbers without units; that 4326 is degrees of latitude and longitude from GPS and satellites, and 25830 is metres in zone 30 for Spain. We can read a geometry as text (`ST_AsText`) and ask for its system (`ST_SRID`). We also remember that a connection to the server needs four things: the computer (Host), the door (Port), the database (Database) and the name (Username).

**What we cannot do yet.** Put a ready-made map layer into the database. With the command `COPY` we loaded CSV tables, but a municipal boundary is not kept in such a file: it is kept in special map formats, GeoPackage and shapefile. `COPY` does not understand them. And each such file has its own coordinate reference system, not necessarily 4326.

**What we do today and why.** We get to know the program `ogr2ogr`, which moves map layers from a file into the database. We move two layers: the municipal boundaries of Spain from the Instituto Geográfico Nacional (a GeoPackage file) and the forest map of Asturias from the ministry (a shapefile). For each layer we read the coordinate reference system before loading, and after loading we check that the server has recorded the same one. We meet two real loading traps. At the end we connect QGIS to the database and see both layers on one map. We cannot do without these two layers from now on: the questions "what is inside a municipality" and "what forest is near the line" are asked of them.

Today we have two working windows. The commands `ogr2ogr` and `ogrinfo` are run in **Terminal**, which we open in section 1. The SQL notes are run as usual in DBeaver on a new sheet for the `pajares` database: in **Connections** we select **pajares**, then **SQL ▾ → New SQL script**. One note is one grey `sql` block and one press of `⌘↩` with the cursor inside it; we leave a blank line between notes. One Terminal command is one grey `bash` block: we copy the whole block and press `↩` (Return). The lesson creates two new tables in the database, `municipalities_ign` and `forest_mfe25`. It does not change the tables of earlier lessons.

## Preparing the data

**Municipal boundaries.** They are kept by the Instituto Geográfico Nacional (IGN) and given out by its download centre, CNIG. The dataset is called "Límites municipales, provinciales y autonómicos": the boundaries of municipalities, provinces and autonomous communities, as recorded in the national register [12].

1. We open the page https://centrodedescargas.cnig.es/CentroDescargas/limites-municipales-provinciales-autonomicos in the browser and scroll down to the table of files.
2. The table has five rows. We need the row **Límites y Unidades Administrativas Actuales** with the format **GeoPackage**, the date 26/11/2026 and the size 243.52 MB. In the **Descarga** column of this row we click the download icon, a downward arrow.
3. The browser downloads the file `lineas_limite.gpkg`. Finder will show its size as 255.3 MB: the site counts a megabyte as 1,024 × 1,024 bytes, while Finder counts it as a million bytes. It is the same file.
4. We move the file to the book's data folder, `~/projects/spatial-sql-lessons/data/`. We do not change the name.

The same page states the terms: the data can be used freely under the CC BY 4.0 licence, naming the source with the words "BDLJE CC-BY 4.0 ign.es", and for our own work based on them, "Obra derivada de BDLJE CC-BY 4.0 ign.es" [12].

**Forest map.** The Mapa Forestal de España 1:25,000 (MFE25) is kept by the Ministerio para la Transición Ecológica y el Reto Demográfico (MITECO). It is the forest map on which the Spanish National Forest Inventory is based: each forest patch is drawn as a polygon, with its tree species recorded.

1. We open the page https://www.miteco.gob.es/es/cartografia-y-sig/ide/descargas/biodiversidad/mfe_asturias.html.
2. We click the link `mfe_principadodeasturias.zip` (84.8 MB, shapefile format). This file must be downloaded in the browser: the ministry's server does not hand it to other programs.
3. In the **Downloads** folder we open the archive with a double click. A folder `mfe_principadodeasturias` appears next to it.
4. We move this whole folder to `~/projects/spatial-sql-lessons/data/`.

The terms on the page: use is free and at no cost, provided the author is named: "© Ministerio para la Transición Ecológica y el Reto Demográfico" [13].

## 1. Where does `ogr2ogr` live, and how do we call it?

Map layers are moved into the database by the program `ogr2ogr`. It is part of **GDAL**, a free library that can read and write hundreds of geodata formats [1]. QGIS uses this same library when it opens a file. `ogr2ogr` has a little brother, `ogrinfo`: it moves nothing, but only tells us what is in a file [2]. Both programs are already on our computer: they came with Postgres\.app [7].

These programs have no windows or buttons. We talk to them in text, in the program **Terminal**. Terminal is a window for notes just like a sheet in DBeaver, only the notes go not to the database server but to the computer itself: "show the files", "run the program".

We open Terminal: `⌘Space`, type `Terminal`, press `↩`. A window appears with one line. At its start are the computer name, the folder and the sign `%`, and after it the cursor blinks. This is the **prompt**: the computer is waiting for a command. We do not type the `%` sign or anything before it; they are not in the book's blocks.

We ask whether Terminal knows the program `ogr2ogr`:

```bash
which ogr2ogr
```

`which` means "where is the program with this name". The answer is one of two.

**First thought:** we have Postgres\.app installed, so Terminal already knows its programs.

If Terminal answered with a full path, the first thought is right, and we can go on to the version check below:

```text
/Applications/Postgres.app/Contents/Versions/latest/bin/ogr2ogr
```

But on a freshly set-up Mac the answer is usually different:

```text
ogr2ogr not found
```

The program is on the disk, but Terminal does not see it. Why? When we write the name of a program, Terminal does not search the whole disk. It looks only in a short list of folders called **PATH**. The Postgres\.app folder is not in this list.

**In short:** PATH is the list of folders in which Terminal looks for a program by its name.

It is like a phone on which we call people by name from the contacts list. A person may live next door, but if they are not in the contacts, the phone will not find them by name. We add the Postgres\.app folder to Terminal's "contacts". The command comes from the Postgres\.app documentation itself [7]:

```bash
sudo mkdir -p /etc/paths.d && echo /Applications/Postgres.app/Contents/Versions/latest/bin | sudo tee /etc/paths.d/postgresapp
```

- `sudo` means "run as administrator". Terminal will ask for `Password:`: this is the password we use to log in to the Mac. As we type, no characters appear, not even asterisks: this is on purpose. We type the password and press `↩`.
- `mkdir -p /etc/paths.d` creates the system folder `paths.d` if it does not exist yet. In it the Mac keeps extra lines for PATH.
- `echo … | sudo tee /etc/paths.d/postgresapp` writes the path to the Postgres\.app programs folder into the file `postgresapp` in this folder.

In reply Terminal repeats the path it has written. Terminal reads the PATH list when it opens, so we close it (`⌘Q`) and open it again. Now we check the version:

```bash
ogr2ogr --version
```

The answer:

```text
GDAL 3.8.5, released 2024/04/02
```

Terminal has found the program by its name.

**On Windows and Linux.** On Windows, `ogr2ogr` and `ogrinfo` are installed together with QGIS from the OSGeo4W installer, and the commands are run in the **OSGeo4W Shell** window [11]. On Linux (Ubuntu, Debian) the GDAL programs are in the package `gdal-bin` [11]. We describe these ways from the documentation; we have not tested them on our own computer.

The last step of preparation is to go to the data folder, so that we do not have to write the long path to a file every time:

```bash
cd ~/projects/spatial-sql-lessons/data
```

`cd` stands for change directory: "go to the folder". `~` is the user's home folder. Terminal answers nothing, but the prompt now shows `data`: we are in the data folder. We look at what is in it:

```bash
ls
```

`ls` stands for list: "show the contents of the folder". Among the files there should be `lineas_limite.gpkg` and the folder `mfe_principadodeasturias`. From here, the `data` folder, we run all the commands of the lesson.

**Rule.** Programs without windows are run in Terminal by name. Terminal looks for them only in the folders of the PATH list: if a program is "not found", we add its folder to PATH rather than look for another program.

## 2. What is inside a GeoPackage file?

We start with the municipal boundaries. Before loading anything, we look at what is inside the file.

**First thought:** one file is one map layer, as one CSV file is one table.

We ask `ogrinfo`:

```bash
ogrinfo lineas_limite.gpkg
```

The answer:

```text
INFO: Open of `lineas_limite.gpkg'
      using driver `GPKG' successful.
1: ll_autonomicas_histo_inspire_peninbal_etrs89 (Multi Line String)
2: ll_autonomicas_vigentes_inspire_canarias_wgs84 (Multi Line String)
3: ll_autonomicas_vigentes_inspire_peninbal_etrs89 (Multi Line String)
4: ll_municipales_histo_inspire_canarias_wgs84 (Multi Line String)
5: ll_municipales_histo_inspire_peninbal_etrs89 (Multi Line String)
6: ll_municipales_vigentes_inspire_canarias_wgs84 (Multi Line String)
7: ll_municipales_vigentes_inspire_peninbal_etrs89 (Multi Line String)
8: ll_provinciales_histo_inspire_peninbal_etrs89 (Multi Line String)
9: ll_provinciales_vigentes_inspire_peninbal_etrs89 (Multi Line String)
10: recintos_autonomicas_inspire_canarias_wgs84 (Multi Polygon)
11: recintos_autonomicas_inspire_peninbal_etrs89 (Multi Polygon)
12: recintos_municipales_inspire_canarias_wgs84 (Multi Polygon)
13: recintos_municipales_inspire_peninbal_etrs89 (Multi Polygon)
14: recintos_provinciales_inspire_canarias_wgs84 (Multi Polygon)
15: recintos_provinciales_inspire_peninbal_etrs89 (Multi Polygon)
16: Zona neutral Marruecos-Ceuta (Multi Line String)
17: Zona neutral Marruecos-Melilla (Multi Line String)
18: layer_styles (None)
```

The first line: the file was opened with the `GPKG` "driver", the part of GDAL that can read GeoPackage. Then come not one layer but eighteen lines. The first thought is wrong.

**GeoPackage** is an open format for geodata. Inside a `.gpkg` file there is a small SQLite database: it can hold any number of tables, each with its own geometry [6]. It is not a single sheet of paper but a whole folder of maps in one file.

**In short:** a GeoPackage is one file with a small database of several layers inside it.

How do we choose the layer we need? We read the names part by part:

| part of the name | what it means |
|---|---|
| `recintos` | "areas": polygons, the territories themselves (type `Multi Polygon`) |
| `ll` | líneas límite: boundary lines, without fill (type `Multi Line String`) |
| `municipales`, `provinciales`, `autonomicas` | municipalities, provinces, autonomous communities |
| `vigentes`, `histo` | current boundaries and historical ones |
| `peninbal_etrs89` | the peninsula and the Balearic Islands (with Ceuta and Melilla), system ETRS89 |
| `canarias_wgs84` | the Canary Islands, system WGS 84 |

In brackets after the name, `ogrinfo` gives the geometry type of the layer. The last line, `layer_styles (None)`, is a system table with display styles for QGIS: it has no geometry.

We need the territories of the municipalities on the peninsula, where Asturias and León are. This is layer 13: `recintos_municipales_inspire_peninbal_etrs89`.

**Rule.** A GeoPackage is a box with many layers. First we look at the list of layers (`ogrinfo` with the file name) and choose the one we need by its name; we load only that one.

## 3. Which coordinate reference system is this layer in?

The layer is chosen. Now the most important question before loading: in which coordinate reference system are its points written.

**First thought:** the boundaries are most likely in degrees of latitude and longitude, so it is 4326, like the FIRMS points.

We check. We ask `ogrinfo` for a summary of one layer:

```bash
ogrinfo -so -nomd lineas_limite.gpkg recintos_municipales_inspire_peninbal_etrs89
```

- `-so` stands for summary only: do not list all the features, but show the main things: the number of features, the extent of the layer, the coordinate reference system and the columns [2].
- `-nomd` stands for no metadata. In this file the layer has a long description for QGIS attached; without this switch it would fill the whole screen [2].
- At the end come the file name and the layer name.

The answer is long. We show its beginning and its end, and replace the middle with dots:

```text
Layer name: recintos_municipales_inspire_peninbal_etrs89
Geometry: Multi Polygon
Feature Count: 8132
Extent: (-9.301516, 35.170445) - (4.327785, 43.792380)
Layer SRS WKT:
GEOGCRS["ETRS89",
    ENSEMBLE["European Terrestrial Reference System 1989 ensemble",
…
        ELLIPSOID["GRS 1980",6378137,298.257222101,
…
    ID["EPSG",4258]]
Data axis to CRS axis mapping: 2,1
FID Column = fid
Geometry Column = geom
INSPIREID: String (24.0)
COUNTRY: String (2.0)
NATLEV: String (128.0)
NATLEVNAME: String (254.0)
NATCODE: String (32.0)
NAMEUNIT: String (128.0)
CODNUT1: String (16.0)
CODNUT2: String (16.0)
CODNUT3: String (16.0)
```

We read from top to bottom:

- `Feature Count: 8132`: the layer has 8,132 features.
- `Extent` is the rectangle that the whole layer fits into: from `-9.3` to `4.3` in `x` and from `35.2` to `43.8` in `y`. These are degrees: longitude from the west coast of Galicia to the east of the Balearic Islands, latitude from the Spanish lands on the coast of Africa to the north coast of Galicia.
- `Layer SRS WKT` is the description of the coordinate reference system in WKT text. The first word, `GEOGCRS`, means "geographic system": degrees on an ellipsoid. The name of the system is `ETRS89`, and in the last line of the description stands its number: `ID["EPSG",4258]`.
- `Geometry Column = geom`: in the file the geometry is in the column `geom`. Below come the ordinary columns, nine of them.

The number is 4258, not 4326. The first thought is wrong: degrees do not yet mean 4326.

How do these two systems differ? Both measure in degrees of latitude and longitude. **WGS 84** (4326) is the world GPS system. **ETRS89** (4258) is the European one: it is tied to the stable part of the Eurasian plate and moves together with Europe [8]. Since 2007 ETRS89 has been the official coordinate reference system of Spain for the peninsula and the Balearic Islands: all official maps of the country must be in it [8]. That is why IGN gives out its boundaries in ETRS89. The difference shows even in the description: the `ELLIPSOID` line has the ellipsoid `GRS 1980`, not the WGS 84 ellipsoid.

For our boundaries the difference between the two systems on the ground is small: CNIG itself says that both systems are compatible with WGS 84, and the boundary lines have an uncertainty of about 40 metres [12]. But for the server 4258 and 4326 are two different numbers. It will not compare shapes with different numbers without being asked; we will see this in section 8. So we do not guess the number of the system from how the numbers look, but read it in the file.

**In short:** the coordinate reference system of a layer is written in the file itself; `ogrinfo -so` shows its description and the EPSG number in the last line.

One more small thing from the answer: `Data axis to CRS axis mapping: 2,1`. By the rules of system 4258, latitude comes first, but in the file `x`, the longitude, is written first. This line says: "in the data the axes are the other way round from the definition of the system". GDAL knows this and takes care of it; all we need to remember is what we already know: in a geometry, `x` is the longitude.

**Rule.** Before loading we read the coordinate reference system of every layer: `ogrinfo -so -nomd file layer`, the line `ID["EPSG",…]` at the end of the description. Degrees come in different systems: 4326, 4258 and others.

## 4. How do we move a layer into the database?

We know which layer we need and which system it is in. We move it. The command is long, so we go through it before running it.

```bash
ogr2ogr -f PostgreSQL PG:"host=localhost port=5432 dbname=pajares user=postgres" lineas_limite.gpkg recintos_municipales_inspire_peninbal_etrs89 -nln municipalities_ign
```

We read it in order. In `ogr2ogr` the order is always: **where to** → **where from** → **which layer** → settings [1].

| part of the command | what it means |
|---|---|
| `ogr2ogr` | the program: move a layer from one format to another |
| `-f PostgreSQL` | format: where we write to, a PostgreSQL database |
| `PG:"host=localhost port=5432 dbname=pajares user=postgres"` | the address of the database: the same four things as in the DBeaver connection, computer, door, database, name [3] |
| `lineas_limite.gpkg` | where from: our file in the current folder |
| `recintos_municipales_inspire_peninbal_etrs89` | which layer of the file to take |
| `-nln municipalities_ign` | new layer name: what to call the table in the database. Without this switch the table would get the long name of the layer |

The name `municipalities_ign` was chosen so as not to confuse the new table with the table `municipalities`, which holds our 78 municipalities of Asturias with INE codes and names: `ign` means "from IGN".

We copy the whole command and press `↩`. When Terminal knocks on the database for the first time, Postgres\.app may ask for permission, as it did for DBeaver: "Terminal wants to connect without a password". We click **OK**.

For about fifteen seconds nothing happens, then the prompt appears again. That is all: no "done", no number of rows. This is the custom in Terminal: if a program says nothing and gives back the prompt, everything went without errors. An error it will announce with the word `ERROR`.

But we do not take silence on trust. We go to DBeaver. In **Connections** we expand **pajares → Schemas → public → Tables** and press `F5`, so that DBeaver asks the server for the list of tables again. The table `municipalities_ign` has appeared. How many rows does it have?

```sql
SELECT count(*)
FROM municipalities_ign;
```

`8132`, as many as the `Feature Count` in the file. Not a single feature has been lost.

Now the main thing: which coordinate reference system did the server record for the new geometry column? PostGIS has a ready-made list of all the geometry columns in the database: **`geometry_columns`**. It is not an ordinary table but a view: PostGIS puts it together from the server's system tables [10]. It has one row for each geometry column: in which table, what the column is called, what the SRID is and what type of shapes.

```sql
SELECT f_table_name, f_geometry_column, srid, type
FROM geometry_columns;
```

Two rows:

```text
firms_2025          geom   4326   POINT
municipalities_ign  geom   4258   MULTIPOLYGON
```

`ogr2ogr` itself read the system of the layer from the file and wrote it into the rule of the column: `geometry(MultiPolygon, 4258)`. The number is the same as the one we read with `ogrinfo` before loading. The geometry column is called `geom`, as in the file, and as the column of the FIRMS points.

**In short:** `geometry_columns` is the list of all geometry columns in the database: table, column, SRID, type. It is the first thing we look at after loading a layer.

We look at the columns of the table. In DBeaver we double-click `municipalities_ign` in the tree and open the **Columns** tab. The column names are the same as in the file, but in small letters: `inspireid`, `natcode`, `nameunit`, `codnut2`. `ogr2ogr` does this by default [3]: PostgreSQL itself turns names without quotes into small letters, and with capital letters in the names we would have to write quotes every time. The first column, `fid`, is the feature number; it has become the primary key. `ogr2ogr` has also built a spatial index on the column `geom`; we will look at what that is when we speed up searching by place.

We find Siero and look at what is recorded for the municipality:

```sql
SELECT natcode, nameunit, codnut2, codnut3, ST_NPoints(geom)
FROM municipalities_ign
WHERE nameunit = 'Siero';
```

`34033333066`, `Siero`, `ES12`, `ES120`, `1089`.

- `natcode` is the national code. Its last five digits, `33066`, are the INE code of the municipality of Siero: 33 is the province of Asturias, 066 the number of the municipality.
- `codnut2` and `codnut3` are the codes of the European NUTS regions: `ES12` is the Principado de Asturias, `ES120` the province of Asturias.
- `ST_NPoints(geom)` is a function that counts the vertices of a shape. The boundary of Siero is 1,089 points. That is why such shapes are not typed in by hand.

And the type `MULTIPOLYGON`: why "multi"? Because a municipality is not always one piece of land. We count the pieces with the function `ST_NumGeometries`, which returns how many parts a shape is made of:

```sql
SELECT nameunit, ST_NumGeometries(geom) AS parts
FROM municipalities_ign
WHERE codnut2 = 'ES12'
ORDER BY parts DESC
LIMIT 3;
```

`Valdés` 213, `Cudillero` 125, `Gozón` 64. These are coastal municipalities: every islet and every rock off the coast is a separate piece of the same municipality. A polygon with several parts is called a **multipolygon** (MultiPolygon).

The last check is one of meaning. Asturias has 78 municipalities, and all of them are in our table `municipalities`. Have all 78 come in the new layer too? We look for them by INE code. In the new table the code is hidden at the end of `natcode`; the last five characters of a text are returned by the function `right(text, 5)`:

```sql
SELECT right('34033333066', 5);
```

`33066`. Now we join the new Asturias layer with the table `municipalities` by code. We need `LEFT JOIN`: then a municipality from the new layer stays in the answer even if it found no match in `municipalities`, and `count(m.ine_code)` does not count it.

```sql
SELECT count(*) AS ign_asturias, count(m.ine_code) AS found
FROM municipalities_ign g
LEFT JOIN municipalities m
  ON m.ine_code = right(g.natcode, 5)
WHERE g.codnut2 = 'ES12';
```

`78`, `78`: the new layer has 78 municipalities of Asturias, and each found its match in our table. We joined by code, not by name, and with good reason: two municipalities are written differently in the two sources. The INE table has `Franco, El` and `Regueras, Las`, while IGN has `El Franco` and `Las Regueras`. Their code is the same.

**Rule.** A layer is moved by `ogr2ogr` in the order "where to → where from → which layer → settings". After loading there are three checks: the number of rows against `Feature Count`, the SRID and type in `geometry_columns` against what `ogrinfo` showed, and a check of meaning against the data we already have.

## 5. What happens if we load the layer again?

We imagine an ordinary working day: we ran the command, got distracted, cannot remember whether it finished, and run it again. Or we corrected something in the file and want to load it again.

**First thought:** the table already exists, so `ogr2ogr` will either refuse and say it exists, or replace it with a new one.

We check. We run the same command again:

```bash
ogr2ogr -f PostgreSQL PG:"host=localhost port=5432 dbname=pajares user=postgres" lineas_limite.gpkg recintos_municipales_inspire_peninbal_etrs89 -nln municipalities_ign
```

Again fifteen seconds of silence and the prompt. Not a word about an error. We count the rows in DBeaver:

```sql
SELECT count(*), count(DISTINCT natcode)
FROM municipalities_ign;
```

`16264`, `8132`. There are twice as many rows, but still 8,132 different municipalities: each municipality is now in the table twice. `ogr2ogr` silently added the layer to the end of the existing table. The first thought is wrong, and this is a dangerous mistake: if we then count fires by municipality, each fire will be counted twice, and the server will say nothing.

To load a layer again, we have to tell `ogr2ogr` directly what to do with the old table [1]:

| switch | what it does |
|---|---|
| `-overwrite` | drop the old table, create it again empty, and then load the layer |
| `-append` | add the features to the end of the old table (as we have just done without meaning to) |

We repair the table: we load it once more with `-overwrite` at the end of the command.

```bash
ogr2ogr -f PostgreSQL PG:"host=localhost port=5432 dbname=pajares user=postgres" lineas_limite.gpkg recintos_municipales_inspire_peninbal_etrs89 -nln municipalities_ign -overwrite
```

And we check:

```sql
SELECT count(*), count(DISTINCT natcode)
FROM municipalities_ign;
```

`8132`, `8132`: each municipality is there once again.

**Rule.** Loading again with `ogr2ogr` into an existing table adds the rows instead of replacing them, and says nothing about it. We load again only with `-overwrite`, and after every load we count the rows.

## 6. What is a shapefile made of?

The second layer is the forest map. It came in another format: **shapefile**. It is one of the oldest formats for map layers: the company Esri described it in the 1990s [5], and almost all map programs still understand it, including QGIS and GDAL [4]. We look at what is in the folder:

```bash
ls mfe_principadodeasturias
```

The answer:

```text
MFE_12.CPG
MFE_12.dbf
MFE_12.prj
MFE_12.sbn
MFE_12.sbx
MFE_12.shp
MFE_12.shp.xml
MFE_12.shx
MaximaActualidadMFE25_50_Dic2021_dd.xlsx
```

**First thought:** the shapefile is the file `MFE_12.shp`, and the rest are extras we can do without.

But it is not so. A shapefile is not one file but a family of files with one name and different endings. Three of them are required [5]:

| file | what it holds |
|---|---|
| `.shp` | the shapes themselves: the coordinates of the vertices |
| `.shx` | an index of contents: where each shape starts in the `.shp` file |
| `.dbf` | a table of attributes: one row for each shape (the old dBASE table format) |

The others are optional, but two of them matter a lot to us [4]:

| file | what it holds |
|---|---|
| `.prj` | the coordinate reference system of the layer, as text |
| `.cpg` | the text encoding of the `.dbf`: how to read the letters `ñ`, `á` |
| `.sbn`, `.sbx` | a spatial index for Esri programs |
| `.shp.xml` | a description of the layer (metadata) |

The last file in the folder, an Excel table, is not part of the shapefile: it is the MFE25 dictionary, which explains the codes and columns.

Without `.prj` the shapes remain, but the layer will not know its coordinate reference system: the coordinates become numbers without units. So the files of a shapefile are always copied and moved together, as a whole family.

We look into the "card" of the coordinate reference system. The command `cat` shows the contents of a text file:

```bash
cat mfe_principadodeasturias/MFE_12.prj
```

The answer is one long line:

```text
PROJCS["ETRS_1989_UTM_Zone_30N",GEOGCS["GCS_ETRS_1989",DATUM["D_ETRS_1989",SPHEROID["GRS_1980",6378137.0,298.257222101]],PRIMEM["Greenwich",0.0],UNIT["Degree",0.0174532925199433]],PROJECTION["Transverse_Mercator"],PARAMETER["False_Easting",500000.0],PARAMETER["False_Northing",0.0],PARAMETER["Central_Meridian",-3.0],PARAMETER["Scale_Factor",0.9996],PARAMETER["Latitude_Of_Origin",0.0],UNIT["Meter",1.0]]
```

This is the same WKT language, only in Esri's old variant. We read the main things: `PROJCS` means "projected system", that is, the coordinates are not in degrees but on a flat map; `ETRS_1989_UTM_Zone_30N` is ETRS89, UTM projection, zone 30 of the northern hemisphere; `UNIT["Meter",1.0]` means the unit is the metre. There is no EPSG number in this file. Will GDAL recognise it? We ask for a summary:

```bash
ogrinfo -so -nomd mfe_principadodeasturias/MFE_12.shp MFE_12
```

A shapefile has one layer, and its name is the file name without the ending, `MFE_12`. We show the lines of the answer we need:

```text
Layer name: MFE_12
Geometry: Polygon
Feature Count: 33726
Extent: (161252.756900, 4754676.134700) - (377635.823400, 4838812.428600)
Layer SRS WKT:
PROJCRS["ETRS89 / UTM zone 30N",
…
    ID["EPSG",25830]]
Data axis to CRS axis mapping: 1,2
Poligon: Integer64 (10.0)
…
Shape_Area: Real (19.11)
```

GDAL compared the description in `.prj` with the EPSG list and found the number itself: `ID["EPSG",25830]` [4]. This is that system 25830, metres in zone 30 for Spain. The layer has 33,726 forest patches.

We look at the `Extent`. The numbers are quite different from those of the boundaries: not `-9…4` but hundreds of thousands and millions. These are metres. `x` is metres from a reference line in the UTM zone, `y` is metres from the equator. How many metres is it from the equator to Asturias? Asturias lies at about 43 degrees north latitude, and one degree of latitude is about 111 kilometres. We ask the server, our calculator:

```sql
SELECT 43 * 111;
```

`4773` kilometres, that is, about 4.8 million metres. In the `Extent`, `y` runs from 4,754,676 to 4,838,812 metres. It agrees: this is Asturias, and these are metres.

**Rule.** A shapefile is a family of files with one name: `.shp`, `.shx` and `.dbf` are required, and `.prj` holds the coordinate reference system. We always move them together. The `Extent` shows the units at once: small numbers are degrees, hundreds of thousands and millions are metres; the exact number of the system is shown by `ogrinfo`.

## 7. Why did the server refuse the forest map?

We move the second layer with the same command. There are three differences: another file, another table name and one more setting. A shapefile, unlike a GeoPackage, has no name for the geometry column, and without a hint `ogr2ogr` would call it `wkb_geometry` [3]. We want `geom`, as throughout the book. The column name is set with a layer creation option: `-lco` (layer creation option), followed by `GEOMETRY_NAME=geom`.

```bash
ogr2ogr -f PostgreSQL PG:"host=localhost port=5432 dbname=pajares user=postgres" mfe_principadodeasturias/MFE_12.shp -nln forest_mfe25 -lco GEOMETRY_NAME=geom
```

**First thought:** the command is the same as for the boundaries, only the file is different, so the result will be the same too: silence and a new table.

After a few seconds Terminal answers:

```text
ERROR 1: COPY statement failed.
ERROR:  numeric field overflow
DETAIL:  A field with precision 18, scale 11 must round to an absolute value less than 10^7.
CONTEXT:  COPY forest_mfe25, line 888, column shape_area: "11014240.39470000006"
```

The server refused. The first thought is wrong. We go through the answer line by line.

- `COPY statement failed`: `ogr2ogr` passes the features to the server with the same `COPY` command we used to load CSV tables. And the `COPY` failed.
- `numeric field overflow`: the number did not fit into the column.
- `DETAIL` gives the details: the column is defined as a number with 18 digits, 11 of them after the decimal point. So only 7 digits are left before the point, and the number must be less than 10 million.
- `CONTEXT` says where: line 888, column `shape_area`, value `11014240.39470000006`. Here there are 8 digits before the point.

Where does a column with such digits come from? From the file itself. The `ogrinfo` summary said `Shape_Area: Real (19.11)`: in a `.dbf` table the width of each column is declared in advance. `ogr2ogr` honestly carried this promise over into the database and created the column `numeric(18,11)`, "no more than 7 digits before the point". But the file did not keep its promise: one patch has an area of 11,014,240 square metres, which is more than 1,100 hectares, and it does not fit into the declared width. The server does not accept such a number, and rightly so: it will not quietly cut data short.

And what about the table? We look in DBeaver:

```sql
SELECT count(*)
FROM forest_mfe25;
```

The server answers:

```text
SQL Error [42P01]: ERROR: relation "forest_mfe25" does not exist
```

There is no table at all, although the first 887 rows were fine. This is how a transaction works: a group of changes that are saved all together or not at all. Like corrections in pencil in a field log: until they are gone over in pen, they can be rubbed out, and the log looks as if nothing had happened. The load failed, and the server rubbed out everything it had managed to write, together with the table itself. This is good: we do not have a half-finished table with half the forest missing without our knowing it.

How do we load it? We need to tell `ogr2ogr` not to carry over the declared widths from the `.dbf` but to use roomy types. Another layer creation option does this, `PRECISION=NO`. With it `ogr2ogr` creates `double precision` columns for numbers with a fraction, `integer` or `bigint` for whole numbers, and `varchar` with no length limit for text [3].

```bash
ogr2ogr -f PostgreSQL PG:"host=localhost port=5432 dbname=pajares user=postgres" mfe_principadodeasturias/MFE_12.shp -nln forest_mfe25 -lco GEOMETRY_NAME=geom -lco PRECISION=NO
```

Each layer creation option is written with its own `-lco`. Silence, the prompt: the load went through. We check, as after the boundaries: rows, SRID, type.

```sql
SELECT count(*)
FROM forest_mfe25;
```

`33726`, as the `Feature Count` in the file.

```sql
SELECT f_table_name, f_geometry_column, srid, type
FROM geometry_columns;
```

Three rows:

```text
firms_2025          geom   4326   POINT
forest_mfe25        geom   25830  POLYGON
municipalities_ign  geom   4258   MULTIPOLYGON
```

The forest has `geom`, the number 25830, as `ogrinfo` showed, and the type `POLYGON`: that is how the layer is declared in the file itself (`Geometry: Polygon`). The primary key is the column `ogc_fid`: this is what `ogr2ogr` calls the feature number when the file has no number column of its own [3].

**Rule.** A `.dbf` table declares the width of each column, and the data do not always fit into it. If a load fails with `numeric field overflow`, we add `-lco PRECISION=NO`. A failed load leaves nothing in the database, so it can simply be repeated.

## 8. Can layers in different coordinate reference systems be compared?

Now the database has three layers of Asturias, and each has its own system: the FIRMS points 4326, the municipalities 4258, the forest 25830.

**First thought:** all three layers describe the same Asturias, so the server can compare them with each other straight away.

We check on a simple question: how far from Siero is the first forest patch in the table? The distance between two shapes is worked out by the function `ST_Distance`. We will talk about it in detail when we start asking "what is near"; for now all that matters is how the server answers.

```sql
SELECT ST_Distance(m.geom, f.geom)
FROM municipalities_ign m, forest_mfe25 f
WHERE m.nameunit = 'Siero'
  AND f.ogc_fid = 1;
```

`FROM municipalities_ign m, forest_mfe25 f` is two tables separated by a comma: the server makes pairs of their rows, and `WHERE` keeps one pair, Siero and patch number 1. The server answers:

```text
SQL Error [XX000]: ERROR: ST_Distance: Operation on mixed SRID geometries (MultiPolygon, 4258) != (Polygon, 25830)
```

In plain words: an operation on geometries with mixed SRIDs, a multipolygon in 4258 against a polygon in 25830. The server refuses. The first thought is wrong.

And rightly so. The coordinates of Siero are degrees, about `-5.6` and `43.4`. Those of the forest patch are metres, hundreds of thousands and millions. If we simply subtracted one set of numbers from the other, we would get nonsense: like adding 15 metres and 15 seconds. First both shapes have to be brought into one coordinate reference system. How to do this is the subject of the next lesson.

**Rule.** The server compares shapes only in one coordinate reference system, and refuses if the numbers differ. So we check the SRID of each layer as soon as we load it: later, every question about "what is where" starts with all the layers being in one system.

## 9. How do we see our layers on a map in QGIS?

DBeaver shows the geometry of one note on a map. But working with a map, looking at several layers at once, colouring them, zooming in, is easier in **QGIS**. It is a free map program, and for our database just one more client, a window to the server like DBeaver.

**Installing QGIS.** The page https://qgis.org/download/ has two versions: the newest, QGIS 4.4, and the version with long-term support, the **Long Term Release (LTR)**, QGIS 3.44 [9]. The LTR changes less often; the new version gets new features sooner. Either will do for this lesson: the windows and buttons we need have the same names in both. The figures of the lesson were made in QGIS 4.4. On a Mac we download the DMG installer, open it and move QGIS to the Applications folder, like any program. On Windows we install it from the MSI or OSGeo4W installer, on Linux following the instructions for our system on the same page.

**Connecting QGIS to the database.** For this we need the same four things as for DBeaver and for `ogr2ogr`.

1. We open QGIS and on the start page double-click **New Empty Project**.
2. On the left is the **Browser** panel, an explorer of all data sources. It has a row **PostgreSQL** with an elephant icon. We right-click it and choose **New Connection…**.
3. The window **Create a New PostgreSQL Connection** opens [9]. We fill it in:
   - **Name:** `pajares`: this is what the connection will be called in the list;
   - **Host:** `localhost`, **Port:** `5432`, **Database:** `pajares`. On a Mac the **Host** field can be left empty, as in Fig. 1: then QGIS connects to the server on the same computer, that is, to the same `localhost`, only through the Mac's internal channel, without a network "door";
   - below, in the **Authentication** part, on the **Basic** tab: **User name** `postgres`; on a Mac we leave **Password** empty. On Windows and Linux we type the password of the user `postgres` and tick **Store** to the right of the password, so that QGIS does not ask for it every time. Below the password QGIS warns: `Warning: credentials stored as plain text in project file`. So we never give anyone a project file with a password in it.
4. We click **Test Connection**. Postgres\.app asks for permission for QGIS, as it once did for DBeaver (Fig. 2); we click **OK**. A bar appears at the top of the window with the words `Connection to pajares was successful.`
5. We click **OK**. The window closes.

![Fig. 1. The window Create a New PostgreSQL Connection: the connection name, computer, door and database (1), the user name on the Basic tab (2), Test Connection (3), the tick box Also list tables with no geometry (4), OK (5).](../../images/ch06/06-02-01-qgis-connection.png)

![Fig. 2. Postgres\.app: QGIS wants to connect without a password. We click OK (1).](../../images/ch06/06-02-02-postgres-permission.png)

In **Browser** an arrow has appeared by the row **PostgreSQL**. We expand it: **pajares → public**. Inside are three layers: `firms_2025`, `forest_mfe25` and `municipalities_ign`. The tables `calls_112`, `population` and the others are not here. Why? By default QGIS shows only tables with a geometry column: the connection window has the tick box **Also list tables with no geometry**, and it is off [9]. A map needs only layers.

**Putting the layers on the map.** We drag `municipalities_ign` with the mouse from **Browser** onto the large white area: this is the map area. The municipalities of Spain appear. Then we drag `forest_mfe25`. Both layers appear in the **Layers** panel at the top left: the upper layer is drawn over the lower one. The forest patches lie over the municipalities as a dark patch in the north of the peninsula, exactly where Asturias is (Fig. 3). QGIS chooses the colours of the layers itself, at random, so ours may be different. We zoom in on Asturias with the mouse wheel: the forest patches lie within the boundaries of Asturias, with no visible shift.

![Fig. 3. Two layers from the database in QGIS: the Layers panel (1), the PostgreSQL row in the Browser panel (2), the MFE25 forest in the place of Asturias (3), the project coordinate reference system EPSG:4258 (4).](../../images/ch06/06-02-03-qgis-map.png)

But the two layers have different coordinate reference systems, and the server has just refused to compare them. Why does QGIS put them together? We look at the bottom right corner of the QGIS window: it says `EPSG:4258`. This is the coordinate reference system of the **project**, of the whole map. QGIS took it from the first layer we put down, and it recalculates each further layer into the project system on the fly, only for display. In the database the forest stays in 25830.

This is handy, but it is also a trap. On the map the layers match, and it is easy to think that they can be worked with together straight away. But an SQL note gets what is in the database: two different systems. So we trust our eyes on the map to see that the data are in place, but we check the SRID in `geometry_columns`.

**The whole database in one window.** In **Browser** we see only layers. The whole database, with all its tables, can be seen in the **DB Manager** window: the menu **Database → DB Manager…**. On its left we expand **PostgreSQL → pajares → public** (Fig. 4). Here are all our tables, and each one's icon says what it is: a grid table is an ordinary table without geometry (`calls_112`, `population`), points are a point layer (`firms_2025`), a polygon is a polygon layer (`forest_mfe25`, `municipalities_ign`), a green frame is a view (`day_totals`, `day_totals_saved` and `geometry_columns`, which we asked today). It is the same database as in DBeaver: the clients are different, but the archive is one.

![Fig. 4. DB Manager: all the tables and views of the public schema of the pajares database (1).](../../images/ch06/06-02-04-db-manager.png)

**Rule.** QGIS connects to the database with the same four things as any client, and shows the tables with geometry as layers. It brings different coordinate reference systems to the project system on the fly, but only on screen; in the database everything stays as it was.

## Applying it to any data

Every time a map layer comes to us in a file, we ask ourselves:

1. **What is inside the file?** `ogrinfo file`: the list of layers. A GeoPackage may have many; a shapefile has one layer, but several files in the family, and all are needed together.
2. **Which coordinate reference system?** `ogrinfo -so -nomd file layer`: the number in `ID["EPSG",…]`. We do not guess from how the numbers look: degrees come in 4326, 4258 and other systems, metres in different zones.
3. **What do we call the table and the column?** `-nln table_name`; if the source has no name for the geometry column, `-lco GEOMETRY_NAME=geom`.
4. **Does the table already exist?** We load again only with `-overwrite`. Without it the rows are added.
5. **Did the load fail?** We read `ERROR` and `DETAIL`. For a shapefile with `numeric field overflow`, `-lco PRECISION=NO`. After an error there is no table, so we repeat.
6. **How do we check?** The number of rows against `Feature Count`, the SRID and type in `geometry_columns` against what `ogrinfo` showed, a check of meaning against data we already know, and a look at the map in QGIS.

## We save the sheet

`⌘S` → right-click the tab → **Rename File** → `06_02_layers.sql`.

## Programmer's tricks

`ogrinfo` can look not only into files but also into the database. Instead of a file name we give it the same database address as `ogr2ogr`:

```bash
ogrinfo PG:"host=localhost port=5432 dbname=pajares user=postgres"
```

The answer:

```text
INFO: Open of `PG:host=localhost port=5432 dbname=pajares user=postgres'
      using driver `PostgreSQL' successful.
1: firms_2025 (Point)
2: municipalities_ign (Multi Polygon)
3: forest_mfe25 (Polygon)
```

For GDAL the database is a set of layers just like a GeoPackage file: the same three layers that QGIS sees. That is why `ogr2ogr` also works in both directions: if we swap "where to" and "where from", it exports a table from the database to a file, for example to give a layer to a colleague who has no database.

## Worth knowing

The CNIG dataset page says that the municipal boundary lines have an uncertainty of about 40 metres [12]. Many boundaries were once described in words in legal acts, then drawn on the paper maps of the time, and only later digitised; each step added inaccuracy. The same page says that some stretches of boundary are "provisionales", provisional: there is no legal document for them, and the line was drawn only to close the polygon. This is an important lesson for us: if a tower of the line stands a few metres from a municipal boundary, this layer cannot tell us which municipality it stands in. An answer cannot be more accurate than the data.

## Possible errors

**`zsh: command not found: ogr2ogr`.** Terminal did not find the program: its folder is not in the PATH list. We add the Postgres\.app folder to PATH (section 1) and open Terminal again.

**`lineas_limite.gpkg: No such file or directory`.** The program did not find the file in the current folder. `ogrinfo` then adds the line `unable to open`, and `ogr2ogr` a long list of the drivers it tried to open the file with: this is not many errors but one. We go to the data folder, `cd ~/projects/spatial-sql-lessons/data`, and check with `ls` that the file is there.

**`Couldn't fetch requested layer 'recintos_municipales'!`.** Wrong layer name. We copy the whole name from the answer of `ogrinfo`.

**`FATAL: database "pajares" does not exist`.** A mistake in the database name in the address `PG:"…"`, or the connection went to the wrong server. `ogr2ogr` does not create a database: it must already exist.

**The table has twice as many rows as the file.** The load was run a second time without `-overwrite`, and `ogr2ogr` silently added the layer. We load again with `-overwrite` and count the rows.

**`numeric field overflow` when loading a shapefile.** The data do not fit into the column width declared in the `.dbf`. We add `-lco PRECISION=NO`.

**`Operation on mixed SRID geometries`, code `XX000`.** Shapes in different coordinate reference systems have met in one note. The server does not compare them; first they have to be brought into one system.

**In the Postgres\.app window we clicked Don't Allow.** Then Terminal or QGIS will not be let in without a password. The permission can be changed later in the Postgres\.app settings.

**On Windows and Linux `ogr2ogr` answers with a password error (`no password supplied` or `password authentication failed`).** On these systems the server lets users in only with a password, and the address has none or the wrong one. The password of the user `postgres` must be added to the database address: `PG:"host=localhost port=5432 dbname=pajares user=postgres password=<password>"`, where `<password>` is the password set when the server was installed [3].

## What we understood

Map layers come into the database not by hand but through the program `ogr2ogr`, and for every layer we check the coordinate reference system before and after loading.

- `ogr2ogr` and `ogrinfo` are programs of the GDAL library; they are run in Terminal, which looks for programs in the folders of the PATH list.
- A GeoPackage is one file with a small database and many layers; a shapefile is a family of files, `.shp`, `.shx`, `.dbf`, and `.prj` holds the coordinate reference system.
- Before loading, `ogrinfo -so -nomd` shows the number of features, the `Extent` and the coordinate reference system with its EPSG number. Degrees do not yet mean 4326: the IGN boundaries are in 4258 (ETRS89), and the MFE25 forest is in metres, in 25830.
- `ogr2ogr` writes in the order "where to → where from → which layer → settings": `-f PostgreSQL`, the address `PG:"…"`, the file, the layer, `-nln`, `-lco`. It carries the coordinate reference system over from the file into the rule of the column by itself.
- Loading again without `-overwrite` silently doubles the rows; a failed load leaves nothing.
- After loading: the number of rows, `geometry_columns`, a check of meaning and the map.
- The server does not compare shapes in different coordinate reference systems, while QGIS puts them together only on screen.

Now the database has fire points, municipal boundaries and forest, but in three different coordinate reference systems. Next we learn to bring layers into one system and to measure distances and areas in metres.

## Three questions

**1. Why must the coordinate reference system of a layer be read in the file rather than guessed from the coordinates?**

:::{dropdown} Answer

The numbers show only the units: small numbers are degrees, hundreds of thousands and millions are metres. But degrees come in different systems (4326, 4258), and metres in different zones. The server tells them apart by number and will not compare shapes with different numbers. The exact number is shown by `ogrinfo -so` in the line `ID["EPSG",…]`.
:::

**2. The load command was run twice. What is in the table, and how do we fix it?**

:::{dropdown} Answer

Every feature is there twice: without switches `ogr2ogr` adds the layer to an existing table and says nothing. We fix it by loading the layer again with `-overwrite`: it drops the old table and creates a new one. After the load we compare the number of rows with `Feature Count`.
:::

**3. The municipalities and forest layers lie exactly on top of each other on the QGIS map. Does this mean an SQL note can compare their shapes straight away?**

:::{dropdown} Answer

No. QGIS recalculates the layers into the project system on the fly, but only for display. In the database the municipalities stay in 4258 and the forest in 25830, and the server will refuse with the error `Operation on mixed SRID geometries`. First both layers have to be brought into one system.
:::

## Warm-up

The first five tasks go through the steps of the lesson on another layer of the same file: the municipalities of the Canary Islands. We run the Terminal commands from the `data` folder.

**4. Which layer of the file `lineas_limite.gpkg` holds the territories of the municipalities of the Canary Islands?**

:::{dropdown} Answer

```bash
ogrinfo lineas_limite.gpkg
```

In the list of layers it is line 12: `recintos_municipales_inspire_canarias_wgs84 (Multi Polygon)`. `recintos` means territories, `municipales` municipalities, `canarias` the Canary Islands.
:::

**5. How many features does this layer have, and which coordinate reference system is it in?**

:::{dropdown} Answer

```bash
ogrinfo -so -nomd lineas_limite.gpkg recintos_municipales_inspire_canarias_wgs84
```

`Feature Count: 88`; the description of the system starts with `GEOGCRS["WGS 84"` and ends with `ID["EPSG",4326]]`. These are degrees, as for the peninsula, but the system is different: 4326, not 4258.
:::

**6. Move this layer into the database, into the table `municipalities_canarias`.**

:::{dropdown} Answer

```bash
ogr2ogr -f PostgreSQL PG:"host=localhost port=5432 dbname=pajares user=postgres" lineas_limite.gpkg recintos_municipales_inspire_canarias_wgs84 -nln municipalities_canarias
```

Terminal says nothing and gives back the prompt: the load went through.
:::

**7. Check the load: the number of rows, the SRID and the type of the geometry column.**

:::{dropdown} Answer

```sql
SELECT count(*)
FROM municipalities_canarias;
```

`88`, as the `Feature Count`.

```sql
SELECT f_table_name, f_geometry_column, srid, type
FROM geometry_columns
WHERE f_table_name = 'municipalities_canarias';
```

`municipalities_canarias`, `geom`, `4326`, `MULTIPOLYGON`: the same system that `ogrinfo` showed.
:::

**8. Which municipality of the Canary Islands is made up of the largest number of parts?**

:::{dropdown} Answer

```sql
SELECT nameunit, ST_NumGeometries(geom) AS parts
FROM municipalities_canarias
ORDER BY parts DESC
LIMIT 1;
```

`Santa Cruz de Tenerife`, `254`: a coastal municipality has many islets and rocks, and each is a separate part of the multipolygon.
:::

The last three tasks are on what we learnt earlier.

**9. Which municipality of Asturias had the largest population in 2026?**

:::{dropdown} Answer

```sql
SELECT municipality, population
FROM population
WHERE year = 2026
ORDER BY population DESC
LIMIT 1;
```

`Gijón`, `272039`.
:::

**10. How many incidents in all are recorded in the 112 calls for the municipality of Lena?**

:::{dropdown} Answer

```sql
SELECT sum(incidents)
FROM calls_112
WHERE municipality = 'Lena';
```

`617`.
:::

**11. How many FIRMS points of 2025 are there at each confidence level of the instrument?**

:::{dropdown} Answer

```sql
SELECT confidence, count(*)
FROM firms_2025
GROUP BY confidence
ORDER BY confidence;
```

`h` 3,020, `l` 1,739, `n` 25,992: most often the instrument's confidence is nominal.
:::

## Sources

1. GDAL Documentation, ogr2ogr – https://gdal.org/en/stable/programs/ogr2ogr.html (checked 24.12.2026).
2. GDAL Documentation, ogrinfo – https://gdal.org/en/stable/programs/ogrinfo.html (checked 24.12.2026).
3. GDAL Documentation, PostgreSQL / PostGIS driver: the `PG:` address, the options `GEOMETRY_NAME`, `PRECISION`, `LAUNDER`, `FID` – https://gdal.org/en/stable/drivers/vector/pg.html (checked 24.12.2026).
4. GDAL Documentation, ESRI Shapefile driver: the files `.prj`, `.cpg`, `.sbn`, `.sbx` – https://gdal.org/en/stable/drivers/vector/shapefile.html (checked 24.12.2026).
5. ESRI Shapefile Technical Description, An ESRI White Paper, July 1998 – https://www.esri.com/content/dam/esrisites/sitecore-archive/Files/Pdfs/library/whitepapers/pdfs/shapefile.pdf (checked 24.12.2026).
6. GeoPackage Encoding Standard, Open Geospatial Consortium: "a GeoPackage is the SQLite container" – https://www.geopackage.org/ (checked 24.12.2026).
7. Postgres\.app, Command Line Tools: list of programs (including `ogr2ogr`, `ogrinfo`) and setting up PATH – https://postgresapp.com/documentation/cli-tools.html (checked 24.12.2026).
8. Real Decreto 1071/2007, de 27 de julio, por el que se regula el sistema geodésico de referencia oficial en España, BOE núm. 207, 29.08.2007 – https://www.boe.es/buscar/act.php?id=BOE-A-2007-15822 (checked 24.12.2026).
9. QGIS, Download – https://qgis.org/download/; QGIS 3.44 User Manual, Opening Data: PostgreSQL connection – https://docs.qgis.org/3.44/en/docs/user_manual/managing_data_source/opening_data.html (checked 24.12.2026).
10. PostGIS Documentation, The GEOMETRY_COLUMNS View – https://postgis.net/docs/using_postgis_dbmanagement.html (checked 24.12.2026).
11. OSGeo4W – https://trac.osgeo.org/osgeo4w/; Ubuntu Packages, gdal-bin – https://packages.ubuntu.com/noble/gdal-bin (checked 24.12.2026).
12. Data: CNIG, Límites municipales, provinciales y autonómicos, file "Límites y Unidades Administrativas Actuales", GeoPackage, version 26/11/2026 – https://centrodedescargas.cnig.es/CentroDescargas/limites-municipales-provinciales-autonomicos (downloaded 24.12.2026; 8,132 features in the layer `recintos_municipales_inspire_peninbal_etrs89`). «BDLJE CC-BY 4.0 ign.es».
13. Data: MITECO, Mapa Forestal de España 1:25,000 (MFE25), Principado de Asturias, `mfe_principadodeasturias.zip` – https://www.miteco.gob.es/es/cartografia-y-sig/ide/descargas/biodiversidad/mfe_asturias.html (33,726 patches in `MFE_12.shp`). «© Ministerio para la Transición Ecológica y el Reto Demográfico».
