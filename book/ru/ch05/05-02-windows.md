---
title: "Урок 5.2. Оконные функции"
---

`GROUP BY` сворачивает стопку строк в одну строку с итогом, и сами строки пропадают из ответа. Оконная функция считает тот же итог, но оставляет каждую строку на месте и ставит итог рядом с ней. Так мы узнаем долю дня в году, место дня среди дней года, разницу с прошлым годом, накопленную сумму и обычный день.

## Что мы уже знаем

**Где мы в книге.** Мы строим базу проекта Pajares, где у каждого пролёта линии будет паспорт. Но паспорт — это ещё не ответ. Инженеру и компании нужны сравнения: какой пролёт в списке самых пострадавших, какую долю всех вызовов дал один день бури, стало ли в этом году больше инцидентов, чем в прошлом, каким бывает обычный день, а каким — тяжёлый. Такие вопросы задают в каждом отчёте и почти на каждом собеседовании по SQL. Сегодня мы учимся отвечать на них, не теряя отдельных строк: это последний большой инструмент языка SQL перед тем, как в базе появится карта.

**Что у нас уже есть.** Таблица вызовов `calls_112`: одна строка — это день, муниципалитет, населённый пункт и тип инцидента вместе, а в последнем столбце — сколько таких инцидентов было. Чтобы спросить что-то о днях, мы сначала складываем строки по дням и получаем промежуточную таблицу: одна строка — один день и его итог. Такие шаги мы называем через `WITH` и потом задаём вопрос к последнему шагу. Раскладку по стопкам `GROUP BY` мы тоже знаем: строки складываются в стопки, и от каждой стопки в ответе остаётся **одна** строка с итогом.

**Чего мы пока не можем.** Видеть сразу и строку, и итог её стопки. После `GROUP BY` видно стопку, но не видно, из чего она сложена. А без `GROUP BY` видно строки, но не видно итога. Поэтому мы пока не можем спросить, какую долю годовых инцидентов дал этот день или каким по счёту он был в своём году.

**Что сегодня и зачем.** Научимся ставить рядом с каждой строкой итог её группы, её место, значение соседней строки и сумму, накопленную к этой строке. И узнаем, чем обычный день отличается от среднего. С этими инструментами мы будем сравнивать пролёты, муниципалитеты и годы в нашем проекте.

Записки выполняем в DBeaver на новом листе базы `pajares`: в **Connections** выделяем **pajares**, затем **SQL ▾ → New SQL script**. Одна записка — один серый блок и одно нажатие `⌘↩`, когда курсор стоит внутри неё. Между записками оставляем пустую строку, а внутри одной записки пустых строк не оставляем: по пустой строке DBeaver решает, что записка закончилась. Две записки нарочно заканчиваются ошибкой: так мы увидим, чего сервер не позволяет и почему. Все записки урока только читают данные, ничего не меняют.

## 1. Какую долю годовых инцидентов дал каждый день?

Возьмём Lena и 2025 год. Сначала знакомый шаг: итоги по дням. Посмотрим на шесть самых тяжёлых дней:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 6;
```

Шесть строк: 12 ноября — `7`, 9 декабря — `6`, 18 декабря — `4`, а потом три дня по `3` — 26 января, 20 февраля и 5 ноября.

Много это или мало — 7 инцидентов за день? Ответ зависит от того, сколько было за весь год. Мы знаем, что у Lena в 2025 году было 58 инцидентов. Значит, 12 ноября дал 7 из 58, то есть 12 %. Хочется, чтобы сервер посчитал такую долю для каждого дня. Для этого рядом с каждым днём должен стоять итог года.

**Первая мысль:** просто добавить `sum(day_total)` к столбцам записки.

Проверим:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total, sum(day_total)
FROM lena_days;
```

Сервер отвечает:

```text
SQL Error [42803]: ERROR: column "lena_days.incident_date" must appear in the GROUP BY clause or be used in an aggregate function
```

Ниже DBeaver покажет ещё строку `Position` — номер знака в записке, где сервер заметил ошибку. Переведём: «столбец `incident_date` должен стоять в `GROUP BY` или быть внутри итоговой функции». Эту ошибку мы уже встречали, когда учились раскладывать строки по стопкам. Почему сервер отказал? Итоговая функция `sum` сворачивает все строки в одну. После неё у сервера одна строка с итогом 58, и ему негде взять отдельную дату и отдельный итог дня: их тридцать, а строка одна. Просьба «покажи каждую строку и итог всех строк» для обычной итоговой функции не имеет смысла.

Нам нужен итог, который **не сворачивает** строки: каждая строка остаётся на месте, а рядом с ней появляется итог по группе строк. Такой итог считает **оконная функция** (по-испански función de ventana, по-английски window function). Слово «окно» означает набор строк, на которые функция смотрит, когда считает значение для текущей строки. Окно задают словом `OVER` («над», «по») сразу после функции.

