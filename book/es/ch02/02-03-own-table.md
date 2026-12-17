---
title: "Lección 2.3. Una tabla propia"
---

En la tabla en bruto `calls_112_raw`, la fecha es solo texto, y el servidor la compara como texto, letra por letra, no como tiempo. Por eso, cuando le preguntamos cuál es el primer día y cuál el último, responde mal, aunque no da ningún error. Hoy construimos nuestra propia tabla limpia, `calls_112`, en la que una fecha es una fecha, un número es un número y «vacío» es un `NULL` de verdad, y pasamos a ella los datos con una comprobación.


## Calentamiento

Respondemos nosotros, sin pista; las respuestas están al final de la lección.

**1.** ¿Qué devuelve `SELECT count(*) FROM calls_112_raw WHERE localidad IS NULL;` y por qué?

:::{dropdown} Respuesta
0. Las celdas vacías de `localidad` en la tabla en bruto no son `NULL`, sino un texto vacío `''`; el asistente de importación lo puso en lugar de la marca «no hay valor». Se encuentran con la condición `localidad = ''`.
:::

**2.** ¿En qué orden van las partes de una nota: `WHERE`, `LIMIT`, `SELECT`, `ORDER BY`, `FROM`?

:::{dropdown} Respuesta
`SELECT … FROM … WHERE … ORDER BY … LIMIT`.
:::

**3.** ¿Para qué comprobamos dos números después de una carga, y no uno?

:::{dropdown} Respuesta
El número de filas comprueba que han llegado todas las filas, y la suma, que los valores han caído en las columnas correctas y se han leído bien. Un solo número puede coincidir aunque la carga esté mal.
:::

**4.** ¿Qué hace `IF NOT EXISTS` en la nota `CREATE EXTENSION IF NOT EXISTS postgis;`?

:::{dropdown} Respuesta
Le dice al servidor «actívalo si todavía no está activado». Al repetirla, la orden no se detiene en un error: el servidor solo avisa de que se la salta.
:::

## Donde el texto engaña

En **Connections** seleccionamos **pajares** y después **SQL ▾ → New SQL script**. Todas las notas de la lección las escribimos en esta hoja, cada una en una línea nueva, como en la lección 2.2.

Preguntemos cuál es el primer día de la tabla y cuál el último. Para eso hay dos funciones: `min()` devuelve el valor más pequeño de la columna, y `max()`, el más grande.

```sql
SELECT min(fecha) AS first_day, max(fecha) AS last_day FROM calls_112_raw;
```

Antes de ejecutarla, recordamos la ficha de los datos: las llamadas van del 15 de junio de 2012 al 19 de noviembre de 2026. Esos dos días son los que esperamos. `⌘↩`:

![Fig. 1. La nota (1) y la respuesta: 01/01/2014 y 31/12/2025; los iconos A-Z indican que es texto (2).](../../images/ch02/02-03-01-text-min-max.png)

El servidor ha respondido que el primer día es el **01/01/2014** y el último, el **31/12/2025**. Las dos fechas están mal: se han perdido año y medio al principio y casi un año al final. El servidor no ha dado ningún error, y la respuesta parece creíble.

El icono de las cabeceras nos da la pista: `A-Z`. Para el servidor, `fecha` es texto, y lo compara como las palabras de un diccionario: por el primer carácter; si coincide, por el segundo, y así sucesivamente.

| Comparamos | Primeros caracteres | Cuál es «menor» |
|---|---|---|
| `15/06/2012` y `01/01/2014` | `1` y `0` | `01/01/2014`: `0` es menor que `1` |
| `19/11/2026` y `31/12/2025` | `1` y `3` | `19/11/2026`, así que la «última» resulta ser `31/12/2025` |

En nuestra fecha lo primero es el día, así que el servidor compara días, no años. El año, que es lo más importante, está al final, y la comparación casi nunca llega hasta él. Una persona lee `15/06/2012` como una fecha; el servidor, como una cadena de diez caracteres.

