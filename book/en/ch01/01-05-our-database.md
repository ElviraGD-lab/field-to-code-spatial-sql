---
title: "Lesson 1.5. Our database"
---

The idea of the lesson: a project database is a separate store on the server, and we prepare it with commands. We write these commands so that they can be repeated without harm.

## What we already know

**What we already have.** The PostgreSQL server is running on our computer, and DBeaver is connected to it: the connection `PostgreSQL@localhost` knows the computer, port 5432, the database and the user name. We can open a sheet and send notes: `⌘↩` runs the note where the cursor is. The server answers with a table, `AS` gives the answer column a name, and `SELECT version();` tells us about the server. To a broken note the server answers with an error giving the code, the text and the place. All these notes went to the database `postgres`. The server creates this database itself when it is installed, and every server has it: we go into it while we do not have a database of our own yet [5].

**What we cannot do yet.** Keep the project's data separately. Putting them into `postgres` would be like leaving our folders in the archive's shared waiting room.

**What we do today.** We set up the project's own database. We call it `pajares`, like the project itself. Then we switch on PostGIS in it, so that the database understands geometry. And we learn to run not one note but a whole sheet of notes at once.

## We create the database

We open DBeaver, expand the `PostgreSQL@localhost` connection in **Connections** and open a new sheet: **SQL ▾ → New SQL script**. We write one note:

```sql
CREATE DATABASE pajares;
```

We go through it:

- `CREATE` starts every command that creates something on the server.
- `DATABASE` says what we are creating: a database.
- `pajares` is its name. We write names in Latin letters, in lower case, without spaces.

We put the cursor on the line and press `⌘↩`.

![Fig. 1. The CREATE DATABASE note (1); instead of Results, the Statistics 1 tab (2); the run time (3); the note that ran (4).](../../images/ch01/01-05-01-create-database.png)

At the bottom, the tab that opened is not **Results** but **Statistics 1**. This is new. `SELECT` asked a question, and the server answered with a table. `CREATE` asks nothing; it does something. There is nothing to show as a table, so DBeaver shows a report on the run:

- **Updated Rows 0**: no rows in any table changed. We created a database; we did not change data.
- **Execute time 0.222s**: how long the work took. This is noticeably longer than a simple sum like `SELECT 1 + 1`, because the server was creating a new database on disk.
- **Query**: which note ran.

In the screenshot the note is typed in lower case, `create database`, and the server ran it. The server does not care whether the words are in capitals or lower case. Capitals are a programmers' habit that makes the language words easier to tell apart from names. In the book we write SQL words in capitals.

On Linux we write the note a little longer, for a reason we will see in the next section:

```sql
CREATE DATABASE pajares ENCODING 'UTF8' LOCALE 'C.UTF-8' TEMPLATE template0;
```

`ENCODING 'UTF8'` says in which encoding the text is stored; `LOCALE 'C.UTF-8'`, the rules for sorting and for capitals and small letters; `TEMPLATE template0`, that the clean system database, which has no encoding of its own yet, is taken as the model. On Mac and Windows the short note is enough: the installer has already chosen UTF8 itself.

## We move the connection to the new database

The database exists, but we cannot see it in the tree on the left. The reason is in the connection settings: we did not tick **Show all databases**, so DBeaver shows only the database named in the connection, which is `postgres`. We will not tick that box now either: it would show every database on the server, and we need to work in one. Instead, we move the connection to the new database.

We right-click `PostgreSQL@localhost` in **Connections** and choose **Edit Connection**. The connection settings window opens. It has the same **Main** tab as the wizard we used to create the connection, but with **Close** (close without changes) and **OK** (save) at the bottom, and a list of sections with other connection settings on the left. We do not need them yet.

![Fig. 2. Connection settings: Database, pajares (1); the URL changes by itself (2); Connection name, pajares (3); OK (4).](../../images/ch01/01-05-02-edit-connection.png)

We change two fields:

