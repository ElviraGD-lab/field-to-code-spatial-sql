---
title: "Lección 5.2. Funciones de ventana"
site:
  hide_footer_links: true
---

`GROUP BY` junta un montón de filas en una sola fila con su total, y las propias filas desaparecen de la respuesta. Una función de ventana calcula el mismo total, pero deja cada fila en su sitio y pone el total a su lado. Así sabremos qué parte del año aporta un día, qué puesto ocupa un día entre los días del año, cuál es la diferencia con el año anterior, cuál es la suma acumulada y cómo es un día normal.

## Lo que ya sabemos

**Dónde estamos en el libro.** Estamos construyendo la base de datos del proyecto Pajares, en la que cada vano de la línea tendrá su ficha. Pero una ficha todavía no es una respuesta. Un ingeniero y una empresa necesitan comparaciones: qué vano está en la lista de los más afectados, qué parte de todas las llamadas aportó un solo día de temporal, si este año ha habido más incidencias que el anterior, cómo es un día normal y cómo es uno duro. Estas preguntas se hacen en cada informe y en casi todas las entrevistas de trabajo de SQL. Hoy aprendemos a responderlas sin perder las filas sueltas: es la última gran herramienta del lenguaje SQL antes de que la base de datos tenga un mapa.

**Lo que ya tenemos.** La tabla de llamadas `calls_112`: una fila es un día, un municipio, una localidad y un tipo de incidencia juntos, y en la última columna, cuántas incidencias de ese tipo hubo. Para preguntar algo sobre los días, primero sumamos las filas por días y obtenemos una tabla intermedia: una fila, un día y su total. A esos pasos les damos nombre con `WITH` y después hacemos la pregunta al último paso. También conocemos el reparto en montones `GROUP BY`: las filas se juntan en montones, y de cada montón queda en la respuesta **una** fila con su total.

**Lo que aún no podemos hacer.** Ver a la vez una fila y el total de su montón. Después de `GROUP BY` se ve el montón, pero no de qué está hecho. Y sin `GROUP BY` se ven las filas, pero no el total. Por eso todavía no podemos preguntar qué parte de las incidencias del año aportó este día o en qué puesto quedó dentro de su año.

**Lo que haremos hoy y para qué.** Aprenderemos a poner junto a cada fila el total de su grupo, su puesto, el valor de la fila vecina y la suma acumulada hasta esa fila. Y veremos en qué se diferencia un día normal de la media. Con estas herramientas compararemos vanos, municipios y años en nuestro proyecto.

Las notas las ejecutamos en DBeaver, en una hoja nueva de la base de datos `pajares`: en **Connections** seleccionamos **pajares** y después **SQL ▾ → New SQL script**. Una nota es un bloque gris y una pulsación de `⌘↩` con el cursor dentro de ella. Entre una nota y otra dejamos una línea en blanco, y dentro de una nota no dejamos líneas en blanco: por una línea en blanco, DBeaver decide que la nota ha terminado. Dos notas terminan a propósito con un error: así veremos qué no permite el servidor y por qué. Todas las notas de la lección solo leen datos; no cambian nada.

## 1. ¿Qué parte de las incidencias del año aportó cada día?

Tomamos Lena y el año 2025. Primero, un paso conocido: los totales por días. Miramos los seis días más duros:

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

Seis filas: el 12 de noviembre, `7`; el 9 de diciembre, `6`; el 18 de diciembre, `4`, y después tres días con `3`: el 26 de enero, el 20 de febrero y el 5 de noviembre.

¿Son muchas o pocas 7 incidencias en un día? La respuesta depende de cuántas hubo en todo el año. Sabemos que Lena tuvo 58 incidencias en 2025. Así que el 12 de noviembre aportó 7 de 58, es decir, el 12 %. Queremos que el servidor calcule esa parte para cada día. Para eso, junto a cada día tiene que estar el total del año.

**La primera idea:** añadir sin más `sum(day_total)` a las columnas de la nota.

Lo comprobamos:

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

El servidor responde:

```text
SQL Error [42803]: ERROR: column "lena_days.incident_date" must appear in the GROUP BY clause or be used in an aggregate function
```

