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
