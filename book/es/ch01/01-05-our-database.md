---
title: "Lección 1.5. Nuestra base de datos"
---

La idea de la lección: la base de datos del proyecto es un almacén aparte dentro del servidor, y lo preparamos con comandos. Esos comandos los escribimos de forma que se puedan repetir sin hacer daño.

## Lo que ya sabemos

**Lo que ya tenemos.** En el ordenador funciona el servidor PostgreSQL, y DBeaver está conectado con él: la conexión `PostgreSQL@localhost` conoce el ordenador, el puerto 5432, la base de datos y el nombre de usuario. Sabemos abrir una hoja y enviar notas: `⌘↩` ejecuta la nota en la que está el cursor. El servidor responde con una tabla, `AS` da nombre a la columna de la respuesta y `SELECT version();` nos habla del servidor. A una nota estropeada, el servidor responde con un error que trae el código, el texto y el sitio. Todas esas notas han ido a la base de datos `postgres`. Esa base de datos la crea el propio servidor al instalarse y existe en todos los servidores: se entra en ella mientras todavía no hay una base de datos propia [5].

**Lo que aún no podemos hacer.** Guardar los datos del proyecto por separado. Meterlos en `postgres` sería como dejar nuestras carpetas en la sala de espera común del archivo.

**Lo que haremos hoy.** Crearemos la base de datos propia del proyecto. La llamaremos `pajares`, como el propio proyecto. Después activaremos en ella PostGIS, para que la base de datos entienda la geometría. Y aprenderemos a ejecutar no una nota, sino toda la hoja de notas de una vez.

## Creamos la base de datos

Abrimos DBeaver, desplegamos la conexión `PostgreSQL@localhost` en **Connections** y abrimos una hoja nueva: **SQL ▾ → New SQL script**. Escribimos una sola nota:

```sql
CREATE DATABASE pajares;
```

La vemos por partes:

- `CREATE` significa «crea». Con esta palabra empiezan todos los comandos que crean algo en el servidor.
- `DATABASE` dice qué creamos: una base de datos.
- `pajares` es el nombre que le damos. Los nombres los escribimos sin tildes ni eñes, en minúsculas y sin espacios.

Ponemos el cursor en la línea y pulsamos `⌘↩`.

![Fig. 1. La nota CREATE DATABASE (1); en lugar de Results, la pestaña Statistics 1 (2); el tiempo de ejecución (3); la nota ejecutada (4).](../../images/ch01/01-05-01-create-database.png)

Abajo no se ha abierto **Results**, sino la pestaña **Statistics 1**. Esto es nuevo. `SELECT` preguntaba, y el servidor respondía con una tabla. `CREATE` no pregunta nada: hace algo. No hay nada que mostrar en forma de tabla, así que DBeaver muestra un informe de ejecución:

- **Updated Rows 0**: no ha cambiado ninguna fila de ninguna tabla. Hemos creado una base de datos, no hemos tocado datos.
- **Execute time 0.222s**: lo que ha tardado el trabajo. Es bastante más que un cálculo sencillo como `SELECT 1 + 1`, porque el servidor ha creado en el disco una base de datos nueva.
- **Query**: qué nota se ha ejecutado.

En la captura, la nota está escrita en minúsculas, `create database`, y el servidor la ha ejecutado igual. Al servidor le da igual que las palabras vayan en mayúsculas o en minúsculas. Las mayúsculas son una costumbre de los programadores para distinguir mejor a simple vista las palabras del lenguaje de los nombres. En el libro escribimos las palabras SQL en mayúsculas.

En Linux escribimos la nota un poco más larga, por un motivo que veremos en la sección siguiente:

```sql
CREATE DATABASE pajares ENCODING 'UTF8' LOCALE 'C.UTF-8' TEMPLATE template0;
```

`ENCODING 'UTF8'` indica en qué codificación se guarda el texto; `LOCALE 'C.UTF-8'`, las reglas de orden y de mayúsculas y minúsculas; `TEMPLATE template0`, que se toma como modelo la base de datos limpia del sistema, que todavía no tiene codificación propia. En Mac y Windows basta la nota corta: el instalador ya ha elegido UTF8 por su cuenta.