Debajo, DBeaver mostrará además una línea `Position`: el número del carácter de la nota en el que el servidor ha visto el error. Traducimos: «la columna `incident_date` tiene que estar en `GROUP BY` o dentro de una función de agregado». Este error ya nos lo encontramos cuando aprendimos a repartir las filas en montones. ¿Por qué lo ha rechazado el servidor? La función de agregado `sum` junta todas las filas en una. Después de ella, el servidor tiene una sola fila con el total 58, y no tiene de dónde sacar una fecha suelta y el total de un día suelto: son treinta, y la fila es una. La petición «muestra cada fila y el total de todas las filas» no tiene sentido para una función de agregado normal.

Necesitamos un total que **no junte** las filas: cada fila se queda en su sitio, y a su lado aparece el total de un grupo de filas. Ese total lo calcula una **función de ventana** (en inglés, *window function*). La palabra «ventana» significa el conjunto de filas que mira la función cuando calcula el valor de la fila actual. La ventana se indica con la palabra `OVER` («sobre») justo después de la función.

**En pocas palabras:** una función de ventana calcula un total sobre un grupo de filas, pero no las junta: cada fila se queda, y el total se pone a su lado.

Imaginemos el cuaderno de notas de una clase. `GROUP BY` es un informe: «en la clase hay 25 alumnos, nota media 4,1»; en él ya no se ve a los alumnos. Una función de ventana es el mismo cuaderno en el que cada alumno conserva su línea, y en una columna nueva, junto a cada uno, está escrita la nota media de la clase. Se ve al alumno y a la clase.

Lo escribimos para nuestros días:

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

- `sum(day_total) OVER ()`: la suma de `day_total`, pero no en lugar de las filas, sino junto a cada fila.
- Los paréntesis vacíos detrás de `OVER` significan: la ventana son todas las filas de la respuesta. Para cada día, la función mira los 30 días y suma sus totales.
- `day_total * 100.0 / sum(day_total) OVER ()`: la parte del día en porcentaje. `100.0` lo escribimos con parte decimal para que la división no descarte los decimales.

Seis filas, y en todas la columna `year_total` pone `58`. Las partes: el 12 de noviembre, `12.1`; el 9 de diciembre, `10.3`; el 18 de diciembre, `6.9`, y los tres días de 3 incidencias, `5.2` cada uno. Las filas no han desaparecido: siguen siendo seis, y el total del año está junto a cada una.

**Regla.** Una función de agregado normal junta las filas en una. La misma función con la palabra `OVER` calcula el total sobre una ventana de filas y lo pone junto a cada fila, sin juntar nada.

## 2. ¿Y si en la respuesta hay varios años?

Tomamos ahora dos años, 2024 y 2025, y dejamos la ventana igual, todas las filas de la respuesta:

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

`extract(year FROM incident_date)` es el año de la fecha; lo hemos añadido a la tabla intermedia.

Cinco filas, y en todas la columna `total` pone `101`. Son las 43 incidencias de 2024 y las 58 de 2025 juntas. Para la parte de un día dentro de su año, este número no sirve: el 12 de noviembre de 2025 hay que dividirlo entre 58, no entre 101.

**La primera idea:** hacer dos notas, una por año.

Para dos años se puede, pero tenemos quince años y 78 municipios. Necesitamos que cada fila tenga su propia ventana: solo los días **del mismo año**. Para eso, dentro de `OVER` se escribe `PARTITION BY` («divide por»):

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

`PARTITION BY year` reparte las filas por años, como `GROUP BY`. Pero las filas no se juntan: para cada fila, la ventana son solo las filas de su año.

**En pocas palabras:** `PARTITION BY` divide las filas en grupos, y cada fila solo ve su grupo.

Como en un colegio con varias clases: la nota media junto a un alumno es la nota media de su clase, no la de todo el colegio.

Las mismas cinco filas. En la columna `total` sigue poniendo `101`, y en la columna `year_total`, los días de 2025 tienen `58`, y los de 2024, `43`. Cada día ve el total de su año.

**Regla.** `PARTITION BY` dentro de `OVER` divide las filas en grupos, y la ventana de cada fila es solo su grupo. Es como `GROUP BY`, pero las filas se quedan en su sitio.

## 3. ¿En qué puesto quedó este día dentro de su año?

La siguiente pregunta: ¿qué puesto ocupa un día entre los días del año por número de incidencias? El más duro es el primero; el siguiente, el segundo, y así sucesivamente.

