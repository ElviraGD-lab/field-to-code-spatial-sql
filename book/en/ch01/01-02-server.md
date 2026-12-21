---
title: "Lesson 1.2. Installing the server"
---

The lesson has one idea: the server is a program without the usual window. It runs in the background and waits for questions. We will install it, switch it on and learn how to tell that it really is working.

## What we already know

**What we already have.** We know how a database works. It is an archive with an archivist. The archivist is the PostgreSQL server: it stores the data, looks after it and answers questions. We pass it questions as notes written in SQL, through a client: the window where we write the note and read the answer. The answer always comes as a table, and the server finds the row we want by its values, not by a number.

**What we cannot do yet.** Ask a single real question: there is no server on our computer, so there is nobody to hand the note to.

**What we do today.** We move the archivist into our own computer: we install the PostgreSQL server together with PostGIS and learn how to check that it is running.

## What exactly we install

We install two things, and it is important not to mix them up.

- **PostgreSQL** is the server itself, our archivist. It keeps the data and answers questions.
- **PostGIS** is an add-on to the server. Add-ons like this are called extensions. PostGIS teaches PostgreSQL to understand points, lines and polygons. Without it the server knows numbers, text and dates, but has no idea what the coordinates of a tower or the outline of a forest are.

An extension is switched on in two steps. First its files are installed on the computer next to the server. We do that today. Then an SQL command switches it on in the database where we need it. We will do that once we have our own database. It is like a dictionary we have bought and put on the shelf: it is already in the house, but we start using it when we open it.

We take **PostgreSQL 18 with PostGIS 3.6**. Every server answer in this book was obtained on this version. PostgreSQL 19 came out in November 2026, but it is very new, and for learning we need the version on which everything has been checked.

## The server's door: the port

There is one new word we cannot do without.

The server runs in the background and waits for questions. But how does a client find it? Many programs run on one computer at the same time, and every program that expects visitors gets its own numbered door. This number is called the **port**. The PostgreSQL door is usually number **5432**.

When we connect DBeaver to the server, we will tell it: the server is on this same computer, door 5432. That is how the client finds the archivist.

This gives a simple rule: only one server can work behind one door. If another PostgreSQL is already installed on the computer and holds door 5432, a second one cannot take it. There is more on this in "Possible errors".

## On Mac: Postgres\.app

On a Mac the easiest choice is Postgres\.app. It is an ordinary application that already contains both the PostgreSQL server and PostGIS. It runs on any Mac, with an Intel processor or with Apple Silicon, from macOS 10.15 on.

**1. Download.** We open the download page:

```text
https://postgresapp.com/downloads.html
```

At the top of the page is the new Postgres\.app 3.0 with PostgreSQL 19. We do not take it. Further down we find the line **v2.9.7, PostgreSQL 18** and download the file `Postgres-2.9.7-18.dmg`, about 123 MB. It contains PostgreSQL 18.7 and PostGIS 3.6.3 [1].

**2. Move it to Applications.** We open the downloaded `.dmg` file. The window shows the Postgres\.app elephant icon and the Applications folder. We drag the elephant onto the folder. This puts the application where all programs live on a Mac, and it will start from there [5].

**3. Start it and click Initialize.** We open Postgres\.app from the Applications folder. The first time, it offers an **Initialize** button. We click it.

What happens at this moment? Postgres\.app creates the folder where the server will keep its data, sets up a few system databases in it and starts the server. On a Mac this folder is here:

```text
~/Library/Application Support/Postgres/var-18
```

`~` is our home folder, and `var-18` means "data of the version 18 server". We remember the path so that we know where it is, and then we never go there again. Only the server is in charge of this folder, like the archivist in the store room.

**4. Look at the window.** This is what we see when the server is running:

![Fig. 1. Postgres\.app: the server is running, Running (1); the Stop and Start buttons (2).](../../images/ch01/01-02-00-postgres-app.png)

We read the window part by part.

- On the left is `PostgreSQL 18`, and under it `Port 5432 – v18`. This is our server: version 18, door 5432.
- In the middle is **Running** with a green tick. The server is working and waiting for questions.
- On the right are the **Stop** and **Start** buttons. Stop stops the server, and Start starts it again. Right now Start is pale, because the server is already running.

