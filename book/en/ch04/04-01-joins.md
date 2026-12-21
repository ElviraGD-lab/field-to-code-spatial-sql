---
title: "Lesson 4.1. Joining tables"
---

Sometimes the answer lies in two tables at once: the incidents in one, the residents in the other. Today we learn to put a row of one table next to "its" row from another table. The server finds this pair by shared values, and we will see two quiet traps: rows that multiply and rows that silently disappear.

## What we already know

**Where we are in the book.** The whole book leads to one goal: the database of the Pajares project, where every span of the 400 kV line near Puerto de Pajares has its record sheet. The record sheet says how much forest is nearby, what the slope is, whether there have been fires close by, and how many 112 calls came from these places on storm days. Each of these numbers lives in its own table: the calls in one, the forest in another, the fires in a third. A record sheet is one row put together from many tables. So without knowing how to join tables there will be no record sheet. Today we learn this on the two tables we already have.

**What we already have.** In the first three chapters we built the foundations. We installed the PostgreSQL server and the DBeaver client, set up the `pajares` database, loaded two real files into it and learnt to ask questions of one table. The database has two tables:

- `calls_112`: the 112 calls about trees and power lines. One row is a day, a municipality, a locality and an incident type together, and the last column, `incidents`, says how many such incidents there were. In all, 32,847 rows and 35,461 incidents.
- `population`: the population of the municipalities from INE. One row is a municipality and a year: how many people lived there. 78 municipalities over 31 years, from 1996 to 2026, make 2,418 rows. Each municipality also has an INE code, `ine_code`.

We can pick rows with a condition (`WHERE`), count them (`count`), add them up (`sum`) and sort them into piles (`GROUP BY`).

**What we cannot do yet.** Answer a question that needs both tables at once. For example: how many incidents are there per thousand residents?

**What we do today and why.** We learn to join two tables and to check that nothing has multiplied or got lost in the join. This is the first brick of the span record sheet.

We write all the notes of the lesson in DBeaver on a new sheet for the `pajares` database: in **Connections** we select **pajares**, then **SQL ▾ → New SQL script**. One note is one grey block. We put the cursor in it and press `⌘↩`. We leave a blank line between notes. Right below each block it says what the server answers.

## 1. Where is there more trouble: in Gijón or in Lena?

We start with a simple question. We take 2025 and add up the incidents of two municipalities. We know how to do this: one table, a condition and piles.

```sql
SELECT municipality, sum(incidents) AS incidents
FROM calls_112
WHERE municipality IN ('Gijón', 'Lena')
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY municipality;
```

Two rows: Gijón `241`, Lena `58`.

**First thought:** Gijón has four times as many incidents, so there is more trouble there.

We stop. Is it fair to compare these two numbers? Gijón is the largest city in Asturias, and Lena is a mountain municipality. We look at how many people live in each. This is a question for another table:

```sql
SELECT municipality, population
FROM population
WHERE municipality IN ('Gijón', 'Lena')
  AND year = 2025;
```

Gijón `269,894` people, Lena `10,382`. DBeaver puts the commas between the thousands to make large numbers easier to read. About 26 times as many people live in Gijón.

More people means more houses, roads and wires, more eyes to see a fallen tree, and more phones to call from. So more incidents in a big city does not yet mean that things are worse there.

We compare this with classes at school. One class has 10 pupils and 3 fails, another has 100 pupils and 10 fails. Which class does worse? The first: there one pupil in three has a fail, and in the second one pupil in ten. To compare fairly, we divide the number of fails by the number of pupils. It is the same with incidents: we divide the incidents by the residents. So as not to get tiny fractions, we count per 1,000 residents. Such a number is called a **rate**.

**In short:** a rate is the number of events divided by the size of the group.

Nobody is going to divide such numbers in their head. We use the server as a calculator: a note without `FROM` simply works out what we have written.

```sql
SELECT round(241 * 1000.0 / 269894, 2) AS gijon_per_1000,
       round(58 * 1000.0 / 10382, 2) AS lena_per_1000;
```