Para eso existe la función `row_number()`, «número de fila». Numera las filas de la ventana en orden: 1, 2, 3… Y en qué orden numerarlas se dice dentro de `OVER` con las palabras `ORDER BY`. Volvemos a un solo año, 2025:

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

- `ORDER BY day_total DESC` dentro de `OVER`: numerar del día más duro al más tranquilo.
- `ORDER BY` al final de la nota: cómo ordenar la propia respuesta. Son dos `ORDER BY` distintos: uno para la ventana y otro para la tabla de la respuesta.

Ocho filas. El 12 de noviembre, `1`; el 9 de diciembre, `2`; el 18 de diciembre, `3`. Y después, tres días con 3 incidencias: el 26 de enero, el 20 de febrero y el 5 de noviembre. Han recibido los números 4, 5 y 6, pero en qué orden lo ha decidido el propio servidor. En una ejecución, el 20 de febrero puede salir cuarto, y en otra, o en otro ordenador, sexto: estos días tienen el mismo total, y no le hemos dado al servidor un orden dentro de la ventana.

Paremos y preguntémonos: ¿es correcto? Tres días con el mismo número de incidencias: ¿cuál de ellos es el «cuarto»? Ninguno. Comparten el cuarto puesto. Aquí el número de fila dice algo falso: se inventa una diferencia que no está en los datos.

Para los puestos hay otra función, `rank()`, «puesto». A los valores iguales los pone en el mismo puesto, y el puesto siguiente se salta tantos números como filas compartían el puesto:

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

En la columna `place`: `1`, `2`, `3`, después tres veces `4`, y los días siguientes, con 2 incidencias, reciben el puesto `7`: los puestos 5 y 6 los ocupan los que compartían el cuarto. Así se cuentan los puestos en el deporte: si dos corredores llegan a la vez en segundo lugar, el que llega detrás de ellos es el cuarto; no hay tercer puesto.

**En pocas palabras:** `row_number()` da un número en orden, y `rank()`, un puesto; los valores iguales comparten un mismo puesto.

**Regla.** `row_number()` numera las filas seguidas y, con valores iguales, las coloca como le toque. `rank()` da a los valores iguales un mismo puesto. Si importa que el puesto sea justo, usamos `rank()`.

## 4. ¿Qué día fue el más duro de cada año?

Ahora, la pregunta para la que hace falta todo esto: ¿qué día de cada año tuvo Lena más incidencias?

**La primera idea:** repartir las filas por años y tomar el total más alto, y mostrar al lado la fecha.

Lo comprobamos con las propias filas de llamadas:

```sql
SELECT extract(year FROM incident_date) AS year,
       max(incidents) AS max_incidents,
       incident_date
FROM calls_112
WHERE municipality = 'Lena'
GROUP BY extract(year FROM incident_date);
```

El servidor responde:

```text
SQL Error [42803]: ERROR: column "calls_112.incident_date" must appear in the GROUP BY clause or be used in an aggregate function
```

El mismo error que en el primer apartado. Y por la misma razón: del montón de un año queda una sola fila, y en el montón hay muchas fechas. El servidor no puede adivinar cuál mostrar. Y hay un segundo problema, más silencioso: `max(incidents)` toma la **fila** más alta, no el **día** más alto, y Lena a veces tiene varias filas en un mismo día.

Así que hace falta otro camino. Primero, los totales por días. Después, a cada día, su puesto dentro de su año: la ventana son los días del mismo año (`PARTITION BY year`), y el orden, del más duro al más tranquilo (`ORDER BY day_total DESC`). Y dejar los días con el puesto 1.

**La segunda idea:** escribir la condición sobre el puesto directamente en `WHERE`.

Lo comprobamos:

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

El servidor responde:

```text
SQL Error [42P20]: ERROR: window functions are not allowed in WHERE
```

«Las funciones de ventana no se pueden escribir en `WHERE`». ¿Por qué? Recordemos en qué orden ejecuta el servidor una nota: primero `FROM`; después `WHERE` selecciona las filas; después `GROUP BY` y `HAVING`, y solo después se calculan las funciones de ventana y `SELECT`. El puesto de un día depende de qué filas han quedado en la ventana. Cuando el servidor ejecuta `WHERE`, todavía no hay ventanas: ni siquiera sabe qué filas entrarán en ellas.

