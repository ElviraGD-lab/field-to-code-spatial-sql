---
title: "Lección 5.3. Respuestas guardadas y velocidad"
---

El mismo paso intermedio, los totales por días, lo hemos escrito ya decenas de veces. Hoy lo guardaremos en la base de datos con un nombre, para que cualquier nota pueda usarlo. Después preguntaremos al servidor cuánto trabajo cuesta cada respuesta, y aprenderemos a hacer que encuentre las filas que necesita sin recorrer toda la tabla.

## Lo que ya sabemos

**Dónde estamos en el libro.** Esta es la última lección de la primera parte. Estamos construyendo la base de datos del proyecto Pajares, en la que cada vano de la línea tendrá su ficha: cuántas llamadas hubo cerca en los días de temporal, qué bosque hay alrededor, cómo es el relieve. La ficha se construye con muchos pasos, y se consultará muchas veces: nosotros mismos, QGIS, un informe, un compañero. Así que los pasos hay que guardarlos en la base de datos con nombres claros, y no volver a escribirlos en cada nota. Y en la segunda parte llegarán a la base de datos los mapas: miles de zonas de bosque, cientos de miles de puntos. Allí ya importa si el servidor recorre toda la tabla o encuentra enseguida lo que busca. Hoy aprendemos las dos cosas con tablas conocidas, mientras son pequeñas y todo se ve.

**Lo que ya tenemos.** La tabla de llamadas `calls_112`: una fila es un día, un municipio, una localidad y un tipo de incidencia juntos, y en la última columna, cuántas incidencias de ese tipo hubo. Sabemos sumar las filas por días y hacer una pregunta a los totales: para eso escribimos el paso intermedio después de la palabra `WITH`. Sabemos abrir una transacción (`BEGIN`), cambiar datos dentro de ella y deshacerlo todo (`ROLLBACK`). Y hemos puesto claves en las tablas: por ejemplo, la regla `UNIQUE`, que no deja escribir dos veces la misma fila de llamadas.

**Lo que aún no podemos hacer.** Guardar un paso de forma que lo usen todas las notas, y no solo una. Y saber cómo ejecuta el servidor una nota: si lee toda la tabla o encuentra enseguida las filas que necesita.

**Lo que haremos hoy y para qué.** Aprenderemos a guardar una nota con un nombre (una vista), a guardar una respuesta ya calculada (una vista materializada), a leer el plan de ejecución de una nota (`EXPLAIN ANALYZE`) y a poner un índice para buscar deprisa. Todo esto es la base de la velocidad y del orden en cualquier base de datos de trabajo, y siempre lo preguntan en las entrevistas de trabajo.

Las notas las ejecutamos en DBeaver, en una hoja nueva de la base de datos `pajares`: en **Connections** seleccionamos **pajares** y después **SQL ▾ → New SQL script**. Una nota es un bloque gris y una pulsación de `⌘↩` con el cursor dentro de ella. Entre una nota y otra dejamos una línea en blanco, y dentro de una nota no dejamos líneas en blanco. Esta lección crea en la base de datos tres objetos nuevos: una vista, una vista materializada y un índice. Se quedarán en la base de datos y nos harán falta más adelante. La lección no cambia los datos de las tablas: todo lo que cambiemos para comprobar algo se deshace en una transacción.

## 1. ¿Cómo dejar de escribir una y otra vez los mismos totales por días?

Recordemos el paso intermedio que hemos escrito en casi todas las notas sobre días:

```sql
WITH lena_days AS (
    SELECT incident_date, sum(incidents) AS day_total
    FROM calls_112
    WHERE municipality = 'Lena'
      AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
    GROUP BY incident_date
)
SELECT count(*), sum(day_total), round(avg(day_total), 2)
FROM lena_days;
```

`30`, `58`, `1.93`: en 2025, Lena tuvo 30 días con llamadas, 58 incidencias, y de media 1,93 incidencias en un día así.

El paso «suma las filas de un mismo día» es siempre el mismo. Solo cambian el municipio, los años y el nombre del paso: `lena_days`, `aller_days`, `days`.

**La primera idea:** no pasa nada, seguiremos copiando este trozo en cada nota nueva.

Mientras las notas son diez, se puede aguantar. Pero pensemos en lo que pasará en un trabajo de verdad. Las notas con este paso serán cientos: en informes, en la ficha del vano, en proyectos de QGIS. Un día la regla cambiará. Por ejemplo, decidiremos no contar el tipo «Falta de suministro eléctrico». Entonces habrá que encontrar y corregir cada copia. Si se nos olvida una, dos informes darán números distintos para el mismo día, y no entenderemos por qué. Una copia del código es una copia del error.

Necesitamos que el paso viva en la base de datos en un solo sitio, con un solo nombre, y que todas las notas lo tomen de allí. Para eso existe la **vista** (en inglés, *view*).

**En pocas palabras:** una vista es una nota guardada en la base de datos con un nombre; se le hacen preguntas como a una tabla.

Comparémoslo con la cocina. La receta de una tarta está escrita una sola vez en el cuaderno de recetas. Quien quiera una tarta abre el cuaderno y la hace siguiendo la receta. Si se corrige la receta, todas las tartas siguientes saldrán ya con la receta nueva. Una vista es la receta en el cuaderno de la base de datos.

Guardamos los totales por días de todos los municipios a la vez:

```sql
CREATE VIEW day_totals AS
SELECT incident_date, municipality, sum(incidents) AS day_total
FROM calls_112
GROUP BY incident_date, municipality;
```

- `CREATE VIEW day_totals AS`: «crea la vista `day_totals` con la nota de abajo».
- La nota de abajo son los totales de siempre, pero por la pareja «día + municipio»: una fila de la respuesta es un día de un municipio.

