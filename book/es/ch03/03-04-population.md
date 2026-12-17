---
title: "Lección 3.4. Una tabla ajena en la base de datos"
---

Los servicios de estadística, los ministerios y las empresas publican tablas para que las lean personas. En esas tablas los miles van separados con un punto, entre las filas hay totales, y el código y el nombre están escritos en la misma celda. Hoy cargamos una tabla así, la población de los municipios de Asturias del INE (Instituto Nacional de Estadística), buscamos en ella todo lo que nos impida calcular y construimos a partir de ella una tabla limpia. Este es el camino que se sigue con cualquier tabla ajena, de cualquier fuente y en cualquier base de datos.

## Calentamiento

Respondemos nosotros, sin pista; las respuestas están al final de la lección.

**1.** ¿En qué se diferencia `HAVING` de `WHERE`?

:::{dropdown} Respuesta
`WHERE` selecciona filas sueltas antes de agrupar; `HAVING`, montones después de agrupar, según sus resúmenes.
:::

**2.** ¿Por qué `7 / 2` da 3, y `7.0 / 2` da `3.5`?

:::{dropdown} Respuesta
`7` y `2` son enteros, y el servidor hace una división entera y tira el resto. Si uno de los números tiene decimales, la división también los tiene.
:::

**3.** ¿En qué se diferencia `NULL` de un texto vacío `''`?

:::{dropdown} Respuesta
`NULL`: no hay valor, es desconocido. `''`: hay valor, es un texto de cero caracteres.
:::

**4.** ¿Por qué `count(DISTINCT locality)` cuenta nombres y no lugares?

:::{dropdown} Respuesta
Los nombres se repiten en distintos municipios, y un lugar lo da la pareja «municipio + localidad».
:::

## Lo que ya hicimos y qué cambia hoy

Ya hemos llevado una vez un archivo a la base de datos: la tabla de llamadas al 112 sobre árboles y líneas eléctricas.

**Cómo fue.** El archivo `sepa_112_trees_powerlines_2012_2026.csv` venía con una ficha de los datos. La ficha decía de antemano todo lo necesario: el separador es el punto y coma, la codificación es UTF-8 y la primera línea tiene los nombres de las columnas. También traía los números de control: 32 847 filas y 35 461 incidencias. Cargamos el archivo con el asistente **Import Data** de DBeaver. El archivo lo leyó el propio DBeaver, y también eligió él los tipos de las columnas, mirando las primeras líneas. Salió la tabla en bruto `calls_112_raw`, con todo como en el archivo. Después la comprobamos con la ficha mediante la nota `SELECT count(*), sum(numero_incidencias) FROM calls_112_raw;`. Luego construimos la tabla limpia `calls_112`: la fecha se guarda como fecha, y la cadena vacía se ha sustituido por `NULL`.

Todo salió casi sin problemas por dos razones. La primera, que el archivo ya estaba organizado como una tabla para una base de datos: una fila es un suceso, los números son enteros sencillos, no hay filas de totales y en cada celda hay un solo valor. La segunda, que teníamos la ficha: alguien había descrito el archivo y calculado los números de control de antemano.

**Qué cambia hoy.** Lo más frecuente es que el archivo llegue de otra organización, hecho para personas y sin ficha. Hoy tenemos justo un archivo así.

| | Llamadas al 112 | Población del INE |
|---|---|---|
| De dónde viene el archivo | del repositorio del libro, con ficha | de la web del INE, una tabla para personas |
| Quién ha dicho cómo es el archivo | la ficha | nadie: lo averiguamos nosotros |
| Números | enteros sencillos: `3` | con punto de miles: `1.476` |
| Filas | todas del mismo tipo | entre los municipios, el total de la provincia |
| Los mismos datos | una vez | tres veces: hombres, mujeres y todos juntos |
| Celda | un valor | el código y el nombre juntos: `33001 Allande` |
| Quién lee el archivo | DBeaver, el asistente de importación | el propio servidor, con la orden `COPY` |
| Quién decide los tipos de las columnas | DBeaver los adivina mirando las primeras líneas | nosotros, después de revisar los datos |
| Número de control | de la ficha | del propio archivo: el total de la provincia |

El orden de trabajo es el mismo: archivo → tabla en bruto → revisión → tabla limpia → comprobación. Pero hoy cada paso es más difícil, y para cada uno hace falta una herramienta nueva.

**Para qué queremos la población.** El número de llamadas, por sí solo, no dice si es mucho o poco para un lugar concreto. Para comparar lugares de forma justa hay que tener en cuenta su tamaño, y para eso hace falta una segunda tabla: cuánta gente vive en cada municipio. Unir dos tablas es un tema grande aparte. Primero, la segunda tabla tiene que llegar a la base de datos, y tenemos que poder fiarnos de ella.

## Qué vamos a aprender

El objetivo de la lección:

**tomar una tabla publicada sin ficha, cargarla en la base de datos sin pérdidas, encontrar nosotros mismos sus trampas y construir una tabla limpia de la que podamos fiarnos.**

Después de la lección sabremos:
- cargar un CSV con la orden SQL `COPY`. Esta orden se puede guardar en la hoja y repetir en cualquier programa que se conecte a PostgreSQL;
- guardar primero los datos ajenos como texto, sin adivinar nada, y solo después convertirlos en números;
- revisar una tabla desconocida con resúmenes y encontrar en ella filas de totales, desgloses de los mismos datos, valores vacíos y números con un formato ajeno;
- convertir un texto en cualquier tipo con `CAST` sin caer en la trampa en la que no hay error, pero el número está mal;
- cortar un texto en partes con las funciones `split_part`, `substr` y `replace`;
- comprobar el resultado cuando no hay ficha: la suma de las partes tiene que coincidir con el total que da la propia fuente.

## Una tabla para personas y una tabla para la base de datos

Este es el principio de nuestro archivo:

```text
Municipios;Sexo;Periodo;Total
33001 Allande;Total;2026;1.476
33001 Allande;Total;2025;1.506
33001 Allande;Total;2024;1.530
```

Una persona lo lee sin esfuerzo: el municipio de Allande, con el código 33001, todos los habitantes juntos, el año 2026, 1476 personas. Para la base de datos aquí hay tres trampas a la vez:

| Qué hay en el archivo | Cómo lo entiende una persona | Qué entenderá la base de datos si no la ayudamos |
|---|---|---|
| `33001 Allande` | un código y un nombre | un solo texto de 13 caracteres |
| `1.476` | mil cuatrocientos setenta y seis | uno coma cuatrocientos setenta y seis |
| la fila `33 Asturias` | el total de toda la provincia | un municipio más |

Una tabla para una base de datos tiene otras reglas:
- **un valor en cada celda**: el código por un lado y el nombre por otro;
- **un número se guarda como número**, sin separadores de miles;
- **todas las filas son del mismo tipo**: si la tabla es de municipios, en ella solo hay municipios, sin totales;
- **la falta de valor se escribe como `NULL`**. En SQL, `NULL` es una marca especial de «valor desconocido». No es un cero ni una cadena vacía.

Toda la lección consiste en pasar de la primera forma a la segunda.

## El plan de trabajo

```text
1. download the original file      ->  file in the data folder, never edited
2. create a raw table of text      ->  population_raw: nothing is guessed
3. load the file with COPY         ->  every line of the file is a row
4. look at the table with totals   ->  how many rows, which values, which years
5. find the traps                  ->  total rows, empty values, dots in numbers
6. try every conversion on one value
7. build the clean table           ->  population: code, name, year, number
8. check against the source        ->  sum of municipalities = province total
```

