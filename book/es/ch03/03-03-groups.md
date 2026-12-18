---
title: "Lección 3.3. Resúmenes por grupos"
---

Una tabla de la base de datos puede guardar miles o millones de filas, pero una persona necesita una respuesta corta: cuántos hay, cuántos en total, cuántos de media, y todo eso para cada categoría por separado. Para eso SQL tiene las funciones de agregado, que resumen muchas filas en un solo número, y `GROUP BY`, que primero reparte las filas en grupos y después resume cada grupo. En esta lección veremos cómo funciona, en qué orden ejecuta el servidor una nota así y dónde están las trampas, y después responderemos a dos preguntas sobre nuestros datos: en qué época del año hay más llamadas y qué días fueron los más duros.

## Lo que ya sabemos

**Lo que ya tenemos.** Nuestra tabla limpia `calls_112`: 32 847 filas y 35 461 incidencias, con una fecha de verdad y `NULL` en las localidades vacías. Sabemos seleccionar filas con cualquier condición (`=`, `AND`, `OR`, `IN`, `BETWEEN`, `LIKE`, `IS NULL`) y calcular en la nota para cada fila: el año y el mes con `extract`, un rótulo con `CASE` y una marca con `coalesce`. Para toda la tabla o para las filas seleccionadas sabemos obtener un número: `count(*)` cuenta filas, `sum(incidents)` suma incidencias, y `min` y `max` dan el valor más temprano y el más tardío.

**Lo que aún no podemos hacer.** Obtener a la vez un resumen para cada categoría. Para saber cuántas filas tiene cada uno de los cinco tipos de incidencia tendríamos que escribir cinco notas con un `WHERE` distinto, y para cada mes, doce.

**Lo que haremos hoy.** Aprenderemos a repartir las filas en grupos con una sola nota y a calcular un resumen para cada uno.

## Qué vamos a aprender

El problema que resuelve esta lección aparece en cualquier trabajo con datos:

| Datos | Pregunta |
|---|---|
| ventas de una tienda | ¿cuánto se ha vendido de cada producto en el mes? |
| pacientes de un hospital | ¿cuántos pacientes hay en cada servicio y cuál es la estancia media? |
| sensores de un puente | ¿cuál es la lectura media y la máxima de cada sensor en el día? |
| llamadas al 112 | ¿cuántas llamadas hay de cada tipo, en cada mes, en cada día? |

En todos los casos la pregunta tiene la misma forma: **reparte las filas según algún criterio y calcula un resumen de cada montón**. En SQL esto se resuelve con una sola técnica, y después de la lección sabremos:

- resumir muchas filas en un número con las funciones de agregado `count`, `sum`, `avg`, `min` y `max`;
- contar no todas las filas, sino los valores distintos: `count(DISTINCT …)`;
- repartir las filas en grupos con `GROUP BY`, por una columna o por un valor calculado;
- seleccionar grupos por sus resúmenes con `HAVING` y entender en qué se diferencia de `WHERE`;
- conocer el orden en que el servidor ejecuta una nota así y no caer en las trampas: una columna sin resumir, un resumen en `WHERE`, la división entera y `NULL` en los resúmenes.

## Primero sin ordenador: resumen y grupo

Imaginemos una tabla pequeña de seis filas. Digamos que es el registro de llamadas de dos días:

| `incident_date` | `incident_type` | `incidents` |
|---|---|---|
| 2018-10-27 | Caída de árbol | 1 |
| 2018-10-27 | Caída de árbol | 2 |
| 2018-10-27 | Falta de suministro eléctrico | 1 |
| 2018-10-28 | Caída de árbol | 3 |
| 2018-10-28 | Falta de suministro eléctrico | 1 |
| 2018-10-28 | Falta de suministro eléctrico | 1 |

**Resumen de toda la tabla.** Si preguntamos «¿cuántas filas hay?», la respuesta es 6. «¿Cuántas incidencias hay en total?»: 1 + 2 + 1 + 3 + 1 + 1 = 9. Seis filas se han resumido en un solo número. Una función que hace esto se llama **función de agregado** (en inglés, *aggregate function*).

En esto se diferencian de las funciones que trabajan con una fila: `lower` (pasa las letras a minúscula) o `extract` (saca el mes de una fecha) toman un valor de una fila y devuelven un valor para esa misma fila. Entran tantas filas como salen. Una función de agregado toma los valores de **muchas filas** y devuelve **uno**.