`Updated Rows 0`: la vista no añade filas, solo ha guardado la nota. En el árbol se ve así: en **Connections** desplegamos **pajares → Databases → pajares → Schemas → public**, seleccionamos **public** y pulsamos `F5`. Junto a la carpeta **Tables** hay una carpeta **Views**, y ahora en ella está `day_totals`.

Ahora le hacemos una pregunta a la vista, como a una tabla:

```sql
SELECT count(*), sum(day_total)
FROM day_totals;
```

`19460` y `35461`. Hay 19 460 filas: tantas parejas «día + municipio» con llamadas. Y la suma son 35 461 incidencias, exactamente tantas como en toda la tabla de llamadas. No se ha perdido nada ni se ha añadido nada.

Y la misma pregunta sobre Lena que al principio del apartado, pero ahora sin el paso largo:

```sql
SELECT count(*), sum(day_total), round(avg(day_total), 2)
FROM day_totals
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';
```

`30`, `58`, `1.93`, como con `WITH`. La nota es la mitad de larga y se lee como una pregunta normal a una tabla.

**Regla.** Un paso que necesitan muchas notas lo guardamos en la base de datos como vista (`CREATE VIEW`). Así está escrito una sola vez, y todas las notas calculan igual.

## 2. ¿La vista guarda datos?

A la vista le hacemos preguntas como a una tabla. Surge la duda: ¿quizá es una tabla, solo que creada con una nota?

**La primera idea:** `CREATE VIEW` ha hecho una copia de los totales, igual que `CREATE TABLE … AS` hacía una copia de las filas de Lena.

Lo comprobamos con un experimento. Si la vista es una copia, después de cambiar la tabla de llamadas seguirá igual. Si es una receta, mostrará el cambio enseguida. No queremos estropear los datos reales, así que abriremos una transacción y al final lo desharemos todo.

En DBeaver, la transacción se abre con la nota `BEGIN`. El campo **Auto** del panel de DBeaver no cambia por eso: la transacción la abrimos en el servidor, no con un botón.

```sql
BEGIN;
```

`Updated Rows 0`. La transacción está abierta.

Añadimos a las llamadas una fila inventada: 15 de agosto de 2025, Lena, CAMPOMANES, caída de árbol, 5 incidencias. En agosto de 2025, Lena no tuvo llamadas, así que será un día nuevo.

```sql
INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
VALUES ('2025-08-15', 'Lena', 'CAMPOMANES', 'Caída de árbol', 5);
```

`Updated Rows 1`.

Le hacemos a la vista la misma pregunta que antes:

```sql
SELECT count(*), sum(day_total)
FROM day_totals
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';
```

`31` y `63`. La vista ha visto enseguida el día nuevo y las cinco incidencias nuevas. Así que la primera idea era equivocada: no hay copia. Cada vez que preguntamos a `day_totals`, el servidor toma la nota guardada y la vuelve a ejecutar sobre la tabla `calls_112`, tal como está en ese momento.

Deshacemos la fila inventada:

```sql
ROLLBACK;
```

`Updated Rows 0`. Comprobamos que todo ha vuelto a su sitio:

```sql
SELECT count(*), sum(day_total)
FROM day_totals
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';
```

`30` y `58`, como antes.

**Regla.** Una vista no guarda datos, solo guarda la nota. Por eso la respuesta de una vista siempre está al día: se calcula de nuevo con cada pregunta.

## 3. ¿Cuánto trabajo cuesta la respuesta de una vista?

Si la vista se calcula de nuevo con cada pregunta, queremos saber cuánto trabajo hace el servidor para una respuesta. Las filas de la respuesta no lo dicen. Pero el servidor sabe contar cómo ha ejecutado una nota. Para eso, delante de la nota se escribe `EXPLAIN ANALYZE` (en inglés, *explain* significa «explica», y *analyze*, «analiza»).

**En pocas palabras:** `EXPLAIN ANALYZE` ejecuta la nota y, en lugar de su respuesta, muestra el plan: qué pasos ha dado el servidor, cuántas filas han pasado por cada paso y cuánto tiempo ha llevado.

Es como pedirle a un alumno no solo el resultado del problema, sino también el desarrollo: qué operaciones ha hecho y en qué orden.

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM day_totals
WHERE municipality = 'Lena';
```

La respuesta es una tabla con una sola columna, `QUERY PLAN`, con una fila por cada línea del plan. A nosotros nos ha salido así (en otro ordenador el tiempo será distinto, pero el número de filas será el mismo):

```text
HashAggregate  (cost=760.49..765.98 rows=549 width=21) (actual time=2.250..2.303 rows=371.00 loops=1)
  Group Key: calls_112.incident_date
  Batches: 1  Memory Usage: 73kB
  Buffers: shared hit=347
  ->  Seq Scan on calls_112  (cost=0.00..757.59 rows=581 width=17) (actual time=0.007..2.107 rows=584.00 loops=1)
        Filter: (municipality = 'Lena'::text)
        Rows Removed by Filter: 32263
        Buffers: shared hit=347