La regla principal: el archivo original y la tabla en bruto no se tocan nunca. Todas las correcciones las hacemos por el camino de la tabla en bruto a la limpia. Así, cualquier paso se puede repetir desde el principio, y el original siempre está a mano para comparar.

## Paso 1. Descargamos el original

La tabla se llama **«Asturias: Población por municipios y sexo»**, y en la web del INE tiene el número 2886. Contiene las cifras oficiales de población según el Padrón municipal, el registro municipal de habitantes. Las cifras están referidas al 1 de enero de cada año, y las de 1996, al 1 de mayo [6].

- La página de la tabla: https://www.ine.es/jaxiT3/Tabla.htm?t=2886
- El archivo: https://www.ine.es/jaxiT3/files/t/es/csv_bdsc/2886.csv
- Una copia de ese archivo, descargada el 16.12.2026, en el repositorio del libro: https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/ine_population_asturias.csv. Cada año el INE añade un año nuevo, y entonces los números de la lección solo cuadrarán con esta copia.

Abrimos el enlace del archivo. El navegador descargará `2886.csv` en la carpeta **Downloads**. Si en lugar de descargarlo el navegador muestra el texto, guardamos la página con **File → Save As…**.

Pasamos el archivo a la carpeta de datos del libro, `~/projects/spatial-sql-lessons/data/`, y le cambiamos el nombre a `ine_population_asturias.csv`: en Finder seleccionamos el archivo y pulsamos `Return`. A partir de aquí, en el libro, este archivo se llama solo así. Por el nombre se entiende qué contiene: la población de Asturias del INE.

Las condiciones del INE: los datos estadísticos son abiertos, con licencia CC BY 4.0, y hay que citar la fuente. Nosotros vamos a modificar los datos: cortarlos y convertirlos en números. Por eso la atribución es esta: «Elaboración propia con datos extraídos del sitio web del INE: www.ine.es».

## Paso 2. Una tabla en bruto de texto

En DBeaver, en el panel **Connections**, seleccionamos la conexión **pajares** y después abrimos el menú **SQL ▾ → New SQL script**. Se abre una hoja nueva y vacía para las notas a la base de datos `pajares`. Todas las notas de la lección las escribimos en ella.

La primera nota crea una tabla vacía para el archivo. Una tabla se crea con la orden **`CREATE TABLE`**: después va el nombre de la tabla y, entre paréntesis y separadas por comas, las columnas. De cada columna escribimos el nombre y el tipo, es decir, qué se guarda en ella. Cuatro columnas, como en el archivo, y **todas de tipo `text`**, texto de cualquier longitud:

```sql
CREATE TABLE population_raw (
    municipio text,
    sexo      text,
    periodo   text,
    total     text
);
```

¿Por qué todo texto, incluso el año y el número de habitantes? En este paso todavía no sabemos qué hay de verdad en el archivo, y no tenemos una ficha que nos lo diga. Si declaramos `total` como número entero, el primer `1.476` dará un error y no se cargará nada. Si lo declaramos como número decimal, la base de datos leerá sin decir nada `1.476` como uno coma cuatrocientos setenta y seis, y tendremos un municipio en el que vive persona y media. El texto lo acepta todo y no cambia nada. Así obtendremos una copia exacta del archivo, y qué es cada cosa lo decidiremos nosotros cuando hayamos mirado los datos.

En la tabla en bruto no hay reglas para los valores, como «no puede estar vacío». Tiene que aceptar el archivo tal como es, con todas sus rarezas. Las reglas llegarán en la tabla limpia.

Los nombres de las columnas repiten la cabecera del archivo en minúsculas: así se ve de dónde viene cada columna. La tabla limpia tendrá los nombres en inglés.

`⌘↩`:

![Fig. 1. La orden CREATE TABLE (1); la respuesta en la pestaña Statistics: Updated Rows 0 (2).](../../images/ch03/03-04-01-create-raw.png)

A una orden que no devuelve filas, DBeaver responde con la pestaña **Statistics**. **`Updated Rows 0`**: no ha cambiado ninguna fila. Es lo esperado: la tabla está creada y de momento vacía. En la línea **Query**, el servidor ha repetido nuestra orden, lo que significa que la ha aceptado entera.

## Paso 3. Cargamos el archivo: `COPY`

Ahora le escribimos al servidor una nota: «lee tú este archivo y mete sus líneas en la tabla que ya está preparada». Para eso SQL tiene la orden **`COPY`**:

```sql
COPY population_raw
FROM '/Users/<name>/projects/spatial-sql-lessons/data/ine_population_asturias.csv'
WITH (FORMAT csv, DELIMITER ';', HEADER true);
```

Vamos por partes:

- **`COPY population_raw`**: «copia las filas en la tabla `population_raw`».
- **`FROM '…'`**: de dónde copiar: la ruta completa del archivo, entre comillas simples. La ruta empieza por `/Users/` y el nombre de usuario del Mac. El carácter `~` aquí no funciona: lo entiende Terminal, no el servidor. La forma más segura de obtener la ruta es esta: seleccionar el archivo en Finder, pulsar el botón derecho del ratón y mantener pulsada `⌥` (Option). En el menú aparece la opción **Copy "ine_population_asturias.csv" as Pathname**. La ruta pasa al portapapeles, y solo queda pegarla entre las comillas.
- **`FORMAT csv`**: el archivo está en formato CSV: los valores de una línea van separados por un carácter, y un valor entre comillas dobles puede contener ese mismo carácter.
- **`DELIMITER ';'`**: en este archivo, el separador es el punto y coma. Si no lo indicamos, para CSV el servidor espera una coma [1]. En los archivos españoles se usa el punto y coma porque en España la coma separa la parte decimal de un número.
- **`HEADER true`**: la primera línea del archivo es la cabecera con los nombres de las columnas, y hay que saltarla [1].

Cómo ocurre:

```text
DBeaver  --- "COPY ... FROM '/Users/.../file.csv'" --->  server
server   --- opens the file itself, line by line   --->  file on disk
server   --- writes each line as a row             --->  population_raw
server   --- "COPY 7347"                           --->  DBeaver
```

Aquí DBeaver solo entrega la nota. El archivo lo abre el propio servidor, así que la ruta se escribe **desde el punto de vista del servidor** [1]. Nuestro servidor funciona en el mismo Mac que DBeaver, así que la ruta es la misma que en Finder. Si el servidor está en otro ordenador, el archivo tiene que estar allí. Si no se puede poner allí, se usa otra forma: el programa cliente lee el archivo en su propio ordenador y envía las filas al servidor. En DBeaver así funciona el asistente **Import Data**.

**En Windows y Linux** la ruta también se escribe desde el punto de vista del servidor, pero hay una diferencia. Allí el servidor no trabaja en nuestro nombre, sino con una cuenta de servicio: en Windows suele ser NETWORK SERVICE; en Linux, el usuario `postgres` [7]. Así lo dice la documentación; en Windows y Linux no lo hemos comprobado. Las carpetas del usuario le están cerradas, y `COPY` responderá con el error `could not open file … for reading: Permission denied`. Por eso dejamos el archivo donde puede mirar cualquier usuario del ordenador: en Windows, en la carpeta `C:\Users\Public`; en Linux, en `/tmp`. En la ruta de Windows escribimos barras normales: así el servidor entiende la ruta sin caracteres especiales.

