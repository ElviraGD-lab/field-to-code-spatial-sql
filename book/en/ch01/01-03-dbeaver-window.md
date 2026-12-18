---
title: "Lesson 1.3. How the DBeaver window works"
---

We will work in DBeaver for the whole book, so today we take our time and look at how it is built. The idea of the lesson: the DBeaver window only looks cluttered with buttons. In fact it is made of a few parts, and each part has its own job. Once we know what is where and why, the program stops being frightening. We will make the connection to the server and write the first note right after this, once the window feels familiar.

## What we already know

**What we already have.** The PostgreSQL server is installed on our computer, together with the PostGIS files. It runs in the background and waits for questions at door number 5432, the port. The server has no window: we talk to it through a client, the window where we write notes in SQL and read the answers. The answer always comes as a table.

**What we cannot do yet.** Talk to the server: we do not have a client yet.

**What we do today.** We install the client, DBeaver, and take a calm look at its window: which parts it is made of and what each one is for.

## What DBeaver is

DBeaver is a client program for databases. In it we write notes in SQL, send them to the server and look at the answers. It is free (the Community edition), looks the same on Mac, Windows and Linux, and can talk not only to PostgreSQL but to dozens of other databases: SQLite, MySQL, Oracle, SQL Server and more. This is why it is a common sight at workplaces in companies. Once we have learnt DBeaver, we can work with any database we meet at work.

We note the main point straight away: DBeaver does not store data. The data are on the server. DBeaver stores only our connections (how to find the server) and the texts of our notes. If we close DBeaver, the server keeps running and the data stay where they are.

## Installing DBeaver

**1. Download.** We open the download page:

```text
https://dbeaver.io/download/
```

We take **DBeaver Community**, version 26.3.0 [1]. All the screenshots in the book were made with it.

**2. Choose the file for our computer.**

- **Mac.** There are two files here: one for Apple Silicon processors and one for Intel. We can see which processor we have in the Apple menu → **About This Mac**, in the **Chip** line (Apple M1, M2…) or the **Processor** line (Intel).
- **Windows**: the EXE installer.
- **Linux**: the DEB package (Ubuntu, Debian) or the RPM package (Fedora).

**3. Install.** On a Mac we open the downloaded file and drag DBeaver into the Applications folder – that is how any program is installed on a Mac. On Windows and Linux we install it like any other program.

**4. First start.** On the very first start DBeaver may open the **Configure DBeaver** setup wizard: a few pages with a **Next** button. On the language page we leave **English**, so that the names on the screen match the book. On the last page we untick the sample database and the Tip of the day. We do not need the sample database, because we will have our own. We leave everything else as it is. If the wizard does not appear, that is fine: DBeaver goes straight to the main window.

## The whole window

Here is the main DBeaver window right after installation. There are no connections yet, so much of it is empty and pale. We go through it by number.

![Fig. 1. The main DBeaver window: title bar (1), the Toolbar (2), the Connections panel (3) with the Projects tab next to it (4), the Files panel (5), the work area (6), panel buttons (7), status bar (8), search (9).](../../images/ch01/01-03-01-window-parts.png)

If we have worked in QGIS, the layout will feel familiar. QGIS has the Browser and Layers panels on the left and the map in the middle. DBeaver also has panels with lists on the left and a work area in the middle. Only instead of a map, the work area opens tabs where we write our notes.

**1. Title bar.** Right now it shows only `DBeaver 26.3.0`. Once we start working, it will show the name of the connection and the name of the file with our notes. This way we can always see where we are.

**2. Toolbar.** A row of buttons for the most common jobs. From left to right:

- **Plug with a plus: New Database Connection** creates a connection to a server. We start with it when we connect DBeaver to the server.
- **Three pale plugs** are the connection buttons: connect to the server, reconnect, disconnect. They are pale because there is nothing to connect to yet.
- **SQL ▾** opens the editor for notes. It will work once there is a connection.
- **Speedometer: Dashboard** is a panel with live charts of the load on the server. Without a connection it has nothing to show (more on this below).
- **Blocks: Database Tasks** is the list of tasks DBeaver can run by itself (exporting, a copy of the database).
- **Padlock**: pale, because it also belongs to working with a connection. We come back to it when we connect DBeaver to the server.
- **Magnifying glass ▾**: search.

The set of buttons is not fixed. When we open the note editor, new buttons for it appear on the toolbar.