## Pasamos la conexión a la base de datos nueva

La base de datos está creada, pero no se ve en el árbol de la izquierda. La razón está en los ajustes de la conexión: no marcamos la casilla **Show all databases**, así que DBeaver solo muestra la base de datos que se nombra en la conexión, es decir, `postgres`. Esa casilla no la vamos a marcar: aparecerían en el árbol todas las bases de datos del servidor, y nosotros tenemos que trabajar en una. En su lugar, pasamos la conexión a la base de datos nueva.

Hacemos clic con el botón derecho en `PostgreSQL@localhost` en **Connections** y elegimos **Edit Connection**. Se abre la ventana de ajustes de la conexión. Es la misma pestaña **Main** del asistente con el que creamos la conexión, solo que abajo tiene los botones **Close** (cerrar sin cambios) y **OK** (guardar), y a la izquierda una lista de apartados con otros ajustes de la conexión. Por ahora no los necesitamos.

![Fig. 2. Ajustes de la conexión: Database, pajares (1); la URL cambia sola (2); Connection name, pajares (3); OK (4).](../../images/ch01/01-05-02-edit-connection.png)

Cambiamos dos campos:

1. **Database:** en lugar de `postgres`, escribimos `pajares`. El final de la línea **URL** cambia solo, de `/postgres` a `/pajares`: DBeaver monta la URL a partir de los campos.
2. **Connection name:** en lugar de `PostgreSQL@localhost`, escribimos `pajares`. No es obligatorio, pero es útil. El nombre de la conexión aparece en la pestaña de la hoja, en la barra de herramientas y en el árbol. Cuando ahí pone `pajares`, se ve enseguida en qué base de datos trabajamos.

Pulsamos **OK**. DBeaver pregunta:

![Fig. 3. Connection changed: ¿volver a conectarse? Pulsamos Yes (1).](../../images/ch01/01-05-03-reconnect.png)

«La conexión ha cambiado. ¿Volver a conectarse?» La conexión ya está abierta con la base de datos `postgres`, y los ajustes nuevos solo valen cuando DBeaver se vuelve a conectar. Por eso respondemos **Yes**. El botón resaltado en azul es **No**, pero no es una recomendación: el botón azul es el que se activa con la tecla Return.

![Fig. 4. pajares en todas partes: en el árbol (1), en la pestaña de la hoja (2) y en la barra de herramientas, la base de datos pajares y el esquema public@pajares (3).](../../images/ch01/01-05-04-connected-pajares.png)

Ahora, miremos donde miremos, pone `pajares`: en el árbol (con una marca verde, porque estamos conectados), en la pestaña `<pajares> Script-1`, en el título de la ventana y en la barra de herramientas. Las notas irán a la base de datos `pajares`, al esquema `public`.

## Comprobamos la codificación de la base de datos

El ordenador no guarda letras, sino números. La regla que convierte una letra en un número se llama codificación. La codificación UTF8 conoce todas las letras de todos los idiomas: la `Ó` de `SOMERÓN`, la `ñ` española, el alfabeto cirílico. En los datos del 112 hay muchas letras así, por eso la base de datos del proyecto tiene que estar en UTF8.

Preguntamos al servidor en qué codificación está nuestra base de datos. La conexión ya apunta a `pajares`; escribimos:

```sql
SHOW server_encoding;
```

`SHOW` significa «muestra un ajuste»; `server_encoding` es la codificación de la base de datos a la que estamos conectados.

**Predicción.** ¿Qué queremos ver en la respuesta?

En pantalla:

```text
server_encoding
---------------
UTF8
```

La respuesta `UTF8` significa que todo está en orden. En Mac y Windows siempre será así.

