---
title: "Lección 5.1. Una consulta por pasos"
---

Una fila de la tabla de llamadas no es un día, sino un caso. Por eso, a la pregunta «cuántas incidencias hay de media al día» no se puede responder con una sola nota: primero hace falta una tabla intermedia con los totales por día, y después una pregunta a ella. Hoy aprenderemos a construir esos pasos, a crear los días que no están en la tabla y a encontrar lo que no está en la tabla en absoluto.

## Lo que ya sabemos

**Dónde estamos en el libro.** El capítulo 4 dio estructura a nuestra base de datos: las tablas están relacionadas con claves, se unen sin pérdidas, y los datos los cambiamos con seguridad. Ahora empieza el capítulo 5: consultas más complejas. La ficha del vano, a la que lleva todo el libro, no se construye con una sola nota sencilla. Primero hay que calcular una cosa (por ejemplo, las llamadas en los días de temporal), después otra (el bosque cercano), y después juntarlo todo en una sola fila. Es un trabajo de varios pasos. Además, en la ficha importan los días en que no pasó nada: sin ellos, cualquier «de media» saldrá mal. Hoy aprendemos las dos cosas.

**Lo que ya tenemos.** En la tabla de llamadas `calls_112`, una fila es un día, un municipio, una localidad y un tipo de incidencia juntos, más el número de incidencias. Así que un municipio puede tener varias filas en un mismo día: distintas localidades, distintos tipos. Sabemos seleccionar filas, contarlas y sumarlas, repartirlas en montones (`GROUP BY`), unir tablas (también con la unión por la izquierda, que deja las filas sin pareja) y sustituir un valor vacío por uno nuestro (`coalesce`).

**Lo que aún no podemos hacer.** Responder a una pregunta que se resuelve en dos pasos. Por ejemplo: ¿cuántas incidencias tiene Lena de media al día?

**Lo que haremos hoy y para qué.** Aprenderemos a obtener primero una tabla intermedia y a hacerle después una pregunta. Aprenderemos a construir un calendario para tener en cuenta los días sin llamadas. Y aprenderemos a encontrar lo que no está en la tabla: un municipio sin una sola llamada. Todo esto nos hará falta cuando construyamos la ficha del vano.

Las notas las escribimos en DBeaver, en una hoja nueva de la base de datos `pajares` (**SQL ▾ → New SQL script**). Una nota es un bloque gris y una pulsación de `⌘↩`. Hoy las notas son largas, así que hay una regla importante: **dentro de una nota no dejamos líneas en blanco**. Por una línea en blanco, DBeaver decide que la nota ha terminado y enviará al servidor solo su principio. Entre una nota y otra sí dejamos una línea en blanco. Todas las notas de la lección solo leen datos; no cambian nada.

## 1. ¿Cuántas incidencias tiene Lena de media al día?

La pregunta parece sencilla. Tomamos 2025. Conocemos la función de la media, `avg`, y la aplicamos al número de incidencias:

```sql
SELECT count(*), sum(incidents), round(avg(incidents), 2)
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';
```

`55` filas, `58` incidencias, media de `1.05`.

**La primera idea:** Lena tiene de media 1,05 incidencias al día.

Paremos y preguntémonos: ¿la media **de qué** hemos calculado? `avg` ha sumado las incidencias de todas las filas y ha dividido entre el número de filas. Así que 1,05 es la media **por fila**. ¿Y una fila es un día? Lo comprobamos con una semana real de Lena: del lunes 8 al domingo 14 de diciembre de 2025.

```sql
SELECT incident_date, locality, incident_type, incidents
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-12-08' AND '2025-12-14'
ORDER BY incident_date, locality, incident_type;
```

Ocho filas, cada una con una incidencia:

| incident_date | locality | incident_type |
|---|---|---|
| 2025-12-08 | MUÑÓN FONDERO | Árbol o rama sobre vía o vehículo |
| 2025-12-08 | MUÑÓN FONDERO | Caída de árbol |
| 2025-12-09 | CAMPAS (LAS) (FELGUERAS) | Caída de árbol |
| 2025-12-09 | CAMPOMANES | Caída de tendido eléctrico o poste |
| 2025-12-09 | MUÑÓN FONDERO | Árbol o rama sobre vía o vehículo |
| 2025-12-09 | MUÑÓN FONDERO | Caída de árbol |
| 2025-12-09 | [NULL] | Árbol o rama sobre vía o vehículo |
| 2025-12-09 | [NULL] | Caída de árbol |

Aquí la media por filas es 8 incidencias entre 8 filas, es decir, 1. Pero miremos los días: el 8 de diciembre hubo 2 incidencias, y el 9, 6. Una fila no es un día, sino un caso: un día, una localidad y un tipo juntos. Un día duro tiene muchas filas, y uno tranquilo, pocas, y la media por filas los mezcla en un batiburrillo.

Comparémoslo con el colegio. Para saber cuántos suspensos saca una clase de media al día, no se pueden dividir los suspensos entre el número de anotaciones del cuaderno de notas: en el cuaderno, una anotación es una nota. Primero hay que sumar los suspensos de cada día, y después sacar la media por días.

Con nosotros pasa lo mismo. Primero sumamos las filas de cada día: el 8 de diciembre, 2; el 9, 6. Después sacamos la media de esos totales: (2 + 6) / 2 = 4. Es un número muy distinto de 1.

**Regla.** Si la pregunta es sobre días y las filas son casos, primero sumamos las filas por días y solo después sacamos la media de los totales de los días. Es un total de totales.

## 2. Un total de totales: una nota dentro de otra

El primer paso ya sabemos darlo: sumar las filas por días son montones por fecha.

```sql
SELECT incident_date, sum(incidents) AS day_total
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-12-08' AND '2025-12-14'
GROUP BY incident_date;
```

Dos filas: `2025-12-08`, `2`; `2025-12-09`, `6`. Es una tabla intermedia: una fila, un día.

El segundo paso es la media de esa tabla. Pero no está en la base de datos: es la respuesta de una nota. ¿Cómo se le hace una pregunta a una respuesta?

Recordemos lo principal que aprendimos sobre la base de datos al principio del libro: el servidor siempre responde con una tabla. Y si la respuesta es una tabla, se puede poner directamente en el lugar de una tabla dentro de otra nota, entre paréntesis. Sale una nota dentro de otra nota: una **subconsulta** (en inglés, *subquery*).

**En pocas palabras:** una subconsulta es una nota entre paréntesis cuya respuesta usa otra nota como si fuera una tabla.

```sql
SELECT round(avg(day_total), 2) AS avg_per_day
FROM (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-12-08' AND '2025-12-14'
    GROUP BY incident_date
) AS days;
```

- La nota entre paréntesis es la misma que acabamos de ejecutar: los totales por días.
- `AS days` es el nombre de su respuesta. Ahora la nota de fuera la ve como una tabla `days` con las columnas `incident_date` y `day_total`.
- `SELECT round(avg(day_total), 2) FROM (…) AS days`: la media, ya por días.

El servidor ejecuta primero la nota de dentro y después la de fuera:

| paso | qué hace el servidor | qué sale |
|---|---|---|
| 1 | la nota entre paréntesis | la tabla `days`: 2 filas, 2 y 6 |
| 2 | la nota de fuera | la media de la tabla `days`: 4 |

La respuesta es `4.00`, como calculamos a mano.

Ahora, lo mismo para todo 2025. Solo cambiamos las fechas:

```sql
SELECT count(*) AS days_with_calls,
       sum(day_total) AS incidents,
       round(avg(day_total), 2) AS avg_per_call_day
FROM (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
) AS days;
```

`30`, `58`, `1.93`. En 2025, Lena tuvo 30 días con llamadas, 58 incidencias, y en un día así hubo de media 1,93 incidencias. No 1,05, como salía por filas.

