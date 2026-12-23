---
title: "Prácticum 3. Capítulos 4 y 5"
---

Ejercicios de los dos capítulos con los que termina la primera parte del libro: tablas relacionadas, claves, cambios seguros, consultas por pasos, funciones de ventana, vistas e índices. Sin explicaciones y mezclados.

## Cómo trabajar con el prácticum

Respondemos sin pistas y sin mirar las lecciones. Las consultas las escribimos en una hoja nueva de la base de datos `pajares`, y antes de cada ejecución decimos la respuesta que esperamos, aunque sea aproximada: más o menos, decenas o miles, qué palabra aparecerá en el plan. La respuesta de cada ejercicio está escondida bajo un botón. Una predicción equivocada no es un fracaso, sino el sitio más útil del prácticum: ahí se esconde lo que todavía no hemos entendido.

Todas las consultas solo leen datos. Donde algo cambia, lo deshacemos en una transacción.

## Preguntas

**1. ¿Por qué la unión de las llamadas con la población solo por el nombre del municipio, sin el año, dio más de un millón de filas?**

:::{dropdown} Respuesta

Cada municipio tiene en la tabla de población una fila por cada año. Cada fila de llamadas encontró pareja en cada año de su municipio, y las filas se multiplicaron. La clave de la unión tiene que señalar una sola fila sin ambigüedad: el municipio y el año juntos.
:::

**2. ¿Cómo se encuentran las filas que no han encontrado pareja en otra tabla?**

:::{dropdown} Respuesta

La unión por la izquierda (`LEFT JOIN`) deja todas las filas de la tabla izquierda, y en las filas sin pareja las columnas de la tabla derecha quedan vacías. Las seleccionamos con la condición `… IS NULL` sobre la clave de la tabla derecha.
:::

**3. ¿En qué se diferencia la clave primaria de la regla `UNIQUE`?**

:::{dropdown} Respuesta

Las dos prohíben las repeticiones. La clave primaria prohíbe además los valores vacíos, y una tabla solo tiene una: es su forma principal de distinguir una fila de otra. Reglas `UNIQUE` puede haber varias, y en su forma normal no comparan los valores vacíos; para que los vacíos cuenten como iguales, se escribe `UNIQUE NULLS NOT DISTINCT`.
:::

**4. ¿Qué comprueba una clave foránea?**

:::{dropdown} Respuesta

Que el valor de la columna esté en la columna de la otra tabla a la que hace referencia. Una fila con un nombre que no está en la tabla de referencia, el servidor no la deja entrar y responde con un error de violación de la clave foránea (código `23503`).
:::

**5. ¿Para qué se prueban los cambios dentro de `BEGIN` … `ROLLBACK`?**

:::{dropdown} Respuesta

Dentro de la transacción vemos el resultado del cambio y podemos comprobarlo, y `ROLLBACK` lo deshace todo de una vez. El cambio solo se queda en la base de datos si nosotros mismos decimos `COMMIT`.
:::

**6. ¿Qué hace `ON CONFLICT DO NOTHING`?**

:::{dropdown} Respuesta

Si la fila nueva viola una clave o una regla `UNIQUE`, el servidor no da un error, sino que simplemente no la añade. Una nota así se puede ejecutar una y otra vez.
:::

**7. ¿Para qué hace falta el calendario `generate_series` en una media «por día»?**

:::{dropdown} Respuesta

En una tabla de sucesos no están los días sin sucesos. Sin calendario, la media se calcula solo con los días en que pasó algo. El calendario da cada día, la unión por la izquierda deja los días vacíos, y `coalesce(…, 0)` convierte su vacío en cero.
:::

**8. ¿En qué se diferencia `row_number()` de `rank()`?**

:::{dropdown} Respuesta

`row_number()` numera las filas seguidas, y a los valores iguales les tocan números distintos, como caiga. `rank()` pone los valores iguales en el mismo puesto y se salta el puesto siguiente.
:::

**9. ¿Por qué una función de ventana no se puede escribir en `WHERE`?**

:::{dropdown} Respuesta

El servidor ejecuta `WHERE` antes de calcular las funciones de ventana: cuando se seleccionan las filas, todavía no hay ventanas. El valor de la ventana lo calculamos en un paso `WITH` y seleccionamos por él en el siguiente.
:::

**10. ¿En qué se diferencia una vista de una vista materializada, y cuándo no ayuda un índice?**

:::{dropdown} Respuesta

Una vista solo guarda la nota y la vuelve a calcular con cada pregunta. Una materializada guarda también la respuesta, y se actualiza con la orden `REFRESH MATERIALIZED VIEW`. Un índice no ayuda si la columna no está en primer lugar en él, si en la condición hay una función sobre la columna o si a la condición le sirve una gran parte de la tabla.
:::