1. **Database:** we type `pajares` instead of `postgres`. The end of the **URL** line changes by itself, from `/postgres` to `/pajares`, because DBeaver builds the URL from the fields.
2. **Connection name:** we type `pajares` instead of `PostgreSQL@localhost`. This is not required, but it helps. The connection name appears on the sheet tab, on the toolbar and in the tree. When it says `pajares` there, we can see at once which database we are working in.

We click **OK**. DBeaver asks:

![Fig. 3. Connection changed: reconnect? We click Yes (1).](../../images/ch01/01-05-03-reconnect.png)

The message says the connection has changed and asks whether to reconnect. The connection is already open to the `postgres` database, and the new settings only take effect when DBeaver connects again. So we answer **Yes**. The **No** button is highlighted in blue, but this is not advice: the blue button is simply the one that the Return key will press.

![Fig. 4. pajares everywhere: in the tree (1), on the sheet tab (2), on the toolbar, with the pajares database and the public@pajares schema (3).](../../images/ch01/01-05-04-connected-pajares.png)

Now wherever we look, it says `pajares`: in the tree (with a green tick, because we are connected), on the `<pajares> Script-1` tab, in the window title and on the toolbar. Our notes will go to the `pajares` database, to the `public` schema.

## We check the encoding of the database

A computer stores numbers, not letters. The rule that turns a letter into a number is called an encoding. The UTF8 encoding knows every letter of every language: the `Ó` in `SOMERÓN`, the Spanish `ñ`, the Cyrillic alphabet. The 112 data has many such letters, so the project database must be in UTF8.

We ask the server which encoding our database uses. The connection already points to `pajares`; we write:

```sql
SHOW server_encoding;
```

`SHOW` means "show a setting"; `server_encoding` is the encoding of the database we are connected to.

**Prediction.** What do we want to see in the answer?

On screen:

```text
server_encoding
---------------
UTF8
```

The answer `UTF8` means everything is in order. On Mac and Windows it will always be like this.

On Linux it can be different. If the system language is set to `C` or `POSIX` (common on servers), the short note `CREATE DATABASE pajares;` creates the database with the encoding `SQL_ASCII`. The server says nothing about it. But such a database does not know where one letter ends and the next begins: for it, `Ó` is two separate characters. We check it on a text from our data:

```sql
SELECT length('LLANOS DE SOMERÓN');
```

In a UTF8 database the answer is 17: the letters and spaces of `LLANOS DE SOMERÓN`. In a `SQL_ASCII` database the answer is 18, and every function that works with letters goes wrong just as quietly. That is why `SHOW server_encoding;` is the first note in every new database. If the answer is not `UTF8` and the database is still empty, we switch the connection back to `postgres`, delete the database and create it again with the long note from the previous section:

```sql
DROP DATABASE pajares;
```

`DROP DATABASE` means "delete the database" with everything in it. It cannot be undone, so we only do it with a database we have just created and that has nothing in it yet.

## An error on purpose: this database already exists

Our note `CREATE DATABASE pajares;` is still on the sheet. We run it again, `⌘↩`. What will the server answer?

![Fig. 5. Error 42P04: the database pajares already exists (1, 2); the error position is empty (3); the text the server received (4).](../../images/ch01/01-05-05-error-exists.png)

`SQL Error [42P04]: ERROR: database "pajares" already exists`. We compare it with the syntax error `42601`, which the server gives for an incomplete note:

| | Incomplete note: `SELECT 1 +;` | Now: `CREATE DATABASE pajares;` |
|---|---|---|
| Code | `42601` | `42P04` |
| What is wrong | the note is written wrongly | the note is written correctly, but it cannot run right now |
| Error position | `Position: 11` | empty: there is no error in the text |

A syntax error is like a typo: the server did not understand the sentence. The second error means "understood, but I can't": a server cannot have two databases with the same name. That is why the error position is empty. The text of the note is correct; what gets in the way is something that already exists on the server.

The first two digits of the code are the same for both errors, `42`: they belong to one class. The remaining characters name the error itself: `42P04` is `duplicate_database` [1].

The main point: **the refusal broke nothing.** The server did not create a second database and did not touch the first. A command that fails simply does not run.

