---
title: "Практикум 2. Глава 3"
---

Задачи по всей главе: отбор строк, вычисления в запросе, итоги по группам и чужая таблица в базе. Без объяснений и вперемешку.

## Как работать с практикумом

Отвечаем без подсказок и не заглядывая в уроки. Запросы пишем на новом листе в базе `pajares`, и перед каждым запуском называем ожидаемый ответ хотя бы примерно: больше или меньше, десятки или тысячи. Ответ к каждой задаче спрятан под кнопкой. Неверный прогноз — не провал, а самое полезное место практикума: там и прячется то, чего мы ещё не поняли.

## Вопросы

**1.** Почему в условии, где есть и `AND`, и `OR`, ставим скобки?

:::{dropdown} Ответ
`AND` связывает сильнее и выполняется первым. Без скобок условие часто значит не то, что мы хотели, а сервер не предупреждает.
:::

**2.** Когда удобнее `IN`, а когда `OR`?

:::{dropdown} Ответ
`IN` — когда один столбец сравниваем с несколькими значениями: короче и без ловушки со скобками. `OR` — когда условия о разных столбцах.
:::

**3.** Входят ли края в `BETWEEN` и почему промежуток дат спрашиваем только у столбца типа `date`?

:::{dropdown} Ответ
Оба края входят. С текстом `BETWEEN` сравнивал бы по буквам и захватил бы чужие даты; правильно сравниваются только настоящие даты.
:::

**4.** Что значат `%` и `_` в образце `LIKE`, и чем `ILIKE` отличается от `LIKE`?

:::{dropdown} Ответ
`%` — любые знаки в любом количестве, `_` — ровно один знак. `ILIKE` не различает заглавные и строчные буквы, `LIKE` различает.
:::

**5.** Почему `= NULL` не находит ни одной строки?

:::{dropdown} Ответ
Сравнение с `NULL` даёт «неизвестно», а `WHERE` пропускает только «да». Для пустоты есть `IS NULL`.
:::

**6.** Чем `extract` отличается от `to_char`?

:::{dropdown} Ответ
`extract` даёт число — для счёта, сравнения и сортировки. `to_char` даёт текст — для показа.
:::

**7.** Почему в `CASE` самое узкое условие ставим первым?

:::{dropdown} Ответ
`CASE` проверяет условия сверху вниз и останавливается на первом верном. Широкое условие наверху перехватит строки, которые должны были получить узкую подпись.
:::

**8.** Чем `coalesce` отличается от `NULLIF`?

:::{dropdown} Ответ
`coalesce` превращает `NULL` в значение, `NULLIF` — значение в `NULL`.
:::

**9.** Чем `HAVING` отличается от `WHERE`?

:::{dropdown} Ответ
`WHERE` отбирает строки до группировки, `HAVING` — стопки после группировки, по их итогам.
:::

**10.** Почему сырая таблица чужого файла — только текст, и что сделает `CAST('1.476' AS numeric)`?

:::{dropdown} Ответ
Пока мы не осмотрели файл, мы не знаем, что в нём; текст принимает всё. `CAST('1.476' AS numeric)` вернёт `1.476` — одну целую и 476 тысячных: точка тысяч прочитана как дробная.
:::

## Запросы

Таблицы — `calls_112` и `population`.

**11.** Сколько строк и инцидентов о линиях электропередачи (два типа: `Caída de tendido eléctrico o poste` и `Árbol o rama sobre tendido eléctrico`) в Mieres?

:::{dropdown} Ответ
```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Mieres'
  AND incident_type IN ('Caída de tendido eléctrico o poste',
                        'Árbol o rama sobre tendido eléctrico');
```

127 строк и 131 инцидент.
:::

**12.** В какой год в Mieres было больше всего строк и сколько?

:::{dropdown} Ответ
```sql
SELECT extract(year FROM incident_date) AS year, count(*) AS n_rows
FROM calls_112
WHERE municipality = 'Mieres'
GROUP BY year
ORDER BY n_rows DESC
LIMIT 1;
```

2024 год, 123 строки.
:::

**13.** Сколько строк Mieres приходится на месяцы с ноября по март и сколько на остальные?

:::{dropdown} Ответ
```sql
SELECT CASE
           WHEN extract(month FROM incident_date) IN (11, 12, 1, 2, 3) THEN 'Nov-Mar'
           ELSE 'Apr-Oct'
       END AS season,
       count(*) AS n_rows
FROM calls_112
WHERE municipality = 'Mieres'
GROUP BY season;
```

`Nov-Mar` — 591 строка, `Apr-Oct` — 491. Вместе 1082, все строки Mieres.
:::

**14.** Сколько разных населённых пунктов Mieres начинаются со слова `SAN` и пробела?

:::{dropdown} Ответ
```sql
SELECT count(DISTINCT locality)
FROM calls_112
WHERE municipality = 'Mieres' AND locality LIKE 'SAN %';
```

3 пункта.
:::

**15.** Во сколько дней в Mieres было 5 строк и больше?

:::{dropdown} Ответ
```sql
SELECT incident_date, count(*) AS n_rows
FROM calls_112
WHERE municipality = 'Mieres'
GROUP BY incident_date
HAVING count(*) >= 5;
```

31 день: столько строк в ответе.
:::

