---
title: "Lesson 1.4. The connection and the first note"
---

The idea of the lesson: a connection is an address. Once DBeaver knows where the server is, which door to knock on, which database to go to and in whose name, it can pass on our notes and bring back the answers. And the server always answers a question in the same form: a table.

## What we already know

**What we already have.** The PostgreSQL server is running on our computer: it waits in the background for questions at door 5432, the port. We also have the DBeaver client installed, and we know its window: the toolbar at the top, the **Connections** list and the **Files** project folders on the left, and the work area in the middle. The connection buttons are still pale: there is no connection.

**What we cannot do yet.** The server and the client know nothing about each other, so there is nowhere to send a note.

**What we do today.** We introduce them: we create a connection to the server in DBeaver, look inside the server and send it our first notes in SQL.

## What a connection is

The server is the archivist, and the client is the window through which we hand in our notes. For the window to work, DBeaver must know four things:

- **Host**: which computer the server runs on. Our server is on this same computer, and such a computer is always called `localhost`, meaning "here".
- **Port**: which door to knock on. For PostgreSQL it is usually `5432`.
- **Database**: which database to go to. One server can hold any number of databases. We do not have our own yet, so we go to `postgres`. It is the default database, and it exists on every server from the very start.
- **Username**: in whose name we enter. The main user of the server is also called `postgres`.

A connection is simply this address and name saved in DBeaver. We create it once and then use it.

## We create a connection

**1. Open the wizard.** On the toolbar we click the first button, the plug with a plus: **New Database Connection**. The **Connect to a database** window opens.

![Fig. 1. Select your database: search box (1), PostgreSQL (2), Next button (3).](../../images/ch01/01-04-01-select-database.png)

Here DBeaver shows all the databases it can talk to. The PostgreSQL icon with the elephant is usually visible straight away. If it is not, we type `postgre` in the search box, and the list shrinks. The order of the icons may differ from our screenshot: it depends on the **Sort by** switch. We choose **PostgreSQL** and click **Next**.

**2. Choose the driver.** On the **Select a driver** page DBeaver asks which driver to use.

![Fig. 2. Select a driver: PostgreSQL standard driver (1), Next (2).](../../images/ch01/01-04-02-select-driver.png)

A driver is an interpreter between DBeaver and the server. DBeaver is written in Java, and Java programs talk to databases through a standard set of rules called JDBC. Each database has its own driver, which translates these rules into the language of its server [1]. We need the first one, **PostgreSQL standard driver**. The second is for servers in the Google cloud, and the third is for very old versions of PostgreSQL. We choose the first and click **Next**.

**3. Fill in the address.** The **Main** tab opens. DBeaver has already filled in almost everything by itself.

![Fig. 3. The Main tab: Host and Port (1), Database (2), Username and Password (3), Connection name (4), Test Connection (5), Finish (6).](../../images/ch01/01-04-03-main-tab.png)

We check it against the figure:

1. **Host:** `localhost`, **Port:** `5432`.
2. **Database:** `postgres`. We leave the **Show all databases** box alone.
3. **Username:** `postgres`. **Password:** on a Mac we leave it empty, because Postgres\.app lets programs on the same computer in without a password. On Windows and Linux we type the password we gave the user `postgres` during installation. We leave **Save password** ticked so that DBeaver does not ask for the password every time.
4. **Connection name:** `PostgreSQL@localhost`. This is the name of the connection in the list. We could change it, but we leave it as it is.

The **URL** line at the top is pale: DBeaver builds it by itself from these fields. `jdbc:postgresql://localhost:5432/postgres` is the same address in one line: the JDBC interpreter, the PostgreSQL server, the computer `localhost`, door `5432`, database `postgres`.

**4. Check it: Test Connection.** Before saving, we click **Test Connection** at the bottom left. The first time, DBeaver may ask for two more things.

First it says it does not have the driver files and offers to download them:

![Fig. 4. Driver settings: DBeaver downloads the PostgreSQL driver files. We click Download (1).](../../images/ch01/01-04-04-download-driver.png)

This is that same interpreter. DBeaver does not keep the drivers for every database in advance, and downloads the one it needs on the first connection. We click **Download**. This needs the internet, and it happens only once.

Then, on a Mac, Postgres\.app asks us for permission:

![Fig. 5. Postgres\.app: "DBeaver.app" wants to connect without a password. We click OK (1).](../../images/ch01/01-04-05-postgres-permission.png)

