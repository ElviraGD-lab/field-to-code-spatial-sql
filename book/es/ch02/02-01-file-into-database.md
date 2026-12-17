---
title: "Lección 2.1. El archivo llega a la base de datos"
---

Hasta ahora hemos preparado el sitio: el servidor, el cliente y nuestra base de datos `pajares` con PostGIS. Hoy llegan por primera vez datos reales a la base de datos: la tabla de llamadas al 112 Asturias que vimos en el navegador en la lección 1.1.

La idea de la lección: no basta con cargar un archivo; hay que demostrar que se ha cargado entero. En la ficha de nuestros datos hay dos números de control: **32 847 filas** y **35 461 incidencias** (la suma de la columna `Número de incidencias`). Cuando el archivo esté en la base de datos, le preguntaremos a la propia base de datos cuántas filas tiene y qué suma le sale. Si los dos números coinciden, la carga no ha perdido nada. Si no coinciden, lo sabremos en el momento, y no al cabo de un mes, cuando ya se hayan sacado conclusiones. Es como el error de cierre de una poligonal: mientras no cierra, el levantamiento no se entrega.


## Calentamiento

Respondemos nosotros, sin pista; las respuestas están al final de la lección.

**1.** ¿Qué respuesta debe dar la nota `SHOW server_encoding;` en la base de datos `pajares`, y por qué es importante para los datos del 112?

:::{dropdown} Respuesta
`UTF8`. En los datos del 112 hay muchas letras españolas (`ó`, `ñ`, `á`), y solo en la codificación UTF8 cada una es una sola letra, que las funciones del servidor cuentan y comparan bien.
:::

**2.** Después de `CREATE DATABASE`, DBeaver no ha mostrado **Results**, sino **Statistics**. ¿Por qué?

:::{dropdown} Respuesta
`CREATE` no pregunta nada: hace algo. No hay tabla de respuesta, así que DBeaver muestra un informe de la ejecución: cuántas filas han cambiado y cuánto tiempo ha tardado.
:::

**3.** ¿Cómo encuentra el servidor la fila que necesita: por su número o por sus valores?

:::{dropdown} Respuesta
Por los valores de sus columnas. En una tabla de una base de datos no hay números de fila, y el orden de las filas no significa nada.
:::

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

Es el menú de acciones con tablas. Desde aquí se puede crear una tabla con un formulario (**Create New Table**), ver el esquema de relaciones (**View Diagram**, que nos hará falta en el capítulo 4) y actualizar el árbol (**Refresh**, `F5`). Necesitamos la opción **Import Data**: cargar datos de un archivo en una tabla. Hemos abierto el menú en la carpeta **Tables** del esquema `public`, así que DBeaver ya sabe adónde cargar.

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

**Le damos a la tabla nuestro propio nombre.** Hacemos clic en la celda de la columna **Target** y escribimos `calls_112_raw`. El nombre tiene tres partes: `calls` son las llamadas; `112`, el servicio, y `raw`, «en bruto», es decir, los datos tal como llegaron en el archivo. La palabra `raw` en el nombre es una costumbre habitual de los ingenieros: avisa de que esta tabla todavía no se ha comprobado ni puesto en orden. En la lección 2.3 construiremos a partir de ella una tabla limpia, `calls_112`, y `calls_112_raw` se quedará como está, como original. A partir de aquí y hasta el final del libro, llamamos a esta tabla `calls_112_raw`.

**Les damos a las columnas nombres cómodos.** Desplegamos la línea del archivo con la flecha **>**. Se ven cinco columnas: a la izquierda, como en el archivo; a la derecha, como quedarán en la tabla. Tres nombres los ha pasado DBeaver a minúsculas por su cuenta: `fecha`, `concejo`, `localidad`. Dos los ha dejado como en el archivo: `Tipo de incidencia` y `Número de incidencias`. Tienen espacios, una mayúscula y una `ú`. Un nombre así en SQL solo se puede escribir entre comillas dobles y exactamente carácter por carácter, lo que es incómodo y facilita los errores. Hacemos clic en ellos en la columna **Target** y les cambiamos el nombre:

