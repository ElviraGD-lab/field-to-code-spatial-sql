---
title: "Lesson 2.1. The file comes into the database"
---

Until now we have been preparing the place: the server, the client and our own database `pajares` with PostGIS. Today real data come into the database for the first time: the table of 112 Asturias calls that we looked at in the browser in lesson 1.1.

The idea of the lesson: loading a file is not enough; we have to prove that it loaded in full. Our data sheet records two check numbers: **32,847 rows** and **35,461 incidents** (the sum of the `Número de incidencias` column). Once the file is in the database, we ask the database itself how many rows it has and what the sum comes to. If both numbers match, the load lost nothing. If they do not, we find out at once, not a month later when the conclusions have already been drawn. It is like a traverse misclosure in surveying: until it closes, the survey is not handed in.


## Warm-up

We answer ourselves, without hints; the answers are at the end of the lesson.

**1.** What answer should the note `SHOW server_encoding;` give in the database `pajares`, and why does it matter for the 112 data?

:::{dropdown} Answer
`UTF8`. The 112 data has many Spanish letters (`ó`, `ñ`, `á`), and only in the UTF8 encoding is each of them a single letter that the server's functions count and compare correctly.
:::

**2.** After `CREATE DATABASE`, DBeaver showed **Statistics**, not **Results**. Why?

:::{dropdown} Answer
`CREATE` asks nothing; it does something. There is no answer table, so DBeaver shows a report of the run: how many rows changed and how long it took.
:::

**3.** How does the server find the row it needs: by its number or by its values?

:::{dropdown} Answer
By the values in its columns. A database table has no row numbers, and the order of the rows means nothing.
:::

## The file

The file is in the book's repository on GitHub:

```text
https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/sepa_112_trees_powerlines_2012_2026.csv
```

We open this page and click the **Download raw file** button above the file contents. The file downloads under its own name. We put it in the book's working folder, in the `data` folder. Ours is `~/projects/spatial-sql-lessons/data/`, and from now on all the data files in the book are kept there.

What we need to know about the file in advance is written in its data sheet [1]:

- the delimiter is a semicolon `;`, not a comma;
- the encoding is UTF-8. With the wrong encoding, the Spanish letters `ó`, `ñ`, `á` would turn into garbage;
- the first line holds the column names: `Fecha;Concejo;Localidad;Tipo de incidencia;Número de incidencias`.

We will have to tell DBeaver these three things when we load the file. It will not find them out by itself.

## The import wizard

In **Connections** we expand **pajares → Databases → pajares → Schemas → public** and right-click the **Tables** folder.

![Fig. 1. The Tables folder menu: Import Data (1).](../../images/ch02/02-01-01-tables-menu.png)

This is the menu of actions on tables. Here we can create a table with a form (**Create New Table**), look at the diagram of links (**View Diagram**, which we will need in chapter 4), or refresh the tree (**Refresh**, `F5`). We need **Import Data**: load data from a file into a table. We opened the menu on the **Tables** folder of the `public` schema, so DBeaver already knows where to load.

The **Data Transfer** wizard opens: this is DBeaver's name for both loading into a database and exporting from it. On the left are the five pages of the wizard: **Import source** (where from), **Input file(s)** (which file), **Tables mapping** (into which table, and how the columns will map), **Data load settings** (how to load) and **Confirm** (a summary before the run).

![Fig. 2. Import source: CSV format (1), Next (2).](../../images/ch02/02-01-02-import-source.png)

**Target: public** is where we load. **Source format: CSV** is the file format. We select **CSV** and click **Next >**.

At the bottom there are two more buttons worth knowing about. **Proceed** starts the load at once, from any page of the wizard. Until all the settings have been checked, we do not click it. **Save as task** saves all the settings as a task, so that the load can later be repeated with one button. Saved tasks are kept in the **Database Tasks** panel.

## How to read the file

On the **Input file(s)** page we click **Browse** and choose our file.

![Fig. 3. Input file(s): our file (1); reading settings, Encoding (2), Column delimiter (3), Header position (4).](../../images/ch02/02-01-03-input-file.png)

Below, under **Importer settings**, DBeaver shows how it intends to read the file. We check this against the data sheet:

- **Encoding: utf-8** is correct.
- **Header position: top** is correct: the column names are in the first line.
- **Column delimiter: `,`** is **wrong.** By default DBeaver expects a comma, but our file uses a semicolon.

What would happen if we loaded it with a comma? DBeaver would look for commas in each line, and there are none. Each whole line would become a single value, and instead of a table of five columns we would get a table of one. The number of rows would still match the data sheet. This is why the number of rows alone is not enough as a check.

We click the value in the **Column delimiter** line and set `;`.

![Fig. 4. Column delimiter: semicolon (1).](../../images/ch02/02-01-04-delimiter.png)

## Where to, and under what name

We click **Next >**. On the **Tables mapping** page DBeaver offers to create a new table named after the file. If, after the delimiter change, the box to the left of the file is unticked and the warning `Set all tables mappings` shows at the top, we tick the box. Without it DBeaver does not know what to load, and the **Next >** and **Proceed** buttons stay pale.

![Fig. 5. Tables mapping: the table name calls_112_raw (1), the column names (2).](../../images/ch02/02-01-05-mapping.png)

**We give the table our own name.** We click the cell in the **Target** column and type `calls_112_raw`. The name has three parts: `calls` for the calls, `112` for the service, and `raw` for data exactly as they came in the file. The word `raw` in a name is a common engineering habit: it warns that this table has not yet been checked or tidied up. In lesson 2.3 we will build a clean table `calls_112` from it, and `calls_112_raw` will stay as it is, as the original. From now on until the end of the book we call this table `calls_112_raw`.

**We give the columns convenient names.** We expand the file line with the **>** arrow. Five columns are visible: on the left as in the file, on the right as they will be in the table. DBeaver turned three names into lower case by itself: `fecha`, `concejo`, `localidad`. It left two as in the file: `Tipo de incidencia` and `Número de incidencias`. These have spaces, a capital letter and `ú`. In SQL such a name can only be written in double quotes, and only letter for letter, which is awkward and easy to get wrong. We click them in the **Target** column and rename them:

- `Tipo de incidencia` → `tipo_incidencia`
- `Número de incidencias` → `numero_incidencias`

The names stay Spanish: this is a raw table, where everything is as in the file, only written so that it is convenient to work with in SQL.

**We look at the types.** The **Customise…** button shows which types DBeaver chose for the columns:

![Fig. 6. The column types DBeaver chose: varchar(50) and integer (1).](../../images/ch02/02-01-06-columns-types.png)

- Four columns are `varchar(50)`: text no longer than 50 characters.
- `numero_incidencias` is `integer`: a whole number. DBeaver recognised it correctly.
- `fecha` is text, not a date. We leave it that way: in lesson 2.3 we will see why a date stored as text "lies", and fix it.

DBeaver chose the length 50 after looking at the lines at the start of the file: how many it looks at is set by the import setting **Sample rows count** [3]. We checked the whole file: the longest value in it is in the `Localidad` column, `BARCENA (LA) (SAMTA EULALIA DE LAS DORIGAS)`, 43 characters. It fits, so the load will go through, but there are only 7 characters to spare. PostgreSQL has the type `text` for text with no length limit. We will use it in lesson 2.3, when we build the clean table with our own command. In the **Customise…** window of our DBeaver we could not change the type, so we leave it alone for now.

**We look at how DBeaver will read the data.** The **Preview data** button shows the first rows:

![Fig. 7. Preview data: the Spanish letters are intact, Villayón (1), BRECEÑA (2).](../../images/ch02/02-01-07-preview.png)

The columns are split correctly, and the Spanish letters are intact. So the delimiter and the encoding are right.

## We load

We click **Next >**. The **Data load settings** page holds the settings of the load itself. The defaults suit us.

![Fig. 8. Data load settings: Proceed (1); after the load DBeaver will open the table (2) and show a message (3).](../../images/ch02/02-01-08-load-settings.png)

On the right are two settings we will see in action: **Open table editor on finish** opens the new table after the load, and **Show finish message** shows a message when the load is done. We click **Proceed**. We could go on to the **Confirm** page with **Next >** and read the summary, but we have already checked all the settings ourselves.

After the load DBeaver opens the table in a separate **`calls_112_raw`** tab:

![Fig. 9. The table editor: the columns and their types (1); the table in the tree (2); the Properties, Data and Diagram tabs (3).](../../images/ch02/02-01-09-table-editor.png)

This is the table editor. At the top there are three tabs: **Properties** (how the table is built), **Data** (the rows themselves) and **Diagram**. At the bottom of **Properties** are our five columns: four `varchar(50)` and `numero_incidencias` with the type `int4`, which is another name for the same `integer`, a 4-byte whole number. The **Not Null** column is empty everywhere: empty values are allowed in the table.

In the tree on the left, **Tables** now holds two tables: `calls_112_raw` with a `3M` label, and the coordinate system reference table `spatial_ref_sys`, which PostGIS brought. The file is 2 MB, but the table is about 3: next to the data, the server keeps system information about each row.

## The check

The load finished without errors. But that does not yet mean it loaded **in full**. We open a new sheet for the `pajares` database (**SQL ▾ → New SQL script**) and write one note:

```sql
SELECT count(*) AS n_rows, sum(numero_incidencias) AS n_incidents FROM calls_112_raw;
```

There are three new words here:

- `FROM calls_112_raw` tells the server to take the answer from the table `calls_112_raw`. For the first time in the book, a note refers to a table with data.
- `count(*)` is a function that counts rows. The asterisk means "all rows, whatever they hold".
- `sum(numero_incidencias)` is a function that adds up the values of a column over all rows.

`AS` gives the answer columns clear names: `n_rows` for the number of rows and `n_incidents` for the number of incidents. Before running it, we recall the data sheet: which two numbers should we get? `⌘↩`:

![Fig. 10. The check: the note (1), the answer of 32,847 rows and 35,461 incidents (2), the same number in the Value panel without a comma (3), the summary line (4).](../../images/ch02/02-01-10-check.png)

**32,847 rows and 35,461 incidents**: both numbers match the data sheet. The file loaded in full: not a single row was lost and not a single number was distorted.

What else the figure shows:

- The answer is a table of one row and two columns: one note asked two questions at once.
- The answer tab is called `calls_112_raw 1`: DBeaver names it after the table the answer came from.
- The cell shows `32,847`, while the **Value** panel shows `32847`. The comma is only how the grid displays the number, to make large numbers easier to read. The database stores a plain number.

Why do we check two numbers and not one? The number of rows checks that all the rows arrived. The sum checks that, inside the rows, the values went into the right columns and were read correctly. A load with a comma instead of `;` would give the right number of rows, but there would be nothing to sum.

## We look at the data

**Prediction.** We know the table has 32,847 rows. How many of them will DBeaver show on the **Data** tab when we open it?

We switch to the **`calls_112_raw`** tab and, in it, to the **Data** tab:

![Fig. 11. The table data: DBeaver showed the first 200 rows (1, 2); an empty localidad cell (3).](../../images/ch02/02-01-11-data-tab.png)

These are the rows of the table themselves. At the bottom it says `200 row(s) fetched` and `200+`: DBeaver fetched the first 200 rows from the server, not all 32,847. The **200** is a DBeaver setting: that is how many rows DBeaver fetches at a time. The other rows are in the database, and we have just counted them; they simply come to the screen in portions. Something else is visible too: many rows have an empty `localidad` cell. The 112 operator did not always record the locality. We will see how to find such rows in lesson 2.2.

## We save the sheet

We save the check sheet (`⌘S`) and rename it: right-click the sheet tab → **Rename File**. The new name is `02_01_import_check.sql`: the study script of lesson 2.1, the check of the load. From now on we call it by this name.


## Spot the error

In all three stories the server reported no error. But the conclusion "the load arrived complete" was drawn too early. Let us find why.

**4.** A colleague loaded the file leaving the delimiter `,` and checked the load like this. The answer was 32,847, as in the data sheet, and he decided everything was fine.

```sql
SELECT count(*) AS n_rows FROM calls_112_raw;
```

:::{dropdown} Answer
With the delimiter `,` each line of the file went whole into one column. There are as many rows as lines in the file, so `count(*)` matched the data sheet. Only the second check, the sum of incidents, would have shown the error: there is nothing to add up. We always check two numbers.
:::

**5.** We wanted to check the sum of incidents and wrote the note below. It returned 32,847 and 32,847.