## 3. Cómo hacer legible una nota larga

La subconsulta funciona, pero es incómoda de leer: se empieza por arriba, y el sentido está en medio, entre paréntesis. Si hay tres o cuatro pasos, los paréntesis dentro de paréntesis se volverán ilegibles.

Es más cómodo dar primero un nombre a la tabla intermedia y después hacerle la pregunta con calma. Como en un problema de física: primero escribimos los «Datos» y después lo resolvemos. Para eso está la palabra `WITH` («con»): «con la tabla `lena_days`, que es así, haz esto».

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

- `WITH lena_days AS (…)`: «sea `lena_days` los totales de Lena por días».
- Después, una nota normal a `lena_days`, como si fuera una tabla.

**En pocas palabras:** `WITH` da un nombre a una tabla intermedia, y la nota se lee de arriba abajo, paso a paso.

La respuesta es la misma: `30`, `58`, `1.93`. La nota hace lo mismo, pero se lee de arriba abajo, como una frase. El nombre `lena_days` solo vive dentro de esta nota: en la base de datos no aparece ninguna tabla así.

## 4. ¿Cuántas incidencias hay de media en un día cualquiera?

Volvamos a nuestra semana. Hemos calculado una media de 4 incidencias por día. Pero preguntémonos: ¿por **qué** día? La semana tiene siete días, y en la tabla solo hay dos: el 8 y el 9 de diciembre. De los otros cinco días no hay ni una fila en la tabla. No es un error: de un día tranquilo no se escribe nada en el registro de llamadas.

Así que 4 es la media solo por día **en que se llamó**. Y si nos preguntan cuántas incidencias hay en un día normal de la semana, la respuesta es otra: 8 incidencias entre 7 días, es decir, 1,14. Los dos números son correctos, pero responden a preguntas distintas:

| pregunta | dividimos entre | respuesta |
|---|---|---|
| ¿cuántas hay en un día en que se llamó? | 2 días con llamadas | 4 |
| ¿cuántas hay en un día cualquiera de la semana? | 7 días | 1,14 |

Para que el servidor calcule el segundo número, le hacen falta días que no están en la tabla. ¿De dónde los sacamos? Los creamos nosotros. La función `generate_series` («genera una serie») da una serie de valores del principio al final con un paso dado. Es como un calendario de pared en el que está cada día, incluso el más tranquilo. Creamos el calendario de nuestra semana:

```sql
SELECT g::date AS day
FROM generate_series('2025-12-08'::date, '2025-12-14'::date, interval '1 day') AS g;
```

- `generate_series(inicio, fin, paso)`: una serie del inicio al fin.
- `'2025-12-08'::date`: «trata este texto como una fecha». Los dos puntos dobles son la forma corta de `CAST(… AS date)`, la conversión de un valor a otro tipo.
- `interval '1 day'`: un paso de un día.
- `AS g`: el nombre de la serie. Con fechas, `generate_series` da una fecha con hora (la medianoche), así que escribimos `g::date` para que quede solo la fecha.

Siete filas: del 8 al 14 de diciembre.

Ahora unimos el calendario con los totales de los días. Aquí lo principal es el calendario: en la respuesta tienen que quedar los siete días, incluso los que no tienen pareja en los totales. Es un trabajo para la unión por la izquierda: el calendario a la izquierda, los totales a la derecha.

```sql
WITH week_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-12-08' AND '2025-12-14'
    GROUP BY incident_date
),
calendar AS (
    SELECT g::date AS day
    FROM generate_series('2025-12-08'::date, '2025-12-14'::date, interval '1 day') AS g
)
SELECT c.day, wd.day_total
FROM calendar c
LEFT JOIN week_days wd ON wd.incident_date = c.day
ORDER BY c.day;
```

Dos tablas intermedias se escriben después de un solo `WITH`, separadas por una coma: los totales de los días de la semana y el calendario.