**Коротко:** оконная функция считает итог по группе строк, но не сворачивает их: каждая строка остаётся, а итог встаёт рядом.

Представим классный журнал. `GROUP BY` — это справка «в классе 25 учеников, средний балл 4,1»: учеников в ней уже не видно. Оконная функция — это тот же журнал, где у каждого ученика осталась своя строка, а в новой графе рядом с каждым написан средний балл класса. Видно и ученика, и класс.

Запишем это для наших дней:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date,
       day_total,
       sum(day_total) OVER () AS year_total,
       round(day_total * 100.0 / sum(day_total) OVER (), 1) AS share
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 6;
```

- `sum(day_total) OVER ()` — сумма `day_total`, но не вместо строк, а рядом с каждой строкой.
- Пустые скобки после `OVER` значат: окно — все строки ответа. Для каждого дня функция смотрит на все 30 дней и складывает их итоги.
- `day_total * 100.0 / sum(day_total) OVER ()` — доля дня в процентах. `100.0` пишем с дробной частью, чтобы деление не отбросило дробь.

Шесть строк, и у каждой в столбце `year_total` стоит `58`. Доли: 12 ноября — `12.1`, 9 декабря — `10.3`, 18 декабря — `6.9`, три дня по 3 инцидента — по `5.2`. Строки не пропали: их по-прежнему шесть, а итог года стоит рядом с каждой.

**Правило.** Обычная итоговая функция сворачивает строки в одну. Та же функция со словом `OVER` считает итог по окну строк и ставит его рядом с каждой строкой, ничего не сворачивая.

## 2. А если в ответе несколько лет?

Возьмём теперь два года, 2024 и 2025, и оставим окно таким же — все строки ответа:

```sql
WITH lena_days AS (
    SELECT incident_date,
           extract(year FROM incident_date) AS year,
           sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2024-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, year, day_total,
       sum(day_total) OVER () AS total
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 5;
```

`extract(year FROM incident_date)` — год из даты, его мы добавили в промежуточную таблицу.

Пять строк, и у всех в столбце `total` стоит `101`. Это 43 инцидента 2024 года и 58 инцидентов 2025 года вместе. Для доли дня в своём году это число не годится: 12 ноября 2025 года надо делить на 58, а не на 101.

**Первая мысль:** сделать две записки, по одной на год.

Для двух лет можно, но лет у нас пятнадцать, а муниципалитетов 78. Нужно, чтобы окно у каждой строки было своим: только дни **того же года**. Для этого внутри `OVER` пишут `PARTITION BY` («раздели по»):

```sql
WITH lena_days AS (
    SELECT incident_date,
           extract(year FROM incident_date) AS year,
           sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2024-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, year, day_total,
       sum(day_total) OVER () AS total,
       sum(day_total) OVER (PARTITION BY year) AS year_total
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 5;
```

`PARTITION BY year` раскладывает строки по годам, как `GROUP BY`. Но строки при этом не сворачиваются: для каждой строки окно — это только строки её года.

**Коротко:** `PARTITION BY` делит строки на группы, и каждая строка видит только свою группу.

Как в школе с несколькими классами: средний балл рядом с учеником — это средний балл его класса, а не всей школы.

Те же пять строк. В столбце `total` по-прежнему `101`, а в столбце `year_total` у дней 2025 года стоит `58`, у дней 2024 года — `43`. Каждый день видит итог своего года.

**Правило.** `PARTITION BY` внутри `OVER` делит строки на группы, и окно каждой строки — только её группа. Это как `GROUP BY`, только строки остаются на месте.

## 3. Каким по счёту был этот день в своём году?

Следующий вопрос: какое место занимает день среди дней года по числу инцидентов? Самый тяжёлый — первый, следующий — второй и так далее.

Для этого есть функция `row_number()` — «номер строки». Она нумерует строки окна по порядку: 1, 2, 3… А в каком порядке нумеровать, говорят внутри `OVER` словами `ORDER BY`. Вернёмся к одному году, 2025-му:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total,
       row_number() OVER (ORDER BY day_total DESC) AS row_no
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 8;
```

- `ORDER BY day_total DESC` внутри `OVER` — нумеровать от самого тяжёлого дня к самому лёгкому.
- `ORDER BY` в конце записки — как упорядочить сам ответ. Это два разных `ORDER BY`: один для окна, другой для таблицы ответа.

Восемь строк. 12 ноября — `1`, 9 декабря — `2`, 18 декабря — `3`. А дальше три дня по 3 инцидента: 26 января, 20 февраля и 5 ноября. Они получили номера 4, 5 и 6 — но в каком порядке, решил сам сервер. При одном запуске 20 февраля может оказаться четвёртым, при другом или на другом компьютере — шестым: у этих дней одинаковый итог, и порядок внутри окна мы серверу не задали.

Остановимся и спросим себя: правильно ли это? Три дня с одинаковым числом инцидентов — какой из них «четвёртый»? Никакой. Они делят четвёртое место. Номер строки здесь говорит неправду: он придумывает разницу, которой в данных нет.

Для мест есть другая функция — `rank()`, «место». Равные значения она ставит на одно место, а следующее место пропускает столько номеров, сколько строк делили место:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total,
       row_number() OVER (ORDER BY day_total DESC) AS row_no,
       rank() OVER (ORDER BY day_total DESC) AS place
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 8;
```

В столбце `place`: `1`, `2`, `3`, потом три раза `4`, а следующие дни, с 2 инцидентами, получают место `7`: места 5 и 6 заняты теми, кто делил четвёртое. Так и считают места в спорте: если два бегуна пришли одновременно вторыми, следующий за ними — четвёртый, третьего места нет.

**Коротко:** `row_number()` даёт номер по порядку, `rank()` — место, равные значения делят одно место.

**Правило.** `row_number()` нумерует строки подряд и при равных значениях расставляет их как придётся. `rank()` даёт равным значениям одно место. Если важно честное место, берём `rank()`.

## 4. Какой день был самым тяжёлым в каждом году?

Теперь вопрос, ради которого всё это нужно: в какой день каждого года у Lena было больше всего инцидентов?

**Первая мысль:** разложить строки по годам и взять наибольший итог, а рядом показать дату.

Проверим на самих строках вызовов:

```sql
SELECT extract(year FROM incident_date) AS year,
       max(incidents) AS max_incidents,
       incident_date
FROM calls_112
WHERE municipality = 'Lena'
GROUP BY extract(year FROM incident_date);
```

Сервер отвечает:

```text
SQL Error [42803]: ERROR: column "calls_112.incident_date" must appear in the GROUP BY clause or be used in an aggregate function
```

Та же ошибка, что в первом разделе. И по той же причине: от стопки года остаётся одна строка, а дат в стопке много. Сервер не может угадать, какую из них показать. Есть и вторая беда, тише: `max(incidents)` берёт наибольшую **строку**, а не наибольший **день**, а в один день у Lena бывает несколько строк.

Значит, нужен другой путь. Сначала итоги по дням. Потом каждому дню — место в своём году: окно — дни того же года (`PARTITION BY year`), порядок — от тяжёлого к лёгкому (`ORDER BY day_total DESC`). И оставить дни с местом 1.

**Вторая мысль:** написать условие на место прямо в `WHERE`.

Проверим:

```sql
WITH lena_days AS (
    SELECT incident_date,
           extract(year FROM incident_date) AS year,
           sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
    GROUP BY incident_date
)
SELECT year, incident_date, day_total
FROM lena_days
WHERE rank() OVER (PARTITION BY year ORDER BY day_total DESC) = 1;
```

Сервер отвечает:

```text
SQL Error [42P20]: ERROR: window functions are not allowed in WHERE
```

«Оконные функции нельзя писать в `WHERE`». Почему? Вспомним, в каком порядке сервер выполняет записку: сначала `FROM`, потом `WHERE` отбирает строки, потом `GROUP BY` и `HAVING`, и только потом считаются оконные функции и `SELECT`. Место дня зависит от того, какие строки остались в окне. Когда сервер выполняет `WHERE`, окон ещё нет: он даже не знает, какие строки в них попадут.

Значит, места надо посчитать отдельным шагом, а отобрать — следующим. Это работа для `WITH`: первый шаг — итоги по дням, второй — места, третий — вопрос к местам.

```sql
WITH lena_days AS (
    SELECT incident_date,
           extract(year FROM incident_date) AS year,
           sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
    GROUP BY incident_date
),
ranked AS (
    SELECT year, incident_date, day_total,
           rank() OVER (PARTITION BY year ORDER BY day_total DESC) AS place
    FROM lena_days
)
SELECT year, incident_date, day_total
FROM ranked
WHERE place = 1
ORDER BY year, incident_date;
```

- `ranked` — промежуточная таблица, где у каждого дня уже есть место в своём году. Для неё место — обычный столбец.
- `WHERE place = 1` — теперь это условие на обычный столбец, и сервер его принимает.

26 строк, хотя лет всего 15. Почему больше? Посмотрим на 2014 год: в нём восемь дней, и у каждого по 2 инцидента. Самый тяжёлый день 2014 года — это сразу восемь дней, и `rank()` честно ставит их все на первое место. В 2017 году таких дней два, в 2023 — четыре. Самый яркий день ряда — 28 октября 2018 года, `20` инцидентов, день сильного снегопада. С `row_number()` вместо `rank()` получилось бы ровно 15 строк, но за 2014 год остался бы один день из восьми, выбранный случайно.

Ещё одна оговорка о данных. 2012 год начинается в июне, и у Lena в нём всего один день с вызовом. 2026 год в данных ещё не закончился: последний день таблицы — 19 ноября 2026 года. Поэтому самые первые и самые последние годы сравнивать с остальными осторожно.

**Правило.** Оконную функцию нельзя писать в `WHERE`: окна считаются после отбора строк. Сначала считаем значение окна в одном шаге `WITH`, потом отбираем по нему в следующем.

## 5. Больше или меньше, чем в прошлом году?

Сложим инциденты Lena по годам:

```sql
SELECT extract(year FROM incident_date) AS year,
       sum(incidents) AS incidents
FROM calls_112
WHERE municipality = 'Lena'
GROUP BY extract(year FROM incident_date)
ORDER BY year;
```

15 строк. Например, 2017 — `31`, 2018 — `98`, 2019 — `54`.

Хочется рядом с каждым годом видеть прошлый год и разницу. Глазами мы просто смотрим на строку выше. Но у сервера, как мы знаем, нет «строки выше»: строки таблицы не имеют порядка, пока мы его не зададим. Значит, надо сказать серверу, в каком порядке идут строки, и попросить значение из **предыдущей** строки этого порядка.

Для этого есть функция `lag` (по-английски «отставать»): `lag(столбец) OVER (ORDER BY …)` — значение столбца из предыдущей строки окна:

```sql
WITH lena_years AS (
    SELECT extract(year FROM incident_date) AS year,
           sum(incidents) AS incidents
    FROM calls_112
    WHERE municipality = 'Lena'
    GROUP BY extract(year FROM incident_date)
)
SELECT year,
       incidents,
       lag(incidents) OVER (ORDER BY year) AS previous_year,
       incidents - lag(incidents) OVER (ORDER BY year) AS change
FROM lena_years
ORDER BY year;
```

- `lag(incidents) OVER (ORDER BY year)` — число инцидентов в предыдущем по порядку году.
- `incidents - lag(…)` — разница с прошлым годом.

**Коротко:** `lag` берёт значение из предыдущей строки окна, как будто мы заглядываем на строку выше в журнале.

15 строк. У 2012 года в столбцах `previous_year` и `change` стоит `[NULL]`: строки раньше нет, и сервер честно отвечает «неизвестно». У 2018 года: `98`, прошлый год `31`, разница `67`. У 2019 года: `54`, прошлый год `98`, разница `-44`. Снегопад 2018 года виден как резкий скачок вверх, а следующий год — как падение.

Обратная функция — `lead` (по-английски «вести вперёд»): значение из **следующей** строки окна.

**Правило.** Строки сами по себе не имеют порядка. Чтобы сравнить строку с соседней, задаём порядок внутри `OVER (ORDER BY …)` и берём соседа функцией `lag` или `lead`.

## 6. Как набирались инциденты в течение года?

Вопрос: к какому месяцу 2025 года у Lena накопилась половина годовых инцидентов? Для этого нужна **накопительная сумма** (по-испански suma acumulada, по-английски running total): у января — инциденты января, у февраля — января и февраля вместе, у марта — трёх месяцев и так далее.

**Коротко:** накопительная сумма — сколько набралось от начала до этой строки, как в копилке, куда каждый месяц добавляют монеты.

Начнём с итогов по месяцам. Месяцы без вызовов тоже нужны, поэтому берём календарь из 12 чисел и левое соединение, как мы уже делали:

```sql
WITH lena_months AS (
    SELECT extract(month FROM incident_date) AS month,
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

12 строк: 6, 4, 5, 5, 2, 1, 1, 0, 4, 3, 13, 14.

Теперь накопительная сумма. Мы уже знаем `sum(…) OVER ()` — сумму по всем строкам окна. Что будет, если внутри `OVER` указать порядок?

```sql
WITH lena_months AS (
    SELECT extract(month FROM incident_date) AS month,
           sum(incidents) AS incidents
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY extract(month FROM incident_date)
)
SELECT g.month,
       coalesce(lm.incidents, 0) AS incidents,
       sum(coalesce(lm.incidents, 0)) OVER (ORDER BY g.month) AS running_total
FROM generate_series(1, 12) AS g(month)
LEFT JOIN lena_months lm ON lm.month = g.month
ORDER BY g.month;
```

В столбце `running_total`: 6, 10, 15, 20, 22, 23, 24, 24, 28, 31, 44, 58.

Почему так получилось? Когда внутри `OVER` есть `ORDER BY`, окно каждой строки — это не все строки, а строки **от первой до текущей** в этом порядке. У марта окно — январь, февраль и март, и сумма — 6 + 4 + 5 = 15. У декабря окно — весь год, и сумма — 58, итог года. Это заодно проверка: последнее число накопительной суммы должно совпасть с итогом.

Теперь ответ на вопрос. Половина от 58 — это 29. До конца октября накопилось 31, до конца сентября — 28. Значит, половина набралась только в октябре. А ноябрь и декабрь вместе дали 27 инцидентов, почти половину года.

**А если в порядке есть равные значения?** У месяцев номера разные: 1, 2, 3 и так далее, и у каждого месяца ясно, какие строки стоят до него. Но окно можно упорядочить и по столбцу, где значения повторяются. Спросим так: сколько инцидентов набрали самые тяжёлые дни Lena в 2025 году, если идти от самого тяжёлого дня к лёгким?

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total,
       sum(day_total) OVER (ORDER BY day_total DESC) AS running_total
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 6;
```

**Прогноз.** Если окно — «от первой строки до текущей», то в столбце `running_total` должно быть 7, 13, 17, 20, 23, 26: к каждому дню прибавляется его итог.

Сервер отвечает иначе: `7`, `13`, `17`, а потом три раза подряд `26`. У 26 января, 20 февраля и 5 ноября одна и та же накопленная сумма.

Прогноз не совпал, и это важно понять. Три дня по 3 инцидента стоят в порядке окна на одном месте: по столбцу `day_total` сервер не может сказать, какой из них раньше. Поэтому он не делит их, а берёт в окно каждой из этих строк все три дня сразу: 17 + 3 + 3 + 3 = 26. Точнее правило звучит так: **окно — от первой строки до текущей и ещё все строки с таким же значением порядка**. В документации PostgreSQL такие строки называют *peers*, «равные» [1]. С месяцами мы этого не видели, потому что номера месяцев не повторяются.

Чтобы у каждой строки было своё место в порядке окна, добавляем второй столбец порядка, как добавляли его в `ORDER BY` ответа. Здесь — дату:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total,
       sum(day_total) OVER (ORDER BY day_total DESC, incident_date) AS running_total
FROM lena_days
ORDER BY day_total DESC, incident_date
LIMIT 6;
```

`7`, `13`, `17`, `20`, `23`, `26` — как в прогнозе. Теперь среди трёх дней по 3 инцидента раньше идёт тот, у кого дата раньше, и каждая строка получает свою сумму.

**Правило.** `OVER (ORDER BY …)` делает окно растущим: от первой строки до текущей и все строки с таким же значением порядка. Так получается накопительная сумма. Последнее её значение должно равняться итогу. Если значения порядка повторяются, а нужна своя сумма у каждой строки, добавляем в порядок второй столбец.

## 7. Каким был обычный день?

Последний вопрос. В среднем в день с вызовами у Lena в 2025 году было 1,93 инцидента. Это «обычный» день?

Посмотрим, сколько дней 2025 года было с одним инцидентом, сколько с двумя и так далее. Это знакомая раскладка по стопкам, только стопки теперь — по итогу дня:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT day_total, count(*) AS n_days
FROM lena_days
GROUP BY day_total
ORDER BY day_total;
```

Шесть строк:

| day_total | n_days |
|---|---|
| 1 | 16 |
| 2 | 8 |
| 3 | 3 |
| 4 | 1 |
| 6 | 1 |
| 7 | 1 |

Из 30 дней с вызовами в 16 днях был один инцидент, в 8 — два. Всего три дня с 4, 6 и 7 инцидентами. Именно эти несколько тяжёлых дней тянут среднее вверх до 1,93: одно большое значение сдвигает среднее, а обычный день от этого не меняется.

Для «обычного» значения есть другая мера — **медиана** (по-испански mediana, по-английски median). Расставим все дни по числу инцидентов, от меньшего к большему. Медиана — значение посередине: у половины дней не больше, у половины не меньше. Если дней чётное число, посередине стоят два дня, и медиана — среднее их двух значений.

**Коротко:** медиана — значение посередине ряда, расставленного от меньшего к большему.

Представим класс, где все ученики ростом около 160 см, а один — баскетболист ростом 2 метра. Средний рост класса подскочит из-за одного человека. А медиана — рост ученика посередине строя — останется около 160: баскетболист её почти не сдвинет.

Найдём медиану глазами по нашей таблице. Дней 30, значит, посередине стоят 15-й и 16-й день. Первые 16 дней в порядке от меньшего к большему — это дни с одним инцидентом. Значит, и у 15-го, и у 16-го дня по одному инциденту, и медиана — 1.

В PostgreSQL медиану считает функция `percentile_cont(0.5)`. Число `0.5` — это доля: «значение, ниже которого лежит половина». Порядок, в котором расставлять значения, пишут после слов `WITHIN GROUP` («внутри группы»):

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT round(avg(day_total), 2) AS average,
       percentile_cont(0.5) WITHIN GROUP (ORDER BY day_total) AS median
FROM lena_days;
```

`percentile_cont` — не оконная функция, а итоговая: она сворачивает все строки в одно число, как `avg`. Поэтому `OVER` здесь не нужен.

`1.93` и `1`. Сервер нашёл ту же медиану, что мы глазами. В обычный день с вызовами у Lena был один инцидент, а среднее почти вдвое выше из-за нескольких тяжёлых дней.

Для всей Asturias разница ещё заметнее:

```sql
WITH days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    GROUP BY incident_date
)
SELECT round(avg(day_total), 2) AS average,
       percentile_cont(0.5) WITHIN GROUP (ORDER BY day_total) AS median
FROM days;
```

`7.85` и `4`. Среднее почти вдвое больше медианы: его тянут вверх дни бурь, как 3 ноября 2019 года с 423 инцидентами.

**Правило.** Среднее чувствует каждое большое значение, медиана — нет. Чтобы описать обычный день, берут медиану, а в отчёте пишут, какая мера взята.

## Применяем к любым данным

Каждый раз, когда нужно видеть строку и рядом с ней что-то о её группе, мы спрашиваем себя:

1. **Нужны ли в ответе сами строки?** Если нужен только итог группы, хватает `GROUP BY`. Если нужны строки и итог рядом — оконная функция с `OVER`.
2. **Какое окно у строки?** Все строки — `OVER ()`. Только строки той же группы — `PARTITION BY`. Строки до текущей по порядку и равные ей — `ORDER BY` внутри `OVER`.
3. **Нужно ли отобрать строки по значению окна?** Тогда окно считаем в одном шаге `WITH`, а отбираем в следующем.

Тот же вопрос, что мы задали Lena, зададим всей Asturias: какой день был самым тяжёлым в каждом году?

```sql
WITH days AS (
    SELECT incident_date,
           extract(year FROM incident_date) AS year,
           sum(incidents) AS day_total
    FROM calls_112
    GROUP BY incident_date
),
ranked AS (
    SELECT year, incident_date, day_total,
           rank() OVER (PARTITION BY year ORDER BY day_total DESC) AS place
    FROM days
)
SELECT year, incident_date, day_total
FROM ranked
WHERE place = 1
ORDER BY year;
```

15 строк, по одному дню на год: ни в одном году первое место никто не делит. Самые тяжёлые дни ряда: 3 ноября 2019 года — `423`, 4 ноября 2023 года — `275`, 28 октября 2018 года — `259`, 11 февраля 2026 года — `244`. Записка та же, что для Lena, только без условия на муниципалитет.

## Сохраняем лист

`⌘S` → правой кнопкой по вкладке → **Rename File** → `05_02_windows.sql`.

## Секреты программиста

Если в записке несколько оконных функций с одним и тем же окном, окно можно описать один раз и дать ему имя словом `WINDOW`:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total,
       row_number() OVER w AS row_no,
       rank() OVER w AS place
FROM lena_days
WINDOW w AS (ORDER BY day_total DESC)
ORDER BY day_total DESC, incident_date
LIMIT 8;
```

`WINDOW w AS (…)` пишут после `FROM` и `WHERE`, а в функциях вместо скобок — просто `OVER w`. Ответ тот же, что в третьем разделе, а окно описано один раз: если его надо поменять, меняем в одном месте.

## Это интересно

Оконные функции появились в PostgreSQL не сразу. Их добавили в версии 8.4, которая вышла 1 июля 2009 года; в списке изменений этой версии они стоят среди главных новинок [3]. Сегодня без них не обходится почти ни один отчёт: места, доли, накопительные суммы и сравнение с прошлым годом считают именно ими.

## Возможные ошибки

**`column "…" must appear in the GROUP BY clause or be used in an aggregate function`, код `42803`.** В записке есть итоговая функция без `OVER`, и рядом — столбец, который она свернула. Если нужны строки и итог рядом, пишем `OVER`. Если нужен только итог, добавляем столбец в `GROUP BY` или убираем его.

**`window functions are not allowed in WHERE`, код `42P20`.** Оконную функцию написали в `WHERE`. Считаем её в шаге `WITH`, а условие пишем в следующем шаге.

**Места при равных значениях меняются от запуска к запуску.** Это `row_number()`: равным значениям он даёт номера как придётся. Для честного места берём `rank()`. Если нужен именно номер, добавляем в `ORDER BY` окна второй столбец, например дату.

**Накопительная сумма у каждой строки одинаковая и равна итогу.** Внутри `OVER` нет `ORDER BY`, и окно — все строки. Добавляем порядок: `OVER (ORDER BY month)`.

**У нескольких строк подряд одна и та же накопительная сумма.** В порядке окна у этих строк одинаковое значение, и сервер берёт их в окно все сразу. Добавляем в порядок окна второй столбец, например дату: `OVER (ORDER BY day_total DESC, incident_date)`.

**Доля в каждом году посчитана от итога всех лет.** Внутри `OVER` нет `PARTITION BY year`.

**В первой строке `lag` стоит `[NULL]`.** Так и должно быть: у первой строки нет предыдущей.

## Что мы поняли

Обычная итоговая функция сворачивает строки в одну, и строки пропадают из ответа. Оконная функция — та же функция со словом `OVER` — считает значение по окну строк и ставит его рядом с каждой строкой, ничего не сворачивая.

- `OVER ()` — окно из всех строк: так рядом с каждым днём встал итог года, и мы посчитали доли.
- `PARTITION BY` — окно из строк той же группы: каждый день видит итог своего года.
- `ORDER BY` внутри `OVER` задаёт порядок в окне: `row_number()` нумерует, `rank()` даёт честное место при равных значениях, `lag` и `lead` берут соседнюю строку, а `sum` становится накопительной суммой. Окно тогда — от первой строки до текущей и все строки с таким же значением порядка.
- Оконные функции считаются после `WHERE`, поэтому отбирать по ним можно только в следующем шаге `WITH`.
- Медиана `percentile_cont(0.5) WITHIN GROUP (ORDER BY …)` описывает обычный день лучше среднего, когда есть несколько очень больших значений.

Этими инструментами мы будем сравнивать пролёты линии Pajares: какой пролёт первый по числу событий, как менялось число событий год от года, каким был обычный год, а каким — исключительный.

## Три вопроса

**1. Чем `sum(day_total)` отличается от `sum(day_total) OVER ()`?**

:::{dropdown} Ответ

`sum(day_total)` сворачивает все строки в одну строку с итогом, и отдельные дни из ответа пропадают. `sum(day_total) OVER ()` считает тот же итог, но ставит его рядом с каждой строкой: строк столько же, сколько было.
:::

**2. Почему у Lena самый тяжёлый день 2014 года — это восемь строк?**

:::{dropdown} Ответ

В 2014 году восемь дней с одинаковым наибольшим итогом, по 2 инцидента. `rank()` ставит равные значения на одно место, поэтому все восемь дней получили место 1. `row_number()` оставил бы один из них, выбранный случайно.
:::

**3. Почему место дня нельзя проверить прямо в `WHERE`?**

:::{dropdown} Ответ

Сервер выполняет `WHERE` раньше, чем считает оконные функции: когда отбираются строки, окон ещё нет. Поэтому место считают в одном шаге `WITH`, а отбирают по нему в следующем.
:::

## Разминка

Первые пять заданий проходят шаги урока на вызовах Aller.

**4. Какую долю годовых инцидентов Aller дал каждый день 2024 года? Какие дни дали больше всего?**

:::{dropdown} Ответ

```sql
WITH aller_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Aller'
      AND incident_date BETWEEN '2024-01-01' AND '2024-12-31'
    GROUP BY incident_date
)
SELECT incident_date, day_total,
       sum(day_total) OVER () AS year_total,
       round(day_total * 100.0 / sum(day_total) OVER (), 1) AS share
FROM aller_days
ORDER BY day_total DESC, incident_date;
```

10 строк, итог года `12`. Больше всего дали 6 апреля и 4 декабря: по 2 инцидента, по `16.7` %.
:::

**5. Возьмём дни Aller за 2023 и 2024 годы. Какой итог года увидит каждый день, если окно разделить по годам?**

:::{dropdown} Ответ

```sql
WITH aller_days AS (
    SELECT incident_date,
           extract(year FROM incident_date) AS year,
           sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Aller'
      AND incident_date BETWEEN '2023-01-01' AND '2024-12-31'
    GROUP BY incident_date
)
SELECT incident_date, year, day_total,
       sum(day_total) OVER () AS total,
       sum(day_total) OVER (PARTITION BY year) AS year_total
FROM aller_days
ORDER BY year, incident_date;
```

29 строк. Без разделения у всех `36`, с разделением у дней 2023 года `24`, у дней 2024 года `12`.
:::

**6. Какой день был самым тяжёлым в каждом году у Aller? Сколько строк получится и какой день самый тяжёлый за все годы?**

:::{dropdown} Ответ

```sql
WITH aller_days AS (
    SELECT incident_date,
           extract(year FROM incident_date) AS year,
           sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Aller'
    GROUP BY incident_date
),
ranked AS (
    SELECT year, incident_date, day_total,
           rank() OVER (PARTITION BY year ORDER BY day_total DESC) AS place
    FROM aller_days
)
SELECT year, incident_date, day_total
FROM ranked
WHERE place = 1
ORDER BY year, incident_date;
```

18 строк на 14 лет: в некоторых годах первое место делят несколько дней. Самый тяжёлый день — 28 октября 2018 года, `14` инцидентов.
:::

**7. В каком году у Aller был самый большой скачок по сравнению с прошлым годом?**

:::{dropdown} Ответ

```sql
WITH aller_years AS (
    SELECT extract(year FROM incident_date) AS year,
           sum(incidents) AS incidents
    FROM calls_112
    WHERE municipality = 'Aller'
    GROUP BY extract(year FROM incident_date)
)
SELECT year,
       incidents,
       lag(incidents) OVER (ORDER BY year) AS previous_year,
       incidents - lag(incidents) OVER (ORDER BY year) AS change
FROM aller_years
ORDER BY year;
```

14 строк, с 2013 по 2026 год. Самый большой скачок — 2018 год: `56` против `12`, разница `44`. На следующий год — падение: `29`, разница `-27`.
:::

**8. Как набирались инциденты Aller в течение 2024 года?**

:::{dropdown} Ответ

```sql
WITH aller_months AS (
    SELECT extract(month FROM incident_date) AS month,
           sum(incidents) AS incidents
    FROM calls_112
    WHERE municipality = 'Aller'
      AND incident_date BETWEEN '2024-01-01' AND '2024-12-31'
    GROUP BY extract(month FROM incident_date)
)
SELECT g.month,
       coalesce(am.incidents, 0) AS incidents,
       sum(coalesce(am.incidents, 0)) OVER (ORDER BY g.month) AS running_total
FROM generate_series(1, 12) AS g(month)
LEFT JOIN aller_months am ON am.month = g.month
ORDER BY g.month;
```

Накопительная сумма: 1, 1, 1, 4, 4, 4, 5, 6, 6, 8, 9, 12. Последнее число — 12, итог года.
:::

Три последних задания — на то, что мы прошли раньше.

**9. Сколько дней с вызовами было у Aller за все годы и сколько в среднем инцидентов на такой день?**

:::{dropdown} Ответ

```sql
WITH aller_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Aller'
    GROUP BY incident_date
)
SELECT count(*) AS days_with_calls,
       sum(day_total) AS incidents,
       round(avg(day_total), 2) AS avg_per_call_day
FROM aller_days;
```

`197` дней, `306` инцидентов, `1.55` на день с вызовами.
:::

**10. Внутри транзакции одна записка закончилась ошибкой. Что сделать, чтобы сервер снова отвечал?**

:::{dropdown} Ответ

Выполнить `ROLLBACK;`. После ошибки сервер не выполняет в этой транзакции ни одной записки, даже простой подсчёт, пока транзакцию не закроют. Все изменения этой транзакции при этом стираются.
:::

**11. Сколько инцидентов на 1000 жителей было у Aller в 2024 году?**

:::{dropdown} Ответ

```sql
SELECT sum(c.incidents) AS incidents,
       p.population,
       round(sum(c.incidents) * 1000.0 / p.population, 2) AS per_1000
FROM calls_112 c
JOIN municipality_codes m ON m.name_112 = c.municipality
JOIN population p ON p.ine_code = m.ine_code
                 AND p.year = extract(year FROM c.incident_date)
WHERE c.municipality = 'Aller'
  AND c.incident_date BETWEEN '2024-01-01' AND '2024-12-31'
GROUP BY p.population;
```

12 инцидентов на 10 012 жителей, `1.20` на 1000.
:::

## Источники

1. PostgreSQL 18 Documentation, 3.5. Window Functions — https://www.postgresql.org/docs/18/tutorial-window.html; 9.22. Window Functions (`row_number`, `rank`, `lag`, `lead`) — https://www.postgresql.org/docs/18/functions-window.html; 4.2.8. Window Function Calls (`PARTITION BY`, `ORDER BY`, окно от первой строки до текущей, `WINDOW`) — https://www.postgresql.org/docs/18/sql-expressions.html (проверено 20.12.2026).
2. PostgreSQL 18 Documentation, 9.21. Aggregate Functions, Ordered-Set Aggregate Functions (`percentile_cont`, `WITHIN GROUP`) — https://www.postgresql.org/docs/18/functions-aggregate.html (проверено 20.12.2026). Коды ошибок `42803`, `42P20` — Appendix A. PostgreSQL Error Codes, https://www.postgresql.org/docs/18/errcodes-appendix.html (проверено 20.12.2026).
3. PostgreSQL, Release 8.4: дата выхода 1 июля 2009 года; «Add support for WINDOW functions» — https://www.postgresql.org/docs/release/8.4.0/ (проверено 20.12.2026).
4. INE, «Asturias: Población por municipios y sexo» (таблица 2886) — https://www.ine.es/jaxiT3/Tabla.htm?t=2886 (проверено 20.12.2026). CC BY 4.0, «Elaboración propia con datos extraídos del sitio web del INE: www.ine.es».
5. Паспорт данных книги, `data/README.md` — https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md (проверено 20.12.2026). «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» Все числа урока получены запросами к базе.