Planning Time: 0.063 ms
Execution Time: 2.347 ms
```

El plan se lee de abajo arriba: el servidor empieza por la línea más profunda, es decir, la que está más desplazada a la derecha, y pasa el resultado a la línea de encima. Lo vemos paso a paso.

| paso | línea del plan | qué hace el servidor | cuántas filas |
|---|---|---|---|
| 1 | `Seq Scan on calls_112` | lee la tabla de llamadas seguida, de la primera fila a la última | las ha leído todas y ha dejado 584 |
| 2 | `Filter` y `Rows Removed by Filter: 32263` | comprueba en cada fila la condición «el municipio es Lena» | ha descartado 32 263 filas |
| 3 | `HashAggregate` | suma las filas que quedan por días | 371 filas, 371 días |

Qué significan las demás palabras:

- **Seq Scan**: lectura secuencial (en inglés, *sequential scan*): el servidor recorre toda la tabla, fila a fila.
- **cost**: una estimación del trabajo en unidades propias del servidor, antes de ejecutar nada. Con ella el servidor elige qué camino tomar.
- **rows** en el primer paréntesis: cuántas filas *esperaba* el servidor; **rows** en el segundo paréntesis, después de `actual`, cuántas ha habido *de verdad*. Esperaba unas 580 y ha obtenido 584: el servidor ha acertado bastante.
- **Buffers: shared hit=347**: cuántas páginas de la tabla se han leído. El servidor guarda la tabla en páginas de 8 kilobytes; 347 páginas son toda nuestra tabla de llamadas.
- **Execution Time**: el tiempo de ejecución en milisegundos.

Lo principal que hemos visto: dentro del plan de la vista está `Seq Scan on calls_112`. Es otra prueba de lo que vimos en el apartado 2: la vista no guarda los totales, el servidor lee cada vez toda la tabla de llamadas y vuelve a sumar.

Dos milisegundos es poco, porque la tabla es pequeña. Pero imaginemos que la tabla es cien veces más grande y que cien personas al día abren la ficha del vano. Cada vez, el servidor hará el mismo trabajo pesado y obtendrá la misma respuesta.

**Regla.** Para saber cómo ejecuta el servidor una nota, escribimos delante `EXPLAIN (ANALYZE)` y leemos el plan de abajo arriba. Miramos sobre todo dos cosas: si el servidor lee toda la tabla (`Seq Scan`) y cuántas filas ha descartado (`Rows Removed by Filter`).

## 4. ¿Se puede guardar la propia respuesta?

Una vista es una receta: la tarta siempre está recién hecha, pero se hace cada vez desde el principio. A veces hace falta otra cosa: hacerla una vez y después sacar muchas veces la tarta ya hecha de la nevera. Para eso existe la **vista materializada** (en inglés, *materialized view*).

**En pocas palabras:** una vista materializada es una nota guardada junto con su respuesta; la respuesta está en la base de datos, como una tabla.

```sql
CREATE MATERIALIZED VIEW day_totals_saved AS
SELECT *
FROM day_totals;
```

- `CREATE MATERIALIZED VIEW day_totals_saved AS`: «crea la vista materializada `day_totals_saved`».
- La nota de abajo toma todo de la vista `day_totals`. El nombre `day_totals_saved` lo dice todo: son los totales por días guardados.

`Updated Rows 19460`: el servidor ha ejecutado la nota y ha escrito en la base de datos las 19 460 filas de la respuesta. En el árbol **Connections**, después de `F5`, aparecerá en la carpeta **Materialized Views**, junto a **Views**.

Veamos cómo queda ahora el plan de la misma pregunta sobre Lena:

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM day_totals_saved
WHERE municipality = 'Lena';
```

A nosotros:

```text
Seq Scan on day_totals_saved  (cost=0.00..308.80 rows=72 width=44) (actual time=0.012..1.155 rows=371.00 loops=1)
  Filter: (municipality = 'Lena'::text)
  Rows Removed by Filter: 19089
  Buffers: shared hit=128
Planning Time: 0.019 ms
Execution Time: 1.182 ms
```

La tabla de llamadas ya no aparece en el plan, y no hace falta sumar por días: el servidor lee los totales ya hechos, 128 páginas en lugar de 347. La respuesta es la misma: 371 días de Lena.

Pero una respuesta guardada tiene su precio. Repetimos el experimento del apartado 2, ahora con las dos vistas a la vez.

```sql
BEGIN;
```

`Updated Rows 0`.

```sql
INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
VALUES ('2025-08-15', 'Lena', 'CAMPOMANES', 'Caída de árbol', 5);
```

`Updated Rows 1`.

**Predicción.** La vista normal mostrará 31 días y 63 incidencias, como en el apartado 2. ¿Y la guardada?

```sql
SELECT count(*), sum(day_total)
FROM day_totals_saved
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';
```

`30` y `58`. La vista guardada no ve el día nuevo: su respuesta se escribió cuando la creamos y desde entonces no ha cambiado. Es como la foto de clase: si llega un alumno nuevo, en la foto antigua no está.

Para poner al día la respuesta guardada, se vuelve a calcular con la orden `REFRESH MATERIALIZED VIEW` («actualiza la vista materializada»):

```sql
REFRESH MATERIALIZED VIEW day_totals_saved;
```

El servidor ha vuelto a ejecutar la nota guardada y ha sustituido la respuesta antigua por la nueva.

```sql
SELECT count(*), sum(day_total)
FROM day_totals_saved
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';
```

`31` y `63`. Ahora también la vista guardada ve el día inventado. Lo deshacemos todo:

```sql
ROLLBACK;
```

`Updated Rows 0`. La actualización estaba dentro de la transacción, así que se ha deshecho junto con la fila inventada:

```sql
SELECT count(*), sum(day_total)
FROM day_totals_saved
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31';
```

`30` y `58`, como antes.

Comparamos las dos formas:

| | vista `VIEW` | vista materializada `MATERIALIZED VIEW` |
|---|---|---|
| qué guarda | solo la nota | la nota y su respuesta |
| cuándo calcula | con cada pregunta | al crearla y con `REFRESH` |
| respuesta | siempre al día | tal como estaba en la última actualización |
| velocidad | lo que cueste la nota | como leer una tabla ya hecha |
| comparación | la receta en el cuaderno | la tarta ya hecha en la nevera |

