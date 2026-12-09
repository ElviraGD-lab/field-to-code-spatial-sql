---
title: "Lesson 1.2. Our workplace"
site:
  hide_footer_links: true
---

What do we install on the computer to work with a database the way companies do?

In the last lesson we worked out how a database is built: a server stores the data, and we ask it questions through a client program. Today we put all of this together on our own computer. This is a practical lesson: we install the programs, set them up and run our first commands. Every step is spelt out: where to click, what opens, what we should get.

By the end of the lesson we will have four things:

1. **A PostgreSQL server with the PostGIS extension.** It stores the data and answers questions. PostGIS teaches it to understand points, lines and polygons.
2. **DBeaver** – the program in which we write SQL commands and see the server's answers.
3. **The project database `pajares`** with PostGIS enabled. In the coming lessons all our data will go into it.
4. **A working folder with our first `.sql` file** – a record of commands that we can run again at any moment.

The lesson goes in five stages. Each ends with a check: if the screen shows the same as the check, the stage is done and we can go on.

| Stage | What we do | Why |
|---|---|---|
| 1 | install the PostgreSQL server with PostGIS | without a server there is no database |
| 2 | install and set up DBeaver | we talk to the server through it |
| 3 | connect DBeaver to the server | the client must know where the server is and who is asking |
| 4 | create the database `pajares` | the project has its own separate database |
| 5 | write a recipe file and enable PostGIS | everything that builds the database must be written down |

## The main idea: two programs and the conversation between them

Before installing anything, we draw the picture that we will be putting together for the whole lesson. Without it DBeaver looks like a black box: windows, buttons, and no idea what is going on.

We start with the most important thing. A database is not a file that we open, like a CSV or an Excel sheet. A database is a **server program**. It runs in the background all the time, keeps the data in its own folder and waits for questions. Nobody can get at its data directly, and neither can we. We can only **talk** to the server: send it a command in SQL and get an answer. The program through which we talk is called the **client**.

![Fig. 1. The workplace: clients on the left, the server with its databases on the right, the recipe file at the bottom.](../../images/ch01/01-02-a-workplace.svg)

Three different things will live on our computer, each in its own place:

1. **The PostgreSQL server** with its databases. Postgres\.app switches it on and off (on Windows and Linux, a system service does). The data are in the server's folder; on a Mac it is `~/Library/Application Support/Postgres/var-18`. We never go into this folder: only the server is in charge there.
2. **The DBeaver client** – the window in which we write commands and see answers. DBeaver keeps its connections in its own settings.
3. **The `.sql` file** in our working folder – plain text, a record of commands. On its own it does nothing until we send its commands to the server.

From this follows something that is useful to understand from the first day. We close DBeaver – the server keeps running, and the databases are intact. We delete the `.sql` file – the database has not changed: it does not know about the file. We stop the server – DBeaver opens, but every question stays unanswered.

**Is Postgres\.app a client?** No. Postgres\.app is the switch and the dashboard of the server: the Start and Stop buttons and the list of databases. If we double-click a database in its window, Terminal opens with the program `psql` – and that is a client, only a text one: commands are typed as a line, and answers come back as text. Nobody talks to the server "directly". DBeaver, `psql`, QGIS, a Python script – all of these are clients that pass the same SQL commands to the server in different ways.

**A comparison with what we know from Python.** In VS Code we write a `.py` file, and Python runs it. VS Code is the editor, Python is the executor. Here it is the same division: DBeaver is the editor where we write `.sql` and look at the answers, PostgreSQL is the executor. There is one difference, but it is the main one. A Python program runs and finishes, and its data are in files that we open ourselves. The server does not finish: it runs all the time and keeps the data with itself, and we only send it commands.

**Why DBeaver, if there is `psql`?** `psql` is good for automation: it is used to run ready-made scripts, and we will need it at the end of Part II. But for learning and for everyday work DBeaver is more convenient. It shows the structure of the database as a tree – databases, schemas, tables, columns – displays answers as neat tables, keeps our files and can work with dozens of different servers, in the same way on Mac, Windows and Linux. This is why programs like it are installed at workplaces in companies.

We already know the path of every command: the client sends the text to the server, and the server runs it in the connection's database and returns the answer. In DBeaver this path looks like this. DBeaver takes the command where the cursor is. Through a driver – a small translator program – it sends its text to the server at the address in the connection: `localhost`, port `5432`. The server runs the command in the database the connection is attached to and returns the answer: a table if we asked a question, or a report if we changed something. DBeaver draws the answer at the bottom of the window. Every time we press the keys, we start this path.

