---
title: "Урок 5.1. Запрос по шагам"
---

## Что мы уже знаем

**Что у нас уже есть.** Таблица вызовов: одна строка — это день, муниципалитет, пункт и тип вместе. Значит, за один день у муниципалитета может быть несколько строк. Мы умеем отбирать, считать, раскладывать по стопкам, соединять и заменять пустое значение на своё (`coalesce`).

**Чего мы пока не можем.** Ответить на вопрос «сколько в среднем инцидентов в день у Lena?». Тот же вопрос можно задать о любом муниципалитете, о любом годе и о всей Asturias.

**Что сегодня.** Научимся отвечать на вопросы, которые решаются в два шага: сначала промежуточная таблица, потом вопрос к ней.

## Неверная картина 1: «строка — это день»

Возьмём настоящую неделю Lena — с понедельника 8 по воскресенье 14 декабря 2025 года. Вот все её строки в таблице вызовов:

| день | пункт | тип | инцидентов |
|---|---|---|---|
| 8 декабря | MUÑÓN FONDERO | Árbol o rama sobre vía o vehículo | 1 |
| 8 декабря | MUÑÓN FONDERO | Caída de árbol | 1 |
| 9 декабря | CAMPAS (LAS) (FELGUERAS) | Caída de árbol | 1 |
| 9 декабря | CAMPOMANES | Caída de tendido eléctrico o poste | 1 |
| 9 декабря | MUÑÓN FONDERO | Árbol o rama sobre vía o vehículo | 1 |
| 9 декабря | MUÑÓN FONDERO | Caída de árbol | 1 |
| 9 декабря | (пусто) | Árbol o rama sobre vía o vehículo | 1 |
| 9 декабря | (пусто) | Caída de árbol | 1 |

Если взять среднее по строкам, получится 8 инцидентов на 8 строк, то есть 1. Но строка — это не день. 8 декабря было 2 инцидента, 9 декабря — 6. Среднее на день с вызовами — (2 + 6) / 2 = 4. Это совсем другое число.

**Сначала строки надо сложить по дням, и только потом брать среднее от итогов дней.** Это итог от итогов.

## Неверная картина 2: «в таблице есть все дни»

В той же неделе семь дней, а в таблице только два: 8 и 9 декабря. Про спокойный день в журнал вызовов ничего не пишут. Поэтому 4 — это среднее только на день, **когда звонили**. А среднее на **любой** день недели — 8 инцидентов на 7 дней, то есть 1,14.

Оба числа верны, но отвечают на разные вопросы. Чтобы посчитать второе, нужны дни, которых в таблице нет. Их придётся создать самим — нужен календарь.

## Понятие 1. Промежуточная таблица

**Коротко:** промежуточная таблица — это ответ одной записки, к которому мы задаём следующий вопрос.

Сначала выписываем на отдельный лист итог каждого дня, потом считаем по этому листу среднее и наибольшее. В SQL такой лист можно поставить прямо внутрь другой записки, на место таблицы. Это **подзапрос** — записка в скобках внутри записки.

## Понятие 2. Имя для промежуточной таблицы

**Коротко:** промежуточной таблице можно дать имя в начале записки и дальше пользоваться им, как обычной таблицей.

Подзапросы внутри подзапросов быстро становятся нечитаемыми. Удобнее сказать сначала: «пусть `days` — это итоги по дням», а потом спокойно задать вопрос к `days`. Это слово `WITH` («с»). Имя живёт только внутри этой записки, в базе такой таблицы не появляется.

## Понятие 3. Календарь

**Коротко:** если в данных нет того, о чём мы спрашиваем (спокойных дней), это надо создать.

Функция `generate_series` сама создаёт ряд: все дни от 1 января до 31 декабря или все числа от 1 до 12. Это настенный календарь, на котором есть каждый день.

## Понятие 4. Пустое — это ноль

**Коротко:** соединяем календарь с итогами дней так, чтобы все дни календаря остались, а у дней без вызовов итог стал нулём.

Главный здесь календарь, поэтому берём левое соединение: дни без пары останутся, но с пустым итогом. Мы спрашиваем себя, что значит «пусто» у такого дня. Вызовов не было, значит, ноль. `coalesce(итог, 0)` ставит этот ноль. Без него среднее пропустило бы пустые дни и снова посчитало бы только дни с вызовами.

## Понятие 5. Есть ли хоть одна строка

**Коротко:** `EXISTS` проверяет, есть ли у строки хоть одна пара в другой таблице. `NOT EXISTS` проверяет, что нет ни одной.

Вопрос «у каких муниципалитетов за год не было ни одного вызова?» — это не подсчёт, а проверка «есть или нет». У Lena сотни вызовов, но для этого вопроса важно только одно: есть хоть один или нет.