| Funciones de fila | Funciones de agregado |
|---|---|
| una fila → un valor | muchas filas → un valor |
| `lower`, `extract`, `coalesce`, `round` | `count`, `sum`, `avg`, `min`, `max` |
| en la respuesta, las mismas filas | en la respuesta, una fila por montón |

**Resumen por grupos.** Ahora preguntamos: «¿cuántas incidencias hay de cada tipo?». Repartimos las filas en dos montones, como fichas de campo sobre la mesa:

| Montón | Filas | `count` | `sum(incidents)` |
|---|---|---|---|
| Caída de árbol | 1.ª, 2.ª, 4.ª | 3 | 1 + 2 + 3 = 6 |
| Falta de suministro eléctrico | 3.ª, 5.ª, 6.ª | 3 | 1 + 1 + 1 = 3 |

Eso es lo que hace `GROUP BY`: **reparte las filas en montones según un mismo valor, y después las funciones de agregado calculan cada montón por separado**. En la respuesta hay una fila por cada montón [1].

Se puede repartir según otro criterio, y entonces salen otros montones. Por fecha habrá dos montones, el del 27 y el del 28, de tres filas cada uno, con sumas de 4 y 5. Las mismas seis filas, otra pregunta, otros montones. Elegir el criterio es elegir la pregunta.

## Las funciones de agregado

| Función | Qué calcula | En la tabla pequeña |
|---|---|---|
| `count(*)` | todas las filas | 6 |
| `count(columna)` | las filas en las que la columna tiene valor (no `NULL`) | 6 |
| `count(DISTINCT columna)` | cuántos valores **distintos** hay; `NULL` no cuenta | `count(DISTINCT incident_type)` = 2 |
| `sum(columna)` | la suma de los valores | `sum(incidents)` = 9 |
| `avg(columna)` | la media: la suma dividida entre el número de valores | `avg(incidents)` = 9 / 6 = `1.5` |
| `min(columna)`, `max(columna)` | el valor más pequeño y el más grande | `max(incidents)` = 3 |

Dos propiedades que conviene recordar en cualquier base de datos:

- **Las funciones de agregado se saltan los `NULL`** [2]. `count(*)` cuenta filas, y `count(columna)`, solo las filas con valor. `avg` divide la suma entre el número de valores, no entre el número de filas: si en dos filas de seis no hay valor, la media se calcula con cuatro. `NULL` significa «desconocido», y el servidor no pone un cero en su lugar.
- **Si no hay ninguna fila, `count` da 0, y `sum`, `avg`, `min` y `max` dan `NULL`** [3]. La suma de «nada» no es cero, sino «desconocido». Si hace falta un cero, se pone con la función `coalesce` (devuelve el primer valor conocido de una lista): `coalesce(sum(incidents), 0)`.

## Cómo se escribe `GROUP BY`

```sql
SELECT grouping_key,
       aggregate_function(…) AS name
FROM table_name
GROUP BY grouping_key;
```

En lugar de grouping_key se escribe el criterio de reparto; en lugar de aggregate_function, la función de agregado; en lugar de table_name, la tabla. La regla principal: **cuando la nota tiene `GROUP BY`, en `SELECT` solo se puede escribir el criterio con el que repartimos y funciones de agregado** [1]. Por qué, se ve en la tabla pequeña. En el montón «Caída de árbol» hay tres filas, con las fechas 27, 27 y 28. Si pedimos `SELECT incident_type, incident_date … GROUP BY incident_type`, el servidor no sabe cuál de las tres fechas mostrar en una sola fila de la respuesta, y se niega:

```text
ERROR: column "calls_112.incident_date" must appear in the GROUP BY clause or be used in an aggregate function
```

El mensaje sugiere dos salidas: repartir también por esa columna (añadirla a `GROUP BY`) o resumirla con una función de agregado, por ejemplo `max(incident_date)` (la última fecha del montón).

Se puede repartir no solo por una columna, sino también **por un valor calculado**: por el mes de una fecha o por un rótulo de `CASE` (la elección según condiciones: «cuando se cumpla la condición, escribe esto; si no, aquello») [1].

## Con nuestros datos: montones por tipo

Ahora hacemos lo mismo con la tabla `calls_112`: 32 847 filas de llamadas al 112 Asturias. En **Connections** seleccionamos **pajares** y después **SQL ▾ → New SQL script**. Todas las notas de la lección las escribimos en esta hoja.

La pregunta: ¿cuántas filas e incidencias corresponden a cada tipo de incidencia?

```sql
SELECT incident_type,
       count(*) AS n_rows,
       sum(incidents) AS n_incidents
FROM calls_112
GROUP BY incident_type
ORDER BY n_incidents DESC;
```

