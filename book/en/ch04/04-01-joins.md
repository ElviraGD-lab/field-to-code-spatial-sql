---
title: "Lesson 4.1. Joining tables"
---

## What we already know

**What we already have.** Two tables.
- `calls_112`: the 112 calls. One row is a day, a municipality, a locality and an incident type together, plus the number of incidents. In all, 32,847 rows and 35,461 incidents.
- `population`: the population. One row is a municipality and a year, plus the number of residents. There are 78 municipalities over 31 years (1996–2026), that is, 2,418 rows. Each municipality has a name and an INE code.

So far we can ask questions of one table: pick rows, count them, sort them into piles.

**What we cannot do yet.** In 2025 Gijón had 241 incidents and Lena 58. Where do trees and power lines cause people more trouble? We cannot compare the counts: Gijón has 269,894 residents and Lena 10,382. We need a rate: how many incidents there are per 1,000 residents. But the incidents are in one table and the residents in another.

Almost everything in our database is built this way: a call row knows only the municipality name, while the residents, the code and everything else about the municipality are in another table. The answer comes from two tables.

**What we do today.** We learn to join two tables so that each row of one table gets the right row of the other. And we learn to check that nothing has multiplied or got lost on the way.

## The wrong picture: "put the tables side by side"

We take three calls and two population rows:

| call | municipality |
|---|---|
| 1 | Lena |
| 2 | Gijón |
| 3 | Lena |

| municipality | residents |
|---|---|
| Gijón | 269,894 |
| Lena | 10,382 |

The first idea that comes to mind is to put the tables side by side, row against row. Then the first call, from Lena, gets the population of Gijón, and the third call gets no match at all.

The order of rows in a table means nothing. A table does not know which of its rows is "about the same thing" as a row of another table. **Rows are joined not by position but by a shared value.**

## Concept 1. The key

**In short:** a key is a value that is in both tables and by which a row of one table is found in the other.

We ask ourselves: by what feature would we ourselves see that two rows are about the same thing? In our example it is the municipality name. A call from Lena looks for the Lena row in the population table:

| call | municipality | residents |
|---|---|---|
| 1 | Lena | 10,382 |
| 2 | Gijón | 269,894 |
| 3 | Lena | 10,382 |

We get three rows, as many as there are calls. Each call found exactly one match.

## Concept 2. The join

**In short:** a join is a new table in which each row is made of a pair of rows from two tables with the same key. In Spanish it is called unión; in English and in SQL, join.

The server does it like this. It goes through the pairs "row of the first table + row of the second" and keeps those where the key matches. Everything that follows comes from this simple rule.

## Concept 3. How many matches one row gets

**In short:** a row of the first table gets as many matches as there are rows with its key in the second.

We change the example. Suppose Lena has two rows in the population table, for 2024 and for 2025. Then each call from Lena finds two matches, and three calls give five rows. The Lena calls are counted twice, the sum of incidents grows, and the server shows no error.

In the real table each municipality has 31 rows, one per year. If we join by name alone, each call multiplies 31 times: 32,292 call rows give 32,292 × 31 = 1,001,052 rows.

Hence the **first rule of joining**: in the second table, one key value must match no more than one row. Before a join we ask ourselves: how many rows of the second table will match one of our rows?

## Concept 4. A key of two values

**In short:** if one value is not enough to find a single row, the key is made of several.

A population row is a municipality **and** a year. So a call must look for its municipality **and** the year of its date: a call from Lena on 28 October 2018 looks for the row "Lena, 2018". There is one such row, and the multiplication is gone.

## Concept 5. A row without a match

**In short:** a join keeps only pairs. A row that found no match silently disappears.

The join by name and year gives 32,292 rows, but there are 32,847 calls. So 555 rows got lost. Whose rows are they?

To see them there is another join, the **left** join (`LEFT JOIN`). It keeps all the rows of the first table and, where there is no match, puts an empty value (`NULL`). All that is left is to pick the rows with the empty value.

We find two municipalities: Franco (El) with 365 rows and Regueras (Las) with 190 rows. In the INE table they are written as "Franco, El" and "Regueras, Las". It is the same place, only written differently.

Hence the **second rule of joining**: the key must be written the same way in both tables.

## Concept 6. A code instead of a name

**In short:** names are written differently, but a code is given once and does not change.

INE gives each municipality a five-digit code. The first two digits are the province (33 is Asturias), the next three the municipality itself: for Lena it is `33033`. The 112 data have no codes, only names.

So we set up a small **dictionary** table: "name in the 112 data → INE code", 78 rows.
- For 76 municipalities the names in the two tables match, and the code can be taken from the population table.
- We add two municipalities by hand.

Now the path is this: a call finds its name in the dictionary (it is written exactly the same way, since the dictionary is made from the calls themselves), and through the code it finds the population.

## Concept 7. Checking a join

**In short:** after a join, the number of rows and the sum must match the source table.

