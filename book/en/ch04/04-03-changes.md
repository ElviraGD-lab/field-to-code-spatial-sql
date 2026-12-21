---
title: "Lesson 4.3. Changing data safely"
---

In a database we cannot point a finger at a cell: corrections and deletions apply to every row that fits a condition. Today we learn to change and delete rows so that we know in advance how many rows will change. And so that a mistake can be rubbed out, like pencil, until the change is saved.

## What we already know

**Where we are in the book.** Our goal is the database of the Pajares project, with a record sheet for every span of the line. So far the database has only grown: we loaded files, built tables and set rules. But a living database changes all the time. A new export of 112 calls arrives, and its rows have to be added. A typo turns up in a name, and it has to be corrected. Rows we do not need have to be removed. One careless change can spoil the data that all the record sheets rest on, and there will be nowhere to get them back from. Today we learn to change data the way companies do it: first a prediction, then the change, then a check, and only then the final "yes".

**What we already have.** The database has four linked tables with keys: the calls `calls_112`, the population `population`, the dictionary `municipality_codes` and the reference table of municipalities `municipalities`. We can create tables (`CREATE TABLE`), change their structure (`ALTER TABLE`), drop them (`DROP TABLE`, and with `IF EXISTS` only if the table exists), add rows (`INSERT`) and pick rows with a `WHERE` condition.

**What we cannot do yet.** Change what has already been written: correct a value in a row or delete some of the rows.

**What we do today and why.** We learn to correct and delete rows, and above all to do it so that a mistake can be undone. We need this every time new data or corrections come into the project database.

We write the notes in DBeaver on a new sheet for the `pajares` database (**SQL ▾ → New SQL script**). One note is one grey block and one press of `⌘↩`. Right below each block it says what the server answers. If the text on the sheet suddenly shifts to the right, it does not matter: the server ignores indentation. The text can be put back with `⌘Z` straight away, or later with `⌘A` and then `⇧⇥`.

## 1. Where will we learn to change data?

The task of the lesson is this. In the 112 data the localities are written in capital letters and in Spanish. The locality of Campumanes in Lena is written as `CAMPOMANES`. For the map we want to correct the spelling to the local one: `Campumanes`.

First we ask ourselves: where do we try this? We need the real calls table intact in all the lessons that follow. If we make a mistake in it, it will be hard to put everything back. So we will learn on a **working copy**, a separate table into which we copy the Lena calls. At work people do the same: they try things on a copy first.

We call the copy `calls_lena`. And here is the first difficulty: a table with this name may be left over from earlier exercises. Then the note "create the table `calls_lena`" will end with the error `relation "calls_lena" already exists`, code `42P07`, and the lesson will not go on.

**First thought:** open the list of tables and look.

We could, but eyes make mistakes, and the lesson must work for everyone, whatever they did before. It is more reliable to tell the server: "drop the table **if it exists**". If there is no table, the server does nothing, and there is no error. We do not need the old practice table: we are about to create the copy again.

```sql
DROP TABLE IF EXISTS calls_lena;
```

- `DROP TABLE calls_lena`: "remove the table `calls_lena`" together with all its rows. This cannot be undone.
- `IF EXISTS`: only if it exists. Without these words the server would answer with an error if the table did not exist.

DBeaver asks again in the **Execute drop queries** window: we do not tick the box and click **OK**. The answer is `Updated Rows 0`. If the table did not exist, the **Output** panel may open at the bottom with the message `table "calls_lena" does not exist, skipping`. This is not an error but an explanation from the server.

This note works the same whether the table exists or not. It can be run as many times as we like. We will come back to this idea at the end of the lesson.

Now we create the copy. A new form of note, "create a table from the answer of a query":

```sql
CREATE TABLE calls_lena AS
SELECT *
FROM calls_112
WHERE municipality = 'Lena';
```

- `CREATE TABLE calls_lena AS`: "create the table `calls_lena` just like the answer of the note below".
- `SELECT * FROM calls_112 WHERE municipality = 'Lena'`: all the columns (`*`) of all the Lena rows.

`Updated Rows 584`. The copy got the columns and the rows, but not the keys and rules: a copy is simply a table with data. At the bottom right DBeaver shows a message about a command that changes the structure of the database; it can be closed.

We check the copy against the source: rows and incidents.

```sql
SELECT count(*), sum(incidents)
FROM calls_lena;
```

