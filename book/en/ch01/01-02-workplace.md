---
title: "Lesson 1.2. Our workplace"
---

What do we install on the computer, and how do we make sure the server answers us?

## Where we left off

We know how the place where our data will live is organised. There is the **server** – the program `postgres`, which alone stores the data and answers questions. There is the **client** – the program through which we ask questions; our client is called `psql`. The server waits for clients on **port** 5432. Inside the server the data are arranged in levels: database → schema → table → row and column → value.

So far this is only a map. Nothing is installed on the computer yet.

## What we will do

We install everything we need to work through the book, and we check that the server really answers.

| Program | What it is for us |
|---|---|
| Terminal | the window in which we type commands to the computer |
| PostgreSQL with PostGIS | the database server and its spatial part |
| `psql` | the client: in it we talk to the server; it is installed together with PostgreSQL |
| VS Code | the editor in which we write and keep the files with code |
| QGIS | to see the layers from the database on a map |

At the end of the lesson the server will answer two questions for us: which version it is, and on which port we are talking to it. And we will learn to tell apart the two worlds in which we will work for the whole book: Terminal and `psql`. Mixing them up is the most common mistake at the start.

## Data for this lesson

There are no data in this lesson. We load nothing; we only talk to the server: we ask for its version, the connection details and whether PostGIS is on the computer.

All the server's answers in the lesson were obtained on our MacBook with an Intel processor: macOS 26.7.1, Postgres\.app 2.9.7, PostgreSQL 18.7, PostGIS 3.6.3.

## Step 1. Terminal

**Terminal** is a window in which we give the computer commands in words instead of clicking buttons. A command is the name of a program and, after a space, details for it. We type a line and press Enter; the computer runs it and prints the answer.

How to open it:

- **Mac:** press Cmd + Space, type `Terminal`, Enter.
- **Windows:** find Terminal or PowerShell in the Start menu.
- **Linux:** find Terminal in the applications menu.

On a Mac, Terminal runs the shell `zsh`. Before the cursor stands the **prompt** – a sign that says "I am waiting for a command". In `zsh` the prompt ends with the sign `%`. To its left there is usually the name of the computer and the folder we are in; these are different for everyone, so in the book we write the prompt short: `%`.

We remember this sign: `%` means "we are in Terminal". We do not type it: Terminal writes it itself. The code blocks in the book have no prompt. A block holds only what we type, and it can be copied as a whole. What the computer answers is shown below, in a separate block under the word "Answer:".

## Step 2. We install PostgreSQL with PostGIS

This is where the systems differ most. We choose ours.

### Mac: Postgres\.app

Postgres\.app is a program for Mac that already contains the PostgreSQL server, the `psql` client, other command-line tools and PostGIS. It works both on a Mac with an Intel processor and on a Mac with Apple Silicon, and needs macOS 11 or newer.

1. Download Postgres\.app from https://postgresapp.com/downloads.html and move it to the Applications folder. Exactly there: in another place some features may not work.
2. Open Postgres\.app with a double click.
3. Click **Initialize**. Postgres\.app creates the server and starts it. Databases appear in the program window, and an elephant icon appears in the Mac menu bar.

   ![The Postgres\.app window](../../images/ch01/01-02-1-postgres-app.png)

   This is what the Postgres\.app window looks like on our Mac. On the left is the server: PostgreSQL 18, port 5432. At the top right is **Running**: the server is working; the **Stop** button switches it off, **Start** switches it on again. Below are the databases on this server. Straight after **Initialize** there are three: a database with the name of the Mac user (ours is `admin`), `postgres` and `template1`. The other databases in the picture are our working ones, from other projects.
4. Make Terminal find `psql`. To do this, we run the command from the Postgres\.app website in Terminal once:

```bash
sudo mkdir -p /etc/paths.d &&
echo /Applications/Postgres.app/Contents/Versions/latest/bin | sudo tee /etc/paths.d/postgresapp
```

We go through it, because we will see commands like this often.