## Le decimos al servidor que es una fecha

PostgreSQL tiene la función `to_date()`. Convierte un texto en una fecha de verdad, pero hay que indicarle cómo está escrito el texto, es decir, darle un **patrón** [1]:

```sql
SELECT min(to_date(fecha, 'DD/MM/YYYY')) AS first_day,
       max(to_date(fecha, 'DD/MM/YYYY')) AS last_day
FROM calls_112_raw;
```

- `to_date(fecha, 'DD/MM/YYYY')` significa «lee el texto de `fecha` como una fecha, según el patrón».
- En el patrón, `DD` es el día con dos cifras, `MM` el mes con dos cifras y `YYYY` el año con cuatro cifras; `/` son las mismas barras que hay en el texto.

Primero cada fila se convierte en una fecha, y después `min` y `max` ya comparan fechas, es decir, tiempo, no letras. La nota no cabe en una línea, así que la hemos partido en tres: el servidor lee la nota hasta el punto y coma.

![Fig. 2. La nota con to_date (1) y la respuesta: 2012-06-15 y 2026-11-19, con iconos de reloj (2).](../../images/ch02/02-03-02-to-date.png)

Ahora sí: **2012-06-15** y **2026-11-19**, exactamente como en la ficha. El icono de las cabeceras se ha convertido en un reloj: para el servidor ya son fechas. Los valores van alineados a la derecha, como los números: una fecha se puede comparar, se le pueden sumar días y se pueden restar.

La fecha aparece en la forma año-mes-día. Así muestra DBeaver cualquier fecha.

`to_date()` en cada nota nos salva, pero escribirlo cada vez es incómodo y es fácil olvidarlo. Lo correcto es crear de una vez una tabla en la que la fecha se **guarde** como fecha.

## Diseñamos nuestra tabla

En la lección 2.1, la tabla la ideó por nosotros el asistente de importación: todo texto `varchar(50)`, con los nombres del archivo. Ahora la tabla la diseñamos nosotros, como un ingeniero diseña un estadillo: qué columnas hay, qué va en cada una y qué reglas se aplican.

```sql
CREATE TABLE calls_112 (
    incident_date date    NOT NULL,
    municipality  text    NOT NULL,
    locality      text,
    incident_type text    NOT NULL,
    incidents     integer NOT NULL CHECK (incidents > 0)
);
```

Vamos columna por columna:

| Columna | Tipo | Regla | Por qué |
|---|---|---|---|
| `incident_date` | `date`: fecha | `NOT NULL`: no puede estar vacía | una llamada sin fecha no tiene sentido |
| `municipality` | `text`: texto de cualquier longitud | `NOT NULL` | cada fila tiene su municipio |
| `locality` | `text` | sin regla, puede estar vacía | en el 29 % de las filas no se anotó la localidad, lo vimos en la lección 2.2 |
| `incident_type` | `text` | `NOT NULL` | el tipo siempre está |
| `incidents` | `integer`: número entero | `NOT NULL` y `CHECK (incidents > 0)` | una fila solo aparece si hubo al menos una incidencia |

Tres cosas más.

**Los nombres están en inglés,** los mismos que vimos en la nota de la lección 1.1: `incident_date`, `municipality`, `locality`, `incident_type`, `incidents`. La tabla se llama `calls_112`, sin `_raw`: es nuestra tabla limpia. A partir de aquí en el libro trabajamos con ella, y `calls_112_raw` se queda como original, tal como acordamos en la lección 2.1.

**`NOT NULL` y `CHECK` son reglas que el servidor comprueba él solo** [2]. `NOT NULL` no deja pasar un valor vacío. `CHECK` no deja pasar un valor para el que la condición entre paréntesis sea falsa. Si alguien intenta meter una fila sin fecha o con cero incidencias, el servidor la rechazará. Un archivo CSV no sabe hacer esto, como vimos en la lección 1.1.

