---
title: "Lección 2.1. El archivo llega a la base de datos"
---

La idea de la lección: no basta con cargar un archivo; hay que demostrar que se ha cargado entero. En la ficha de nuestros datos hay dos números de control: **32 847 filas** y **35 461 incidencias** (la suma de la columna `Número de incidencias`). Cuando el archivo esté en la base de datos, le preguntaremos a la propia base de datos cuántas filas tiene y qué suma le sale. Si los dos números coinciden, la carga no ha perdido nada. Si no coinciden, lo sabremos en el momento, y no al cabo de un mes, cuando ya se hayan sacado conclusiones. Es como el error de cierre de una poligonal: mientras no está dentro de la tolerancia, el levantamiento no se entrega.

## Lo que ya sabemos

**Lo que ya tenemos.** El sitio para los datos está listo. En el ordenador funciona el servidor PostgreSQL, DBeaver está conectado con él y tenemos nuestra propia base de datos `pajares`, en codificación UTF8 y con PostGIS activado. Sabemos abrir una hoja para la base de datos `pajares`, ejecutar una nota (`⌘↩`) y la hoja entera (`⌥X`), y leer la respuesta del servidor y sus errores. Además, tenemos el archivo de llamadas al 112 Asturias sobre árboles y líneas eléctricas, `sepa_112_trees_powerlines_2012_2026.csv`. Lo hemos visto en el navegador: es texto, una línea es un registro, los valores están separados por punto y coma, y la primera línea tiene los nombres de las columnas.

**Lo que aún no podemos hacer.** Preguntarle al servidor por estos datos: el archivo está aparte, no en la base de datos.

**Lo que haremos hoy.** Por primera vez meteremos datos de verdad en la base de datos y demostraremos que han llegado enteros.

## El archivo

El archivo está en el repositorio del libro en GitHub:

```text
https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/sepa_112_trees_powerlines_2012_2026.csv
```

Abrimos esta página y pulsamos el botón **Download raw file**, encima del contenido del archivo. El archivo se descargará con su nombre. Lo ponemos en la carpeta de trabajo del libro, en la carpeta `data`. En nuestro caso es `~/projects/spatial-sql-lessons/data/`, y en el resto del libro todos los archivos de datos estarán ahí.

Lo que hay que saber del archivo de antemano está en su ficha [1]:

- el separador es el punto y coma, `;`, no la coma;
- la codificación es UTF-8. Con una codificación equivocada, las letras españolas `ó`, `ñ` y `á` se convertirán en basura;
- la primera línea tiene los nombres de las columnas: `Fecha;Concejo;Localidad;Tipo de incidencia;Número de incidencias`.

Estas tres cosas se las tendremos que decir a DBeaver al cargar el archivo. Él solo no las averigua.

## El asistente de importación

En **Connections** desplegamos **pajares → Databases → pajares → Schemas → public** y hacemos clic con el botón derecho en la carpeta **Tables**.

![Fig. 1. Menú de la carpeta Tables: Import Data (1).](../../images/ch02/02-01-01-tables-menu.png)

Es el menú de acciones con tablas. Desde aquí se puede crear una tabla con un formulario (**Create New Table**), ver el esquema de relaciones (**View Diagram**, que nos hará falta cuando tengamos varias tablas) y actualizar el árbol (**Refresh**, `F5`). Necesitamos la opción **Import Data**: cargar datos de un archivo en una tabla. Hemos abierto el menú en la carpeta **Tables** del esquema `public`, así que DBeaver ya sabe adónde cargar.

Se abre el asistente **Data Transfer** («transferencia de datos»): así llama DBeaver tanto a la carga en la base de datos como a la exportación desde ella. A la izquierda están las cinco páginas del asistente: **Import source** (de dónde), **Input file(s)** (qué archivo), **Tables mapping** (a qué tabla y cómo quedarán las columnas), **Data load settings** (cómo cargar) y **Confirm** (el resumen antes de empezar).

![Fig. 2. Import source: el formato CSV (1), Next (2).](../../images/ch02/02-01-02-import-source.png)

**Target: public** es adónde cargamos. **Source format: CSV** es el formato del archivo. Seleccionamos **CSV** y pulsamos **Next >**.

