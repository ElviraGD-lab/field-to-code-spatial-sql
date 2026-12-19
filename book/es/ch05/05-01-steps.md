---
title: "Lección 5.1. Una consulta por pasos"
site:
  hide_footer_links: true
---

## Lo que ya sabemos

**Lo que ya tenemos.** La tabla de llamadas: una fila es un día, un municipio, una localidad y un tipo juntos. Así que un municipio puede tener varias filas en un mismo día. Sabemos seleccionar, contar, repartir en montones, unir y sustituir el valor vacío por uno nuestro (`coalesce`).

**Lo que aún no podemos hacer.** Responder a la pregunta «¿cuántas incidencias tiene Lena de media al día?». La misma pregunta se puede hacer sobre cualquier municipio, cualquier año o toda Asturias.

**Lo que haremos hoy.** Aprenderemos a responder preguntas que se resuelven en dos pasos: primero una tabla intermedia, y después una pregunta a ella.

## La idea equivocada 1: «una fila es un día»

Tomamos una semana real de Lena, del lunes 8 al domingo 14 de diciembre de 2025. Estas son todas sus filas en la tabla de llamadas:

| día | localidad | tipo | incidencias |
|---|---|---|---|
| 8 de diciembre | MUÑÓN FONDERO | Árbol o rama sobre vía o vehículo | 1 |
| 8 de diciembre | MUÑÓN FONDERO | Caída de árbol | 1 |
| 9 de diciembre | CAMPAS (LAS) (FELGUERAS) | Caída de árbol | 1 |
| 9 de diciembre | CAMPOMANES | Caída de tendido eléctrico o poste | 1 |
| 9 de diciembre | MUÑÓN FONDERO | Árbol o rama sobre vía o vehículo | 1 |
| 9 de diciembre | MUÑÓN FONDERO | Caída de árbol | 1 |
| 9 de diciembre | (vacío) | Árbol o rama sobre vía o vehículo | 1 |
| 9 de diciembre | (vacío) | Caída de árbol | 1 |

Si sacamos la media por filas, sale 8 incidencias entre 8 filas, es decir, 1. Pero una fila no es un día. El 8 de diciembre hubo 2 incidencias, y el 9, 6. La media por día con llamadas es (2 + 6) / 2 = 4. Es un número muy distinto.

**Primero hay que sumar las filas por días, y solo después sacar la media de los resúmenes de los días.** Es un resumen de resúmenes.

## La idea equivocada 2: «en la tabla están todos los días»

Esa misma semana tiene siete días, y en la tabla solo hay dos: el 8 y el 9 de diciembre. De un día tranquilo no se escribe nada en el registro de llamadas. Por eso, 4 es la media solo por día **en que se llamó**. En cambio, la media por **cualquier** día de la semana es 8 incidencias entre 7 días, es decir, 1,14.

Los dos números son correctos, pero responden a preguntas distintas. Para calcular el segundo hacen falta días que no están en la tabla. Tendremos que crearlos nosotros: hace falta un calendario.

## Concepto 1. La tabla intermedia

**En pocas palabras:** una tabla intermedia es la respuesta de una nota a la que hacemos la pregunta siguiente.

Primero apuntamos en una hoja aparte el resumen de cada día, y después calculamos sobre esa hoja la media y el máximo. En SQL, esa hoja se puede poner directamente dentro de otra nota, en el lugar de una tabla. Es una **subconsulta**: una nota entre paréntesis dentro de otra nota.

## Concepto 2. Un nombre para la tabla intermedia

**En pocas palabras:** a una tabla intermedia se le puede dar un nombre al principio de la nota y después usarlo como una tabla normal.

Las subconsultas dentro de subconsultas enseguida se vuelven ilegibles. Es más cómodo decir primero: «sea `days` los resúmenes por días», y después hacer tranquilamente la pregunta a `days`. Es la palabra `WITH` («con»). El nombre solo vive dentro de esa nota; en la base de datos no aparece ninguna tabla así.

## Concepto 3. El calendario

**En pocas palabras:** si en los datos no está aquello por lo que preguntamos (los días tranquilos), hay que crearlo.