The calls have 32,847 rows and 35,461 incidents. If there are more rows after the join, they have multiplied: the first rule is broken. If there are fewer, they have got lost: the second rule is broken. This check is made every time, and it takes one note.

## The answer to our question

Incidents per 1,000 residents in 2025: 5.59 in Lena, 0.89 in Gijón, 3.17 in all of Asturias (3,210 incidents for 1,013,529 residents). Ponga is the highest: 29 incidents for 576 residents, that is, 50.35.

What this measure means and what it does not:
- **An incident is recorded where it happened, not where the caller lives.** The road and the pass to León run through Lena. Half of Lena's incidents in 2025 (29 of 58) are a tree or branch on the road. Trees fall on everyone who drives through, but we divide only by the residents.
- **A small denominator makes the number unstable.** Pesoz has 134 residents. Six incidents give 44.78 per 1,000, and one more incident would raise the number by almost 7.5.
- **The measure compares places but does not say where it is more dangerous.** For that we need other denominators: the length of roads, the length of lines, the area of forest.

## Writing it in SQL

The whole logic is already clear; all that is left is to write it down. We open a new sheet for the `pajares` database (**SQL ▾ → New SQL script**).

How we run the notes: one note is one grey block and one press of `⌘↩` with the cursor inside it. Right below the block it says what the server answers.

**Step 1. We join by name alone and see what happens:**

```sql
SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN population p ON p.municipality = c.municipality;
```

- `calls_112 c` and `population p` are short names for the tables, so that we do not have to write the long ones.
- `JOIN population p ON …`: "join with the population table; a pair is where the condition after `ON` is true".
- `p.municipality = c.municipality` is the condition: the name in the population equals the name in the call.

Answer: `1,001,052` rows and `1,081,094` incidents. The rows have multiplied 31 times: this is Concept 3.

![Fig. 1. The whole table, key by name: 1,001,052 rows and 1,081,094 incidents (1).](../../images/ch04/04-01-02-multiplied.png)

**Step 2. We add the year to the key:**

```sql
SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date);
```

`AND p.year = extract(year FROM c.incident_date)` is the second condition of the key: the year of the population row equals the year of the call date.

Answer: `32,292` rows and `34,874` incidents. No multiplication, but compared with 32,847, 555 rows are missing.

![Fig. 2. Key by name and year: 32,292 rows and 34,874 incidents (1).](../../images/ch04/04-01-03-name-and-year.png)

**Step 3. We look for rows without a match:**

```sql
SELECT c.municipality, count(*) AS n_rows, sum(c.incidents) AS n_incidents
FROM calls_112 c
LEFT JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date)
WHERE p.ine_code IS NULL
GROUP BY c.municipality;
```

- `LEFT JOIN` keeps all the calls, and for those without a match the population columns are empty.
- `WHERE p.ine_code IS NULL` keeps exactly those rows.

Answer: two rows. `Franco (El)`: 365 rows and 389 incidents; `Regueras (Las)`: 190 rows and 198 incidents.

![Fig. 3. The condition "nothing on the right" (2) and the lost rows: Franco (El) and Regueras (Las) (1).](../../images/ch04/04-01-04-left-join.png)

**Step 4. We build the dictionary.** We create an empty table:

```sql
CREATE TABLE municipality_codes (
    name_112 text NOT NULL,
    ine_code text NOT NULL
);
```

`Updated Rows 0`: the table is created, empty for now.

![Fig. 4. The dictionary table is created: Updated Rows 0 (1); a DBeaver message about the new command (2).](../../images/ch04/04-01-05-create-dictionary.png)

We put into it the 76 municipalities whose names match:

```sql
INSERT INTO municipality_codes (name_112, ine_code)
SELECT DISTINCT c.municipality, p.ine_code
FROM calls_112 c
JOIN population p
  ON p.municipality = c.municipality
 AND p.year = 2026;
```

We take the pairs "name – code" from the join. `DISTINCT` keeps each pair once. The year 2026 is taken only so that each municipality has one population row.

`Updated Rows 76`.

We add by hand the two municipalities that are written differently:

```sql
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Franco (El)', '33023'),
       ('Regueras (Las)', '33054');
```

`Updated Rows 2`.

We check the dictionary against the first rule: it must have 78 rows, 78 different names and 78 different codes.

```sql
SELECT count(*), count(DISTINCT name_112), count(DISTINCT ine_code)
FROM municipality_codes;
```

`78`, `78`, `78`. Each name matches one row, and so does each code.

**Step 5. We join three tables and check:**

```sql
SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN municipality_codes m ON m.name_112 = c.municipality
JOIN population p
  ON p.ine_code = m.ine_code
 AND p.year = extract(year FROM c.incident_date);
```

First a call finds its name in the dictionary, then by code and year it finds the population.

`32,847` rows and `35,461` incidents, exactly as in the calls table. Nothing has multiplied or got lost.

**Step 6. We answer the question of the lesson:**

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