- `241 * 1000.0 / 269894`: we multiply the incidents of Gijón by 1000 and divide by its residents.
- We write `1000.0` with a point and a zero. If a whole number is divided by a whole number, the server throws away the fractional part, and Gijón would get 0.
- `round(…, 2)`: round to two places after the point.

`0.89` and `5.59`. Gijón has 0.89 incidents per 1,000 residents, Lena 5.59. The picture has turned upside down: per thousand residents Lena has more than six times as many incidents.

**Rule.** When groups differ in size, we compare rates, not counts: the number of events is divided by the size of the group.

## 2. The numbers are in different tables

For two municipalities we copied the numbers into the calculator by hand. But what if we need rates for all 78 municipalities and for all the years? That is 78 × 31 pairs "municipality – year". Copying by hand is no longer possible: the server has to do the dividing.

But the server divides numbers that stand **in one row**. And the incidents are in `calls_112`, the residents in `population`. So each call row has to find its population row and have it attached on the right:

| call row (from `calls_112`) | + | its population row (from `population`) |
|---|---|---|
| day, municipality, locality, type, incidents | | municipality, year, residents |

How will the server know which population row is "its" row? We do its work ourselves, on real rows. We take 28 October 2018, the day of the heavy snowfall, and the locality of Campumanes in Lena. In the 112 data it is written in capital letters and in Spanish: `CAMPOMANES`.

```sql
SELECT incident_date, municipality, locality, incident_type, incidents
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date = '2018-10-28'
  AND locality = 'CAMPOMANES'
ORDER BY incident_type;
```

Three rows, all on 28 October 2018, Lena, CAMPOMANES:

| incident_type | incidents |
|---|---|
| Árbol o rama sobre vía o vehículo | 2 |
| Caída de árbol | 2 |
| Caída de tendido eléctrico o poste | 1 |

On that day one locality had three different incident types, 5 incidents in all.

Now we look at the population of Lena in a few years around 2018:

```sql
SELECT municipality, year, population
FROM population
WHERE municipality = 'Lena'
  AND year BETWEEN 2016 AND 2020
ORDER BY year;
```

Five rows: 2016 `11,430`, 2017 `11,278`, 2018 `11,086`, 2019 `10,890`, 2020 `10,701`. The population of Lena falls a little every year.

Which of these rows is the match for our calls? We answer at once: 2018, 11,086 residents. And now the most important thing: **why** did we decide so? We compared two values:

| what we compare | in the call row | in the population row | match? |
|---|---|---|---|
| municipality | Lena | Lena | yes |
| year | 2018 (from the date 2018-10-28) | 2018 | yes |

Both values match, so the rows are about the same thing.

The values by which we recognise that a row of one table and a row of another are about the same thing are called a **key** (in Spanish, clave).

**In short:** a key is the values by which the rows of two tables find each other.

Our key has two values: the municipality and the year. And note: we did not look at the position of the row in the table. The order of rows in a database means nothing. Rows find each other only by their values.

## 3. How do we tell the server which row is "its" row?

The server does not guess the way we do. It does exactly what we have written. We check this: we tell it less than we know ourselves, only "the municipality must match", and see what it does with the three Campumanes rows.

```sql
SELECT c.incident_type, c.incidents, p.year, p.population
FROM calls_112 c
JOIN population p ON p.municipality = c.municipality
WHERE c.municipality = 'Lena'
  AND c.incident_date = '2018-10-28'
  AND c.locality = 'CAMPOMANES'
ORDER BY p.year, c.incident_type;
```

We go through the note part by part.

- `FROM calls_112 c`: we take the calls table. The letter `c` after the name is its short name, so that we do not have to write the long one later.
- `JOIN population p`: "join with the population table", whose short name is `p`. The word `JOIN` says exactly this.
- `ON p.municipality = c.municipality`: "a pair is made by rows where the municipality in the population equals the municipality in the call". After the word `ON` we write the key condition.
- `c.incident_type`, `p.year`: the dot means "the column from this table": the incident type from the calls, the year from the population. Both tables have a column `municipality`, and without the short name the server would not know which of the two we mean.
- `WHERE`: as before, we keep only the three Campumanes rows.
- `ORDER BY p.year, c.incident_type`: put the answer in order by year, and within a year by type.