La función `generate_series` crea ella sola una serie: todos los días del 1 de enero al 31 de diciembre, o todos los números del 1 al 12. Es un calendario de pared en el que está cada día.

## Concepto 4. Vacío es cero

**En pocas palabras:** unimos el calendario con los resúmenes de los días de forma que se queden todos los días del calendario y, en los días sin llamadas, el resumen pase a ser cero.

Aquí lo principal es el calendario, así que usamos la unión por la izquierda: los días sin pareja se quedan, pero con el resumen vacío. Nos preguntamos qué significa «vacío» en un día así. No hubo llamadas, así que es cero. `coalesce(resumen, 0)` pone ese cero. Sin él, la media se saltaría los días vacíos y volvería a contar solo los días con llamadas.

## Concepto 5. ¿Hay al menos una fila?

**En pocas palabras:** `EXISTS` comprueba si una fila tiene al menos una pareja en otra tabla. `NOT EXISTS` comprueba que no tiene ninguna.

La pregunta «¿qué municipios no tuvieron ni una sola llamada en el año?» no es un recuento, sino una comprobación de «hay o no hay». Lena tiene cientos de llamadas, pero para esta pregunta solo importa una cosa: si hay al menos una o no.

## Lo escribimos en SQL

Cómo ejecutamos: una nota es un bloque gris y una pulsación de `⌘↩`. Las notas son largas, así que **dentro de una nota no dejamos líneas en blanco**. Por una línea en blanco, DBeaver decide que la nota ha terminado. Todas las notas de la lección solo leen datos.

**Paso 1. Los resúmenes por días de toda Asturias:**

```sql
SELECT incident_date, sum(incidents) AS day_total
FROM calls_112
GROUP BY incident_date
ORDER BY day_total DESC
LIMIT 5;
```

Los cinco días más duros. El primero es el `2019-11-03`, con `423` incidencias. El día de la gran nevada, el 28 de octubre de 2018, solo es el quinto: `259`.

**Paso 2. La media de los resúmenes de los días, con una subconsulta:**

```sql
SELECT round(avg(day_total), 2) AS avg_per_day,
       count(*) AS days_with_calls
FROM (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    GROUP BY incident_date
) AS days;
```

La nota entre paréntesis es la hoja de resúmenes, una fila por día. `AS days` es su nombre. La nota de fuera calcula la media ya por días.

`7.85` y `4515`: en un día con llamadas hay de media 7,85 incidencias, y días así hay 4515.

**Paso 3. El día más duro, con `WITH`:**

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

Primero damos un nombre a la hoja de resúmenes, y después preguntamos: ¿qué días tienen un resumen igual al máximo?

`2019-11-03`, `423`. Si el máximo lo compartieran varios días, la nota los mostraría todos.

**Paso 4. Lena, 2025, días con llamadas:**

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

`30`, `58`, `1.93`: en un día en que se llamó hubo 1,93 incidencias. Pero es la media de solo 30 días.

**Paso 5. El calendario de 2025:**

```sql
SELECT count(*)
FROM generate_series('2025-01-01'::date, '2025-12-31'::date, interval '1 day') AS g;
```

- `generate_series(inicio, fin, paso)`: una serie del inicio al fin.
- `::date` es la forma corta de `CAST(… AS date)`: «trata el texto como una fecha».
- `interval '1 day'`: un paso de un día.

`365`. En el calendario está cada día del año.

**Paso 6. El calendario y las llamadas juntos:**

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

- Dos respuestas intermedias separadas por una coma: los resúmenes de los días de Lena y el calendario.
- `g::date`: con fechas, `generate_series` devuelve una fecha con hora, la medianoche, y la volvemos a convertir en fecha.
- `LEFT JOIN` deja todos los días del calendario.
- `count(ld.incident_date)` no cuenta los valores vacíos, así que da los días con llamadas.
- `coalesce(…, 0)` convierte un resumen vacío en cero.

`365`, `30`, `335`, `0.16`. En un día cualquiera de 2025, Lena tuvo 0,16 incidencias, es decir, más o menos una cada seis días. Y en un día con llamadas, 1,93. En un informe siempre se dice qué media se ha usado.

