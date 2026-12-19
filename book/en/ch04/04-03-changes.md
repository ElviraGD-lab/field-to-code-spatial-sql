---
title: "Lesson 4.3. Changing data safely"
---

## What we already know

**What we already have.** Four linked tables with keys. We can create tables, change their structure, add rows and pick rows with a `WHERE` condition.

**What we cannot do yet.** Correct a value in a row that is already written. Delete some of the rows. Undo a change if we make a mistake. And run a note a second time without it running into a key.

**What we do today.** How data are corrected in a database, and how to make sure a mistake can be undone.

## The wrong picture: "correcting is like in Excel"

In Excel we see a cell, click it and type a new value. It seems the same in a database.

But in a database we cannot point a finger at a cell. We **describe which rows to change** with a condition: "where the locality is written as CAMPOMANES". And the server changes **all** the rows that fit the description.

An example on paper, a log of six rows:

| row | locality |
|---|---|
| 1 | CAMPOMANES |
| 2 | POLA DE LENA |
| 3 | CAMPOMANES |
| 4 | PAJARES |
| 5 | (empty) |
| 6 | CAMPOMANES |

"Change the locality to Campumanes where it is CAMPOMANES": rows 1, 3 and 6 change. "Change the locality to Campumanes" with no condition: all six change, and Pajares also becomes Campumanes.

**A mistake in the condition changes the wrong rows, and a forgotten condition changes them all.**

## Concept 1. A working copy

**In short:** we learn and try things out on a copy of a table, not on the real one.

We need the real calls intact in all the lessons that follow. So we make a copy of the Lena calls and change that. At work people do the same.

## Concept 2. A change by condition

**In short:** a "change" note says which value to write into which column, and in which rows.

The note reads like a sentence: "change the table, write this value into the column, where the condition holds". Rows that do not fit the condition stay as they were.

## Concept 3. Deleting by condition

**In short:** a "delete" note removes the rows that fit the condition. The table itself stays.

Without a condition all the rows are deleted, and the table becomes empty.

## Concept 4. Prediction

**In short:** before changing anything, we count the rows that fit the same condition.

We ask ourselves: how many rows are we about to change? A count with the same condition gives the answer. If the server then says it changed a different number, the condition describes rows other than the ones we thought.

## Concept 5. The transaction

**In short:** a transaction is a group of changes that are saved all together or not at all.

Imagine that we first write corrections in a field log in pencil. We check whether the sums agree and whether we have touched someone else's row, and only then go over the corrections in pen. If something is wrong, we rub out the pencil.
- `BEGIN`: we pick up the pencil.
- Only we see the changes after it; for everyone else the table is still the same.
- `COMMIT`: we go over it in pen, and the changes are saved.
- `ROLLBACK`: we rub it out, as if nothing had happened.

Without `BEGIN` each note is its own small transaction, which the server goes over in pen at once. It cannot be undone later.

## Concept 6. A broken transaction

**In short:** if a note inside a transaction ends with an error, the server runs nothing more until the transaction is closed.

The server reasons like this: something went wrong in this group of changes, and everything in it is under suspicion. So it does not run even a simple count. There is only one way out: `ROLLBACK`, and then start again.

## Concept 7. Running again

**In short:** a note can be written so that running it a second time breaks nothing.

If we write into the dictionary a row that already exists, the server refuses because of the key. But we can say in advance what to do in that case: "if such a row already exists, do nothing". This is `ON CONFLICT DO NOTHING`. In the same way a table is created "if it does not exist yet" (`IF NOT EXISTS`). A script made of such notes can safely be run again, for example after a failure.

## Writing it in SQL

How we run the notes: one note is one grey block and one press of `⌘↩`. If the text on the sheet has shifted to the right, it does not matter: the server ignores indentation. We can move it back with `⌘Z` straight away, or with `⌘A` and then `⇧⇥`.

**Step 1. The copy:**

```sql
CREATE TABLE calls_lena AS
SELECT *
FROM calls_112
WHERE municipality = 'Lena';
```

This creates a table from the answer of a note. The copy gets the columns and the rows, but not the keys and rules.

`Updated Rows 584`.

![Fig. 1. The copy is created (1): Updated Rows 584 (2); the DBeaver message (3).](../../images/ch04/04-03-01-copy.png)

We check the copy against the source:

```sql
SELECT count(*), sum(incidents) FROM calls_lena;
```

`584` and `617`.

**Step 2. A change with a prediction.** The prediction:

```sql
SELECT count(*) FROM calls_lena WHERE locality = 'CAMPOMANES';
```

`32`. The change:

```sql
UPDATE calls_lena
SET locality = 'Campumanes'
WHERE locality = 'CAMPOMANES';
```

- `UPDATE calls_lena`: "change the table".
- `SET locality = 'Campumanes'`: "write this value into the column". Here `=` means "write".
- `WHERE locality = 'CAMPOMANES'`: "where the locality is now this". Here `=` means "compare".

`Updated Rows 32`, as predicted.

![Fig. 2. UPDATE (1): Updated Rows 32 (2).](../../images/ch04/04-03-02-update.png)

The check:

```sql
SELECT count(*) FROM calls_lena WHERE locality = 'Campumanes';
```

`32`.

**Step 3. A mistake that we undo.** We pick up the pencil:

```sql
BEGIN;
```

`Updated Rows 0`. The **Auto** field at the top does not change: we opened the transaction with a note to the server, not with a DBeaver button.

We "forget" the condition:

```sql
UPDATE calls_lena
SET locality = 'Campumanes';
```

DBeaver asks again in the **Execute dangerous queries** window: a note without `WHERE`, data may be lost. The words in the window are muddled, but this is what they mean. In real work we click **Cancel** here. Now we are making the mistake on purpose and inside a transaction, so we click **OK**.

![Fig. 3. The warning about a note without WHERE (1); we click OK (2).](../../images/ch04/04-03-04-dangerous-query.png)

`Updated Rows 584`: all the rows changed. We check:

```sql
SELECT count(*) FROM calls_lena WHERE locality = 'Campumanes';
```

`584`: Pola de Lena and Pajares have both become Campumanes. We rub out the pencil:

```sql
ROLLBACK;
```

`Updated Rows 0`. We check:

```sql
SELECT count(*) FROM calls_lena WHERE locality = 'Campumanes';
```

`32`, as before the mistake.

![Fig. 4. After ROLLBACK (1), 32 again (2).](../../images/ch04/04-03-06-rollback.png)

**Step 4. A change that we keep.** For a map by locality we remove the rows without a locality. The prediction:

```sql
SELECT count(*) FROM calls_lena WHERE locality IS NULL;
```

`185`. We pick up the pencil:

```sql
BEGIN;
```

`Updated Rows 0`. We delete:

```sql
DELETE FROM calls_lena
WHERE locality IS NULL;
```

`DELETE FROM calls_lena`: "delete rows from the table"; `WHERE locality IS NULL`: "those where the locality is empty".

`Updated Rows 185`, as predicted. We check:

```sql
SELECT count(*) FROM calls_lena;
```

`399` = 584 − 185. It agrees, so we go over it in pen:

```sql
COMMIT;
```

`Updated Rows 0`. A last check:

```sql
SELECT count(*), sum(incidents) FROM calls_lena;
```

`399` rows and `407` incidents.

![Fig. 5. After COMMIT (1): 399 and 407 (2).](../../images/ch04/04-03-07-commit.png)

**Step 5. A broken transaction:**

```sql
BEGIN;
```

`Updated Rows 0`. A date with a typo, 32 October:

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

There is no such date. The hint about `DateStyle` will not help: the problem is not the format but the date itself.

![Fig. 6. The date with a typo (1) and the refusal (2).](../../images/ch04/04-03-08-bad-date.png)

Now the simplest count:

```sql
SELECT count(*) FROM calls_lena;
```

The server answers:

```text
SQL Error [25P02]: ERROR: current transaction is aborted, commands ignored until end of transaction block
```

The transaction has been aborted, and commands are ignored until it ends: this is Concept 6.

![Fig. 7. The SELECT (1) is not run: the transaction is aborted (2).](../../images/ch04/04-03-09-aborted.png)

We close the transaction:

```sql
ROLLBACK;
```

`Updated Rows 0`. The server answers again:

```sql
SELECT count(*) FROM calls_lena;
```

`399`.

**Step 6. Running again.** An ordinary write of a row that already exists:

```sql
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Lena', '33033');
```

Error `23505`: Lena already exists. The same, but saying what to do with a repeat:

```sql
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Lena', '33033')
ON CONFLICT DO NOTHING;
```

`Updated Rows 0`, and no error. However many times we run this note, the dictionary does not change.

**Step 7. We remove the copy:**

```sql
DROP TABLE calls_lena;
```

DBeaver asks again in the **Execute drop queries** window; we do not tick the box and click **OK**. `Updated Rows 0`. The real calls table has not changed all this time.

## Applying it to any data

The order is the same in any database:
1. A copy or a transaction.
2. A prediction: a count with the same condition.
3. The change.
4. The check.
5. The decision: `COMMIT` or `ROLLBACK`.