- `sudo` – "run as administrator". The Mac will ask for the computer password. While we type it, nothing appears on the screen – this is how it should be.
- `mkdir -p /etc/paths.d` – create the folder `/etc/paths.d` if it does not exist yet. `mkdir` – make directory, "create a folder"; `-p` – "do not complain if it already exists".
- `&&` – "if the first command worked, run the second".
- `echo /Applications/…/bin` – print the address of the folder where `psql` and the other Postgres\.app programs are.
- `|` – "pass what was printed to the next command".
- `sudo tee /etc/paths.d/postgresapp` – write this address to the file `postgresapp`.

What we got. Terminal has a list of folders in which it looks for programs – **PATH**. We added the Postgres\.app folder to it. Now, when we type `psql`, Terminal knows where to find it.

5. Close Terminal and open it again: the new PATH is read only when a window opens.

The Postgres\.app website now offers version 3.0 with PostgreSQL 19.0 and PostGIS 3.7.0. Our Mac runs PostgreSQL 18.7 and PostGIS 3.6.3. For what we do in the book, both versions are fine. In Terminal, in step 3, you will see 19 instead of 18 – this is normal.

### Windows: the EDB installer

The official PostgreSQL page for Windows leads to the installer from the company EDB: https://www.postgresql.org/download/windows/

1. Download the installer for the version you need and run it.
2. At the **Select Components** step, leave **PostgreSQL Server**, **Command Line Tools** (they include `psql`) and **Stack Builder** ticked.
3. Choose a password for the user `postgres` and write it down: it will be needed at every connection.
4. Leave the port as 5432.
5. At the end the installer offers to start **Stack Builder**. We agree, choose our server, under **Spatial Extensions** choose PostGIS, and install it.
6. The installer does not add `psql` to PATH by itself. We add the folder `C:\Program Files\PostgreSQL\18\bin` (with your version instead of 18) to the Path environment variable by hand and open Terminal again.

### Linux (Ubuntu and Debian)

We take the packages from the official repository of the PostgreSQL project (apt.postgresql.org): it always has the latest versions.

```bash
sudo apt install -y postgresql-common
sudo /usr/share/postgresql-common/pgdg/apt.postgresql.org.sh
sudo apt update
sudo apt install postgresql-18 postgresql-18-postgis-3
```

The first two lines add the repository, the third updates the list of packages, the fourth installs the PostgreSQL 18 server and PostGIS for it. Instead of 18 we can install 19.

On Linux the main server user is called `postgres`, and we will connect to the server under that name: `sudo -u postgres psql`.

## Step 3. Terminal finds psql

We open a new Terminal window and ask for the version of the client:

```bash
psql --version
```

Answer:

```text
psql (PostgreSQL) 18.7 (Postgres.app)
```

- `psql` – the name of the program.
- `--version` – "tell me your version and do nothing else".

The answer means two things. Terminal found `psql`, so PATH is set up. And our client is version 18.7.

If Terminal answered `command not found` instead, see the "Possible errors" section.

## Step 4. We start a conversation with the server

In Terminal:

```bash
psql -d postgres
```

Answer:

```text
psql (18.7 (Postgres.app))
Type "help" for help.

postgres=#
```

- `psql` – we start the client.
- `-d postgres` – connect to the database called `postgres`. Every PostgreSQL server has this database: the server creates it itself at the first start. We do not have our own database yet, so we go into this one.

On Windows the command is longer:

```powershell
psql -U postgres -d postgres
```

`-U postgres` – log in as the user `postgres`; after that `psql` asks for the password we chose during installation.

On Linux:

```bash
sudo -u postgres psql -d postgres
```

We look at the new prompt: `postgres=#`. It is no longer `zsh` but `psql`, and each part of it means something:

| Part | What it means |
|---|---|
| `postgres` | the name of the database we are connected to |
| `=` | the client is waiting for a new command |
| `#` | we logged in as a superuser – a user who may do anything on the server. An ordinary user has `>` in this place |

We remember this sign too: `=#` means "we are in `psql`, talking to the server".

## Step 5. The first question: the server version

After `postgres=#` we type:

```sql
SELECT version();
```