**Paso 7. Los municipios sin llamadas en 2025:**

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

- Para cada municipio del diccionario, la subconsulta busca sus llamadas de 2025.
- `NOT EXISTS` es verdadero si no se ha encontrado ninguna.
- `SELECT 1`: lo que selecciona la subconsulta da igual; solo se mira si hay filas.

`Degaña`.

## Con cualquier otro dato

Cada vez que en los datos solo están anotados los sucesos y la pregunta es sobre cada intervalo (día, hora, mes), nos preguntamos: ¿están en la tabla los intervalos tranquilos? Si no, construimos un calendario, unimos con `LEFT JOIN` y ponemos `coalesce(…, 0)`.

`generate_series` también construye series de números normales. Por ejemplo, los 12 meses:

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

`AS g(month)` es el nombre de la serie y de su columna.

12 filas: 6, 4, 5, 5, 2, 1, 1, **0**, 4, 3, 13, 14. El agosto sin llamadas solo se ve gracias al calendario.

## Guardamos la hoja

`⌘S` → **Rename File** → `05_01_steps.sql`.

## Trucos de programador

Un resumen se puede calcular solo con las filas que cumplen una condición, con la palabra `FILTER`:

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

`335` días sin llamadas y `6` días con tres incidencias o más. En una sola nota se pueden calcular tantos resúmenes así como queramos.

## Dato curioso

El día más duro de la serie, el 3 de noviembre de 2019, coincidió con la borrasca Amelie, la primera borrasca profunda con nombre propio de la temporada 2019-2020 [2]. Se formó el 2 de noviembre sobre el Atlántico Norte por «ciclogénesis explosiva»: la presión en su centro bajó muy deprisa [2]. El 3 de noviembre, en Asturias estaba activo el aviso rojo por fenómenos costeros, y en el aeropuerto de Asturias una racha de viento llegó a 130 km/h [2]. En nuestra tabla no hay ni una palabra sobre el tiempo, pero este día ha aparecido con una sola nota con `WITH`.

## Errores posibles

**La media «por día» ha salido demasiado grande.** Se ha calculado solo con los días con llamadas. Hacen falta un calendario, `LEFT JOIN` y `coalesce(…, 0)`.

**`syntax error at end of input`, código `42601`.** Dentro de la nota ha quedado una línea en blanco, y DBeaver ha enviado al servidor solo el principio. Quitamos las líneas en blanco de dentro de la nota.

**`more than one row returned by a subquery used as an expression`, código `21000`.** Después de `=`, la subconsulta ha devuelto varias filas, y se esperaba un solo número. Dentro tiene que haber una función de agregado sin `GROUP BY`.

**`subquery in FROM must have an alias`.** Así responden las versiones antiguas de PostgreSQL y otras bases de datos si la subconsulta no tiene nombre. Añadimos `AS nombre`.

**DBeaver no muestra todas las filas.** Carga las 200 primeras. Cuántas filas hay en total lo contamos con `count(*)`.

## Lo que hemos entendido

Una fila de la tabla no siempre es aquello por lo que preguntamos. Si la pregunta es sobre días, y las filas son casos, primero hace falta una tabla intermedia de resúmenes por días, y después una pregunta a ella.
- Una subconsulta pone la tabla intermedia dentro de la nota.
- `WITH` le da un nombre, y la nota se lee como una frase.
- Si en los datos no están los intervalos tranquilos, los crea `generate_series`. Junto con `LEFT JOIN` y `coalesce(…, 0)`, da la media por cada día, no solo por los días con sucesos.
- `EXISTS` y `NOT EXISTS` responden a la pregunta «¿hay al menos una o no?».

## Tres preguntas

**1. ¿Por qué la media por día no se puede sacar como `avg(incidents)` sobre la tabla?**

:::{dropdown} Respuesta

Una fila no es un día, sino un caso: un día, una localidad y un tipo juntos. Primero se suman las filas por días, y después se saca la media de los resúmenes de los días.
:::

**2. ¿En qué se diferencian el 1,93 y el 0,16 de Lena en 2025?**

:::{dropdown} Respuesta