## Consultas

Las tablas son `calls_112`, `population`, `municipality_codes` y la vista `day_totals`. El municipio es casi siempre Siero.

**11. ¿Cuántas incidencias por cada 1000 habitantes hubo en Siero en 2025?**

:::{dropdown} Respuesta

```sql
SELECT sum(c.incidents) AS incidents,
       p.population,
       round(sum(c.incidents) * 1000.0 / p.population, 2) AS per_1000
FROM calls_112 c
JOIN municipality_codes m ON m.name_112 = c.municipality
JOIN population p ON p.ine_code = m.ine_code
                 AND p.year = extract(year FROM c.incident_date)
WHERE c.municipality = 'Siero'
  AND c.incident_date BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY p.population;
```

173 incidencias, 53 049 habitantes, `3.26` por cada 1000.
:::

**12. ¿Qué municipios no tuvieron ni una sola llamada en 2015?**

:::{dropdown} Respuesta

```sql
SELECT m.name_112
FROM municipality_codes m
WHERE NOT EXISTS (
    SELECT 1
    FROM calls_112 c
    WHERE c.municipality = m.name_112
      AND c.incident_date BETWEEN '2015-01-01' AND '2015-12-31'
)
ORDER BY m.name_112;
```

Dos: Grandas de Salime y Yernes y Tameza.
:::

**13. Escribir Siero en el diccionario con el código `33066` de forma que la nota se pueda repetir sin error. ¿Qué responderá el servidor?**

:::{dropdown} Respuesta

```sql
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Siero', '33066')
ON CONFLICT DO NOTHING;
```

`Updated Rows 0`: Siero ya está en el diccionario, la fila no se ha añadido y no hay error.
:::

**14. ¿Cuántos días con llamadas hubo en Siero en 2025, y cuántas incidencias hay de media en un día con llamadas y en un día cualquiera del año?**

:::{dropdown} Respuesta

```sql
WITH siero_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Siero'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
),
calendar AS (
    SELECT g::date AS day
    FROM generate_series('2025-01-01'::date, '2025-12-31'::date, interval '1 day') AS g
)
SELECT count(sd.incident_date) AS days_with_calls,
       round(avg(sd.day_total), 2) AS avg_per_call_day,
       round(avg(coalesce(sd.day_total, 0)), 2) AS avg_per_day
FROM calendar c
LEFT JOIN siero_days sd ON sd.incident_date = c.day;
```

76 días con llamadas, `2.28` incidencias por día con llamadas, `0.47` por día cualquiera.
:::

**15. ¿Cuáles fueron los tres días más duros de Siero en todos los años? Tomar los totales de la vista `day_totals`.**

:::{dropdown} Respuesta

```sql
WITH ranked AS (
    SELECT incident_date, day_total,
           rank() OVER (ORDER BY day_total DESC) AS place
    FROM day_totals
    WHERE municipality = 'Siero'
)
SELECT incident_date, day_total, place
FROM ranked
WHERE place <= 3
ORDER BY place, incident_date;
```

El 24 de noviembre de 2024, con 29 incidencias; el 11 de febrero de 2026, con 26, y el 21 de diciembre de 2019, con 24.
:::

**16. ¿En qué año aumentaron más las incidencias de Siero con respecto al año anterior?**

:::{dropdown} Respuesta

```sql
WITH siero_years AS (
    SELECT extract(year FROM incident_date)::int AS year,
           sum(incidents) AS incidents
    FROM calls_112
    WHERE municipality = 'Siero'
    GROUP BY extract(year FROM incident_date)
)
SELECT year, incidents,
       incidents - lag(incidents) OVER (ORDER BY year) AS change
FROM siero_years
ORDER BY change DESC NULLS LAST
LIMIT 1;
```

2023: 217 incidencias, 117 más que en 2022. `NULLS LAST` hace falta porque el primer año no tiene diferencia, y sin él el valor vacío se pondría al principio.
:::

**17. ¿Cuántos días tuvo Siero con cinco incidencias o más?**

:::{dropdown} Respuesta

```sql
SELECT count(*)
FROM day_totals
WHERE municipality = 'Siero'
  AND day_total >= 5;
```

59 días.
:::

**18. ¿Cómo encuentra el servidor las filas de Siero? Mirar el plan.**

:::{dropdown} Respuesta

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM calls_112
WHERE municipality = 'Siero';
```

`Bitmap Index Scan on calls_112_municipality_idx` y después `Bitmap Heap Scan on calls_112`: 1631 filas, ninguna descartada. El servidor las ha encontrado por el índice del municipio.
:::
