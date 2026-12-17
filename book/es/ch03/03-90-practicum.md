---
title: "Prácticum 2. Capítulo 3"
site:
  hide_footer_links: true
---

Tareas sobre todo el capítulo: selección de filas, cálculos en la consulta, resúmenes por grupos y una tabla ajena en la base de datos. Sin explicaciones y mezcladas.

## Cómo trabajar con el prácticum

Respondemos sin pistas y sin mirar las lecciones. Escribimos las consultas en una hoja nueva de la base de datos `pajares`, y antes de cada ejecución decimos la respuesta esperada, aunque sea aproximada: más o menos, decenas o miles. La respuesta de cada tarea está escondida bajo un botón. Una predicción equivocada no es un fracaso, sino el sitio más útil del prácticum: ahí se esconde lo que todavía no hemos entendido.

## Preguntas

**1.** ¿Por qué ponemos paréntesis en una condición con `AND` y `OR`?

:::{dropdown} Respuesta
`AND` une con más fuerza y se ejecuta primero. Sin paréntesis, la condición a menudo no dice lo que queríamos, y el servidor no avisa.
:::

**2.** ¿Cuándo es más cómodo `IN` y cuándo `OR`?

:::{dropdown} Respuesta
`IN`, cuando comparamos una columna con varios valores: es más corto y no tiene la trampa de los paréntesis. `OR`, cuando las condiciones son sobre columnas distintas.
:::

**3.** ¿Entran los extremos en `BETWEEN`, y por qué un intervalo de fechas solo se pregunta a una columna de tipo `date`?

:::{dropdown} Respuesta
Entran los dos extremos. Con texto, `BETWEEN` compararía letra por letra y atraparía fechas ajenas; solo las fechas de verdad se comparan bien.
:::

**4.** ¿Qué significan `%` y `_` en un patrón de `LIKE`, y en qué se diferencia `ILIKE` de `LIKE`?

:::{dropdown} Respuesta
`%`: cualquier número de caracteres cualesquiera; `_`: exactamente un carácter. `ILIKE` no distingue mayúsculas y minúsculas; `LIKE`, sí.
:::

**5.** ¿Por qué `= NULL` no encuentra ninguna fila?

:::{dropdown} Respuesta
Comparar con `NULL` da «desconocido», y `WHERE` solo deja pasar el «sí». Para el vacío está `IS NULL`.
:::

**6.** ¿En qué se diferencia `extract` de `to_char`?

:::{dropdown} Respuesta
`extract` da un número, para contar, comparar y ordenar. `to_char` da un texto, para mostrar.
:::

**7.** ¿Por qué en `CASE` ponemos primero la condición más estrecha?

:::{dropdown} Respuesta
`CASE` comprueba las condiciones de arriba abajo y se detiene en la primera que se cumple. Una condición amplia arriba se quedaría con filas que debían llevar el rótulo estrecho.
:::

**8.** ¿En qué se diferencia `coalesce` de `NULLIF`?

:::{dropdown} Respuesta
`coalesce` convierte un `NULL` en un valor; `NULLIF`, un valor en `NULL`.
:::

**9.** ¿En qué se diferencia `HAVING` de `WHERE`?

:::{dropdown} Respuesta
`WHERE` selecciona filas antes de agrupar; `HAVING`, montones después de agrupar, según sus resúmenes.
:::

**10.** ¿Por qué la tabla en bruto de un archivo ajeno es solo texto, y qué hace `CAST('1.476' AS numeric)`?

:::{dropdown} Respuesta
Mientras no hemos examinado el archivo, no sabemos qué hay en él; el texto lo acepta todo. `CAST('1.476' AS numeric)` devuelve `1.476`, una unidad y 476 milésimas: el punto de los miles se ha leído como decimal.
:::

## Consultas

Las tablas son `calls_112` y `population`.

**11.** ¿Cuántas filas e incidencias de líneas eléctricas (dos tipos: `Caída de tendido eléctrico o poste` y `Árbol o rama sobre tendido eléctrico`) hay en Mieres?

:::{dropdown} Respuesta
```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Mieres'
  AND incident_type IN ('Caída de tendido eléctrico o poste',
                        'Árbol o rama sobre tendido eléctrico');
```

127 filas y 131 incidencias.
:::

**12.** ¿En qué año hubo más filas en Mieres, y cuántas?

:::{dropdown} Respuesta
```sql
SELECT extract(year FROM incident_date) AS year, count(*) AS n_rows
FROM calls_112
WHERE municipality = 'Mieres'
GROUP BY year
ORDER BY n_rows DESC
LIMIT 1;
```

El año 2024, con 123 filas.
:::

**13.** ¿Cuántas filas de Mieres caen en los meses de noviembre a marzo y cuántas en los demás?

:::{dropdown} Respuesta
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

`Nov-Mar`, 591 filas; `Apr-Oct`, 491. En total, 1082: todas las filas de Mieres.
:::

**14.** ¿Cuántas localidades distintas de Mieres empiezan por la palabra `SAN` seguida de un espacio?

:::{dropdown} Respuesta
```sql
SELECT count(DISTINCT locality)
FROM calls_112
WHERE municipality = 'Mieres' AND locality LIKE 'SAN %';
```