1,93 es la media de solo los 30 días con llamadas. 0,16 es la de los 365 días: el calendario da cada día, y los días sin llamadas reciben un cero.
:::

**3. ¿Por qué para la pregunta «quién no tuvo ni una llamada» sirve `NOT EXISTS` y no un recuento?**

:::{dropdown} Respuesta

Es una pregunta de «hay o no hay», no de «cuántas». `NOT EXISTS` es verdadero si la subconsulta no ha encontrado ninguna fila. Además, las filas no se multiplican.
:::

## Calentamiento

Los cinco primeros ejercicios recorren los pasos de la lección con las llamadas de Aller de 2024.

**4. ¿Cuántos días con llamadas tuvo Aller en 2024, cuántas incidencias y cuántas de media por día con llamadas? Con una subconsulta.**

:::{dropdown} Respuesta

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

**5. ¿Qué días hubo más incidencias? Con `WITH`.**

:::{dropdown} Respuesta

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

El `2024-04-06` y el `2024-12-04`, con `2` cada uno. `LIMIT 1` solo habría mostrado uno de ellos.
:::

**6. ¿Cuántos días tiene el calendario de 2024?**

:::{dropdown} Respuesta

```sql
SELECT count(*)
FROM generate_series('2024-01-01'::date, '2024-12-31'::date, interval '1 day') AS g;
```

`366`: es un año bisiesto.
:::

**7. ¿Cuántos días sin llamadas hubo, y cuántas incidencias por día cualquiera?**

:::{dropdown} Respuesta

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

`366`, `10`, `356`, `0.03`. Por día con llamadas, 1,20; por día cualquiera, 0,03.
:::

**8. ¿Qué municipios no tuvieron llamadas en 2019?**

:::{dropdown} Respuesta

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

Los tres últimos ejercicios son sobre lo que ya hemos visto.
:::

**9. ¿Cuántas filas cambiaría una nota que corrigiera `MOREDA` en Aller? No cambiamos nada.**

:::{dropdown} Respuesta

```sql
SELECT count(*)
FROM calls_112
WHERE municipality = 'Aller'
  AND locality = 'MOREDA';
```

`16`. Es la predicción con la misma condición que tendría el `UPDATE`.
:::

**10. ¿Cómo se escribe Aller en el diccionario de forma que la nota se pueda repetir?**

:::{dropdown} Respuesta

```sql
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Aller', '33002')
ON CONFLICT DO NOTHING;
```

`Updated Rows 0`: Aller ya existe, y no hay error.
:::

**11. ¿Cuántas incidencias de cada tipo tuvo Aller en 2024?**

:::{dropdown} Respuesta

```sql
SELECT incident_type, sum(incidents) AS incidents
FROM calls_112
WHERE municipality = 'Aller'
  AND incident_date BETWEEN '2024-01-01' AND '2024-12-31'
GROUP BY incident_type
ORDER BY incidents DESC, incident_type;
```

Tres tipos con 3 incidencias cada uno («Árbol o rama sobre vía o vehículo», «Caída de árbol» y «Falta de suministro eléctrico»); «Caída de tendido eléctrico o poste», 2, y «Árbol o rama sobre tendido eléctrico», 1. En total, 12.
:::

## Fuentes

1. PostgreSQL 18 Documentation, 7.2.1.3. Subqueries; 7.8. WITH Queries; 9.24. Subquery Expressions; 9.26. Set Returning Functions; 4.2.7. Aggregate Expressions (FILTER) — https://www.postgresql.org/docs/18/ (consultado el 19.12.2026).
2. AEMET, «Borrasca Amelie»: se formó el 2 de noviembre de 2019 por ciclogénesis explosiva; el 3 de noviembre, aviso rojo por fenómenos costeros en Asturias; racha de 130 km/h en el aeropuerto de Asturias — https://repositorio.aemet.es/bitstream/20.500.11765/17022/1/Borrasca_Amelie.pdf (consultado el 19.12.2026).
3. Ficha de los datos del libro, `data/README.md` — https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md. Todos los números de la lección se han obtenido con consultas a la base de datos el 19.12.2026.