- `Tipo de incidencia` → `tipo_incidencia`
- `Número de incidencias` → `numero_incidencias`

Los nombres siguen en español: es una tabla en bruto, todo está como en el archivo, solo que escrito de forma que sea cómodo trabajar con ello en SQL.

**Miramos los tipos.** El botón **Customise…** muestra qué tipos ha elegido DBeaver para las columnas:

![Fig. 6. Los tipos de columna que ha elegido DBeaver: varchar(50) e integer (1).](../../images/ch02/02-01-06-columns-types.png)

- Cuatro columnas son `varchar(50)`: texto de 50 caracteres como máximo.
- `numero_incidencias` es `integer`: un número entero. DBeaver lo ha reconocido bien.
- `fecha` es texto, no fecha. La dejamos así: en la lección 2.3 veremos por qué una fecha guardada como texto «miente», y lo corregiremos.

La longitud 50 la ha elegido DBeaver mirando las líneas del principio del archivo: cuántas mirar lo fija el ajuste de importación **Sample rows count** [3]. Nosotros hemos revisado el archivo entero: el valor más largo está en la columna `Localidad`, `BARCENA (LA) (SAMTA EULALIA DE LAS DORIGAS)`, con 43 caracteres. Cabe y la carga funcionará, pero el margen es de solo 7 caracteres. PostgreSQL tiene para el texto el tipo `text`, sin límite de longitud. Lo pondremos en la lección 2.3, cuando construyamos la tabla limpia con nuestro propio comando. En la ventana **Customise…** de nuestro DBeaver no hemos conseguido cambiar el tipo, así que por ahora no lo tocamos.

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

Son las propias filas de la tabla. Abajo pone `200 row(s) fetched` y `200+`: DBeaver ha traído del servidor las primeras 200 filas, no las 32 847. El **200** es un ajuste de DBeaver: son las filas que DBeaver recoge de una vez. Las demás filas están en la base de datos (las acabamos de contar); simplemente llegan a la pantalla por partes. Se ve otra cosa: en muchas filas la celda `localidad` está vacía. El operador del 112 no siempre registraba la localidad. Cómo encontrar esas filas lo veremos en la lección 2.2.

## Guardamos la hoja

Guardamos la hoja de la comprobación (`⌘S`) y le cambiamos el nombre: botón derecho en la pestaña de la hoja → **Rename File**. El nombre nuevo, `02_01_import_check.sql`, es el script de la lección 2.1, la comprobación de la carga. Hasta el final del libro lo llamamos así.


## Encuentra el error

En las tres historias el servidor no ha avisado de ningún error. Pero la conclusión «la carga ha llegado completa» es precipitada. Buscamos por qué.

**4.** Un compañero ha cargado el archivo dejando el separador `,` y ha comprobado la carga así. La respuesta es 32 847, como en la ficha, y ha decidido que todo está en orden.

```sql
SELECT count(*) AS n_rows FROM calls_112_raw;
```

:::{dropdown} Respuesta
Con el separador `,` cada fila del archivo ha entrado entera en una sola columna. Hay tantas filas como en el archivo, por eso `count(*)` coincide con la ficha. El error solo lo habría mostrado la segunda comprobación, la suma de incidencias: no hay de qué calcularla. Siempre comprobamos dos números.
:::

**5.** Queríamos comprobar la suma de incidencias y hemos escrito la nota de abajo. Ha devuelto 32 847 y 32 847.

```sql
SELECT count(*) AS n_rows, count(numero_incidencias) AS n_incidents FROM calls_112_raw;
```

:::{dropdown} Respuesta
`count(numero_incidencias)` no suma: cuenta cuántas filas tienen un valor en esa columna. Todas lo tienen, así que otra vez 32 847. La suma la da `sum(numero_incidencias)`: 35 461.
:::

**6.** Hemos cargado el archivo en `calls_112_raw` y, una semana después, sin acordarnos, otra vez en la misma tabla. La comprobación ha devuelto 65 694 filas y 70 922 incidencias.