Abajo hay otros dos botones que conviene conocer. **Proceed** empieza la carga enseguida, desde cualquier página del asistente. Mientras no hayamos comprobado todos los ajustes, no lo pulsamos. **Save as task** guarda todos los ajustes como una tarea, para repetir después la carga con un solo botón. Las tareas guardadas están en el panel **Database Tasks**.

## Cómo leer el archivo

En la página **Input file(s)** pulsamos **Browse** y elegimos nuestro archivo.

![Fig. 3. Input file(s): nuestro archivo (1); los ajustes de lectura, Encoding (2), Column delimiter (3), Header position (4).](../../images/ch02/02-01-03-input-file.png)

Más abajo, en **Importer settings**, DBeaver muestra cómo piensa leer el archivo. Lo comparamos con la ficha:

- **Encoding: utf-8**: correcto.
- **Header position: top**: correcto, los nombres de las columnas están en la primera línea.
- **Column delimiter: `,`**: **incorrecto.** Por defecto, DBeaver espera una coma, y en nuestro archivo hay punto y coma.

¿Qué pasaría si cargáramos con la coma? DBeaver buscaría comas en cada línea, y no las hay. Cada línea entera se convertiría en un solo valor, y en lugar de una tabla de cinco columnas tendríamos una de una sola. Y el número de filas coincidiría con la ficha. Por eso, para comprobar, no basta con el número de filas.

Hacemos clic en el valor de la línea **Column delimiter** y ponemos `;`.

![Fig. 4. Column delimiter: el punto y coma (1).](../../images/ch02/02-01-04-delimiter.png)

## Adónde y con qué nombre

Pulsamos **Next >**. En la página **Tables mapping**, DBeaver propone crear una tabla nueva con el nombre del archivo. Si, después de cambiar el separador, la casilla de la izquierda del archivo está desmarcada y arriba aparece el aviso `Set all tables mappings`, la marcamos: sin ella, DBeaver no sabe qué cargar, y los botones **Next >** y **Proceed** siguen apagados.

![Fig. 5. Tables mapping: el nombre de la tabla, calls_112_raw (1); los nombres de las columnas (2).](../../images/ch02/02-01-05-mapping.png)

**Le damos a la tabla nuestro propio nombre.** Hacemos clic en la celda de la columna **Target** y escribimos `calls_112_raw`. El nombre tiene tres partes: `calls` son las llamadas; `112`, el servicio, y `raw`, «en bruto», es decir, los datos tal como llegaron en el archivo. La palabra `raw` en el nombre es una costumbre habitual de los ingenieros: avisa de que esta tabla todavía no se ha comprobado ni puesto en orden. Más adelante construiremos a partir de ella una tabla limpia, `calls_112`, y `calls_112_raw` se quedará como está, como original. A partir de aquí y hasta el final del libro, llamamos a esta tabla `calls_112_raw`.

**Les damos a las columnas nombres cómodos.** Desplegamos la línea del archivo con la flecha **>**. Se ven cinco columnas: a la izquierda, como en el archivo; a la derecha, como quedarán en la tabla. Tres nombres los ha pasado DBeaver a minúsculas por su cuenta: `fecha`, `concejo`, `localidad`. Dos los ha dejado como en el archivo: `Tipo de incidencia` y `Número de incidencias`. Tienen espacios, una mayúscula y una `ú`. Un nombre así en SQL solo se puede escribir entre comillas dobles y exactamente carácter por carácter, lo que es incómodo y facilita los errores. Hacemos clic en ellos en la columna **Target** y les cambiamos el nombre:

- `Tipo de incidencia` → `tipo_incidencia`
- `Número de incidencias` → `numero_incidencias`

Los nombres siguen en español: es una tabla en bruto, todo está como en el archivo, solo que escrito de forma que sea cómodo trabajar con ello en SQL.

**Miramos los tipos.** El botón **Customise…** muestra qué tipos ha elegido DBeaver para las columnas:

![Fig. 6. Los tipos de columna que ha elegido DBeaver: varchar(50) e integer (1).](../../images/ch02/02-01-06-columns-types.png)

- Cuatro columnas son `varchar(50)`: texto de 50 caracteres como máximo.
- `numero_incidencias` es `integer`: un número entero. DBeaver lo ha reconocido bien.
- `fecha` es texto, no fecha. La dejamos así: por qué una fecha guardada como texto «miente» lo veremos, y lo corregiremos, cuando construyamos la tabla limpia.