We sort the 2025 calls into piles by municipality, add up the incidents and divide by the residents. We write `1000.0` with a fractional part so that the division does not throw away the fraction.

77 rows: Degaña had no calls in 2025. Ponga comes first with 50.35. Lena has 5.59, Gijón 0.89.

## Applying it to any data

Every time we join tables (calls with population, calls with the dictionary, the dictionary with population), we ask ourselves the same three questions:
1. **By what value does a row of one table find a row of the other?** This is the key.
2. **How many rows of the second table match one of our rows?** There must be one. If there are more, the key is missing something: that is what happened when we forgot the year.
3. **Did every row find a match?** We check with `LEFT JOIN … IS NULL`. If some did not, we look for why the key is written differently.

And at the end we check the number of rows and the sum against the source table.

## We save the sheet

`⌘S`, then right-click the sheet tab → **Rename File** → `04_01_joins.sql`. We rename and delete sheets only in DBeaver, not in Finder.

## Programmer's tricks

The first rule can be checked even before the join: does the second table have repeated keys?

```sql
SELECT municipality, year, count(*)
FROM population
GROUP BY municipality, year
HAVING count(*) > 1;
```

An empty table and `No data`: no pair "name + year" repeats, so each call will find no more than one row. It is a good habit to make this check before every new join.

## Worth knowing

The INE codes we used today have been given to municipalities since 1970, alphabetically within each province [3]. A new municipality gets a code starting with a nine, and the code of a municipality that no longer exists is never used again [3]. That is why a code is more reliable than a name: a name can change, even change language, while a code stays with a place for ever.

## Possible errors

**There are more rows after the join than in the source table.** The rows have multiplied: several rows of the second table matched one row. The key is missing something, as ours was without the year.

**There are fewer rows than in the source table.** Some rows found no match. We look for them with `LEFT JOIN … IS NULL` and see how the key is written in the two tables.

**`column reference "municipality" is ambiguous`, code `42702`.** A column with this name is in both tables, and the server does not know which to take. We write the table name before the column: `c.municipality`.

**`relation "municipality_codes" already exists`, code `42P07`.** The dictionary has already been created. There is no need to run the `CREATE TABLE` note a second time.

## What we understood

Tables are joined not by the order of their rows but by a shared value, the key. A join makes pairs of rows with the same key, so a row gets as many matches as there are rows with its key in the second table. Hence two rules:
- one key value, no more than one row in the second table; otherwise the rows multiply;
- the key is written the same way in both tables; otherwise rows silently disappear.

If one value is not enough, the key is made of several, like "municipality + year". `LEFT JOIN … IS NULL` finds rows without a match. Names are unreliable, codes are reliable, and a dictionary translates one into the other. After a join, the number of rows and the sum must match the source table.

## Three questions

**1. Why did joining by name alone give 31 times as many rows?**

:::{dropdown} Answer

In the population table each municipality has 31 rows, one per year. Each call found 31 matches. The first rule is broken: one key value must match one row in the second table.
:::

**2. Why did the Franco (El) rows disappear in the join, and how did we find them?**

:::{dropdown} Answer

In the INE table this municipality is written as "Franco, El". The key is written differently, so no match was found, and a plain join keeps only pairs. We found them with `LEFT JOIN`: it keeps all the calls, and in rows without a match the population columns are empty.
:::

**3. Why do we need the dictionary "name → code"?**

:::{dropdown} Answer

Names are written differently, but an INE code is given once. The dictionary translates the name from the 112 data into a code, and by code and year a call finds exactly one population row.
:::

## Warm-up

The first five tasks go through the steps of the lesson in order on data from 2019.

**4. We join the Aller rows for 2019 with the population by name alone. How many rows do we get?**

:::{dropdown} Answer

```sql
SELECT count(*)
FROM calls_112 c
JOIN population p ON p.municipality = c.municipality
WHERE c.municipality = 'Aller'
  AND c.incident_date BETWEEN '2019-01-01' AND '2019-12-31';
```

`868`. Aller has 28 rows for 2019, and each found 31 matches: 28 × 31 = 868.
:::

**5. We add the year to the key. How many rows now?**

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

**6. Which 2019 rows find no match in the join by name and year?**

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

**7. We join the 2019 calls with the population through the dictionary. Does the answer match the calls table?**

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

This is the note of step 6, only with the range `BETWEEN '2019-01-01' AND '2019-12-31'`. First is Pesoz: 8 incidents for 147 residents, 54.42 per 1,000. Lena has 54 incidents for 10,890 residents, 4.96 per 1,000. And again the top of the list is a municipality of about a hundred and fifty people.

The last three tasks are on what we learnt earlier.
:::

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
4. INE, "Asturias: Población por municipios y sexo" (table 2886) – https://www.ine.es/jaxiT3/Tabla.htm?t=2886. CC BY 4.0, «Elaboración propia con datos extraídos del sitio web del INE: www.ine.es».
5. The book's data sheet, `data/README.md` – https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md. «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» All the numbers in the lesson come from queries to the database.