```sql
COPY population_raw
FROM 'C:/Users/Public/ine_population_asturias.csv'
WITH (FORMAT csv, DELIMITER ';', HEADER true);
```

En Linux, la línea `FROM` será así: `FROM '/tmp/ine_population_asturias.csv'`. Si ni así funciona, queda el asistente **Import Data**, con el que cargamos la tabla del 112: elegimos la tabla ya creada `population_raw`, y DBeaver envía él mismo las filas al servidor.

`COPY` tiene una gran ventaja. Es una línea normal de SQL. Se puede guardar en la hoja, repetir dentro de un mes con un archivo nuevo y ejecutar desde cualquier programa que se conecte a PostgreSQL: DBeaver, `psql` en Terminal, un script de Python.

Leer un archivo del disco del ordenador es un permiso serio. Por eso `COPY` desde un archivo solo está permitida al superusuario de la base de datos o a un usuario con un rol especial para leer archivos del servidor [1]. Nuestro usuario de Postgres\.app es superusuario.

**Predicción.** El archivo tiene 7348 líneas contando la cabecera. ¿Cuántas filas tendrá la tabla?

Ponemos el cursor en la nota `COPY` y pulsamos `⌘↩`. DBeaver ejecuta la nota en la que está el cursor.

![Fig. 2. La orden COPY (1); Updated Rows 7347 (2).](../../images/ch03/03-04-02-copy.png)

**`Updated Rows 7347`**: todas las líneas del archivo menos la cabecera. El servidor informa de cuántas filas ha copiado [1]. La carga ha tardado unas centésimas de segundo (**Execute time**).

## Paso 4. Revisamos una tabla desconocida con resúmenes

La tabla está cargada, pero todavía no la conocemos, y no hay ficha. La conocemos nosotros mismos haciéndole preguntas. Mirar 7347 filas a ojo no tiene sentido. Para estas preguntas están las funciones de agregado y `GROUP BY`.

Una **función de agregado** resume muchas filas en un número:
- `count(*)` cuenta las filas;
- `min(columna)` y `max(columna)` dan el valor más pequeño y el más grande.

**`GROUP BY columna`** reparte las filas en montones: en cada montón entran las filas con el mismo valor en esa columna. Entonces la función de agregado calcula un número para cada montón por separado.

**Pregunta 1: ¿qué valores hay en `sexo` y cuántas filas tiene cada uno?**

```sql
SELECT sexo, count(*) AS n_rows
FROM population_raw
GROUP BY sexo
ORDER BY sexo;
```

Se lee así: reparte las filas de `population_raw` según los valores de `sexo`, muestra de cada montón el valor y el número de filas, y ordénalos alfabéticamente. `AS n_rows` le da a la columna de la respuesta un nombre claro.

![Fig. 3. El reparto por sexo (1); tres montones de 2449 filas (2).](../../images/ch03/03-04-03-sexo.png)

Tres filas: `Hombres`, `Mujeres` y `Total`, con 2449 filas cada una. Son tres desgloses de los mismos datos: hombres, mujeres y todos juntos. Por lo tanto, cada municipio tiene en el archivo tres filas por año. Si las sumamos todas, cada habitante se contará dos veces: una en `Hombres` o `Mujeres` y otra en `Total`. Para la población tomamos solo `Total`.

**Pregunta 2: ¿qué años hay y cuántos municipios distintos?**

```sql
SELECT count(DISTINCT periodo) AS n_years,
       min(periodo) AS first_year,
       max(periodo) AS last_year,
       count(DISTINCT municipio) AS n_municipios
FROM population_raw;
```

`count(DISTINCT columna)` no cuenta filas, sino los valores **distintos** de la columna. Si el año 2026 aparece 237 veces en la tabla, `count(DISTINCT periodo)` lo contará una vez. Aquí no hay `GROUP BY`, así que toda la tabla es un solo montón, y la respuesta tendrá una sola fila.

![Fig. 4. La nota con count(DISTINCT …), min y max (1); la respuesta: 31 años, de 1996 a 2026, y 79 valores distintos de municipio (2).](../../images/ch03/03-04-04-years.png)

**31 años, de 1996 a 2026, y 79 valores distintos de `municipio`.**

Miremos las cabeceras de las columnas de la respuesta. `n_years` y `n_municipios` llevan el icono `123`, y los números van alineados a la derecha: son números, los ha calculado `count`. `first_year` y `last_year` llevan el icono `A-Z`, y `1996` y `2026` van alineados a la izquierda: son texto. `min` y `max` han devuelto un valor del mismo tipo que la columna `periodo`, que es de texto.

`min` y `max` comparan el texto carácter por carácter, de izquierda a derecha, como las palabras de un diccionario. Aquí la respuesta es correcta: todos los años están escritos con exactamente cuatro cifras, y comparar por caracteres coincide con comparar por número. Si en el texto hubiera fechas como `28/10/2018`, primero se compararía el día, y la respuesta estaría mal.

Asturias tiene 78 municipios. ¿De dónde sale el 79.º?

## Paso 5. Buscamos las trampas

### Trampa 1: la fila de total

Cada municipio tiene un código de cinco cifras: `33001`, `33033`. Buscamos los valores cuya primera palabra no tiene cinco caracteres. Hacen falta dos funciones:

- **`split_part(texto, separador, número)`** corta el texto por el separador y devuelve el trozo con el número indicado [4];
- **`length(texto)`** devuelve el número de caracteres del texto [4]. Los espacios y los signos de puntuación también cuentan.

```sql
SELECT municipio, count(*) AS n_rows
FROM population_raw
WHERE length(split_part(municipio, ' ', 1)) <> 5
GROUP BY municipio;
```

`WHERE` selecciona las filas que cumplen la condición, y `<>` significa «distinto de». Así funciona con una fila:

- `split_part('33001 Allande', ' ', 1)` corta el texto por el espacio y toma el primer trozo: `33001`;
- `length('33001')` = 5. La condición «distinto de 5» no se cumple, y la fila no pasa.

![Fig. 5. La búsqueda de códigos que no tienen cinco caracteres (1); un montón: 33 Asturias, 93 filas (2).](../../images/ch03/03-04-05-total-row.png)

**`33 Asturias`, 93 filas.** `33` es el código de la provincia, no de un municipio. Es el total de toda Asturias: 31 años, tres filas por año. El INE lo ha puesto en la misma tabla para que una persona vea las partes y el todo. Para la base de datos es peligroso: si sumamos la población de todas las filas, la provincia entrará en la suma dos veces, con sus 78 municipios y otra vez con la fila de total. Esta fila no la pasamos a la tabla limpia. Pero tampoco nos olvidamos de ella: al final de la lección será nuestro número de control.

### Trampa 2: los valores vacíos

¿Hay filas sin número?

```sql
SELECT periodo, count(*) AS n_rows
FROM population_raw
WHERE total = ''
GROUP BY periodo;
```

`''` son dos comillas simples seguidas: una **cadena vacía**, un texto de cero caracteres. Para la base de datos, la cadena vacía y `NULL` son cosas distintas. `NULL` significa «no hay valor». La cadena vacía significa que hay un valor, un texto, solo que con cero letras. Como con una hoja de papel: `NULL` es que no hay hoja, y `''` es que hay hoja, pero en blanco. Se buscan de forma distinta: la cadena vacía, comparando con `= ''`, y `NULL`, con la comprobación especial `IS NULL`. El `=` normal no funciona con `NULL`: comparar con algo desconocido da un resultado desconocido, y la fila no pasa.