`584` and `617`, as Lena has in the calls table.

## 2. How do we tell the server which rows to correct?

**First thought:** as in Excel, find the cell with CAMPOMANES, click it and type a new value.

But in a database we cannot point a finger at a cell: rows have no fixed place. Rows, as we know, are found only by their values. So to correct them too, we **describe** which rows to change: "where the locality is written as CAMPOMANES". And the server changes **all** the rows that fit this description.

It is like an announcement over the school loudspeaker: "All pupils of 5B, please go to the gym." The head teacher does not call each pupil by name, but describes who must come, and everyone who fits the description comes. If the description is wrong, the wrong pupils come.

We look at which localities our copy has and how many rows each has. We take the six most frequent:

```sql
SELECT locality, count(*)
FROM calls_lena
GROUP BY locality
ORDER BY count(*) DESC
LIMIT 6;
```

| locality | count |
|---|---|
| [NULL] | 185 |
| POLA DE LENA | 63 |
| CAMPOMANES | 32 |
| SOTIELLO | 24 |
| MUÑÓN FONDERO | 19 |
| VILLALLANA | 18 |

Most rows have no locality (185), then come Pola de Lena (63), then our Campumanes (32).

Before changing anything, we ask ourselves: how many rows are we about to change? A count with **the same condition** as in the correction gives the answer. We call this a **prediction**:

```sql
SELECT count(*)
FROM calls_lena
WHERE locality = 'CAMPOMANES';
```

`32`. If after the correction the server says it changed a different number of rows, our condition describes rows other than the ones we thought.

Now the correction note itself. It reads like a sentence: "change the table, write this value into the column, where the condition holds":

```sql
UPDATE calls_lena
SET locality = 'Campumanes'
WHERE locality = 'CAMPOMANES';
```

- `UPDATE calls_lena`: "change the table `calls_lena`"; the word `update` means to bring something up to date.
- `SET locality = 'Campumanes'`: "write the value Campumanes into the column `locality`". Here the sign `=` means "write".
- `WHERE locality = 'CAMPOMANES'`: "in the rows where the locality is now CAMPOMANES". Here the sign `=` means "compare".

The same sign works differently in one note: after `SET` it writes, after `WHERE` it compares.

`Updated Rows 32`, as predicted.

We check the result:

```sql
SELECT count(*)
FROM calls_lena
WHERE locality = 'Campumanes';
```

`32`. The other rows stayed as they were: the condition did not describe them.

**Rule.** In a database we correct not a cell but all the rows that fit the condition. So first a prediction, a count with the same condition, then the correction, then a check.

## 3. And if we make a mistake in the condition?

What happens if we forget `WHERE`? The condition describes which rows to change. Without a condition every row fits. A prediction without a condition is simply the number of rows in the table:

```sql
SELECT count(*)
FROM calls_lena;
```

`584`. So a note without `WHERE` will write Campumanes into all 584 rows: into Pola de Lena, into Sotiello, and into the rows with no locality.

**First thought:** no great harm; if it happens, we will correct it back.

But we think about how exactly to correct it back. After such a mistake all 584 rows say Campumanes. Which of them used to be POLA DE LENA, and which SOTIELLO? That knowledge is wiped out: the server does not keep old values. Correcting it back is impossible, except by creating the copy again from the real table. And if the mistake had happened in the real table, there would be no copy to take it from.

So we need a way to make a change first, look at the result, and only then decide whether to keep it or rub it out.

Imagine a field log. We first write corrections in pencil: we check whether the sums agree and whether we have touched someone else's row, and only then go over them in pen. If something is wrong, we rub out the pencil, and the log looks as if nothing had happened. In a database such a "pencil" is called a **transaction** (in Spanish, transacción).

**In short:** a transaction is a group of changes that are saved all together or not at all.

Three words control the pencil:

| word | what it means | in the log |
|---|---|---|
| `BEGIN` | start | we pick up the pencil: from now on nothing is final yet |
| `COMMIT` | make it final | we go over it in pen: the changes are saved |
| `ROLLBACK` | roll back | we rub out the pencil: as if nothing had happened |

And how was it until now, without `BEGIN`? Each note was a separate small transaction, which the server went over in pen at once. That is why `Updated Rows 32` in the last section meant: already saved, cannot be undone.

We make the mistake on purpose, but this time with a pencil. We pick up the pencil:

```sql
BEGIN;
```

`Updated Rows 0`. The **Auto** field on the DBeaver toolbar at the top does not change: we opened the transaction with a note to the server, not with a DBeaver button.

Now we "forget" the condition:

```sql
UPDATE calls_lena
SET locality = 'Campumanes';
```

DBeaver notices the danger itself and asks again in the **Execute dangerous queries** window. The window says: `You are about to execute calls_lena statement without a WHERE clause on "<missing argument>". Possible data loss. Are you sure?` DBeaver has put the table name where the word `UPDATE` should be, and instead of the table name it has written `<missing argument>`, meaning that the value was not filled in. What it means: we are about to run a note without `WHERE`, data may be lost, are we sure? In real work we click **Cancel** here and add the condition. Now we are making the mistake on purpose and with a pencil in hand, so we click **OK**.

![Fig. 1. The warning about a note without WHERE (1); we click OK (2).](../../images/ch04/04-03-04-dangerous-query.png)

`Updated Rows 584`: all the rows changed, exactly as predicted. We check:

```sql
SELECT count(*)
FROM calls_lena
WHERE locality = 'Campumanes';
```

`584`: Pola de Lena, Pajares and the rows with no locality have all become Campumanes. We rub out the pencil:

```sql
ROLLBACK;
```

`Updated Rows 0`. We check again:

```sql
SELECT count(*)
FROM calls_lena
WHERE locality = 'Campumanes';
```

`32`, as before the mistake. The other localities are back in place: the server remembered the old values right up to the moment we decided whether to keep the change.

**Rule.** Before a change that might go wrong, we pick up the pencil: `BEGIN`. After the change we check the result, and only then decide: `COMMIT` or `ROLLBACK`.

## 4. We delete rows and save the change

The second task. For a map by locality we do not need the rows with no locality: they cannot be put on a map. We remove them from the copy.

Deleting works the same way as correcting: we describe the rows with a condition, and the server deletes all that fit. So the order is the same too: prediction, pencil, change, check, decision. The prediction:

```sql
SELECT count(*)
FROM calls_lena
WHERE locality IS NULL;
```

`185`. So after the deletion 584 − 185 = 399 rows should be left. We pick up the pencil:

```sql
BEGIN;
```

`Updated Rows 0`. We delete:

```sql
DELETE FROM calls_lena
WHERE locality IS NULL;
```

- `DELETE FROM calls_lena`: "delete rows from the table `calls_lena`". The table itself stays; only the rows go.
- `WHERE locality IS NULL`: "those where the locality is empty". Without the condition all the rows would be deleted, and the table would become empty.

`Updated Rows 185`, as predicted. We check how many rows are left:

```sql
SELECT count(*)
FROM calls_lena;
```

`399` = 584 − 185. Everything agrees, so we go over it in pen:

```sql
COMMIT;
```

`Updated Rows 0`. Now the change is saved. A last check, rows and incidents:

```sql
SELECT count(*), sum(incidents)
FROM calls_lena;
```

`399` rows and `407` incidents.

## 5. What if an error happens inside a transaction?

If one note inside a transaction ends with an error, will the others work as usual? We check. We pick up the pencil:

```sql
BEGIN;
```

`Updated Rows 0`. We try to write a date with a typo, 32 October:

```sql
UPDATE calls_lena
SET incident_date = '2018-10-32'
WHERE locality = 'Campumanes';
```

The server answers:

```text
SQL Error [22008]: ERROR: date/time field value out of range: "2018-10-32"
  Hint: Perhaps you need a different "DateStyle" setting.
  Position: 39
```

In plain words: the date value is out of range. There is no such date. The hint about `DateStyle` (the way dates are written) will not help here: the problem is not the way of writing but the fact that October has no 32nd day.

Now we ask for the simplest thing, a count of the rows:

```sql
SELECT count(*)
FROM calls_lena;
```

The server answers:

```text
SQL Error [25P02]: ERROR: current transaction is aborted, commands ignored until end of transaction block
```

In plain words: the current transaction has been aborted, and commands are ignored until the end of the transaction. The server reasons like this: something went wrong in this group of changes, and everything in it is under suspicion. So it does not run even a count until we close the transaction.

There is only one way to close it: rub out the pencil.

```sql
ROLLBACK;
```

`Updated Rows 0`. The server answers again:

```sql
SELECT count(*)
FROM calls_lena;
```

`399`, what we saved in the last section.

**Rule.** After an error inside a transaction the server waits for `ROLLBACK`. We run it and start again.

## 6. A note that can be run again

We come back to the idea from the start of the lesson. The note `DROP TABLE IF EXISTS` works the same whether the table exists or not. Why do we need this? Notes are collected into a script, a file that is run as a whole. If the script breaks off in the middle, for example because the connection to the server is lost, we want to simply run it again. But then the first notes will run a second time. What will happen to them?

We check on the dictionary. Lena is already in it. An ordinary write will run into the primary key:

```sql
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Lena', '33033');
```

Error `23505`: `duplicate key value violates unique constraint "municipality_codes_pkey"`. A script with such a note will stop when it is run again.

But we can tell the server in advance what to do with a repeat: "if such a row already exists, do nothing":

```sql
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Lena', '33033')
ON CONFLICT DO NOTHING;
```

- `ON CONFLICT`: if the new row breaks a key.
- `DO NOTHING`: do nothing.

`Updated Rows 0`, and no error. However many times we run this note, the dictionary does not change.

Creating a table can be written the same way: `CREATE TABLE IF NOT EXISTS`, "create the table if it does not exist yet". We check on the reference table of municipalities, which we already have:

```sql
CREATE TABLE IF NOT EXISTS municipalities (
    ine_code text PRIMARY KEY,
    name     text NOT NULL
);
```

`Updated Rows 0`, and no error. DBeaver opens the **Output** panel at the bottom with the message `relation "municipalities" already exists, skipping`. The reference table has stayed as it was, with all 78 rows. Without the words `IF NOT EXISTS` the same note would have ended with the error `42P07`.

**Rule.** The notes of a script are written so that running it again breaks nothing: `IF EXISTS`, `IF NOT EXISTS`, `ON CONFLICT DO NOTHING`.

## 7. We remove the copy

The copy has done its job. The real calls table has not changed all this time. We drop the copy:

```sql
DROP TABLE calls_lena;
```

DBeaver asks again in the **Execute drop queries** window; we do not tick the box and click **OK**. `Updated Rows 0`.

## Applying it to any data

Any change of data in any database follows one order:

| step | what we do | why |
|---|---|---|
| 1. Copy or transaction | we try it on a copy, and in the real table only after `BEGIN` | so that a mistake can be rubbed out |
| 2. Prediction | a count with the same condition | to know in advance how many rows will change |
| 3. Change | `UPDATE … SET … WHERE` or `DELETE FROM … WHERE` | the job itself |
| 4. Check | does `Updated Rows` agree with the prediction, is the result right | to catch a mistake before saving |
| 5. Decision | `COMMIT` or `ROLLBACK` | save or rub out |

A common case at work is a new data export. Suppose INE sends a reference table in which the municipality with the code `33023` is called "El Franco" instead of "Franco, El". We already have a row with this code, and a plain `INSERT` will run into the key. `DO NOTHING` will not do either: it keeps the old name. We need a third form: "if such a row already exists, update it with the values from the new export". We try it with a pencil and then rub it out.

```sql
BEGIN;
```

`Updated Rows 0`.

```sql
INSERT INTO municipalities (ine_code, name)
VALUES ('33023', 'El Franco')
ON CONFLICT (ine_code) DO UPDATE
SET name = EXCLUDED.name;
```

- `ON CONFLICT (ine_code)`: "if the code repeats". The brackets hold the key by which the server looks for the row already written.
- `DO UPDATE SET name = EXCLUDED.name`: "then update the name in it". `EXCLUDED` is the row we tried to insert and that the server did not insert because of the repeat, that is, the data of the new export.

`Updated Rows 1`: the row with the code `33023` is updated, and no new row has appeared. We rub out the pencil:

```sql
ROLLBACK;
```

`Updated Rows 0`. The reference table says "Franco, El" again.

## We save the sheet

`⌘S` → right-click the tab → **Rename File** → `04_03_changes.sql`. We rename and delete sheets only in DBeaver. If we delete the sheet's file in Finder while the sheet is open, DBeaver writes `File not found` on the tab.

## Programmer's tricks

A change note can be asked to show the rows it has changed: for this we write `RETURNING *` at the end, which returns all the columns of the changed rows. We try it with a pencil and then rub it out.

```sql
BEGIN;
```