La longitud 50 la ha elegido DBeaver mirando las líneas del principio del archivo: cuántas mirar lo fija el ajuste de importación **Sample rows count** [3]. Es decir, DBeaver no sabe si más adelante en el archivo hay un valor de más de 50 caracteres. Si lo hay, la carga se corta con un error. En nuestro archivo no hay valores así: la carga funcionará sin errores. Pero con otro archivo no podemos contar con ello. PostgreSQL tiene para el texto el tipo `text`, sin límite de longitud. Lo pondremos cuando construyamos la tabla limpia con nuestro propio comando. En la ventana **Customise…** de nuestro DBeaver no hemos conseguido cambiar el tipo, así que por ahora no lo tocamos.

**Miramos cómo leerá DBeaver los datos.** El botón **Preview data** muestra las primeras filas:

![Fig. 7. Preview data: las letras españolas están bien, Villayón (1), BRECEÑA (2).](../../images/ch02/02-01-07-preview.png)

Las columnas se han separado bien y las letras españolas están intactas. Así que el separador y la codificación son los correctos.

## Cargamos

Pulsamos **Next >**. La página **Data load settings** tiene los ajustes de la propia carga. Los valores por defecto nos sirven.

![Fig. 8. Data load settings: Proceed (1); después de la carga, DBeaver abrirá la tabla (2) y mostrará un mensaje (3).](../../images/ch02/02-01-08-load-settings.png)

A la derecha hay dos ajustes que veremos en acción: **Open table editor on finish**, que abre la tabla nueva después de la carga, y **Show finish message**, que muestra un mensaje cuando la carga termina. Pulsamos **Proceed**. La página **Confirm** se puede recorrer con **Next >** para leer el resumen, pero ya hemos comprobado nosotros todos los ajustes.

Después de la carga, DBeaver abre la tabla en una pestaña aparte, **`calls_112_raw`**:

![Fig. 9. Editor de la tabla: las columnas y sus tipos (1); la tabla en el árbol (2); las pestañas Properties, Data y Diagram (3).](../../images/ch02/02-01-09-table-editor.png)

Es el editor de la tabla. Arriba hay tres pestañas: **Properties** (la organización de la tabla), **Data** (las propias filas) y **Diagram** (el esquema). En **Properties**, abajo, están nuestras cinco columnas: cuatro `varchar(50)` y `numero_incidencias`, de tipo `int4`, que es otro nombre del mismo `integer`, un número entero de 4 bytes. La columna **Not Null** está vacía en todas: en la tabla se permiten valores vacíos.

A la izquierda, en el árbol, **Tables** tiene ahora dos tablas: `calls_112_raw`, con la etiqueta `3M`, y el catálogo de sistemas de coordenadas `spatial_ref_sys`, que trajo PostGIS. El archivo pesa 2 MB y la tabla, unos 3: junto a los datos, el servidor guarda información interna sobre cada fila.

## La comprobación

La carga ha terminado sin errores. Pero eso todavía no significa que se haya cargado **entero**. Abrimos una hoja nueva para la base de datos `pajares` (**SQL ▾ → New SQL script**) y escribimos una nota:

```sql
SELECT count(*) AS n_rows, sum(numero_incidencias) AS n_incidents FROM calls_112_raw;
```

Aquí hay tres palabras nuevas:

- `FROM calls_112_raw` significa «de la tabla `calls_112_raw`». Es la primera vez en el libro que una nota se dirige a una tabla con datos.
- `count(*)` es una función que cuenta filas. El asterisco significa «todas las filas, sean como sean».
- `sum(numero_incidencias)` es una función que suma los valores de una columna en todas las filas.

`AS` da nombres claros a las columnas de la respuesta: `n_rows`, el número de filas, y `n_incidents`, el número de incidencias. Antes de ejecutar, recordamos la ficha: ¿qué dos números tienen que salir? `⌘↩`:

![Fig. 10. La comprobación: la nota (1); la respuesta, 32 847 filas y 35 461 incidencias (2); el mismo número en el panel Value, sin coma (3); la línea de resumen (4).](../../images/ch02/02-01-10-check.png)