A common case is a new delivery of data. Suppose INE sends a reference table in which the municipality with the code `33023` is called "El Franco" instead of "Franco, El". We already have a row with this code, and a plain `INSERT` will run into the key. We need the second form: "if such a row already exists, update it with the values from the new delivery". We try it inside a transaction and then undo it.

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
- `DO UPDATE SET name = EXCLUDED.name`: "then update the name in it". `EXCLUDED` is the row we tried to insert and that the server did not insert because of the repeat, that is, the data of the new delivery.

`Updated Rows 1`: the row with the code `33023` is updated, and no new row has appeared. We undo it:

```sql
ROLLBACK;
```

`Updated Rows 0`. The reference table says "Franco, El" again.

## We save the sheet

`⌘S` → **Rename File** → `04_03_changes.sql`. We rename and delete sheets only in DBeaver. If we delete the file in Finder while the sheet is open, DBeaver writes `File not found`.

## Programmer's tricks

A change note can be asked to show the rows it has changed: for this we write `RETURNING *` at the end. We try it inside a transaction and then undo it.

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

Instead of a number, DBeaver shows the changed row itself: `33023`, `El Franco`.

![Fig. 8. UPDATE with RETURNING (1) shows the changed row (2).](../../images/ch04/04-03-12-returning.png)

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

**More rows changed than predicted.** The condition describes the wrong rows. If the note came after `BEGIN`, we run `ROLLBACK`. If there was no transaction, the change is already saved.

**The "Execute dangerous queries" window.** The note has no `WHERE`. This is almost always a mistake: we click **Cancel** and add the condition.

**`current transaction is aborted`, code `25P02`.** There was an error earlier in the transaction. We run `ROLLBACK` and start again.

**`there is no transaction in progress`.** `COMMIT` or `ROLLBACK` was run without an open transaction. If there was no `BEGIN`, everything is already saved.

**A transaction was opened and forgotten.** Other programs do not see our changes, and they wait if they want to change the same rows. We close every `BEGIN` straight after the check.

**The text of the sheet has shifted to the right.** This does not affect the notes. We move it back with `⌘Z`, or with `⌘A` and then `⇧⇥`.

## What we understood

In a database we do not point at a cell: we describe rows with a condition, and the server changes all the rows that fit it.
- `UPDATE … SET … WHERE` changes values, `DELETE FROM … WHERE` deletes rows. Without `WHERE` the whole table is affected.
- So first a prediction: a count with the same condition.
- A transaction works like a pencil: after `BEGIN` the changes can be checked and then saved (`COMMIT`) or rubbed out (`ROLLBACK`). After an error inside a transaction only `ROLLBACK` helps.
- `ON CONFLICT DO NOTHING` and `IF NOT EXISTS` make notes safe to run again.
- It is better to try changes on a copy, and `CREATE TABLE … AS` gives us one.

## Three questions

**1. Why is an `UPDATE` note without `WHERE` dangerous?**

:::{dropdown} Answer

The condition describes which rows to change. Without a condition every row fits, and the whole table changes. For us all 584 rows became Campumanes.
:::

**2. What do `BEGIN`, `COMMIT` and `ROLLBACK` do?**

:::{dropdown} Answer

`BEGIN` opens a transaction: the changes after it are not yet saved for good. `COMMIT` saves them all at once, `ROLLBACK` undoes them all. Without `BEGIN` each note is saved at once.
:::

**3. Why can a note with `ON CONFLICT DO NOTHING` be run many times?**

:::{dropdown} Answer

The server skips a row that already exists without an error and adds new ones. After each run the result is the same.
:::

## Warm-up

The first five tasks go through the steps of the lesson on a copy of the Teverga calls.

**4. We create the copy `calls_teverga`. How many rows does it have?**

:::{dropdown} Answer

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

`Updated Rows 9`.
:::

**6. In a transaction we delete the rows without a locality and check the number of rows.**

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

The last three tasks are on what we learnt earlier.
:::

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

1. PostgreSQL 18 Documentation, UPDATE, DELETE, INSERT (ON CONFLICT), CREATE TABLE AS – https://www.postgresql.org/docs/18/sql-commands.html (checked 19.12.2026).
2. PostgreSQL 18 Documentation, 3.4. Transactions – https://www.postgresql.org/docs/18/tutorial-transactions.html (checked 19.12.2026).
3. A.M. Turing Award, Jim Gray – https://amturing.acm.org/award_winners/gray_3649936.cfm (checked 19.12.2026).
4. The book's data sheet, `data/README.md` – https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md.