`Updated Rows 0`.

```sql
UPDATE municipalities
SET name = 'El Franco'
WHERE ine_code = '33023'
RETURNING *;
```

Instead of a number, DBeaver shows the changed row itself: `33023`, `El Franco`. This way we see at once that exactly what we wanted has changed.

```sql
ROLLBACK;
```

`Updated Rows 0`. The reference table is as before:

```sql
SELECT * FROM municipalities WHERE ine_code = '33023';
```

`Franco, El`.

## Worth knowing

The strict meaning of a transaction was given by Jim Gray of IBM in the 1970s: a unit of work that is carried out completely or not at all, even if the power goes off in the middle [3]. In 1998 he received the Turing Award for his work on databases and transaction processing [3]. Every time we write `BEGIN` and `ROLLBACK`, we use what was invented then.

## Possible errors

**`relation "calls_lena" already exists`, code `42P07`.** A table with this name is left over from earlier exercises or from the first time through the lesson. We run `DROP TABLE IF EXISTS calls_lena;` and create the copy again.

**More rows changed than predicted.** The condition describes the wrong rows. If the note came after `BEGIN`, we run `ROLLBACK`. If there was no transaction, the change is already saved.

**The "Execute dangerous queries" window.** The note has no `WHERE`. This is almost always a mistake: we click **Cancel** and add the condition.

**`current transaction is aborted`, code `25P02`.** There was an error earlier in this transaction. We run `ROLLBACK` and start again.

**The warning `there is no transaction in progress`, code `25P01`.** This is not an error but a warning: `COMMIT` or `ROLLBACK` was run when no transaction was open. The server did nothing. If there was no `BEGIN`, all earlier changes are already saved.

**A transaction was opened and forgotten.** Other programs do not see our changes, and they wait if they want to change the same rows. We close every `BEGIN` straight after the check.

**The text of the sheet has shifted to the right.** This does not affect the notes. We put it back with `⌘Z`, or with `⌘A` and then `⇧⇥`.

## What we understood

In a database we do not point at a cell: we describe rows with a condition, and the server changes all the rows that fit it.

- `UPDATE … SET … WHERE` changes values, `DELETE FROM … WHERE` deletes rows. Without `WHERE` the whole table is affected, and once the change is saved the old values cannot be brought back.
- So first a prediction: a count with the same condition.
- A transaction works like a pencil: after `BEGIN` the changes can be checked and then saved (`COMMIT`) or rubbed out (`ROLLBACK`). After an error inside a transaction only `ROLLBACK` helps.
- `IF EXISTS`, `IF NOT EXISTS` and `ON CONFLICT DO NOTHING` make notes safe to run again.
- `ON CONFLICT (key) DO UPDATE SET … = EXCLUDED.…` updates a row already written with the values from a new export.
- It is better to try changes on a copy, and `CREATE TABLE … AS` gives us one.

We will use this order every time new data come into the project database: prediction, pencil, change, check, decision.

## Three questions

**1. Why is an `UPDATE` note without `WHERE` dangerous, and why can it not simply be "corrected back"?**

:::{dropdown} Answer

The condition describes which rows to change. Without a condition every row fits, and the whole table changes: for us all 584 rows became Campumanes. It cannot be corrected back, because the old values are wiped out: there is no way of knowing which rows were Pola de Lena and which Sotiello.
:::

**2. What do `BEGIN`, `COMMIT` and `ROLLBACK` do?**

:::{dropdown} Answer

`BEGIN` opens a transaction: the changes after it are not yet final. `COMMIT` saves them all at once, `ROLLBACK` undoes them all. Without `BEGIN` each note is saved at once.
:::

**3. Why is the first note of the lesson `DROP TABLE IF EXISTS calls_lena`?**

:::{dropdown} Answer

A table with this name may be left over from earlier exercises, and then `CREATE TABLE calls_lena` would end with the error `42P07`. `IF EXISTS` drops the table if it exists and does nothing if it does not. The note works the same in both cases, so the lesson can be started as many times as we like.
:::

## Warm-up

The first five tasks go through the steps of the lesson on a copy of the Teverga calls.

**4. We create the copy `calls_teverga` so that the notes can be run again. How many rows does it have?**

:::{dropdown} Answer

First we drop the copy if it is left over from last time (DBeaver asks again; we click **OK**):

```sql
DROP TABLE IF EXISTS calls_teverga;
```