This is how Postgres\.app protects the server: without a password, it lets in only the programs we have allowed. We click **OK**.

If all is well, DBeaver shows the **Connection test** window:

![Fig. 6. Connection test: Connected, server PostgreSQL 18.7 (1). We click OK (2).](../../images/ch01/01-04-06-connection-test.png)

**Connected** means the connection works. In the **Server** line the server has named itself: PostgreSQL 18.7. The **Driver** line shows the interpreter we have just downloaded. The number in brackets after Connected is how many milliseconds the test took. The first test is slow, because it includes downloading the driver and waiting for our OK. We click **OK**, and in the connection window, **Finish**.

**5. The connection in the list.** A new line has appeared in the **Connections** panel:

![Fig. 7. The new connection PostgreSQL@localhost in the Connections panel (1).](../../images/ch01/01-04-07-connection-created.png)

`PostgreSQL@localhost` is the name of the connection, and the pale `localhost:5432` on the right is its address. The line is there, but we are not connected yet: so far the connection is only a saved address. The actual connection starts when we open it.

## We look inside the server

We click the **>** arrow to the left of `PostgreSQL@localhost`. DBeaver connects to the server, and a green tick appears on the elephant icon: we are inside. We open further: **Databases** → **postgres** → **Schemas** → **public**.

![Fig. 8. The connection tree: the postgres database (1), the public schema (2), the Tables folder (3).](../../images/ch01/01-04-08-tree.png)

This is how the server stores data: the server holds databases, a database holds schemas, and a schema holds tables. Now we have walked along this path ourselves: **server** `PostgreSQL@localhost` → **database** `postgres` → **schema** `public` → **tables**.

- **Databases** are the databases on this server. Only one is visible, `postgres`, because we did not tick **Show all databases**: DBeaver shows only the database we named in the connection.
- **Schemas** are the schemas. A schema is like a department in an archive: one database can be divided into several schemas, and tables live in schemas. Every new database has the `public` schema. If we do not name a schema, everything is created in it.
- `postgres` and `public` are in bold. This means our notes will go exactly here for now. We will see this on the toolbar too.
- Inside `public` there are folders for the kinds of things a database stores. The main one is **Tables**. It has no **>** arrow, which means it is empty: the default database has no tables. Our tables will appear in our own database. **Views** are saved questions; we will come to them later. **Indexes** are tables of contents that speed up searches. **Functions** are functions, ready-made actions. We do not need the other folders yet.
- Below `public` there are more folders of the database, among them **Extensions**, the extensions switched on in this database. PostGIS will arrive here when we switch it on in our own database.

None of the folders in `public` has an arrow: the schema is empty. This is the honest picture of a new server.

## We open a sheet for notes

Notes are written in the SQL editor. We select the `PostgreSQL@localhost` line in **Connections**, click **SQL ▾** on the toolbar and choose **New SQL script** from the menu. The keyboard shortcut `^]` (Control and the right square bracket) does the same.

![Fig. 9. The SQL menu (1): New SQL script (2).](../../images/ch01/01-04-09-sql-menu.png)

A tab has opened in the work area, and the window has changed noticeably:

![Fig. 10. The SQL editor: transaction buttons and Auto mode (1), where the note will go (2), the sheet tab (3), the Execute SQL query button (4), the sheet for notes (5).](../../images/ch01/01-04-10-editor.png)

We go through it by number.

**1. Commit, Rollback and Auto.** These buttons control how changes are saved in the database. Commit and Rollback are pale because the box says **Auto**: every change is saved at once. Right now we change nothing and only ask questions, so we will come back to them later.

**2. Where the note will go.** `PostgreSQL@localhost` and `public@postgres`: to this server, to the `postgres` database, to the `public` schema. These are the same `postgres` and `public` that are in bold in the tree. If one day the server answers "no such table", this is the first place to look: perhaps the note went to the wrong database.

**3. The sheet tab.** `<PostgreSQL@localhost> Script`. In the angle brackets is the name of the connection: the sheet knows where to send what we write. The window title repeats the same address.

**4. Execute SQL query.** The orange triangle is the main button of the editor: it sends the server the note where the cursor is. If we hover the mouse over it, DBeaver shows its name and shortcut: **Execute SQL query (⌘↩)**, that is, Command and Return. On Windows and Linux it is Control and Enter [2]. Below it are a few more buttons, whose names also appear on hover. We will need two of them. **Execute SQL in new tab** runs the note and shows the answer in a new tab. **Execute SQL script** runs all the notes on the sheet in turn.