El servidor reparte las 32 847 filas en montones según el valor de `incident_type`. Habrá tantos montones como tipos distintos. En cada uno cuenta las filas y suma las incidencias. `ORDER BY n_incidents DESC` coloca los montones de la suma mayor a la menor. Se puede ordenar directamente por el nombre `n_incidents`, que le hemos dado al resumen con `AS`.

**Predicción.** Hacemos una estimación antes de ejecutar. La respuesta tendrá tantas filas como tipos de incidencia distintos haya en la tabla. Y en cada fila, `n_incidents` no será menor que `n_rows`: la regla `CHECK (incidents > 0)`, que pusimos al crear la tabla, exige al menos una incidencia en cada fila. `⌘↩`:

![Fig. 1. La nota con GROUP BY (1); cinco montones, uno por tipo (2); la respuesta tiene 5 filas (3).](../../images/ch03/03-03-01-group-by-type.png)

**Cinco filas**: en la tabla hay cinco tipos de incidencia distintos. En cada fila, `n_incidents` es mayor o igual que `n_rows`, como esperábamos.

Una comprobación que no cuesta nada: los dos tipos sobre líneas eléctricas, `Caída de tendido eléctrico o poste` y `Árbol o rama sobre tendido eléctrico`, son las filas 3 y 5, con 4398 y 490 filas. Antes los contamos juntos con `OR` (la condición «o») y obtuvimos 4888. La misma suma por otro camino.

También hay que decir con honestidad qué dicen los números: la mayoría de las llamadas son por árboles en la carretera. Son llamadas, no daños. Un árbol en la carretera se ve enseguida y alguien llama; un árbol sobre los conductores en mitad del monte puede que no lo vea nadie.

## Montones por un valor calculado: el mes

La pregunta: ¿en qué meses hay más llamadas? El mes lo sacamos de la fecha con la función `extract(month FROM incident_date)`, que devuelve el número del mes, de 1 a 12. Y repartimos según él:

```sql
SELECT extract(month FROM incident_date) AS month,
       count(*) AS n_rows,
       sum(incidents) AS n_incidents
FROM calls_112
GROUP BY extract(month FROM incident_date)
ORDER BY month;
```

En cada fila, el servidor calcula primero el mes: de `2018-10-28` sale 10. Después reparte. En el montón «10» entran los octubres de todos los años a la vez: 2017, 2018, 2025.

En `GROUP BY` hemos repetido la expresión entera. PostgreSQL permite escribirlo más corto, con el nombre de `AS`: `GROUP BY month` [4]. Pero la norma SQL estricta no exige esto a otras bases de datos, y la forma completa funciona en todas y muestra enseguida por qué repartimos.

![Fig. 2. El reparto por mes (1); 12 montones en orden de calendario (2).](../../images/ch03/03-03-02-group-by-month.png)

**12 filas**, y los meses van en orden: aquí el mes es un número, así que el orden es el del calendario. Los montones más grandes son noviembre (4157 filas) y febrero (4057), y el más pequeño, abril (1471). Octubre, noviembre, diciembre, enero y febrero son claramente mayores que los meses de verano.

Aquí va también una salvedad científica. Los datos van del 15 de junio de 2012 al 19 de noviembre de 2026, así que de los meses de junio a noviembre la tabla tiene un año más que de los de diciembre a mayo, y el primer junio (los datos empiezan el día 15) y el último noviembre están incompletos. La diferencia es un año de quince. Noviembre casi triplica a abril, y esa diferencia no se explica con un año. Pero, al comparar grupos, siempre nos preguntamos: **¿están construidos de la misma manera?**

## Montones por rótulo y `count(DISTINCT …)`

Dividimos el año en dos partes: los meses de noviembre a marzo y todos los demás. El rótulo lo pone la elección `CASE`, y repartimos según ese rótulo. De paso, contamos cuántos meses distintos han caído en cada montón:

```sql
SELECT CASE
           WHEN extract(month FROM incident_date) IN (11, 12, 1, 2, 3) THEN 'Nov-Mar'
           ELSE 'Apr-Oct'
       END AS season,
       count(DISTINCT extract(month FROM incident_date)) AS n_months,
       count(*) AS n_rows,
       sum(incidents) AS n_incidents
FROM calls_112
GROUP BY CASE
             WHEN extract(month FROM incident_date) IN (11, 12, 1, 2, 3) THEN 'Nov-Mar'
             ELSE 'Apr-Oct'
         END
ORDER BY season;
```