¿Cuándo elegir cada una? Nuestra tabla de llamadas cambia poco: el SEPA envía una extracción nueva cada varios meses. Sus totales se pueden guardar y actualizar después de cada extracción nueva. La ficha del vano también se construye con pasos pesados, y se abre a menudo: es un trabajo para una vista materializada. Pero si los datos cambian cada minuto y la respuesta tiene que ser exacta en este mismo momento, hace falta una vista normal.

**Regla.** Una vista materializada guarda una respuesta ya hecha: leerla es rápido, pero no cambia sola. Después de cada cambio de los datos se actualiza con la orden `REFRESH MATERIALIZED VIEW`. Elegimos así: si los datos cambian poco y se consultan mucho, materializada; si la respuesta tiene que estar siempre al día, normal.

## 5. ¿Cómo encuentra el servidor las filas de un día?

Hasta ahora el plan mostraba `Seq Scan`: el servidor recorría toda la tabla. Veamos la pregunta más frecuente de nuestro libro, las filas de un día:

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM calls_112
WHERE incident_date = '2018-10-28';
```

**La primera idea:** el servidor volverá a leer las 32 847 filas y descartará las que sobran, como con Lena.

A nosotros:

```text
Index Scan using calls_112_incident_date_municipality_locality_incident_type_key on calls_112  (cost=0.41..312.54 rows=219 width=56) (actual time=0.019..0.074 rows=227.00 loops=1)
  Index Cond: (incident_date = '2018-10-28'::date)
  Index Searches: 1
  Buffers: shared hit=13
Planning Time: 0.236 ms
Execution Time: 0.130 ms
```

La primera idea era equivocada. En lugar de `Seq Scan` aparece `Index Scan`: una búsqueda por índice. La línea `Rows Removed by Filter` no aparece: el servidor no ha descartado nada. Ha encontrado enseguida las 227 filas de ese día y solo ha leído 13 páginas de 347.

**En pocas palabras:** un índice es una lista aparte con los valores de una columna puestos en orden, y junto a cada valor, dónde están las filas que lo tienen.

Es como el índice alfabético al final de un libro de texto gordo. Para encontrar las páginas sobre la fotosíntesis, no hojeamos todo el libro: abrimos el índice, donde las palabras están por orden alfabético, encontramos enseguida «fotosíntesis» y vemos los números de página.

Pero ¿de dónde ha salido nuestro índice? No lo hemos creado. Miremos el nombre largo que aparece en el plan: `calls_112_incident_date_municipality_locality_incident_type_key`. Es la regla `UNIQUE` que pusimos en la tabla de llamadas para que una fila no entrara dos veces. Para comprobar deprisa, con cada fila nueva, si ya hay otra igual, el servidor construyó por su cuenta un índice con las cuatro columnas de esa regla. PostgreSQL lo hace con cada clave primaria y con cada regla `UNIQUE` [3].

Este índice se llama **B-tree** («árbol B»). Es el tipo de índice que PostgreSQL construye si no se le pide otro [3]. Sirve para preguntas de «igual», «mayor», «menor» y «entre» (`BETWEEN`): para todo lo que se puede poner en orden.

**Regla.** La clave primaria y la regla `UNIQUE` crean un índice por sí solas. Si en el plan aparece `Index Scan`, el servidor ha encontrado las filas por el índice y no ha recorrido la tabla.

## 6. ¿Por qué el índice no ha servido para Lena?

Nuestro índice también tiene la columna del municipio. Entonces, ¿por qué en el apartado 3 el servidor buscaba Lena recorriendo toda la tabla? Se lo preguntamos otra vez, ahora directamente a la tabla:

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM calls_112
WHERE municipality = 'Lena';
```

A nosotros:

```text
Seq Scan on calls_112  (cost=0.00..757.59 rows=581 width=56) (actual time=0.007..2.126 rows=584.00 loops=1)
  Filter: (municipality = 'Lena'::text)
  Rows Removed by Filter: 32263
  Buffers: shared hit=347
Planning Time: 0.049 ms
Execution Time: 2.169 ms
```

Otra vez `Seq Scan`: se han leído las 347 páginas y se han descartado 32 263 filas.

Recordemos cómo está hecho el índice. Sus valores están ordenados por la primera columna, la fecha. Dentro de una misma fecha, por municipio; dentro del municipio, por localidad, y así sucesivamente. Es como la guía telefónica, donde las personas van por apellido, y con el mismo apellido, por nombre. Encontrar a todos los García es fácil. Pero para encontrar a todas las que se llaman María, la guía no ayuda: las Marías están repartidas por todos los apellidos, y es más fácil leer la guía entera. Con nosotros pasa lo mismo: el municipio está en segundo lugar en el índice, y las filas de Lena están repartidas por todo el índice, entre 4515 fechas distintas.

La documentación de PostgreSQL lo dice así: un índice de varias columnas funciona mejor cuando en la condición están sus primeras columnas, las de la izquierda [4].

Así que para las preguntas por municipio hace falta un índice propio, con el municipio en primer lugar. Lo creamos:

```sql
CREATE INDEX calls_112_municipality_idx
ON calls_112 (municipality);
```

- `CREATE INDEX calls_112_municipality_idx`: «crea un índice con el nombre `calls_112_municipality_idx`». El nombre lo inventamos nosotros; es cómodo que se vean en él la tabla y la columna, y `idx` al final significa *index*.
- `ON calls_112 (municipality)`: «sobre la tabla `calls_112`, por la columna `municipality`».