The whole lesson is putting this picture together piece by piece. Stage 1 installs the server. Stage 2, the client. Stage 3 draws a line between them: the connection. Stage 4 creates our database inside the server. Stage 5 writes the recipe file and enables PostGIS inside the database. After each stage it is worth going back to Fig. 1 and finding on it what we have just done.

Almost all the screenshots in the lesson were taken on a Mac; a few were taken on a test computer with Linux, where the windows look almost the same. On a Mac it is worth remembering three things: the File, Edit, SQL Editor and other menus are not in the program window but in the top bar of the screen; the right mouse button is a two-finger click on the trackpad or a click with the Control key held down; where on Windows and Linux we press Ctrl, on a Mac we often press ⌘ (Command).

## Stage 1. The PostgreSQL server with PostGIS

PostgreSQL is a server program. It has no window: it runs in the background, stores data and waits for questions. PostGIS is an extension, a set of types and functions for geometry. An extension is enabled in two steps. First its files are installed on the computer together with the server – this is what we do now. Then an SQL command enables it in the database where it is needed – this will be in stage 5.

The version is PostgreSQL 18 with PostGIS 3.6: every answer of the server in the book was obtained on it.

### On Mac: Postgres\.app

Postgres\.app is an ordinary application that already contains both the server and PostGIS.

1. We open the page https://postgresapp.com/downloads.html.
2. We download **Postgres\.app with PostgreSQL 18** (the file `Postgres-2.9.7-18.dmg`, 123 MB). The first line on the page is version 19; we do not take it.
3. We open the downloaded file and drag the Postgres\.app icon into the Applications folder.
4. We start Postgres\.app from the Applications folder and click **Initialize**. The server creates its files and starts.

5. We check: the Postgres\.app window says **Running** with a green tick. If the server is stopped, we click **Start**.

![Fig. 2. Postgres\.app: the server is working – Running (1); the Stop and Start buttons (2).](../../images/ch01/01-02-00-postgres-app.png)

On a Mac no password is needed: Postgres\.app lets programs on the same computer in without a password. But when a new program connects for the first time, it asks for permission – we will see this in stage 3.

### On Windows: the EDB installer

1. We open https://www.enterprisedb.com/downloads/postgres-postgresql-downloads and download version 18 for Windows x86-64.
2. We run the installer. In the **Select Components** window we leave everything as it is.
3. In the **Password** window we choose a password for the user `postgres` and **write it down**: it will be needed in stage 3.
4. We leave the port as `5432` and the language (locale) as the default.
5. In the last window we leave the box for starting Stack Builder ticked and click **Finish**.
6. In Stack Builder we choose our PostgreSQL 18 server in the list, open the **Spatial Extensions** section, tick PostGIS for PostgreSQL 18 and go through the installation to the end.

### On Linux (Ubuntu, Debian)

We add the official PostgreSQL repository.

In Terminal:

```bash
sudo apt install -y postgresql-common
sudo /usr/share/postgresql-common/pgdg/apt.postgresql.org.sh
```

We install the server and PostGIS:

```bash
sudo apt install -y postgresql-18 postgresql-18-postgis-3
```

We set a password for the user `postgres` (the command asks for the password twice; we write it down):

```bash
sudo -u postgres psql -c '\password postgres'
```

PostGIS from this repository may turn out to be newer than 3.6. For our lessons this does not matter.

**Check for stage 1.** The server is installed and running: on a Mac, Postgres\.app says Running; on Windows and Linux the server runs by itself as a service. We will make finally sure of this in stage 3: the server will answer DBeaver.

## Stage 2. DBeaver: installation and first setup

DBeaver is a client for databases. In it we will write SQL commands, run them and look at the server's answers. It is free, the same on Mac, Windows and Linux, and can work with dozens of different servers.

Those who have worked in VS Code will recognise a lot: a panel with a list on the left, tabs with text in the middle, a results panel at the bottom. Only in VS Code there are files on the left, and in DBeaver there are database connections.

### Installation

1. We open https://dbeaver.io/download/ and download **DBeaver Community** (version 26.3.0).
2. For Mac there are two files: for Apple Silicon and for Intel. Which one we need is shown in the Apple menu → About This Mac, in the Chip or Processor line. On Windows we take the installer (EXE), on Linux the DEB or RPM package.
3. We install it like an ordinary program (on a Mac, we drag DBeaver into the Applications folder) and start it.