Así que los puestos hay que calcularlos en un paso aparte, y seleccionar, en el siguiente. Es un trabajo para `WITH`: el primer paso, los totales por días; el segundo, los puestos, y el tercero, la pregunta a los puestos.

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

- `ranked` es una tabla intermedia en la que cada día ya tiene su puesto dentro de su año. Para ella, el puesto es una columna normal.
- `WHERE place = 1`: ahora es una condición sobre una columna normal, y el servidor la acepta.

26 filas, aunque los años son solo 15. ¿Por qué más? Miremos 2014: tiene ocho días, y cada uno con 2 incidencias. El día más duro de 2014 son ocho días a la vez, y `rank()` los pone honestamente a todos en el primer puesto. En 2017 hay dos días así, y en 2023, cuatro. El día más destacado de la serie es el 28 de octubre de 2018, con `20` incidencias, el día de la gran nevada. Con `row_number()` en lugar de `rank()` saldrían exactamente 15 filas, pero de 2014 quedaría un solo día de los ocho, elegido al azar.

Una salvedad más sobre los datos. 2012 empieza en junio, y Lena solo tiene ese año un día con llamada. 2026 todavía no ha terminado en los datos: el último día de la tabla es el 19 de noviembre de 2026. Por eso, los primeros y los últimos años hay que compararlos con los demás con cuidado.

**Regla.** Una función de ventana no se puede escribir en `WHERE`: las ventanas se calculan después de seleccionar las filas. Primero calculamos el valor de la ventana en un paso `WITH`, y después seleccionamos por él en el siguiente.

## 5. ¿Más o menos que el año anterior?

Sumamos las incidencias de Lena por años:

```sql
SELECT extract(year FROM incident_date) AS year,
       sum(incidents) AS incidents
FROM calls_112
WHERE municipality = 'Lena'
GROUP BY extract(year FROM incident_date)
ORDER BY year;
```

15 filas. Por ejemplo, 2017, `31`; 2018, `98`; 2019, `54`.

Queremos ver junto a cada año el año anterior y la diferencia. A ojo, simplemente miramos la fila de arriba. Pero el servidor, como sabemos, no tiene «fila de arriba»: las filas de una tabla no tienen orden mientras no se lo demos. Así que hay que decirle al servidor en qué orden van las filas y pedirle el valor de la fila **anterior** en ese orden.

Para eso existe la función `lag` («quedarse atrás», en inglés): `lag(columna) OVER (ORDER BY …)` es el valor de la columna en la fila anterior de la ventana:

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

- `lag(incidents) OVER (ORDER BY year)`: el número de incidencias del año anterior en el orden.
- `incidents - lag(…)`: la diferencia con el año anterior.

**En pocas palabras:** `lag` toma el valor de la fila anterior de la ventana, como si echáramos un vistazo a la línea de arriba del cuaderno.

15 filas. En 2012, las columnas `previous_year` y `change` ponen `[NULL]`: no hay fila anterior, y el servidor responde honestamente «desconocido». En 2018: `98`, el año anterior `31`, la diferencia `67`. En 2019: `54`, el año anterior `98`, la diferencia `-44`. La nevada de 2018 se ve como un salto brusco hacia arriba, y el año siguiente, como una caída.

La función contraria es `lead` («ir delante», en inglés): el valor de la fila **siguiente** de la ventana.

**Regla.** Las filas no tienen orden por sí mismas. Para comparar una fila con la vecina, damos un orden dentro de `OVER (ORDER BY …)` y tomamos la vecina con la función `lag` o `lead`.

## 6. ¿Cómo se fueron acumulando las incidencias a lo largo del año?

La pregunta: ¿en qué mes de 2025 había acumulado Lena la mitad de las incidencias del año? Para eso hace falta una **suma acumulada** (en inglés, *running total*): en enero, las incidencias de enero; en febrero, las de enero y febrero juntas; en marzo, las de los tres meses, y así sucesivamente.

**En pocas palabras:** la suma acumulada es cuánto se ha juntado desde el principio hasta esa fila, como en una hucha en la que cada mes se echan monedas.