`count(DISTINCT …)` no cuenta filas, sino valores distintos [2]. En el montón `Nov-Mar` hay miles de filas, pero entre ellas hay exactamente tantos meses distintos como los que pusimos en la regla.

![Fig. 3. El reparto por el rótulo de CASE (1); dos montones (2).](../../images/ch03/03-03-03-season.png)

**Dos filas.** `Apr-Oct` tiene 7 meses y 15 033 filas, y `Nov-Mar`, 5 meses y 17 814 filas. Menos meses y más filas.

Pero comparar directamente montones de distinto tamaño no es justo: es como comparar la cosecha de un campo de 5 hectáreas con la de uno de 7. Lo justo es comparar la cosecha por hectárea, es decir, las filas **por mes**. Para eso hay que dividir, y la división en SQL tiene una trampa.

## El servidor como calculadora y la división entera

Una nota puede funcionar también sin tabla, como una simple calculadora:

```sql
SELECT 15033 + 17814 AS total,
       7 / 2 AS seven_halves,
       7.0 / 2 AS seven_halves_exact;
```

- `15033 + 17814`: comprobamos que los dos montones juntos dan la tabla entera. Suma el servidor, no nosotros.
- `7 / 2` y `7.0 / 2` son la misma división. En el primer caso los dos números son enteros; en el segundo, uno tiene parte decimal. En SQL, la parte decimal se separa con un punto.

![Fig. 4. La nota calculadora (1) y la respuesta: 32 847, 3 y 3.5 (2).](../../images/ch03/03-03-04-calculator.png)

`15033 + 17814` = 32 847: los montones juntos dan la tabla entera, ninguna fila se ha perdido ni se ha contado dos veces.

En cambio, `7 / 2` ha dado **3**. Cuando los dos números son enteros, el servidor hace la **división entera**: la parte decimal se descarta, no se redondea [5]. No hay error ni aviso. `7.0 / 2` ha dado `3.5`: uno de los números es decimal, y la división es exacta. (El servidor devuelve `3.5` con una larga cola de ceros; DBeaver los quita al mostrarlo).

`count` siempre devuelve un número entero. Por lo tanto, `count(*) / count(…)` también es una división entera. Calculamos las filas por mes y vemos qué sale:

```sql
SELECT CASE
           WHEN extract(month FROM incident_date) IN (11, 12, 1, 2, 3) THEN 'Nov-Mar'
           ELSE 'Apr-Oct'
       END AS season,
       count(DISTINCT extract(month FROM incident_date)) AS n_months,
       count(*) AS n_rows,
       count(*) / count(DISTINCT extract(month FROM incident_date)) AS rows_per_month
FROM calls_112
GROUP BY CASE
             WHEN extract(month FROM incident_date) IN (11, 12, 1, 2, 3) THEN 'Nov-Mar'
             ELSE 'Apr-Oct'
         END
ORDER BY season;
```

Aquí una función de agregado se divide entre otra. En cada montón, el servidor toma su número de filas y lo divide entre su número de meses.

![Fig. 5. La división de resúmenes (1): filas por mes (2).](../../images/ch03/03-03-05-rows-per-month.png)

`Apr-Oct`: 2147 filas por mes; `Nov-Mar`: **3562**. Ahora la comparación es justa: en un mes de noviembre a marzo hay claramente más llamadas.

Los dos números se han dividido de forma entera, y la parte decimal se ha descartado. Para comparar los dos montones, esta pérdida (menos de una fila por mes) no cambia nada. Pero en otro problema, por ejemplo al calcular un porcentaje, la división entera puede dar 0 donde debería dar `0.4`. Por eso, cuando dividimos números enteros, siempre convertimos uno de ellos en decimal: lo multiplicamos por `1.0`.

## Un montón por día y `LIMIT`

¿Qué días fueron los más duros? Repartimos por fecha: cada día con al menos una llamada se convierte en un montón.

```sql
SELECT incident_date,
       count(*) AS n_rows,
       sum(incidents) AS n_incidents,
       count(DISTINCT municipality) AS n_municipalities
FROM calls_112
GROUP BY incident_date
ORDER BY n_rows DESC
LIMIT 5;
```

- `count(DISTINCT municipality)`: cuántos municipios distintos llamaron ese día, es decir, qué extensión cubrió el temporal.
- `ORDER BY n_rows DESC` y `LIMIT 5` (tomar solo las cinco primeras filas de la respuesta) dejan los cinco montones más grandes.

`LIMIT` actúa después del reparto y de la ordenación, así que corta cinco **días**, no cinco filas de la tabla. El orden de ejecución lo veremos más abajo; aquí lo decide todo.

