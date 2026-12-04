---
title: "Lesson 1.3. Our first database and the way we work"
---

How do we create the database of our project, and how do we keep each lesson so that it can be repeated?

## Where we left off

A PostgreSQL server with PostGIS is running on the computer. We can talk to it. In Terminal, after the prompt `%`, we type `psql -d postgres` and get into `psql`: the prompt becomes `postgres=#`. Here we write SQL, which ends with `;`, and commands of `psql` itself, which start with `\` and need no `;`. `\q` takes us back to Terminal.

We do not have our own database yet. We went into the database `postgres`, which every server has.

## What we will do

Two things.

First, we create the database of our project, `spatial_sql`. In it will live the towers, spans and sections of the 400 kV line at Puerto de Pajares, and everything we add to them.

Second, we agree on the way of working that we will keep to for the whole book. Each lesson is a file with code. We write it in VS Code, save it and run it with one command. In a month these files will be our own reference book, and in a year we will be able to use them to rebuild the whole database on another computer.

First we do everything by hand, one command at a time, to see every answer of the server. Then we drop the database and build it again with a single file.

## Data for this lesson

There are no data in this lesson: we create an empty database.

The server's answers in the lesson were obtained on our Mac (PostgreSQL 18.7, Postgres\.app 2.9.7). To show what a freshly installed server looks like, we set up a second, temporary server on the same Mac, with nothing on it yet, and removed it after the lesson.

## Step 1. A folder for the lessons

Throughout the book we will keep the files with code in one folder, with a folder for each chapter inside it, and a file for each lesson in that.

```text
spatial-sql-lessons/
└── ch01/
    └── 01_03_first_database.sql
```

We always build the file name the same way: chapter number, lesson number, what the lesson is about. Lower-case letters, an underscore instead of spaces, Latin letters only. Names like these read the same on any computer and line up in order by themselves.

We keep our folder in `~/projects`. We create it in Terminal. The three commands can be copied at once:

```bash
mkdir -p ~/projects/spatial-sql-lessons/ch01
cd ~/projects/spatial-sql-lessons
pwd
```

Answer:

```text
/Users/admin/projects/spatial-sql-lessons
```

- `mkdir -p ~/projects/spatial-sql-lessons/ch01` – create the folder `ch01` together with all the folders on the way to it, if they do not exist yet. `mkdir` – make directory, "create a folder"; `-p` – "create the intermediate ones too, and do not complain if they already exist".
- `~` – our home folder. On our Mac it is `/Users/admin`; yours has your own name.
- `cd ~/projects/spatial-sql-lessons` – go into this folder. `cd` – change directory.
- `pwd` – show which folder we are in. `pwd` – print working directory.

From this lesson on, we type all the run commands while standing in the folder `spatial-sql-lessons`. If we are not sure where we are, we ask:

```bash
pwd
```

On Windows, in PowerShell, the commands are the same:

```powershell
mkdir ~/projects/spatial-sql-lessons/ch01
cd ~/projects/spatial-sql-lessons
pwd
```

## Step 2. The folder in VS Code

We open VS Code and, in it, this folder: the menu **File** → **Open Folder…**, choose `spatial-sql-lessons`, **Open**. Its contents appear on the left: for now only the folder `ch01`.

We open Terminal inside VS Code: **View** → **Terminal**. It is already in the folder `spatial-sql-lessons`. We check in this Terminal:

```bash
pwd
```

Answer:

```text
/Users/admin/projects/spatial-sql-lessons
```

Now we have one window: files at the top, Terminal at the bottom.

## Step 3. Which databases already exist

We go into `psql`. In Terminal:

```bash
psql -d postgres
```

And in `psql` we ask for the list of databases:

```sql
\l
```

`\l` – list, "the list of databases". This is a `psql` command, without `;`. On a freshly installed server the answer is:

```text
                                                  List of databases
   Name    | Owner | Encoding | Locale Provider |   Collate   |    Ctype    | Locale | ICU Rules | Access privileges 
-----------+-------+----------+-----------------+-------------+-------------+--------+-----------+-------------------
 postgres  | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | 
 template0 | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | =c/admin         +
           |       |          |                 |             |             |        |           | admin=CTc/admin
 template1 | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | =c/admin         +
           |       |          |                 |             |             |        |           | admin=CTc/admin