En Linux puede ser distinto. Si el sistema tiene configurado el idioma `C` o `POSIX` (es frecuente en los servidores), la nota corta `CREATE DATABASE pajares;` crea la base de datos con la codificación `SQL_ASCII`. El servidor no dice ni una palabra. Pero esa base de datos no sabe dónde termina una letra y empieza otra: para ella, `Ó` son dos caracteres distintos. Lo comprobamos con un texto de nuestros datos:

```sql
SELECT length('LLANOS DE SOMERÓN');
```

En una base de datos UTF8 la respuesta es 17: las letras y espacios de `LLANOS DE SOMERÓN`. En una base de datos `SQL_ASCII` la respuesta es 18, y del mismo modo se equivocan en silencio todas las funciones que trabajan con letras. Por eso `SHOW server_encoding;` es la primera nota en cada base de datos nueva. Si la respuesta no es `UTF8` y la base de datos todavía está vacía, volvemos a poner la conexión en `postgres`, la borramos y la creamos de nuevo con la nota larga de la sección anterior:

```sql
DROP DATABASE pajares;
```

`DROP DATABASE` significa «borra la base de datos» con todo lo que contiene. No se puede deshacer, así que solo lo hacemos con una base de datos que acabamos de crear y en la que todavía no hay nada.

## Un error a propósito: esa base de datos ya existe

En la hoja ha quedado nuestra nota `CREATE DATABASE pajares;`. La ejecutamos otra vez, `⌘↩`. ¿Qué responderá el servidor?

![Fig. 5. Error 42P04: la base de datos pajares ya existe (1, 2); el sitio del error está vacío (3); el texto que ha recibido el servidor (4).](../../images/ch01/01-05-05-error-exists.png)

`SQL Error [42P04]: ERROR: database "pajares" already exists` significa «la base de datos pajares ya existe». Lo comparamos con el error de sintaxis `42601`, el que da el servidor ante una nota incompleta:

| | Nota incompleta: `SELECT 1 +;` | Ahora: `CREATE DATABASE pajares;` |
|---|---|---|
| Código | `42601` | `42P04` |
| Qué falla | la nota está mal escrita | la nota está bien escrita, pero ahora no se puede ejecutar |
| Sitio del error | `Position: 11` | vacío: el error no está en el texto |

Un error de sintaxis se parece a una errata: el servidor no ha entendido la frase. El segundo error es un «lo entiendo, pero no puedo»: en un servidor no puede haber dos bases de datos con el mismo nombre. Por eso el sitio del error está vacío: el texto de la nota es correcto, y lo que estorba es algo que ya existe en el servidor.

Los dos primeros caracteres del código son iguales en los dos errores, `42`: son de la misma clase. Los demás caracteres nombran el error concreto: `42P04` es `duplicate_database`, una base de datos duplicada [1].

Lo principal: **el rechazo no ha roto nada.** El servidor no ha creado una segunda base de datos ni ha tocado la primera. Un comando con error, simplemente, no se ejecuta.

Nos fijamos en otra cosa más: estamos conectados a `pajares`, y aun así el servidor ha comprobado los nombres de todas las bases de datos. Las bases de datos pertenecen al servidor, así que da igual desde qué base de datos preguntemos.

La nota estropeada ya ha cumplido su función. Borramos esa línea de la hoja.

## Activamos PostGIS

Los archivos de PostGIS llegaron al ordenador con el servidor, al instalarlo. Pero la extensión se activa en cada base de datos por separado, allí donde hace falta la geometría. Escribimos en la hoja vacía:

```sql
CREATE EXTENSION postgis;
```

`CREATE EXTENSION` carga la extensión en la base de datos a la que estamos conectados [2], es decir, en `pajares`. `⌘↩`:

![Fig. 6. CREATE EXTENSION (1): el tiempo de ejecución, más de un segundo (2).](../../images/ch01/01-05-06-create-extension.png)

Otra vez el informe **Statistics**, y en él, **Execute time 1.054s**: más de un segundo. Es cinco veces más que la creación de la base de datos: al activar PostGIS, el servidor ha escrito en nuestra base de datos todo un equipamiento. Enseguida lo veremos.