`Updated Rows 0`. El servidor ha recorrido la tabla una vez y ha construido la lista de municipios por orden alfabético, con las direcciones de las filas. La misma pregunta:

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM calls_112
WHERE municipality = 'Lena';
```

A nosotros:

```text
Bitmap Heap Scan on calls_112  (cost=8.79..375.09 rows=581 width=56) (actual time=0.076..0.285 rows=584.00 loops=1)
  Recheck Cond: (municipality = 'Lena'::text)
  Heap Blocks: exact=230
  ->  Bitmap Index Scan on calls_112_municipality_idx  (cost=0.00..8.65 rows=581 width=0) (actual time=0.047..0.047 rows=584.00 loops=1)
        Index Cond: (municipality = 'Lena'::text)
Execution Time: 0.334 ms
```

(En pantalla saldrán más líneas `Buffers`, `Index Searches` y `Planning`; aquí no están, para que el plan sea más corto.)

Leemos de abajo arriba:

| paso | línea del plan | qué hace el servidor |
|---|---|---|
| 1 | `Bitmap Index Scan on calls_112_municipality_idx` | encuentra en el índice nuevo la palabra «Lena» y todas las direcciones de sus filas: 584 |
| 2 | `Bitmap Heap Scan on calls_112` | va a la tabla solo a las páginas donde están esas filas: 230 páginas |

`Rows Removed by Filter` ya no aparece. El tiempo, a nosotros, es de un tercio de milisegundo, más o menos, en lugar de dos.

¿Por qué siguen siendo 230 páginas de 347? Las filas de Lena están mezcladas con las de otros municipios, en muchas páginas distintas de la tabla, y el servidor tiene que ir igualmente a buscar cada página. Por eso, en una tabla pequeña la ganancia es modesta. Pero en una tabla de millones de filas, la diferencia es de segundos frente a minutos.

El índice también tiene su precio:

- Ocupa espacio. Este índice, a nosotros, ocupa unos 250 kilobytes.
- Hay que actualizarlo: cada `INSERT`, `UPDATE` y `DELETE` en la tabla cambia también todos sus índices. Por eso el índice se pone en las columnas por las que se busca a menudo, y no en todas.
- El servidor puede no usarlo. Si a la condición le sirve una gran parte de la tabla, leerla seguida es más barato que saltar de dirección en dirección. La documentación de PostgreSQL lo muestra con ejemplos: cuando sirven 7000 filas de 10 000, el servidor elige `Seq Scan`, aunque haya índice [5].

**Regla.** Un índice ayuda a buscar por su primera columna. Para las preguntas frecuentes por otra columna ponemos un índice propio (`CREATE INDEX`) y comprobamos en el plan que el servidor lo usa.

## 7. Cuando hay índice, pero el servidor no lo ve

Contamos las filas de 2025. La nota por fechas ya la hemos tenido:

```sql
SELECT count(*)
FROM calls_112
WHERE extract(year FROM incident_date) = 2025;
```

`2959` filas.

**La primera idea:** la condición es sobre la fecha y hay un índice por fecha, así que el servidor encontrará las filas por el índice.

Lo comprobamos:

```sql
EXPLAIN (ANALYZE)
SELECT count(*)
FROM calls_112
WHERE extract(year FROM incident_date) = 2025;
```

A nosotros (sin las líneas `Buffers` y `Planning`):

```text
Aggregate  (cost=840.11..840.12 rows=1 width=8) (actual time=5.091..5.092 rows=1.00 loops=1)
  ->  Seq Scan on calls_112  (cost=0.00..839.70 rows=164 width=0) (actual time=3.263..4.888 rows=2959.00 loops=1)
        Filter: (EXTRACT(year FROM incident_date) = '2025'::numeric)
        Rows Removed by Filter: 29888
Execution Time: 5.126 ms
```

`Seq Scan`, 29 888 filas descartadas. El índice no se ha usado.

¿Por qué? En el índice están las fechas: `2025-01-03`, `2025-01-04`, y así sucesivamente. Pero en la condición no hemos preguntado por la fecha, sino por *el resultado de un cálculo sobre la fecha*: el año. Para saber el año de cada fila, el servidor ha tenido que calcular `extract` en las 32 847 filas. En el índice del libro de texto está la palabra «fotosíntesis», pero no hay una lista de «todas las palabras de nueve letras». Para responder a una pregunta así, habría que leer cada palabra.

La misma pregunta se puede hacer de forma que en la condición esté la propia columna, y no un cálculo sobre ella. «El año 2025» es lo mismo que «una fecha entre el 1 de enero y el 31 de diciembre de 2025»:

```sql
EXPLAIN (ANALYZE)
SELECT count(*)
FROM calls_112
WHERE incident_date BETWEEN '2025-01-01' AND '2025-12-31';
```

A nosotros:

```text
Aggregate  (cost=192.23..192.24 rows=1 width=8) (actual time=0.726..0.727 rows=1.00 loops=1)
  ->  Index Only Scan using calls_112_incident_date_municipality_locality_incident_type_key on calls_112  (cost=0.41..184.84 rows=2958 width=0) (actual time=0.020..0.509 rows=2959.00 loops=1)
        Index Cond: ((incident_date >= '2025-01-01'::date) AND (incident_date <= '2025-12-31'::date))
        Heap Fetches: 0