(3 rows)
```

The table is wide, but for now we need the first two columns.

- `Name` – the name of the database.
- `Owner` – the owner, the user who created it and may do anything with it. Ours is `admin`.

Every server has three databases from the very start:

- `postgres` – a database for maintenance work, which we can go into when we do not have our own yet. This is what we did.
- `template0` and `template1` – templates. When we create a new database, the server makes it as a copy of `template1`. Nobody puts their own data in the templates.

At its first start Postgres\.app creates one more database – with the same name as the Mac user. So your list may have one row more. A server that has been running for a long time may have many databases.

The other columns say in which encoding the text is stored (`UTF8` – any alphabet) and by which rules letters are sorted. There is nothing to change in them for now.

## Step 4. We create the database

```sql
CREATE DATABASE spatial_sql;
```

- `CREATE` – "create".
- `DATABASE` – "a database".
- `spatial_sql` – its name.
- `;` – the end of the command.

Answer:

```text
CREATE DATABASE
```

The server answers with the name of the command it has run: this means everything worked. This is a data definition command: it changes the structure of the server, which now has one more database.

About the name. The server turns names into lower case. If we write `CREATE DATABASE Spatial_Test;`, the database will be called `spatial_test`. So we write names in lower case from the start, join words with an underscore, and use no spaces, hyphens or Cyrillic letters.

## Step 5. We check

```sql
\l
```

Answer:

```text
                                                   List of databases
    Name     | Owner | Encoding | Locale Provider |   Collate   |    Ctype    | Locale | ICU Rules | Access privileges 
-------------+-------+----------+-----------------+-------------+-------------+--------+-----------+-------------------
 postgres    | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | 
 spatial_sql | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | 
 template0   | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | =c/admin         +
             |       |          |                 |             |             |        |           | admin=CTc/admin
 template1   | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | =c/admin         +
             |       |          |                 |             |             |        |           | admin=CTc/admin
(4 rows)
```

There are now four rows, and `spatial_sql` is in place. The owner is `admin`: we created it.

## Step 6. We go into the new database

We are still in `postgres`: the prompt shows it. We move:

```sql
\c spatial_sql
```

On screen:

```text
You are now connected to database "spatial_sql" as user "admin".
spatial_sql=#
```

- `\c` – connect. This is a `psql` command: it closes the connection to one database and opens one to another, without leaving `psql`.
- `spatial_sql` – which database to connect to.

`psql` answered where and as which user we are connected, and the prompt changed to `spatial_sql=#`. We also ask the server:

```sql
SELECT current_database();
```

Answer:

```text
 current_database 
------------------
 spatial_sql
(1 row)
```

`current_database()` is a function that returns the name of the database we are working in now. The brackets are empty: it needs nothing.

The prompt and this answer say the same thing in different words. We always see the prompt, so we look at it before every command: everything we create from now on goes into the database whose name stands in the prompt.

## Step 7. We drop the database

Now we remove the database in order to build it again – this time with a file. At the same time we learn to drop a database: we will need this every time a database has to be rebuilt from scratch.

First we try to drop the database we are in:

```sql
DROP DATABASE spatial_sql;
```

Answer:

```text
ERROR:  cannot drop the currently open database
```

The server refused: we cannot drop the database we are connected to now. This makes sense – we cannot saw off the branch we are sitting on. We move to `postgres`:

```sql
\c postgres
```

Answer:

```text
You are now connected to database "postgres" as user "admin".
```

The prompt is `postgres=#` again. We drop it:

```sql
DROP DATABASE spatial_sql;
```

Answer:

```text
DROP DATABASE
```

- `DROP` – "remove".
- `DATABASE spatial_sql` – which database.

`DROP DATABASE` removes the whole database, with all its tables and data, at once and without asking "are you sure?". The server has no recycle bin. So before `DROP` we always check which database we are in and what we are dropping. Right now it is safe: the database is empty, and in a minute we will build it again.

We leave `psql`:

```sql
\q
```

## Step 8. The same path – with a file

In VS Code, in the folder `ch01`, we create a new file: right-click on `ch01` → **New File…**, name `01_03_first_database.sql`. The ending `.sql` tells VS Code that this is SQL code, and it will colour the words.

We write in the file:

```sql
-- Lesson 1.3. Our first database

-- Stop at the first error
\set ON_ERROR_STOP on

-- Databases on the server before we start
\l

-- Create the database of our project
CREATE DATABASE spatial_sql;

-- The new database is in the list
\l

-- Move into the new database and ask the server where we are
\c spatial_sql
SELECT current_database();
```

We go through what is new.