Le preguntamos a PostGIS quién es. Segunda línea:

```sql
SELECT postgis_full_version();
```

Es una función parecida a `version()`, que dice la versión del servidor. La ha añadido el propio PostGIS: mientras la extensión no está activada, esta función no existe en la base de datos. Cursor en la segunda línea, `⌘↩`:

![Fig. 7. Las dos notas en la hoja (1); la respuesta de postgis_full_version, una línea de texto (2); la línea de resumen (3).](../../images/ch01/01-05-07-postgis-version.png)

La respuesta vuelve a ser una tabla: una fila y una columna con el icono `A-Z`, es decir, texto. La función informa de la versión de PostGIS y de con qué está compilado [3]. El principio de la línea:

```text
POSTGIS="3.6.3 3d12666" [EXTENSION] PGSQL="180" GEOS="3.14.1-CAPI-1.20.5" PROJ="9.7.1 …
```

Lo leemos por partes:

- **`POSTGIS="3.6.3 3d12666"`** es la versión de PostGIS, la 3.6.3, la que vino con Postgres\.app al instalarlo.
- **`[EXTENSION]`**: PostGIS está activado en esta base de datos como extensión, es decir, con nuestro comando.
- **`PGSQL="180"`**: está compilado para PostgreSQL 18.
- **`GEOS="3.14.1…"`** es la biblioteca de operaciones geométricas. Cuando preguntemos si un vano cruza un bosque o qué hay a menos de 500 metros de un apoyo, el cálculo lo hará ella.
- **`PROJ="9.7.1 …"`** es la biblioteca de sistemas de coordenadas. Convierte coordenadas de un sistema a otro.

PostGIS no lo hace todo él solo: une PostgreSQL con bibliotecas que también usan QGIS y GDAL. Por eso una misma geometría se calcula igual en QGIS y en nuestra base de datos.

## Una hoja que se puede ejecutar tantas veces como queramos

Ahora la hoja tiene dos notas. Imaginemos que volvemos a ejecutar la hoja entera: mañana, en otro ordenador o simplemente por error. La primera nota responderá con un error: la extensión ya está activada. Es la misma historia que con la base de datos.

Los ingenieros lo resuelven así: los comandos que preparan la base de datos se escriben de forma que repetirlos no haga daño. Cambiamos la primera línea:

```sql
CREATE EXTENSION IF NOT EXISTS postgis;
SELECT postgis_full_version();
```

`IF NOT EXISTS` significa «si todavía no existe». Ahora la nota dice: «activa PostGIS si todavía no está activado». Si ya lo está, el servidor no da un error, sino que avisa de que se salta el comando [2].

Ahora ejecutamos **la hoja entera** de una vez. Para eso está el botón **Execute SQL script**: el cuarto desde arriba en la columna a la izquierda de la hoja, con el dibujo de una hoja con líneas, o las teclas `⌥X` (Option y X). Ejecuta todas las notas de la hoja una tras otra, de arriba abajo.

**Predicción.** ¿Cuántas notas ejecutará el servidor al lanzar toda la hoja, y qué dirá de la primera, si PostGIS ya está activado?

Antes de empezar, DBeaver puede preguntar:

![Fig. 8. Close extra result tabs: cerrar las pestañas de respuestas antiguas, Yes (1); Cancel no ejecuta nada (2).](../../images/ch01/01-05-08-close-extra-tabs.png)

«Hay 2 pestañas de resultados sin fijar. ¿Cerrarlas antes de la nueva ejecución?» Son las pestañas de las notas anteriores. Respondemos **Yes**: abajo quedarán solo las respuestas de esta ejecución. **No** dejaría las pestañas antiguas junto a las nuevas, y **Cancel** cancelaría la ejecución.

![Fig. 9. El botón Execute SQL script (1), la hoja de dos notas (2), el aviso del servidor en el panel Output (3), las dos pestañas de respuestas (4).](../../images/ch01/01-05-09-run-script.png)