`Updated Rows 0`. We create the copy:

```sql
CREATE TABLE calls_teverga AS
SELECT *
FROM calls_112
WHERE municipality = 'Teverga';
```

`Updated Rows 107`.
:::

**5. We correct `SAN MARTIN` to `San Martín`: first the prediction, then the change.**

:::{dropdown} Answer

The prediction:

```sql
SELECT count(*) FROM calls_teverga WHERE locality = 'SAN MARTIN';
```

`9`. The change:

```sql
UPDATE calls_teverga
SET locality = 'San Martín'
WHERE locality = 'SAN MARTIN';
```

`Updated Rows 9`, as predicted.
:::

**6. With a pencil, we delete the rows with no locality and check the number of rows.**

:::{dropdown} Answer

```sql
BEGIN;
```

`Updated Rows 0`.

```sql
DELETE FROM calls_teverga
WHERE locality IS NULL;
```

`Updated Rows 37`.

```sql
SELECT count(*) FROM calls_teverga;
```

`70` = 107 − 37.
:::

**7. We save the change and check the rows and incidents.**

:::{dropdown} Answer

```sql
COMMIT;
```

`Updated Rows 0`.

```sql
SELECT count(*), sum(incidents) FROM calls_teverga;
```

`70` rows and `74` incidents.
:::

**8. We write Teverga into the dictionary so that the note can be repeated, and drop the copy.**

:::{dropdown} Answer

```sql
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Teverga', '33072')
ON CONFLICT DO NOTHING;
```

`Updated Rows 0`: Teverga is already there, and there is no error. We drop the copy (DBeaver asks again; we click **OK**):

```sql
DROP TABLE calls_teverga;
```

`Updated Rows 0`.
:::

The last three tasks are on what we learnt earlier.

**9. In which year did Lena have the most incidents?**

:::{dropdown} Answer

```sql
SELECT extract(year FROM incident_date) AS year, sum(incidents) AS incidents
FROM calls_112
WHERE municipality = 'Lena'
GROUP BY extract(year FROM incident_date)
ORDER BY sum(incidents) DESC
LIMIT 1;
```

2018, with `98` incidents.
:::

**10. How many different localities are recorded for Lena?**

:::{dropdown} Answer

```sql
SELECT count(DISTINCT locality)
FROM calls_112
WHERE municipality = 'Lena';
```

`72`. `count(DISTINCT …)` does not count the empty value.
:::

**11. How many incidents per 1,000 residents did Lena have in 2018?**

:::{dropdown} Answer

```sql
SELECT sum(c.incidents) AS incidents,
       p.population,
       round(sum(c.incidents) * 1000.0 / p.population, 2) AS per_1000
FROM calls_112 c
JOIN municipality_codes m ON m.name_112 = c.municipality
JOIN population p ON p.ine_code = m.ine_code
                 AND p.year = extract(year FROM c.incident_date)
WHERE c.municipality = 'Lena'
  AND extract(year FROM c.incident_date) = 2018
GROUP BY p.population;
```

98 incidents for 11,086 residents, `8.84` per 1,000.
:::

## Sources

1. PostgreSQL 18 Documentation, UPDATE, DELETE, INSERT (ON CONFLICT), CREATE TABLE AS, CREATE TABLE (IF NOT EXISTS), DROP TABLE – https://www.postgresql.org/docs/18/sql-commands.html (checked 19.12.2026). Codes `42P07`, `22008`, `25P02`, `25P01`, `23505`: Appendix A. PostgreSQL Error Codes, https://www.postgresql.org/docs/18/errcodes-appendix.html (checked 20.12.2026).
2. PostgreSQL 18 Documentation, 3.4. Transactions – https://www.postgresql.org/docs/18/tutorial-transactions.html (checked 19.12.2026).
3. A.M. Turing Award, Jim Gray – https://amturing.acm.org/award_winners/gray_3649936.cfm (checked 19.12.2026).
4. INE, "Asturias: Población por municipios y sexo" (table 2886) – https://www.ine.es/jaxiT3/Tabla.htm?t=2886 (checked 20.12.2026). CC BY 4.0, «Elaboración propia con datos extraídos del sitio web del INE: www.ine.es».
5. The book's data sheet, `data/README.md` – https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md (checked 20.12.2026). «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» All the numbers in the lesson come from queries to the database.