:::{dropdown} Respuesta
El archivo se ha cargado dos veces: 65 694 = 2 × 32 847 y 70 922 = 2 × 35 461. El asistente de importación añade las filas a las que ya hay en la tabla. La comparación con la ficha muestra enseguida que hay el doble de filas. La tabla se vacía y se carga una sola vez.
:::

## Práctica

**7.** ¿Cuántas columnas tiene `calls_112_raw` y de qué tipo son?

:::{dropdown} Respuesta
Cinco: cuatro de texto `varchar(50)` (`fecha`, `concejo`, `localidad`, `tipo_incidencia`) y un número entero, `numero_incidencias` (`integer`).
:::

**8.** ¿Qué significa el tipo `int4` en la pestaña **Properties**?

:::{dropdown} Respuesta
Un número entero que ocupa 4 bytes. Es otro nombre del mismo tipo `integer`.
:::

**9.** ¿Cuántas filas tiene la tabla de sistemas de coordenadas `spatial_ref_sys`? Escribimos la nota.

:::{dropdown} Respuesta
```sql
SELECT count(*) AS n_rows FROM spatial_ref_sys;
```

8500 filas: una por cada sistema de coordenadas.
:::

**10.** ¿Qué significa el número que devuelve esta nota y qué nos dice?

```sql
SELECT sum(numero_incidencias) - count(*) AS extra FROM calls_112_raw;
```

:::{dropdown} Respuesta
2614. Si en cada fila hubiera exactamente una incidencia, la suma coincidiría con el número de filas y la respuesta sería 0. Así que en parte de las filas hay más de una incidencia: en total, 2614 más que filas.
:::

**11.** La columna `localidad` es de tipo `varchar(50)`. ¿Qué pasaría en la carga si en el archivo hubiera un nombre de 60 caracteres?

:::{dropdown} Respuesta
La carga se detendría con el error `value too long for type character varying(50)`: el valor es más largo de lo que permite el tipo. Por eso en la tabla limpia usaremos para el texto el tipo `text`, sin límite de longitud.
:::

**12.** ¿Por qué abajo, en la pestaña **Data**, pone `200 row(s) fetched`, si la tabla tiene 32 847 filas?

:::{dropdown} Respuesta
DBeaver trae las filas del servidor por tandas de 200, para no llevar a la pantalla toda la tabla de golpe. Las demás filas están en la base de datos: las hemos contado.
:::

**13.** ¿Qué tres cosas del archivo le decimos a DBeaver y en qué orden?

:::{dropdown} Respuesta
El separador (punto y coma), la codificación (UTF-8) y que la primera línea tiene los nombres de las columnas. La codificación y la cabecera las ha adivinado DBeaver; el separador lo hemos cambiado nosotros.
:::

**14.** Escribimos una nota que responda en una sola fila a dos preguntas: cuántas filas tiene `calls_112_raw` y cuántos tipos de incidencia distintos hay (`tipo_incidencia`). Pista: si dentro de `count`, delante de la columna, ponemos la palabra `DISTINCT` («distintos»), el servidor cuenta solo los valores diferentes.

:::{dropdown} Respuesta
```sql
SELECT count(*) AS n_rows, count(DISTINCT tipo_incidencia) AS n_types FROM calls_112_raw;
```

32 847 filas y 5 tipos de incidencia.
:::

## Explícalo con tus palabras

**15.** Explicamos a un compañero por qué una carga sin errores todavía no significa que el archivo haya llegado completo. Usamos la comparación con el error de cierre de la poligonal.

:::{dropdown} Respuesta
Una carga sin errores solo dice que DBeaver ha escrito algo en la tabla. Como en una poligonal: está trazada, pero mientras el error de cierre no esté dentro de la tolerancia no se puede decir que sea correcta. El error de cierre de la carga es la diferencia con la ficha en dos números: filas y suma. Si cuadran los dos, la carga está completa.
:::

**16.** ¿Qué significa la palabra `raw` en el nombre de la tabla y por qué no se corrige la tabla en bruto?