![Fig. 6. La búsqueda de cadenas vacías en total (1); un montón: el año 1997, 237 filas (2).](../../images/ch03/03-04-06-empty-1997.png)

**El año 1997, 237 filas**, es decir, todas las filas de ese año: 79 valores de `municipio`, con tres filas cada uno. La causa está en la historia del propio padrón. Las series del INE empiezan en 1996, con cifras a 1 de mayo, y la primera actualización con el nuevo sistema fue la revisión a 1 de enero de 1998 [5]. No hay cifras a 1 de enero de 1997.

En el archivo está escrito así: `33001 Allande;Total;1997;""`. Dos comillas dobles son una cadena vacía. `COPY` en formato CSV tiene una sutileza: un hueco sin comillas el servidor lo lee como `NULL`, y `""`, como cadena vacía [1]. El INE puso comillas, así que en la tabla ha quedado una cadena vacía. Pero por su sentido es un «valor desconocido», y en la tabla limpia tiene que haber `NULL`.

Para eso está la función **`NULLIF(a, b)`**. Si `a` es igual a `b`, devuelve `NULL`; si no, devuelve `a`. Por lo tanto:
- `NULLIF('', '')` → `NULL`;
- `NULLIF('1.476', '')` → `'1.476'`, sin cambios.

### Trampa 3: el punto en los números

En España, como en muchos países de Europa, el punto separa los miles y la coma separa la parte decimal. En SQL es al revés: la parte decimal la separa el punto, y `3.5` es tres y medio.

Comprobamos qué pasa si convertimos sin más el texto `'1.476'` en un número. Pasar un valor de un tipo a un valor de otro tipo se llama **convertir el tipo**. En SQL se escribe así [2]:

```sql
CAST(value AS type)
```

Aquí value es el valor y type, el tipo al que convertimos. En PostgreSQL lo mismo se puede escribir más corto: `valor::tipo`. La forma `CAST` viene de la norma SQL y funciona en cualquier base de datos, y `::` es una vieja costumbre de PostgreSQL [2]. En el libro escribimos `CAST`. Conviene reconocer la forma `::`: aparece a menudo en el código de otros.

Lo comprobamos sin tabla. Una nota `SELECT` puede funcionar como una calculadora: si no escribimos `FROM`, el servidor simplemente calcula lo que hemos escrito y devuelve una fila. Primero, la primera comprobación:

```sql
SELECT CAST('1.476' AS integer) AS as_integer;
```

`integer` es un número entero.

![Fig. 7. La conversión de '1.476' a integer (1) y el rechazo del servidor: error 22P02 (2).](../../images/ch03/03-04-07-cast-integer.png)

El servidor se ha negado:

```text
SQL Error [22P02]: ERROR: invalid input syntax for type integer: "1.476"
  Position: 13
```

- **`22P02`** es el código de error: el valor está escrito de forma que el servidor no puede leerlo como un valor del tipo pedido.
- **«invalid input syntax for type integer»**: «escritura no válida para el tipo integer». En un número entero no puede haber un punto.
- **`Position: 13`**: el número del carácter de la nota en el que el servidor ha tropezado. `SELECT CAST(` son 12 caracteres, y el decimotercero es la comilla con la que empieza `'1.476'`.

El servidor dice honestamente que no lo entiende. Es un buen error: se ve. A la izquierda de la nota, DBeaver ha puesto un triángulo rojo y ha subrayado el texto `'1.476'`: así se marca en la hoja una nota que ha terminado con error. Ahora, la segunda comprobación:

```sql
SELECT CAST('1.476' AS numeric) AS as_numeric;
```

`numeric` es un número con parte decimal.

![Fig. 8. La conversión de '1.476' a numeric (1): la respuesta es 1.476, sin error (2).](../../images/ch03/03-04-08-cast-numeric.png)

La respuesta es `1.476`, sin ningún error: uno coma cuatrocientos setenta y seis. El icono `123` y el número alineado a la derecha: el servidor ha convertido honestamente el texto en un número, solo que en otro número. Si hubiéramos cargado así la tabla, en Allande vivirían persona y media, y las notas seguirían funcionando tan tranquilas. **Hay respuesta, no hay error, y el número está mal. Es el error más peligroso del trabajo con datos.** Por eso el tipo no lo adivinamos: lo decidimos nosotros después de mirar los datos.

El camino correcto es quitar primero los puntos y después convertir a número entero. Los quita la función **`replace(texto, qué, por qué)`**: sustituye en el texto todas las apariciones de un trozo por otro. Sustituimos el punto por una cadena vacía:

```sql
SELECT replace('1.021.412', '.', '') AS no_dots,
       CAST(replace('1.021.412', '.', '') AS integer) AS as_integer;
```

![Fig. 9. replace y CAST (1); no_dots, el texto sin puntos (2); as_integer, un número entero (3).](../../images/ch03/03-04-09-replace.png)

Los dos puntos del número han desaparecido. Las dos columnas de la respuesta muestran el mismo número de dos formas:

| Columna | Icono | Cómo se muestra | Qué es |
|---|---|---|---|
| `no_dots` | `A-Z` | `1021412`, alineado a la izquierda | un texto de siete caracteres |
| `as_integer` | `123` | `1,021,412`, alineado a la derecha | un número entero |

Las comas de `1,021,412` las ha puesto DBeaver para que el número grande se lea mejor. En la base de datos se guarda simplemente el número 1021412. Aquí la coma es solo una forma de mostrarlo en la cuadrícula, como en todos los números de las respuestas de DBeaver.

## Paso 6. Cortamos el código y el nombre

El código son los cinco primeros caracteres, y el nombre, todo lo que va después del espacio, desde el séptimo carácter. Hacen falta dos funciones:

- **`split_part(municipio, ' ', 1)`**: el primer trozo, hasta el espacio: el código;
- **`substr(municipio, 7)`**: la parte del texto desde el 7.º carácter hasta el final: el nombre. `substr` viene de *substring*, «subcadena».

¿Por qué el nombre no con `split_part`? En los nombres también hay espacios: `33005 Belmonte de Miranda`. `split_part(…, ' ', 2)` devolvería solo `Belmonte`. En cambio, `substr` desde el séptimo carácter lo toma todo hasta el final.

Lo comprobamos con el nombre más incómodo, con espacio y coma:

```sql
SELECT split_part('33023 Franco, El', ' ', 1) AS ine_code,
       substr('33023 Franco, El', 7) AS name;
```

![Fig. 10. split_part y substr con un solo valor (1): el código 33023 y el nombre Franco, El (2).](../../images/ch03/03-04-10-split.png)

`33023` y `Franco, El`: el código y el nombre se han separado. Las dos columnas llevan el icono `A-Z`: las dos funciones cortan texto y devuelven texto.

El INE escribe el nombre así: `Franco, El`, con el artículo detrás de una coma. En la tabla de llamadas al 112, este mismo municipio aparece como `Franco (El)`. Un mismo lugar se llama de forma distinta en fuentes distintas, pero el código del INE es el mismo en todas partes donde se usa. Por eso, las tablas de fuentes distintas se relacionan con más seguridad por el código que por el nombre.

## Paso 7. La tabla limpia

La tabla limpia la diseñamos como debe ser una buena tabla para una base de datos: cada columna con su tipo y sus reglas.

