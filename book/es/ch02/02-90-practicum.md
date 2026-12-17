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

**15.** ¿Cuántas localidades distintas figuran en Oviedo?

:::{dropdown} Respuesta
```sql
SELECT count(DISTINCT locality) FROM calls_112 WHERE municipality = 'Oviedo';
```

147 localidades distintas. Dentro de un mismo municipio, el nombre de la localidad y el lugar coinciden.
:::

**16.** ¿Cuántas filas tiene en total la tabla limpia y cuántos municipios distintos hay en ella? Con una sola nota.

:::{dropdown} Respuesta
```sql
SELECT count(*) AS n_rows, count(DISTINCT municipality) AS n_municipalities FROM calls_112;
```

32 847 filas y 78 municipios.
:::

## Encuentra el error

El servidor ha ejecutado todas las notas sin error. Buscamos por qué el resultado no es el bueno.

**17.** Pregunta: «¿cuántas filas hay en Oviedo?». La respuesta es 0.

```sql
SELECT count(*) FROM calls_112 WHERE municipality = 'oviedo';
```

:::{dropdown} Respuesta
En los datos el municipio está escrito `Oviedo`, con mayúscula. El texto se compara letra por letra: `'oviedo'` no encuentra nada. Lo correcto es `municipality = 'Oviedo'`: 2143 filas.
:::

**18.** Pregunta: «el primer día con llamadas en Oviedo». La respuesta es `01/01/2018`.

```sql
SELECT min(fecha) AS first_day FROM calls_112_raw WHERE concejo = 'Oviedo';
```

:::{dropdown} Respuesta
`fecha` en la tabla en bruto es un texto, y `min` elige el texto «más pequeño» por sus primeros caracteres. La fecha la tomamos de la tabla limpia:

```sql
SELECT min(incident_date) AS first_day FROM calls_112 WHERE municipality = 'Oviedo';
```

2013-01-25.
:::

**19.** Una tabla de lecturas del nivel del agua. El servidor ha aceptado una fila sin lectura, aunque pensábamos que `CHECK` no la dejaría pasar.

```sql
CREATE TABLE readings (
    station  text    NOT NULL,
    read_on  date    NOT NULL,
    level_cm integer CHECK (level_cm >= 0)
);
```

:::{dropdown} Respuesta
`CHECK` solo rechaza una fila cuando la condición es **falsa**. Para `NULL`, la condición `level_cm >= 0` da «desconocido», y la fila pasa. Si la lectura es obligatoria, se añade `NOT NULL` a `CHECK`:

```sql
level_cm integer NOT NULL CHECK (level_cm >= 0)
```
:::

**20.** Pregunta: «¿cuántas filas hay en Oviedo?». La respuesta es 1812.

```sql
SELECT count(locality) AS n_rows FROM calls_112 WHERE municipality = 'Oviedo';
```

:::{dropdown} Respuesta
`count(locality)` solo cuenta las filas que tienen localidad. Las filas sin localidad, 331, se han quedado fuera. El número de filas lo da `count(*)`: 2143.
:::

## Ejercicio como en el trabajo

Un compañero nos ha enviado un trozo del registro de los sensores de nivel del río Nalón y nos pide que creemos una tabla para él en la base de datos. Los datos son inventados para el ejercicio, pero están hechos como suelen estar en la realidad:

```text
station;date;level_cm
NAL-01;03/11/2019;212
NAL-01;04/11/2019;
NAL-02;03/11/2019;-5
NAL-02;03/11/2019;198
```

**21.** Diseñamos la tabla: nombres de columnas, tipos y reglas. Decidimos qué hacer con la lectura vacía y con el número negativo, y qué hacer con dos lecturas de una misma estación en un mismo día. Escribimos `CREATE TABLE` y una nota `INSERT … VALUES` para la primera fila del registro.

Una buena respuesta: la fecha se guarda como `date`, la estación y la fecha son obligatorias, cada decisión sobre la lectura vacía y la negativa tiene una razón, y la pregunta de las dos lecturas en un día no se pierde: se le hace al compañero.

:::{dropdown} Respuesta
Por ejemplo, así:

```sql
CREATE TABLE water_levels (
    station  text    NOT NULL,
    read_on  date    NOT NULL,
    level_cm integer
);

INSERT INTO water_levels (station, read_on, level_cm)
VALUES ('NAL-01', '2019-11-03', 212);
```

La lectura vacía es `NULL`: el sensor no ha dado valor, y eso es más honesto que un cero. Por eso `level_cm` no lleva `NOT NULL`. El número negativo puede ser un error del sensor o un nivel legítimo por debajo del cero de la escala: es una pregunta para el compañero, no para nosotros; mientras no haya respuesta, no ponemos la regla `CHECK (level_cm >= 0)`, porque perderíamos una fila que puede ser correcta. Las dos lecturas de la estación `NAL-02` del 03/11/2019 también son una pregunta: ¿es una repetición, dos medidas a distintas horas o un error? Si hay varias medidas al día, la tabla necesita una columna con la hora.
:::