**El tipo `text` es texto de cualquier longitud.** En la lección 2.1, el asistente de importación eligió `varchar(50)`, y el valor más largo, de 43 caracteres, cupo con un margen de solo 7 caracteres. `text` no tiene límite, y para nombres es la elección habitual en PostgreSQL.

De momento, `CREATE TABLE` solo construye una tabla vacía: columnas y reglas, sin una sola fila. `⌘↩`:

![Fig. 3. La orden CREATE TABLE (1); la respuesta en la pestaña Statistics: Updated Rows 0 (2).](../../images/ch02/02-03-03-create-table.png)

Como en la lección 1.5, a la orden `CREATE` DBeaver ha respondido con la pestaña **Statistics**. **`Updated Rows 0`**: no ha cambiado ninguna fila. Es lo esperado, porque la tabla está vacía. En la línea **Query**, el servidor ha repetido nuestra orden, lo que significa que la ha aceptado entera.

## Pasamos los datos: `INSERT … SELECT`

El traspaso es una sola nota en dos partes [3]. `SELECT` saca las filas de la tabla en bruto y, de paso, las pone en orden. `INSERT INTO` mete el resultado en la tabla nueva.

```sql
INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
SELECT to_date(fecha, 'DD/MM/YYYY'),
       concejo,
       NULLIF(localidad, ''),
       tipo_incidencia,
       numero_incidencias
FROM calls_112_raw;
```

Se lee así: «inserta en `calls_112`, en estas cinco columnas, lo que devuelva `SELECT` de `calls_112_raw`». Las columnas van por parejas y en orden: la primera columna de `SELECT` va a `incident_date`, la segunda a `municipality`, y así sucesivamente.

Qué les pasa a las columnas por el camino:

| De la tabla en bruto | Qué hacemos | A la tabla nueva |
|---|---|---|
| `fecha`, texto `28/10/2018` | `to_date(…)` | `incident_date`, fecha `2018-10-28` |
| `concejo` | nada | `municipality` |
| `localidad` | `NULLIF(localidad, '')` | `locality`: la cadena vacía se convierte en `NULL` |
| `tipo_incidencia` | nada | `incident_type` |
| `numero_incidencias` | nada | `incidents` |

Lo nuevo aquí es la función **`NULLIF(a, b)`**. Si `a` es igual a `b`, devuelve `NULL`; si no, devuelve `a` [4]. Para `CAMPOMANES` devuelve `CAMPOMANES`, y para la cadena vacía `''` devuelve `NULL`. Así, la «cadena de longitud cero» de la lección 2.2 pasa a ser lo que era por su sentido: «no hay valor».

El servidor pasa todas las filas de golpe y en cada una comprueba nuestras reglas. Si una sola fila incumple una regla, no pasa ninguna. ¿Cuántas filas esperamos? Las mismas que en la tabla en bruto: 32 847.

![Fig. 4. El traspaso INSERT … SELECT (1); Updated Rows 32847 (2); el triángulo amarillo de DBeaver junto a la nota (3).](../../images/ch02/02-03-04-insert-select.png)

**`Updated Rows 32847`**: han pasado todas las filas, y ninguna ha incumplido las reglas.

A la izquierda de la nota, DBeaver ha puesto un triángulo amarillo, y debajo de `calls_112`, un subrayado rojo. Pasamos el ratón por encima del triángulo:

![Fig. 5. El triángulo (1) y el aviso de DBeaver: «Table calls_112 not found» (2).](../../images/ch02/02-03-05-table-not-found.png)

**«Table calls_112 not found»**: «tabla no encontrada». Pero el servidor sí la ha encontrado: el traspaso ha funcionado. El aviso no es del servidor, sino del editor de DBeaver: comprueba las notas con la lista de tablas que leyó antes de que creáramos la nueva. No afecta a cómo se ejecutan las notas.

## Comprobamos la tabla nueva

