---
title: "Lesson 2.1. A table that will not accept a mistake"
---

How do we describe a tower so that the database itself rejects wrong data?

## Where we left off

A PostgreSQL server with PostGIS is running on the computer. We talk to it through the client `psql`. In Terminal we type `psql -d database_name` and get inside: there we write SQL, which ends with `;`, and commands of `psql` itself, which start with `\`. `\q` takes us back to Terminal.

We have the project database `spatial_sql`. It is empty: there are no tables in it. We have the folder `spatial-sql-lessons`, and in it the folder `ch01` with the lesson files. We write each lesson in a `.sql` file and run it with one command, `psql -f`. The first line of such a file is `\set ON_ERROR_STOP on`: after the first error `psql` stops.

## What we will do

Today the first table appears in the database – the towers of the 400 kV line at Puerto de Pajares.

A database table is easy to mistake for an Excel sheet: the same rows and columns. The difference is in the main thing. In a cell of a sheet we can write anything: a number, a word, nothing, the same tower a second time. The sheet checks nothing. A column of a database table knows from the start which values live in it, and the table knows by which column its rows differ from each other. These are rules, and the server checks them at every write. It simply does not accept a wrong row.

The order is this:

1. we download the file with the towers and look at what is in it;
2. for each column we decide what kind of values it holds, that is, we choose its **type**;
3. we decide by which column the towers differ from each other – this is the **key**;
4. we write the table in the lesson file and run it;
5. we write one real tower into the table, then try to break the table with wrong rows and see how the server rejects them.

Why the project needs this. Everything we will know about each span – length, height difference, municipality, nearby forest – will grow out of the towers table. If it ends up with a height of `29,6` with a comma, which the server reads as text, or with one tower twice, every later calculation quietly inherits the error. The rules of the table are the first line of defence: an error is stopped at the door instead of surfacing a month later in a report.

We will not load all 33 towers today. Today's task is the rules. At the end of the lesson the table stays empty and ready.

## Data for this lesson

| What | Value |
|---|---|
| File | `towers.csv` from the repository of the book: https://raw.githubusercontent.com/ElviraGD-lab/field-to-code-spatial-sql/main/data/towers.csv |
| What is in it | the towers of the 400 kV line at Puerto de Pajares, one row – one tower |
| Rows | 33 towers and a row with the column names |
| Columns | 8: `label`, `sections`, `x`, `y`, `ground_z_m`, `height_m`, `slope_deg`, `anchor_candidate` |
| Size | 1,764 bytes |
| Where from | the Pajares project; tower positions – OpenStreetMap, checked against the PNOA orthophoto and lidar; heights and slopes – from the PNOA lidar and the MDT02 terrain model |
| Licence | ODbL 1.0, © OpenStreetMap contributors; «PNOA cedido por © Instituto Geográfico Nacional»; «Obra derivada de MDT02-cob2 2015-2021 CC-BY 4.0 scne.es» |

How we use the file today: we look at its columns to choose the types, and we take the values of three towers – N06, N07 and N03 – for our tests.

The server's answers in the lesson were obtained on our Mac (PostgreSQL 18.7). On Windows and Linux they are the same; where the commands differ, this is said next to them.

## Step 1. We download the towers file

We will keep the data files in a `data` folder inside `spatial-sql-lessons`, next to the chapter folders. In Terminal (in VS Code, at the bottom), standing in `spatial-sql-lessons`:

```bash
mkdir -p data
curl -L -o data/towers.csv https://raw.githubusercontent.com/ElviraGD-lab/field-to-code-spatial-sql/main/data/towers.csv
```

- `mkdir -p data` – create the folder `data`. `-p` – do not complain if it already exists.
- `curl` – a program that downloads a file from an address on the internet. On Mac it is always there; on Linux almost always.
- `-L` – if the site says "the file has moved, it is now at another address", follow the new address. GitHub sometimes does this; without `-L` we would download a short page with this message instead of the file.
- `-o data/towers.csv` – where to save the file and under which name. `-o` – output. Without it `curl` would pour the contents of the file straight into Terminal.
- The last part is the address of the file.

On Windows, in PowerShell:

```powershell
mkdir data
curl.exe -L -o data/towers.csv https://raw.githubusercontent.com/ElviraGD-lab/field-to-code-spatial-sql/main/data/towers.csv
```

On Windows we write exactly `curl.exe`, with the ending. In PowerShell a plain `curl` may turn out to be a different command – a short name for `Invoke-WebRequest`, which has no `-L` and `-o` parameters. `curl.exe` is the real `curl`; it comes with Windows 10 and 11.

If Linux answers `curl: command not found`, the program has to be installed. On Ubuntu and Debian:

```bash
sudo apt install curl
```

While the file downloads, `curl` draws a small table of the download progress. When the download has finished, it shows:

On screen:

```text
  % Total    % Received % Xferd  Average Speed   Time    Time     Time  Current
                                 Dload  Upload   Total   Spent    Left  Speed