## Записываем в SQL

Как запускаем: одна записка — один серый блок и одно нажатие `⌘↩`. Записки длинные, поэтому **внутри одной записки не оставляем пустых строк**. По пустой строке DBeaver решает, что записка кончилась. Все записки урока только читают данные.

**Шаг 1. Итоги по дням для всей Asturias:**

```sql
SELECT incident_date, sum(incidents) AS day_total
FROM calls_112
GROUP BY incident_date
ORDER BY day_total DESC
LIMIT 5;
```

Пять самых тяжёлых дней. Первый — `2019-11-03`, `423` инцидента. День сильного снегопада 28 октября 2018 года только пятый: `259`.

**Шаг 2. Среднее от итогов дней — через подзапрос:**

```sql
SELECT round(avg(day_total), 2) AS avg_per_day,
       count(*) AS days_with_calls
FROM (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    GROUP BY incident_date
) AS days;
```

Записка в скобках — это лист итогов, по строке на день. `AS days` — его имя. Внешняя записка считает среднее уже по дням.

`7.85` и `4515`: в день с вызовами в среднем 7,85 инцидента, таких дней 4515.

**Шаг 3. Самый тяжёлый день — через `WITH`:**

```sql
WITH days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    GROUP BY incident_date
)
SELECT incident_date, day_total
FROM days
WHERE day_total = (SELECT max(day_total) FROM days);
```

Сначала даём имя листу итогов, потом спрашиваем: какие дни имеют итог, равный наибольшему?

`2019-11-03`, `423`. Если бы наибольший итог был у нескольких дней, записка показала бы их все.

**Шаг 4. Lena, 2025 год, дни с вызовами:**

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT count(*) AS days_with_calls,
       sum(day_total) AS incidents,
       round(avg(day_total), 2) AS avg_per_call_day
FROM lena_days;
```

`30`, `58`, `1.93`: в день, когда звонили, было 1,93 инцидента. Но это среднее только по 30 дням.

**Шаг 5. Календарь 2025 года:**

```sql
SELECT count(*)
FROM generate_series('2025-01-01'::date, '2025-12-31'::date, interval '1 day') AS g;
```

- `generate_series(начало, конец, шаг)` — ряд от начала до конца.
- `::date` — короткая запись `CAST(… AS date)`: «считай текст датой».
- `interval '1 day'` — шаг в один день.

`365`. В календаре есть каждый день года.

**Шаг 6. Календарь и вызовы вместе:**

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
),
calendar AS (
    SELECT g::date AS day
    FROM generate_series('2025-01-01'::date, '2025-12-31'::date, interval '1 day') AS g
)
SELECT count(*) AS days_total,
       count(ld.incident_date) AS days_with_calls,
       count(*) - count(ld.incident_date) AS days_without_calls,
       round(avg(coalesce(ld.day_total, 0)), 2) AS avg_per_day
FROM calendar c
LEFT JOIN lena_days ld ON ld.incident_date = c.day;
```

- Два промежуточных ответа через запятую: итоги дней Lena и календарь.
- `g::date` — `generate_series` для дат отдаёт дату со временем, полночь, и мы превращаем её обратно в дату.
- `LEFT JOIN` оставляет все дни календаря.
- `count(ld.incident_date)` не считает пустые значения, поэтому даёт дни с вызовами.
- `coalesce(…, 0)` превращает пустой итог в ноль.

`365`, `30`, `335`, `0.16`. В обычный день 2025 года у Lena было 0,16 инцидента, то есть примерно один раз в шесть дней. А в день с вызовами — 1,93. В отчёте всегда пишут, какое из средних взято.

**Шаг 7. Муниципалитеты без вызовов за 2025 год:**

```sql
SELECT m.name_112
FROM municipality_codes m
WHERE NOT EXISTS (
    SELECT 1
    FROM calls_112 c
    WHERE c.municipality = m.name_112
      AND c.incident_date BETWEEN '2025-01-01' AND '2025-12-31'
);
```

- Для каждого муниципалитета словаря подзапрос ищет его вызовы 2025 года.
- `NOT EXISTS` правда, если не нашлось ни одного.
- `SELECT 1` — что выбирает подзапрос, неважно: смотрят только на то, есть ли строки.

`Degaña`.

## Применяем к любым данным

Каждый раз, когда в данных записаны только события, а вопрос задают про каждый промежуток (день, час, месяц), мы спрашиваем себя: есть ли в таблице спокойные промежутки? Если нет — строим календарь, соединяем `LEFT JOIN` и ставим `coalesce(…, 0)`.