The server answers with a table of `93` rows. We scroll through it. First come our three calls with the year 1996 and a population of 14,323, then the same three calls with 1997, then with 1998, and so on to 2026. For 1997 the population is empty, `[NULL]`: INE has no figures for that year.

Why 93? We look at how the server dealt with one call row, "Caída de árbol":

| Lena population row | municipality matches? | pair? |
|---|---|---|
| Lena, 1996 | yes | yes |
| Lena, 1997 | yes | yes |
| … | yes | yes |
| Lena, 2026 | yes | yes |

The municipality matches in all 31 Lena rows, and we asked for nothing more. So the call row got 31 pairs. The other two rows did the same: 3 × 31 = 93.

Why is this dangerous? The three rows held 5 incidents. In the 93 rows each incident is repeated 31 times. If we add them up, we get 155. The server shows no error: it simply answers with the wrong number.

So we did not give the server the whole key: we ourselves found the match by two values, but told it only one. We add the second, the year:

```sql
SELECT c.incident_type, c.incidents, p.year, p.population
FROM calls_112 c
JOIN population p ON p.municipality = c.municipality
                 AND p.year = extract(year FROM c.incident_date)
WHERE c.municipality = 'Lena'
  AND c.incident_date = '2018-10-28'
  AND c.locality = 'CAMPOMANES';
```

What is new here is the second part of the condition, after `AND`:

- `extract(year FROM c.incident_date)`: "take the year out of the call date". The date 2018-10-28 has the year 2018.
- `p.year = …`: the year of the population row must equal this year.

Now the answer has `3` rows. Each call found exactly one pair: 2018, 11,086 residents. Exactly what we found by eye.

Such a note with `JOIN` is called a **join** (in Spanish, unión).

**In short:** a join makes pairs "row of one table + row of another" where the condition after `ON` is true, and turns each pair into one answer row.

**Rule.** Exactly one row of the second table must match one row of the first. If more match, the key is missing something, and the rows will multiply.

## 4. We check on the whole table

On three rows we saw everything by eye. On 32,847 rows we cannot. So we ask the server for just two numbers: how many rows we got and how many incidents they hold. The calls table, remember, has 32,847 rows and 35,461 incidents. If the join is honest, the numbers must stay the same.

First the join by municipality alone:

```sql
SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN population p ON p.municipality = c.municipality;
```

`1,001,052` rows and `1,081,094` incidents: more than a million. Each call row got 31 pairs, like the three Campumanes rows.

Now with the full key, municipality and year:

```sql
SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date);
```

`32,292` rows and `34,874` incidents.

The multiplication is gone. But we compare with the calls table: it has 32,847 rows, and here there are 32,292. Somewhere 555 rows have disappeared, and with them 587 incidents. If we worked out rates from this answer, some municipalities would have fewer incidents than they really had.

**Rule.** After every join we check the number of rows and the sum against the source table. More rows means the rows have multiplied. Fewer means rows have got lost.

## 5. Where did the 555 rows go?

**First thought:** the join shows all the call rows; some of them simply have the wrong thing attached.

We check on real rows. We take the municipality of Franco (El) and 5 January 2025. First we simply look at the calls of that day:

```sql
SELECT incident_date, municipality, locality, incident_type, incidents
FROM calls_112
WHERE municipality = 'Franco (El)'
  AND incident_date = '2025-01-05';
```

Two rows with one incident each: one with no locality (`[NULL]`), of type "Árbol o rama sobre vía o vehículo", the other in the locality of MENDONES, of type "Caída de árbol".

Now we join these two rows with the population by the full key:

```sql
SELECT c.incident_date, c.locality, c.incidents, p.year, p.population
FROM calls_112 c
JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date)
WHERE c.municipality = 'Franco (El)'
  AND c.incident_date = '2025-01-05';
```