Como después de la carga en la lección 2.1, primero demostramos que el traspaso se ha hecho sin pérdidas. Solo que ahora comprobamos también aquello para lo que hemos construido la tabla: las fechas y las localidades vacías.

```sql
SELECT count(*)              AS n_rows,
       sum(incidents)        AS n_incidents,
       count(locality)       AS with_locality,
       min(incident_date)    AS first_day,
       max(incident_date)    AS last_day
FROM calls_112;
```

Lo nuevo aquí es **`count(locality)`**. El asterisco de `count(*)` significa «todas las filas». Con el nombre de una columna, `count` cuenta solo las filas que tienen valor en esa columna, es decir, que no son `NULL` [5]. Si `NULLIF` ha funcionado, en `locality` ya no quedan cadenas vacías, sino `NULL`, y `count(locality)` se las saltará.

**Predicción.** Decimos los cinco números de antemano. Filas: 32 847; incidencias: 35 461, como en la ficha. Filas con localidad: 32 847 − 9 533 = 23 314. Fechas: 2012-06-15 y 2026-11-19.

![Fig. 6. La nota de comprobación (1) y la respuesta: los cinco números coinciden con lo esperado (2).](../../images/ch02/02-03-06-check-new-table.png)

| | Esperábamos | Hemos obtenido |
|---|---|---|
| `n_rows` | 32 847 | 32 847 |
| `n_incidents` | 35 461 | 35 461 |
| `with_locality` | 23 314 | 23 314 |
| `first_day` | 2012-06-15 | 2012-06-15 |
| `last_day` | 2026-11-19 | 2026-11-19 |

El traspaso se ha hecho sin pérdidas. Las fechas son ahora fechas, y `min` y `max` dicen la verdad. Y las 9 533 cadenas vacías se han convertido en un `NULL` de verdad.

Buscamos la tabla nueva en el árbol. En **Connections** desplegamos **pajares → Databases → pajares → Schemas → public**, hacemos clic en la propia carpeta **Tables** para seleccionarla y pulsamos `F5`. Hay que actualizar justo la carpeta en la que ha aparecido la tabla: si está seleccionada una tabla vecina, DBeaver actualizará solo esa tabla.

![Fig. 7. La carpeta Tables actualizada (1) y en ella la tabla nueva calls_112 (2).](../../images/ch02/02-03-07-tree-new-table.png)

La etiqueta de `calls_112` es `2.8M`, y la de `calls_112_raw`, `3M`. Las filas son las mismas, pero la tabla es más pequeña: una fecha se guarda en 4 bytes [6], y el texto `28/10/2018` son diez caracteres.

## Comprobamos que las reglas funcionan

Hemos dicho que el servidor, él solo, no dejará entrar en la tabla una fila incorrecta. Vamos a comprobarlo: intentamos insertar una fila con cero incidencias.

```sql
INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
VALUES ('2018-10-28', 'Lena', NULL, 'Caída de árbol', 0);
```

Lo nuevo aquí es **`VALUES`**: en lugar de un `SELECT` de otra tabla, damos los valores directamente en la nota, uno por columna y en el mismo orden. La fecha la escribimos como el servidor la entiende sin `to_date`: año, mes, día.

¿Qué regla incumple esta fila? `CHECK (incidents > 0)`: hay cero incidencias.

![Fig. 8. La nota con la fila infractora (1) y el rechazo del servidor: error 23514 (2).](../../images/ch02/02-03-08-check-violation.png)

El texto completo del error:

```text
SQL Error [23514]: ERROR: new row for relation "calls_112" violates check constraint "calls_112_incidents_check"
  Detail: Failing row contains (2018-10-28, Lena, null, Caída de árbol, 0).
```

Lo desmontamos como en la lección 1.4:

- **`23514`** es el código de error. Los códigos que empiezan por `23` son infracciones de las reglas de los datos; `23514` significa que se ha incumplido una regla `CHECK` [7].
- **«new row … violates check constraint»**: la fila nueva incumple una regla `CHECK`.
- **`calls_112_incidents_check`** es el nombre de la regla. No se lo pusimos nosotros; lo ha compuesto el servidor: la tabla, la columna y la palabra `check`.
- **`Detail`** es la propia fila que el servidor no ha dejado pasar. El último valor es `0`, y la regla exige más de cero.

El servidor no ha insertado ni la fila entera ni una parte de ella: la tabla sigue teniendo 32 847 filas. Un archivo CSV se habría tragado esa fila sin decir nada.

## Guardamos la hoja

Guardamos la hoja (`⌘S`) y le cambiamos el nombre, como en la lección 1.5: botón derecho en la pestaña de la hoja → **Rename File** → `02_03_own_table.sql`. Es el script de la lección 2.3: contiene nuestra tabla limpia, desde el diseño hasta la comprobación de las reglas. Hasta el final del libro lo llamamos así.

![Fig. 9. La hoja guardada con el nombre 02_03_own_table (1).](../../images/ch02/02-03-09-saved.png)


## Encuentra el error

El servidor ha ejecutado todas las notas de abajo sin un solo error. Buscamos qué falla en ellas.

**5.** La copia ha funcionado: `Updated Rows 32847`. Pero la comprobación ha dado `with_locality` 32 847, y no 23 314.

```sql
INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
SELECT to_date(fecha, 'DD/MM/YYYY'), concejo, localidad, tipo_incidencia, numero_incidencias
FROM calls_112_raw;
```

:::{dropdown} Respuesta
Falta `NULLIF(localidad, '')`: el texto vacío ha pasado como texto vacío, y `count(locality)` lo ha contado como valor. Lo correcto es `NULLIF(localidad, '')` en lugar de `localidad`. Antes de repetir la copia se vacía la tabla; si no, habría el doble de filas.
:::

**6.** Pregunta: «¿cuántas filas de la tabla limpia no tienen localidad?». La respuesta es 0.

```sql
SELECT count(*) FROM calls_112 WHERE locality = '';
```

:::{dropdown} Respuesta
En la tabla limpia ya no hay textos vacíos: `NULLIF` los ha convertido en `NULL`, y `NULL` no es igual ni siquiera a un texto vacío. Lo correcto es `WHERE locality IS NULL`: 9 533 filas.
:::

**7.** La copia ha funcionado, y la comprobación de filas, suma y fechas cuadra. Pero en la columna `municipality` ahora hay `Caída de árbol` y `Árbol o rama sobre vía o vehículo`.

```sql
INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
SELECT to_date(fecha, 'DD/MM/YYYY'), tipo_incidencia, NULLIF(localidad, ''), concejo, numero_incidencias
FROM calls_112_raw;
```

:::{dropdown} Respuesta
Las columnas del `SELECT` caen en las columnas del `INSERT` por orden, no por sentido. El tipo de incidencia y el municipio se han intercambiado. Las dos columnas son de texto y obligatorias, así que las reglas no han servido, y la comprobación con números no ve este error. Miramos unas cuantas filas y contamos valores distintos: `count(DISTINCT municipality)` debe dar 78, y no 5.
:::

**8.** Un compañero ha construido la misma tabla, pero ha escrito así la regla de la columna `incidents`. El servidor ha aceptado sin protestar una fila con cero incidencias.

```sql
incidents integer NOT NULL CHECK (incidents >= 0)
```

:::{dropdown} Respuesta
`>=` significa «mayor o igual», así que el cero pasa. Por el sentido de la fila, una fila solo aparece si hubo al menos una incidencia: la regla debe ser `CHECK (incidents > 0)`.
:::

## Práctica

Ahora hacemos todas las preguntas a la tabla limpia `calls_112`.

**9.** ¿Cuántas filas hay del 28 de octubre de 2018? Escribimos la fecha como la entiende el servidor.