### The first-run wizard

At the first start the **Configure DBeaver** wizard opens – a few pages with a **Next** button at the bottom.

1. **Language** – we leave English: this way the button names match the book. Next.
2. **Appearance** – we choose the theme to taste and leave the rest alone. Next.
3. **Features** – we untick all three boxes: we do not need the extra features. Next.

![Fig. 3. The Features page: we untick all three boxes (1) and click Next (2).](../../images/ch01/01-02-01-wizard-features.png)

4. **Data collection** – whether to send statistics is our own decision. Next.
5. **Final steps** – we untick both boxes: we do not need the "sample database", we will have our own, and "Tip of the day" is a distraction. We click **Apply**.

![Fig. 4. Final steps: we untick both boxes (1) and click Apply (2).](../../images/ch01/01-02-02-wizard-final.png)

The main DBeaver window opens. If one more panel appears on the right, it can be closed with the cross on its tab.

### How the window is organised

Right now the window is almost empty. This is what it looks like when work is under way – Fig. 5 shows the end of this lesson:

![Fig. 5. The DBeaver window during work.](../../images/ch01/01-02-03-window-map.png)

1. **Connections** – the list of connections to servers. It is like the file panel in VS Code, only with connections.
2. **SQL editor** – the tab in which we write commands. Above the text is the name of the tab: in angle brackets `<pajares>` the connection the commands will go through, then the file name.
3. **Run buttons**: the orange triangle runs one command, the button with a sheet of paper (third from the top) runs the whole file.
4. **Results** – the server's answer arrives here: a table (Results) or a report on the run (Statistics).
5. **Output** – server messages that are not a table answer.
6. **Active connection and schema** – where the commands will go now.

### Two settings before the first command

Both are made in one window. Why we need them: the first makes the code on the screen look the same as in the book; the second removes pop-up hints that get in the way of typing.

1. We open the settings: on a Mac, the menu **DBeaver → Settings**; on Windows and Linux, the menu **Window → Preferences**.
2. In the search box at the top left we type `Formatting` and choose **SQL Editor → Formatting**.
3. In the **Keyword case** line we choose **Upper**. Now DBeaver writes SQL words in capitals by itself: we type `select` and get `SELECT`. The server does not care, but it is easier for us: the SQL words stand out at once.
4. We click **Apply** (we do not close the window).

![Fig. 6. Search (1), the Formatting section (2), Keyword case: Upper (3), Apply (4).](../../images/ch01/01-02-04-pref-keyword.png)

5. In the search box we type `Completion` and choose **SQL Editor → Code Completion**.
6. We untick **Enable auto activation**. Without it DBeaver does not open the list of suggestions by itself while we type, and does not insert anything extra into the text. When we need a suggestion, we can call it by hand: Ctrl+Space.
7. We click **Apply and Close**.

![Fig. 7. We untick Enable auto activation (1) and click Apply and Close (2).](../../images/ch01/01-02-05-pref-completion.png)

**Check for stage 2.** DBeaver is open, and the Connections panel on the left is empty.

## Stage 3. The connection to the server

A connection is a record in DBeaver of how to find the server. It holds four things: which computer the server is on (host), which "door" to knock on (port), who is asking (user) and which database we work with (database). We have no databases of our own yet, so we connect to the database `postgres` – every server has it precisely for first steps.

1. At the top left, on the toolbar, we click the button with a plug and a plus – **New Database Connection**.

![Fig. 8. The New Database Connection button.](../../images/ch01/01-02-06-new-connection.png)

2. The **Select your database** window opens. We click **PostgreSQL** (the blue elephant) and click **Next**.

![Fig. 9. We choose PostgreSQL (1) and click Next (2).](../../images/ch01/01-02-07-select-postgresql.png)

3. DBeaver asks which driver to use. We leave the first one selected – **PostgreSQL standard driver** – and click **Next**.
4. The **Main** tab opens. We check the fields: DBeaver has already filled them in itself.
   - **Host:** `localhost` – "this computer"; **Port:** `5432`; **Database:** `postgres`.
   - **Username:** `postgres` – the main user of the server.
   - **Password:** on a Mac we leave it empty. On Windows we enter the password from the installer, on Linux the password set with the `\password` command. We leave the **Save password** box ticked.