An empty table and the words `No data`. Both rows have disappeared. So the first thought was wrong. `JOIN` keeps only pairs in the answer. A row that found no match silently disappears.

To see the rows without a match there is another join, the **left join** (in Spanish, unión izquierda).

**In short:** a left join keeps all the rows of the left table, the one that stands before the word `JOIN`; where there is no match, the columns of the right table stay empty.

The difference on our two rows:

| | `JOIN` | `LEFT JOIN` |
|---|---|---|
| row with a match | stays, with the match's data on the right | stays, with the match's data on the right |
| row without a match | **disappears** | **stays**, with `[NULL]` on the right |

We change one word in the note:

```sql
SELECT c.incident_date, c.locality, c.incidents, p.year, p.population
FROM calls_112 c
LEFT JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date)
WHERE c.municipality = 'Franco (El)'
  AND c.incident_date = '2025-01-05';
```

The two call rows are back, but in the columns `year` and `population` both have `[NULL]`: no match was found in the population table.

Why? We ask the population table how this municipality is written there. We search by part of the name, ignoring capital letters (`ILIKE`). `DISTINCT` after `SELECT` means "each different answer row once": otherwise Franco would be repeated 31 times, once for each year.

```sql
SELECT DISTINCT municipality, ine_code
FROM population
WHERE municipality ILIKE '%franco%';
```

One row: `Franco, El`, code `33023`. The 112 data have `Franco (El)`, with brackets, and INE has `Franco, El`, with a comma. For us this is one place. For the server these are two different texts, and the equality `p.municipality = c.municipality` does not hold for them.

We find all such municipalities at once. We take the left join and keep the rows with nothing on the right:

```sql
SELECT c.municipality, count(*) AS n_rows, sum(c.incidents) AS n_incidents
FROM calls_112 c
LEFT JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date)
WHERE p.ine_code IS NULL
GROUP BY c.municipality;
```

- `LEFT JOIN` keeps all 32,847 call rows.
- `WHERE p.ine_code IS NULL` keeps only those whose code from the population table is empty, that is, those that found no match. We take the code in particular: every real population row has it filled in.
- `GROUP BY` sorts the lost rows by municipality.

Two rows: `Franco (El)` with 365 rows and 389 incidents, `Regueras (Las)` with 190 rows and 198 incidents. Together 555 rows and 587 incidents, exactly what disappeared. INE writes the second municipality as `Regueras, Las`.

**Rule.** The key must be written the same way in both tables. Otherwise rows find no match and silently disappear.

## 6. What to use instead of the name: the code

We could simply correct the two names. But we ask ourselves: can names be trusted at all? Different people and different services write them: with brackets or with a comma, in Spanish or in Asturian, with an accent or without. The next data export may bring a third spelling.

INE has a code for this. Each municipality is given a five-digit code: the first two digits are the province (33 is Asturias), the next three the municipality itself. For Lena it is `33033`, for Franco `33023`. A code is given once and does not change. So a code is a reliable key, and a name is not.

The trouble is that the 112 data have no codes, only names. So we need a go-between: a small table in which each name from the 112 data is matched with an INE code. We call it a **dictionary**. The path from a call to the population will take two steps:

| step | from | to | by what |
|---|---|---|---|
| 1 | call row | dictionary row | by name: it is written the same way, since we make the dictionary from the calls themselves |
| 2 | dictionary row | population row | by code and year |

We create an empty dictionary table with two columns:

```sql
CREATE TABLE municipality_codes (
    name_112 text NOT NULL,
    ine_code text NOT NULL
);
```

`Updated Rows 0`: the table is created and has no rows yet. At the bottom right DBeaver shows a message that a command changing the structure of the database has been run; it can be closed.

We store the code as text (`text`), not as a number: codes are not added or divided, and a number would lose any zeros at the start, if there were any.

For 76 municipalities the names in the two tables match, and their code can be taken straight from the join:

```sql
INSERT INTO municipality_codes (name_112, ine_code)
SELECT DISTINCT c.municipality, p.ine_code
FROM calls_112 c
JOIN population p
  ON p.municipality = c.municipality
 AND p.year = 2026;
```