:::{dropdown} Respuesta
```sql
SELECT count(*) FROM calls_112 WHERE incident_date = '2018-10-28';
```

227 filas, tantas como en la tabla en bruto con `fecha = '28/10/2018'`.
:::

**10.** ¿Cuál es el primer día y cuál el último con llamadas en Lena?

:::{dropdown} Respuesta
```sql
SELECT min(incident_date) AS first_day, max(incident_date) AS last_day
FROM calls_112
WHERE municipality = 'Lena';
```

2012-07-02 y 2026-11-08.
:::

**11.** ¿En cuántas filas de Lena no figura la localidad? Escribimos la condición para la tabla limpia.

:::{dropdown} Respuesta
```sql
SELECT count(*) FROM calls_112 WHERE municipality = 'Lena' AND locality IS NULL;
```

185 filas.
:::

**12.** ¿Qué devuelve esta nota y qué icono tendrá la cabecera de la columna de respuesta?

```sql
SELECT to_date('03/11/2019', 'DD/MM/YYYY');
```

:::{dropdown} Respuesta
La fecha 2019-11-03; en la cabecera, el icono del reloj: ya es de tipo `date`, no texto.
:::

**13.** ¿Qué devuelve esta nota en las columnas `a` y `b`?

```sql
SELECT NULLIF('Lena', 'Lena') AS a, NULLIF('Lena', '') AS b;
```

:::{dropdown} Respuesta
```sql
SELECT NULLIF('Lena', 'Lena') AS a, NULLIF('Lena', '') AS b;
```

`a`: `[NULL]`, porque los valores son iguales y `NULLIF` devuelve `NULL`. `b`: `Lena`, porque los valores son distintos y devuelve el primero.
:::

**14.** Aplicamos lo mismo a otros datos. Diseñamos una tabla de lecturas de sensores: qué sensor, qué día y qué lectura, un número entero no menor que cero. Los tres valores son obligatorios.

:::{dropdown} Respuesta
Por ejemplo, así:

```sql
CREATE TABLE sensor_readings (
    sensor_id    text    NOT NULL,
    reading_date date    NOT NULL,
    reading      integer NOT NULL CHECK (reading >= 0)
);
```
:::

**15.** ¿Qué código de error responderá el servidor si insertamos en `calls_112` una fila sin municipio, con `NULL` en su lugar?

:::{dropdown} Respuesta
`23502`, una infracción de `NOT NULL`. La fila no se insertará.
:::

**16.** ¿Cuántas filas hay del último día de la tabla? Primero averiguamos ese día y después contamos.

:::{dropdown} Respuesta
```sql
SELECT max(incident_date) FROM calls_112;
SELECT count(*) FROM calls_112 WHERE incident_date = '2026-11-19';
```

El último día es 2026-11-19, con 4 filas. Más adelante aprenderemos a hacer estas preguntas con una sola nota.
:::

## Explícalo con tus palabras

**17.** ¿Por qué una fecha guardada como texto «miente» al compararla, y una fecha de tipo `date`, no?

:::{dropdown} Respuesta
El texto se compara carácter a carácter de izquierda a derecha, y en nuestra forma el día va primero: el servidor compara días y casi nunca llega al año. El tipo `date` guarda el tiempo mismo, y las fechas se comparan como fechas.
:::

**18.** ¿Para qué escribir las reglas `NOT NULL` y `CHECK` en la propia tabla, si basta con revisar bien los datos antes de cargarlos?

:::{dropdown} Respuesta
Las personas nos equivocamos, y el servidor comprueba la regla en cada fila, siempre y para todos los clientes: DBeaver, QGIS, un script. Una fila incorrecta simplemente no entra en la tabla, y dentro de un año no tendremos que buscar de dónde ha salido una fila con cero incidencias.
:::

## Lo que hemos entendido