Siete filas. El 8 de diciembre tiene `2`; el 9, `6`, y los otros cinco días, `[NULL]`.

Preguntémonos qué significa `[NULL]` en un día así. Un valor vacío es «desconocido». Pero aquí lo sabemos todo: no hubo llamadas, así que hay cero incidencias. Si dejamos el vacío, `avg` simplemente se lo saltará y volverá a calcular la media solo con dos días. Por eso convertimos el vacío en cero con la función `coalesce`: toma el primer valor que no está vacío.

```sql
WITH week_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-12-08' AND '2025-12-14'
    GROUP BY incident_date
),
calendar AS (
    SELECT g::date AS day
    FROM generate_series('2025-12-08'::date, '2025-12-14'::date, interval '1 day') AS g
)
SELECT round(avg(coalesce(wd.day_total, 0)), 2) AS avg_per_day
FROM calendar c
LEFT JOIN week_days wd ON wd.incident_date = c.day;
```

`1.14`: 8 incidencias entre 7 días, como calculamos a mano.

Ahora, todo 2025. La nota es la misma; cambiamos las fechas y añadimos recuentos de días:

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

- `count(*)` cuenta todas las filas del calendario: todos los días del año.
- `count(ld.incident_date)` no cuenta los valores vacíos, así que da solo los días con llamadas.
- Su diferencia son los días sin llamadas.

`365`, `30`, `335`, `0.16`. En un día normal de 2025, Lena tuvo 0,16 incidencias, es decir, más o menos una incidencia cada seis días. Y en un día en que se llamó, 1,93.

**Regla.** Si en los datos solo están anotados los sucesos y la pregunta es sobre cada día, hace falta un calendario: `generate_series`, una unión por la izquierda y `coalesce(…, 0)`. Y en un informe siempre se dice qué media se ha usado: por día con sucesos o por día cualquiera.

## 5. ¿Cuál fue el día más duro en toda Asturias?

El mismo planteamiento sirve para otra pregunta. Primero, los totales por días de toda Asturias; después, qué día tiene el total más alto. Miremos los cinco días más duros:

```sql
SELECT incident_date, sum(incidents) AS day_total
FROM calls_112
GROUP BY incident_date
ORDER BY day_total DESC
LIMIT 5;
```

El primero es el `2019-11-03`, con `423` incidencias. El día de la gran nevada, el 28 de octubre de 2018, con el que empieza este libro, solo es el quinto: `259`.

**La primera idea:** para encontrar el día más duro basta con `LIMIT 1`.

Pero preguntémonos: ¿y si el total más alto lo tienen dos días a la vez? `LIMIT 1` mostrará uno de ellos, el que le toque, y ni siquiera sabremos que existe el segundo. La pregunta honesta es: «¿qué días tienen un total igual al máximo?». Otra vez son dos pasos: primero encontrar el total máximo y después seleccionar los días con ese total.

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

- `days`: los totales de todos los días de toda Asturias.
- `(SELECT max(day_total) FROM days)`: una subconsulta que devuelve un solo número, el total máximo. Se puede poner directamente en la condición, donde normalmente se escribe un número.

`2019-11-03`, `423`. Ese día es único. Si hubiera varios, la nota los mostraría todos.

Y la media por día con llamadas de toda Asturias es el mismo total de totales:

```sql
WITH days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    GROUP BY incident_date
)
SELECT round(avg(day_total), 2) AS avg_per_day,
       count(*) AS days_with_calls
FROM days;
```

`7.85` y `4515`: en un día con llamadas, en toda Asturias hay de media 7,85 incidencias, y en la tabla hay 4515 días así.

## 6. ¿Quién no tuvo ni una sola llamada en el año?

La última pregunta: ¿qué municipios pasaron 2025 sin una sola llamada?

**La primera idea:** repartir las llamadas de 2025 por municipios, contarlas y buscar los ceros.

Lo comprobamos. ¿Cuántos municipios distintos hay entre las llamadas de 2025?