![Fig. 6. Un montón por día (1); los cinco más grandes (2).](../../images/ch03/03-03-06-hardest-days.png)

En primer lugar está el **3 de noviembre de 2019: 306 filas, 423 incidencias, 48 municipios**. En segundo, el **28 de octubre de 2018: 227 filas, 259 incidencias, 39 municipios**, el día de la nevada con el que empieza este libro. Los cinco días cayeron en octubre, noviembre y diciembre.

Miremos también `n_incidents`. El 4 de noviembre de 2023 tiene 275 incidencias, más que las 259 del 28 de octubre de 2018, pero por filas está más abajo. Qué día es «más duro» depende de la medida: filas (cuántos lugares y tipos distintos) o incidencias (cuántos casos en total). Nosotros hemos ordenado por filas. La medida es parte de la respuesta, y en un informe siempre se dice cuál es.

## Seleccionar montones: `HAVING`

Cinco días son solo la punta. ¿Cuántos días hubo en total con 150 filas o más? Dan ganas de escribir `WHERE count(*) >= 150`, pero el servidor se niega:

```text
ERROR: aggregate functions are not allowed in WHERE
```

La causa está en el orden en que el servidor ejecuta la nota [6]:

| Paso | Parte de la nota | Qué ocurre |
|---|---|---|
| 1 | `FROM` | se toman las filas de la tabla |
| 2 | `WHERE` | se seleccionan **filas**, de una en una; todavía no hay montones |
| 3 | `GROUP BY` | las filas se reparten en montones y se calculan los resúmenes |
| 4 | `HAVING` | se seleccionan **montones** por sus resúmenes |
| 5 | `SELECT` | se montan las columnas de la respuesta |
| 6 | `ORDER BY` | se ordena la respuesta |
| 7 | `LIMIT` | se corta el principio de la respuesta |

Nosotros escribimos en un orden, y el servidor ejecuta en otro. En el momento de `WHERE`, el servidor mira una sola fila y no tiene sobre qué calcular `count(*)`. La condición sobre el resumen de un montón se escribe en **`HAVING`**, después de `GROUP BY` [6]:

```sql
SELECT incident_date,
       count(*) AS n_rows
FROM calls_112
GROUP BY incident_date
HAVING count(*) >= 150
ORDER BY incident_date;
```

| | Qué selecciona | Cuándo | Ejemplo |
|---|---|---|---|
| `WHERE` | filas | antes del reparto | `WHERE municipality = 'Lena'`: solo las filas de Lena |
| `HAVING` | montones | después del reparto y del cálculo | `HAVING count(*) >= 150`: solo los días grandes |

En una misma nota se pueden escribir los dos: primero `WHERE` selecciona las filas, después con ellas se forman los montones y después `HAVING` selecciona los montones.

![Fig. 7. La selección de montones con HAVING (1); 11 días en orden de fecha (2).](../../images/ch03/03-03-07-having.png)

**11 días** con 150 filas o más. Los cinco días de la respuesta anterior están aquí: tienen más de 150 filas. Los meses, en orden: diciembre, febrero, octubre, noviembre, diciembre, diciembre, enero, noviembre, noviembre, noviembre, febrero. **Los 11 días caen en los meses de octubre a febrero**, y están repartidos entre años distintos, de 2013 a 2026. No es un año desafortunado, sino algo que se repite cada otoño e invierno.

## Toda la tabla, un solo montón

Si no escribimos `GROUP BY`, el servidor trata toda la tabla como un solo montón, y la respuesta tiene una fila:

```sql
SELECT count(DISTINCT incident_date) AS n_days,
       count(*) AS n_rows,
       round(count(*) * 1.0 / count(DISTINCT incident_date), 1) AS rows_per_day,
       round(avg(incidents), 2) AS avg_incidents_per_row
FROM calls_112;
```

- `count(DISTINCT incident_date)`: cuántos días distintos hay en la tabla.
- `count(*) * 1.0 / …`: filas por día; multiplicar por `1.0` hace que la división sea exacta, con parte decimal.
- `avg(incidents)`: el número medio de incidencias por fila. `avg` ya divide con parte decimal [2].
- `round(valor, 1)`: redondear a un decimal después del punto. A diferencia de la división entera, `round` redondea de verdad; si la cifra está justo en la mitad, redondea alejándose del cero [5].

**Predicción.** Del 15 de junio de 2012 al 19 de noviembre de 2026 han pasado 5271 días de calendario. ¿Coincidirá `n_days` con ese número?

![Fig. 8. Toda la tabla como un solo montón (1); una fila de respuesta (2).](../../images/ch03/03-03-08-avg.png)