One more thing to notice: we are connected to `pajares`, and yet the server checked the names of all its databases. Databases belong to the server, so it does not matter which database we ask from.

The broken command has done its job. We delete this line from the sheet.

## We switch on PostGIS

The PostGIS files came onto the computer with the server when we installed it. But an extension is switched on in each database separately, wherever geometry is needed. On the empty sheet we write:

```sql
CREATE EXTENSION postgis;
```

`CREATE EXTENSION` loads an extension into the database we are connected to [2], that is, into `pajares`. `⌘↩`:

![Fig. 6. CREATE EXTENSION (1): the run time is more than a second (2).](../../images/ch01/01-05-06-create-extension.png)

Again a **Statistics** report, and this time **Execute time 1.054s**: more than a second. That is five times longer than creating the database. Switching on PostGIS, the server wrote a whole set of things into our database. We will see them soon.

We ask PostGIS who it is. A second line:

```sql
SELECT postgis_full_version();
```

This is a function, similar to `version()`, which names the server version. PostGIS added it itself: until the extension is switched on, the database has no such function. Cursor on the second line, `⌘↩`:

![Fig. 7. Both notes on the sheet (1); the answer from postgis_full_version, one line of text (2); the summary line (3).](../../images/ch01/01-05-07-postgis-version.png)

The answer is again a table: one row, one column with the `A-Z` icon, which means text. The function tells us the PostGIS version and what it was built with [3]. The start of the line:

```text
POSTGIS="3.6.3 3d12666" [EXTENSION] PGSQL="180" GEOS="3.14.1-CAPI-1.20.5" PROJ="9.7.1 …
```

We read it part by part:

- **`POSTGIS="3.6.3 3d12666"`** is PostGIS version 3.6.3, the one that came with Postgres\.app when we installed it.
- **`[EXTENSION]`** means PostGIS is switched on in this database as an extension, by our command.
- **`PGSQL="180"`** means it was built for PostgreSQL 18.
- **`GEOS="3.14.1…"`** is the library of geometric operations. When we ask whether a span crosses a forest, or what lies within 500 metres of a tower, this library will do the calculation.
- **`PROJ="9.7.1 …"`** is the library of coordinate systems. It converts coordinates from one system to another.

PostGIS does not do everything itself. It links PostgreSQL to libraries that QGIS and GDAL use too. This is why the same geometry is calculated the same way in QGIS and in our database.

## A sheet we can run as many times as we like

There are now two notes on the sheet. Imagine we run the whole sheet again: tomorrow, on a new computer, or just by mistake. The first note will answer with an error, because the extension is already switched on. It is the same story as with the database.

Engineers solve this by writing the commands that prepare a database so that repeating them does no harm. We change the first line:

```sql
CREATE EXTENSION IF NOT EXISTS postgis;
SELECT postgis_full_version();
```

`IF NOT EXISTS` makes the note mean: "switch on PostGIS if it is not switched on yet". If it already is, the server gives no error and reports that it is skipping the command [2].

Now we run **the whole sheet** at once. There is a button for this, **Execute SQL script**: the fourth from the top in the column to the left of the sheet, with a picture of a sheet with lines. The keys are `⌥X` (Option and X). It runs all the notes on the sheet in turn, from top to bottom.

**Prediction.** How many notes will the server run when we run the whole sheet, and what will it say about the first one, since PostGIS is already switched on?

Before the run DBeaver may ask:

![Fig. 8. Close extra result tabs: close the old answer tabs, Yes (1); Cancel runs nothing (2).](../../images/ch01/01-05-08-close-extra-tabs.png)

DBeaver says there are 2 unpinned result tabs and asks whether to close them before the new run. These are tabs from earlier notes. We answer **Yes**, so that only the answers from this run stay at the bottom. **No** would keep the old tabs next to the new ones, and **Cancel** would call off the run.

![Fig. 9. The Execute SQL script button (1), a sheet of two notes (2), the server notice in the Output panel (3), two answer tabs (4).](../../images/ch01/01-05-09-run-script.png)