```sql
CREATE TABLE population (
    ine_code     text    NOT NULL,
    municipality text    NOT NULL,
    year         integer NOT NULL,
    population   integer CHECK (population >= 0)
);
```

Después del tipo de una columna se puede escribir una regla, y el servidor la comprobará él solo en cada inserción de una fila:
- **`NOT NULL`**: no puede estar vacía. El servidor no dejará entrar una fila sin valor en esa columna.
- **`CHECK (condición)`**: el valor tiene que cumplir la condición. El servidor no dejará entrar una fila para la que la condición sea falsa.

| Columna | Tipo | Regla | Por qué |
|---|---|---|---|
| `ine_code` | `text` | no vacía | el código del INE, por ejemplo `33033`. Son cifras, pero es texto: con él no se calcula, y puede empezar por cero (los códigos de los municipios de Álava empiezan por `01`) |
| `municipality` | `text` | no vacía | el nombre en la forma del INE |
| `year` | `integer` | no vacía | el año: se compara y se calcula con él |
| `population` | `integer` | no menor que cero | el número de habitantes no puede ser negativo. Aquí no hay `NOT NULL`: de 1997 no hay cifras, y el valor es honestamente desconocido |

`⌘↩`:

![Fig. 11. CREATE TABLE con reglas (1); Updated Rows 0 (2); el mensaje de DBeaver sobre la tabla nueva (3).](../../images/ch03/03-04-11-create-clean.png)

`Updated Rows 0`: la tabla vacía está creada. Abajo a la derecha, DBeaver ha mostrado el mensaje **«Click to reload metadata for pajares. DDL statement(s) were executed»**. DDL (*Data Definition Language*, lenguaje de definición de datos) son las órdenes que cambian la estructura de la base de datos, como `CREATE TABLE`. DBeaver ha notado que en la base de datos hay una tabla nueva y propone volver a leer la lista de tablas. Se puede hacer clic en el mensaje o simplemente cerrarlo.

Pasamos los datos de la tabla en bruto a la limpia. Es una sola nota en dos partes: **`INSERT INTO … SELECT`**. `SELECT` saca las filas de la tabla en bruto y, de paso, las pone en orden. `INSERT INTO` mete el resultado en la tabla limpia. Las columnas van por parejas y en orden: la primera columna de `SELECT` va a la primera columna de la lista de `INSERT INTO`, la segunda a la segunda, y así sucesivamente.

```sql
INSERT INTO population (ine_code, municipality, year, population)
SELECT split_part(municipio, ' ', 1),
       substr(municipio, 7),
       CAST(periodo AS integer),
       CAST(replace(NULLIF(total, ''), '.', '') AS integer)
FROM population_raw
WHERE sexo = 'Total'
  AND length(split_part(municipio, ' ', 1)) = 5;
```

Qué les pasa a las columnas por el camino:

| De la tabla en bruto | Conversión | A la tabla limpia |
|---|---|---|
| `33033 Lena` | `split_part(…, ' ', 1)` | `ine_code` = `33033` |
| `33033 Lena` | `substr(…, 7)` | `municipality` = `Lena` |
| `'2026'` | `CAST(… AS integer)` | `year` = 2026 |
| `'10.560'` | quitar el punto y convertir a entero | `population` = 10560 |
| `''` (1997) | `NULLIF` da `NULL`; `replace` y `CAST` de `NULL` también dan `NULL` | `population` = `NULL` |

Las funciones van unas dentro de otras, y el servidor las ejecuta de dentro hacia fuera, como los paréntesis en aritmética: primero `NULLIF`, después `replace` y después `CAST`.

¿Por qué `replace` y `CAST` de `NULL` dan `NULL`? En SQL, casi cualquier cálculo con un valor desconocido da un resultado desconocido: si una parte es desconocida, el todo también lo es. Aquí esta regla trabaja a nuestro favor: la población desconocida sigue siendo desconocida y no se convierte en cero.

`WHERE` selecciona las filas antes del traspaso. Las dos condiciones van unidas con la palabra `AND`, y una fila pasa solo si se cumplen las dos: `sexo = 'Total'`, es decir, sin dividir entre hombres y mujeres, y un código de cinco caracteres, es decir, un municipio de verdad, sin el total de la provincia.

El servidor pasa todas las filas de golpe y comprueba cada una con las reglas de la tabla. Si una sola fila incumple una regla, no pasa ninguna.

**Predicción.** ¿cuántas filas pasarán? Tenemos 78 municipios y 31 años, y cada pareja «municipio-año» tiene una fila `Total`. No vamos a multiplicar de cabeza: que lo calcule el servidor como calculadora, con una nota sin `FROM`:

```sql
SELECT 78 * 31 AS expected_rows;
```

![Fig. 12. La nota calculadora (1): esperamos 2418 filas (2).](../../images/ch03/03-04-12-expected.png)

Esperamos 2418 filas. Ahora ejecutamos `INSERT`:

![Fig. 13. El traspaso INSERT … SELECT (1); Updated Rows 2418 (2); el triángulo amarillo de DBeaver junto a la nota (3).](../../images/ch03/03-04-13-insert.png)

**`Updated Rows 2418`**: han pasado exactamente las filas que esperábamos, y ninguna ha incumplido las reglas.

A la izquierda de `INSERT`, DBeaver ha puesto un triángulo amarillo y ha subrayado el nombre `population`. El aviso no es del servidor, sino del editor de DBeaver: comprueba las notas con la lista de tablas que leyó antes de que creáramos `population`. No afecta a cómo funcionan las notas: el traspaso se ha hecho. Más detalles al final del paso 8.

## Paso 8. Comprobación con la fuente

El traspaso se ha hecho sin errores, pero eso todavía no significa que se haya hecho bien. No hay ficha con números de control, así que lo comprobamos nosotros.

**Primero, la propia tabla: ¿cuántas filas hay, cuántas con número, cuántos municipios y cuántos años?**

```sql
SELECT count(*) AS n_rows,
       count(population) AS with_population,
       count(DISTINCT ine_code) AS n_municipalities,
       min(year) AS first_year,
       max(year) AS last_year
FROM population;
```

`count(*)` y `count(columna)` cuentan de forma distinta. `count(*)` cuenta todas las filas. `count(population)` cuenta solo las filas en las que `population` tiene valor, es decir, no es `NULL`. La diferencia entre las dos es el número de filas con valor desconocido.

![Fig. 14. La comprobación de la tabla nueva (1); la respuesta: 2418 filas, 2340 con número, 78 municipios, los años 1996–2026 (2).](../../images/ch03/03-04-14-check.png)

**2418 filas, 2340 con número, 78 municipios, los años 1996–2026.** La diferencia entre 2418 y 2340 son las 78 filas de 1997, una por municipio.

Ahora los años aparecen como `1,996` y `2,026`, con el icono `123` y alineados a la derecha. Es la misma coma para facilitar la lectura que DBeaver pone en cualquier número grande. En un año queda rara, pero en la base de datos se guarda simplemente 1996. Lo importante aquí es otra cosa: el año se ha convertido en número. Con él se puede comparar y calcular, y en la tabla en bruto era texto.

**La comprobación principal: ¿coincide nuestra suma con el total del propio INE?** La fila `33 Asturias` no la pasamos a la tabla limpia, pero sigue en la tabla en bruto. Es el total que calculó el propio INE. Ese será nuestro número de control. Sumamos la población de los 78 municipios en 2026 con la función `sum`, que suma los valores de una columna, y al lado mostramos la fila de total:

```sql
SELECT sum(population) AS sum_of_municipalities
FROM population
WHERE year = 2026;

SELECT total AS province_total
FROM population_raw
WHERE municipio = '33 Asturias'
  AND sexo = 'Total'
  AND periodo = '2026';
```

Son dos notas. Cada una se ejecuta por separado: ponemos el cursor en ella y pulsamos `⌘↩`.

![Fig. 15. La suma de los 78 municipios en 2026 (1): 1 021 412 (2).](../../images/ch03/03-04-15-sum.png)

![Fig. 16. La fila de total del INE en 2026 (1): el texto 1.021.412 (2).](../../images/ch03/03-04-16-province.png)

La primera nota ha dado **1 021 412**: DBeaver ha mostrado `1,021,412`, un número con el icono `123`. La segunda, `1.021.412`, el texto del archivo con el icono `A-Z`. Es el mismo número: la suma de nuestros 78 municipios coincide con el total del INE. Así que no se ha perdido ningún municipio, ninguno se ha contado dos veces y los puntos se han quitado bien. La fila de total, que era una trampa, se ha convertido en una comprobación.

**Y una respuesta de fondo: ¿cuánta gente vive en Lena, el municipio donde está Puerto de Pajares?**

```sql
SELECT year, population
FROM population
WHERE municipality = 'Lena'
  AND year IN (1996, 2026)
ORDER BY year;
```

`IN (1996, 2026)` significa «uno de los valores de la lista»: el año 1996 o el año 2026.

![Fig. 17. La población de Lena en 1996 y 2026 (1); la respuesta (2).](../../images/ch03/03-04-17-lena.png)

**14 323 personas en 1996 y 10 560 en 2026.** En treinta años, Lena se ha vaciado bastante.

**Los triángulos amarillos.** En la hoja, cada nota con la tabla `population` tiene un triángulo amarillo. Pasamos el ratón por encima:

![Fig. 18. El triángulo amarillo (1) y el aviso de DBeaver: «Table population not found» (2).](../../images/ch03/03-04-18-not-found.png)

**«Table population not found»**: «tabla no encontrada». Pero el servidor sí la ha encontrado: todas las notas con `population` han devuelto respuestas. Es un aviso del editor de DBeaver, no del servidor. El editor comprueba las notas con la lista de tablas que leyó antes de que creáramos `population`, y todavía no la ha actualizado. No afecta a cómo funcionan las notas.

**La tabla en el árbol.** En **Connections** desplegamos **pajares → Databases → pajares → Schemas → public → Tables** (si no se ven las tablas nuevas, seleccionamos **Tables** y pulsamos `F5`). Con doble clic en `population` se abre en una pestaña propia:

![Fig. 19. La tabla population en el árbol (1); sus columnas: los tipos y la regla Not Null (2).](../../images/ch03/03-04-19-table-editor.png)

En la pestaña **Properties** se ve la estructura de la tabla que definimos con la orden `CREATE TABLE`: `ine_code` y `municipality` son `text`, y `year` y `population`, `int4`. `int4` es otro nombre del mismo `integer`, un número entero de 4 bytes. En la columna **Not Null**, la marca `[v]` aparece en tres columnas, y en `population` está vacía: así lo hemos pensado. En el árbol, junto a `population`, se ve también la tabla en bruto `population_raw`.

## Guardamos la hoja

Guardamos la hoja (`⌘S`). Después, botón derecho en la pestaña de la hoja → **Rename File**, con el nombre nuevo `03_04_population.sql`. Es el script de la lección: la carga y la limpieza de la tabla de población.

![Fig. 20. La hoja guardada con el nombre 03_04_population (1).](../../images/ch03/03-04-20-saved.png)

## Con cualquier otro dato

Cada paso de esta lección se repite con cualquier tabla ajena:

| Paso | Pregunta que nos hacemos | Herramienta |
|---|---|---|
| tabla en bruto | ¿qué hay de verdad en el archivo? | todas las columnas `text`, `COPY` |
| revisión | ¿qué valores hay, cuántos, qué años? | `count`, `count(DISTINCT …)`, `min`, `max`, `GROUP BY` |
| filas de totales | ¿hay filas de otro tipo: totales, subtítulos? | `WHERE` con una condición sobre la forma del valor |
| desgloses | ¿hay una columna que divide los mismos datos en partes? | `GROUP BY` por ella; tomar un solo desglose |
| valores vacíos | ¿cómo está escrito «no hay datos»? | `NULLIF` |
| formato de los números | ¿qué separa los miles y qué separa la parte decimal? | `replace`, `CAST` |
| valores pegados | ¿hay dos valores en una misma celda? | `split_part`, `substr` |
| comprobación | ¿con qué comprobar si no hay ficha? | el total de la propia fuente: suma de las partes = total |

En otras tablas, las trampas son otras. En una exportación de un banco, la fecha puede estar escrita como texto en su propio orden. En un informe de un ministerio aparecen filas «Total de la región». En una tabla de estadística, en lugar de un número puede haber un signo de «no hay datos». La forma de buscarlas es la misma: primero texto, después revisión con resúmenes, después conversión y después comprobación.

## Encuentra el error

El servidor lo ha ejecutado todo sin un solo error. Buscamos por qué la respuesta no es la buena.

**5.** Queríamos la población de Allande en 2026. La respuesta es `1.476`.

```sql
SELECT CAST('1.476' AS numeric) AS people;
```

:::{dropdown} Respuesta
El punto de `1.476` es el separador de miles, pero el servidor lee el punto como parte decimal: una unidad y 476 milésimas. Primero quitamos el punto y después lo convertimos en número: `CAST(replace('1.476', '.', '') AS integer)`, 1476.
:::

**6.** Queríamos la población de toda Asturias en 2026 a partir de la tabla en bruto. La respuesta es 2 042 824, el doble del total del INE.

```sql
SELECT sum(CAST(replace(total, '.', '') AS integer)) AS people
FROM population_raw
WHERE periodo = '2026' AND sexo = 'Total';
```

:::{dropdown} Respuesta
En la suma ha entrado la fila de total de la provincia, `33 Asturias`: se han sumado los municipios y, además, su propio total. La quitamos:

```sql
SELECT sum(CAST(replace(total, '.', '') AS integer)) AS people
FROM population_raw
WHERE periodo = '2026' AND sexo = 'Total' AND municipio <> '33 Asturias';
```

1 021 412, exactamente el total del INE.
:::

**7.** Un compañero ha cargado el archivo así. `COPY` ha dicho 7348 filas, y se ha alegrado de no haber perdido ninguna.

```sql
COPY population_raw
FROM '/Users/<name>/projects/spatial-sql-lessons/data/ine_population_asturias.csv'
WITH (FORMAT csv, DELIMITER ';');
```

:::{dropdown} Respuesta
Falta `HEADER true`, y la línea de cabecera `Municipios;Sexo;Periodo;Total` ha entrado en la tabla como una fila más de datos. Por eso 7348, y no 7347. Todas las columnas son de texto, así que el servidor no ha protestado. La tabla se vacía y se carga de nuevo con `HEADER true`.
:::

**8.** Pregunta: «¿hay población del año 1997 en la tabla?». La respuesta es 78 filas, y hemos decidido que la hay para todos los municipios.

```sql
SELECT count(*) FROM population WHERE year = 1997;
```