```sql
SELECT count(DISTINCT municipality)
FROM calls_112
WHERE incident_date BETWEEN '2025-01-01' AND '2025-12-31';
```

`77`, y los municipios son 78. Así que hay uno sin llamadas. Pero en el reparto en montones no veremos ningún cero: un municipio sin llamadas no tiene ni una fila, y los montones se forman con filas. Simplemente no aparecerá en la respuesta. Es el mismo problema que con los días tranquilos: en la tabla no está aquello por lo que preguntamos.

Imaginemos que pasamos lista en clase. Para saber quién falta, no basta con mirar a los que han venido: entre ellos no se ve a los ausentes. Hace falta la lista completa de la clase, y con ella se pregunta por cada alumno: «¿Está?».

Con nosotros pasa lo mismo. Hay que empezar por la lista completa de municipios, el diccionario, y comprobar para cada uno: ¿tiene al menos una llamada en 2025? No es una pregunta de «cuántas», sino de «hay o no hay». Para eso existe la palabra `EXISTS` («existe»), y para lo contrario, `NOT EXISTS` («no existe»):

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

- La nota de fuera recorre los municipios del diccionario: es nuestra lista de clase.
- Para cada uno, la subconsulta busca sus llamadas de 2025. La condición `c.municipality = m.name_112` relaciona la subconsulta con el municipio que está comprobando en ese momento la nota de fuera.
- `NOT EXISTS` es verdadero si la subconsulta no ha encontrado ninguna fila.
- `SELECT 1`: da igual qué seleccione la subconsulta; el servidor solo mira si hay filas.

**En pocas palabras:** `EXISTS` responde a la pregunta «¿hay al menos una fila?», y `NOT EXISTS`, a «¿no hay ninguna fila?».

`Degaña`. En 2025 no hubo desde allí ni una sola llamada por árboles o líneas.

**Regla.** La pregunta «¿hay al menos uno o no?» se resuelve con `EXISTS` y `NOT EXISTS`, empezando por la lista completa, no por la tabla de sucesos.

## Con cualquier otro dato

Cada vez que en los datos solo están anotados los sucesos y la pregunta es sobre cada intervalo (un día, una hora, un mes), nos preguntamos:

1. **¿Qué significa una fila?** Si una fila es un caso y la pregunta es sobre intervalos, primero sumamos las filas por intervalos.
2. **¿Están en la tabla los intervalos tranquilos?** Si no, construimos un calendario, unimos con una unión por la izquierda y ponemos `coalesce(…, 0)`.
3. **¿La respuesta se construye en varios pasos?** Damos nombre a cada paso con `WITH` y hacemos la pregunta al último.

`generate_series` también construye series de números normales. Por ejemplo, los 12 meses del año:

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

- `extract(month FROM incident_date)::int`: el número del mes de la fecha, como número entero.
- `generate_series(1, 12) AS g(month)`: una serie de números del 1 al 12; `g` es el nombre de la serie, y `month`, el de su columna.

12 filas: 6, 4, 5, 5, 2, 1, 1, **0**, 4, 3, 13, 14. El agosto sin llamadas solo se ve gracias al calendario. Sin él, la respuesta tendría 11 filas, y sería fácil no darse cuenta del hueco.

## Guardamos la hoja

`⌘S` → botón derecho en la pestaña → **Rename File** → `05_01_steps.sql`.

## Trucos de programador

Un total se puede calcular solo con las filas que cumplen una condición, con la palabra `FILTER` («filtrar»). Así, en una sola nota salen a la vez varios recuentos distintos:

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

`335` días sin llamadas y `6` días con tres incidencias o más.

## Dato curioso

El día más duro de la serie, el 3 de noviembre de 2019, coincidió con la borrasca Amelie, la primera borrasca con nombre propio de la temporada 2019-2020 [2]. Se formó el 2 de noviembre sobre el Atlántico Norte por «ciclogénesis explosiva»: la presión en su centro bajó muy deprisa [2]. El 3 de noviembre, en Asturias estaba activo el aviso rojo por fenómenos costeros, y en el aeropuerto de Asturias una racha de viento llegó a 130 km/h [2]. En nuestra tabla no hay ni una palabra sobre el tiempo, pero este día ha aparecido con una sola nota con `WITH`.