100  1764  100  1764    0     0    769      0  0:00:02  0:00:02 --:--:--   769
```

The main thing here is the first four numbers: `100` per cent, `1764` bytes in total, `100` per cent and `1764` bytes received. The file arrived whole. The speed and time will be different for everyone.

Now we look at what we downloaded. The first four lines of the file:

```bash
head -n 4 data/towers.csv
```

Answer:

```text
label,sections,x,y,ground_z_m,height_m,slope_deg,anchor_candidate
N01,N,274101.61,4766898.64,1124.15,28.6,7.5,false
N02,N,274178.44,4766662.48,1060.78,36.1,18.0,false
N03,N,274313.17,4766250.94,1067.22,29.3,25.2,true
```

`head` – the head of the file: show its beginning. `-n 4` – four lines.

And how many lines it has:

```bash
wc -l data/towers.csv
```

Answer:

```text
      34 data/towers.csv
```

`wc` – word count, "count"; `-l` – lines. 34 lines: one with the column names and 33 towers. This is how it should be.

On Windows, the same two checks:

```powershell
Get-Content data/towers.csv -TotalCount 4
(Get-Content data/towers.csv).Count
```

`Get-Content` reads the file; `-TotalCount 4` – only the first four lines. In the second line, `.Count` – how many lines we got. The answers are the same: four lines, as above, and `34`.

This is a file in **CSV** format (comma-separated values): plain text, one line – one record, values separated by commas, the column names in the first line. Any program can open it, from a text editor to QGIS.

## Step 2. What values are in each column

We go through the columns and for each one we ask: what kind of values does it hold? The answer decides the **column type** – the rule for which values the server lets into it.

| Column | Example | What it is | Type |
|---|---|---|---|
| `label` | `N06` | the tower label | `text` |
| `sections` | `N` or `N,A,B,C` | the section of the line the tower stands on | `text` |
| `x` | `274442.13` | easting, m (ETRS89 / UTM 30N, EPSG:25830) | `numeric` |
| `y` | `4765099.16` | northing, m | `numeric` |
| `ground_z_m` | `1139.27` | height of the ground at the tower base above sea level, m | `numeric` |
| `height_m` | `78.9` | height of the tower itself, m | `numeric` |
| `slope_deg` | `10.8` | slope of the ground under the tower, degrees | `numeric` |
| `anchor_candidate` | `false` | whether the tower may be an anchor tower: yes or no | `boolean` |

Note the column names: the unit stands right in the name. `height_m` – metres, `slope_deg` – degrees. The number 78.9 on its own does not say whether it is metres or feet; the column name does.

Now about each of the three types.

**`text`** – any text of any length. The label `N06` is text: it has a letter in it. `sections` is text too: in most rows it holds one letter, but two towers have `N,A,B,C` and `S,A,B,C`. These two towers stand where the sections of the line meet. For now we store the value as it is written in the file, as one piece of text.

PostgreSQL has other types for text too, for example `varchar(10)` – text no longer than 10 characters. The PostgreSQL documentation says directly that they do not differ in speed and that in most cases `text` or `varchar` should be used [1]. We take `text`: we have no reason to limit the length of a label.

**`numeric`** – a number, including one with a fractional part, and it is stored **exactly**. This is an important word. There is another type for fractional numbers – `double precision`, a floating-point number. It is faster, but it stores many numbers approximately. We check this ourselves. We go into the database:

```bash
psql -d spatial_sql
```

On Windows:

```powershell
psql -U postgres -d spatial_sql
```

On Linux:

```bash
sudo -u postgres psql -d spatial_sql
```

And we ask the server to add 0.1 and 0.2 twice: as `numeric` numbers and as `double precision` numbers.

```sql
SELECT 0.1 + 0.2 AS numeric_sum,
       0.1::double precision + 0.2::double precision AS float_sum;
```

- `SELECT` – "choose", here: "calculate and show".
- `0.1 + 0.2` – a number written with a point; the server treats it as `numeric` by itself.
- `::double precision` – "treat this number as type `double precision`". The sign `::` converts a value to another type.
- `AS numeric_sum` – the name of the column in the answer. `AS` – "as", "under the name".

Answer:

```text
 numeric_sum |      float_sum      
-------------+---------------------
         0.3 | 0.30000000000000004