- `SELECT` – "choose", "show".
- `version()` – a function that returns the server version. The brackets after the name say: this is a function, it must be run. There is nothing inside the brackets – this function needs nothing.
- `;` – the command has ended, it can be run.

Answer:

```text
                                                             version                                                             
---------------------------------------------------------------------------------------------------------------------------------
 PostgreSQL 18.7 (Postgres.app) on aarch64-apple-darwin23.6.0, compiled by Apple clang version 15.0.0 (clang-1500.3.9.4), 64-bit
(1 row)
```

The server answers with a table, as for any query: at the top the column name `version`, under the line the value, at the bottom the number of rows. The main thing in the value is its beginning: `PostgreSQL 18.7`. The server works, and it is version 18.

The line is long. If the Terminal window is narrow, the answer may open in a separate viewing mode, with `(END)` at the bottom. Nothing is broken: we press `q`, and we are back in `psql`. More on this in "Possible errors".

## Step 6. The second question: where we are connected

```sql
\conninfo
```

This command starts with a backslash `\`. Such commands are not SQL; `psql` itself runs them, not the server. That is why they need no `;` after them. `conninfo` – connection information.

Answer:

```text
     Connection Information
      Parameter       |  Value   
----------------------+----------
 Database             | postgres
 Client User          | admin
 Socket Directory     | /tmp
 Server Port          | 5432
 Options              | 
 Protocol Version     | 3.0
 Password Used        | false
 GSSAPI Authenticated | false
 Backend PID          | 22935
 SSL Connection       | false
 Superuser            | on
 Hot Standby          | off
(12 rows)
```

We need four rows:

- `Database | postgres` – we are in the database `postgres`.
- `Client User | admin` – we logged in as the user `admin`. Postgres\.app creates a user with the same name as the Mac user; on our Mac this is `admin`. You will have your own name. On Windows and Linux this will be `postgres`.
- `Server Port | 5432` – the server listens on port 5432.
- `Superuser | on` – we are a superuser. This is the same `#` as in the prompt.

`Backend PID` is the number of the process the server started for our conversation. It is new at every connection; you will see a different number.

## Step 7. Is PostGIS there?

PostGIS is an **extension** of PostgreSQL: an add-on that teaches the server to work with points, lines and polygons. We installed it together with the server. We check that the server sees it:

```sql
SELECT name, default_version, installed_version
FROM pg_available_extensions
WHERE name IN ('postgis', 'postgis_raster')
ORDER BY name;
```

We go through it word by word.

- `SELECT name, default_version, installed_version` – show three columns: the name of the extension, the version that is on the computer, and the version enabled in this database.
- `FROM pg_available_extensions` – from the server catalogue that lists all the extensions it can enable. The names of server catalogues start with `pg_`.
- `WHERE name IN ('postgis', 'postgis_raster')` – only the rows where the name is one of the two in brackets. `postgis` works with vectors, `postgis_raster` with rasters.
- `ORDER BY name` – put the rows in order by name.
- `;` – the end of the command. The command takes four lines, and this is normal: the server reads up to `;`, not up to the end of the line.

Answer:

```text
      name      | default_version | installed_version 
----------------+-----------------+-------------------
 postgis        | 3.6.3           | 
 postgis_raster | 3.6.3           | 
(2 rows)
```

PostGIS 3.6.3 is on the computer. The `installed_version` column is empty: the extension is not enabled in the database `postgres`. This is how it should be. An extension is enabled separately in each database where it is needed; we will do this in our own database when we get to geometry.

## Step 8. We leave

```sql
\q
```

`\q` – quit. This is again a `psql` command, without `;`. The prompt `postgres=#` disappears, and we see the familiar `%`: we are back in Terminal.

## Step 9. Two worlds

Now we have been in both worlds. It is worth keeping them apart from the first day.

| | Terminal (`zsh`) | `psql` |
|---|---|---|
| Prompt | `%` | `postgres=#` |
| Who runs it | the computer | the database server or `psql` itself |
| What we type here | program names: `psql --version`, `psql -d postgres` | SQL: `SELECT version();` and commands with `\`: `\conninfo`, `\q` |
| How a command ends | Enter | SQL – `;` and Enter; a command with `\` – just Enter |
| How to go to the other world | `psql -d postgres` | `\q` |

The rule is simple: before typing a command, we look at the prompt. `%` – we are talking to the computer. `=#` – to the server.