**4515 días** con al menos una llamada, **`7.3` filas por día con llamadas** de media y **`1.08` incidencias por fila**. Una media siempre responde a la pregunta «qué por qué»: filas por día, incidencias por fila. «Una media de `7.3`» sin eso no significa nada.

La predicción no ha coincidido, y eso importa. `n_days` es 4515, no 5271: el servidor solo cuenta los días que están en la tabla, y un día sin ninguna llamada no entra en la tabla. Esos días son 756. Por eso `7.3` son filas **por día con llamadas**. Por día de calendario saldría menos: 32 847 filas entre 5271 días, `6.2`. Cómo añadir también los días vacíos a la respuesta lo veremos cuando aprendamos a construir un calendario con una consulta.

Y otra propiedad de la media: un valor grande la arrastra hacia arriba. El récord de 306 filas en un día está muy por encima de `7.3`, y días así hay pocos. Por eso la media no dice cómo era un día «normal». Para eso hay otra medida, la mediana: el valor que queda en el centro si se ordenan todos los días.

## Con cualquier otro dato

La técnica es la misma con cualquier dato. Supongamos que la base de datos de una tienda tiene la tabla `sales`, con las columnas `product`, `sale_date` y `amount`:

```sql
-- How much of each product was sold, and the average sale.
SELECT product,
       count(*) AS n_sales,
       sum(amount) AS total_amount,
       round(avg(amount), 2) AS avg_amount
FROM sales
GROUP BY product
ORDER BY total_amount DESC;

-- Products that sold on more than 20 different days in 2026.
SELECT product,
       count(DISTINCT sale_date) AS n_days
FROM sales
WHERE sale_date BETWEEN '2026-01-01' AND '2026-12-31'
GROUP BY product
HAVING count(DISTINCT sale_date) > 20;
```

La segunda nota lo reúne todo: `WHERE` selecciona las ventas de 2026, `GROUP BY` las reparte por producto, y `HAVING` deja solo los productos que se vendieron en más de 20 días distintos. Cambian la tabla y las columnas; el orden de trabajo es el mismo.

## Guardamos la hoja

Guardamos la hoja (`⌘S`) y le cambiamos el nombre: botón derecho en la pestaña de la hoja → **Rename File** → `03_03_groups.sql`.

![Fig. 9. La hoja guardada con el nombre 03_03_groups (1).](../../images/ch03/03-03-09-saved.png)

## Trucos de programador

Antes de escribir `GROUP BY`, decimos la pregunta en voz alta: «¿de cada *qué* quiero el resumen?». Lo que va detrás de «cada» es lo que va en `GROUP BY`. Todo lo demás en `SELECT` tiene que ser un resumen.

Los montones que comparamos tienen que estar construidos igual: el mismo número de meses, la misma duración del periodo, la misma superficie. Si no es así, dividimos entre el tamaño del montón y comparamos «por unidad».

Cada vez que dividimos, nos preguntamos: ¿los dos números son enteros? Si es así, multiplicamos uno por `1.0`.

La suma de los resúmenes de los montones tiene que dar el resumen de toda la tabla. Es la comprobación más barata de que ninguna fila se ha perdido ni se ha contado dos veces.

En un informe, la media y la suma siempre se nombran completas: «filas por día», «incidencias por fila», «por filas», «por incidencias».

## Dato curioso

En SQL, la suma de un conjunto vacío no es cero, sino `NULL`, y la documentación de PostgreSQL avisa de ello expresamente [3]. Si pedimos `sum(incidents)` con una condición que no cumple ninguna fila, la respuesta será `NULL`, y `count(*)` con la misma condición dará 0. Desde el punto de vista matemático, lo habitual sería un cero. Pero SQL razona así: solo tiene suma lo que existe. Si en un informe hace falta un cero, se pone de forma explícita: `coalesce(sum(incidents), 0)`.

## Errores posibles

**`column "…" must appear in the GROUP BY clause or be used in an aggregate function`, código `42803`.** En `SELECT` hay una columna que no está en `GROUP BY` ni está resumida con una función de agregado [7]. La añadimos a `GROUP BY` o la resumimos: `max(…)`, `count(…)`.

**`aggregate functions are not allowed in WHERE`, el mismo código `42803`.** La condición sobre un resumen (`count(*) >= 150`) está escrita en `WHERE`. La pasamos a `HAVING` [7].

**La división ha dado 0 o un número «demasiado redondo».** Los dos números son enteros, y el servidor ha hecho la división entera. Multiplicamos uno de ellos por `1.0`.