:::{dropdown} Respuesta
`raw` significa «en bruto»: los datos tal como llegaron en el archivo. La tabla en bruto no se toca; se queda como original. La tabla limpia se construye aparte a partir de ella, y si hay un error en la limpieza siempre se puede empezar de nuevo desde el original.
:::

## Lo que hemos entendido

Un archivo llega a la base de datos con el asistente **Import Data**: formato, archivo, ajustes de lectura, tabla y columnas, carga. El separador y la codificación DBeaver no los averigua solo: los comprobamos con la ficha de los datos. A la tabla nueva, con los datos tal como están en el archivo, le añadimos `_raw`, y a las columnas les damos nombres sin espacios ni letras especiales. Después de cargar, la comprobación con la ficha es obligatoria: `count(*)` cuenta las filas y `sum()` suma los valores. Dos números de control atrapan más errores que uno. `FROM` le dice al servidor de qué tabla sacar la respuesta.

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

**La carga se corta con un error de valor demasiado largo.** En alguna columna hay un valor más largo de lo que permite el tipo, por ejemplo más de 50 caracteres para `varchar(50)`. DBeaver elige la longitud mirando las primeras líneas del archivo, y un valor largo puede aparecer más adelante. La solución es el tipo `text`, al que llegaremos en la lección 2.3.

**La comprobación no cuadra.** No seguimos. Primero buscamos dónde está la pérdida: qué filas o valores no han llegado. Las conclusiones sacadas de datos incompletos son peores que no tener conclusiones.

## Tres preguntas

**17. ¿Por qué para comprobar usamos dos números, el número de filas y la suma, y no solo el número de filas?**

:::{dropdown} Respuesta
El número de filas comprueba que han llegado todas las filas. La suma comprueba que, dentro de las filas, los valores han caído en las columnas correctas y se han leído bien. Con un separador equivocado habría las mismas filas, pero no habría con qué calcular la suma.
:::

**18. ¿Para qué sirve la palabra `raw` en el nombre de la tabla?**

:::{dropdown} Respuesta
Dice que la tabla tiene datos en bruto, exactamente como en el archivo, todavía sin comprobar ni ordenar. La tabla limpia la construiremos aparte, y la tabla en bruto se quedará como original.
:::

**19. En la celda, DBeaver muestra `32,847`, y en el panel Value, `32847`. ¿Qué número se guarda en la base de datos?**

:::{dropdown} Respuesta
`32847`. La coma es solo una forma de mostrarlo en la cuadrícula, para que los números grandes se lean mejor.
:::

## Ejercicio

**20.** Contamos cuántos municipios distintos hay en la tabla (`concejo`: así se llaman los municipios en Asturias). Para eso, dentro de `count` ponemos la palabra `DISTINCT` («distintos»): `count(DISTINCT concejo)`. Antes de ejecutar, miramos la ficha de los datos: ¿cuántos municipios figuran en ella?

:::{dropdown} Respuesta
```sql
SELECT count(DISTINCT concejo) AS n_concejos FROM calls_112_raw;
```

El servidor devolverá **78**: los municipios que figuran en la ficha. Es otra comprobación más, ahora del contenido: los 78 municipios de los que habla la ficha han llegado a la base de datos.
:::

## Fuentes

1. Ficha de los datos del libro, `data/README.md` en el repositorio — https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md. Datos: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» Son llamadas al 112 e incidencias atendidas, no daños comprobados.
2. Cisco, «Resolve Excel CSV Delimiter and Quotation Issues»: en los países donde la coma es el separador decimal, Excel separa por defecto los campos del CSV con punto y coma — https://www.cisco.com/c/en/us/support/docs/ios-nx-os-software/ios-software-release-12211cx/223104-resolve-excel-csv-delimiter-and.pdf (consultado el 14.12.2026).
3. DBeaver Documentation, «Data import» (ajustes de CSV: **Sample rows count**, cuántas filas se miran para adivinar la longitud y el tipo de las columnas) — https://dbeaver.com/docs/dbeaver/Data-import/ (consultado el 17.12.2026).