5. We click **Test Connection** at the bottom left.

![Fig. 10. Host, Port and Database (1), Username and Password (2), Test Connection (3).](../../images/ch01/01-02-08-main-tab.png)

6. The first time, DBeaver says it needs the driver files (**Download driver files**). We click **Download**. The driver is a small translator program through which DBeaver talks specifically to PostgreSQL. It is downloaded once.

![Fig. 11. We download the driver: Download.](../../images/ch01/01-02-09-download-driver.png)

7. On a Mac, at this moment Postgres\.app asks whether DBeaver may connect without a password. We click **OK**: this permission is given once.

![Fig. 12. Postgres\.app asks for permission for DBeaver: OK (1).](../../images/ch01/01-02-09b-postgres-permission.png)
8. The **Connected** window appears: the Server line shows the server version (on a Mac it starts with `PostgreSQL 18.7 (Postgres.app)`), the Driver line shows the driver version. This is the main check: the server is working and answering. We click **OK**.

![Fig. 13. The server answered: the Server line shows its version (1). We click OK (2).](../../images/ch01/01-02-10-connected.png)

9. We click **Finish**.

Above the fields of the Main tab there is a URL line: `jdbc:postgresql://localhost:5432/postgres`. This is the same information in one line: the program, the computer, the port, the database. Lines like this often appear in program settings.

**Check for stage 3.** The line `PostgreSQL@localhost` has appeared in the Connections panel on the left.

## Stage 4. The project database `pajares`

Many databases can live on one server, and they are closed off from each other. The Pajares project will have its own database. We create it with an SQL command.

1. In the Connections panel we **right-click** the line `PostgreSQL@localhost`.
2. In the menu we choose **SQL Editor → New SQL script**. A new empty tab `<PostgreSQL@localhost> Script` opens. In the angle brackets is the connection the commands will go through.

![Fig. 14. Right-click on the connection (1) → SQL Editor (2) → New SQL script (3). In the screenshot the connection is already called pajares – this is what it will be called after this stage; the path is the same.](../../images/ch01/01-02-11-new-script-menu.png)

There is also an **SQL** button on the toolbar, but it opens the list of scripts already created. It is more reliable to open a new file this way, with a right-click on the connection: then it is attached to the right connection from the start.

3. We click in the tab and type the command.

In DBeaver:

```sql
CREATE DATABASE pajares;
```

`CREATE` – "create", `DATABASE` – what exactly, `pajares` – the name. The semicolon ends the command.

4. We run it: with the cursor in the line of the command, we press **Ctrl+Enter** (on a Mac **⌘↩** – the Command and Return keys). We can also use the mouse: the orange triangle to the left of the text.
5. The **Statistics** tab opens at the bottom:

On screen:

```text
Name          Value
Updated Rows  0
Execute time  0.194s
Start time    Tue Dec 08 23:47:05 CET 2026
Finish time   Tue Dec 08 23:47:05 CET 2026
Query         CREATE DATABASE pajares
```

![Fig. 15. The command (1) and the Statistics report on the run (2).](../../images/ch01/01-02-12-create-database.png)

The time will be your own. What matters is that there is no error. "Updated Rows 0" means that no data were changed: the command created a new, empty database. If the message "DDL statement(s) were executed" pops up at the bottom right, it can be closed.

Now an important point. The connection still looks into the database `postgres`: one connection is one server and one database. The new database has appeared next to it, but we are not in it. We reconfigure the connection to `pajares`.

6. We right-click (on a Mac, with two fingers or with the Control key) on `PostgreSQL@localhost` and choose **Edit Connection**.

![Fig. 16. Right-click on the connection (1) → Edit Connection (2).](../../images/ch01/01-02-13-edit-connection.png)

7. In the **Database** field we delete `postgres` and type `pajares`.
8. In the **Connection name** field at the bottom we type `pajares` – the name shows at once where we are connected.
9. We click **OK**.

![Fig. 17. Database: pajares (1), Connection name: pajares (2), OK (3).](../../images/ch01/01-02-14-connection-pajares.png)

10. DBeaver asks: "Connection "pajares" has been changed. Do you want to reconnect?". We click **Yes**. Careful: the No button is highlighted in blue.

![Fig. 18. We reconnect: Yes.](../../images/ch01/01-02-15-reconnect-yes.png)

**Check for stage 4.** On the left the connection is called `pajares`, the toolbar at the top shows `pajares` and `public@pajares`, and the editor tab starts with `<pajares>`.