Empezamos con los totales por meses. También necesitamos los meses sin llamadas, así que usamos un calendario de 12 números y una unión por la izquierda, como ya hicimos:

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

12 filas: 6, 4, 5, 5, 2, 1, 1, 0, 4, 3, 13, 14.

Ahora, la suma acumulada. Ya conocemos `sum(…) OVER ()`, la suma de todas las filas de la ventana. ¿Qué pasará si dentro de `OVER` indicamos un orden?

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

En la columna `running_total`: 6, 10, 15, 20, 22, 23, 24, 24, 28, 31, 44, 58.

¿Por qué ha salido así? Cuando dentro de `OVER` hay un `ORDER BY`, la ventana de cada fila no son todas las filas, sino las filas **desde la primera hasta la actual** en ese orden. En marzo, la ventana son enero, febrero y marzo, y la suma es 6 + 4 + 5 = 15. En diciembre, la ventana es todo el año, y la suma es 58, el total del año. De paso, es una comprobación: el último número de la suma acumulada tiene que coincidir con el total.

Ahora, la respuesta a la pregunta. La mitad de 58 es 29. Hasta finales de octubre se habían acumulado 31, y hasta finales de septiembre, 28. Así que la mitad no se alcanzó hasta octubre. Y noviembre y diciembre juntos aportaron 27 incidencias, casi la mitad del año.

**¿Y si en el orden hay valores iguales?** Los meses tienen números distintos: 1, 2, 3, y así sucesivamente, y en cada mes está claro qué filas van antes que él. Pero la ventana también se puede ordenar por una columna en la que los valores se repiten. Preguntemos así: ¿cuántas incidencias juntaron los días más duros de Lena en 2025, si vamos del día más duro a los más tranquilos?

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

**Predicción.** Si la ventana va «desde la primera fila hasta la actual», en la columna `running_total` tendría que haber 7, 13, 17, 20, 23, 26: a cada día se le suma su total.

El servidor responde de otra forma: `7`, `13`, `17`, y después tres veces seguidas `26`. El 26 de enero, el 20 de febrero y el 5 de noviembre tienen la misma suma acumulada.

La predicción no ha coincidido, y es importante entender por qué. Los tres días de 3 incidencias están en el mismo lugar en el orden de la ventana: por la columna `day_total`, el servidor no puede decir cuál va antes. Por eso no los separa, sino que mete en la ventana de cada una de estas filas los tres días a la vez: 17 + 3 + 3 + 3 = 26. La regla exacta es esta: **la ventana va desde la primera fila hasta la actual, y además todas las filas con el mismo valor de orden**. En la documentación de PostgreSQL, a esas filas se las llama *peers*, «iguales» [1]. Con los meses no lo vimos, porque los números de los meses no se repiten.

Para que cada fila tenga su propio lugar en el orden de la ventana, añadimos una segunda columna de orden, igual que la añadíamos en el `ORDER BY` de la respuesta. Aquí, la fecha:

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

`7`, `13`, `17`, `20`, `23`, `26`: como en la predicción. Ahora, de los tres días de 3 incidencias, va antes el que tiene la fecha más temprana, y cada fila recibe su propia suma.

**Regla.** `OVER (ORDER BY …)` hace que la ventana crezca: desde la primera fila hasta la actual, y todas las filas con el mismo valor de orden. Así sale la suma acumulada. Su último valor tiene que ser igual al total. Si los valores de orden se repiten y hace falta una suma propia en cada fila, añadimos al orden una segunda columna.

## 7. ¿Cómo era un día normal?

La última pregunta. De media, en un día con llamadas, Lena tuvo en 2025 1,93 incidencias. ¿Es eso un día «normal»?

Veamos cuántos días de 2025 tuvieron una incidencia, cuántos dos, y así sucesivamente. Es el reparto en montones que ya conocemos, solo que ahora los montones son por el total del día:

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

Seis filas:

| day_total | n_days |
|---|---|
| 1 | 16 |
| 2 | 8 |
| 3 | 3 |
| 4 | 1 |
| 6 | 1 |
| 7 | 1 |

De los 30 días con llamadas, en 16 hubo una incidencia, y en 8, dos. Solo hay tres días con 4, 6 y 7 incidencias. Precisamente estos pocos días duros tiran de la media hacia arriba, hasta 1,93: un valor grande desplaza la media, y el día normal no cambia por eso.