**32 847 filas y 35 461 incidencias**: los dos números coinciden con la ficha. El archivo se ha cargado entero: no se ha perdido ninguna fila ni se ha estropeado ningún número.

Qué más se ve en la figura:

- La respuesta es una tabla de una fila y dos columnas: una sola nota ha hecho dos preguntas a la vez.
- La pestaña de la respuesta se llama `calls_112_raw 1`: DBeaver la nombra por la tabla de la que sale la respuesta.
- En la celda pone `32,847`, y en el panel **Value**, `32847`. La coma es solo una forma de mostrar el número en la cuadrícula, para que los números grandes se lean mejor. En la base de datos se guarda simplemente el número.

¿Por qué comprobamos dos números y no uno? El número de filas comprueba que han llegado todas las filas. La suma comprueba que, dentro de las filas, los valores han caído en las columnas correctas y se han leído bien. Una carga con coma en lugar de `;` daría el número de filas correcto, pero no habría con qué calcular la suma.

## Miramos los datos

**Predicción.** Sabemos que la tabla tiene 32 847 filas. ¿Cuántas mostrará DBeaver en la pestaña **Data** cuando la abramos?

Pasamos a la pestaña **`calls_112_raw`** y, dentro, a la pestaña **Data**:

![Fig. 11. Los datos de la tabla: DBeaver ha mostrado las primeras 200 filas (1, 2); una celda localidad vacía (3).](../../images/ch02/02-01-11-data-tab.png)

Son las propias filas de la tabla. Abajo pone `200 row(s) fetched` y `200+`: DBeaver ha traído del servidor las primeras 200 filas, no las 32 847. El **200** es un ajuste de DBeaver: son las filas que DBeaver recoge de una vez. Las demás filas están en la base de datos (las acabamos de contar); simplemente llegan a la pantalla por partes. Se ve otra cosa: en muchas filas la celda `localidad` está vacía. El operador del 112 no siempre registraba la localidad. Cómo encontrar esas filas lo veremos cuando empecemos a hacerle preguntas a la tabla.

## Guardamos la hoja

Guardamos la hoja de la comprobación (`⌘S`) y le cambiamos el nombre: botón derecho en la pestaña de la hoja → **Rename File**. El nombre nuevo, `02_01_import_check.sql`, es el script de la lección 2.1, la comprobación de la carga. Hasta el final del libro lo llamamos así.

## Trucos de programador

Cada carga la cerramos con una comprobación. Los números de control los sacamos de la ficha de los datos o los calculamos a partir del archivo de antemano, antes de cargarlo, y solo después los comparamos con la base de datos. Un número apuntado de antemano no se puede ajustar sin querer a lo que ha mostrado la base de datos.

Los datos en bruto no se corrigen en su sitio. La tabla `_raw` es una copia del archivo en la base de datos. Limpiaremos y ordenaremos en otra tabla, y el original quedará a mano para comparar.

Los nombres en la base de datos llevan letras minúsculas sin tildes ni eñes, números y guion bajo. Así no hace falta ponerlos entre comillas y se escriben igual en SQL, en Python y en QGIS.

Si hay que repetir la carga (ha llegado un archivo nuevo con el mismo formato), sus ajustes se pueden guardar con el botón **Save as task**: así, la próxima vez no habrá que volver a poner el separador ni los nombres.

## Dato curioso

¿Por qué en un archivo español el separador es el punto y coma y no la coma, como dice el nombre del formato (Comma-Separated Values)? En España, como en muchos países de Europa, la coma es el separador decimal: `1454,55` m. Si la coma separara también las columnas, el número `1454,55` se partiría en dos valores. Por eso los programas con la configuración regional europea, Excel incluido, guardan el CSV con punto y coma [2]. Un archivo de un organismo español con `;` no es un error, sino una costumbre del país. Y DBeaver, por defecto, espera una coma. Así que, al abrir cualquier CSV, lo primero es mirar qué separa sus valores.

## Errores posibles

**La tabla ha salido de una sola columna.** El separador es incorrecto: DBeaver no lo ha encontrado en las líneas. Volvemos a **Input file(s)** y ponemos en **Column delimiter** el carácter que usa el archivo.