![Fig. 19. The pajares connection (1), the active database (2), the editor tab (3).](../../images/ch01/01-02-16-connected-pajares.png)

The `<pajares> Script` tab with the `CREATE DATABASE` command can be closed: this command is run once, and there is no reason to keep it.

## Stage 5. The recipe in a file, and PostGIS

Commands typed in a tab disappear when the tab is closed. Companies do not work like that: everything that builds a database – databases, extensions, tables, data loading – is written in `.sql` files and kept in the project folder. Such a file is a recipe: any colleague, and we ourselves six months later, can open it, read what was done and run it again.

Our first recipe takes the second step with PostGIS – it enables it in the database `pajares` – and checks that everything works.

### The working folder

All the lesson files of the book will be in one folder, `spatial-sql-lessons`, inside the `projects` folder in the home folder.

1. On a Mac we open Finder, go to the home folder (Go → Home), go into `projects` (if it does not exist, File → New Folder, name `projects`) and create the folder `spatial-sql-lessons` in it. On Windows, the same in File Explorer: `%USERPROFILE%\projects\spatial-sql-lessons`.

Or with one command.

On Mac and Linux, in Terminal:

```bash
mkdir -p ~/projects/spatial-sql-lessons
```

On Windows, in PowerShell:

```powershell
New-Item -ItemType Directory -Force "$HOME\projects\spatial-sql-lessons"
```

### A new file

2. We open a new file in the same way as in stage 4 (Fig. 14): right-click on `pajares` → **SQL Editor → New SQL script**. An empty tab `<pajares> Script` opens.

3. We type the text of the recipe in the tab.

In DBeaver:

```sql
-- Lesson 1.2. Workplace
-- Run in the database pajares.

CREATE EXTENSION IF NOT EXISTS postgis;

SELECT postgis_full_version();

SELECT version();
```

We go through the lines.

- `--` – a comment: the server skips such lines; they are for people. At the top we write what this file is and in which database to run it.
- `CREATE EXTENSION IF NOT EXISTS postgis;` – enables PostGIS in the current database. The server takes the PostGIS files installed in stage 1 and creates in the database `pajares` everything described in them: the `geometry` type, hundreds of functions, the table of coordinate systems. `IF NOT EXISTS` – "if it does not exist yet": if the extension is already enabled, the command does nothing and does not treat it as an error. Thanks to these three words the recipe can be run as many times as we like.
- `SELECT postgis_full_version();` – asks PostGIS for its version. `postgis_full_version()` is a function: a name with brackets that returns a value.
- `SELECT version();` – asks for the version of the PostgreSQL server itself.

There are blank lines between the commands. This makes them easier to read, and DBeaver understands more precisely where one command ends and the next begins.

### We save the file in the folder

4. The menu **File → Save As**.

![Fig. 20. The File menu (1) → Save As (2).](../../images/ch01/01-02-18-menu-save-as.png)

5. In the save window we type the file name `01_02_workplace.sql`, choose the folder `spatial-sql-lessons` and click **Save**.

![Fig. 21. File name (1), the spatial-sql-lessons folder (2), Save (3).](../../images/ch01/01-02-18b-save-dialog.png)

A plain Ctrl+S does not work here: DBeaver would save the script in its own service folder deep inside its settings, where it is hard to find. Save As puts the file where we tell it to. After that, once the file is in our folder, Ctrl+S (⌘S) saves it in the same place.

6. The tab is renamed `<pajares> 01_02_workplace.sql`: now it is our file, attached to the connection `pajares`.

### We run one command at a time

7. We click in the line `CREATE EXTENSION IF NOT EXISTS postgis;` and press **Ctrl+Enter** (⌘↩). DBeaver runs only the command where the cursor is. At the bottom – Statistics, no error.

![Fig. 22. The "run command" button (1), the command under the cursor (2), the Statistics report (3).](../../images/ch01/01-02-20-run-one.png)

8. We click in the line `SELECT postgis_full_version();` and press **Ctrl+Enter** (⌘↩) again. This is a query, so the **Results** tab opens at the bottom – a table of one column and one row. The line is long; if we click the cell, the whole text is visible in the **Value** panel on the right.

![Fig. 23. The query (1), the answer in the table (2), the whole text of the answer in the Value panel (3).](../../images/ch01/01-02-21-postgis-version.png)