Para el valor «normal» hay otra medida: la **mediana** (en inglés, *median*). Ordenamos todos los días por número de incidencias, de menor a mayor. La mediana es el valor que queda en el centro: la mitad de los días no tienen más, y la otra mitad no tienen menos. Si el número de días es par, en el centro hay dos días, y la mediana es la media de sus dos valores.

**En pocas palabras:** la mediana es el valor que queda en el centro de una serie ordenada de menor a mayor.

Imaginemos una clase en la que todos los alumnos miden unos 160 cm, y uno es un jugador de baloncesto de 2 metros. La estatura media de la clase subirá por una sola persona. En cambio, la mediana, la estatura del alumno que queda en el centro de la fila, seguirá en unos 160: el jugador de baloncesto apenas la moverá.

Busquemos la mediana a ojo en nuestra tabla. Hay 30 días, así que en el centro están el día 15 y el 16. Los 16 primeros días, en orden de menor a mayor, son los días con una incidencia. Así que tanto el día 15 como el 16 tienen una incidencia, y la mediana es 1.

En PostgreSQL, la mediana la calcula la función `percentile_cont(0.5)`. El número `0.5` es una proporción: «el valor por debajo del cual queda la mitad». El orden en el que hay que colocar los valores se escribe después de las palabras `WITHIN GROUP` («dentro del grupo»):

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

`percentile_cont` no es una función de ventana, sino de agregado: junta todas las filas en un número, como `avg`. Por eso aquí no hace falta `OVER`.

`1.93` y `1`. El servidor ha encontrado la misma mediana que nosotros a ojo. En un día normal con llamadas, Lena tuvo una incidencia, y la media es casi el doble por unos pocos días duros.

En toda Asturias, la diferencia es todavía más visible:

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

`7.85` y `4`. La media es casi el doble de la mediana: tiran de ella hacia arriba los días de temporal, como el 3 de noviembre de 2019, con 423 incidencias.

**Regla.** La media nota cada valor grande, y la mediana no. Para describir un día normal se usa la mediana, y en el informe se dice qué medida se ha usado.

## Con cualquier otro dato

Cada vez que hace falta ver una fila y, a su lado, algo sobre su grupo, nos preguntamos:

1. **¿Hacen falta en la respuesta las propias filas?** Si solo hace falta el total del grupo, basta con `GROUP BY`. Si hacen falta las filas y el total al lado, una función de ventana con `OVER`.
2. **¿Cuál es la ventana de la fila?** Todas las filas: `OVER ()`. Solo las filas del mismo grupo: `PARTITION BY`. Las filas hasta la actual en un orden, y las iguales a ella: `ORDER BY` dentro de `OVER`.
3. **¿Hay que seleccionar filas por el valor de la ventana?** Entonces la ventana la calculamos en un paso `WITH` y seleccionamos en el siguiente.

La misma pregunta que le hicimos a Lena se la hacemos a toda Asturias: ¿qué día fue el más duro de cada año?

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

15 filas, un día por año: en ningún año se comparte el primer puesto. Los días más duros de la serie: el 3 de noviembre de 2019, `423`; el 4 de noviembre de 2023, `275`; el 28 de octubre de 2018, `259`, y el 11 de febrero de 2026, `244`. La nota es la misma que para Lena, solo que sin la condición del municipio.

## Guardamos la hoja

`⌘S` → botón derecho en la pestaña → **Rename File** → `05_02_windows.sql`.

## Trucos de programador

Si en una nota hay varias funciones de ventana con la misma ventana, la ventana se puede describir una sola vez y darle un nombre con la palabra `WINDOW`:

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

`WINDOW w AS (…)` se escribe después de `FROM` y `WHERE`, y en las funciones, en lugar de los paréntesis, simplemente `OVER w`. La respuesta es la misma que en el tercer apartado, y la ventana está descrita una sola vez: si hay que cambiarla, se cambia en un solo sitio.

## Dato curioso

Las funciones de ventana no aparecieron en PostgreSQL desde el principio. Se añadieron en la versión 8.4, que salió el 1 de julio de 2009; en la lista de cambios de esa versión están entre las novedades principales [3]. Hoy casi ningún informe se hace sin ellas: los puestos, las partes, las sumas acumuladas y la comparación con el año anterior se calculan precisamente con ellas.