There is also a third state, `postgres-#`. The sign `-` instead of `=` means: `psql` has received the start of a command and is waiting for the rest, because there has been no `;` yet. We type a query without `;` and press Enter:

```sql
SELECT version()
```

On screen:

```text
postgres=# SELECT version()
postgres-#
```

The server answered nothing, and the prompt changed. On a new line we type a single `;` and Enter:

```sql
;
```

The server ran the query and answered as usual: the lines in two parts were joined into one command. So `postgres-#` is not an error but a question: "is that all?". If the command is finished, we add `;`. If we started something wrong, we clear the command we began:

```sql
\r
```

`\r` – reset. Answer:

```text
Query buffer reset (cleared).
```

## Step 10. VS Code

Commands of one line are easy to type straight into Terminal. But our queries will grow, and we will keep them in files. For this we need an editor. We take **VS Code**: it is free, it works on Mac, Windows and Linux, and it has its own Terminal.

1. Download it from https://code.visualstudio.com and install it.
2. Open Terminal inside VS Code: the menu **View** → **Terminal**. To the right of that menu item, VS Code shows the key combination that opens Terminal faster. It depends on the keyboard layout, so we look it up in the menu.

Now in one window we have the file with code at the top and, below it, the Terminal in which we run this code. How to create the lesson files and run them, we will see once we have our own database.

## Step 11. QGIS

We will need QGIS to see the data from the database on a map. It can connect to PostGIS directly.

At https://qgis.org/download/ there are now two versions: the latest, QGIS 4.4.0, and the long-term release, QGIS 3.44.16 (LTR). Either is fine for the book. We have QGIS 4.4.

## Worth knowing

A new major version of PostgreSQL comes out once a year, and each one is supported for five years. PostgreSQL 19 came out on 19 November 2026 and will receive fixes until November 2031. Our version 18 came out on 25 September 2025; it is supported until 14 November 2030. The second number in the version, for example 6 in 18.6, is the number of the fix release: it has no new features, only repairs. So for us 18.6 and 18.7 are the same, while 18 and 19 are different versions. We tested this on ourselves: while we were working on the lesson, we updated Postgres\.app from 2.9.6 to 2.9.7 and the server from 18.6 to 18.7, and all the answers in the lesson stayed the same, except the version number.

And one detail that may surprise owners of an Intel Mac. In its answer to `SELECT version();` our server writes `aarch64-apple-darwin` – this is the name for Apple Silicon processors, and ours is Intel. We checked the program file itself: inside `postgres` from Postgres\.app there are two programs at once, one for Intel (`x86_64`) and one for Apple Silicon (`arm64`), and the Mac runs its own. Why the version line names Apple Silicon is a feature of how Postgres\.app is built. It does not affect our work: the server runs on our Intel Mac.

## Programmer's tricks

- **The up arrow.** In both Terminal and `psql`, the ↑ arrow brings back the previous command. There is no need to type it again – we correct it and press Enter.
- **Tab.** Start typing the name of a command or a table and press Tab: `psql` completes it or shows the options.
- **Help inside psql.** A reference that is always at hand and needs no internet. The list of all `psql` commands with `\`:

  ```sql
  \?
  ```

  The list of SQL commands:

  ```sql
  \h
  ```

  How one command is written, for example `SELECT`:

  ```sql
  \h SELECT
  ```

  A long answer opens in the viewer; to leave, press `q`.
- **The prompt gives hints.** If instead of `postgres=#` we see `postgres'#`, a quote has been opened and not closed. If `postgres(#`, a bracket has been opened. `psql` waits until we close it.
- **Long answers without the viewer.** This command switches off the separate viewing mode until the end of the conversation, and long answers are simply printed in the window:

  ```sql
  \pset pager off
  ```

## New terms