Execution Time: 0.743 ms
```

Las mismas 2959 filas, pero por el índice. `Index Only Scan` significa que el servidor intenta arreglarse solo con el índice: para contar las filas, no le hacen falta las propias filas de la tabla. `Heap Fetches` es cuántas veces ha tenido que mirar en la tabla de todos modos; a nosotros nos ha salido 0, en otro ordenador puede salir otro número, y no es un error. A nosotros el tiempo nos ha salido bastante menor, aunque en una tabla tan pequeña las dos cosas son fracciones de milisegundo y milisegundos.

Comprobamos que la respuesta es de verdad la misma:

```sql
SELECT count(*)
FROM calls_112
WHERE incident_date BETWEEN '2025-01-01' AND '2025-12-31';
```

`2959`.

**Regla.** Un índice solo funciona cuando en la condición está la propia columna. Una función sobre la columna (`extract`, `lower`, `to_char`) la esconde del índice. Por eso las condiciones sobre fechas las escribimos como un intervalo (`BETWEEN`), y no con el año o el mes.

## Con cualquier otro dato

Cada vez que una consulta se repite o va lenta, nos preguntamos:

1. **¿Este paso lo necesitan muchas notas?** Lo guardamos como vista (`CREATE VIEW`), para que esté escrito una sola vez.
2. **¿El paso es pesado, se consulta a menudo y los datos cambian poco?** Guardamos la respuesta como vista materializada y la actualizamos (`REFRESH MATERIALIZED VIEW`) después de cada cambio de los datos.
3. **¿La nota va lenta?** Miramos el plan (`EXPLAIN (ANALYZE)`): si aparece `Seq Scan` y se ha descartado casi todo (`Rows Removed by Filter`), buscamos por qué columna hace falta un índice.
4. **¿Hay índice, pero en el plan aparece `Seq Scan`?** Comprobamos que la columna del índice está en primer lugar en él y que en la condición no hay ninguna función sobre ella.

El mismo orden de comprobación sirve en cualquier base de datos. Tomemos la tabla de población: su clave primaria tiene dos columnas, el código del municipio y el año. Así que tiene un índice con el código en primer lugar. Preguntamos por el año:

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM population
WHERE year = 2025;
```

A nosotros: `Seq Scan on population`, `Rows Removed by Filter: 2340`, 78 filas encontradas. El año está en segundo lugar en el índice, y el servidor lee la tabla seguida.