**16.** Сколько строк Mieres в среднем приходится на день с вызовами? Округлим до одного знака.

:::{dropdown} Ответ
```sql
SELECT round(count(*) * 1.0 / count(DISTINCT incident_date), 1) AS rows_per_day
FROM calls_112
WHERE municipality = 'Mieres';
```

`1.8`.
:::

**17.** Сколько жителей было в Mieres в 1996, 2025 и 2026 годах?

:::{dropdown} Ответ
```sql
SELECT year, population
FROM population
WHERE municipality = 'Mieres' AND year IN (1996, 2025, 2026)
ORDER BY year;
```

1996 — 51 423, 2025 — 36 373, 2026 — 37 023.
:::

**18.** Сколько муниципалитетов Asturias в 2026 году имели 20 000 жителей и больше?

:::{dropdown} Ответ
```sql
SELECT count(*) FROM population WHERE year = 2026 AND population >= 20000;
```

7 муниципалитетов.
:::

## Найди ошибку

Сервер выполнил все записки без ошибки. Найдём, почему ответ не тот.

**19.** Вопрос: «сколько строк о линиях электропередачи в Mieres?» Ответ — 606.

```sql
SELECT count(*)
FROM calls_112
WHERE municipality = 'Mieres'
  AND incident_type = 'Caída de tendido eléctrico o poste'
   OR incident_type = 'Árbol o rama sobre tendido eléctrico';
```

:::{dropdown} Ответ
Без скобок `AND` выполнился первым: «обрывы в Mieres **или** деревья на проводах где угодно». Правильно — со скобками или через `IN`:

```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Mieres'
  AND incident_type IN ('Caída de tendido eléctrico o poste',
                        'Árbol o rama sobre tendido eléctrico');
```

127 строк.
:::

**20.** Вопрос: «сколько строк в каждом месяце, по порядку календаря». Ответ начинается с `Apr`.

```sql
SELECT to_char(incident_date, 'Mon') AS month_name, count(*) AS n_rows
FROM calls_112
WHERE municipality = 'Mieres'
GROUP BY month_name
ORDER BY month_name;
```

:::{dropdown} Ответ
`to_char(…, 'Mon')` — текст, и сортировка пошла по алфавиту. Сортируем по номеру месяца:

```sql
SELECT extract(month FROM incident_date) AS month,
       to_char(incident_date, 'Mon') AS month_name,
       count(*) AS n_rows
FROM calls_112
WHERE municipality = 'Mieres'
GROUP BY month, month_name
ORDER BY month;
```
:::

**21.** Вопрос: «сколько инцидентов на 1000 жителей было в Mieres в 2025 году». Жителей мы взяли из таблицы INE за 2025 год, 36 373. Ответ — 0.

```sql
SELECT sum(incidents) / 36373 * 1000 AS per_1000
FROM calls_112
WHERE municipality = 'Mieres'
  AND extract(year FROM incident_date) = 2025;
```

:::{dropdown} Ответ
Сумма инцидентов и число жителей — целые, и `88 / 36373` нацело даёт 0; умножение на 1000 уже ничего не спасает. Делаем деление дробным и умножаем до деления:

```sql
SELECT round(sum(incidents) * 1000.0 / 36373, 2) AS per_1000
FROM calls_112
WHERE municipality = 'Mieres'
  AND extract(year FROM incident_date) = 2025;
```

`2.42` инцидента на 1000 жителей.
:::

## Задание как на работе

**22.** Руководитель просит к завтрашнему совещанию короткую справку о вызовах 112 по деревьям и линиям в Mieres: сколько строк и инцидентов каждого типа за все годы, самый тяжёлый день, у какой доли строк не записан населённый пункт и сколько инцидентов пришлось на 1000 жителей в 2025 году. Напишем записки и три-четыре предложения справки.

Хороший ответ: каждое число — ответ записки; деление дробное; ясно сказано, что это вызовы в 112, а не проверенный ущерб; назван источник обеих таблиц (SEPA и INE) и период данных.

:::{dropdown} Ответ
Записки, например такие:

```sql
SELECT incident_type, count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Mieres'
GROUP BY incident_type
ORDER BY n_rows DESC;

SELECT incident_date, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Mieres'
GROUP BY incident_date
ORDER BY n_incidents DESC, incident_date
LIMIT 1;

SELECT count(*) AS n_rows,
       count(*) - count(locality) AS without_locality,
       round((count(*) - count(locality)) * 100.0 / count(*), 1) AS pct_without
FROM calls_112
WHERE municipality = 'Mieres';
```

И ещё одна — из задачи «Найди ошибку» выше, на 1000 жителей.

Справка: «За 15.06.2012–19.11.2026 в Mieres записано 1082 строки вызовов 112 о деревьях и линиях, 1154 инцидента; чаще всего — деревья и ветки на дорогах (543 строки). Самый тяжёлый день — 28.10.2018, 25 инцидентов. У 248 строк (22,9 %) населённый пункт не записан. В 2025 году — 2,42 инцидента на 1000 жителей (население INE на 1.1.2025 — 36 373). Это вызовы в 112, а не проверенный ущерб. Источники: SEPA – 112 Asturias, выгрузка 19.11.2026; INE, таблица 2886».
:::