- `--` – a comment: the server skips everything from `--` to the end of the line. We write comments for ourselves and for a colleague: what the next command does and why. By the rules of the book they are in English, like the code itself.
- `\set ON_ERROR_STOP on` – a `psql` command: "if any command in the file ends with an error, do not go on". Without it `psql` would print the error and go on to run the next lines as if nothing had happened. In a file where each command relies on the one before, this is dangerous.
- The rest we have already typed by hand in steps 3–6, in the same order.

We save: Cmd + S on Mac, Ctrl + S on Windows and Linux. The white dot next to the file name on the tab disappears.

Important: saving a file does not mean running it. While the file sits on the disk, the server knows nothing about it. Running it is a separate step.

## Step 9. We run the file

In the Terminal at the bottom of VS Code, standing in the folder `spatial-sql-lessons`:

```bash
psql -d postgres -f ch01/01_03_first_database.sql
```

- `psql -d postgres` – connect to the database `postgres`, as before. We start from it because `spatial_sql` does not exist yet.
- `-f ch01/01_03_first_database.sql` – do not wait for commands from the keyboard; run all the commands from this file in order and exit. `-f` – file. The path to the file starts from the folder we are standing in.

On Windows:

```powershell
psql -U postgres -d postgres -f ch01/01_03_first_database.sql
```

On Linux:

```bash
sudo -u postgres psql -d postgres -f ch01/01_03_first_database.sql
```

Answer on Mac:

```text
                                                  List of databases
   Name    | Owner | Encoding | Locale Provider |   Collate   |    Ctype    | Locale | ICU Rules | Access privileges 
-----------+-------+----------+-----------------+-------------+-------------+--------+-----------+-------------------
 postgres  | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | 
 template0 | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | =c/admin         +
           |       |          |                 |             |             |        |           | admin=CTc/admin
 template1 | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | =c/admin         +
           |       |          |                 |             |             |        |           | admin=CTc/admin
(3 rows)

CREATE DATABASE
                                                   List of databases
    Name     | Owner | Encoding | Locale Provider |   Collate   |    Ctype    | Locale | ICU Rules | Access privileges 
-------------+-------+----------+-----------------+-------------+-------------+--------+-----------+-------------------
 postgres    | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | 
 spatial_sql | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | 
 template0   | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | =c/admin         +
             |       |          |                 |             |             |        |           | admin=CTc/admin
 template1   | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | =c/admin         +
             |       |          |                 |             |             |        |           | admin=CTc/admin
(4 rows)

You are now connected to database "spatial_sql" as user "admin".
 current_database 
------------------
 spatial_sql
(1 row)

```

These are exactly the answers we got by hand in steps 3–6, only one after another. After the last command `psql` closed by itself, and we are back in Terminal, at `%`.

## Step 10. We run it a second time

What happens if we run the same file again?

```bash
psql -d postgres -f ch01/01_03_first_database.sql
```

The first `\l` prints the list with `spatial_sql`, and then:

```text
psql:ch01/01_03_first_database.sql:10: ERROR:  database "spatial_sql" already exists
```

We read this message part by part.

- `psql:ch01/01_03_first_database.sql:10:` – in which file and on which line. `psql` counts all the lines of the file, including blank lines and comments, in the same way as VS Code numbers them on the left. Line 10 is `CREATE DATABASE spatial_sql;`.
- `ERROR:  database "spatial_sql" already exists` – a database with this name already exists; a second one with the same name cannot be created.

Thanks to `ON_ERROR_STOP`, `psql` stopped after the error: the second `\l`, `\c` and `SELECT` were not run. Nothing is damaged: the database created the first time is in place.

This is how it should be: this file creates the database once. If we need to build the database again, we first drop it from the database `postgres`. In Terminal we go into `psql`:

```bash
psql -d postgres
```

In `psql` we drop the database and leave:

```sql
DROP DATABASE spatial_sql;
\q
```

Then we run the file again in Terminal:

```bash
psql -d postgres -f ch01/01_03_first_database.sql
```

## The way we work in every lesson

From this lesson on, every lesson goes the same way.

1. In the chapter folder – a new file `NN_MM_topic.sql`.
2. We write the commands of the lesson into it in order, with a `--` comment above each: what it does.
3. We save: Cmd + S.
4. In Terminal, standing in `spatial-sql-lessons`, we run: `psql -d … -f chNN/NN_MM_….sql`.
5. We compare each answer of the server with the lesson. If it does not match, we look for the cause before going further.
6. Short tries – one command at a time in `psql`, by hand. Everything that must stay goes into the file.