**La suma de los montones no es igual al resumen de la tabla.** Eso significa que la condición de `WHERE` ha descartado una parte de las filas o que los montones se solapan. Revisamos las condiciones.

**`sum` ha devuelto `[NULL]`, aunque esperábamos 0.** Ninguna fila cumple la condición. Ponemos el cero: `coalesce(sum(…), 0)`.

**El «día más duro» ha resultado ser el último día de los datos.** En `ORDER BY` está la fecha, no el resumen: `ORDER BY incident_date DESC` ordena los días en el tiempo, y el primero es el más tardío. El día más duro lo encuentra la ordenación por el resumen: `ORDER BY sum(incidents) DESC`.

## Lo que hemos entendido

Las funciones de agregado (`count`, `sum`, `avg`, `min`, `max`) resumen muchas filas en un valor y se saltan los `NULL`. `count(*)` cuenta filas; `count(columna)`, las filas con valor, y `count(DISTINCT columna)`, los valores distintos. `GROUP BY` reparte las filas en montones por una columna o por un valor calculado, y los resúmenes se calculan en cada montón; entonces, en `SELECT` solo se puede escribir el criterio del reparto y resúmenes. Sin `GROUP BY`, toda la tabla es un solo montón. El servidor ejecuta la nota en el orden `FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT`, así que `WHERE` selecciona filas antes del reparto, y `HAVING` selecciona montones después. Un número entero dividido entre otro entero da un entero sin la parte decimal; multiplicar por `1.0` hace la división exacta, y `round` redondea. Con nuestros datos: en un mes de noviembre a marzo hay 3562 filas, y en uno de abril a octubre, 2147, y los 11 días con 150 filas o más cayeron en los meses de octubre a febrero. El mismo método, repartir en montones y sacar un resumen de cada uno, responde a preguntas sobre cualquier dato: ventas, pacientes, sensores.

## Tres preguntas

**1. ¿En qué se diferencian `count(*)`, `count(locality)` y `count(DISTINCT locality)`?**

:::{dropdown} Respuesta

`count(*)` cuenta todas las filas. `count(locality)`, solo las filas en las que la localidad está anotada, es decir, no es `NULL`. `count(DISTINCT locality)`, cuántas localidades distintas hay, sin repeticiones y sin `NULL`.
:::

**2. ¿Por qué la condición `count(*) >= 150` no se puede escribir en `WHERE`?**

:::{dropdown} Respuesta

`WHERE` se ejecuta antes que `GROUP BY` y mira una sola fila; todavía no hay montones, y no hay nada que contar. La condición sobre el resumen de un montón se escribe en `HAVING`, que se ejecuta después del reparto.
:::

**3. ¿Por qué `7 / 2` da 3, y `7.0 / 2` da `3.5`?**

:::{dropdown} Respuesta

Cuando los dos números son enteros, el servidor hace la división entera y descarta la parte decimal. Si uno de los números es decimal, la división se hace con parte decimal.
:::

## Calentamiento

Los cinco primeros ejercicios recorren los pasos de la lección en orden con otro municipio: Aller.

**4. ¿Cuántas filas de Aller tiene cada tipo de incidencia? ¿Qué tipo es el más frecuente?**

:::{dropdown} Respuesta

```sql
SELECT incident_type, count(*) AS n_rows
FROM calls_112
WHERE municipality = 'Aller'
GROUP BY incident_type
ORDER BY n_rows DESC;
```

Cinco montones; el que más filas tiene es «Árbol o rama sobre vía o vehículo», con 137. `WHERE` deja las filas de Aller antes del reparto, y `GROUP BY` las reparte por tipo.
:::

**5. ¿En qué mes tiene Aller más filas?**

:::{dropdown} Respuesta

```sql
SELECT extract(month FROM incident_date) AS month, count(*) AS n_rows
FROM calls_112
WHERE municipality = 'Aller'
GROUP BY extract(month FROM incident_date)
ORDER BY n_rows DESC;
```

En octubre: 49 filas, y después diciembre (42) y febrero (33). Aquí los montones se hacen por un valor calculado, el número del mes.
:::

**6. ¿Cuáles son los tres días más duros de Aller por suma de incidencias?**

:::{dropdown} Respuesta

```sql
SELECT incident_date, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Aller'
GROUP BY incident_date
ORDER BY n_incidents DESC
LIMIT 3;
```

El 2018-10-28, con 14 incidencias; el 2018-02-05, con 9, y el 2019-12-17, con 7. Ordenamos por el resumen, no por la fecha.
:::