**5. The sheet.** The large area where we write our notes.

## The first note

We click on the sheet and type one line:

```sql
SELECT 1 + 1;
```

We go through it word by word:

- `SELECT` asks the server to show something. Almost every question to a database starts with this word.
- `1 + 1` is what we ask to see. It is not data from a table yet, just an expression, because we have no tables.
- `;` ends the note, like the full stop at the end of a sentence. It tells DBeaver where one note ends and the next begins [2].

Before running it, we try to guess the answer. The habit of predicting first and checking afterwards is the best way to learn. When the answer matches, we know we have understood. When it does not, we can see at once where we went wrong.

We put the cursor on the line and press `⌘↩`. A panel with the answer opens under the sheet:

![Fig. 11. The first answer: the note (1), the same note above the answer (2), the answer as a table with the column ?column? and the value 2 (3), the Grid, Text and Record views (4), the summary line (5).](../../images/ch01/01-04-11-first-result.png)

The answer is 2, of course. But more important than the two is the form of the answer: **it is a table**. One row (its number `1` is on the left) and one column. The server answers every `SELECT` question with a table, even when the answer is a single number. This is one of the main ideas of the whole book: since the answer is always a table, we can ask it something again, and this is how complex queries are built.

We look at the answer more closely.

- **The green text above the table** (2) is the note this answer came from. It is a handy way to check that what ran is what we wanted.
- **`?column?`** (3) is the column name. We did not tell the server what to call the result, so PostgreSQL put in a placeholder name. The question marks mean exactly that: "I do not know what to call it".
- **`123`** in front of the name is a DBeaver icon: this column holds numbers.
- **Grid, Text, Record** (4) are three ways to show the same answer. **Grid**, an ordinary grid, is open now.
- **The summary line** (5): `1 row(s) fetched - 0.004s` means one row was received and the server answered in 4 thousandths of a second; then come the date and time. This line is worth reading after every query. It is the first to warn us if we got a different number of rows from the one we expected.
- **Value** on the right repeats the value of the selected cell. This helps when the text does not fit in the cell.
- The **200** box under the table is how many rows DBeaver fetches from the server at a time. It does not matter now, but we will remember it when a table has tens of thousands of rows.

## We give the column a name

We go to a new line and write a second note:

```sql
SELECT 1 + 1 AS answer;
```

`AS` gives the result a name. We ask: "show 1 + 1 under the name `answer`". We write names in Latin letters, without spaces.

We leave the cursor on the second line and press `⌘↩` again. The value is the same, 2, but the column is now called `answer`.

We notice two things. First: there are now two notes on the sheet, but the server ran only one, the one where the cursor was. Above the answer, in green, it says `SELECT 1 + 1 AS answer`. Second: DBeaver colours the note. The SQL words (`SELECT`, `AS`) are blue, the name `answer` is another colour, and the numbers are white. If a word has not turned blue, it probably has a typo: the colour points to the error even before we run the note.

## The server tells us about itself

The third note:

```sql
SELECT version();
```

Here is something new: `version()` is a **function**. A function is a ready-made action that the server can perform by itself. The brackets after the name mean "run it". The function `version()` returns a line of text about the server [3].

Cursor on the third line, `⌘↩`:

![Fig. 12. The answer to version(): a column with text (1), the full text in the Value panel (2).](../../images/ch01/01-04-12-version.png)

The `version` column has the **`A-Z`** icon: it holds text. Now we have seen both icons, `123` for numbers and `A-Z` for text. The text is long and does not fit in the cell, so here it is in full:

```text
PostgreSQL 18.7 (Postgres.app) on aarch64-apple-darwin23.6.0, compiled by Apple clang version 15.0.0 (clang-1500.3.9.4), 64-bit
```

We read it part by part:

- **PostgreSQL 18.7** is the server version: 18 is the major version, and 7 is the number of the fix release within it.
- **(Postgres\.app)** is who built and packaged the server.
- **on aarch64-apple-darwin23.6.0** is the system the server was built for. Darwin is the core of macOS.
- **compiled by Apple clang…** is the program that turned the source code into a working program.
- **64-bit** is the bit width.