**En lugar de las letras españolas salen símbolos raros.** La codificación es incorrecta. En **Input file(s)**, en **Encoding**, ponemos la que indica la ficha del archivo; en nuestro caso, `utf-8`.

**Next > y Proceed están apagados, y arriba pone `Set all tables mappings`.** No está marcado qué cargar: marcamos la casilla de la izquierda del archivo en la página **Tables mapping**.

**La carga se corta con un error de valor demasiado largo.** En alguna columna hay un valor más largo de lo que permite el tipo, por ejemplo más de 50 caracteres para `varchar(50)`. DBeaver elige la longitud mirando las primeras líneas del archivo, y un valor largo puede aparecer más adelante. La solución es el tipo `text`, texto de cualquier longitud; nos hará falta cuando construyamos la tabla limpia.

**La comprobación no cuadra.** No seguimos. Primero buscamos dónde está la pérdida: qué filas o valores no han llegado. Las conclusiones sacadas de datos incompletos son peores que no tener conclusiones.

**La comprobación devuelve dos números iguales: 32 847 y 32 847.** En lugar de `sum(numero_incidencias)` hemos escrito `count(numero_incidencias)`. `count` cuenta las filas que tienen valor, no suma los valores. La suma solo la da `sum`.

**La comprobación devuelve el doble: 65 694 filas y 70 922 incidencias.** Hemos cargado el archivo en la misma tabla por segunda vez. El asistente no sustituye las filas antiguas, sino que añade otras nuevas, y la comprobación con la ficha enseguida muestra que hay el doble de filas. Una tabla así se vacía y el archivo se carga una sola vez; cómo se hace con un comando lo veremos cuando construyamos nuestra propia tabla de llamadas.

## Lo que hemos entendido

Un archivo llega a la base de datos con el asistente **Import Data**: formato, archivo, ajustes de lectura, tabla y columnas, carga. El separador y la codificación DBeaver no los averigua solo: los comprobamos con la ficha de los datos. A la tabla nueva, con los datos tal como están en el archivo, le añadimos `_raw`, y a las columnas les damos nombres sin espacios ni letras especiales. Después de cargar, la comprobación con la ficha es obligatoria: `count(*)` cuenta las filas y `sum()` suma los valores. Dos números de control atrapan más errores que uno. `FROM` le dice al servidor de qué tabla sacar la respuesta. Así se comprueba cualquier carga de cualquier archivo en cualquier base de datos: el número de filas y la suma de control de la ficha.

## Tres preguntas

**1. ¿Por qué para comprobar usamos dos números, el número de filas y la suma, y no solo el número de filas?**

:::{dropdown} Respuesta

El número de filas comprueba que han llegado todas las filas. La suma comprueba que, dentro de las filas, los valores han caído en las columnas correctas y se han leído bien. Con un separador equivocado habría las mismas filas, pero no habría con qué calcular la suma.
:::

**2. ¿Para qué sirve la palabra `raw` en el nombre de la tabla?**

:::{dropdown} Respuesta

Dice que la tabla tiene datos en bruto, exactamente como en el archivo, todavía sin comprobar ni ordenar. La tabla limpia la construiremos aparte, y la tabla en bruto se quedará como original.
:::

**3. En la celda, DBeaver muestra `32,847`, y en el panel Value, `32847`. ¿Qué número se guarda en la base de datos?**

:::{dropdown} Respuesta

`32847`. La coma es solo una forma de mostrarlo en la cuadrícula, para que los números grandes se lean mejor.
:::

## Calentamiento

Los cinco primeros ejercicios recorren los pasos de la lección en orden con otro archivo: `towers.csv`, los apoyos de la línea de 400 kV junto al puerto de Pajares. Está en la misma carpeta `data/` del repositorio del libro que el archivo del 112. Lo descargamos igual: abrimos el archivo en GitHub y pulsamos **Download raw file**.

**4. Buscamos en la ficha de los datos (`data/README.md`) la descripción de `towers.csv`. ¿Qué separador tiene, dónde están los nombres de las columnas, qué codificación usa y cuántas filas tiene?**

:::{dropdown} Respuesta

El separador es la coma, los nombres de las columnas están en la primera línea, la codificación es UTF-8 y hay 33 filas, una por apoyo. A diferencia del archivo del 112, aquí el separador es `,`.
:::