3 localidades.
:::

**15.** ¿En cuántos días hubo 5 filas o más en Mieres?

:::{dropdown} Respuesta
```sql
SELECT incident_date, count(*) AS n_rows
FROM calls_112
WHERE municipality = 'Mieres'
GROUP BY incident_date
HAVING count(*) >= 5;
```

31 días: tantas filas tiene la respuesta.
:::

**16.** ¿Cuántas filas de Mieres hay de media por día con llamadas? Redondeamos a un decimal.

:::{dropdown} Respuesta
```sql
SELECT round(count(*) * 1.0 / count(DISTINCT incident_date), 1) AS rows_per_day
FROM calls_112
WHERE municipality = 'Mieres';
```

`1.8`.
:::

**17.** ¿Cuántos habitantes tenía Mieres en 1996, 2025 y 2026?

:::{dropdown} Respuesta
```sql
SELECT year, population
FROM population
WHERE municipality = 'Mieres' AND year IN (1996, 2025, 2026)
ORDER BY year;
```

1996, 51 423; 2025, 36 373; 2026, 37 023.
:::

**18.** ¿Cuántos municipios de Asturias tenían 20 000 habitantes o más en 2026?

:::{dropdown} Respuesta
```sql
SELECT count(*) FROM population WHERE year = 2026 AND population >= 20000;
```

7 municipios.
:::

## Encuentra el error

El servidor ha ejecutado todas las notas sin error. Buscamos por qué la respuesta no es la buena.

**19.** Pregunta: «¿cuántas filas de líneas eléctricas hay en Mieres?». La respuesta es 606.

```sql
SELECT count(*)
FROM calls_112
WHERE municipality = 'Mieres'
  AND incident_type = 'Caída de tendido eléctrico o poste'
   OR incident_type = 'Árbol o rama sobre tendido eléctrico';
```

:::{dropdown} Respuesta
Sin paréntesis, `AND` se ha ejecutado primero: «caídas en Mieres **o** árboles sobre los cables en cualquier sitio». Lo correcto es con paréntesis o con `IN`:

```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Mieres'
  AND incident_type IN ('Caída de tendido eléctrico o poste',
                        'Árbol o rama sobre tendido eléctrico');
```

127 filas.
:::

**20.** Pregunta: «¿cuántas filas hay en cada mes, en el orden del calendario?». La respuesta empieza por `Apr`.

```sql
SELECT to_char(incident_date, 'Mon') AS month_name, count(*) AS n_rows
FROM calls_112
WHERE municipality = 'Mieres'
GROUP BY month_name
ORDER BY month_name;
```

:::{dropdown} Respuesta
`to_char(…, 'Mon')` es un texto, y se ha ordenado alfabéticamente. Ordenamos por el número del mes:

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

**21.** Pregunta: «¿cuántas incidencias por cada 1000 habitantes hubo en Mieres en 2025?». Los habitantes los hemos tomado de la tabla del INE de 2025: 36 373. La respuesta es 0.

```sql
SELECT sum(incidents) / 36373 * 1000 AS per_1000
FROM calls_112
WHERE municipality = 'Mieres'
  AND extract(year FROM incident_date) = 2025;
```

:::{dropdown} Respuesta
La suma de incidencias y el número de habitantes son enteros, y `88 / 36373` en división entera da 0; multiplicar por 1000 ya no lo arregla. Hacemos la división con decimales y multiplicamos antes de dividir:

```sql
SELECT round(sum(incidents) * 1000.0 / 36373, 2) AS per_1000
FROM calls_112
WHERE municipality = 'Mieres'
  AND extract(year FROM incident_date) = 2025;
```

`2.42` incidencias por cada 1000 habitantes.
:::

## Ejercicio como en el trabajo

**22.** La jefa nos pide para la reunión de mañana una nota breve sobre las llamadas al 112 por árboles y líneas en Mieres: cuántas filas e incidencias de cada tipo en todos los años, el día más duro, en qué parte de las filas no figura la localidad y cuántas incidencias hubo por cada 1000 habitantes en 2025. Escribimos las notas y tres o cuatro frases de informe.

Una buena respuesta: cada número es la respuesta de una nota; la división tiene decimales; se dice claramente que son llamadas al 112 y no daños comprobados; se citan la fuente de las dos tablas (SEPA e INE) y el periodo de los datos.

:::{dropdown} Respuesta
Las notas pueden ser estas:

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

Y una más, la de «Encuentra el error» de arriba, por cada 1000 habitantes.

Nota: «Del 15.06.2012 al 19.11.2026 en Mieres hay 1082 filas de llamadas al 112 por árboles y líneas, con 1154 incidencias; lo más frecuente son árboles y ramas sobre la vía (543 filas). El día más duro fue el 28.10.2018, con 25 incidencias. En 248 filas (22,9 %) no figura la localidad. En 2025 hubo 2,42 incidencias por cada 1000 habitantes (población del INE a 1.1.2025: 36 373). Son llamadas al 112, no daños comprobados. Fuentes: SEPA – 112 Asturias, extracción del 19.11.2026; INE, tabla 2886».
:::