Postgres\.app is neither the server itself nor a client. It is a switch and an instrument panel: it starts and stops the server and shows what state it is in. We will ask our questions through a client, DBeaver.

On a Mac no password is needed: Postgres\.app lets programs on the same computer in without one. But when a new program connects to the server for the first time, Postgres\.app asks us for permission. We will see this when we connect DBeaver to the server.

## On Windows: the EDB installer

On Windows the server is installed with the official installer from the company EDB [5]. We describe this path from the documentation: we have not gone through it on our own computer.

1. We open the page `https://www.enterprisedb.com/downloads/postgres-postgresql-downloads` and download PostgreSQL 18 for Windows x86-64.
2. We run the installer. In the **Select Components** window we leave everything as it is. The server and Stack Builder are already ticked. Stack Builder is a helper that installs add-ons.
3. In the **Password** window we choose a password for the user `postgres` and **write it down**. `postgres` is the main user of the server and may do anything. On Windows DBeaver cannot connect to the server without this password.
4. We leave the port as `5432` and the language (locale) at its default.
5. In the last window we leave the box that starts **Stack Builder** ticked and click **Finish**.
6. In Stack Builder we choose our PostgreSQL 18 server from the list, open the **Spatial Extensions** section, tick PostGIS for PostgreSQL 18 and go through the installation to the end. This puts the PostGIS files next to the server [3].

On Windows the server runs as a system service. It starts by itself together with the computer, and it has no separate switch window.

## On Linux (Ubuntu, Debian)

On Linux the server is installed from the official PostgreSQL package repository [2]. We also describe this path from the documentation, without testing it on our own computer. We run all the commands in Terminal.

First we add this repository:

```bash
sudo apt install -y postgresql-common
```

```bash
sudo /usr/share/postgresql-common/pgdg/apt.postgresql.org.sh
```

Here is what they do. `sudo` runs a command with administrator rights, so the system asks for a password. `apt install` installs a package, and `-y` stops it from asking "are you sure?". `postgresql-common` is a small package of shared PostgreSQL tools. The second command runs a script from this package that adds the official repository, where the latest versions of PostgreSQL and PostGIS are kept.

Now we install the server and PostGIS:

```bash
sudo apt install -y postgresql-18 postgresql-18-postgis-3
```

We check that the server is running and at which door it waits:

```bash
pg_lsclusters
```

The command shows one line for each server on the computer: the version `18`, the name `main`, the port and the status `online`. If the computer already had another PostgreSQL and door 5432 is taken, the new server takes the next free door, `5433`. Then, in the lesson on the connection, we write `5433` in the port field.

`postgresql-18` is the version 18 server, and `postgresql-18-postgis-3` is PostGIS for it. After installation the server starts by itself as a system service.

We set a password for the main user `postgres`. DBeaver will need it:

```bash
sudo -u postgres psql -c '\password postgres'
```

`sudo -u postgres` runs the command as the system user `postgres`. `psql` is the command-line client: a window to the server just like DBeaver, only without windows – the notes are typed as text straight into Terminal. `-c` runs one command and exits. `\password postgres` sets the password of the user `postgres`; the command asks for the password twice. We write it down.

PostGIS from this repository may be newer than 3.6. For our lessons this does not matter.

## How to tell that the server is running

This is the key part of the lesson. The server has no window where it is "open", the way a document is. So how do we know it is there?

- **On Mac** we look at the Postgres\.app window: **Running** with a green tick.
- **On Windows and Linux** the server runs as a service and starts by itself together with the computer.

Now a thought experiment. We close the Postgres\.app window with its cross, without clicking Stop. Is the server running? Yes. We closed only the instrument panel. The archivist is still sitting in the store room waiting for notes. Only the **Stop** button stops the server.

After the Mac restarts, it is worth opening Postgres\.app and taking a look. If it does not say Running, we click **Start**.

We will get the final proof when the server answers our first note from DBeaver.

## Programmer's tricks

We write down the server version and the port: PostgreSQL 18, port 5432. Whenever something will not connect, these are the first things to check: is the server running, and which door is it behind?

One server is enough for everything. One server can hold any number of databases, and a new project gets a new database, not a new server. Two PostgreSQL servers on one computer are a common source of confusion: they fight over door 5432.