`generate_series` строит ряд и из обычных чисел. Например, все 12 месяцев:

```sql
WITH lena_months AS (
    SELECT extract(month FROM incident_date)::int AS month,
           sum(incidents) AS incidents
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY extract(month FROM incident_date)
)
SELECT g.month, coalesce(lm.incidents, 0) AS incidents
FROM generate_series(1, 12) AS g(month)
LEFT JOIN lena_months lm ON lm.month = g.month
ORDER BY g.month;
```

`AS g(month)` — имя ряда и его столбца.

12 строк: 6, 4, 5, 5, 2, 1, 1, **0**, 4, 3, 13, 14. Август без вызовов виден только благодаря календарю.

## Сохраняем лист

`⌘S` → **Rename File** → `05_01_steps.sql`.

## Секреты программиста

Итог можно посчитать только по строкам, которые подходят под условие, словом `FILTER`:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
),
calendar AS (
    SELECT g::date AS day
    FROM generate_series('2025-01-01'::date, '2025-12-31'::date, interval '1 day') AS g
)
SELECT count(*) FILTER (WHERE ld.incident_date IS NULL) AS days_without_calls,
       count(*) FILTER (WHERE ld.day_total >= 3) AS days_with_3_or_more
FROM calendar c
LEFT JOIN lena_days ld ON ld.incident_date = c.day;
```

`335` дней без вызовов и `6` дней, когда инцидентов было три и больше. В одной записке можно посчитать сколько угодно таких итогов.

## Это интересно

Самый тяжёлый день ряда, 3 ноября 2019 года, совпал с бурей Amelie — первым глубоким циклоном с собственным именем в сезоне 2019–2020 [2]. Циклон образовался 2 ноября над Северной Атлантикой путём «взрывного циклогенеза»: давление в его центре падало очень быстро [2]. На 3 ноября в Asturias действовало красное предупреждение о явлениях на побережье, а в аэропорту Asturias порыв ветра достиг 130 км/ч [2]. В нашей таблице о погоде нет ни слова, но этот день нашёлся одной запиской с `WITH`.

## Возможные ошибки

**Среднее «на день» получилось слишком большим.** Оно посчитано только по дням с вызовами. Нужен календарь, `LEFT JOIN` и `coalesce(…, 0)`.

**`syntax error at end of input`, код `42601`.** Внутри записки осталась пустая строка, и DBeaver отправил серверу только начало. Убираем пустые строки внутри записки.

**`more than one row returned by a subquery used as an expression`, код `21000`.** После `=` подзапрос вернул несколько строк, а ждали одно число. Внутри должна быть итоговая функция без `GROUP BY`.

**`subquery in FROM must have an alias`.** Так отвечают старые версии PostgreSQL и другие базы, если у подзапроса нет имени. Дописываем `AS имя`.

**DBeaver показывает не все строки.** Он загружает первые 200. Сколько строк всего, считаем через `count(*)`.

## Что мы поняли

Строка таблицы — не всегда то, о чём мы спрашиваем. Если вопрос про дни, а строки — про случаи, сначала нужна промежуточная таблица итогов по дням, а потом вопрос к ней.
- Подзапрос ставит промежуточную таблицу внутрь записки.
- `WITH` даёт ей имя, и записка читается как фраза.
- Если в данных нет спокойных промежутков, их создаёт `generate_series`. Вместе с `LEFT JOIN` и `coalesce(…, 0)` он даёт среднее на каждый день, а не только на дни с событиями.
- `EXISTS` и `NOT EXISTS` отвечают на вопрос «есть хоть одна или нет».

## Три вопроса

**1. Почему среднее на день нельзя взять как `avg(incidents)` по таблице?**

:::{dropdown} Ответ

Строка — это не день, а один случай: день, пункт и тип вместе. Сначала строки складывают по дням, потом берут среднее от итогов дней.
:::

**2. Чем отличаются 1,93 и 0,16 у Lena за 2025 год?**

:::{dropdown} Ответ

1,93 — среднее только по 30 дням с вызовами. 0,16 — по всем 365 дням: календарь даёт каждый день, а дни без вызовов получают ноль.
:::

**3. Почему для вопроса «у кого не было ни одного вызова» подходит `NOT EXISTS`, а не подсчёт?**

:::{dropdown} Ответ

Это вопрос «есть или нет», а не «сколько». `NOT EXISTS` правда, если подзапрос не нашёл ни одной строки. Строки при этом не размножаются.
:::

## Разминка

Первые пять заданий проходят шаги урока на вызовах Aller за 2024 год.

**4. Сколько у Aller в 2024 году дней с вызовами, инцидентов и сколько в среднем на день с вызовами? Через подзапрос.**

:::{dropdown} Ответ

```sql
SELECT count(*) AS days_with_calls,
       sum(day_total) AS incidents,
       round(avg(day_total), 2) AS avg_per_call_day