On a Mac the answer is this (we shortened the middle of the PROJ part: it holds paths to folders on the computer):

Answer:

```text
POSTGIS="3.6.3 3d12666" [EXTENSION] PGSQL="180" GEOS="3.14.1-CAPI-1.20.5" PROJ="9.7.1 NETWORK_ENABLED=OFF … " (compiled against PROJ 9.7.1) LIBXML="2.15.4" LIBJSON="0.18" LIBPROTOBUF="1.5.2" WAGYU="0.5.0 (Internal)"
```

This is the tool's passport. `POSTGIS="3.6.3"` – the PostGIS version. `[EXTENSION]` – PostGIS is enabled in this database as an extension. `PGSQL="180"` – built for PostgreSQL 18. Next come the libraries it stands on. GEOS performs geometric operations: intersections, buffers, unions. PROJ converts coordinates from one system to another, for example from ETRS89 / UTM 30N, in which the maps of Asturias are made, to latitude and longitude. LIBXML, LIBJSON and LIBPROTOBUF read and write formats: GML and KML, GeoJSON, vector tiles. If the answer has `POSTGIS=` and `[EXTENSION]`, PostGIS works in our database.

9. We click in the line `SELECT version();` and press **Ctrl+Enter** (⌘↩).

Answer:

```text
PostgreSQL 18.7 (Postgres.app) on aarch64-apple-darwin23.6.0, compiled by Apple clang version 15.0.0 (clang-1500.3.9.4), 64-bit
```

This is the answer on a Mac. On Windows and Linux the line is different, but it starts with `PostgreSQL 18`.

### We run the whole file

10. We press **Alt+X** (on a Mac **⌥X** – the Option and X keys) or the button with a sheet of paper, third from the top to the left of the text. DBeaver runs all the commands of the file in order, from top to bottom.

![Fig. 24. The "run whole file" button (1), the message in Output (2), the tabs with results (3).](../../images/ch01/01-02-22-run-script.png)

At the bottom the tabs **Results 1** and **Results 1 (2)** appear – one for each query – and **Statistics 1**, where the Queries line shows 3. On the right the **Output** panel opens with the message:

On screen:

```text
extension "postgis" already exists, skipping
```

This is not an error but a notice: the extension already exists, and the server skipped the command. Exactly what we asked for with the words `IF NOT EXISTS`. Without them the second run would end with an error – we will see it in the "Possible errors" section.

### We check that the recipe repeats

11. We close the `01_02_workplace.sql` tab with its cross.
12. We open the file again: the menu **File → Open File**, the folder `spatial-sql-lessons`, the file `01_02_workplace.sql`. DBeaver remembers that the file is attached to the connection `pajares`, and the tab starts with `<pajares>` again.
13. We run the whole file: **Alt+X** (⌥X).

**Check for stage 5.** Three queries, PostGIS in place, not a single error. The recipe can be run as many times as we like, and it always gives the same result.

## What we know now

We go back to Fig. 1: now each part of it is on our computer and working. A workplace for a database is two different programs. The PostgreSQL server runs in the background, stores the data and answers. DBeaver is the window through which we talk to it. If we close DBeaver, the server keeps running and the databases stay in place. A connection in DBeaver is a computer, a port, a user and one database; to work with another database, we reconfigure the connection or create a new one.

PostGIS is enabled in two steps: its files are installed on the computer together with the server, and in a database the command `CREATE EXTENSION` enables it. Everything that builds the database we write in a `.sql` file with a comment at the top, and we write it so that it can be run again: `IF NOT EXISTS`.

| Command | What it does | Example |
|---|---|---|
| `CREATE DATABASE` | creates a new database on the server | `CREATE DATABASE pajares;` |
| `CREATE EXTENSION` | enables an extension in the current database | `CREATE EXTENSION postgis;` |
| `IF NOT EXISTS` | creates only if it does not exist yet | `CREATE EXTENSION IF NOT EXISTS postgis;` |
| `postgis_full_version()` | the version of PostGIS and its libraries | `SELECT postgis_full_version();` |
| `version()` | the version of the PostgreSQL server | `SELECT version();` |
| `--` | a comment: the server skips it | `-- Run in the database pajares.` |

| Action in DBeaver | Windows, Linux | Mac |
|---|---|---|
| run the command under the cursor | Ctrl+Enter | ⌘↩ |
| run the whole file | Alt+X | ⌥X |
| new SQL file | menu SQL Editor → New SQL script | the same |
| save in our own folder | File → Save As | the same |