A la derecha se ha abierto el panel **Output** con un mensaje del servidor: `extension "postgis" already exists, skipping`, es decir, «la extensión postgis ya existe, me lo salto». No es un error, sino un aviso. Un error detiene la nota; un aviso solo informa. Gracias a `IF NOT EXISTS`, el servidor ha seguido tranquilamente y ha ejecutado la segunda nota.

Abajo hay dos pestañas. **Results 1** es la tabla con la versión de PostGIS. **Statistics 1** es el resumen de toda la ejecución:

![Fig. 10. Resumen de la ejecución de la hoja: dos notas ejecutadas (1), tiempo total (2).](../../images/ch01/01-05-10-script-statistics.png)

- **Queries 2**: se han ejecutado dos notas, justo las que hay en la hoja.
- **Execute time 0.002s**: dos milésimas de segundo en total. La primera vez, activar PostGIS llevó más de un segundo; ahora el servidor ha visto que PostGIS ya estaba activado y se ha saltado el comando.

Ahora nuestra hoja se puede ejecutar tantas veces como queramos: la primera ejecución activa PostGIS, y las siguientes no rompen nada y solo muestran la versión.

## Qué ha traído PostGIS a la base de datos

DBeaver no vigila la base de datos todo el tiempo. Después de un cambio, el árbol lo actualizamos nosotros: seleccionamos `pajares` en **Connections** y pulsamos `F5`. Desplegamos **Databases → pajares → Schemas → public**.

![Fig. 11. Lo nuevo en el esquema public: la tabla spatial_ref_sys (1) y las vistas geography_columns (2) y geometry_columns (3).](../../images/ch01/01-05-11-tree-postgis.png)

En la base de datos `postgres`, con la que empezamos, el esquema `public` estaba vacío. Ahora nuestra base de datos tiene:

- **Tables → `spatial_ref_sys`**: el catálogo de sistemas de coordenadas, con una fila por sistema, varios miles de filas. La etiqueta `7M` de la derecha es su tamaño en disco, unos 7 megabytes. Debajo de la tabla, DBeaver muestra cómo está organizada: **Columns** (columnas), **Constraints** (reglas que comprueba el servidor), **Indexes** (índices) y más cosas. Todo eso lo veremos con nuestras propias tablas.
- **Views → `geography_columns` y `geometry_columns`.** Las vistas (Views) son preguntas guardadas. Estas dos las ha guardado el propio PostGIS: responden en qué tablas de la base de datos hay geometría. Todavía no tenemos tablas propias, así que sus respuestas estarán vacías.

Más abajo en el árbol de la base de datos, junto a **Schemas**, está la carpeta **Extensions**. Ahora contiene `postgis`.

## Guardamos la hoja con un nombre claro

Guardamos la hoja: **File → Save** o `⌘S`. El punto blanco de la pestaña desaparece.

Nuestra hoja está en el archivo `Script-1.sql`, en la carpeta **Scripts** (se ve en el panel **Files**), junto a nuestra primera hoja, `Script.sql`. El nombre `Script-1` no dice nada, y dentro de una semana no recordaremos qué hay en ese archivo. Le cambiamos el nombre. Hacemos clic con el botón derecho en la pestaña de la hoja, `<pajares> Script-1`:

![Fig. 12. Menú de la pestaña de la hoja: Rename File (1).](../../images/ch01/01-05-12-tab-menu.png)

En este menú está todo lo que tiene que ver con el propio archivo de la hoja: cerrar, crear una hoja nueva, mostrar la carpeta del archivo, copiar su ruta, borrar, cambiar el nombre. Elegimos **Rename File** (lo mismo hacen las teclas `^F2`, Control y F2).

![Fig. 13. El nombre nuevo del archivo (1), OK (2).](../../images/ch01/01-05-13-rename.png)

Escribimos `01_05_postgis.sql` y pulsamos **OK**. Es el script de la lección 1.5, y hasta el final del libro lo llamaremos así. El número de lección al principio del nombre sirve para que los archivos de la carpeta queden en el orden de las lecciones. El archivo contiene nuestras dos notas, 70 bytes de texto:

```sql
CREATE EXTENSION IF NOT EXISTS postgis;
SELECT postgis_full_version();
```

## Trucos de programador

Los comandos que preparan la base de datos los escribimos de forma que se puedan volver a ejecutar: `IF NOT EXISTS`. Una hoja así se puede ejecutar en otro ordenador, en el de un compañero o de nuevo después de un fallo, y ella sola sabrá qué está ya hecho.

Antes de cualquier comando que cree o cambie algo, miramos la barra de herramientas: a qué base de datos irá la nota. Para eso le cambiamos el nombre a la conexión y la llamamos `pajares`.

A los archivos les damos nombres que digan qué contienen. `Script-1.sql` dentro de una semana no dirá nada; `01_05_postgis.sql` lo dice enseguida.

Un error con código no es una avería, sino una respuesta del servidor. Leemos el código y el texto y decidimos qué hacer: corregir la nota, si tiene una errata, o darnos cuenta de que lo que necesitábamos ya está hecho, como hoy.

## Dato curioso

En el catálogo `spatial_ref_sys`, la mayoría de los sistemas de coordenadas están registrados con números EPSG, y una parte con números de ESRI, la empresa que hace ArcGIS. Los números EPSG los mantiene el registro EPSG Geodetic Parameter Dataset, una colección de definiciones de sistemas de coordenadas y de transformaciones entre ellos que mantiene el subcomité de geodesia de IOGP [4]. Con estos números encuentran los sistemas QGIS, GDAL y nuestra base de datos. En nuestra base de datos también está el sistema con el que se trabaja en Asturias: Busquemos en el catálogo el sistema en el que trabaja Asturias:

```sql
SELECT srid, auth_name, srtext FROM spatial_ref_sys WHERE srid = 25830;
```

El servidor devuelve una fila: el número `25830`, el registro `EPSG` y una descripción larga del sistema que empieza por `PROJCS["ETRS89 / UTM zone 30N"`. De la misma forma se encuentran `4326` (WGS 84, los grados con los que trabaja el GPS), `4258` (ETRS89 en grados) y `3857` (el sistema en el que se muestran los mapas web). El número 25830 nos lo encontraremos muchas veces: en él estarán las coordenadas de los apoyos y los vanos de nuestra línea.

## Errores posibles

**`database "pajares" already exists` (42P04).** En el servidor ya hay una base de datos con ese nombre. No se ha roto nada: usamos la base de datos que ya existe. Si es una base de datos antigua de intentos anteriores y no la necesitamos, primero decidimos qué hacer con ella y solo después creamos la nueva.

**`function postgis_full_version() does not exist`.** PostGIS no está activado en la base de datos adonde ha ido la nota. Miramos la barra de herramientas: quizá la conexión todavía apunta a `postgres`. En ese caso la pasamos a `pajares` y ejecutamos allí `CREATE EXTENSION IF NOT EXISTS postgis;`.

**No se ve la base de datos nueva o las tablas nuevas en el árbol.** DBeaver no actualiza el árbol por su cuenta. Seleccionamos la conexión y pulsamos `F5`.

**Después de OK en los ajustes, las notas siguen yendo a la base de datos antigua.** A la pregunta de volver a conectarse respondimos **No**. Volvemos a conectarnos: seleccionamos la conexión y pulsamos en la barra de herramientas el botón de reconexión, el segundo de los tres botones con enchufe.

**`SHOW server_encoding` responde `SQL_ASCII`** (pasa en Linux). La base de datos se ha creado sin codificación. Mientras esté vacía, ponemos la conexión en `postgres`, ejecutamos `DROP DATABASE pajares;` y la creamos de nuevo: `CREATE DATABASE pajares ENCODING 'UTF8' LOCALE 'C.UTF-8' TEMPLATE template0;`.