We do not go into the server's data folder (`var-18`) and we touch nothing there. Everything we need to do with the data, we do with commands through a client.

## Worth knowing

The PostgreSQL symbol is an elephant, and it has a name: Slonik [4]. The idea came up in an exchange between the developers. One of them suggested an animal for the logo, asked what about an elephant, and in the same message recalled Agatha Christie's novel *Elephants Can Remember*. An elephant that forgets nothing is a good symbol for a program that keeps data for years.

That is why Postgres\.app greets us with an elephant too.

## Possible errors

**Port 5432 is already taken.** Postgres\.app reports that it cannot start the server because door 5432 is taken. This means another PostgreSQL is already running on the computer, for example one installed earlier in a different way. First we find out where it comes from and stop it. Two servers cannot share one door.

**On Windows, the password of the user `postgres` is forgotten.** Without it DBeaver cannot connect. The simplest fix is to reinstall the server while it holds none of our data yet, and to write the password down this time.

**On Linux, `Unable to locate package postgresql-18`.** The system did not find the package, which means the official repository was not added. We repeat the first two commands and install the server again.

**On Linux DBeaver connects but sees the old server.** There are two PostgreSQL servers on the computer, and the new one took door `5433`. We look up the port with the command `pg_lsclusters` and write it in the connection.

## What we understood

The PostgreSQL server is a program without the usual window. It runs in the background, keeps its data in its own folder and waits for questions at door number 5432, the port. PostGIS is an extension that teaches the server to understand geometry. We installed its files today, and we will switch it on when we create our own database.

On a Mac, Postgres\.app controls the server: Running means it is working, and Stop and Start are the switch. Closing the window does not stop the server. This is how a PostgreSQL server is installed and checked on any computer: only the installer and the way to switch it on change.

## Three questions

**1. How is PostgreSQL different from PostGIS?**

:::{dropdown} Answer
PostgreSQL is the server itself: it keeps the data and answers questions. PostGIS is an extension, an add-on to the server that teaches it to work with points, lines and polygons. Today we installed its files, and we will switch it on in our own database.
:::

**2. Why does a client need to know the port number?**

:::{dropdown} Answer
Many programs run on a computer, and each one that expects visitors listens at its own numbered door. The port tells the client which door to knock on. For PostgreSQL it is usually 5432.
:::

**3. We closed the Postgres\.app window. Can we ask the server a question now?**

:::{dropdown} Answer
Yes. The Postgres\.app window is only an instrument panel. The server keeps running in the background until it is stopped with the Stop button.
:::

## Warm-up

Three tasks on what we already know and will need in every note we write.

**4. Which three parts make up a note that finds one number in a table, and what does each part do?**

:::{dropdown} Answer

`SELECT` says what to show (which column), `FROM` which table, and `WHERE` which rows to take (the condition). For example: `SELECT incidents FROM calls_112 WHERE …`.
:::

**5. Why does the note say `'Lena'`, and not `'LENA'` or `Lena`?**

:::{dropdown} Answer

Text goes in single quotes, and the server compares it letter for letter. In the data the municipality is written `Lena`, with a capital first letter, so `'LENA'` finds nothing. And without quotes the server takes the word for the name of a column.
:::

**6. What joins the conditions when a row must meet all of them at once?**

:::{dropdown} Answer

With the word `AND`: `WHERE incident_date = '2018-10-28' AND municipality = 'Lena'`. A row passes only if all the conditions are true.
:::

## Sources

1. Postgres\.app, "Downloads" – https://postgresapp.com/downloads.html (checked 12.12.2026).
2. PostgreSQL, "Linux downloads (Ubuntu)" – https://www.postgresql.org/download/linux/ubuntu/ (checked 12.12.2026).
3. PostGIS, "Installing PostGIS on Windows" and "Installing PostGIS on Ubuntu" – https://postgis.net/documentation/getting_started/install_windows/ ; https://postgis.net/documentation/getting_started/install_ubuntu/ (checked 12.12.2026).
4. PostgreSQL Wiki, "Logo" – https://wiki.postgresql.org/wiki/Logo (checked 12.12.2026).
5. *Introduction to PostGIS*, "Installation" – https://postgis.net/workshops/postgis-intro/installation.html (checked 20.12.2026).