El tipo de la columna decide cómo entiende el servidor los valores. Una fecha escrita como texto se compara letra por letra, y `min` y `max` dan una respuesta equivocada sin ningún error. `to_date()` convierte un texto en una fecha según un patrón. Nuestra propia tabla la diseñamos con la orden `CREATE TABLE`: nombre, tipo y reglas de cada columna. `NOT NULL` prohíbe el valor vacío, y `CHECK`, un valor para el que la condición sea falsa; el servidor comprueba estas reglas en cada inserción. `INSERT INTO … SELECT` pasa los datos de una tabla a otra y, de paso, los pone en orden. `NULLIF` convierte la cadena vacía en `NULL`. `count(*)` cuenta todas las filas, y `count(columna)`, solo las filas que tienen valor en esa columna. Después del traspaso, una comprobación, igual que después de una carga.

## Trucos de programador

La tabla en bruto no se corrige: construimos al lado una tabla limpia. Así, cada paso de la limpieza se puede comprobar contra el original, y si algo sale mal, volvemos a construir la tabla limpia.

Las reglas `NOT NULL` y `CHECK` las escribimos en cuanto diseñamos la tabla. No son un trámite, sino lo que sabemos de los datos, escrito de forma que el servidor lo vigile por sí mismo. Dentro de un año alguien cargará un archivo nuevo con un error, y lo parará el servidor, no nosotros cuando ya se hayan sacado conclusiones.

Las fechas las guardamos con el tipo `date`, los números con `integer` u otros tipos numéricos, y nunca como texto. Un texto solo «se parece» a una fecha para una persona.

La nota `INSERT … SELECT` se ejecuta una sola vez. Si se ejecuta una segunda vez, las filas se añaden otra vez y la tabla pasa a tener 65 694 filas. La comprobación lo mostrará enseguida: el doble de filas que en la ficha.

## Dato curioso

Miremos otra vez cómo escribe DBeaver la fecha: `2012-06-15`. Es la forma de la norma internacional ISO 8601: año, mes, día, de lo más grande a lo más pequeño. PostgreSQL también muestra las fechas así por defecto, y la norma SQL exige precisamente esta forma [6]. Tiene una propiedad muy práctica: incluso guardada como texto, ordenarla letra por letra da el mismo orden que el tiempo. Primero se comparan los años, después los meses y después los días. Nuestro problema del principio de la lección vino de que en el archivo la fecha está escrita al revés, con el día primero. Por eso, cuando escribimos nosotros una fecha en el nombre de un archivo o en una tabla, ponemos primero el año: `2026-12-15`, y no `15/12/2026`.

## Errores posibles

**`relation "calls_112" already exists`, código `42P07`.** La orden `CREATE TABLE` se ha ejecutado una segunda vez, y la tabla ya existe [7]. No se ha roto nada: la tabla y los datos están en su sitio. No hace falta ejecutar esta orden otra vez.

**La tabla tiene 65 694 filas en lugar de 32 847.** La nota `INSERT … SELECT` se ha ejecutado dos veces. La tabla se puede vaciar conservando su estructura con la orden `TRUNCATE calls_112;`, y después se hace el traspaso una sola vez. Antes de `TRUNCATE` comprobamos que estamos en la tabla correcta: la orden borra todas sus filas.

**`null value in column "incident_date" of relation "calls_112" violates not-null constraint`, código `23502`.** Una fila no tiene valor donde hay `NOT NULL` [7]. Buscamos de dónde ha salido el valor vacío.

**Triángulo amarillo y «Table … not found», aunque la tabla existe.** Es un aviso del editor de DBeaver, no del servidor: el editor todavía no sabe que existe la tabla nueva. La nota se ejecuta igualmente.

**La tabla nueva no aparece en el árbol.** Seleccionamos la propia carpeta **Tables** y pulsamos `F5`.

## Tres preguntas

**19. ¿Por qué `max(fecha)` en la tabla en bruto ha devuelto 31/12/2025, si los datos llegan hasta noviembre de 2026?**