| Term | What it is |
|---|---|
| Terminal | the window where we type commands to the computer |
| shell | the program that runs the commands in Terminal; on a Mac it is `zsh` |
| prompt | the sign before the cursor: "waiting for a command"; `%` in Terminal, `postgres=#` in `psql` |
| PATH | the list of folders in which Terminal looks for programs |
| meta-command, backslash command | a command that `psql` itself runs; it starts with `\` and needs no `;` |
| function | a ready-made server action that returns a value; written with brackets: `version()` |
| extension | an add-on to PostgreSQL; PostGIS is an extension |
| superuser | a user who may do anything on the server; `#` in the prompt |
| pager | the mode in which a long answer is shown page by page; to leave, press `q` |

## Possible errors

All the cases were obtained on our Mac.

**We copied the command together with the `%` sign.** We typed `% psql --version` in Terminal – with the prompt sign at the start. Answer:

```text
fg: no current job
```

For `zsh` the sign `%` at the start of a line is not decoration but the start of a command: this is how `zsh` refers to jobs running in the background, and it tries to bring such a job back to the window (`fg` – foreground). We have no background jobs, hence the answer "no current job". The fix: type the command without `%`. If we also copy the lines of the answer, Terminal will try to run them too and will give more errors, for example `zsh: missing end of string`. So from a code block we copy only the block itself, and the block with the answer we only read.

**Terminal does not find psql.** We typed:

```bash
psql --version
```

Answer:

```text
zsh: command not found: psql
```

Terminal does not know where `psql` is: the Postgres\.app folder is not in PATH. The fix: run the command from step 2, item 4, close Terminal and open it again. On Windows, add the `bin` folder to the Path variable and also open Terminal again.

**The server does not answer.** To show this error, we knocked on a door behind which nobody is waiting – port 5433:

```bash
psql -p 5433 -d postgres
```

Answer:

```text
psql: error: connection to server on socket "/tmp/.s.PGSQL.5433" failed: No such file or directory
	Is the server running locally and accepting connections on that socket?
```

`-p 5433` – connect to port 5433. The client was found, but there is no server at this address. The second line asks the right question: "is the server running?" We get the same answer, but with 5432, if the server is switched off. The fix: open Postgres\.app and click **Start** (on Windows and Linux the server usually starts by itself together with the computer).

**We typed SQL in Terminal.** We forgot to connect and typed a query straight after `%`:

```sql
SELECT version();
```

On screen:

```text
function>
```

`zsh` does not know SQL. It took the word with brackets, `version()`, for the start of its own function and is now waiting for the rest of it: the prompt changed to `function>`. The fix: press Control + C – this interrupts the command we started, and `%` appears again. Then connect:

```bash
psql -d postgres
```

**We forgot `;`.** We typed in `psql`:

```sql
SELECT version()
```

On screen:

```text
postgres=# SELECT version()
postgres-#
```

There is no error: `psql` is waiting for the end of the command. On a new line we type:

```sql
;
```

**The answer opened separately, with `(END)` at the bottom.** A long answer did not fit in the window, and `psql` showed it in the viewer. We cannot type commands here: letters count as viewer commands. We press `q`, and we are back in `psql`. To stop this from happening again, we can type once in `psql`:

```sql
\pset pager off
```

Answer:

```text
Pager usage is off.
```

## What we can do now

- Install PostgreSQL with PostGIS on Mac, Windows or Linux and check that the server answers.
- Tell the two worlds apart by the prompt: `%` – Terminal, `=#` – `psql`, `-#` – `psql` is waiting for the end of a command.
- Go into `psql`, ask the server about its version and the connection, and leave.
- Check whether the server sees PostGIS.

We do not have our own database yet, but the server with PostGIS is working.

## With your own data

There are no data of your own in this lesson, but everyone has their own computer. Fill in the table with what your server answered. It will be useful if something does not work: this is exactly the information people are asked to attach when they report an error.

| What | Command | Ours | Yours |
|---|---|---|---|
| system | — | macOS 26.7.1, Intel | |
| client version | `psql --version` in Terminal | 18.7 | |
| server version | `SELECT version();` in `psql` | 18.7 | |
| user | `\conninfo`, row Client User | `admin` | |
| port | `\conninfo`, row Server Port | 5432 | |
| PostGIS | the query to `pg_available_extensions` | 3.6.3 | |

