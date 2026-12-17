---
title: "Lesson 3.4. Someone else's table in the database"
---

Statistics offices, ministries and companies publish tables for people to read. In such tables thousands are separated by a point, totals stand among the rows, and the code and the name are written in one cell. Today we load such a table, the population of the municipalities of Asturias from INE (the National Statistics Institute of Spain), find everything in it that will get in the way of calculating, and build a clean table from it. This is the path we take with any table from someone else, from any source and in any database.

## Warm-up

We answer ourselves, without hints; the answers are at the end of the lesson.

**1.** How is `HAVING` different from `WHERE`?

:::{dropdown} Answer
`WHERE` picks single rows before the grouping; `HAVING`, piles after the grouping, by their totals.
:::

**2.** Why does `7 / 2` give 3, and `7.0 / 2` give `3.5`?

:::{dropdown} Answer
`7` and `2` are whole numbers, and the server divides them as whole numbers, dropping the remainder. If one of the numbers has a fractional part, so does the division.
:::

**3.** How is `NULL` different from an empty text `''`?

:::{dropdown} Answer
`NULL`: there is no value, it is unknown. `''`: there is a value, a text of zero characters.
:::

**4.** Why does `count(DISTINCT locality)` count names and not places?

:::{dropdown} Answer
Names repeat in different municipalities, and a place is given by the pair "municipality + locality".
:::

## What we have done before, and what is different today

We have already brought a file into the database once: the table of 112 calls about trees and power lines.

**How it went.** The file `sepa_112_trees_powerlines_2012_2026.csv` came with a data sheet. It told us everything we needed in advance: the delimiter is a semicolon, the encoding is UTF-8, the column names are in the first line. It also gave the check numbers: 32,847 rows and 35,461 incidents. We loaded the file with the **Import Data** wizard in DBeaver. DBeaver read the file itself and chose the column types itself, from the first lines. The result was the raw table `calls_112_raw`, where everything is as in the file. Then we checked it against the data sheet with the note `SELECT count(*), sum(numero_incidencias) FROM calls_112_raw;`. After that we built the clean table `calls_112`: the date is stored as a date, and the empty string is replaced by `NULL`.

It all went almost smoothly for two reasons. First, the file was already built like a table for a database: one line is one event, the numbers are plain whole numbers, there are no total rows, and each cell has one value. Second, we had a data sheet: someone had described the file and counted the check numbers in advance.

**What is different today.** More often a file comes from another organisation, is made for people, and has no data sheet. Today we have exactly such a file.

| | 112 calls | INE population |
|---|---|---|
| Where the file comes from | the book's repository, with a data sheet | the INE website, a table for people |
| Who said how the file is built | the data sheet | nobody: we find out ourselves |
| Numbers | plain whole numbers: `3` | with a thousands point: `1.476` |
| Rows | all of one kind | a province total among the municipalities |
| The same data | once | three times: men, women, everyone together |
| Cell | one value | code and name together: `33001 Allande` |
| Who reads the file | DBeaver, the import wizard | the server itself, the `COPY` command |
| Who decides the column types | DBeaver guesses from the first lines | we do, after looking at the data |
| Check number | from the data sheet | from the file itself: the province total |

The order of work is the same: file → raw table → inspection → clean table → check. But each step is harder today, and each needs a new tool.

**Why we need the population.** The number of calls on its own does not say whether it is a lot or a little for a given place. To compare places fairly, we must take their size into account, and for that we need a second table: how many people live in each municipality. Joining two tables is a big topic of its own. First the second table has to get into the database, and it has to be trustworthy.

## What we will learn

The task of the lesson:

**take a published table without a data sheet, load it into the database without losses, find its traps ourselves and build a clean table we can trust.**

After the lesson we will be able to:
- load a CSV with the SQL command `COPY`. This command can be kept on the sheet and repeated in any program that connects to PostgreSQL;
- first keep someone else's data as text, guessing nothing, and only then turn them into numbers;
- inspect an unfamiliar table with totals and find in it total rows, slices of the same data, empty values and numbers in a foreign format;
- turn text into any type with `CAST`, and not fall into the trap where there is no error but the number is wrong;
- cut text into pieces with the functions `split_part`, `substr` and `replace`;
- check the result when there is no data sheet: the sum of the parts must match the total that the source itself gave.

## A table for people and a table for a database

Here is the start of our file:

```text
Municipios;Sexo;Periodo;Total
33001 Allande;Total;2026;1.476
33001 Allande;Total;2025;1.506
33001 Allande;Total;2024;1.530
```

A person reads this without trouble: the municipality of Allande with the code 33001, all residents together, the year 2026, 1,476 people. For the database there are three traps here at once:

| What is in the file | How a person understands it | What the database will understand without help |
|---|---|---|
| `33001 Allande` | a code and a name | one text of 13 characters |
| `1.476` | one thousand four hundred and seventy-six | one point four seven six |
| the row `33 Asturias` | the total for the whole province | one more municipality |

A table for a database has different rules:
- **one value per cell**: the code separately, the name separately;
- **a number is stored as a number**, without thousands separators;
- **all rows are of one kind**: if the table is about municipalities, it holds only municipalities, without totals;
- **a missing value is written as `NULL`**. `NULL` in SQL is a special mark meaning "the value is unknown". It is not zero and not an empty string.

The whole lesson is a translation from the first kind into the second.

## The plan of work

```text
1. download the original file      ->  file in the data folder, never edited
2. create a raw table of text      ->  population_raw: nothing is guessed
3. load the file with COPY         ->  every line of the file is a row
4. look at the table with totals   ->  how many rows, which values, which years
5. find the traps                  ->  total rows, empty values, dots in numbers
6. try every conversion on one value
7. build the clean table           ->  population: code, name, year, number
8. check against the source        ->  sum of municipalities = province total
```

The main rule: we never edit the original file or the raw table. We make all the corrections on the way from the raw table to the clean one. Then any step can be repeated from the start, and the original is always at hand for comparison.