Y por el código del municipio:

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM population
WHERE ine_code = '33002';
```

A nosotros: `Bitmap Index Scan on population_pkey`, 31 filas, todos los años de Aller, sin filas descartadas. El código está en primer lugar en el índice, y el servidor lo encuentra enseguida. Otra vez la guía telefónica: por apellido, deprisa; por nombre, leyéndola entera.

## Guardamos la hoja

`⌘S` → botón derecho en la pestaña → **Rename File** → `05_03_views_indexes.sql`.

## Trucos de programador

`EXPLAIN ANALYZE` no solo muestra el plan: **ejecuta** la nota. Con `SELECT` no pasa nada. Pero si lo ponemos delante de `UPDATE` o `DELETE`, los datos cambiarán de verdad, aunque la respuesta solo la veamos en forma de plan [5]. Por eso el plan de una nota que cambia datos se mira dentro de una transacción, que después se deshace:

```sql
BEGIN;
```

```sql
EXPLAIN (ANALYZE)
DELETE FROM calls_112
WHERE municipality = 'Lena';
```

El plan mostrará `Delete on calls_112` y, debajo, cómo ha encontrado el servidor las 584 filas de Lena (por nuestro índice nuevo).

```sql
ROLLBACK;
```

Comprobamos que las filas siguen en su sitio:

```sql
SELECT count(*)
FROM calls_112
WHERE municipality = 'Lena';
```

`584`. Sin `BEGIN` y `ROLLBACK`, aquí habría un `0`.

## Dato curioso

El B-tree lo inventaron en 1970 Rudolf Bayer y Edward McCreight, cuando trabajaban en los laboratorios de investigación de la empresa Boeing. Su informe se titula «Organization and Maintenance of Large Ordered Indices», es decir, «Organización y mantenimiento de grandes índices ordenados» [6]. Probaron sus árboles en una máquina IBM 360/44 con discos y construyeron índices de hasta 100 000 claves [6]. Nuestra tabla de llamadas, con 32 847 filas, sería en aquel experimento un índice de tamaño medio. Hoy, en PostgreSQL, el B-tree es el índice que se construye si no se pide otro [3].

## Errores posibles

**`relation "day_totals" already exists`, código `42P07`.** Ya hay una vista con ese nombre: la nota se ha ejecutado por segunda vez. Si hay que cambiar la nota de la vista, escribimos `CREATE OR REPLACE VIEW day_totals AS …`; así la nota antigua se sustituye por la nueva.

**`cannot drop view day_totals because other objects depend on it`, código `2BP01`.** Intentamos borrar la vista sobre la que está construida `day_totals_saved`. El servidor no deja romper lo que depende de ella. Por las vistas tampoco se podrá borrar la propia tabla `calls_112`. Primero se borra lo que depende (`DROP MATERIALIZED VIEW day_totals_saved;`) y después aquello de lo que depende.

**La vista materializada muestra números antiguos.** Los datos han cambiado, y después no se ha ejecutado `REFRESH MATERIALIZED VIEW`. Lo ejecutamos.

**`cannot change materialized view "day_totals_saved"`.** Intentamos cambiar filas de la vista materializada con `INSERT`, `UPDATE` o `DELETE`. No se puede: solo cambia con `REFRESH` [2]. Cambiamos la tabla de origen y actualizamos la vista.

**Hay índice, pero en el plan aparece `Seq Scan`.** Tres causas: la columna del índice no es la primera (apartado 6), sobre la columna hay una función (apartado 7), o a la condición le sirve una gran parte de la tabla, y el servidor ha elegido con razón leerla seguida.

**El índice ha desaparecido.** Se creó dentro de una transacción, y después se ejecutó `ROLLBACK`. `CREATE INDEX` también se deshace junto con la transacción. Volvemos a crear el índice fuera de la transacción.

**Después de `EXPLAIN (ANALYZE)` con `UPDATE` o `DELETE` los datos han cambiado.** Es lo esperado: `EXPLAIN ANALYZE` ejecuta la nota. Estos planes solo los miramos dentro de `BEGIN` … `ROLLBACK`.

## Lo que hemos entendido

Un paso que necesitan muchas notas no lo copiamos, sino que lo guardamos en la base de datos con un nombre. Y sobre la velocidad no hacemos suposiciones: se lo preguntamos al propio servidor.

- Una vista (`CREATE VIEW`) solo guarda la nota y la vuelve a calcular con cada pregunta: la respuesta siempre está al día. Es la receta en el cuaderno.
- Una vista materializada (`CREATE MATERIALIZED VIEW`) guarda la nota y la respuesta: leerla es rápido, pero después de un cambio de los datos hay que actualizarla (`REFRESH MATERIALIZED VIEW`). Es la tarta ya hecha en la nevera.
- `EXPLAIN (ANALYZE)` ejecuta la nota y muestra el plan. Lo leemos de abajo arriba: `Seq Scan` significa que el servidor recorre toda la tabla, e `Index Scan`, que encuentra las filas por el índice; `Rows Removed by Filter` es cuánto se ha leído para nada.
- Un índice B-tree es como el índice de un libro, donde los valores están en orden. La clave primaria y `UNIQUE` lo crean por sí solas. Un índice propio lo ponemos con la orden `CREATE INDEX`.
- Un índice ayuda cuando en la condición está su primera columna, sin ninguna función sobre ella, y cuando a la condición le sirve una parte pequeña de la tabla.

Con estas herramientas construiremos la ficha del vano: cada paso, una vista con un nombre claro; la ficha terminada, una vista materializada; y las búsquedas en los mapas de la segunda parte las acelerarán los índices.

## Tres preguntas

**1. ¿En qué se diferencia una vista de una vista materializada?**

:::{dropdown} Respuesta

Una vista solo guarda la nota y la vuelve a ejecutar con cada pregunta; por eso su respuesta siempre está al día. Una vista materializada guarda también la respuesta: leerla es más rápido, pero después de un cambio de los datos la respuesta se queda anticuada hasta que se actualiza con la orden `REFRESH MATERIALIZED VIEW`.
:::

**2. ¿Por qué la tabla de llamadas ya tenía un índice, si no lo habíamos creado?**

:::{dropdown} Respuesta

Le pusimos una regla `UNIQUE` sobre cuatro columnas. Para comprobar deprisa si ya hay una fila igual, el servidor construyó por su cuenta un índice B-tree con esas columnas. Lo hace con cada clave primaria y con cada regla `UNIQUE`.
:::

**3. ¿Por qué la condición `extract(year FROM incident_date) = 2025` no usa el índice por fecha y `incident_date BETWEEN '2025-01-01' AND '2025-12-31'` sí lo usa?**

:::{dropdown} Respuesta

En el índice están las propias fechas. En la primera condición hay un cálculo sobre la fecha, y para saber el año el servidor tiene que calcularlo en cada fila: lee toda la tabla. En la segunda condición está la propia columna, y el servidor encuentra enseguida en el índice el intervalo de fechas que busca.
:::

## Calentamiento

Los cinco primeros ejercicios recorren los pasos de la lección con los totales por años.

**4. Crear la vista `municipality_years`: las incidencias de cada municipio en cada año. ¿Cuántas filas tiene, cuál es la suma y cuántas incidencias tuvo Aller en 2024?**

:::{dropdown} Respuesta

```sql
CREATE VIEW municipality_years AS
SELECT municipality,
       extract(year FROM incident_date)::int AS year,
       sum(incidents) AS incidents
FROM calls_112
GROUP BY municipality, extract(year FROM incident_date);
```

`Updated Rows 0`.

```sql
SELECT count(*), sum(incidents)
FROM municipality_years;
```

`1097` filas y `35461` incidencias, tantas como en toda la tabla de llamadas.

```sql
SELECT incidents
FROM municipality_years
WHERE municipality = 'Aller'
  AND year = 2024;
```

`12`.
:::

**5. Demostrar con un experimento que `municipality_years` no guarda datos: añadir dentro de una transacción una fila de Aller del 15 de agosto de 2024 (MOREDA, «Caída de árbol», 3 incidencias), mirar el total de Aller de 2024 y deshacerlo todo.**

:::{dropdown} Respuesta

```sql
BEGIN;
```

```sql
INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
VALUES ('2024-08-15', 'Aller', 'MOREDA', 'Caída de árbol', 3);
```

```sql
SELECT incidents
FROM municipality_years
WHERE municipality = 'Aller'
  AND year = 2024;
```

`15`: la vista ha visto enseguida las tres incidencias nuevas.

```sql
ROLLBACK;
```

Después de `ROLLBACK`, la misma nota vuelve a dar `12`.
:::

**6. Guardar la respuesta de `municipality_years` como la vista materializada `municipality_years_saved`. Repetir el experimento del ejercicio 5: ¿qué mostrarán las dos vistas antes y después de `REFRESH`?**

:::{dropdown} Respuesta

```sql
CREATE MATERIALIZED VIEW municipality_years_saved AS
SELECT *
FROM municipality_years;
```

`Updated Rows 1097`.

```sql
BEGIN;
```

```sql
INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
VALUES ('2024-08-15', 'Aller', 'MOREDA', 'Caída de árbol', 3);
```

```sql
SELECT (SELECT incidents FROM municipality_years
        WHERE municipality = 'Aller' AND year = 2024) AS view_now,
       (SELECT incidents FROM municipality_years_saved
        WHERE municipality = 'Aller' AND year = 2024) AS saved;