On Windows and Linux the line will be different, but it will start the same way: with the name and version of PostgreSQL. We have already seen the same line in the **Connection test** window (Fig. 6): DBeaver found out the server version in the same way.

## An error on purpose

Error messages are a programmer's main conversation partner. We learn to read them from the first day, while the errors are simple. We write a broken note in which the plus is missing its second number:

```sql
SELECT 1 +;
```

What will the server do: run half of it, say nothing, or say something? We guess, and then `⌘↩`.

![Fig. 13. The error: the icon by the line (1), the server message (2), the note (3) and the text the server received (4), the Go to Error button (5), line, column and character in the status bar (6).](../../images/ch01/01-04-13-syntax-error.png)

The server ran nothing and returned a message instead of a table. A note either runs whole or does not run at all. There is no "half".

We read the message (2) part by part:

- **`SQL Error [42601]`** is the error code. In PostgreSQL every error has a five-character code, and these codes follow the SQL standard. The first two characters are the error class: 42 covers errors in how a note is built or in access rights. Code 42601 is called `syntax_error` [4].
- **`ERROR: syntax error at end of input`**: the server read the note to the end, and it broke off where the server expected more.
- **`Position: 11`** is where the error is: the number of the character in the text the server received.

We can see on the right (4) which text the server received: `SELECT 1 +`, **without the semicolon**. DBeaver removes the semicolon before sending, because it uses it to split the sheet into notes. `SELECT 1 +` has ten characters, spaces included, so the eleventh is right after the plus. That is exactly where the server expected the second number.

DBeaver shows where the error is by itself: a red triangle by the line (1) and a red wavy line under the end of the line. The **Go to Error** button (5) puts the cursor right there. The status bar (6) shows `4 : 12 : 67`: the cursor is on line 4, in column 12, and this is the 67th character from the start of the sheet.

The broken note has done its job. We delete this line, so that only working notes stay on the sheet.

## We save the sheet

While the sheet is not saved, its tab shows a white dot. We open the **File** menu in the top bar of the screen:

![Fig. 14. The File menu: Save (1) and Save As (2). The screenshot was taken after saving, so Save is already pale.](../../images/ch01/01-04-14-file-menu.png)

**Save** (`⌘S`) saves the sheet. **Save As** saves a copy under another name in another place. We need **Save**. After it, the white dot on the tab turns into a cross, and the **Save** item itself turns pale: there is nothing more to save. If a **Save as file** window opens, offering to save the file in another folder, we do not need it: we click **Cancel** and check whether the white dot has gone.

Where is our sheet? In the **Files** panel we open the **Scripts** folder:

![Fig. 15. The Scripts folder: the file Script.sql (1), its connection PostgreSQL@localhost (2).](../../images/ch01/01-04-15-scripts.png)

This is the file `Script.sql`. It holds our three notes as plain text: such a file can be opened in any text editor. Its **DataSource** column shows `PostgreSQL@localhost`: the sheet remembers which server its notes are addressed to, and next time it goes straight there.

## Programmer's tricks

Before every run we guess the answer: how many rows will come, which columns, which numbers. It takes a second and catches errors better than any check.

After every query we look at the `row(s) fetched` summary line. If we expected one row and got zero or a thousand, something is wrong, even if the answer looks fine.

We look up an error by its code, not its text. The text of a message varies and is even translated into other languages, but the code stays the same. This is why the PostgreSQL documentation itself advises programs to check the code, not the text [4]. A search for `42601 postgresql` finds the answer faster than a search for a phrase from the message.

There is a padlock on the toolbar. If we hover over it, DBeaver shows a hint: **Make PostgreSQL@localhost read-only**. Through a read-only connection we can ask questions but cannot change anything. At work with an important database, this is good insurance against an accidental mistake.

## Worth knowing

On the Mac where the book's screenshots were made, the `version()` line says `aarch64`, the name of the architecture of Apple processors (M1 and later). But this Mac has an Intel Core i9 processor, and the system calls itself `x86_64`. The puzzle has a simple answer. The server file in Postgres\.app contains two programs at once, one for Intel and one for Apple; the `file` command shows "universal binary with 2 architectures". The computer runs the one that suits its processor. But the line for `version()` is written into the program once, when it is built, and it kept the mark of the machine it was built on. The lesson: `version()` reliably shows the PostgreSQL version, but its text is not worth parsing for anything more. The PostgreSQL documentation directly advises programs to take the version number from another place, `server_version_num`, rather than parse this line [3].