If your client and server versions differ, this is not a problem, but it is worth knowing: the client can be updated separately.

## Three questions to think about

**1. Why does `SELECT version()` need `;` after it, but `\conninfo` does not?**

:::{dropdown} Answer
`SELECT version();` is an SQL command. The server runs it, and the server can tell where it ends only by `;`: a command can take many lines. `\conninfo` is a command of `psql` itself; it always takes one line and ends with the line. That is why it needs no `;`.
:::

**2. You see the prompt `postgres-#`. What has happened, and what do we do?**

:::{dropdown} Answer
`psql` has received the start of a command without `;` and is waiting for the rest: `-` instead of `=` means "the command is not finished". If the whole command has been typed, we add `;` and Enter. If we started the wrong thing, `\r` clears the command we began.
:::

**3. The query to `pg_available_extensions` showed PostGIS version 3.6.3, but the `installed_version` column is empty. Does PostGIS work?**

:::{dropdown} Answer
PostGIS is installed on the computer, and the server sees it: the `default_version` column says so. An empty `installed_version` only means that the extension is not enabled in the database `postgres`. An extension is enabled in each database separately, where it is needed.
:::

## Three exercises

**1. Go through the whole path again, without hints: open Terminal, find out the `psql` version, go into the database `postgres`, find out the server port, leave. Write down each command and the prompt after which you typed it.**

:::{dropdown} Answer

In Terminal, after `%`:

```bash
psql --version
```

```bash
psql -d postgres
```

In `psql`, after `postgres=#`:

```sql
\conninfo
```

```sql
\q
```

The port is 5432, the row `Server Port` in the answer to `\conninfo`. After `\q` we are back in Terminal, with `%` before the cursor again.

On Windows the second command is:

```powershell
psql -U postgres -d postgres
```

On Linux:

```bash
sudo -u postgres psql -d postgres
```
:::

**2. Name the client, the server and the port on your computer. Where are the data the server works with physically stored now, and can we open these files ourselves?**

:::{dropdown} Answer
The client is `psql` (later QGIS will be one too). The server is the program `postgres`; on a Mac, Postgres\.app starts it. The port is 5432. The data are in files on our own computer, but only the server opens and changes them. We do not open them: everything we need from the data, we ask the server for through the client.
:::

**3. Today we sent the server two queries: `SELECT version();` and the query to `pg_available_extensions`. Did either of them change anything on the server? Which of the four kinds of command – data definition, data manipulation, query, privileges – are they both?**

:::{dropdown} Answer
Both are queries: they start with `SELECT` and only read. They changed nothing on the server. The commands `\conninfo` and `\q` are not SQL at all: `psql` runs them, and they do not belong to the four kinds of server commands.
:::

## Sources

1. Postgres\.app – installation and download: https://postgresapp.com/ ; https://postgresapp.com/downloads.html
2. PostgreSQL, installation on Windows (EDB installer): https://www.postgresql.org/download/windows/ ; EDB, "Installing PostgreSQL on Windows": https://www.enterprisedb.com/docs/supported-open-source/postgresql/installing/windows/
3. PostgreSQL, installation on Ubuntu: https://www.postgresql.org/download/linux/ubuntu/
4. PostGIS, installation on Windows and Ubuntu: https://postgis.net/documentation/getting_started/install_windows/ ; https://postgis.net/documentation/getting_started/install_ubuntu/
5. PostgreSQL 18 Documentation, "psql" (meta-commands, prompts, pager): https://www.postgresql.org/docs/18/app-psql.html
6. PostgreSQL, versioning policy and support dates: https://www.postgresql.org/support/versioning/
7. Visual Studio Code, "Terminal Basics": https://code.visualstudio.com/docs/terminal/getting-started
8. QGIS, download: https://qgis.org/download/

Pages checked 02.12.2026. The server's answers were obtained on PostgreSQL 18.7 (Postgres\.app 2.9.7), macOS 26.7.1, Intel.