## Errores posibles

**`column "…" must appear in the GROUP BY clause or be used in an aggregate function`, código `42803`.** En la nota hay una función de agregado sin `OVER` y, a su lado, una columna que ella ha juntado. Si hacen falta las filas y el total al lado, escribimos `OVER`. Si solo hace falta el total, añadimos la columna a `GROUP BY` o la quitamos.

**`window functions are not allowed in WHERE`, código `42P20`.** Se ha escrito una función de ventana en `WHERE`. La calculamos en un paso `WITH` y escribimos la condición en el paso siguiente.

**Los puestos con valores iguales cambian de una ejecución a otra.** Es `row_number()`: a los valores iguales les da números como le toque. Para un puesto justo usamos `rank()`. Si hace falta precisamente un número, añadimos al `ORDER BY` de la ventana una segunda columna, por ejemplo la fecha.

**La suma acumulada es igual en todas las filas e igual al total.** Dentro de `OVER` no hay `ORDER BY`, y la ventana son todas las filas. Añadimos el orden: `OVER (ORDER BY month)`.

**Varias filas seguidas tienen la misma suma acumulada.** En el orden de la ventana, esas filas tienen el mismo valor, y el servidor las mete en la ventana todas a la vez. Añadimos al orden de la ventana una segunda columna, por ejemplo la fecha: `OVER (ORDER BY day_total DESC, incident_date)`.

**La parte de cada año se ha calculado sobre el total de todos los años.** Dentro de `OVER` falta `PARTITION BY year`.

**En la primera fila, `lag` pone `[NULL]`.** Es lo esperado: la primera fila no tiene anterior.

## Lo que hemos entendido

Una función de agregado normal junta las filas en una, y las filas desaparecen de la respuesta. Una función de ventana, la misma función con la palabra `OVER`, calcula un valor sobre una ventana de filas y lo pone junto a cada fila, sin juntar nada.

- `OVER ()`: una ventana con todas las filas; así se puso junto a cada día el total del año, y calculamos las partes.
- `PARTITION BY`: una ventana con las filas del mismo grupo; cada día ve el total de su año.
- `ORDER BY` dentro de `OVER` da un orden a la ventana: `row_number()` numera, `rank()` da un puesto justo con valores iguales, `lag` y `lead` toman la fila vecina, y `sum` se convierte en una suma acumulada. La ventana va entonces desde la primera fila hasta la actual, y todas las filas con el mismo valor de orden.
- Las funciones de ventana se calculan después de `WHERE`, así que solo se puede seleccionar por ellas en el paso `WITH` siguiente.
- La mediana, `percentile_cont(0.5) WITHIN GROUP (ORDER BY …)`, describe un día normal mejor que la media cuando hay unos pocos valores muy grandes.

Con estas herramientas compararemos los vanos de la línea de Pajares: qué vano es el primero por número de sucesos, cómo cambió el número de sucesos de un año a otro, cómo fue un año normal y cómo uno excepcional.

## Tres preguntas

**1. ¿En qué se diferencia `sum(day_total)` de `sum(day_total) OVER ()`?**

:::{dropdown} Respuesta

`sum(day_total)` junta todas las filas en una fila con el total, y los días sueltos desaparecen de la respuesta. `sum(day_total) OVER ()` calcula el mismo total, pero lo pone junto a cada fila: hay tantas filas como había.
:::

**2. ¿Por qué en Lena el día más duro de 2014 son ocho filas?**

:::{dropdown} Respuesta

En 2014 hay ocho días con el mismo total más alto, 2 incidencias. `rank()` pone los valores iguales en el mismo puesto, así que los ocho días han recibido el puesto 1. `row_number()` habría dejado uno de ellos, elegido al azar.
:::

**3. ¿Por qué el puesto de un día no se puede comprobar directamente en `WHERE`?**

:::{dropdown} Respuesta

El servidor ejecuta `WHERE` antes de calcular las funciones de ventana: cuando se seleccionan las filas, todavía no hay ventanas. Por eso el puesto se calcula en un paso `WITH`, y se selecciona por él en el siguiente.
:::

## Calentamiento

Los cinco primeros ejercicios recorren los pasos de la lección con las llamadas de Aller.