**3. Connections: the list of connections.** This is the main DBeaver panel. Each line in it is one server and one database that DBeaver knows how to connect to. Right now the list is empty. The **Filter connections by name** box searches the list, which will help once there are many connections. Through this panel we will go inside a database and look at how it is built: schemas, tables, columns. (The DBeaver documentation calls this panel Database Navigator; on screen it says Connections.)

**4. Projects.** The neighbouring tab of the same panel. DBeaver groups connections and note files into projects, as if into folders. We already have one project, which DBeaver created by itself: **General**. This one project is enough for the whole book.

**5. Files: what is in the project.** The panel under Connections shows what the General project holds. There are four folders here:

- **Scripts** is where DBeaver puts the files with our notes. This is the main folder for us.
- **Bookmarks** are bookmarks to useful places in the database.
- **Diagrams** are drawings of tables and the links between them. We will need them later, when there are several tables.
- **Dashboards** are saved chart panels. We will not need them in the book.

The **DataSource** column will show which connection a file belongs to.

**6. Work area.** The largest part of the window. Right now it is empty, and DBeaver uses it to show the most common keyboard shortcuts. For example, **New Database Connection ^⇧N**: the symbol ^ is the Control key, and ⇧ is Shift. When we open the editor, a tab for notes will appear here, with the server's answers under it.

**7. Panel buttons.** Every panel has two buttons on the right of its title. **—** minimises the panel, **□** maximises it to the whole window, and a second click puts it back. The cross on a tab closes the panel.

**8. Status bar.** `CET` is the computer's time zone, and `en` is the language. Once we connect to a database, details of the connection will appear here.

**9. Search** at the top right is one more way into DBeaver's search.

## An experiment: we click a button

The best way to understand a program is by hand. We click two buttons on the toolbar and see what happens.

We click the **speedometer** (Dashboard). DBeaver answers with a window:

![Fig. 2. Dashboard without a connection: "Cannot open dashboard - no database connection selected.".](../../images/ch01/01-03-02-dashboard-no-connection.png)

"Cannot open dashboard - no database connection selected." means the panel cannot open because no connection is selected. This is not a fault but an honest answer: the charts need a server, and there is no connection yet. We click **OK**.

We click the **blocks** (Database Tasks). A new panel appears in the window:

![Fig. 3. The Database Tasks panel: the tasks on the left (Name, Last Run, Last Result, Type), and on the right when they ran and with what result.](../../images/ch01/01-03-03-database-tasks.png)

We have not created any tasks, so the tables are empty. We will do this kind of work with commands, which are clearer and easy to repeat. We close the panel with the cross on the **Database Tasks** tab.

What the experiment taught us: many buttons open new panels or windows. Nothing can be broken this way. If something extra appears, we close it with the cross on its tab, and the window is clean again. And if we close a panel we need by mistake, we bring it back through the **Window** menu in the top bar of the screen:

![Fig. 4. The Window menu: the Connections, Projects, Files and Database Tasks panels; below them Show View, Customize Perspective, Reset Perspective, Preferences.](../../images/ch01/01-03-04-window-menu.png)

The middle of the menu lists the panels. The ones open now have a tick: for us that is **Connections** and **Files**. Clicking a panel without a tick opens it again. **Show View** leads to the full list of all DBeaver panels [2]. And **Reset Perspective** returns the whole window to the way it looked right after installation, in case we get completely lost among the panels.

## Two settings before the first note

DBeaver has hundreds of settings, and right now we need two. Both serve one purpose: to make the text on the screen look the way it does in the book, and to stop the program getting in the way of our typing.

**1. Open the settings.** On a Mac, in the top bar of the screen on the left, the menu **DBeaver → Settings**. On Windows and Linux, the menu **Window → Preferences**. The **Preferences** window opens with a long tree of sections on the left. There is no need to search it by eye: there is a search box at the top for that.

**2. SQL words in capitals.**

1. In the search box we type `keyword`. The tree shrinks to a few lines.
2. We choose **Formatting** (under **SQL Editor**).
3. In the **Keyword case** line we choose **Upper**.
4. We click **Apply**. We do not close the window.

![Fig. 5. Search for keyword (1), the Formatting section (2), Keyword case: Upper (3), Apply (4).](../../images/ch01/01-03-05-pref-keyword.png)

What we did: we told DBeaver that SQL words are written in capitals. When DBeaver formats the text of a note itself, it follows this setting. The server does not care, but it is easier for us to read: the SQL words stand out at once and are not confused with the names of tables and columns. The example window under the settings shows what it looks like.

**3. Suggestions only when we ask for them.**

1. We delete `keyword` and type `completion` in the search box.
2. We choose **Code Completion** (under **SQL Editor**).
3. We untick **Enable auto activation**.
4. We click **Apply and Close**.