FROM (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Aller'
      AND incident_date BETWEEN '2024-01-01' AND '2024-12-31'
    GROUP BY incident_date
) AS aller_days;
```

`10`, `12`, `1.20`.
:::

**5. В какие дни было больше всего инцидентов? Через `WITH`.**

:::{dropdown} Ответ

```sql
WITH aller_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Aller'
      AND incident_date BETWEEN '2024-01-01' AND '2024-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total
FROM aller_days
WHERE day_total = (SELECT max(day_total) FROM aller_days)
ORDER BY incident_date;
```

`2024-04-06` и `2024-12-04`, по `2`. `LIMIT 1` показал бы только один из них.
:::

**6. Сколько дней в календаре 2024 года?**

:::{dropdown} Ответ

```sql
SELECT count(*)
FROM generate_series('2024-01-01'::date, '2024-12-31'::date, interval '1 day') AS g;
```

`366`: год високосный.
:::

**7. Сколько дней без вызовов и сколько инцидентов на любой день?**

:::{dropdown} Ответ

```sql
WITH aller_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Aller'
      AND incident_date BETWEEN '2024-01-01' AND '2024-12-31'
    GROUP BY incident_date
),
calendar AS (
    SELECT g::date AS day
    FROM generate_series('2024-01-01'::date, '2024-12-31'::date, interval '1 day') AS g
)
SELECT count(*) AS days_total,
       count(ad.incident_date) AS days_with_calls,
       count(*) - count(ad.incident_date) AS days_without_calls,
       round(avg(coalesce(ad.day_total, 0)), 2) AS avg_per_day
FROM calendar c
LEFT JOIN aller_days ad ON ad.incident_date = c.day;
```

`366`, `10`, `356`, `0.03`. На день с вызовами 1,20, на любой день 0,03.
:::

**8. У каких муниципалитетов не было вызовов в 2019 году?**

:::{dropdown} Ответ

```sql
SELECT m.name_112
FROM municipality_codes m
WHERE NOT EXISTS (
    SELECT 1
    FROM calls_112 c
    WHERE c.municipality = m.name_112
      AND c.incident_date BETWEEN '2019-01-01' AND '2019-12-31'
);
```

`Yernes y Tameza`.

Три последних задания — на то, что мы прошли раньше.
:::

**9. Сколько строк изменила бы записка, которая исправляет `MOREDA` в Aller? Ничего не меняем.**

:::{dropdown} Ответ

```sql
SELECT count(*)
FROM calls_112
WHERE municipality = 'Aller'
  AND locality = 'MOREDA';
```

`16`. Это прогноз с тем же условием, что было бы в `UPDATE`.
:::

**10. Как записать Aller в словарь, чтобы записку можно было повторять?**

:::{dropdown} Ответ

```sql
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Aller', '33002')
ON CONFLICT DO NOTHING;
```

`Updated Rows 0`: Aller уже есть, ошибки нет.
:::

**11. Сколько инцидентов каждого типа было у Aller в 2024 году?**

:::{dropdown} Ответ

```sql
SELECT incident_type, sum(incidents) AS incidents
FROM calls_112
WHERE municipality = 'Aller'
  AND incident_date BETWEEN '2024-01-01' AND '2024-12-31'
GROUP BY incident_type
ORDER BY incidents DESC, incident_type;
```

Три типа по 3 инцидента («Árbol o rama sobre vía o vehículo», «Caída de árbol», «Falta de suministro eléctrico»), «Caída de tendido eléctrico o poste» — 2, «Árbol o rama sobre tendido eléctrico» — 1. Всего 12.
:::

## Источники

1. PostgreSQL 18 Documentation, 7.2.1.3. Subqueries; 7.8. WITH Queries; 9.24. Subquery Expressions; 9.26. Set Returning Functions; 4.2.7. Aggregate Expressions (FILTER) — https://www.postgresql.org/docs/18/ (проверено 19.12.2026).
2. AEMET, «Borrasca Amelie»: образовалась 2 ноября 2019 года путём взрывного циклогенеза; 3 ноября — красное предупреждение о явлениях на побережье в Asturias; порыв 130 км/ч в аэропорту Asturias — https://repositorio.aemet.es/bitstream/20.500.11765/17022/1/Borrasca_Amelie.pdf (проверено 19.12.2026).
3. Паспорт данных книги, `data/README.md` — https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md. Все числа урока получены запросами к базе 19.12.2026.