**5. Cargamos `towers.csv` con el asistente Import Data en la tabla `towers_practice`. ¿Qué ajuste del paso Input file(s) no hace falta cambiar esta vez, y por qué?**

:::{dropdown} Respuesta

**Column delimiter**. DBeaver espera por defecto una coma, y en este archivo el separador es precisamente la coma. Lo demás, como en la lección: **Encoding** `utf-8`, **Header position** `top`, y en la columna **Target** escribimos el nombre `towers_practice`. Los nombres de las columnas del archivo ya no tienen espacios ni letras especiales, así que se pueden dejar.
:::

**6. Comprobamos la carga con la ficha. ¿Qué nota escribimos y qué tiene que devolver?**

:::{dropdown} Respuesta

```sql
SELECT count(*) AS n_rows FROM towers_practice;
```

33 filas, como en la ficha. La ficha de este archivo no da ninguna suma, así que la segunda prueba la buscamos a ojo en el siguiente ejercicio.
:::

**7. ¿Cómo nos aseguramos de que los valores han caído en sus columnas?**

:::{dropdown} Respuesta

Abrimos la tabla `towers_practice` en la pestaña **Data** y comparamos su primera fila con la primera línea de datos del archivo: `N01`, tramo `N`, altura del apoyo `28.6`. Si el separador fuera el equivocado, toda la línea habría acabado en una sola columna.
:::

**8. Guardamos la hoja de la comprobación. ¿Con qué nombre?**

:::{dropdown} Respuesta

`⌘S`, luego botón derecho en la pestaña de la hoja → **Rename File** → por ejemplo `02_01_towers_check.sql`. El número de lección al principio del nombre mantiene en orden los archivos de la carpeta **Scripts**. La tabla `towers_practice` no la volveremos a necesitar. La dejamos de momento en la base de datos; la borraremos cuando aprendamos a borrar tablas.
:::

Los tres últimos ejercicios son sobre lo que hemos visto antes y que nos servirá en cada trabajo futuro.

**9. ¿Para qué sirven las palabras `IF NOT EXISTS` en la nota `CREATE EXTENSION IF NOT EXISTS postgis;`?**

:::{dropdown} Respuesta

Para poder ejecutar la hoja otra vez. Si PostGIS ya está activado, el servidor no da un error: avisa de que se salta el comando, y la hoja sigue ejecutándose.
:::

**10. ¿En qué se diferencia `⌘↩` de `⌥X`?**

:::{dropdown} Respuesta

`⌘↩` ejecuta una nota: la que tiene el cursor. `⌥X` (**Execute SQL script**) ejecuta la hoja entera, una nota tras otra.
:::

**11. ¿Qué cuatro cosas sabe la conexión de DBeaver con el servidor?**

:::{dropdown} Respuesta

El ordenador (**Host**, en nuestro caso `localhost`), la puerta (**Port**, `5432`), la base de datos (**Database**, ahora `pajares`) y el nombre de usuario (**Username**, `postgres`).
:::

## Fuentes

1. Ficha de los datos del libro, `data/README.md` en el repositorio — https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md. Datos: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» Son llamadas al 112 e incidencias atendidas, no daños comprobados.
2. Cisco, «Resolve Excel CSV Delimiter and Quotation Issues»: en los países donde la coma es el separador decimal, Excel separa por defecto los campos del CSV con punto y coma — https://www.cisco.com/c/en/us/support/docs/ios-nx-os-software/ios-software-release-12211cx/223104-resolve-excel-csv-delimiter-and.pdf (consultado el 14.12.2026).
3. DBeaver Documentation, «Data import» (ajustes de CSV: **Sample rows count**, cuántas filas se miran para adivinar la longitud y el tipo de las columnas) — https://dbeaver.com/docs/dbeaver/Data-import/ (consultado el 17.12.2026).
4. Archivo `data/towers.csv` (apoyos de la línea de 400 kV, calentamiento) — ficha de los datos del libro, `data/README.md` — https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md (consultado el 20.12.2026). Licencia ODbL 1.0. «© OpenStreetMap contributors»; «Obra derivada de LiDAR-PNOA-cob3 2022-2025 CC-BY 4.0 scne.es»; «Obra derivada de MDT02-cob2 2015-2021 CC-BY 4.0 scne.es».