**7. ¿Cuántos días tiene Aller con 5 incidencias o más?**

:::{dropdown} Respuesta

```sql
SELECT incident_date, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Aller'
GROUP BY incident_date
HAVING sum(incidents) >= 5;
```

5 días. La condición sobre el resumen de un montón va en `HAVING`: `WHERE` actúa antes del reparto y todavía no conoce los resúmenes.
:::

**8. Toda la tabla de Aller como un solo montón: ¿cuántos días con llamadas hay, cuántas filas hay de media por día con llamadas y cuántas incidencias por fila?**

:::{dropdown} Respuesta

```sql
SELECT count(DISTINCT incident_date) AS n_days,
       round(count(*) * 1.0 / count(DISTINCT incident_date), 1) AS rows_per_day,
       round(sum(incidents) * 1.0 / count(*), 2) AS incidents_per_row
FROM calls_112
WHERE municipality = 'Aller';
```

197 días con llamadas, `1.5` filas por día con llamadas y `1.04` incidencias por fila. `* 1.0` hace que la división sea exacta y no entera. La media la nombramos entera: «filas por día con llamadas».

Los tres últimos ejercicios son sobre lo que hemos visto antes y que nos servirá en cada trabajo futuro.
:::

**9. ¿Cómo sacamos de una fecha el año como número?**

:::{dropdown} Respuesta

`extract(year FROM incident_date)`: para la fecha 2018-10-28 devuelve 2018. Con este número se puede calcular y comparar.
:::

**10. En el rótulo `municipality || ' / ' || locality`, algunas filas salen vacías. ¿Por qué, y cómo se arregla?**

:::{dropdown} Respuesta

En esas filas `locality` es `NULL`, y si una parte es desconocida, todo el resultado es desconocido. El valor vacío lo sustituimos por una marca: `municipality || ' / ' || coalesce(locality, '(not recorded)')`.
:::

**11. ¿Cómo se escribe más corto `municipality = 'Lena' OR municipality = 'Mieres' OR municipality = 'Aller'`?**

:::{dropdown} Respuesta

`municipality IN ('Lena', 'Mieres', 'Aller')`.
:::

## Fuentes

1. PostgreSQL 18 Documentation, 7.2.3. The `GROUP BY` and `HAVING` Clauses: `GROUP BY` junta las filas con los mismos valores en una fila de grupo; las columnas que no están en `GROUP BY` solo se pueden usar dentro de funciones de agregado; agrupación por expresiones — https://www.postgresql.org/docs/18/queries-table-expressions.html (consultado el 16.12.2026).
2. PostgreSQL 18 Documentation, 4.2.7. Aggregate Expressions: la mayoría de las funciones de agregado se saltan los `NULL`; `count(*)`, `count(f1)` y `count(distinct f1)` — https://www.postgresql.org/docs/18/sql-expressions.html (consultado el 16.12.2026).
3. PostgreSQL 18 Documentation, 9.21. Aggregate Functions: `avg`, `count`, `sum`, `min`, `max`; salvo `count`, las funciones de agregado dan `NULL` si no hay filas; la `sum` de un conjunto vacío es `NULL`, no cero — https://www.postgresql.org/docs/18/functions-aggregate.html (consultado el 16.12.2026).
4. PostgreSQL 18 Documentation, SELECT: en `GROUP BY` se puede hacer referencia a las columnas de la respuesta por su nombre — https://www.postgresql.org/docs/18/sql-select.html (consultado el 16.12.2026).
5. PostgreSQL 18 Documentation, 9.3. Mathematical Functions and Operators: `/` con números enteros descarta la parte decimal; `round(v, s)` redondea a `s` decimales, y la mitad, alejándose del cero — https://www.postgresql.org/docs/18/functions-math.html (consultado el 16.12.2026).
6. PostgreSQL 18 Documentation, SELECT, Description: orden de ejecución: `FROM`, `WHERE`, `GROUP BY` y `HAVING`, salida de `SELECT`, `ORDER BY`, `LIMIT`; `WHERE` selecciona filas antes de `GROUP BY`, y `HAVING`, grupos después — https://www.postgresql.org/docs/18/sql-select.html (consultado el 16.12.2026).
7. PostgreSQL 18 Documentation, Appendix A. PostgreSQL Error Codes: `42803` grouping_error — https://www.postgresql.org/docs/18/errcodes-appendix.html (consultado el 16.12.2026).
8. Ficha de los datos del libro, `data/README.md` — https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md. Datos: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» Todos los números de la lección sobre los datos del 112 son respuestas a consultas a la tabla `calls_112` el 16.12.2026.