## Errores posibles

**La media «por día» ha salido demasiado pequeña, cerca de uno.** Se ha calculado por filas, no por días. Primero sumamos las filas por días y después sacamos la media de los totales.

**La media «por día» ha salido demasiado grande.** Se ha calculado solo con los días con llamadas. Hacen falta un calendario, una unión por la izquierda y `coalesce(…, 0)`.

**`syntax error at end of input`, código `42601`.** Dentro de la nota ha quedado una línea en blanco, y DBeaver ha enviado al servidor solo el principio. Quitamos las líneas en blanco de dentro de la nota.

**`more than one row returned by a subquery used as an expression`, código `21000`.** La subconsulta que va después de `=` ha devuelto varias filas, y se esperaba un solo número. Dentro tiene que haber una función de agregado (`max`, `sum`) sin `GROUP BY`.

**`subquery in FROM must have an alias`.** Así responden las versiones antiguas de PostgreSQL y otras bases de datos si la subconsulta no tiene nombre. Añadimos `AS nombre`.

**DBeaver no muestra todas las filas.** Carga las 200 primeras. Cuántas filas hay en total lo contamos con `count(*)`.

## Lo que hemos entendido

Una fila de la tabla no siempre es aquello por lo que preguntamos. Lo vimos con una semana real de Lena: 8 filas, 8 incidencias, pero dos días, con 2 y con 6 incidencias, y cinco días tranquilos que no están en la tabla en absoluto.

- Si la pregunta es sobre días y las filas son casos, primero hace falta una tabla intermedia con los totales por días, y después una pregunta a ella.
- Una subconsulta pone la tabla intermedia dentro de la nota, y `WITH` le da un nombre, y la nota se lee de arriba abajo.
- Si en los datos no están los intervalos tranquilos, los crea `generate_series`. Junto con una unión por la izquierda y `coalesce(…, 0)`, da la media por cada día, no solo por los días con sucesos.
- `EXISTS` y `NOT EXISTS` responden a la pregunta «¿hay al menos una fila o no?». Se empieza por la lista completa, porque lo que no está no se ve en la tabla de sucesos.

Así, paso a paso, construiremos también la ficha del vano: cada paso, una tabla intermedia con su propio nombre.

## Tres preguntas

**1. ¿Por qué la media por día no se puede sacar como `avg(incidents)` sobre la tabla?**

:::{dropdown} Respuesta

Una fila no es un día, sino un caso: un día, una localidad y un tipo juntos. Lena tuvo en la semana del 8 al 14 de diciembre de 2025 8 filas de una incidencia cada una, pero el 8 de diciembre hubo 2 incidencias, y el 9, 6. Primero se suman las filas por días, y después se saca la media de los totales de los días.
:::

**2. ¿En qué se diferencian el 1,93 y el 0,16 de Lena en 2025?**

:::{dropdown} Respuesta

1,93 es la media de solo los 30 días con llamadas. 0,16 es la de los 365 días: el calendario da cada día, y los días sin llamadas reciben un cero.
:::

**3. ¿Por qué un municipio sin llamadas no se encuentra repartiendo las llamadas en montones?**

:::{dropdown} Respuesta

No tiene ni una fila de llamadas, y los montones se forman con filas, así que simplemente no aparece en la respuesta. Hay que empezar por la lista completa de municipios y comprobar para cada uno, con `NOT EXISTS`, si tiene al menos una llamada.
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
:::

Los tres últimos ejercicios son sobre lo que ya hemos visto.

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
3. Ficha de los datos del libro, `data/README.md` — https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md (consultado el 20.12.2026). «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» Todos los números de la lección se han obtenido con consultas a la base de datos.