**El servidor ha respondido con la versión de PostGIS, pero en Extensions de `pajares` no aparece.** La hoja no estaba abierta para nuestra base de datos: su pestaña dice `<PostgreSQL@localhost>`, no `<pajares>`. Las notas fueron a la base de datos `postgres`, y PostGIS se activó allí. Abrimos una hoja para la base de datos `pajares` (seleccionamos su conexión y luego **SQL ▾ → New SQL script**) y ejecutamos las notas otra vez.

**En el servidor ha aparecido una segunda base de datos, `Pajares`.** Escribimos el nombre entre comillas dobles y con mayúscula: `CREATE DATABASE "Pajares";`. Entre comillas dobles, el servidor guarda el nombre letra por letra; sin comillas, lo pasa a minúsculas. Por eso, para él, `pajares` y `"Pajares"` son bases de datos distintas, y no habrá error de «la base de datos ya existe». Los nombres de bases de datos y de tablas los escribimos en minúsculas y sin comillas.

## Lo que hemos entendido

El proyecto tiene su propia base de datos en el servidor. La crea el comando `CREATE DATABASE`, y eso se hace una sola vez. Para trabajar en la base de datos nueva, pasamos la conexión a ella: **Edit Connection**, campo **Database** y volver a conectarse. Los comandos que hacen algo, en lugar de preguntar, responden con un informe **Statistics**, no con una tabla. Si una nota es correcta pero no se puede ejecutar, el servidor la rechaza con un código de error y no rompe nada. PostGIS se activa en cada base de datos por separado con el comando `CREATE EXTENSION`. Con `IF NOT EXISTS`, el comando se puede repetir sin hacer daño. `⌘↩` ejecuta una nota, y **Execute SQL script** (`⌥X`), toda la hoja, una nota tras otra. Así se crea la base de datos y se activa PostGIS para cualquier proyecto en cualquier servidor PostgreSQL: solo cambia el nombre de la base de datos.

## Tres preguntas

**1. ¿En qué se diferencia la respuesta a `CREATE DATABASE` de la respuesta a `SELECT`, y por qué?**

:::{dropdown} Respuesta

`SELECT` pregunta, y el servidor responde con una tabla. `CREATE DATABASE` no pregunta nada, sino que hace algo, así que no hay nada que mostrar en forma de tabla. DBeaver muestra un informe de ejecución, la pestaña **Statistics**.
:::

**2. ¿En qué se diferencia el error `42601` de la nota incompleta `SELECT 1 +;` del error `42P04` de repetir `CREATE DATABASE pajares;`?**

:::{dropdown} Respuesta

`42601` es un error de sintaxis: la nota está mal escrita, y el servidor muestra el sitio del error. En `42P04`, la nota está bien escrita, pero no se puede ejecutar: ya existe una base de datos con ese nombre. El sitio del error está vacío.
:::

**3. ¿Para qué sirve `IF NOT EXISTS` en la primera nota de la hoja?**

:::{dropdown} Respuesta

Para poder ejecutar la hoja otra vez. Si PostGIS ya está activado, el servidor no da un error: solo avisa de que se salta el comando, y la hoja sigue ejecutándose.
:::

## Calentamiento

Los cinco primeros ejercicios recorren los pasos de la lección en orden, en una base de datos de prácticas, `practice`. Al final la borraremos, para que en el servidor quede solo la base de datos del proyecto.

**4. Creamos la base de datos de prácticas `practice`. ¿Con qué nota, y qué responderá DBeaver?**

:::{dropdown} Respuesta

En Mac y Windows, con `CREATE DATABASE practice;`. En Linux, con la nota larga, para que la base de datos sea UTF8: `CREATE DATABASE practice ENCODING 'UTF8' LOCALE 'C.UTF-8' TEMPLATE template0;`. DBeaver responderá con la pestaña **Statistics** y `Updated Rows 0`: el comando no preguntaba nada, sino que hacía algo, así que no hay tabla de respuesta.
:::

**5. Pasamos la conexión a `practice` y comprobamos la codificación. ¿Qué hacemos y qué respuesta necesitamos?**