## Step 1. We download the original

The table is called **"Asturias: Población por municipios y sexo"**, and on the INE website its number is 2886. It holds the official population figures from the Padrón municipal, the municipal register of residents. The figures refer to 1 January of each year, and for 1996 to 1 May [6].

- The table page: https://www.ine.es/jaxiT3/Tabla.htm?t=2886
- The file itself: https://www.ine.es/jaxiT3/files/t/es/csv_bdsc/2886.csv
- A copy of that file, downloaded on 16.12.2026, in the book's repository: https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/ine_population_asturias.csv. Every year INE adds a new year, and then the numbers of the lesson will only match this copy.

We open the link to the file. The browser downloads `2886.csv` to the **Downloads** folder. If the browser shows text instead of downloading, we save the page with **File → Save As…**.

We move the file to the book's data folder, `~/projects/spatial-sql-lessons/data/`, and rename it `ine_population_asturias.csv`: in Finder we select the file and press `Return`. From now on in the book this file is called only by this name. The name says what is inside: the population of Asturias from INE.

INE's terms: the statistical data are open under the CC BY 4.0 licence, and the source must be named. We are going to change the data: cut them and turn them into numbers. So the attribution is: «Elaboración propia con datos extraídos del sitio web del INE: www.ine.es».

## Step 2. A raw table of text

In DBeaver, in the **Connections** panel, we select the **pajares** connection, then open the menu **SQL ▾ → New SQL script**. A new empty sheet opens for notes to the `pajares` database. We write all the notes of the lesson on it.

The first note creates an empty table for the file. A table is created by the **`CREATE TABLE`** command: after it comes the name of the table, and in brackets the columns, separated by commas. For each column we write its name and its type, that is, what it holds. Four columns, as in the file, and **all of type `text`**, text of any length:

```sql
CREATE TABLE population_raw (
    municipio text,
    sexo      text,
    periodo   text,
    total     text
);
```

Why is everything text, even the year and the number of residents? At this step we do not yet know what is really in the file, and there is no data sheet to tell us. If we declared `total` a whole number, the very first `1.476` would cause an error, and nothing would load. If we declared it a fractional number, the database would silently read `1.476` as one point four seven six, and we would have a municipality with a population of one and a half. Text accepts everything and changes nothing. This way we get an exact copy of the file, and we decide what is what ourselves, once we have looked at the data.

The raw table has no rules for its values, such as "cannot be empty". It must accept the file as it is, with all its oddities. The rules will come in the clean table.

The column names repeat the header of the file in small letters: we can see where each column came from. The clean table will have English names.

`⌘↩`:

![Fig. 1. The CREATE TABLE command (1); the answer on the Statistics tab: Updated Rows 0 (2).](../../images/ch03/03-04-01-create-raw.png)

DBeaver answers a command that returns no rows with the **Statistics** tab. **`Updated Rows 0`**: no row has changed. That is as it should be: the table has been created and is empty for now. In the **Query** line the server repeated our command, which means it accepted it in full.

## Step 3. We load the file: `COPY`

Now we write the server a note: "read this file yourself and put its lines into the ready table". SQL has the **`COPY`** command for this:

```sql
COPY population_raw
FROM '/Users/<name>/projects/spatial-sql-lessons/data/ine_population_asturias.csv'
WITH (FORMAT csv, DELIMITER ';', HEADER true);
```

We go through it part by part:

- **`COPY population_raw`** copies lines into the table `population_raw`.
- **`FROM '…'`** says where to copy from: the full path to the file in single quotes. The path starts with `/Users/` and the user name on the Mac. The `~` sign does not work here: Terminal understands it, but the server does not. The most reliable way to get the path is this: select the file in Finder, right-click it and hold down `⌥` (Option). The menu gains the item **Copy "ine_population_asturias.csv" as Pathname**. The path goes to the clipboard, and all that is left is to paste it between the quotes.
- **`FORMAT csv`**: the file is in CSV format. The values in a line are separated by a character, and a value in double quotes may contain that character itself.
- **`DELIMITER ';'`**: the delimiter in this file is a semicolon. If we do not give it, the server expects a comma for CSV [1]. Spanish files use a semicolon because in Spain the comma separates the fractional part of a number.
- **`HEADER true`**: the first line of the file is a header with the column names, and it must be skipped [1].

How it happens:

```text
DBeaver  --- "COPY ... FROM '/Users/.../file.csv'" --->  server
server   --- opens the file itself, line by line   --->  file on disk
server   --- writes each line as a row             --->  population_raw
server   --- "COPY 7347"                           --->  DBeaver
```

Here DBeaver only passes on the note. The server opens the file itself, so the path is written **from the server's point of view** [1]. Our server runs on the same Mac as DBeaver, so the path is the same as in Finder. If the server is on another computer, the file must be there. If it cannot be put there, another way is used: the client program reads the file on its own computer and sends the lines to the server. In DBeaver this is how the **Import Data** wizard works.

**On Windows and Linux** the path is also written from the server's point of view, but there is one difference. There the server does not run as us but under a service account: on Windows it is usually NETWORK SERVICE; on Linux, the user `postgres` [7]. This is what the documentation says; we have not checked it on Windows or Linux. The user's folders are closed to it, and `COPY` answers with the error `could not open file … for reading: Permission denied`. So we put the file where any user of the computer can look: on Windows, in the folder `C:\Users\Public`; on Linux, in `/tmp`. In a Windows path we write forward slashes: that way the server understands the path without special characters.

```sql
COPY population_raw
FROM 'C:/Users/Public/ine_population_asturias.csv'
WITH (FORMAT csv, DELIMITER ';', HEADER true);
```

On Linux the `FROM` line will be: `FROM '/tmp/ine_population_asturias.csv'`. If even that does not work, there is still the **Import Data** wizard we used to load the 112 table: we choose the table `population_raw` that we have already created, and DBeaver sends the lines to the server itself.