(1 row)
```

`numeric` gave exactly 0.3. `double precision` gave 0.30000000000000004: the number 0.1 is stored in it not exactly but as the nearest fraction the processor can write down. For the coordinates and heights of the towers we need precision to the centimetre, and we want the database to hold exactly the number that is in the file. The documentation gives exactly this advice: where precision is needed, take `numeric` [2]. The honest price: calculations on `numeric` are noticeably slower [2]. For 33 towers this does not matter. For millions of lidar points the choice would be different.

Why not whole numbers, `integer`? Heights, slopes and coordinates have a fractional part, and `integer` does not store it.

We leave `psql`:

```sql
\q
```

**`boolean`** – a logical value: "yes" (`true`), "no" (`false`) or "unknown" (empty). The column `anchor_candidate` asks exactly such a question: may the tower be an anchor tower, that is, stand where the line turns or ends and the conductor is fixed rigidly.

## Step 3. The key: we find a tower by its label

A row in a database table is found not by a number but by a value. The order of the rows in a table means nothing: there is no "sixth row", there is "the row where `label` equals `N06`". For such an address always to lead to one row, we need a column whose values:

- never repeat;
- are never empty.

Such a column is called the **primary key**. Ours is `label`: each tower has its own label, and every tower has one.

Why not the coordinates? The coordinates of a tower may be refined: today we took them from the orthophoto, tomorrow from a survey. The label stays the same. A key must be something that does not change for the object.

When we declare `label` the primary key, the server itself will watch both conditions. We will see this in a moment.

## Step 4. We write the lesson file

We create a folder for the second chapter:

```bash
mkdir -p ch02
```

On Windows:

```powershell
mkdir ch02
```

In VS Code, in the folder `ch02`, we create the file `02_01_create_table.sql`: right-click on `ch02` → **New File…**. We write in it:

```sql
-- Lesson 2.1. A table that will not accept a mistake

-- Stop at the first error
\set ON_ERROR_STOP on

-- Start from an empty table every time we run this file
DROP TABLE IF EXISTS towers;

-- One row per tower of the 400 kV line at Puerto de Pajares
-- x, y: ETRS89 / UTM zone 30N (EPSG:25830), metres
CREATE TABLE towers (
    label            text PRIMARY KEY,  -- tower label, e.g. N06; never repeated
    sections         text,              -- section(s) of the line: N, A, B, C, S
    x                numeric,           -- easting, m
    y                numeric,           -- northing, m
    ground_z_m       numeric,           -- ground elevation at the tower base, m
    height_m         numeric,           -- tower height, m
    slope_deg        numeric,           -- terrain slope under the tower, degrees
    anchor_candidate boolean            -- may be an anchor tower: true or false
);

-- The description of the new table
\d towers
```

We go through it line by line.

- `--` – a comment: the server skips everything from `--` to the end of the line. We write comments in English, like the code.
- `\set ON_ERROR_STOP on` – a `psql` command: if any command in the file ends with an error, do not go on.
- `DROP TABLE IF EXISTS towers;` – drop the table `towers` if it exists. `DROP TABLE` – "remove the table"; `IF EXISTS` – "if it exists": if there is no table, the server does not stop with an error but only writes a notice and goes on. Thanks to this line we can run the file as many times as we like: each time the table is created again, empty. The price is clear too: everything that was in the table disappears. While the table is a practice table and empty, this is what we need.
- `CREATE TABLE towers ( … );` – "create the table `towers`". Inside the brackets are the columns, separated by commas. There is no comma after the last column. The command ends with `;` after the closing bracket.
- Each line inside the brackets is one column: first the **name**, then the **type**. `label text` – the column `label`, type `text`.
- `PRIMARY KEY` after the type of `label` – this column is the primary key.
- The server does not count the spaces between the name and the type: we lined them up so that the types stand in a column and are easy to read.
- `\d towers` – a `psql` command: "describe the table `towers`". `\d` – describe.

We save: Cmd + S on Mac, Ctrl + S on Windows and Linux.

## Step 5. We run it

In Terminal, standing in `spatial-sql-lessons`:

```bash
psql -d spatial_sql -f ch02/02_01_create_table.sql
```

On Windows:

```powershell
psql -U postgres -d spatial_sql -f ch02/02_01_create_table.sql
```

On Linux:

```bash
sudo -u postgres psql -d spatial_sql -f ch02/02_01_create_table.sql
```

We connect straight to `spatial_sql`: the table must live in our project database.

Answer:

```text
psql:ch02/02_01_create_table.sql:7: NOTICE:  table "towers" does not exist, skipping
DROP TABLE
CREATE TABLE
                    Table "public.towers"
      Column      |  Type   | Collation | Nullable | Default 