The **Output** panel has opened on the right with a server message: `extension "postgis" already exists, skipping`. This is not an error but a notice. An error stops a note; a notice only informs us. Thanks to `IF NOT EXISTS`, the server calmly went on and ran the second note.

At the bottom there are two tabs. **Results 1** is the table with the PostGIS version. **Statistics 1** is the summary of the whole run:

![Fig. 10. Summary of the sheet run: two notes ran (1), total time (2).](../../images/ch01/01-05-10-script-statistics.png)

- **Queries 2**: two notes ran, exactly as many as there are on the sheet.
- **Execute time 0.002s**: two thousandths of a second for everything. The first time, switching on PostGIS took more than a second; now the server saw that PostGIS was already switched on and skipped the command.

Our sheet can now be run as many times as we like: the first run switches on PostGIS, and the following ones break nothing and only show the version.

## What PostGIS brought into the database

DBeaver does not watch the database all the time. After changes we refresh the tree ourselves: we select `pajares` in **Connections** and press `F5`. We expand **Databases → pajares → Schemas → public**.

![Fig. 11. New in the public schema: the table spatial_ref_sys (1), the views geography_columns (2) and geometry_columns (3).](../../images/ch01/01-05-11-tree-postgis.png)

In the `postgres` database we started with, the `public` schema was empty. Now our database has:

- **Tables → `spatial_ref_sys`**: the reference table of coordinate systems, one row per system, several thousand rows. The `7M` label on the right is its size on disk, about 7 megabytes. Under the table DBeaver shows how it is built: **Columns**, **Constraints** (rules the server checks), **Indexes** (tables of contents) and more. We will go through all of this on our own tables.
- **Views → `geography_columns` and `geometry_columns`.** Views are saved questions. PostGIS saved these two itself: they answer which tables in the database hold geometry. We have no tables of our own yet, so their answers will be empty.

Lower down in the database tree, next to **Schemas**, there is the **Extensions** folder. It now holds `postgis`.

## We save the sheet with a clear name

We save the sheet: **File → Save** or `⌘S`. The white dot on the tab disappears.

Our sheet is kept in the file `Script-1.sql` in the **Scripts** folder (visible in the **Files** panel), next to our first sheet, `Script.sql`. The name `Script-1` tells us nothing, and in a week we will not remember what is in this file. We rename it. We right-click the sheet tab `<pajares> Script-1`:

![Fig. 12. The sheet tab menu: Rename File (1).](../../images/ch01/01-05-12-tab-menu.png)

This menu holds everything to do with the sheet file itself: close it, create a new sheet, show the folder with the file, copy the path to it, delete it, rename it. We choose **Rename File** (the keys `^F2`, Control and F2, do the same).

![Fig. 13. The new file name (1), OK (2).](../../images/ch01/01-05-13-rename.png)

We type `01_05_postgis.sql` and click **OK**. This is the study script of lesson 1.5, and we call it by this name for the rest of the book. The lesson number at the start of the name keeps the files in the folder in lesson order. The file holds our two notes, 70 bytes of text:

```sql
CREATE EXTENSION IF NOT EXISTS postgis;
SELECT postgis_full_version();
```

## Programmer's tricks

We write the commands that prepare a database so that they can be run again: `IF NOT EXISTS`. Such a sheet can be run on a new computer, at a colleague's, or again after a failure, and it works out by itself what has already been done.

Before any command that creates or changes something, we look at the toolbar: which database will the note go to? This is why we renamed the connection to `pajares`.

We give files names that tell us what is inside. In a week `Script-1.sql` will say nothing, but `01_05_postgis.sql` says it at once.

An error with a code is not a disaster but an answer from the server. We read the code and the text and decide what to do: fix the note if it has a typo, or realise that what we need has already been done, as today.

## Worth knowing

In the `spatial_ref_sys` reference table, most coordinate systems are listed under EPSG numbers, and some under ESRI numbers, from the company that makes ArcGIS. The EPSG numbers are kept by the EPSG Geodetic Parameter Dataset, a collection of definitions of coordinate systems and of the transformations between them, maintained by the geodesy subcommittee of IOGP [4]. QGIS, GDAL and our database all find systems by these numbers. Our database also has the system Asturias works in: Let us find the system Asturias works in:

```sql
SELECT srid, auth_name, srtext FROM spatial_ref_sys WHERE srid = 25830;
```

The server returns one row: the number `25830`, the registry `EPSG` and a long description of the system that begins with `PROJCS["ETRS89 / UTM zone 30N"`. In the same way we can find `4326` (WGS 84, the degrees GPS works in), `4258` (ETRS89 in degrees) and `3857` (the system web maps are shown in). We will meet the number 25830 many times: the coordinates of the towers and spans of our line will be in it.

## Possible errors

**`database "pajares" already exists` (42P04).** A database with this name already exists on the server. Nothing has broken: we use the existing database. If it is an old database from earlier attempts and we do not need it, we first decide what to do with it, and only then create a new one.

**`function postgis_full_version() does not exist`.** PostGIS is not switched on in the database the note went to. We look at the toolbar: perhaps the connection still points to `postgres`. Then we move it to `pajares` and run `CREATE EXTENSION IF NOT EXISTS postgis;` there.

**The new database or new tables do not show in the tree.** DBeaver does not refresh the tree by itself. We select the connection and press `F5`.

**After OK in the settings, notes still go to the old database.** We answered **No** to the question about reconnecting. We reconnect: we select the connection and click the reconnect button on the toolbar, the second of the three plug buttons.

**`SHOW server_encoding` answers `SQL_ASCII`** (happens on Linux). The database was created without an encoding. While it is still empty, we switch the connection to `postgres`, run `DROP DATABASE pajares;` and create it again: `CREATE DATABASE pajares ENCODING 'UTF8' LOCALE 'C.UTF-8' TEMPLATE template0;`.

**The server answered with the PostGIS version, but it is not in Extensions of `pajares`.** The sheet was not open for our database: its tab says `<PostgreSQL@localhost>`, not `<pajares>`. The notes went to the database `postgres`, and PostGIS was switched on there. We open a sheet for the database `pajares` (select its connection, then **SQL ▾ → New SQL script**) and run the notes again.

**A second database, `Pajares`, has appeared on the server.** We wrote the name in double quotes and with a capital letter: `CREATE DATABASE "Pajares";`. In double quotes the server keeps the name letter for letter; without quotes it turns it into small letters. So for the server `pajares` and `"Pajares"` are different databases, and there is no "database already exists" error. We write the names of databases and tables in small letters and without quotes.

## What we understood

The project has its own database on the server. The command `CREATE DATABASE` creates it, and this is done once. To work in the new database, we move the connection to it: **Edit Connection**, the **Database** field, reconnect. Commands that do something, rather than ask, answer with a **Statistics** report, not a table. If a note is correct but cannot run, the server refuses with an error code and breaks nothing. PostGIS is switched on in each database separately with the command `CREATE EXTENSION`. With `IF NOT EXISTS` the command can be repeated without harm. `⌘↩` runs one note, and **Execute SQL script** (`⌥X`) runs the whole sheet in turn. This is how we create a database and switch on PostGIS for any project on any PostgreSQL server: only the name of the database changes.

## Three questions

**1. How is the answer to `CREATE DATABASE` different from the answer to `SELECT`, and why?**

:::{dropdown} Answer

`SELECT` asks, and the server answers with a table. `CREATE DATABASE` asks nothing but does something, so there is nothing to show as a table. DBeaver shows a report on the run, the **Statistics** tab.
:::

**2. How is the error `42601` for the unfinished note `SELECT 1 +;` different from the error `42P04` for a repeated `CREATE DATABASE pajares;`?**

:::{dropdown} Answer

`42601` is a syntax error: the note is written wrongly, and the server shows where the error is. With `42P04` the note is written correctly, but it cannot run, because a database with this name already exists. The error position is empty.
:::

**3. Why does the first note on the sheet have `IF NOT EXISTS`?**

:::{dropdown} Answer