`COPY` has a big advantage. It is an ordinary line of SQL. It can be kept on a sheet, repeated a month later with a new file, and run from any program that connects to PostgreSQL: DBeaver, `psql` in Terminal, a Python script.

Reading a file on the computer's disk is a serious right. So `COPY` from a file is allowed only for a superuser of the database or for a user with a special role for reading server files [1]. Our user in Postgres\.app is a superuser.

**Prediction.** The file has 7,348 lines, including the header. How many rows will end up in the table?

We put the cursor in the `COPY` note and press `⌘↩`. DBeaver runs the note where the cursor is.

![Fig. 2. The COPY command (1); Updated Rows 7347 (2).](../../images/ch03/03-04-02-copy.png)

**`Updated Rows 7347`**: every line of the file except the header. The server reports how many rows it copied [1]. The load took hundredths of a second (**Execute time**).

## Step 4. We inspect an unfamiliar table with totals

The table is loaded, but we do not know it yet, and there is no data sheet. We find out for ourselves by asking the table questions. Looking through 7,347 rows by eye makes no sense. For such questions there are aggregate functions and `GROUP BY`.

An **aggregate function** folds many rows into one number:
- `count(*)` counts rows;
- `min(column)` and `max(column)` give the smallest and the largest value.

**`GROUP BY column`** sorts rows into piles: rows with the same value in that column go into one pile. The aggregate function then works out a number for each pile separately.

**Question 1: which values are in `sexo`, and how many rows does each have?**

```sql
SELECT sexo, count(*) AS n_rows
FROM population_raw
GROUP BY sexo
ORDER BY sexo;
```

It reads like this: sort the rows of `population_raw` by the values of `sexo`, show the value and the number of rows for each pile, and put them in alphabetical order. `AS n_rows` gives the answer column a clear name.

![Fig. 3. Grouping by sexo (1); three piles of 2,449 rows (2).](../../images/ch03/03-04-03-sexo.png)

Three rows: `Hombres`, `Mujeres` and `Total`, with 2,449 rows each. These are three slices of the same data: men, women and everyone together. So each municipality has three lines in the file for each year. If we added them all up, every resident would be counted twice: once in `Hombres` or `Mujeres` and once more in `Total`. For the population we take only `Total`.

**Question 2: which years, and how many different municipalities?**

```sql
SELECT count(DISTINCT periodo) AS n_years,
       min(periodo) AS first_year,
       max(periodo) AS last_year,
       count(DISTINCT municipio) AS n_municipios
FROM population_raw;
```

`count(DISTINCT column)` counts not rows but **different** values in a column. If the year 2026 appears 237 times in the table, `count(DISTINCT periodo)` counts it once. There is no `GROUP BY` here, so the whole table is one pile, and the answer will be one row.

![Fig. 4. The note with count(DISTINCT …), min and max (1); the answer: 31 years from 1996 to 2026 and 79 different municipio values (2).](../../images/ch03/03-04-04-years.png)

**31 years, from 1996 to 2026, and 79 different `municipio` values.**

We look at the headers of the answer columns. `n_years` and `n_municipios` have the `123` icon, and the numbers are aligned to the right: these are numbers, calculated by `count`. `first_year` and `last_year` have the `A-Z` icon, and `1996` and `2026` are aligned to the left: this is text. `min` and `max` returned a value of the same type as the column `periodo`, which is text.

`min` and `max` compare text character by character, from left to right, like words in a dictionary. Here this gives the right answer: all the years are written with exactly four digits, so comparing by characters matches comparing by number. If the text held dates like `28/10/2018`, the day would be compared first, and the answer would be wrong.

Asturias has 78 municipalities. Where does the 79th come from?

## Step 5. We look for the traps

### Trap 1: the total row

Each municipality has a five-digit code: `33001`, `33033`. We find the values whose first word is not five characters long. We need two functions:

- **`split_part(text, delimiter, n)`** cuts text at a delimiter and returns the piece with the given number [4];
- **`length(text)`** returns the number of characters in the text [4]. Spaces and punctuation count too.

```sql
SELECT municipio, count(*) AS n_rows
FROM population_raw
WHERE length(split_part(municipio, ' ', 1)) <> 5
GROUP BY municipio;
```

`WHERE` picks the rows for which the condition is true, and `<>` means "not equal to". How it works on one row:

- `split_part('33001 Allande', ' ', 1)` cuts the text at the space and takes the first piece: `33001`;
- `length('33001')` = 5. The condition "not equal to 5" is false, and the row does not pass.

![Fig. 5. Looking for codes that are not five characters long (1); one pile: 33 Asturias, 93 rows (2).](../../images/ch03/03-04-05-total-row.png)

**`33 Asturias`, 93 rows.** `33` is the code of the province, not of a municipality. This is the total for all of Asturias: 31 years, three lines per year. INE put it in the same table so that a person could see both the parts and the whole. For a database this is dangerous: if we added up the population of all the rows, the province would be in the sum twice, once as its 78 municipalities and once more as the total row. We do not take this row into the clean table. But we do not forget it either: at the end of the lesson it will become our check number.

### Trap 2: empty values

Are there rows without a number?

```sql
SELECT periodo, count(*) AS n_rows
FROM population_raw
WHERE total = ''
GROUP BY periodo;
```

`''`, two single quotes side by side, is an **empty string**, a string of zero characters. For the database an empty string and `NULL` are different things. `NULL` means "there is no value". An empty string means there is a value: it is text, it just has zero letters. Like a sheet of paper: `NULL` means there is no sheet at all, and `''` means there is a sheet, but it is blank. They are found in different ways: an empty string with the comparison `= ''`, and `NULL` with the special test `IS NULL`. An ordinary `=` does not work with `NULL`: a comparison with something unknown gives unknown, and the row does not pass.

![Fig. 6. Looking for an empty string in total (1); one pile: the year 1997, 237 rows (2).](../../images/ch03/03-04-06-empty-1997.png)