```

`15` y `12`: la vista normal está al día; la guardada, no.

```sql
REFRESH MATERIALIZED VIEW municipality_years_saved;
```

Después de la actualización, la vista guardada también muestra `15`.

```sql
ROLLBACK;
```

Después de `ROLLBACK`, las dos vuelven a mostrar `12`.
:::

**7. ¿Con cuál de estas dos condiciones se busca en la tabla de población por el índice, y con cuál recorriéndola entera: `year = 2024` o `ine_code = '33002'`? Comprobarlo con el plan.**

:::{dropdown} Respuesta

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM population
WHERE year = 2024;
```

`Seq Scan on population`, 78 filas encontradas, `Rows Removed by Filter: 2340`: el año está en segundo lugar en la clave primaria.

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM population
WHERE ine_code = '33002';
```

`Bitmap Index Scan on population_pkey`, 31 filas: el código está en primer lugar en la clave primaria.
:::

**8. Contar las filas de llamadas de noviembre de 2019 de dos formas: con `to_char(incident_date, 'YYYY-MM') = '2019-11'` y con un intervalo de fechas. ¿Cuál usa el índice?**

:::{dropdown} Respuesta

```sql
EXPLAIN (ANALYZE)
SELECT count(*)
FROM calls_112
WHERE to_char(incident_date, 'YYYY-MM') = '2019-11';
```

`Seq Scan`, 828 filas encontradas, `Rows Removed by Filter: 32019`: la función sobre la columna esconde la fecha del índice.

```sql
EXPLAIN (ANALYZE)
SELECT count(*)
FROM calls_112
WHERE incident_date BETWEEN '2019-11-01' AND '2019-11-30';
```

`Index Only Scan` por el índice de la regla `UNIQUE`, las mismas 828 filas.
:::

Los tres últimos ejercicios son sobre lo que ya hemos visto, ahora con la vista `municipality_years`.

**9. ¿En qué años tuvo Aller más incidencias? Mostrar los tres primeros puestos.**

:::{dropdown} Respuesta

```sql
WITH aller_places AS (
    SELECT year, incidents,
           rank() OVER (ORDER BY incidents DESC) AS place
    FROM municipality_years
    WHERE municipality = 'Aller'
)
SELECT year, incidents, place
FROM aller_places
WHERE place <= 3
ORDER BY place, year;
```

Cuatro filas: 2018, `56`, puesto 1; 2022, `30`, puesto 2; 2015 y 2019, `29` cada uno, los dos en el puesto 3. Con `LIMIT 3` en lugar de la condición sobre el puesto, uno de los dos terceros años habría desaparecido, y cuál, lo habría decidido el servidor.
:::

**10. ¿Cómo cambió el número de incidencias de Lena en 2019 con respecto a 2018?**

:::{dropdown} Respuesta

```sql
WITH lena AS (
    SELECT year, incidents,
           incidents - lag(incidents) OVER (ORDER BY year) AS change
    FROM municipality_years
    WHERE municipality = 'Lena'
)
SELECT year, incidents, change
FROM lena
WHERE year = 2019;
```

`2019`, `54`, `-44`: 44 incidencias menos que en 2018 (98).
:::

**11. ¿Cuántas incidencias por cada 1000 habitantes tuvo Aller en 2024? Tomar los totales de la vista.**

:::{dropdown} Respuesta

```sql
SELECT my.incidents,
       p.population,
       round(my.incidents * 1000.0 / p.population, 2) AS per_1000
FROM municipality_years my
JOIN municipality_codes m ON m.name_112 = my.municipality
JOIN population p ON p.ine_code = m.ine_code
                 AND p.year = my.year
WHERE my.municipality = 'Aller'
  AND my.year = 2024;
```

`12` incidencias, `10012` habitantes, `1.20` por cada 1000. La respuesta es la misma que con la tabla de llamadas, pero la nota es más corta: no hace falta sumar por años, eso ya lo ha hecho la vista.
:::

## Fuentes

1. PostgreSQL 18 Documentation, CREATE VIEW — https://www.postgresql.org/docs/18/sql-createview.html (consultado el 21.12.2026).
2. PostgreSQL 18 Documentation, 39.3. Materialized Views — https://www.postgresql.org/docs/18/rules-materializedviews.html; REFRESH MATERIALIZED VIEW — https://www.postgresql.org/docs/18/sql-refreshmaterializedview.html (consultado el 21.12.2026).
3. PostgreSQL 18 Documentation, 11.2. Index Types — https://www.postgresql.org/docs/18/indexes-types.html; 11.6. Unique Indexes — https://www.postgresql.org/docs/18/indexes-unique.html (consultado el 21.12.2026).
4. PostgreSQL 18 Documentation, 11.3. Multicolumn Indexes — https://www.postgresql.org/docs/18/indexes-multicolumn.html (consultado el 21.12.2026).
5. PostgreSQL 18 Documentation, 14.1. Using EXPLAIN — https://www.postgresql.org/docs/18/using-explain.html (consultado el 21.12.2026).
6. R. Bayer, E. McCreight, «Organization and Maintenance of Large Ordered Indices», Boeing Scientific Research Laboratories, Mathematical and Information Sciences Report No. 20, julio de 1970 — https://infolab.usc.edu/csci585/Spring2010/den_ar/indexing.pdf (consultado el 21.12.2026).
7. Ficha de los datos del libro, `data/README.md` — https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md (consultado el 21.12.2026). «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» Población: «Elaboración propia con datos extraídos del sitio web del INE: www.ine.es».