![Fig. 6. Search for completion (1), the Code Completion section (2), Enable auto activation unticked (3), Apply and Close (4).](../../images/ch01/01-03-06-pref-completion.png)

What we did: DBeaver no longer pops up a list of suggestions by itself while we type. For a beginner such suggestions get in the way: they appear in the middle of a word, and a stray Enter inserts the wrong thing into the text. When we need a suggestion, we call it ourselves with **Control + Space**.

## Programmer's tricks

If the window starts looking unfamiliar, with a panel gone or stretched, there is no need to hunt for it by eye. The **Window** menu knows all the panels and will bring any of them back, and **Window → Reset Perspective** returns the whole window to how it first looked.

The quickest way to find a setting is to search the **Preferences** window for one English word: `keyword`, `completion`, `font`. This finds a setting in seconds, even without knowing which section it is in.

The keyboard shortcuts DBeaver shows in the empty work area are worth learning. Working from the keyboard is faster than looking for buttons with the mouse.

## Worth knowing

DBeaver started in 2010 as the personal project of one programmer, who later became chief technology officer of the company DBeaver. At the time it was fashionable to name projects after animals, and so a beaver appeared in the name [3]. So two animals live at our workplace: the PostgreSQL elephant keeps and remembers, and the DBeaver beaver builds.

## Possible errors

**We closed the Connections panel.** The list of connections has disappeared. We bring it back through the menu **Window → Connections**.

**We clicked a button and a window appeared with the error "no database connection selected".** This is not a fault: the button needs a connection, and there is none yet. We click **OK** and carry on.

## What we understood

DBeaver is a client: it stores only connections and our notes, and the data live on the server. The DBeaver window is made of parts. At the top is the **Toolbar**. On the left are **Connections** (the list of connections, with the **Projects** tab next to it) and **Files** (the project folders, the main one being **Scripts**). In the middle is the work area, where the note editor will open. At the bottom is the status bar. The connection buttons are pale while there is no connection. Extra panels are closed with their cross, needed ones come back through the **Window** menu, and **Window → Reset Perspective** returns the window to how it first looked. The windows of other database clients are built the same way: a list of connections, a note editor and the answer as a table.

## Three questions

**1. What does DBeaver store, and what does the server store?**

:::{dropdown} Answer
DBeaver stores connections (how to find the server) and the files with our notes. The PostgreSQL server stores the data themselves. If we close DBeaver, the data stay on the server.
:::

**2. Why are the connection buttons and the padlock on the toolbar pale right now?**

:::{dropdown} Answer
They need a connection: connect, reconnect, disconnect, make the connection read-only. There is no connection yet, so they have nothing to work with. The New Database Connection button is active, and it is exactly where everything starts.
:::

**3. Where will DBeaver keep the files with our notes?**

:::{dropdown} Answer
In the General project, in the Scripts folder. We can see it in the Files panel.
:::

## Warm-up

Three tasks on what we already know and will need in all our future work.

**4. At which door – which port – does the PostgreSQL server wait for questions, and why does the client need to know this number?**

:::{dropdown} Answer

Usually 5432. A computer has many programs waiting for visitors, and each has its own numbered door. The port tells the client which door to knock on.
:::

**5. How do we know the server is running, on a Mac and on Linux?**

:::{dropdown} Answer

On a Mac, the Postgres\.app window shows **Running** next to the server. On Linux, the command `pg_lsclusters` in Terminal shows the server's line with its version, port and the state `online`.
:::

**6. We write a note that returns the number of "Caída de árbol" incidents in Campumanes on 28 October 2018.**

:::{dropdown} Answer

```sql
SELECT incidents
FROM calls_112
WHERE incident_date = '2018-10-28'
  AND municipality = 'Lena'
  AND locality = 'CAMPOMANES'
  AND incident_type = 'Caída de árbol';
```

The server returns a table with one row and one column: 2. All four conditions are needed: the date, the municipality, the locality and the type together point to one row.
:::

## Sources

1. DBeaver, "Download" – https://dbeaver.io/download/ (checked 12.12.2026).
2. DBeaver Documentation, "Application Window Overview" and "Views" – https://dbeaver.com/docs/dbeaver/Application-Window-Overview/ ; https://github.com/dbeaver/dbeaver/wiki/Views (checked 13.12.2026).
3. DBeaver, "How DBeaver Got Its Name: Story Behind The Scenes" – https://dbeaver.com/2024/10/24/how-dbeaver-got-its-name-story-behind-the-scenes/ (checked 12.12.2026).