**The year 1997, 237 rows**, that is, all the rows for that year: 79 `municipio` values, three rows each. The reason lies in the history of the register itself. The INE series start in 1996, with figures for 1 May, and the first update under the new system was the revision as of 1 January 1998 [5]. There are no figures for 1 January 1997.

In the file it is written like this: `33001 Allande;Total;1997;""`. Two double quotes are an empty string. `COPY` in CSV format has a subtlety: an empty place without quotes is read by the server as `NULL`, and `""` as an empty string [1]. INE put in the quotes, so the table got an empty string. In meaning, though, this is "the value is unknown", and the clean table must have `NULL`.

For this there is the function **`NULLIF(a, b)`**. If `a` equals `b`, it returns `NULL`; otherwise it returns `a`. So:
- `NULLIF('', '')` → `NULL`;
- `NULLIF('1.476', '')` → `'1.476'`, unchanged.

### Trap 3: the point in numbers

In Spain, as in many European countries, a point separates thousands, and a comma separates the fractional part. In SQL it is the other way round: the point separates the fractional part, and `3.5` is three and a half.

We check what happens if we simply turn the text `'1.476'` into a number. Turning a value of one type into a value of another type is called **casting**. In SQL it is written like this [2]:

```sql
CAST(value AS type)
```

In PostgreSQL the same thing can be written more briefly: `value::type`. The `CAST` form comes from the SQL standard and works in any database, while `::` is an old PostgreSQL habit [2]. In the book we write `CAST`. It is useful to recognise `::`: it often appears in other people's code.

We check without a table. A `SELECT` note can work as a calculator: if we leave out `FROM`, the server simply works out what we wrote and returns one row. First, the first check:

```sql
SELECT CAST('1.476' AS integer) AS as_integer;
```

`integer` is a whole number.