Three things are worth remembering for good. Before running a command, we look at which connection it will go through: it is the label in angle brackets on the tab. PostGIS is enabled in each database separately. And what is not in a `.sql` file nobody can repeat a month later, not even we ourselves.

## Programmer's tricks

We name files so that they line up in order by themselves and do not break on any system: the lesson number, underscores, Latin letters, no spaces. `01_02_workplace.sql` will always land between `01_01` and `02_01`.

The first lines of any script are a comment: what it does and in which database to run it. An experienced engineer first reads someone else's script without such a line, and only then runs it.

The Connected window with the server version is the best first step when something does not work. If Test Connection passes, the server is alive, and the cause must be looked for in the command, not in the installation.

## Worth knowing

PostGIS was created by a small consulting company, Refractions Research, from Victoria in Canada, as a research project on spatial databases. The PostGIS documentation names Dave Blasby as the first developer and Paul Ramsey as the co-founder of the project. In its first chapters the PostGIS workshop does the same as we did today: it creates a database, enables the extension with the command `CREATE EXTENSION postgis;` and checks it with the function `postgis_full_version()`. Only there the database is called `nyc` and holds New York, while ours is `pajares` and holds Asturias.

## Possible errors

**Test Connection: the connection is refused.** The server is not running, or the connection has the wrong port:

```text
Connection to localhost:5432 refused. Check that the hostname and port are correct and that the postmaster is accepting TCP/IP connections.
```

`postmaster` is an old name of the PostgreSQL server. On a Mac we check whether Postgres\.app is running; on Windows and Linux, whether the PostgreSQL service is working. And we check the port: `5432`.

**Wrong password** (Windows, Linux):

```text
FATAL: password authentication failed for user "postgres"
```

We open Edit Connection and enter the password set during installation.

**On a Mac we clicked "Don't Allow" in the Postgres\.app window.** The connection is refused with a message that Postgres\.app refused to connect without a password ("rejected "trust" authentication"). This can be fixed: in Postgres\.app, in the menu Postgres → Settings, we find DBeaver in the list of programs and allow it to connect.

**The database already exists.** `CREATE DATABASE pajares;` was run a second time:

```text
SQL Error [42P04]: ERROR: database "pajares" already exists
```

The database has already been created; there is nothing to do. This is how it looks in DBeaver: an error message instead of a table.

![Fig. 25. Error: the database pajares already exists (1).](../../images/ch01/01-02-23-error-exists.png)

**The extension already exists.** `CREATE EXTENSION postgis;` without `IF NOT EXISTS`, run a second time:

```text
SQL Error [42710]: ERROR: extension "postgis" already exists
```

Nothing has broken, but such a script cannot be run again. This is why we write `IF NOT EXISTS` in the recipe.

**There is no such function.** `SELECT postgis_full_version();` was run through the connection to the database `postgres`, not `pajares`:

```text
SQL Error [42883]: ERROR: function postgis_full_version() does not exist
  Hint: No function matches the given name and argument types. You might need to add explicit type casts.
```

The function exists only where the extension is enabled. We look at the tab: which connection stands in the angle brackets. The same error appears with a typo in the function name, for example `postgis_ful_version()`.

**The "wrong" command ran.** Ctrl+Enter runs the command where the cursor is. If there is no blank line or semicolon between commands, DBeaver may take two commands for one. We keep a blank line between commands.

## New terms

| Term | What it is |
|---|---|
| extension | a set of types and functions that is enabled in a database with the command `CREATE EXTENSION` |
| PostGIS | the PostgreSQL extension for spatial data |
| connection | a client setting: computer, port, user, database |
| driver | the program through which a client talks to a server of a particular kind |
| superuser | a user who may do anything on the server; ours is `postgres` |
| SQL editor | the DBeaver tab where commands are written and run |
| script | a `.sql` file with commands that are run in order |
| comment | text after `--`, which the server skips |
| function | a command with a name and brackets that returns a value: `version()` |
| notice | a server message that is not an error |

## With your own data

Think about your own project – the one that will come after this book. What would you call its database? Short, in lower case, Latin letters, no spaces: `wells`, `survey_2027`. Create it the same way as `pajares` today: the `CREATE DATABASE` command through the connection to the database `postgres`, then a new connection to the new database and the file `00_setup.sql` in the project folder, with a comment at the top and the command `CREATE EXTENSION IF NOT EXISTS postgis;`. This will be the first page of your project's logbook.

