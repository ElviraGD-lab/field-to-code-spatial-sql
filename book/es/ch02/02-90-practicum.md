---
title: "Prácticum 1. Capítulos 1–2"
---

Aquí no hay explicaciones, solo tareas sobre todo lo que hemos visto: servidor y cliente, nuestra base de datos, la carga de un archivo, las primeras preguntas y nuestra propia tabla. Las tareas están mezcladas, como en el trabajo de verdad.

## Cómo trabajar con el prácticum

Respondemos sin pistas y sin volver a las lecciones: así la memoria trabaja con más fuerza. Las preguntas, primero con palabras, con las nuestras. Las consultas las escribimos en una hoja nueva de DBeaver en la base de datos `pajares`, y antes de cada ejecución decimos la respuesta esperada, aunque sea aproximada. La respuesta de cada tarea está escondida bajo un botón. Equivocarse es normal: un error que hemos entendido se recuerda mejor que cualquier regla.

## Preguntas

**1.** ¿Qué son un servidor, un cliente y una consulta? Una frase para cada uno.

:::{dropdown} Respuesta

El servidor es el programa que guarda los datos, los vigila y responde a las preguntas (para nosotros, PostgreSQL). El cliente es la ventanilla por la que escribimos las preguntas y leemos las respuestas (DBeaver, QGIS, un script). La consulta es la propia pregunta, escrita en SQL.
:::

**2.** ¿Qué es el puerto 5432 y qué pasa si en el ordenador ya funciona otro PostgreSQL?

:::{dropdown} Respuesta

El puerto es el número de la puerta en la que el servidor espera a los clientes; en PostgreSQL suele ser el 5432. En una puerta solo puede trabajar un servidor: en Mac el servidor nuevo no arrancará, y en Linux se pondrá en la puerta siguiente, la 5433, y habrá que indicarla en la conexión.
:::

**3.** ¿Para qué necesita el proyecto su propia base de datos, si en el servidor existe la base de datos `postgres`?

:::{dropdown} Respuesta

`postgres` es el mostrador de entrada del servidor: se entra en ella mientras no hay base de datos propia. Los datos del proyecto se guardan en su propia base de datos, con sus tablas y sus extensiones.
:::

**4.** ¿Cómo comprobamos la codificación de la base de datos y qué respuesta necesitamos?

:::{dropdown} Respuesta

`SHOW server_encoding;`: esperamos `UTF8`. Solo así letras como `Ó` y `ñ` se cuentan y se comparan bien.
:::

**5.** ¿Para qué se escribe `IF NOT EXISTS` en las órdenes que preparan la base de datos?

:::{dropdown} Respuesta

Para que repetir la orden no haga daño: «créalo si todavía no existe». La hoja se puede ejecutar una y otra vez sin que se detenga en un error.
:::

**6.** ¿Por qué después de cargar un archivo comprobamos dos números, y no uno?

:::{dropdown} Respuesta

El número de filas comprueba que han llegado todas las filas, y la suma, que los valores han caído en las columnas correctas. Un solo número puede coincidir aunque la carga esté mal, por ejemplo con un separador equivocado.
:::

**7.** ¿En qué se diferencia `NULL` de un texto vacío `''`, y cómo se encuentra cada uno?

:::{dropdown} Respuesta

`NULL`: no hay valor. `''`: hay valor, un texto de cero caracteres. `NULL` se encuentra con `IS NULL`, y el texto vacío, con `= ''`.
:::

**8.** ¿Por qué una fecha guardada como texto se ordena mal?

:::{dropdown} Respuesta

El texto se compara carácter a carácter de izquierda a derecha. En la forma `DD/MM/AAAA` el día va primero, y el servidor compara días y casi nunca llega al año.
:::

## Consultas

La tabla en bruto es `calls_112_raw`; la limpia, `calls_112`.

**9.** ¿Cuántas filas tiene el municipio de Oviedo en la tabla en bruto y cuántas incidencias suman?

:::{dropdown} Respuesta

```sql
SELECT count(*) AS n_rows, sum(numero_incidencias) AS n_incidents
FROM calls_112_raw
WHERE concejo = 'Oviedo';
```

2143 filas, 2356 incidencias.
:::

**10.** ¿En cuántas filas de Oviedo de la tabla en bruto no figura la localidad?

:::{dropdown} Respuesta

```sql
SELECT count(*) FROM calls_112_raw WHERE concejo = 'Oviedo' AND localidad = '';
```

331 filas.
:::

**11.** La misma pregunta en la tabla limpia. ¿Coincide la respuesta?

:::{dropdown} Respuesta

```sql
SELECT count(*) FROM calls_112 WHERE municipality = 'Oviedo' AND locality IS NULL;
```

331: coincide. Al copiar las filas, los textos vacíos se convirtieron en `NULL`, y no se perdió ninguna fila.
:::

**12.** ¿Cuál es el primer día y cuál el último con llamadas en Oviedo?

:::{dropdown} Respuesta

```sql
SELECT min(incident_date) AS first_day, max(incident_date) AS last_day
FROM calls_112
WHERE municipality = 'Oviedo';
```

2013-01-25 y 2026-11-19.
:::

**13.** ¿Qué muestra esta nota? ¿Cuántas incidencias hay en la primera fila?

```sql
SELECT * FROM calls_112
WHERE municipality = 'Oviedo'
ORDER BY incidents DESC, incident_date
LIMIT 5;
```

:::{dropdown} Respuesta

Las cinco filas de Oviedo con más incidencias; a igual número, por fecha. En la primera fila hay 8 incidencias; filas así hay dos: 2019-12-21 y 2023-11-04.
:::

**14.** ¿Cuántas filas hay en Oviedo del 3 de noviembre de 2019?

:::{dropdown} Respuesta

```sql
SELECT count(*) FROM calls_112
WHERE municipality = 'Oviedo' AND incident_date = '2019-11-03';
```

11 filas.
:::

**15.** ¿Cuántas incidencias hubo en Oviedo el 3 de noviembre de 2019?

:::{dropdown} Respuesta

```sql
SELECT sum(incidents) FROM calls_112 WHERE municipality = 'Oviedo' AND incident_date = '2019-11-03';
```

18 incidencias en 11 filas. Las incidencias se suman con `sum`, y las filas se cuentan con `count(*)`.
:::

**16.** ¿Cuántas filas y cuántas incidencias tiene en total la tabla limpia? Con una sola nota.

:::{dropdown} Respuesta

```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents FROM calls_112;
```

32 847 filas y 35 461 incidencias: los mismos dos números que en la ficha de los datos. Al pasar los datos a la tabla limpia no se ha perdido nada.
:::