![Fig. 7. Casting '1.476' to integer (1) and the server's refusal: error 22P02 (2).](../../images/ch03/03-04-07-cast-integer.png)

The server refused:

```text
SQL Error [22P02]: ERROR: invalid input syntax for type integer: "1.476"
  Position: 13
```

- **`22P02`** is the error code: the value is written in a way the server cannot read as a value of the required type.
- **"invalid input syntax for type integer"**: a whole number cannot contain a point.
- **`Position: 13`** is the number of the character in the note where the server stumbled. `SELECT CAST(` is 12 characters, and the thirteenth is the quote that starts `'1.476'`.

The server honestly says that it does not understand. This is a good error: it can be seen. To the left of the note DBeaver put a red triangle and underlined the text `'1.476'`: this is how the sheet marks a note that ended with an error. Now the second check:

```sql
SELECT CAST('1.476' AS numeric) AS as_numeric;
```

`numeric` is a number with a fractional part.

![Fig. 8. Casting '1.476' to numeric (1): the answer 1.476, without an error (2).](../../images/ch03/03-04-08-cast-numeric.png)

The answer is `1.476`, without any error: one point four seven six. The `123` icon, and the number aligned to the right: the server honestly made a number out of the text, only the wrong one. If we had loaded the table this way, Allande would have a population of one and a half, and the notes would go on working quietly. **There is an answer, there is no error, and the number is wrong. This is the most dangerous error in working with data.** So we do not guess the type; we decide it ourselves, after looking at the data.

The right way is to remove the points first, and then cast to a whole number. The function **`replace(text, from, to)`** removes them: it replaces every occurrence of one piece of text with another. We replace the point with an empty string:

```sql
SELECT replace('1.021.412', '.', '') AS no_dots,
       CAST(replace('1.021.412', '.', '') AS integer) AS as_integer;
```

![Fig. 9. replace and CAST (1); no_dots, text without points (2); as_integer, a whole number (3).](../../images/ch03/03-04-09-replace.png)

Both points in the number are removed. The two columns of the answer show the same number in two ways:

| Column | Icon | How it is shown | What it is |
|---|---|---|---|
| `no_dots` | `A-Z` | `1021412`, aligned to the left | text of seven characters |
| `as_integer` | `123` | `1,021,412`, aligned to the right | a whole number |

DBeaver put the commas in `1,021,412` to make the large number easier to read. The database stores the plain number 1021412. The comma here is only how the grid displays the number, as with all numbers in DBeaver's answers.

## Step 6. We cut the code from the name

The code is the first five characters, and the name is everything after the space, from the seventh character on. We need two functions:

- **`split_part(municipio, ' ', 1)`**: the first piece before the space, the code;
- **`substr(municipio, 7)`**: the part of the text from the 7th character to the end, the name. `substr` stands for *substring*.

Why not take the name with `split_part`? Names can contain spaces too: `33005 Belmonte de Miranda`. `split_part(…, ' ', 2)` would return only `Belmonte`. But `substr` from the seventh character takes everything to the end.

We check on the most awkward name, with a space and a comma:

```sql
SELECT split_part('33023 Franco, El', ' ', 1) AS ine_code,
       substr('33023 Franco, El', 7) AS name;
```

![Fig. 10. split_part and substr on one value (1): the code 33023 and the name Franco, El (2).](../../images/ch03/03-04-10-split.png)

`33023` and `Franco, El`: the code and the name have separated. Both columns have the `A-Z` icon: both functions cut text and return text.

INE writes the name like this: `Franco, El`, with the article after a comma. In the 112 calls table the same municipality is written as `Franco (El)`. One and the same place has different names in different sources, but the INE code is the same wherever it is used. This is why tables from different sources are more reliably linked by the code than by the name.

## Step 7. The clean table

We design the clean table the way a good database table should look: each column has its own type and its own rules.

```sql
CREATE TABLE population (
    ine_code     text    NOT NULL,
    municipality text    NOT NULL,
    year         integer NOT NULL,
    population   integer CHECK (population >= 0)
);
```

After a column's type we can write a rule, and the server will check it by itself at every row insert:
- **`NOT NULL`**: cannot be empty. The server will not let in a row without a value in this column.
- **`CHECK (condition)`**: the value must meet the condition. The server will not let in a row for which the condition is false.

| Column | Type | Rule | Why |
|---|---|---|---|
| `ine_code` | `text` | not empty | the INE code, for example `33033`. It is made of digits, but it is text: nobody calculates with it, and it may start with a zero (the codes of the municipalities of Álava start with `01`) |
| `municipality` | `text` | not empty | the name in INE's form |
| `year` | `integer` | not empty | the year: it is compared and calculated with |
| `population` | `integer` | not below zero | the number of residents cannot be negative. There is no `NOT NULL` here: there are no figures for 1997, and the value is honestly unknown |

`⌘↩`:

![Fig. 11. CREATE TABLE with rules (1); Updated Rows 0 (2); a DBeaver message about the new table (3).](../../images/ch03/03-04-11-create-clean.png)

`Updated Rows 0`: an empty table has been created. At the bottom right DBeaver showed the message **"Click to reload metadata for pajares. DDL statement(s) were executed"**. DDL (*Data Definition Language*) means commands that change the structure of the database, such as `CREATE TABLE`. DBeaver noticed that a new table has appeared in the database and offers to read the list of tables again. We can click the message or simply close it.

We move the data from the raw table to the clean one. This is one note in two parts: **`INSERT INTO … SELECT`**. `SELECT` takes the rows from the raw table and tidies them up on the way. `INSERT INTO` puts the result into the clean table. The columns go in pairs, in order: the first column of `SELECT` goes into the first column of the `INSERT INTO` list, the second into the second, and so on.

```sql
INSERT INTO population (ine_code, municipality, year, population)
SELECT split_part(municipio, ' ', 1),
       substr(municipio, 7),
       CAST(periodo AS integer),
       CAST(replace(NULLIF(total, ''), '.', '') AS integer)
FROM population_raw
WHERE sexo = 'Total'
  AND length(split_part(municipio, ' ', 1)) = 5;
```

What happens to the columns on the way:

| From the raw table | Conversion | Into the clean table |
|---|---|---|
| `33033 Lena` | `split_part(…, ' ', 1)` | `ine_code` = `33033` |
| `33033 Lena` | `substr(…, 7)` | `municipality` = `Lena` |
| `'2026'` | `CAST(… AS integer)` | `year` = 2026 |
| `'10.560'` | remove the point, cast to a whole number | `population` = 10560 |
| `''` (1997) | `NULLIF` gives `NULL`; `replace` and `CAST` of `NULL` also give `NULL` | `population` = `NULL` |

The functions are nested inside each other, and the server runs them from the inside out, like brackets in arithmetic: first `NULLIF`, then `replace`, then `CAST`.

Why do `replace` and `CAST` of `NULL` give `NULL`? In SQL almost any calculation with an unknown value gives an unknown result: if a part is unknown, so is the whole. Here this rule works for us: an unknown population stays unknown and does not turn into zero.

`WHERE` picks the rows before the move. The two conditions are joined by `AND`, and a row passes only if both are true: `sexo = 'Total'`, that is, without the split into men and women, and a code of five characters, that is, a real municipality, without the province total.

The server moves all the rows at once and checks each against the table's rules. If even one row breaks a rule, nothing is moved.

**Prediction.** How many rows will be moved? We have 78 municipalities and 31 years, and each "municipality and year" pair has one `Total` row. We will not multiply in our heads; we let the server do it as a calculator, with a note without `FROM`:

```sql
SELECT 78 * 31 AS expected_rows;
```

![Fig. 12. The calculator note (1): we expect 2,418 rows (2).](../../images/ch03/03-04-12-expected.png)

We expect 2,418 rows. Now we run the `INSERT`:

![Fig. 13. The INSERT … SELECT move (1); Updated Rows 2418 (2); a yellow DBeaver triangle by the note (3).](../../images/ch03/03-04-13-insert.png)

**`Updated Rows 2418`**: exactly as many rows were moved as we expected, and none broke the rules.

To the left of the `INSERT` DBeaver put a yellow triangle and underlined the name `population`. This remark comes not from the server but from the DBeaver editor: it checks notes against the list of tables it read before we created `population`. It does not affect how the notes run: the move went through. More on this at the end of step 8.

## Step 8. Checking against the source

The move went through without errors, but that does not yet mean it went through correctly. There is no data sheet with check numbers, so we check ourselves.

**First the table itself: how many rows, how many of them with a number, how many municipalities and years?**

```sql
SELECT count(*) AS n_rows,
       count(population) AS with_population,
       count(DISTINCT ine_code) AS n_municipalities,
       min(year) AS first_year,
       max(year) AS last_year
FROM population;
```

`count(*)` and `count(column)` count differently. `count(*)` counts all rows. `count(population)` counts only the rows where `population` has a value, that is, is not `NULL`. The difference between them is the number of rows where the value is unknown.

![Fig. 14. Checking the new table (1); the answer: 2,418 rows, 2,340 with a number, 78 municipalities, years 1996–2026 (2).](../../images/ch03/03-04-14-check.png)

**2,418 rows, 2,340 with a number, 78 municipalities, years 1996–2026.** The difference between 2,418 and 2,340 is the 78 rows for 1997, one per municipality.

The years are now shown as `1,996` and `2,026`, with the `123` icon and aligned to the right. This is the same comma for easier reading that DBeaver puts into any large number. For a year it looks odd, but the database stores just 1996. The main thing here is something else: the year has become a number. It can be compared and calculated with, while in the raw table it was text.

**The main check: does our sum match INE's own total?** We did not move the row `33 Asturias` into the clean table, but it is still in the raw table. This is a total that INE calculated itself, and it will be our check number. We add up the population of the 78 municipalities for 2026 with the function `sum`, which adds up the values of a column, and next to it we show the total row:

```sql
SELECT sum(population) AS sum_of_municipalities
FROM population
WHERE year = 2026;

SELECT total AS province_total
FROM population_raw
WHERE municipio = '33 Asturias'
  AND sexo = 'Total'
  AND periodo = '2026';
```

These are two notes. We run each one separately: put the cursor in it and press `⌘↩`.

![Fig. 15. The sum of the 78 municipalities for 2026 (1): 1,021,412 (2).](../../images/ch03/03-04-15-sum.png)

![Fig. 16. INE's total row for 2026 (1): the text 1.021.412 (2).](../../images/ch03/03-04-16-province.png)

The first note gave **1,021,412**: DBeaver showed `1,021,412`, a number with the `123` icon. The second gave `1.021.412`, text from the file with the `A-Z` icon. They are one and the same number: the sum of our 78 municipalities matches INE's total. So not a single municipality has been lost, none has been counted twice, and the points were removed correctly. The total row that was a trap has become a check.

**And one answer of substance: how many people live in Lena, the municipality where Puerto de Pajares lies?**

```sql
SELECT year, population
FROM population
WHERE municipality = 'Lena'
  AND year IN (1996, 2026)
ORDER BY year;
```

`IN (1996, 2026)` means "one of the values in the list": the year 1996 or the year 2026.

![Fig. 17. The population of Lena in 1996 and 2026 (1); the answer (2).](../../images/ch03/03-04-17-lena.png)

**14,323 people in 1996 and 10,560 in 2026.** In thirty years Lena has lost a large part of its population.

**Yellow triangles.** On the sheet, every note with the table `population` has a yellow triangle. We hover the mouse over it:

![Fig. 18. The yellow triangle (1) and the DBeaver hint "Table population not found" (2).](../../images/ch03/03-04-18-not-found.png)

**"Table population not found"**. But the server did find it: all the notes with `population` returned answers. This is a remark from the DBeaver editor, not the server. The editor checks notes against the list of tables it read before we created `population`, and has not refreshed it yet. It does not affect how the notes run.

**The table in the tree.** In **Connections** we expand **pajares → Databases → pajares → Schemas → public → Tables** (if the new tables do not show, we select **Tables** and press `F5`). A double click on `population` opens it in a separate tab:

![Fig. 19. The table population in the tree (1); its columns: the types and the Not Null rule (2).](../../images/ch03/03-04-19-table-editor.png)

The **Properties** tab shows the structure of the table that we set with the `CREATE TABLE` command: `ine_code` and `municipality` are `text`, `year` and `population` are `int4`. `int4` is another name for the same `integer`, a 4-byte whole number. In the **Not Null** column the mark `[v]` stands by three columns, and by `population` it is empty: as intended. In the tree, next to `population`, we can also see the raw table `population_raw`.

## We save the sheet

We save the sheet (`⌘S`). Then we right-click the sheet tab → **Rename File**, with the new name `03_04_population.sql`. This is the study script of the lesson: loading and cleaning the population table.

![Fig. 20. The sheet saved under the name 03_04_population (1).](../../images/ch03/03-04-20-saved.png)

## Applying it to any data

Every step of this lesson repeats with any table from someone else:

| Step | The question we ask ourselves | Tool |
|---|---|---|
| raw table | what is really in the file? | all columns `text`, `COPY` |
| inspection | which values, how many, which years? | `count`, `count(DISTINCT …)`, `min`, `max`, `GROUP BY` |
| total rows | are there rows of another kind: totals, subheadings? | `WHERE` with a condition on the form of the value |
| slices | is there a column that splits the same data into parts? | `GROUP BY` on it; take one slice |
| empty values | how is "no data" written? | `NULLIF` |
| number format | what separates thousands, what separates the fractional part? | `replace`, `CAST` |
| joined values | are there two values in one cell? | `split_part`, `substr` |
| check | what can we check against without a data sheet? | a total from the source itself: sum of the parts = total |

Other tables have other traps. In a bank export a date may be written as text in its own order. A ministry report may have rows saying "Total for the region". A statistics table may have a "no data" sign in place of a number. The way to find them is the same: text first, then inspection with totals, then conversion, then the check.

## Spot the error

The server ran everything without a single error. Let us find why the answer is not the right one.

**5.** We wanted the population of Allande in 2026. The answer is `1.476`.

```sql
SELECT CAST('1.476' AS numeric) AS people;
```

:::{dropdown} Answer
The dot in `1.476` is a thousands separator, but the server reads the dot as a decimal point: one and 476 thousandths. First we remove the dot, then we turn the text into a number: `CAST(replace('1.476', '.', '') AS integer)`, 1476.
:::

**6.** We wanted the population of all of Asturias in 2026 from the raw table. The answer is 2,042,824, twice the INE total.

```sql
SELECT sum(CAST(replace(total, '.', '') AS integer)) AS people
FROM population_raw
WHERE periodo = '2026' AND sexo = 'Total';
```

:::{dropdown} Answer
The province total row `33 Asturias` got into the sum: the municipalities were added up, and their own total was added on top. We leave it out:

```sql
SELECT sum(CAST(replace(total, '.', '') AS integer)) AS people
FROM population_raw
WHERE periodo = '2026' AND sexo = 'Total' AND municipio <> '33 Asturias';
```

1,021,412, exactly the INE total.
:::

**7.** A colleague loaded the file like this. `COPY` reported 7,348 rows, and he was glad not to have lost a single one.

```sql
COPY population_raw
FROM '/Users/<name>/projects/spatial-sql-lessons/data/ine_population_asturias.csv'
WITH (FORMAT csv, DELIMITER ';');
```

:::{dropdown} Answer
`HEADER true` is missing, and the header line `Municipios;Sexo;Periodo;Total` went into the table as an ordinary data row. Hence 7,348, not 7,347. All columns are text, so the server did not object. The table is emptied and loaded again with `HEADER true`.
:::

**8.** Question: "does the table have population for 1997?". The answer is 78 rows, and we decided it has it for every municipality.

```sql
SELECT count(*) FROM population WHERE year = 1997;
```

:::{dropdown} Answer
There are 78 rows, but in 1997 the number of inhabitants is empty for every municipality: INE publishes no data for that year. `count(*)` counts rows, and `count(population)`, rows with a number:

```sql
SELECT count(*) AS n_rows, count(population) AS with_number
FROM population
WHERE year = 1997;
```

78 rows and 0 with a number.
:::

## Practice

We ask the questions of the clean table `population`.

**9.** Which three municipalities were the largest in 2026, and how many inhabitants did they have?

:::{dropdown} Answer
```sql
SELECT municipality, population
FROM population
WHERE year = 2026
ORDER BY population DESC
LIMIT 3;
```

Gijón, 272,039; Oviedo, 225,774; Avilés, 76,111.
:::

**10.** Which municipality was the smallest in 2026?

:::{dropdown} Answer
```sql
SELECT municipality, population
FROM population
WHERE year = 2026
ORDER BY population
LIMIT 1;
```

Pesoz, with 133 inhabitants.
:::

**11.** How many municipalities had fewer than 1,000 inhabitants in 2026?

:::{dropdown} Answer
```sql
SELECT count(*) FROM population WHERE year = 2026 AND population < 1000;
```

18 municipalities.
:::

**12.** How many inhabitants did Lena have in 2016 and in 2026?

:::{dropdown} Answer
```sql
SELECT year, population
FROM population
WHERE municipality = 'Lena' AND year IN (2016, 2026)
ORDER BY year;
```

2016, 11,430; 2026, 10,560.
:::

**13.** How many inhabitants did the whole of Asturias have in 1996 and in 2026? We add up the municipalities.

:::{dropdown} Answer
```sql
SELECT year, sum(population) AS people
FROM population
WHERE year IN (1996, 2026)
GROUP BY year
ORDER BY year;
```

1996, 1,087,885; 2026, 1,021,412.
:::

**14.** For which years does the table have data, and how many years are there?

:::{dropdown} Answer
```sql
SELECT min(year), max(year), count(DISTINCT year) FROM population;
```

From 1996 to 2026, 31 years (1997 is in the table, but without numbers).
:::

**15.** How many rows does the clean table have, and how many of them have a number of inhabitants?

:::{dropdown} Answer
```sql
SELECT count(*) AS n_rows, count(population) AS with_number FROM population;
```

2,418 rows, 2,340 with a number: the 78 rows of 1997 are empty.
:::

**16.** What does `substr('33033 Lena', 7)` return, and why not 6?

:::{dropdown} Answer
`Lena`. `substr(text, 7)` takes the text from the seventh character on: the code takes five characters, the sixth is a space and the name starts at the seventh.
:::

## Explain it in your own words

**17.** Why does the raw table of someone else's file have only text columns?

:::{dropdown} Answer
Until we have looked at the file, we do not know what is really in it. Text accepts any value: a thousands dot, an empty cell, a total row. If we declare a number from the start, the load stops at the first odd value. We choose the types later, once we know the data.
:::

**18.** How do we check the clean table when there is no data sheet?

:::{dropdown} Answer
We look for a control number in the source itself. In the INE table it is the province total row: the sum of the municipalities in the clean table must match it, year by year. We also check the number of rows: 78 municipalities × 31 years = 2,418.
:::

## What we understood

A published table is made for people, and before asking it questions we must turn it into a table for a database. First we load the file as it is into a raw table of text columns: this way nothing is guessed and nothing is lost. `COPY … FROM '…' WITH (FORMAT csv, DELIMITER ';', HEADER true)` asks the server to read the file itself. The path is written from the server's point of view, and a superuser has the right to do this. We inspect an unfamiliar table with totals and look for traps: total rows, slices of the same data, an empty string instead of `NULL`, numbers in a foreign format, two values in one cell. `NULLIF` turns an empty string into `NULL`. We change the type with `CAST(value AS type)`, and in PostgreSQL also with `value::type`. `CAST('1.476' AS numeric)` gives `1.476` without an error, so we first remove the thousands points with `replace`. We cut text with `split_part` (a piece by a delimiter) and `substr` (the part from a given character). We build the clean table with the `NOT NULL` and `CHECK` rules through `INSERT INTO … SELECT` and check it against the total that the source itself gave. The `A-Z` or `123` icon in a DBeaver column header tells us at once whether we are looking at text or a number.

## Programmer's tricks

We never edit the original file or the raw table. If we find an error in the clean table, we empty it and build it again from the raw one, rather than patching it by hand. In companies such an intermediate table is often called a *staging table*. The term is worth knowing: it appears in job descriptions and in interviews.

A good error is one we can see. `CAST('1.476' AS integer)` with an error is better than `CAST('1.476' AS numeric)` without one. When we load someone else's numbers, we cast them to the strictest suitable type: the error will show what we did not notice.

We store a code as text, even if it is all digits: a postcode, an INE code, a phone number. Nobody calculates with it, and a leading zero would disappear from a number.

We look for total rows and slices before adding anything up. The best question to ask an unfamiliar table is: "if I add up everything, will I count anything twice?"

If the source gives a total, that is a gift: the sum of our rows must match it. If it does not, we look for the error on our side.

## Worth knowing

The CSV format seems simple and uniform, but it has no strict standard. In 2005 RFC 4180 was published, describing the most common variant. The document itself says that there is no formal specification of CSV and that files are interpreted in different ways [3]. So the delimiter may be a comma, a semicolon or a tab, quotes are used in different ways, and the start of a file sometimes holds an invisible encoding mark. The INE file has such a mark: before the word `Municipios` there is a character that does not show in an editor. It did not bother us, because `HEADER true` skips the whole first line. So before loading any CSV, we look at its first lines and give the delimiter explicitly.

## Possible errors

**`could not open file "…" for reading: No such file or directory`, code `58P01`.** Wrong path: a typo, the wrong file name, or the `~` sign instead of `/Users/<name>`. We copy the path with **Copy … as Pathname**. The server also hints that `COPY FROM` reads the file on the server side.

**`could not open file "…" for reading: Permission denied`, code `42501`.** The server cannot open the file: on Windows and Linux it runs under a service account, and the user's folders are closed to it. We put the file in `C:\Users\Public` (Windows) or `/tmp` (Linux), or load it with the **Import Data** wizard.

**`missing data for column "sexo"`, code `22P04`.** `DELIMITER` is missing or wrong. Without it the server expects a comma for CSV, sees one long value in the line, and the other columns do not get enough data. We write `DELIMITER ';'`.

**`must be superuser or have privileges of the pg_read_server_files role to COPY from a file`.** The user has no right to read server files. On our own Mac with Postgres\.app this does not happen. On a work server, files are loaded from the client side, for example with the **Import Data** wizard in DBeaver.

**`invalid input syntax for type integer: "1.476"`, code `22P02`.** A number is being cast to a whole number without removing the point. First `replace(…, '.', '')`.

**`relation "population_raw" already exists`, code `42P07`.** The `CREATE TABLE` command was run a second time, and the table already exists. Nothing is broken: the table is in place, and there is no need to run this command again. If we need to create the table again, we first drop it with the command `DROP TABLE population_raw;`. It drops the whole table, with its structure and rows, and cannot be undone, so we check the table name twice.

**A yellow triangle and "Table population not found", although the table exists.** This is a remark from the DBeaver editor, not the server: the editor does not yet know about the new table. The notes still run.

**The clean table has 2,449, 7,254 or 7,347 rows instead of 2,418.** 2,449: we forgot the condition on the five-character code, and the province total got into the table. 7,254: we forgot the condition `sexo = 'Total'`. 7,347: we forgot both conditions. We empty the table with the command `TRUNCATE population;`: it deletes all the rows but keeps the table itself, with its columns and rules. Then we move the data again. Before `TRUNCATE` we check the table name.

**The raw table has 14,694 rows instead of 7,347.** `COPY` was run twice. We empty it, `TRUNCATE population_raw;`, and load once.

**The sum for a year does not match the province total.** Either the row `33 Asturias` got into the sum, or some rows were lost. We check `count(DISTINCT ine_code)` for that year: it should be 78.

## Three questions

**19. Why does the raw table have only text columns?**

:::{dropdown} Answer
To load the file as it is, guessing nothing. Text accepts any value and changes nothing. With a whole-number type the load would stop at the first `1.476`, and with a fractional type it would silently turn it into one point four seven six.
:::

**20. Why is the row `33 Asturias` dangerous, and how did we use it?**

:::{dropdown} Answer
It is the total for the whole province, standing among the municipalities. If we added up all the rows, the population of Asturias would be counted twice. We did not take it into the clean table; we used it as a check number: the sum of the 78 municipalities for 2026 matched it.
:::

**21. Why do we cut the municipality name with `substr(municipio, 7)` and not with `split_part(municipio, ' ', 2)`?**

:::{dropdown} Answer
Names can contain spaces, for example `Belmonte de Miranda`. `split_part(…, ' ', 2)` would return only `Belmonte`, while `substr` from the seventh character takes everything to the end of the text.
:::

## Exercise

**22.** The raw table has three rows for each municipality and year: `Hombres`, `Mujeres` and `Total`. Check for Lena in 2026 that men and women together give `Total`. Write a note that shows all three numbers already as whole numbers.

:::{dropdown} Answer
The note:

```sql
SELECT sexo,
       CAST(replace(total, '.', '') AS integer) AS people
FROM population_raw
WHERE municipio = '33033 Lena'
  AND periodo = '2026'
ORDER BY sexo;
```

The server answers: `Hombres` 5,096, `Mujeres` 5,464, `Total` 10,560. The server as a calculator, with a note without `FROM`, helps to add the two numbers: `SELECT 5096 + 5464;` gives 10560. The parts together make the whole: the slices match the total.
:::

## Sources

1. PostgreSQL 18 Documentation, COPY: the server reads the file itself; the path is from the server's point of view; the right belongs to a superuser or the `pg_read_server_files` role; on input `HEADER` skips the first line; the default CSV delimiter is a comma; in CSV, `NULL` is an unquoted empty place and `""` is an empty string; the reply `COPY count` – https://www.postgresql.org/docs/18/sql-copy.html (checked 16.12.2026).
2. PostgreSQL 18 Documentation, 4.2.9. Type Casts: `CAST ( expression AS type )` from the SQL standard and `expression::type` as a PostgreSQL habit – https://www.postgresql.org/docs/18/sql-expressions.html (checked 16.12.2026).
3. RFC 4180, Common Format and MIME Type for Comma-Separated Values (CSV) Files, October 2005: there is no formal specification of CSV – https://www.rfc-editor.org/rfc/rfc4180 (checked 16.12.2026).
4. PostgreSQL 18 Documentation, 9.4. String Functions and Operators: `split_part`, `substr`, `replace`, `length` – https://www.postgresql.org/docs/18/functions-string.html (checked 16.12.2026).
5. INE, "¿Sabías que...?" on the Cifras oficiales de población series: the series start in 1996, with figures as of 1 May; the first update under the new system was the revision as of 1 January 1998 – https://www.ine.es/uc/fmEOECZQ (checked 16.12.2026).
6. INE, "Asturias: Población por municipios y sexo" (table 2886), Cifras oficiales de población de los municipios españoles: Revisión del Padrón Municipal – https://www.ine.es/jaxiT3/Tabla.htm?t=2886 (checked 16.12.2026). Licence CC BY 4.0; attribution for processed data: «Elaboración propia con datos extraídos del sitio web del INE: www.ine.es» – https://www.ine.es/dyngs/AYU/es/index.htm?cid=125 (checked 16.12.2026).
7. EDB, "Installation command line options": without `--serviceaccount`, the server service on Windows runs under the NetworkService account – https://www.enterprisedb.com/docs/epas/latest/installing/windows/installing_advanced_server_with_the_interactive_installer/invoking_the_graphical_installer_from_the_command_line/reference_command_line_options ; PostgreSQL 18 Documentation, 18.1. The PostgreSQL User Account: the server is run under a separate user, usually `postgres` – https://www.postgresql.org/docs/18/postgres-user.html (checked 17.12.2026).