## Possible errors

**Test Connection says the connection was refused.** DBeaver knocked on door 5432, and nobody is behind it: the server is not running. On a Mac we open Postgres\.app and check that the server is **Running**; otherwise we click **Start**. On Windows we open the **Services** app, find the service `postgresql-x64-18` and click **Start**. On Linux we start the server in Terminal with the command `sudo systemctl start postgresql`. Whether the server is running is shown, on Windows and Linux, by the command `pg_isready`: if it is waiting for questions, it answers `accepting connections`. Then **Test Connection** again.

**We clicked Don't Allow in the Postgres\.app window.** Then DBeaver is not let in without a password. As the window itself says, the permission can be changed later in the Postgres\.app settings.

**The driver does not download.** **Download** needs the internet. We connect to the network and click **Test Connection** again.

**The wrong note ran.** `⌘↩` runs the note under the cursor. We put the cursor on the right line and check the green text above the answer.

**A Save as file window opened when saving.** This window saves a copy of the sheet in another place, and we do not need a copy. We click **Cancel**. If the white dot on the tab is still there, we choose **File → Save** from the menu.

## What we understood

A connection is the saved address of a server: the computer (Host), the door (Port), the database (Database) and the name (Username). DBeaver talks to the server through a JDBC driver, an interpreter it downloads on the first connection. The connection tree shows the path server → database → schema → tables. We write notes on a sheet in the SQL editor. `⌘↩` runs one note, the one where the cursor is. The answer to `SELECT` always comes as a table. `AS` gives a column a name, and `version()` is a function that tells us about the server. If a note is broken, the server runs nothing and answers with a message giving the code, the text and the place of the error. The sheet is saved in the **Scripts** folder as an ordinary `.sql` file. Any client connects to any PostgreSQL server in the same way: it needs the same four things – the computer, the port, the database and the name.

## Three questions

**1. Which four pieces of information does DBeaver need to find the server and get in?**

:::{dropdown} Answer
Host, the server's computer (for us `localhost`); Port, the door (`5432`); Database, the database (`postgres`); Username, the name we enter under (`postgres`). On Windows and Linux a password is added to the name.
:::

**2. There are three notes on the sheet, and the cursor is on the second. We press `⌘↩`. What runs, and how do we check it?**

:::{dropdown} Answer
Only the second note, the one where the cursor is. We can check it by the green text above the answer: it shows the note the answer came from.
:::

**3. Why was the column called `?column?` in the first answer, and how do we give it a name?**

:::{dropdown} Answer
We did not name the result, so PostgreSQL put in a placeholder name. The word `AS` gives a name: `SELECT 1 + 1 AS answer;`.
:::

## Warm-up

Three tasks on what we already know and will need in all our future work.

**4. We have closed the Postgres\.app window. Is the server still running, and can we ask it a question now?**

:::{dropdown} Answer

Yes. The Postgres\.app window is only a control panel. The server keeps running in the background until we stop it with the **Stop** button.
:::

**5. The DBeaver window no longer looks as usual: panels have disappeared or stretched. How do we return it to how it first looked?**

:::{dropdown} Answer

Through the menu **Window → Reset Perspective**. A single panel we closed can be brought back from the same **Window** menu by clicking its name.
:::

**6. Why does the server find a row by its values and not by a number, as in Excel?**

:::{dropdown} Answer

A table in a database has no row numbers, and the order of the rows means nothing. A row is pointed to by its values: in the table of 112 calls, by the date, the municipality, the locality and the incident type together.
:::

## Sources

1. DBeaver, the project repository on GitHub (README: DBeaver is written in Java and connects to databases through JDBC) – https://github.com/dbeaver/dbeaver (checked 13.12.2026).
2. DBeaver Documentation, "SQL Execution": running the note under the cursor, the ";" delimiter – https://dbeaver.com/docs/dbeaver/SQL-Execution/ ; "Create connection" – https://dbeaver.com/docs/dbeaver/Create-Connection/ (checked 13.12.2026).
3. PostgreSQL Documentation, "System Information Functions and Operators": the function `version()` – https://www.postgresql.org/docs/18/functions-info.html (checked 13.12.2026).
4. PostgreSQL Documentation, "Appendix A. PostgreSQL Error Codes": code 42601 `syntax_error`, class 42 – https://www.postgresql.org/docs/18/errcodes-appendix.html (checked 13.12.2026).