**4. ¿Qué parte de las incidencias del año de Aller aportó cada día de 2024? ¿Qué días aportaron más?**

:::{dropdown} Respuesta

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

10 filas, con un total del año de `12`. Los que más aportaron fueron el 6 de abril y el 4 de diciembre: 2 incidencias cada uno, el `16.7` % cada uno.
:::

**5. Tomamos los días de Aller de 2023 y 2024. ¿Qué total del año verá cada día si dividimos la ventana por años?**

:::{dropdown} Respuesta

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

29 filas. Sin dividir, todas tienen `36`; dividiendo, los días de 2023 tienen `24`, y los de 2024, `12`.
:::

**6. ¿Qué día fue el más duro de cada año en Aller? ¿Cuántas filas salen y cuál es el día más duro de todos los años?**

:::{dropdown} Respuesta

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

18 filas para 14 años: en algunos años varios días comparten el primer puesto. El día más duro es el 28 de octubre de 2018, con `14` incidencias.
:::

**7. ¿En qué año tuvo Aller el mayor salto con respecto al año anterior?**

:::{dropdown} Respuesta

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

14 filas, de 2013 a 2026. El mayor salto es el de 2018: `56` frente a `12`, una diferencia de `44`. Al año siguiente, una caída: `29`, una diferencia de `-27`.
:::

**8. ¿Cómo se fueron acumulando las incidencias de Aller a lo largo de 2024?**

:::{dropdown} Respuesta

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

La suma acumulada: 1, 1, 1, 4, 4, 4, 5, 6, 6, 8, 9, 12. El último número es 12, el total del año.
:::

Los tres últimos ejercicios son sobre lo que ya hemos visto.

**9. ¿Cuántos días con llamadas tuvo Aller en todos los años, y cuántas incidencias de media hubo en un día así?**

:::{dropdown} Respuesta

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

`197` días, `306` incidencias, `1.55` por día con llamadas.
:::

**10. Dentro de una transacción, una nota ha terminado con un error. ¿Qué hay que hacer para que el servidor vuelva a responder?**

:::{dropdown} Respuesta

Ejecutar `ROLLBACK;`. Después de un error, el servidor no ejecuta en esa transacción ninguna nota, ni siquiera un simple recuento, hasta que se cierre la transacción. Todos los cambios de esa transacción se borran.
:::

**11. ¿Cuántas incidencias por cada 1000 habitantes tuvo Aller en 2024?**

:::{dropdown} Respuesta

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

12 incidencias para 10 012 habitantes, `1.20` por cada 1000.
:::

## Fuentes

1. PostgreSQL 18 Documentation, 3.5. Window Functions — https://www.postgresql.org/docs/18/tutorial-window.html; 9.22. Window Functions (`row_number`, `rank`, `lag`, `lead`) — https://www.postgresql.org/docs/18/functions-window.html; 4.2.8. Window Function Calls (`PARTITION BY`, `ORDER BY`, la ventana desde la primera fila hasta la actual, `WINDOW`) — https://www.postgresql.org/docs/18/sql-expressions.html (consultado el 20.12.2026).
2. PostgreSQL 18 Documentation, 9.21. Aggregate Functions, Ordered-Set Aggregate Functions (`percentile_cont`, `WITHIN GROUP`) — https://www.postgresql.org/docs/18/functions-aggregate.html (consultado el 20.12.2026). Códigos de error `42803`, `42P20` — Appendix A. PostgreSQL Error Codes, https://www.postgresql.org/docs/18/errcodes-appendix.html (consultado el 20.12.2026).
3. PostgreSQL, Release 8.4: fecha de publicación, 1 de julio de 2009; «Add support for WINDOW functions» — https://www.postgresql.org/docs/release/8.4.0/ (consultado el 20.12.2026).
4. INE, «Asturias: Población por municipios y sexo» (tabla 2886) — https://www.ine.es/jaxiT3/Tabla.htm?t=2886 (consultado el 20.12.2026). CC BY 4.0, «Elaboración propia con datos extraídos del sitio web del INE: www.ine.es».
5. Ficha de los datos del libro, `data/README.md` — https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md (consultado el 20.12.2026). «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» Todos los números de la lección se han obtenido con consultas a la base de datos.