------------------+---------+-----------+----------+---------
 label            | text    |           | not null | 
 sections         | text    |           |          | 
 x                | numeric |           |          | 
 y                | numeric |           |          | 
 ground_z_m       | numeric |           |          | 
 height_m         | numeric |           |          | 
 slope_deg        | numeric |           |          | 
 anchor_candidate | boolean |           |          | 
Indexes:
    "towers_pkey" PRIMARY KEY, btree (label)

```

We read the answer from top to bottom.

- `NOTICE:  table "towers" does not exist, skipping` – a notice, not an error: "there is no table `towers`, skipping". This is line 7, `DROP TABLE IF EXISTS`. There really was no table yet. A `NOTICE` does not stop the file, even with `ON_ERROR_STOP`: only an `ERROR` stops it.
- `DROP TABLE` and `CREATE TABLE` – the server confirms that it has run both commands.
- `Table "public.towers"` – the table `towers` in the schema `public`. The full address of a table is the schema and the name, joined by a dot.
- Next come the columns in order, with their types. Everything as we wrote it.
- `Nullable` – whether the column may be empty. `label` has `not null`: "cannot be empty". We did not write this – `PRIMARY KEY` did it. The other columns have nothing here, which means empty values are allowed.
- `Collation` and `Default` are empty for now. `Collation` – the rules for comparing text (for example, how to sort letters); `Default` – a value the server fills in by itself if we did not give one. We do not need them now.
- `Indexes: "towers_pkey" PRIMARY KEY, btree (label)` – for the key the server has created an index named `towers_pkey`: the table name and `pkey`, primary key. With this index the server quickly finds a row by its label and just as quickly checks whether that label already exists. `btree` is the kind of index; we do not need to know what it is yet.

The first table of our database exists. It has 8 columns and not a single row.

## Step 6. The first tower by the rules

Now we write one real tower into the table. We make our tries by hand, one command at a time – they do not need to be kept in a file. We go into the database:

```bash
psql -d spatial_sql
```

On Windows – `psql -U postgres -d spatial_sql`, on Linux – `sudo -u postgres psql -d spatial_sql`, as in step 2.

We take tower N06 from the file: `N06,N,274442.13,4765099.16,1139.27,78.9,10.8,false`. We write it with the `INSERT` command:

```sql
INSERT INTO towers (label, sections, x, y, ground_z_m, height_m, slope_deg, anchor_candidate)
VALUES ('N06', 'N', 274442.13, 4765099.16, 1139.27, 78.9, 10.8, false);
```

- `INSERT INTO towers` – "insert into the table `towers`". `INSERT` is the command that adds rows.
- `(label, sections, …)` – into which columns we put values, in order.
- `VALUES ( … )` – the values themselves, in the same order as the columns: the first value goes into `label`, the second into `sections`, and so on.
- Text goes in single quotes: `'N06'`, `'N'`. Numbers and `false` go without quotes.
- `;` at the end – the command is finished. We wrote it on two lines to make it easy to read. The server waits for `;` and does not run the command until it sees it.

Answer:

```text
INSERT 0 1
```

The last number is how many rows were written: 1. The `0` in the middle is a trace of an old PostgreSQL feature; today it is always 0.

We look at the table:

```sql
SELECT * FROM towers;
```

`*` – "all columns".

Answer:

```text
 label | sections |     x     |     y      | ground_z_m | height_m | slope_deg | anchor_candidate 
-------+----------+-----------+------------+------------+----------+-----------+------------------
 N06   | N        | 274442.13 | 4765099.16 |    1139.27 |     78.9 |      10.8 | f