## Worth knowing

Why are there two templates? `template1` is the one from which the server copies every new database. If we put something in it, for example enable an extension in it, it will end up in all the databases created after that. `template0` is the spare, clean model: it is never changed, and from it we can create a completely empty database even if somebody has spoilt `template1`. The PostgreSQL documentation gives exactly this advice: change nothing in `template0`.

## Programmer's tricks

- **One file – one lesson – one result.** If a lesson can be rebuilt by running its file, an error in the middle of the lesson is no longer frightening: we drop the database, correct the file and run it again.
- **`\set ON_ERROR_STOP on` at the start of every file.** Without it an error on the third line will not stop the tenth, and we will have to sort through a mess of consequences.
- **The line number in the error.** `psql` writes `file:line:` before each error from a file. In VS Code the line numbers are to the left of the text: we find the right one and look at it and at the line above.
- **In a file, `;` after every SQL command.** If we forget it, the server will glue this command to the next one.
- **First we look at the prompt, then we write `DROP`.**

## New terms

| Term | What it is |
|---|---|
| home folder | the user's folder; in Terminal its short name is `~` |
| working directory | the folder we are standing in now in Terminal; `pwd` shows it |
| path | the address of a file or a folder: `ch01/01_03_first_database.sql` |
| owner | the user who created the database and may do anything with it |
| template | a database the server copies to make a new one; `template1` and `template0` |
| comment | text for a person; in SQL it starts with `--` |
| SQL file, script | a file with SQL and `psql` commands that are run in order |

## Possible errors

All the cases were obtained on our Mac.

**The database already exists.** We ran the lesson file a second time. Answer:

```text
psql:ch01/01_03_first_database.sql:10: ERROR:  database "spatial_sql" already exists
```

The file has already been run, and the database exists. If we need to build it again, we drop it from the database `postgres` and run the file again – as in step 10.

**We drop the database we are in.** We typed `DROP DATABASE spatial_sql;` while connected to `spatial_sql` itself. Answer:

```text
ERROR:  cannot drop the currently open database
```

First we move to another database:

```sql
\c postgres
```

Then we drop it:

```sql
DROP DATABASE spatial_sql;
```

**A typo in the database name.** We typed in `psql`:

```sql
\c spatial_sq
```

Answer:

```text
\connect: connection to server on socket "/tmp/.s.PGSQL.5432" failed: FATAL:  database "spatial_sq" does not exist
```

`\connect` is the full name of the command `\c`. The server answered that there is no such database. We stayed in the database we were in. We look at what the database is really called:

```sql
\l
```

**File not found.** We ran it from another folder:

```bash
psql -d postgres -f ch01/01_03_first_database.sql
```

Answer:

```text
psql: error: ch01/01_03_first_database.sql: No such file or directory
```

The path `ch01/…` starts from the folder we are standing in. We check where we are:

```bash
pwd
```

We go into the lessons folder and run it again:

```bash
cd ~/projects/spatial-sql-lessons
psql -d postgres -f ch01/01_03_first_database.sql
```

**We forgot `;` between two commands.** If we write in a file

```sql
SELECT 1
SELECT 2;
```

and run it (ours was called `ch01/two_queries.sql`), the server receives one command, `SELECT 1 SELECT 2`, and answers:

```text
psql:ch01/two_queries.sql:2: ERROR:  syntax error at or near "2"
LINE 2: SELECT 2;
               ^
```

The error is shown on the second line, but the cause is at the end of the first: a `;` is missing there. This rule is worth remembering: we look for the cause on the line above the one the arrow `^` points to.

**We changed the file, but the answer is the same.** The file is not saved: there is a white dot next to its name on the tab. We save it (Cmd + S) and run it again. The server runs what is on the disk, not what we see in the window.

## What we can do now

- Create the project database and drop it: `CREATE DATABASE`, `DROP DATABASE` – remembering that dropping cannot be undone.
- See the list of databases (`\l`) and move from one to another (`\c`) without leaving `psql`.
- Write a lesson in a `.sql` file and run it with one command, `psql -f`.
- Read an error from a file: `file:line:` and the text.

The server has the database `spatial_sql` – empty. The file `ch01/01_03_first_database.sql` creates it. Everything else will live in it: towers, spans, sections and, at the end, the record sheet of each span.

## With your own data

Your own project needs its own database. Do the same with it:

- the database name – short, about the project, in lower case, with underscores: `wells_survey`, `forest_plots`;
- the folder for the files – `my-project-lessons/ch01/` or whatever suits you, but by the same rule: chapter – folder, lesson – file;
- the file `01_03_create_database.sql` – the same as in step 8, only with your database name.

Check: after the file runs, `\l` shows your database, and the last answer is `current_database` with its name.

## Three questions to think about

**1. Why do we run the lesson file connected to the database `postgres` and not to `spatial_sql`?**

:::{dropdown} Answer
Because this file is what creates `spatial_sql`. Until it has run, there is no such database, and we cannot connect to it. But `postgres` is always there on every server. From it we create the new database and then move into it with the `\c` command.
:::

**2. What would change if we removed the line `\set ON_ERROR_STOP on` from the file and ran it a second time?**

:::{dropdown} Answer
`CREATE DATABASE` would still end with the error "database already exists", but `psql` would not stop: it would run the second `\l`, move into `spatial_sql` and answer the `SELECT`. At the end we would see a normal answer and could miss the error above it. With `ON_ERROR_STOP` the error is the last thing we see, and it is hard to miss.
:::

**3. You corrected the file in VS Code and ran it, but the server's answer did not change. What could be the reason?**

:::{dropdown} Answer
Most likely the file is not saved: `psql` reads the file from the disk, not from the VS Code window. We save with Cmd + S and run it again. The second possible reason is that we ran a different file or ran it from a different folder; `pwd` and the path in the command check this.
:::

## Three exercises

**1. Write the file `ch01/01_03_exercise.sql`, which creates the database `lesson_test`, connects to it, checks the database name, goes back to `postgres`, drops `lesson_test` and shows the list of databases. Run it twice in a row. Why does the second run not end with an error, unlike the lesson file?**

:::{dropdown} Answer

```sql
-- Lesson 1.3, exercise 1: create a test database, check it, remove it
\set ON_ERROR_STOP on
CREATE DATABASE lesson_test;
\c lesson_test
SELECT current_database();
\c postgres
DROP DATABASE lesson_test;
\l
```

We run it in Terminal:

```bash
psql -d postgres -f ch01/01_03_exercise.sql
```

Answer:

```text
CREATE DATABASE
You are now connected to database "lesson_test" as user "admin".
 current_database 
------------------
 lesson_test
(1 row)

You are now connected to database "postgres" as user "admin".
DROP DATABASE
```

After that `\l` shows the list without `lesson_test`. The second run looks the same: the file cleans up after itself what it created, so by the start of the next run the database `lesson_test` no longer exists.
:::

**2. How can we find out the PostgreSQL version in two ways – from Terminal and from `psql`? How do these two answers differ in meaning?**

:::{dropdown} Answer
In Terminal:

```bash
psql --version
```

This is the version of the client, the program `psql`. In `psql`:

```sql
SELECT version();
```

This is the version of the server: the server runs the query. On our Mac both are 18.7, but the client and the server are different programs, and their versions may not match.
:::

**3. Now we have the database `spatial_sql`. Which levels of the address "server → database → schema → table → row and column" already exist in it, and which do not yet?**

:::{dropdown} Answer
There is the server (our computer, port 5432), the database `spatial_sql` and the schema `public`: it appears in every new database by itself. There are no tables yet, and so no rows or columns. We will create the first table, `towers`, when we describe the towers.
:::

## Sources

1. PostgreSQL 18 Documentation, "CREATE DATABASE": https://www.postgresql.org/docs/18/sql-createdatabase.html
2. PostgreSQL 18 Documentation, "DROP DATABASE": https://www.postgresql.org/docs/18/sql-dropdatabase.html
3. PostgreSQL 18 Documentation, "Template Databases": https://www.postgresql.org/docs/18/manage-ag-templatedbs.html
4. PostgreSQL 18 Documentation, "psql" (`\l`, `\c`, `\set`, `ON_ERROR_STOP`, `-f`): https://www.postgresql.org/docs/18/app-psql.html
5. Postgres\.app, "Installing and Uninstalling": https://postgresapp.com/documentation/install.html
6. PostgreSQL 18 Documentation, "Identifiers and Key Words" (names are turned into lower case): https://www.postgresql.org/docs/18/sql-syntax-lexical.html

Pages checked 02.12.2026. The server's answers were obtained on PostgreSQL 18.7 (Postgres\.app 2.9.7), macOS 26.7.1.