- `INSERT INTO … SELECT`: "put into the table what the note answers".
- The join gives pairs "name from the calls – code from the population".
- The year 2026 is needed only so that each municipality has one population row. Without it each pair would be repeated 31 times.
- `DISTINCT` keeps each pair once: Lena has hundreds of calls, but the dictionary needs one row.

`Updated Rows 76`.

We add by hand the two municipalities that are written differently. We have just seen their codes in the population table:

```sql
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Franco (El)', '33023'),
       ('Regueras (Las)', '33054');
```

`Updated Rows 2`.

We check the dictionary against our first rule: one row for each name, one row for each code. So the numbers of rows, different names and different codes must be equal:

```sql
SELECT count(*), count(DISTINCT name_112), count(DISTINCT ine_code)
FROM municipality_codes;
```

`78`, `78`, `78`.

## 7. We join through the dictionary

First we check the dictionary on the Franco (El) rows that used to disappear. Now the note has two joins in a row: call → dictionary by name, dictionary → population by code and year.

```sql
SELECT c.incident_date, c.locality, c.incidents, p.year, p.population
FROM calls_112 c
JOIN municipality_codes m ON m.name_112 = c.municipality
JOIN population p
  ON p.ine_code = m.ine_code
 AND p.year = extract(year FROM c.incident_date)
WHERE c.municipality = 'Franco (El)'
  AND c.incident_date = '2025-01-05';
```

Two rows, both with the year 2025 and `3,728` residents. The rows that used to disappear silently have found their match.

Now the whole table. If everything is right, we should get exactly as much as the calls table has:

```sql
SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN municipality_codes m ON m.name_112 = c.municipality
JOIN population p
  ON p.ine_code = m.ine_code
 AND p.year = extract(year FROM c.incident_date);
```

`32,847` rows and `35,461` incidents. Nothing has multiplied and nothing has got lost.

## 8. The answer to our question

Now the server can work out rates for all the municipalities at once:

```sql
SELECT p.municipality,
       p.population,
       sum(c.incidents) AS incidents,
       round(sum(c.incidents) * 1000.0 / p.population, 2) AS per_1000
FROM calls_112 c
JOIN municipality_codes m ON m.name_112 = c.municipality
JOIN population p
  ON p.ine_code = m.ine_code
 AND p.year = extract(year FROM c.incident_date)
WHERE c.incident_date BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY p.municipality, p.population
ORDER BY per_1000 DESC;
```

- The join is the same one we have just checked, plus a condition for 2025.
- `GROUP BY` sorts the rows by municipality. The population is also in `GROUP BY`, because we show it.
- `sum(c.incidents) * 1000.0 / p.population` is the rate per 1,000 residents, as in the calculator, only now the server takes the numbers from the tables itself.

77 rows: Degaña had no calls in 2025, so it has no row. First comes Ponga: 29 incidents for 576 residents, `50.35` per 1,000. Lena has `5.59`, Gijón `0.89`, the same numbers the calculator gave.

What does this rate mean, and what does it not mean? First we look at what incidents Lena had in 2025:

```sql
SELECT incident_type, sum(incidents) AS incidents
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY incident_type
ORDER BY incidents DESC;
```

Five rows. The first is "Árbol o rama sobre vía o vehículo", a tree or branch on the road: `29` of 58 incidents, exactly half.

- **An incident is recorded where it happened, not where the caller lives.** The main road and the pass to León run through Lena. Trees on the road fall in the way of everyone who drives through, but we divide only by the residents of Lena.
- **A small denominator makes the number unstable.** Pesoz has 134 residents, and six incidents give 44.78 per 1,000. One more incident would raise the rate by almost another 7.5. That is why the top places in such a list almost always go to the smallest municipalities.
- **A rate compares places but does not say where it is more dangerous.** For that we need other denominators: the length of roads, the length of lines, the area of forest. We will get them when the database has a map.

## Applying it to any data

Every time we need to join two tables, we ask ourselves the same four questions:

1. **By what values would we ourselves see that two rows are about the same thing?** We take one real row and look for its match by eye. These values are the key.
2. **How many rows of the second table match one of ours?** There must be one. If there are more, the key is missing something.
3. **Did all the rows find a match?** We check with a left join and the condition `… IS NULL`.
4. **Do the number of rows and the sum agree with the source table?** One short note at the end.

## We save the sheet

`⌘S`, then right-click the sheet tab → **Rename File** → `04_01_joins.sql`. We rename and delete sheets only in DBeaver, not in Finder.

## Programmer's tricks

The first rule can be checked even before the join: are there repeated keys in the second table? If each pair "municipality + year" appears once in the population, no call will find more than one match.

```sql
SELECT municipality, year, count(*)
FROM population
GROUP BY municipality, year
HAVING count(*) > 1;
```

An empty table and `No data`: there are no repeats. `HAVING` is a condition that the server checks after sorting into piles: "keep the piles with more than one row". This check is worth making before every new join.

## Worth knowing

The INE codes with which we replaced the names today have been given to municipalities since 1970, alphabetically within each province [3]. A new municipality gets a code starting with a nine, and the code of a municipality that no longer exists is never used again [3]. That is why a code is more reliable than a name: a name can change, even change language, while a code stays with a place for ever.

## Possible errors

**There are more rows after the join than in the source table.** The rows have multiplied: several rows of the second table matched one row. The key is missing something, as ours was without the year.

**There are fewer rows than in the source table.** Some rows found no match and disappeared. We look for them with a left join and `… IS NULL` and see how the key is written in the two tables.

**`column reference "municipality" is ambiguous`, code `42702`.** A column with this name is in both tables, and the server does not know which to take. We write the table's short name before the column: `c.municipality`.

**`relation "municipality_codes" already exists`, code `42P07`.** The dictionary has already been created, for example the first time through the lesson. We do not run the `CREATE TABLE` and `INSERT` notes a second time: the rows are already in the dictionary. We go straight to the check `78`, `78`, `78`.

## What we understood

When the answer lies in two tables, each row of one table has to find its row in the other. Rows find each other not by their position in the table but by shared values, the key. We found the key the way a person looks for it: we took one real row and asked ourselves how we recognise its match.

- A join `JOIN … ON` makes pairs of rows whose key matches, and keeps only pairs.
- If the key is missing something, rows multiply: that is what happened until we added the year.
- If the key is written differently, rows silently disappear: that is what happened with Franco (El) and Regueras (Las).
- A left join `LEFT JOIN` keeps all the rows of the left table; with the condition `… IS NULL` it shows the rows without a match.
- Names are unreliable, codes are reliable, and a dictionary translates one into the other.
- After a join, the number of rows and the sum must agree with the source table.

This is how any tables are joined in any database. For the span record sheet we will join calls, forest, fires and terrain in the same way.

## Three questions

**1. Why did the three Campumanes rows turn into 93 when we joined by municipality alone?**

:::{dropdown} Answer

Lena has 31 rows in the population table, one per year, and all of them have the municipality Lena. Each of the three call rows found 31 pairs: 3 × 31 = 93. We did not give the server the whole key: we forgot the year.
:::

**2. Why did the Franco (El) rows disappear in the join, and how did we find them?**

:::{dropdown} Answer

In the population table this municipality is written as "Franco, El", and in the calls as "Franco (El)". For the server these are different texts, so no match was found, and `JOIN` keeps only pairs. We found them with a left join: it keeps all the call rows, and in rows without a match the population columns are empty.
:::

**3. Why do we need the dictionary "name → code"?**

:::{dropdown} Answer

Names are written differently, but an INE code is given once and does not change. The 112 data have no codes, so the dictionary translates the name into a code, and by code and year a call finds exactly one population row.
:::

## Warm-up

The first five tasks go through the steps of the lesson in order on data from 2019.

**4. We join the Aller rows for 2019 with the population by municipality alone. How many rows do we get, and why?**

:::{dropdown} Answer