:::{dropdown} Respuesta
Hay 78 filas, pero en 1997 el número de habitantes está vacío en todos los municipios: el INE no publica datos de ese año. `count(*)` cuenta filas, y `count(population)`, filas con número:

```sql
SELECT count(*) AS n_rows, count(population) AS with_number
FROM population
WHERE year = 1997;
```

78 filas y 0 con número.
:::

## Práctica

Hacemos las preguntas a la tabla limpia `population`.

**9.** ¿Qué tres municipios eran los más grandes en 2026 y cuántos habitantes tenían?

:::{dropdown} Respuesta
```sql
SELECT municipality, population
FROM population
WHERE year = 2026
ORDER BY population DESC
LIMIT 3;
```

Gijón, 272 039; Oviedo, 225 774; Avilés, 76 111.
:::

**10.** ¿Qué municipio era el más pequeño en 2026?

:::{dropdown} Respuesta
```sql
SELECT municipality, population
FROM population
WHERE year = 2026
ORDER BY population
LIMIT 1;
```

Pesoz, con 133 habitantes.
:::

**11.** ¿Cuántos municipios tenían menos de 1000 habitantes en 2026?

:::{dropdown} Respuesta
```sql
SELECT count(*) FROM population WHERE year = 2026 AND population < 1000;
```

18 municipios.
:::

**12.** ¿Cuántos habitantes tenía Lena en 2016 y en 2026?

:::{dropdown} Respuesta
```sql
SELECT year, population
FROM population
WHERE municipality = 'Lena' AND year IN (2016, 2026)
ORDER BY year;
```

2016, 11 430; 2026, 10 560.
:::

**13.** ¿Cuántos habitantes tenía toda Asturias en 1996 y en 2026? Calculamos la suma de los municipios.

:::{dropdown} Respuesta
```sql
SELECT year, sum(population) AS people
FROM population
WHERE year IN (1996, 2026)
GROUP BY year
ORDER BY year;
```

1996, 1 087 885; 2026, 1 021 412.
:::

**14.** ¿De qué años hay datos en la tabla y cuántos años son?

:::{dropdown} Respuesta
```sql
SELECT min(year), max(year), count(DISTINCT year) FROM population;
```

De 1996 a 2026, 31 años (1997 está en la tabla, pero sin números).
:::

**15.** ¿Cuántas filas tiene la tabla limpia y cuántas tienen número de habitantes?

:::{dropdown} Respuesta
```sql
SELECT count(*) AS n_rows, count(population) AS with_number FROM population;
```

2418 filas, 2340 con número: las 78 filas de 1997 están vacías.
:::

**16.** ¿Qué devuelve `substr('33033 Lena', 7)` y por qué no 6?

:::{dropdown} Respuesta
`Lena`. `substr(texto, 7)` toma el texto a partir del séptimo carácter: el código ocupa cinco caracteres, el sexto es un espacio y el nombre empieza en el séptimo.
:::

## Explícalo con tus palabras

**17.** ¿Por qué la tabla en bruto de un archivo ajeno solo tiene columnas de texto?

:::{dropdown} Respuesta
Mientras no hemos examinado el archivo, no sabemos qué hay en él de verdad. El texto acepta cualquier valor: el punto de los miles, una celda vacía, una fila de total. Si declaramos un número desde el principio, la carga se detendrá en el primer valor raro. Los tipos se eligen después, cuando conocemos los datos.
:::

**18.** ¿Cómo comprobamos la tabla limpia si no hay ficha de los datos?

:::{dropdown} Respuesta
Buscamos un número de control en la propia fuente. En la tabla del INE es la fila de total de la provincia: la suma de los municipios de la tabla limpia tiene que coincidir con ella, año por año. También comprobamos el número de filas: 78 municipios × 31 años = 2418.
:::

## Lo que hemos entendido

Una tabla publicada está hecha para personas, y antes de hacerle preguntas hay que convertirla en una tabla para una base de datos. Primero cargamos el archivo tal cual en una tabla en bruto con columnas de texto: así no se adivina ni se pierde nada. `COPY … FROM '…' WITH (FORMAT csv, DELIMITER ';', HEADER true)` le pide al servidor que lea él el archivo. La ruta se escribe desde el punto de vista del servidor, y el permiso lo tiene el superusuario. Una tabla desconocida la revisamos con resúmenes y buscamos las trampas: filas de totales, desgloses de los mismos datos, cadenas vacías en lugar de `NULL`, números con un formato ajeno, dos valores en una celda. `NULLIF` convierte la cadena vacía en `NULL`. El tipo se cambia con `CAST(valor AS tipo)`, y en PostgreSQL también con `valor::tipo`. `CAST('1.476' AS numeric)` da `1.476` sin error, así que los puntos de miles se quitan primero con `replace`. El texto se corta con `split_part` (un trozo según un separador) y `substr` (una parte desde el carácter indicado). La tabla limpia con las reglas `NOT NULL` y `CHECK` la construimos con `INSERT INTO … SELECT` y la comprobamos con el total que da la propia fuente. El icono `A-Z` o `123` de la cabecera de una columna de DBeaver dice enseguida si tenemos delante un texto o un número.

## Trucos de programador

El archivo original y la tabla en bruto no se tocan nunca. Si en la tabla limpia aparece un error, la vaciamos y la construimos de nuevo a partir de la tabla en bruto, no la parcheamos a mano. En las empresas, esta tabla intermedia se suele llamar *staging table*. Vale la pena conocer esta expresión: aparece en las ofertas de trabajo y en las entrevistas.

Un buen error es el que se ve. `CAST('1.476' AS integer)` con error es mejor que `CAST('1.476' AS numeric)` sin él. Cuando cargamos números ajenos, los convertimos al tipo adecuado más estricto: el error mostrará lo que no habíamos visto.

Un código se guarda como texto aunque solo tenga cifras: un código postal, un código del INE, un número de teléfono. Con él no se calcula, y en un número el cero inicial desaparecería.

Las filas de totales y los desgloses se buscan antes de sumar nada. La mejor pregunta para una tabla desconocida: «si lo sumo todo, ¿contaré algo dos veces?».

Si la fuente da un total, es un regalo: la suma de nuestras filas tiene que coincidir con él. Si no coincide, el error lo buscamos en lo nuestro.

## Dato curioso

El formato CSV parece sencillo y único, pero no tiene una norma estricta. En 2005 se publicó el documento RFC 4180, que describió la variante más extendida. El propio documento dice que no existe una especificación formal de CSV y que los archivos se interpretan de formas distintas [3]. Por eso el separador puede ser una coma, un punto y coma o un tabulador, las comillas se ponen de distintas maneras, y al principio del archivo a veces hay una marca invisible de codificación. El archivo del INE tiene esa marca: antes de la palabra `Municipios` hay un carácter que no se ve en el editor. A nosotros no nos ha molestado, porque `HEADER true` se salta la primera línea entera. Por eso, antes de cargar cualquier CSV, miramos sus primeras líneas e indicamos el separador de forma explícita.

## Errores posibles

**`could not open file "…" for reading: No such file or directory`, código `58P01`.** La ruta está mal: una errata, otro nombre de archivo o el carácter `~` en lugar de `/Users/<name>`. Copiamos la ruta con **Copy … as Pathname**. El servidor además recuerda que `COPY FROM` lee el archivo en el lado del servidor.