:::{dropdown} Respuesta
En la tabla en bruto, `fecha` es texto, y el texto se compara carácter por carácter, de izquierda a derecha. En la fecha va primero el día, y `31` es mayor que `19`, así que la «última» ha resultado ser `31/12/2025`. La comparación no ha llegado al año.
:::

**20. ¿Por qué la columna `locality` no tiene la regla `NOT NULL`?**

:::{dropdown} Respuesta
Porque en 9 533 filas no se anotó la localidad. Con la regla `NOT NULL`, el servidor se habría negado a pasar esas filas, y el traspaso entero no se habría hecho.
:::

**21. ¿En qué se diferencian `count(*)` y `count(locality)`?**

:::{dropdown} Respuesta
`count(*)` cuenta todas las filas. `count(locality)` cuenta solo las filas en las que `locality` tiene valor, es decir, no es `NULL`. En nuestra tabla son 32 847 y 23 314.
:::

## Ejercicio

**22.** Comprobemos la segunda regla, `NOT NULL`. Intentamos insertar una fila sin fecha: en el lugar de la fecha escribimos `NULL`, y ponemos 1 incidencia, para no incumplir `CHECK`. Antes de ejecutarla, pensamos: ¿qué regla se incumplirá y con qué código de error responderá el servidor?

:::{dropdown} Respuesta
La nota:

```sql
INSERT INTO calls_112 (incident_date, municipality, locality, incident_type, incidents)
VALUES (NULL, 'Lena', NULL, 'Caída de árbol', 1);
```

El servidor la rechazará:

```text
SQL Error [23502]: ERROR: null value in column "incident_date" of relation "calls_112" violates not-null constraint
  Detail: Failing row contains (null, Lena, null, Caída de árbol, 1).
```

Es el código `23502`, infracción de `NOT NULL`. La fila no se ha insertado: la tabla sigue teniendo 32 847 filas.
:::

## Fuentes

1. PostgreSQL 18 Documentation, 9.8. Data Type Formatting Functions: `to_date` y los patrones `DD`, `MM`, `YYYY` — https://www.postgresql.org/docs/18/functions-formatting.html (consultado el 15.12.2026).
2. PostgreSQL 18 Documentation, 5.5. Constraints: `CHECK` y `NOT NULL` — https://www.postgresql.org/docs/18/ddl-constraints.html (consultado el 15.12.2026).
3. PostgreSQL 18 Documentation, INSERT: inserción de filas desde `VALUES` o desde `SELECT` — https://www.postgresql.org/docs/18/sql-insert.html (consultado el 15.12.2026).
4. PostgreSQL 18 Documentation, 9.18. Conditional Expressions: `NULLIF` devuelve `NULL` si los dos valores son iguales y, si no, el primer valor — https://www.postgresql.org/docs/18/functions-conditional.html (consultado el 15.12.2026).
5. PostgreSQL 18 Documentation, 9.21. Aggregate Functions: `count(*)` y `count(expresión)` — https://www.postgresql.org/docs/18/functions-aggregate.html (consultado el 15.12.2026).
6. PostgreSQL 18 Documentation, 8.5. Date/Time Types: el tipo `date` ocupa 4 bytes; la salida por defecto es ISO, y la norma SQL exige el formato ISO 8601 — https://www.postgresql.org/docs/18/datatype-datetime.html (consultado el 15.12.2026).
7. PostgreSQL 18 Documentation, Appendix A. PostgreSQL Error Codes: clase `23`, Integrity Constraint Violation; `23514` check_violation, `23502` not_null_violation, `42P07` duplicate_table — https://www.postgresql.org/docs/18/errcodes-appendix.html (consultado el 15.12.2026).
8. Ficha de los datos del libro, `data/README.md` — https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md. Datos: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» Todos los números de la lección se han obtenido con consultas a las tablas `calls_112_raw` y `calls_112` el 15.12.2026.