:::{dropdown} Respuesta

Botón derecho sobre la conexión → **Edit Connection** → en el campo **Database** escribimos `practice` → **OK**, y aceptamos volver a conectarnos. Después, `SHOW server_encoding;`: la respuesta tiene que ser `UTF8`.
:::

**6. Activamos PostGIS en `practice` con una hoja de dos notas y ejecutamos la hoja entera dos veces. ¿Qué dirá el servidor la segunda vez?**

:::{dropdown} Respuesta

```sql
CREATE EXTENSION IF NOT EXISTS postgis;
SELECT postgis_full_version();
```

La hoja entera se ejecuta con **Execute SQL script** (`⌥X`). La segunda vez no habrá error: en **Output** aparecerá el aviso `extension "postgis" already exists, skipping`, y la segunda nota volverá a mostrar la versión de PostGIS. Así funciona `IF NOT EXISTS`.
:::

**7. ¿Qué tabla ha aparecido en el esquema `public` al activar PostGIS y qué contiene?**

:::{dropdown} Respuesta

`spatial_ref_sys`: el catálogo de sistemas de coordenadas, una fila por cada sistema, varios miles de filas. Se ve en el árbol de DBeaver: **Schemas → public → Tables**. Este catálogo aparece en cada base de datos en la que se activa PostGIS.
:::

**8. Borramos la base de datos de prácticas. ¿Por qué antes hay que volver a poner la conexión en `pajares`?**

:::{dropdown} Respuesta

El servidor no deja borrar la base de datos a la que estamos conectados: responde `cannot drop the currently open database`. Por eso, con **Edit Connection**, volvemos a escribir `pajares` en el campo **Database**, nos reconectamos y ejecutamos `DROP DATABASE practice;`. Un borrado no se puede deshacer, así que solo lo hacemos con una base de datos de prácticas o vacía.
:::

Los tres últimos ejercicios son sobre lo que hemos visto antes y que nos servirá en cada trabajo futuro.

**9. ¿Con qué nota le preguntamos al servidor su versión?**

:::{dropdown} Respuesta

`SELECT version();`: el servidor devuelve una fila con la versión de PostgreSQL, por ejemplo `PostgreSQL 18…`, y una descripción del sistema en el que funciona.
:::

**10. Hemos ejecutado la nota `SELECT 1 +;`. ¿Qué nos dirá el servidor y qué hará con la nota?**

:::{dropdown} Respuesta

No la ejecutará y responderá con un error: el código `42601` (error de sintaxis), el texto `syntax error at end of input` y el sitio del error (`Position`). Un error con código lo leemos como una respuesta del servidor: qué está mal y dónde.
:::

**11. ¿Con qué comando comprobamos en Windows y Linux que el servidor acepta preguntas, y qué respuesta esperamos?**

:::{dropdown} Respuesta

`pg_isready` en Terminal o en la línea de comandos. Si el servidor funciona, la respuesta termina con las palabras `accepting connections`.
:::

## Fuentes

1. PostgreSQL Documentation, «Appendix A. PostgreSQL Error Codes»: 42P04 `duplicate_database` — https://www.postgresql.org/docs/18/errcodes-appendix.html (consultado el 14.12.2026).
2. PostgreSQL Documentation, «CREATE EXTENSION»: carga de la extensión en la base de datos actual, `IF NOT EXISTS` — https://www.postgresql.org/docs/18/sql-createextension.html (consultado el 14.12.2026).
3. PostGIS Documentation, «PostGIS_Full_Version» — https://postgis.net/docs/PostGIS_Full_Version.html (consultado el 14.12.2026).
4. EPSG Geodetic Parameter Dataset (IOGP) — https://epsg.org/home.html (consultado el 14.12.2026).
5. PostgreSQL Documentation, «Creating a Database»: la primera base de datos, `postgres`, la crea `initdb`; para crear la primera base de datos normal, uno se conecta a `postgres` — https://www.postgresql.org/docs/18/manage-ag-createdb.html (consultado el 14.12.2026).