## Three questions to think about

**1. We closed DBeaver. Is the server running, and is the database `pajares` intact?**

:::{dropdown} Answer
Yes. The server and the client are different programs. DBeaver is only a window through which we ask. The server runs by itself, and the database is kept by it. When we open DBeaver again, the connection `pajares` will be in place, and so will the database.
:::

**2. We installed PostGIS together with the server. Why did we then need the `CREATE EXTENSION` command?**

:::{dropdown} Answer
The installation only put the PostGIS files on the computer. Each database enables the extension itself: `CREATE EXTENSION` creates the PostGIS types and functions in the current database. So `pajares` has PostGIS, but the database `postgres` does not, and `postgis_full_version()` will not be found there.
:::

**3. Why is a file with `IF NOT EXISTS` better than the same commands typed in a tab and run one by one?**

:::{dropdown} Answer
The file stays: it shows what was done, and it can be run again – on another server, on a clean database, at a colleague's. And `IF NOT EXISTS` makes it safe to repeat: the second run does not fail with an error but skips what already exists.
:::

## Three exercises

**1. Add the query `SELECT current_database();` at the end of the file `01_02_workplace.sql` – the function `current_database()` returns the name of the database we are connected to. Save the file (Ctrl+S or ⌘S). Run first this one command, then the whole file. What does the new query show, and how many queries will there be in Statistics?**

:::{dropdown} Answer
The one command returns one row: `pajares`. The whole file now runs four queries: the Queries line in Statistics shows 4, and there is one more results tab.
:::

**2. Recall the full address of a value in a database: server → database → schema → table → row → column. Which parts of the address does the DBeaver connection set, and which do we have to write in the query?**

:::{dropdown} Answer
The connection sets the server (Host `localhost`, Port `5432`) and the database (Database `pajares`), and also the user the questions come from. The server fills in the schema itself – `public`; this can be seen on the toolbar: `public@pajares`. The query names the table, the row and the column: `FROM`, `WHERE` and `SELECT`.
:::

**3. Sort today's commands by kind: which describe the structure of the database, and which only ask? `CREATE DATABASE pajares;`, `CREATE EXTENSION IF NOT EXISTS postgis;`, `SELECT postgis_full_version();`, `SELECT version();`.**

:::{dropdown} Answer
`CREATE DATABASE` and `CREATE EXTENSION` describe the structure: they create the database and objects in it. `SELECT postgis_full_version();` and `SELECT version();` are queries: they change nothing, and they can be run as many times as we like without any `IF NOT EXISTS`.
:::

## Sources

1. Postgres\.app: home page (connecting with psql); Downloads; Installing Postgres\.app; Client App Permissions – https://postgresapp.com/ ; https://postgresapp.com/downloads.html ; https://postgresapp.com/documentation/install.html ; https://postgresapp.com/documentation/app-permissions.html
2. EDB, Installing PostgreSQL on Windows – https://www.enterprisedb.com/docs/supported-open-source/postgresql/installing/windows/
3. PostGIS, Installing on Windows – https://postgis.net/documentation/getting_started/install_windows/
4. PostgreSQL, Linux downloads (Ubuntu) – https://www.postgresql.org/download/linux/ubuntu/
5. DBeaver, Download; SQL Execution – https://dbeaver.io/download/ ; https://dbeaver.com/docs/dbeaver/SQL-Execution/
6. PostgreSQL 18 Documentation: CREATE DATABASE; CREATE EXTENSION; System Information Functions – https://www.postgresql.org/docs/18/sql-createdatabase.html ; https://www.postgresql.org/docs/18/sql-createextension.html ; https://www.postgresql.org/docs/18/functions-info.html
7. PostGIS 3.6 Manual: Introduction; PostGIS_Full_Version – https://postgis.net/docs/manual-3.6/postgis_introduction.html ; https://postgis.net/docs/manual-3.6/PostGIS_Full_Version.html
8. *Introduction to PostGIS*, "3. Installation" and "4. Creating a Spatial Database" – https://postgis.net/workshops/postgis-intro/installation.html ; https://postgis.net/workshops/postgis-intro/creating_db.html

Pages checked 06–09.12.2026. The server's answers in the text – PostgreSQL 18.7, PostGIS 3.6.3 (Postgres\.app 2.9.7); DBeaver windows – DBeaver Community 26.3.0.