(1 row)
```

The tower is in place. The numbers are exactly those in the file. `psql` shows `false` in short: `f` (and `true` as `t`).

## Step 7. We try to break the table

Now the main part. We try to write into the table something that must not be in it, and see what the server answers. Each try is one command in `psql`.

**A word instead of a number.** Tower N07, but with the word `'high'` instead of 29.6 in the height:

```sql
INSERT INTO towers (label, sections, x, y, ground_z_m, height_m, slope_deg, anchor_candidate)
VALUES ('N07', 'N', 274607.71, 4764577.31, 1252.19, 'high', 9.2, true);
```

Answer:

```text
ERROR:  invalid input syntax for type numeric: "high"
LINE 2: ...LUES ('N07', 'N', 274607.71, 4764577.31, 1252.19, 'high', 9....
                                                             ^
```

- `ERROR:  invalid input syntax for type numeric: "high"` – "'high' cannot be read as a number of type `numeric`".
- `LINE 2:` – in the second line of the command. The line is long, and `psql` showed only a piece of it: the dots mean "there is more text here".
- `^` – the arrow under the place where the server stumbled: under `'high'`.

The row was not written: not N07, not half of it. The server accepts a row whole or not at all.

**A number with a comma.** This is a try from real life. In Spain, as almost everywhere in continental Europe, the fractional part is separated with a comma: `29,6`. Excel with Spanish settings saves numbers in CSV exactly like that. We try it:

```sql
INSERT INTO towers (label, sections, x, y, ground_z_m, height_m, slope_deg, anchor_candidate)
VALUES ('N07', 'N', 274607.71, 4764577.31, 1252.19, '29,6', 9.2, true);
```

Answer:

```text
ERROR:  invalid input syntax for type numeric: "29,6"
LINE 2: ...LUES ('N07', 'N', 274607.71, 4764577.31, 1252.19, '29,6', 9....
                                                             ^
```

The server reads numbers only with a point: `29.6`. With a comma it is text to the server, and it will not let it into a number column. If the column were `text`, `29,6` would quietly settle in the database, and a month later the sum of the heights would turn into the error "cannot add text" – or, worse, someone would convert this text to a number and lose the fractional part.

**A second N06.** Tower N06 already exists. We write it once more:

```sql
INSERT INTO towers (label, sections, x, y, ground_z_m, height_m, slope_deg, anchor_candidate)
VALUES ('N06', 'N', 274442.13, 4765099.16, 1139.27, 78.9, 10.8, false);
```

Answer:

```text
ERROR:  duplicate key value violates unique constraint "towers_pkey"
DETAIL:  Key (label)=(N06) already exists.
```

- `duplicate key value violates unique constraint "towers_pkey"` – "a repeated key value breaks the uniqueness rule `towers_pkey`". This is the same key index we saw in `\d towers`.
- `DETAIL:  Key (label)=(N06) already exists.` – the detail: the key `label` with the value `N06` already exists.

A rule in a database is called a **constraint**. A primary key is a constraint: "values do not repeat and are not empty".

**A tower without a label.** We write a tower without naming `label` at all:

```sql
INSERT INTO towers (sections, x, y, ground_z_m, height_m, slope_deg, anchor_candidate)
VALUES ('N', 274607.71, 4764577.31, 1252.19, 29.6, 9.2, true);
```

Answer:

```text
ERROR:  null value in column "label" of relation "towers" violates not-null constraint
DETAIL:  Failing row contains (null, N, 274607.71, 4764577.31, 1252.19, 29.6, 9.2, t).
```

- `null value in column "label"` – there is an empty value in the column `label`. In a database an empty value is called **NULL**: "there is no value, it is unknown". It is not zero and not empty text.
- `violates not-null constraint` – it breaks the "not empty" constraint that the primary key set.
- `DETAIL: Failing row contains (null, N, …)` – the row that did not pass. In first place is `null`: there is no label.

**"Maybe" instead of "yes" or "no".**

```sql
INSERT INTO towers (label, sections, x, y, ground_z_m, height_m, slope_deg, anchor_candidate)
VALUES ('N07', 'N', 274607.71, 4764577.31, 1252.19, 29.6, 9.2, 'maybe');
```

Answer:

```text
ERROR:  invalid input syntax for type boolean: "maybe"
LINE 2: ...', 'N', 274607.71, 4764577.31, 1252.19, 29.6, 9.2, 'maybe');
                                                              ^
```

A `boolean` column has three possibilities: yes, no and NULL. "Maybe" is not one of them.

Five tries – five refusals. Now we look at where the rules end. Here are two tries that the server **will accept**.

**`'yes'` instead of `true`:**

```sql
INSERT INTO towers (label, sections, x, y, ground_z_m, height_m, slope_deg, anchor_candidate)
VALUES ('N07', 'N', 274607.71, 4764577.31, 1252.19, 29.6, 9.2, 'yes');
```

Answer:

```text
INSERT 0 1
```

This is not a server error but its rule: for "yes" it understands `true`, `yes`, `on` and `1`, for "no" `false`, `no`, `off` and `0`, in upper or lower case [3]. Of course, it did not store the word `yes` but the value "yes".

**`n06` in lower case:**

```sql
INSERT INTO towers (label, sections, x, y, ground_z_m, height_m, slope_deg, anchor_candidate)
VALUES ('n06', 'N', 274442.13, 4765099.16, 1139.27, 78.9, 10.8, false);
```

Answer:

```text
INSERT 0 1
```

And this is an error in the data that the server let through. For the server `N06` and `n06` are different text, and so different keys. We look at what is in the table now:

```sql
SELECT label, height_m, anchor_candidate FROM towers;
```

Answer:

```text
 label | height_m | anchor_candidate 
-------+----------+------------------
 N06   |     78.9 | f
 N07   |     29.6 | t
 n06   |     78.9 | f
(3 rows)
```

We now have tower N06 twice, under two labels. The type and the key check what we asked them to check: that a value is a number, that a label does not repeat letter for letter. The server does not know that a label must be written in capitals. Rules like that can also be written into a table, but the type and the key do not give them. Hence a lesson for the whole book: the database checks exactly what we asked it to check, and nothing more.

We leave:

```sql
\q
```

## Step 8. The table is clean again

The table holds three test rows. We need a clean table. This is exactly why the file has `DROP TABLE IF EXISTS`: we run the file again.

```bash
psql -d spatial_sql -f ch02/02_01_create_table.sql
```

On Windows and Linux – the same commands as in step 5.

Answer:

```text
DROP TABLE
CREATE TABLE
                    Table "public.towers"
      Column      |  Type   | Collation | Nullable | Default 
------------------+---------+-----------+----------+---------
 label            | text    |           | not null | 
 sections         | text    |           |          | 
 x                | numeric |           |          | 
 y                | numeric |           |          | 
 ground_z_m       | numeric |           |          | 
 height_m         | numeric |           |          | 
 slope_deg        | numeric |           |          | 
 anchor_candidate | boolean |           |          | 
Indexes:
    "towers_pkey" PRIMARY KEY, btree (label)

```

The `NOTICE` is gone: this time the table existed, and `DROP TABLE` removed it together with the test rows. We check that the table is empty with one command, without going into `psql`:

```bash
psql -d spatial_sql -c "SELECT count(*) FROM towers;"
```

On Windows – `psql -U postgres -d spatial_sql -c "SELECT count(*) FROM towers;"`, on Linux – `sudo -u postgres psql -d spatial_sql -c "SELECT count(*) FROM towers;"`.

- `-c "…"` – run the one command in the quotes and exit. `-c` – command.
- `count(*)` – count the rows.

Answer:

```text
 count 
-------
     0
(1 row)
```

Zero rows. The table is ready to take 33 towers – and among them it will not accept a word in the height column, a number with a comma, or a second tower with the same label.

## Worth knowing

In 2016 a group of geneticists led by Mark Ziemann checked the supplementary material of papers in 18 scientific journals from 2005–2015 – Excel tables with lists of genes [4]. By default Excel decides for itself what is in a cell. It took the gene name SEPT2 for a date, 2 September, and saved it as a date. Errors were found in 704 of the 3,597 papers with gene lists – about one in five. In 2021 Ziemann and new co-authors repeated the check on a larger number of papers: errors were now found in 30.9% of them [5].

This is the exact opposite of what we did today. An Excel sheet guesses the type for each cell separately and silently corrects the data. A database column knows its type in advance: a value that does not fit, it does not correct; it rejects it and says why.

## Programmer's tricks

- **`\d table_name` – the first thing we do with an unfamiliar table.** In a second we see the columns, the types, what may be empty and which key there is.
- **Units in the column name.** `height_m`, `slope_deg`, `ground_z_m`. In six months nobody will remember what the slope was recorded in, but the name will tell.
- **`numeric` or `double precision`.** Where the exact number matters – coordinates, heights, money – `numeric`. Where there are millions of numbers and speed matters more than the last digit – `double precision`.
- **Before loading a CSV, we look at the decimal separator.** `head` on Mac and Linux, `Get-Content` on Windows: if the numbers have a comma, not a point, the file must be put in order first.
- **`DROP TABLE IF EXISTS` – only in practice files and build files.** Where a table holds real data, such a line at the start of a file will wipe them at every run.

## New terms

| Term | What it is |
|---|---|
| data type | the rule for which values a column can store: text, a number, "yes / no" |
| `text` | text of any length |
| `numeric` | an exact number with a fractional part |
| `double precision` | a floating-point number: fast, but stores many values approximately |
| `boolean` | a logical value: `true`, `false` or NULL |
| primary key | a column whose values do not repeat and are never empty; a row is found by it |
| constraint | a rule of a table that the server checks at every write |
| NULL | "there is no value, it is unknown"; not zero and not empty text |
| CSV, comma-separated values | a text file: one line – one record, values separated by commas |
| `CREATE TABLE` | a command: create a table with columns and rules |
| `DROP TABLE IF EXISTS` | a command: drop a table if it exists; if not, only a notice |
| `INSERT` | a command: add a row to a table |
| notice | a server message that does not stop the work, unlike an error |

## Possible errors

**An extra comma after the last column.** If in `CREATE TABLE` we also put a comma after the last column (`anchor_candidate boolean,`), the server waits for one more column and sees a bracket instead:

```text
psql:ch02/02_01_create_table.sql:7: NOTICE:  table "towers" does not exist, skipping
DROP TABLE
psql:ch02/02_01_create_table.sql:20: ERROR:  syntax error at or near ")"
LINE 10: );
         ^
```

`DROP TABLE` ran, `CREATE TABLE` did not. `syntax error at or near ")"` – "an error in the writing near `)`". There are two line numbers, and they count differently. `:20:` is the line of the file: `psql` names the line where the command ends, that is `);`. `LINE 10:` is the line inside the `CREATE TABLE` command itself, counted from its first line. The arrow is under the bracket, but the cause is on the line above: there is an extra comma there. We remove it, save and run again.

**The table already exists.** If we remove two lines from the file – the comment `-- Start from an empty table every time we run this file` and `DROP TABLE IF EXISTS towers;` – the first run works and the second one stops:

```text
psql:ch02/02_01_create_table.sql:18: ERROR:  relation "towers" already exists
```

Line 18 is `);`, where `CREATE TABLE` ends in such a file. `relation` is what the server calls tables. The table `towers` already exists, and a second one with the same name cannot be created. The fix is that very first line, `DROP TABLE IF EXISTS towers;`.

**The table was created in the wrong database.** If we run the file with `-d postgres` instead of `-d spatial_sql`, the table `towers` appears in the database `postgres`. There is no error, but the project database has no table. So we look at `-d` in the run command. If this has happened, we drop the extra table in `postgres` with the command `DROP TABLE towers;` and run the file with the right database.

**A typo in the database name:**

```text
psql: error: connection to server on socket "/tmp/.s.PGSQL.5432" failed: FATAL:  database "spatial_sq" does not exist
```

The database `spatial_sq` does not exist – the name is missing a letter. We check what is written after `-d`.

**`curl` on Windows does not understand `-L`.** If we type `curl` without `.exe` in PowerShell, the answer may come not from `curl` but from `Invoke-WebRequest`, which says it does not know the parameter `L`. We type `curl.exe`.

**The table has the towers "plus one".** If a tower was written with its label in lower case, like `n06`, the server does not notice: for it this is a new label. We write labels exactly as they are in the file.

## What we can do now

- Choose a type for a column by the values it holds: `text`, `numeric`, `boolean`.
- Create a table with a file: `CREATE TABLE` with types and a primary key, and `DROP TABLE IF EXISTS` at the start, so that the file can be run again.
- Read the description of a table with `\d`: columns, types, what cannot be empty, the key.
- Write a row with the `INSERT` command and read the server's answer to a wrong row: where the error is and why.

The database `spatial_sql` now has the table `towers`: 8 columns, the key `label`, no rows yet. The lesson added nothing to the record sheet of each span. But it added a rule that lets us trust the data: a word or a number with a comma in a number column, a second tower with the same label and a tower without a label will not get into the database.

## With your own data

Take your own table of points: wells, chainage points, poles, trees on a sample plot.

1. Write down the columns and for each one ask: what is in it – text, an exact number, "yes / no"? That will be its type.
2. Find the column that is different for each point and always present: the well number, the chainage point number. This is the key. If there is no such column, it is worth creating one.
3. In `ch02` create the file `02_01_my_points.sql` following the lesson, with the table `my_points` and your own columns. Run it with `-d spatial_sql`.
4. Write one real row, then try to write a value of your own with a comma into a number column, and a second row with the same key. The server should answer with the same errors as in step 7.

## Three questions to think about

**1. In a CSV file all the values are just text. Why did we not make all the columns of type `text`: that way nothing would break?**

:::{dropdown} Answer
That is exactly why. Anything goes into a `text` column: `78.9`, `29,6` and `high`. An error in the data goes into the database silently and surfaces later, when we add up heights or compare them. The `numeric` type stops it at the door and says which value is wrong and where. A type is not a display format; it is a rule.
:::

**2. The second `N06` did not pass, but `n06` did. What does this tell us about what exactly the primary key checks?**

:::{dropdown} Answer
The key checks that a value does not repeat letter for letter and that it is not empty. It does not know that `n06` and `N06` are the same tower written in different ways. We know the meaning of the data, not the server. So the key is the first line of defence, but not the last.
:::

**3. Why does the lesson file start with `DROP TABLE IF EXISTS towers;`, and when is such a line dangerous?**

:::{dropdown} Answer
So that we can run the file as many times as we like: the table is created again each time, and we get the same state of the database. It is dangerous where the table holds real data: every run of such a file wipes them. In a practice file, and in a file that builds the database from scratch from the source files, it belongs; in a working database it does not.
:::

## Three exercises

**1. Write tower N03 from the file into the table (`N03,N,274313.17,4766250.94,1067.22,29.3,25.2,true`). Then try to write a tower with the label `X01` and the slope `'25.2 deg'`, naming only these two columns. What does the server answer, and why?**

:::{dropdown} Answer
In `psql`, in the database `spatial_sql`:

```sql
INSERT INTO towers (label, sections, x, y, ground_z_m, height_m, slope_deg, anchor_candidate)
VALUES ('N03', 'N', 274313.17, 4766250.94, 1067.22, 29.3, 25.2, true);
```

Answer:

```text
INSERT 0 1
```

The second try:

```sql
INSERT INTO towers (label, slope_deg) VALUES ('X01', '25.2 deg');
```

Answer:

```text
ERROR:  invalid input syntax for type numeric: "25.2 deg"
LINE 1: ...ERT INTO towers (label, slope_deg) VALUES ('X01', '25.2 deg'...
                                                             ^
```

`'25.2 deg'` is not a number: it contains a unit. Units live in the column name (`slope_deg`), and the column itself holds only the number. We did not name the other columns, and the server would have left them empty, NULL: that is allowed for them. The row failed only because of the slope.
:::

**2. How tall is tower N03? Answer with a query.**

:::{dropdown} Answer

```sql
SELECT height_m FROM towers WHERE label = 'N03';
```

Answer:

```text
 height_m 
----------
     29.3
(1 row)
```

`SELECT` – which column to show, `FROM` – from which table, `WHERE` – which row: the one where the label equals `N03`. The label is in single quotes because it is text. If you have not written tower N03 yet (exercise 1), the answer will be `(0 rows)`: there is no error, but there is no such row either.
:::

**3. Which tables are in the database `spatial_sql`? Answer with a `psql` command, not an SQL query.**

:::{dropdown} Answer

```sql
\dt
```

Answer:

```text
         List of tables
 Schema |  Name  | Type  | Owner 
--------+--------+-------+-------
 public | towers | table | admin
(1 row)
```

`\dt` – describe tables, "show the tables". We have one table, `towers`, in the schema `public`. `Owner` – who created it: on our Mac the user `admin`; for you, your own user name or `postgres`.

After the exercises the table holds N03. To make the table empty again, we run the lesson file once more, as in step 8.
:::

## Sources

1. PostgreSQL 18 Documentation, 8.3. Character Types (advice on `text`, `varchar` and `char`) – https://www.postgresql.org/docs/18/datatype-character.html (checked 04.12.2026).
2. PostgreSQL 18 Documentation, 8.1. Numeric Types (`numeric` – an exact type; `real` and `double precision` – approximate; speed) – https://www.postgresql.org/docs/18/datatype-numeric.html (checked 04.12.2026).
3. PostgreSQL 18 Documentation, 8.6. Boolean Type – https://www.postgresql.org/docs/18/datatype-boolean.html (checked 04.12.2026).
4. Ziemann M., Eren Y., El-Osta A. (2016). Gene name errors are widespread in the scientific literature. *Genome Biology* 17:177. https://doi.org/10.1186/s13059-016-1044-7
5. Abeysooriya M., Soria M., Kasu M. S., Ziemann M. (2021). Gene name errors: Lessons not learned. *PLOS Computational Biology* 17(7): e1008984. https://doi.org/10.1371/journal.pcbi.1008984
6. PostgreSQL 18 Documentation: 5.1. Table Basics – https://www.postgresql.org/docs/18/ddl-basics.html ; 5.5. Constraints – https://www.postgresql.org/docs/18/ddl-constraints.html ; CREATE TABLE – https://www.postgresql.org/docs/18/sql-createtable.html ; INSERT – https://www.postgresql.org/docs/18/sql-insert.html
7. CS50's Introduction to Databases with SQL, Lecture 2: Designing (data types, `CREATE TABLE`, constraints) – https://cs50.harvard.edu/sql/notes/2/
8. Microsoft, "Tar and Curl Come to Windows!" (curl included in Windows 10 from build 17063) – https://devblogs.microsoft.com/commandline/tar-and-curl-come-to-windows/

Data on towers: the Pajares project; they contain information from OpenStreetMap, © OpenStreetMap contributors (ODbL 1.0); «PNOA cedido por © Instituto Geográfico Nacional»; «Obra derivada de MDT02-cob2 2015-2021 CC-BY 4.0 scne.es».