```sql
SELECT count(*) AS n_rows, count(numero_incidencias) AS n_incidents FROM calls_112_raw;
```

:::{dropdown} Answer
`count(numero_incidencias)` does not add up; it counts the rows that have a value in that column. Every row has one, so again 32,847. The sum comes from `sum(numero_incidencias)`: 35,461.
:::

**6.** We loaded the file into `calls_112_raw` and, a week later, having forgotten, again into the same table. The check returned 65,694 rows and 70,922 incidents.

:::{dropdown} Answer
The file was loaded twice: 65,694 = 2 × 32,847 and 70,922 = 2 × 35,461. The import wizard adds rows to the ones already in the table. The comparison with the data sheet shows straight away that there are twice as many rows. The table is emptied and loaded once.
:::

## Practice

**7.** How many columns does `calls_112_raw` have, and of which types?

:::{dropdown} Answer
Five: four text columns `varchar(50)` (`fecha`, `concejo`, `localidad`, `tipo_incidencia`) and a whole number, `numero_incidencias` (`integer`).
:::

**8.** What does the type `int4` on the **Properties** tab mean?

:::{dropdown} Answer
A whole number that takes 4 bytes. It is another name for the same type `integer`.
:::

**9.** How many rows does the coordinate system table `spatial_ref_sys` have? We write the note.

:::{dropdown} Answer
```sql
SELECT count(*) AS n_rows FROM spatial_ref_sys;
```

8,500 rows: one for each coordinate system.
:::

**10.** What does the number returned by this note mean, and what does it tell us?

```sql
SELECT sum(numero_incidencias) - count(*) AS extra FROM calls_112_raw;
```

:::{dropdown} Answer
2,614. If every row had exactly one incident, the sum would equal the number of rows and the answer would be 0. So some rows record more than one incident: 2,614 more than there are rows in total.
:::

**11.** The column `localidad` has the type `varchar(50)`. What would happen during the load if the file had a name 60 characters long?

:::{dropdown} Answer
The load would stop with the error `value too long for type character varying(50)`: the value is longer than the type allows. That is why in the clean table we will use the type `text`, with no length limit.
:::

**12.** Why does the bottom of the **Data** tab say `200 row(s) fetched` when the table has 32,847 rows?

:::{dropdown} Answer
DBeaver fetches rows from the server in batches of 200, so as not to pull the whole table onto the screen at once. The other rows are in the database: we counted them.
:::

**13.** Which three things about the file do we tell DBeaver, and in which order?

:::{dropdown} Answer
The delimiter (semicolon), the encoding (UTF-8) and that the first line holds the column names. DBeaver guessed the encoding and the header itself; we changed the delimiter.
:::

**14.** We write a note that answers two questions in one row: how many rows `calls_112_raw` has and how many different incident types (`tipo_incidencia`) there are. A hint: if inside `count`, before the column, we put the word `DISTINCT`, the server counts only the different values.

:::{dropdown} Answer
```sql
SELECT count(*) AS n_rows, count(DISTINCT tipo_incidencia) AS n_types FROM calls_112_raw;
```

32,847 rows and 5 incident types.
:::

## Explain it in your own words

**15.** We explain to a colleague why a load without errors does not yet mean the file arrived complete. We use the comparison with a traverse misclosure.

:::{dropdown} Answer
A load without errors only says that DBeaver wrote something into the table. Like a traverse: it is run, but until the misclosure is within tolerance we cannot call it correct. The misclosure of a load is the difference from the data sheet in two numbers, rows and sum. When both match, the load is complete.
:::

**16.** What does the word `raw` in the table name mean, and why is the raw table not corrected?

:::{dropdown} Answer
`raw` means the data exactly as it arrived in the file. The raw table is not touched; it stays as the original. The clean table is built from it separately, and if the cleaning goes wrong we can always start again from the original.
:::

## What we understood

A file comes into the database through the **Import Data** wizard: format, file, reading settings, table and columns, load. DBeaver does not work out the delimiter and the encoding by itself; we check them against the data sheet. We name a new table that holds data as in the file `_raw`, and we give the columns names without spaces or special letters. After the load, a check against the data sheet is a must: `count(*)` counts rows, and `sum()` adds up values. Two check numbers catch more errors than one. `FROM` tells the server which table to take the answer from.