**`could not open file "…" for reading: Permission denied`, código `42501`.** El servidor no puede abrir el archivo: en Windows y Linux trabaja con una cuenta de servicio, y las carpetas del usuario le están cerradas. Dejamos el archivo en `C:\Users\Public` (Windows) o en `/tmp` (Linux), o lo cargamos con el asistente **Import Data**.

**`missing data for column "sexo"`, código `22P04`.** No se ha indicado `DELIMITER`, o se ha indicado mal. Sin él, para CSV el servidor espera una coma, ve en la línea un solo valor largo, y a las demás columnas les faltan datos. Escribimos `DELIMITER ';'`.

**`must be superuser or have privileges of the pg_read_server_files role to COPY from a file`.** El usuario no tiene permiso para leer archivos del servidor. En nuestro propio Mac con Postgres\.app esto no pasa. En un servidor de trabajo, se carga desde el lado del cliente, por ejemplo con el asistente **Import Data** de DBeaver.

**`invalid input syntax for type integer: "1.476"`, código `22P02`.** Se intenta convertir el número a entero sin haber quitado el punto. Primero `replace(…, '.', '')`.

**`relation "population_raw" already exists`, código `42P07`.** La orden `CREATE TABLE` se ha ejecutado una segunda vez, y la tabla ya existe. No se ha roto nada: la tabla está en su sitio, y no hace falta ejecutar esta orden otra vez. Si hay que crear la tabla de nuevo, primero la borramos con la orden `DROP TABLE population_raw;`. Borra la tabla entera, con su estructura y sus filas, y no se puede deshacer, así que comprobamos dos veces el nombre de la tabla.

**Triángulo amarillo y «Table population not found», aunque la tabla existe.** Es un aviso del editor de DBeaver, no del servidor: el editor todavía no sabe que existe la tabla nueva. Las notas se ejecutan igualmente.

**La tabla limpia tiene 2449, 7254 o 7347 filas en lugar de 2418.** 2449: se ha olvidado la condición del código de cinco caracteres, y en la tabla ha entrado el total de la provincia. 7254: se ha olvidado la condición `sexo = 'Total'`. 7347: se han olvidado las dos condiciones. Vaciamos la tabla con la orden `TRUNCATE population;`: borra todas las filas, pero deja la tabla con sus columnas y sus reglas. Después hacemos el traspaso de nuevo. Antes de `TRUNCATE` comprobamos el nombre de la tabla.

**La tabla en bruto tiene 14 694 filas en lugar de 7347.** `COPY` se ha ejecutado dos veces. La vaciamos con `TRUNCATE population_raw;` y cargamos una sola vez.

**La suma de un año no coincide con el total de la provincia.** O en la suma ha entrado la fila `33 Asturias`, o se ha perdido una parte de las filas. Comprobamos `count(DISTINCT ine_code)` de ese año: tiene que dar 78.

## Tres preguntas

**19. ¿Por qué la tabla en bruto tiene solo columnas de texto?**

:::{dropdown} Respuesta
Para cargar el archivo tal cual, sin adivinar nada. El texto acepta cualquier valor y no cambia nada. Con un tipo entero, la carga se habría parado en el primer `1.476`, y con uno decimal lo habría convertido sin decir nada en uno coma cuatrocientos setenta y seis.
:::

**20. ¿Por qué es peligrosa la fila `33 Asturias` y cómo la hemos usado?**

:::{dropdown} Respuesta
Es el total de toda la provincia, colocado entre los municipios. Si sumamos todas las filas, la población de Asturias se contará dos veces. No la hemos pasado a la tabla limpia, sino que la hemos usado como número de control: la suma de los 78 municipios de 2026 ha coincidido con ella.
:::

**21. ¿Por qué el nombre del municipio lo cortamos con `substr(municipio, 7)` y no con `split_part(municipio, ' ', 2)`?**

:::{dropdown} Respuesta
En los nombres hay espacios, por ejemplo en `Belmonte de Miranda`. `split_part(…, ' ', 2)` devolvería solo `Belmonte`, mientras que `substr` desde el séptimo carácter lo toma todo hasta el final del texto.
:::

## Ejercicio

**22.** En la tabla en bruto, cada municipio y año tiene tres filas: `Hombres`, `Mujeres` y `Total`. Comprueba con Lena en 2026 que los hombres y las mujeres juntos dan `Total`. Escribe una nota que muestre los tres números ya como números enteros.

:::{dropdown} Respuesta
La nota:

```sql
SELECT sexo,
       CAST(replace(total, '.', '') AS integer) AS people
FROM population_raw
WHERE municipio = '33033 Lena'
  AND periodo = '2026'
ORDER BY sexo;
```

El servidor responderá: `Hombres` 5096, `Mujeres` 5464, `Total` 10 560. Para sumar los dos números nos ayuda el servidor como calculadora, con una nota sin `FROM`: `SELECT 5096 + 5464;` dará 10560. Las partes juntas dan el todo: los desgloses cuadran con el total.
:::

## Fuentes

1. PostgreSQL 18 Documentation, COPY: el servidor lee él mismo el archivo; la ruta, desde el punto de vista del servidor; el permiso lo tiene el superusuario o el rol `pg_read_server_files`; `HEADER` en la entrada se salta la primera línea; el separador de CSV por defecto es la coma; en CSV, `NULL` es un hueco sin comillas, y `""`, una cadena vacía; la respuesta `COPY count` — https://www.postgresql.org/docs/18/sql-copy.html (consultado el 16.12.2026).
2. PostgreSQL 18 Documentation, 4.2.9. Type Casts: `CAST ( expression AS type )` según la norma SQL y `expression::type` por costumbre de PostgreSQL — https://www.postgresql.org/docs/18/sql-expressions.html (consultado el 16.12.2026).
3. RFC 4180, Common Format and MIME Type for Comma-Separated Values (CSV) Files, octubre de 2005: no existe una especificación formal de CSV — https://www.rfc-editor.org/rfc/rfc4180 (consultado el 16.12.2026).
4. PostgreSQL 18 Documentation, 9.4. String Functions and Operators: `split_part`, `substr`, `replace`, `length` — https://www.postgresql.org/docs/18/functions-string.html (consultado el 16.12.2026).
5. INE, «¿Sabías que...?» sobre las series de Cifras oficiales de población: las series empiezan en 1996, con cifras a 1 de mayo; la primera actualización con el nuevo sistema es la revisión a 1 de enero de 1998 — https://www.ine.es/uc/fmEOECZQ (consultado el 16.12.2026).
6. INE, «Asturias: Población por municipios y sexo» (tabla 2886), Cifras oficiales de población de los municipios españoles: Revisión del Padrón Municipal — https://www.ine.es/jaxiT3/Tabla.htm?t=2886 (consultado el 16.12.2026). Licencia CC BY 4.0; atribución en caso de elaboración: «Elaboración propia con datos extraídos del sitio web del INE: www.ine.es» — https://www.ine.es/dyngs/AYU/es/index.htm?cid=125 (consultado el 16.12.2026).
7. EDB, «Installation command line options»: si no se indica `--serviceaccount`, el servicio del servidor en Windows funciona con la cuenta NetworkService — https://www.enterprisedb.com/docs/epas/latest/installing/windows/installing_advanced_server_with_the_interactive_installer/invoking_the_graphical_installer_from_the_command_line/reference_command_line_options ; PostgreSQL 18 Documentation, 18.1. The PostgreSQL User Account: el servidor se ejecuta con un usuario aparte, normalmente `postgres` — https://www.postgresql.org/docs/18/postgres-user.html (consultado el 17.12.2026).