```sql
SELECT count(*)
FROM calls_112 c
JOIN population p ON p.municipality = c.municipality
WHERE c.municipality = 'Aller'
  AND c.incident_date BETWEEN '2019-01-01' AND '2019-12-31';
```

`868`. Aller has 28 rows for 2019, and each found 31 pairs: 28 × 31 = 868.
:::

**5. We add the year to the key. How many rows and incidents now?**

:::{dropdown} Answer

```sql
SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date)
WHERE c.municipality = 'Aller'
  AND c.incident_date BETWEEN '2019-01-01' AND '2019-12-31';
```

`28` rows and `29` incidents, as Aller has in the calls table. Each row found one match.
:::

**6. Which 2019 rows find no match in the join by municipality and year?**

:::{dropdown} Answer

```sql
SELECT c.municipality, count(*) AS n_rows, sum(c.incidents) AS n_incidents
FROM calls_112 c
LEFT JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date)
WHERE p.ine_code IS NULL
  AND c.incident_date BETWEEN '2019-01-01' AND '2019-12-31'
GROUP BY c.municipality;
```

Franco (El): 36 rows and 38 incidents; Regueras (Las): 21 rows and 21 incidents. These are the same two municipalities as in the lesson.
:::

**7. We join the 2019 calls with the population through the dictionary. Does the answer agree with the calls table?**

:::{dropdown} Answer

```sql
SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN municipality_codes m ON m.name_112 = c.municipality
JOIN population p
  ON p.ine_code = m.ine_code
 AND p.year = extract(year FROM c.incident_date)
WHERE c.incident_date BETWEEN '2019-01-01' AND '2019-12-31';
```

`3054` rows and `3373` incidents, the same as in the calls table for 2019. Nothing got lost or multiplied.
:::

**8. Which municipality was first by incidents per 1,000 residents in 2019, and what did Lena have?**

:::{dropdown} Answer

This is the note of section 8, only with the range `BETWEEN '2019-01-01' AND '2019-12-31'`. First is Pesoz: 8 incidents for 147 residents, 54.42 per 1,000. Lena has 54 incidents for 10,890 residents, 4.96 per 1,000. And again the top place goes to a municipality of about a hundred and fifty people.
:::

The last three tasks are on what we learnt earlier.

**9. How many municipalities had 10,000 residents or more in 2025?**

:::{dropdown} Answer

```sql
SELECT count(*)
FROM population
WHERE year = 2025
  AND population >= 10000;
```

`19`.
:::

**10. What happens if the INE file is loaded with `COPY` without `HEADER true`?**

:::{dropdown} Answer

The line with the column names goes into the table as an ordinary data row: `COPY` reports 7,348 rows instead of 7,347.
:::

**11. How do we turn the text `'10.382'` from the INE table into the number 10382?**

:::{dropdown} Answer

`CAST(replace('10.382', '.', '') AS integer)`. Here the point separates thousands, so we first remove it and then turn the text into a whole number.
:::

## Sources

1. PostgreSQL 18 Documentation, 7.2.1.1. Joined Tables – https://www.postgresql.org/docs/18/queries-table-expressions.html (checked 18.12.2026).
2. PostgreSQL 18 Documentation, Appendix A. PostgreSQL Error Codes: `42702`, `42P07` – https://www.postgresql.org/docs/18/errcodes-appendix.html (checked 18.12.2026).
3. INE, "Relación de Municipios y sus Códigos por Provincias", metadata: a five-digit code; codes since 1970, alphabetical within the province; new municipalities get codes starting with 9; the codes of municipalities that no longer exist are not reused – https://www.ine.es/dynt3/metadatos/es/RespuestaDatos.html?oper=185 (checked 18.12.2026).
4. INE, "Asturias: Población por municipios y sexo" (table 2886) – https://www.ine.es/jaxiT3/Tabla.htm?t=2886 (checked 20.12.2026). CC BY 4.0, «Elaboración propia con datos extraídos del sitio web del INE: www.ine.es».
5. The book's data sheet, `data/README.md` – https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md (checked 20.12.2026). «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» All the numbers in the lesson come from queries to the database.