## Programmer's tricks

We finish every load with a check. We take the check numbers from the data sheet, or count them from the file in advance, before the load, and only then compare them with the database. A number written down in advance cannot be unconsciously adjusted to whatever the database showed.

We do not edit raw data in place. The `_raw` table is a copy of the file in the database. We will clean and tidy the data in another table, and the original will stay at hand for comparison.

Names in the database use lower-case Latin letters, digits and underscores. Then they do not need quotes, and they are written the same way in SQL, in Python and in QGIS.

If the load will have to be repeated (a new file of the same format arrives), its settings can be saved with the **Save as task** button. Then next time there is no need to set the delimiter and the names again.

## Worth knowing

Why does a Spanish file use a semicolon as its delimiter and not a comma, as the name of the format (Comma-Separated Values) suggests? In Spain, as in many European countries, the comma is the decimal sign: `1454,55` m. If the comma also separated the columns, the number `1454,55` would fall apart into two values. So programs with European regional settings, Excel among them, save CSV with a semicolon [2]. A file from a Spanish agency with `;` is not a mistake but a national custom. DBeaver, however, expects a comma by default. So whenever we open any CSV, the first thing we look at is what separates its values.

## Possible errors

**The table came out with one column.** Wrong delimiter: DBeaver did not find it in the lines. We go back to **Input file(s)** and set **Column delimiter** to the character used in the file.

**Strange symbols instead of Spanish letters.** Wrong encoding. On **Input file(s)** we set **Encoding** to the one given in the file's data sheet, in our case `utf-8`.

**Next > and Proceed are pale, with `Set all tables mappings` at the top.** Nothing is marked for loading: we tick the box to the left of the file on the **Tables mapping** page.

**The load stops with an error about a value that is too long.** In some column a value is longer than the type allows, for example more than 50 characters for `varchar(50)`. DBeaver chooses the length from the first lines of the file, and a long value may come later. The fix is the type `text`, which we will come to in lesson 2.3.

**The check does not match.** We do not go any further. First we look for where the loss happened: which rows or values did not arrive. Conclusions drawn from incomplete data are worse than no conclusions.

## Three questions

**17. Why do we take two numbers for the check, the number of rows and the sum, and not only the number of rows?**

:::{dropdown} Answer
The number of rows checks that all the rows arrived. The sum checks that the values inside the rows went into the right columns and were read correctly. With the wrong delimiter there would be just as many rows, but there would be nothing to sum.
:::

**18. Why does the table name contain the word `raw`?**

:::{dropdown} Answer
It says that the table holds raw data, exactly as in the file, not yet checked or tidied up. We will build the clean table separately, and the raw one will stay as the original.
:::

**19. DBeaver shows `32,847` in the cell and `32847` in the Value panel. Which number is stored in the database?**

:::{dropdown} Answer
`32847`. The comma is only how the grid displays the number, to make large numbers easier to read.
:::

## Exercise

**20.** We count how many different municipalities there are in the table (`concejo` is what municipalities are called in Asturias). For this we put the word `DISTINCT` inside `count`, so that each different value is counted once: `count(DISTINCT concejo)`. Before running it, we look in the data sheet: how many municipalities does it record?

:::{dropdown} Answer
```sql
SELECT count(DISTINCT concejo) AS n_concejos FROM calls_112_raw;
```

The server returns **78**, the number of municipalities recorded in the data sheet. This is one more check, this time of the content: all 78 municipalities the data sheet speaks of reached the database.
:::

## Sources

1. The book's data sheet, `data/README.md` in the repository – https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md. Data: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» These are calls to 112 and processed incidents, not verified damage.
2. Cisco, "Resolve Excel CSV Delimiter and Quotation Issues": in countries where the comma is the decimal sign, Excel separates CSV fields with a semicolon by default – https://www.cisco.com/c/en/us/support/docs/ios-nx-os-software/ios-software-release-12211cx/223104-resolve-excel-csv-delimiter-and.pdf (checked 14.12.2026).
3. DBeaver Documentation, "Data import" (CSV settings: **Sample rows count**, how many rows are read to guess the length and type of columns) – https://dbeaver.com/docs/dbeaver/Data-import/ (checked 17.12.2026).