So that the sheet can be run again. If PostGIS is already switched on, the server gives no error, only reports that it is skipping the command, and the sheet goes on running.
:::

## Warm-up

The first five tasks go through the steps of the lesson in order, on a practice database called `practice`. At the end we delete it, so that only the project's database stays on the server.

**4. We create the practice database `practice`. With which note, and what will DBeaver answer?**

:::{dropdown} Answer

On a Mac and on Windows, `CREATE DATABASE practice;`. On Linux, the long note, so that the database is in UTF8: `CREATE DATABASE practice ENCODING 'UTF8' LOCALE 'C.UTF-8' TEMPLATE template0;`. DBeaver answers with the **Statistics** tab and `Updated Rows 0`: the command did not ask anything but did something, so there is no answer table.
:::

**5. We move the connection to `practice` and check the encoding. What do we do, and which answer do we need?**

:::{dropdown} Answer

Right-click the connection → **Edit Connection** → type `practice` in the **Database** field → **OK**, and agree to reconnect. Then `SHOW server_encoding;` – the answer must be `UTF8`.
:::

**6. We switch on PostGIS in `practice` with a sheet of two notes and run the whole sheet twice. What does the server say the second time?**

:::{dropdown} Answer

```sql
CREATE EXTENSION IF NOT EXISTS postgis;
SELECT postgis_full_version();
```

The whole sheet runs with **Execute SQL script** (`⌥X`). The second time there is no error: the notice `extension "postgis" already exists, skipping` appears in **Output**, and the second note shows the PostGIS version again. That is how `IF NOT EXISTS` works.
:::

**7. Which table appeared in the `public` schema after PostGIS was switched on, and what does it hold?**

:::{dropdown} Answer

`spatial_ref_sys`: the catalogue of coordinate systems, one row for each system, several thousand rows. It can be seen in the DBeaver tree: **Schemas → public → Tables**. This catalogue appears in every database where PostGIS is switched on.
:::

**8. We delete the practice database. Why do we first have to move the connection back to `pajares`?**

:::{dropdown} Answer

The server does not let us delete the database we are connected to: it answers `cannot drop the currently open database`. So with **Edit Connection** we put `pajares` back into the **Database** field, reconnect and run `DROP DATABASE practice;`. A deletion cannot be undone, so we do this only with a practice database or an empty one.
:::

The last three tasks are on what we covered earlier and will need in all our future work.

**9. Which note asks the server for its version?**

:::{dropdown} Answer

`SELECT version();` – the server returns one row with the PostgreSQL version, for example `PostgreSQL 18…`, and a description of the system it runs on.
:::

**10. We run the note `SELECT 1 +;`. What will the server tell us, and what will it do with the note?**

:::{dropdown} Answer

It does not run it and answers with an error: the code `42601` (a syntax error), the text `syntax error at end of input` and the place of the error (`Position`). We read an error with a code as the server's answer: what is wrong and where.
:::

**11. Which command checks on Windows and Linux that the server accepts questions, and what answer do we expect?**

:::{dropdown} Answer

`pg_isready` in Terminal or at the command prompt. If the server is running, the answer ends with the words `accepting connections`.
:::

## Sources

1. PostgreSQL Documentation, "Appendix A. PostgreSQL Error Codes": 42P04 `duplicate_database` – https://www.postgresql.org/docs/18/errcodes-appendix.html (checked 14.12.2026).
2. PostgreSQL Documentation, "CREATE EXTENSION": loading an extension into the current database, `IF NOT EXISTS` – https://www.postgresql.org/docs/18/sql-createextension.html (checked 14.12.2026).
3. PostGIS Documentation, "PostGIS_Full_Version" – https://postgis.net/docs/PostGIS_Full_Version.html (checked 14.12.2026).
4. EPSG Geodetic Parameter Dataset (IOGP) – https://epsg.org/home.html (checked 14.12.2026).
5. PostgreSQL Documentation, "Creating a Database": the first database, `postgres`, is created by `initdb`; to create the first ordinary database, we connect to `postgres` – https://www.postgresql.org/docs/18/manage-ag-createdb.html (checked 14.12.2026).
