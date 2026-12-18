---
title: "Lección 1.4. La conexión y la primera nota"
---

La idea de la lección: una conexión es una dirección. Cuando DBeaver sabe dónde está el servidor, a qué puerta llamar, a qué base de datos ir y en nombre de quién, puede llevar nuestras notas y traer las respuestas. Y a una pregunta el servidor responde siempre con la misma forma: una tabla.

## Lo que ya sabemos

**Lo que ya tenemos.** En el ordenador funciona el servidor PostgreSQL: espera preguntas en segundo plano en la puerta 5432, el puerto. También tenemos instalado el cliente DBeaver y conocemos su ventana: arriba, la barra de herramientas; a la izquierda, la lista de conexiones **Connections** y las carpetas del proyecto **Files**; en el centro, la zona de trabajo. Los botones de conexión todavía están apagados: no hay conexión.

**Lo que aún no podemos hacer.** El servidor y el cliente no saben nada el uno del otro, así que no hay adónde enviar una nota.

**Lo que haremos hoy.** Los presentaremos: crearemos en DBeaver una conexión con el servidor, echaremos un vistazo dentro del servidor y le enviaremos nuestras primeras notas en SQL.

## Qué es una conexión

El servidor es el archivero, y el cliente, la ventanilla por la que entregamos las notas. Para que la ventanilla funcione, DBeaver tiene que saber cuatro cosas:

- **Host**: en qué ordenador funciona el servidor. El nuestro está en este mismo ordenador, y ese ordenador se llama siempre `localhost`, «aquí».
- **Port**: a qué puerta llamar. En PostgreSQL suele ser la `5432`.
- **Database**: a qué base de datos ir. En un servidor puede haber tantas bases de datos como queramos. Todavía no tenemos una propia, así que vamos a `postgres`: es la base de datos por defecto, y existe en todos los servidores desde el principio.
- **Username**: en nombre de quién entramos. El usuario principal del servidor también se llama `postgres`.

Una conexión es simplemente una dirección y un nombre guardados en DBeaver. La creamos una vez y luego la usamos siempre.

## Creamos la conexión

**1. Abrimos el asistente.** En la barra de herramientas pulsamos el primer botón, el enchufe con el signo más: **New Database Connection**. Se abre la ventana **Connect to a database**.

![Fig. 1. Select your database: campo de búsqueda (1), PostgreSQL (2), botón Next (3).](../../images/ch01/01-04-01-select-database.png)

Aquí DBeaver muestra todas las bases de datos con las que sabe hablar. El icono de PostgreSQL, con el elefante, suele verse enseguida. Si no aparece, escribimos `postgre` en el campo de búsqueda y la lista se reduce. El orden de los iconos puede ser distinto del de nuestra captura: depende del selector **Sort by**. Elegimos **PostgreSQL** y pulsamos **Next**.

**2. Elegimos el driver.** En la página **Select a driver**, DBeaver pregunta qué driver usar.

![Fig. 2. Select a driver: PostgreSQL standard driver (1), Next (2).](../../images/ch01/01-04-02-select-driver.png)

El driver es un intérprete entre DBeaver y el servidor. DBeaver está escrito en el lenguaje Java, y los programas en Java hablan con las bases de datos mediante un conjunto estándar de reglas, JDBC. Cada base de datos tiene su propio driver, que traduce esas reglas al idioma de su servidor [1]. Necesitamos el primero: **PostgreSQL standard driver**. El segundo es para servidores en la nube de Google, y el tercero, para versiones muy antiguas de PostgreSQL. Elegimos el primero y pulsamos **Next**.

**3. Rellenamos la dirección.** Se abre la pestaña **Main**. DBeaver ya ha rellenado casi todo él solo.

![Fig. 3. Pestaña Main: Host y Port (1), Database (2), Username y Password (3), Connection name (4), Test Connection (5), Finish (6).](../../images/ch01/01-04-03-main-tab.png)

Lo comprobamos con la figura:

1. **Host:** `localhost`, **Port:** `5432`.
2. **Database:** `postgres`. La casilla **Show all databases** no la tocamos.
3. **Username:** `postgres`. **Password:** en Mac lo dejamos vacío: Postgres\.app deja entrar sin contraseña a los programas del mismo ordenador. En Windows y Linux escribimos la contraseña que pusimos al usuario `postgres` al instalar. La casilla **Save password** la dejamos marcada, para que DBeaver no pida la contraseña cada vez.
4. **Connection name:** `PostgreSQL@localhost`. Es el nombre de la conexión en la lista; se puede cambiar, pero lo dejamos como está.

La línea **URL** de arriba está apagada: DBeaver la monta él solo a partir de estos campos. `jdbc:postgresql://localhost:5432/postgres` es la misma dirección en una sola línea: el intérprete JDBC, el servidor PostgreSQL, el ordenador `localhost`, la puerta `5432` y la base de datos `postgres`.

**4. Lo comprobamos con Test Connection.** Antes de guardar, pulsamos **Test Connection**, abajo a la izquierda. La primera vez, DBeaver puede pedirnos dos cosas más.

Primero dirá que no tiene los archivos del driver y propondrá descargarlos:

![Fig. 4. Driver settings: DBeaver descarga los archivos del driver de PostgreSQL. Pulsamos Download (1).](../../images/ch01/01-04-04-download-driver.png)

Es ese mismo intérprete. DBeaver no tiene de antemano los drivers de todas las bases de datos, y descarga el que hace falta en la primera conexión. Pulsamos **Download**. Hace falta internet. Se hace una sola vez.

Después, en Mac, Postgres\.app nos pedirá permiso:

![Fig. 5. Postgres\.app: «DBeaver.app» quiere conectarse sin contraseña. Pulsamos OK (1).](../../images/ch01/01-04-05-postgres-permission.png)

Es una protección de Postgres\.app: sin contraseña, solo deja entrar a los programas que hemos autorizado. Pulsamos **OK**.

Si todo va bien, DBeaver muestra la ventana **Connection test**:

![Fig. 6. Connection test: Connected, servidor PostgreSQL 18.7 (1). Pulsamos OK (2).](../../images/ch01/01-04-06-connection-test.png)

**Connected** significa «conectado». En la línea **Server**, el servidor se ha presentado él mismo: PostgreSQL 18.7. En la línea **Driver** está el intérprete que acabamos de descargar. El número entre paréntesis después de Connected es cuántos milisegundos ha tardado la prueba. La primera prueba es lenta, porque incluye la descarga del driver y la espera de nuestro OK. Pulsamos **OK** y, en la ventana de la conexión, **Finish**.

**5. La conexión, en la lista.** En el panel **Connections** ha aparecido una línea:

![Fig. 7. La nueva conexión PostgreSQL@localhost en el panel Connections (1).](../../images/ch01/01-04-07-connection-created.png)

`PostgreSQL@localhost` es el nombre de la conexión, y el `localhost:5432` apagado de la derecha, su dirección. La línea ha aparecido, pero todavía no estamos conectados: de momento, la conexión es solo una dirección apuntada. La conexión empieza cuando la abrimos.

## Miramos dentro del servidor

Pulsamos la flecha **>** a la izquierda de `PostgreSQL@localhost`. DBeaver se conecta al servidor, y en el icono del elefante aparece una marca verde: estamos dentro. Seguimos abriendo: **Databases** → **postgres** → **Schemas** → **public**.

![Fig. 8. Árbol de la conexión: base de datos postgres (1), esquema public (2), carpeta Tables (3).](../../images/ch01/01-04-08-tree.png)

Así guarda el servidor los datos: en el servidor hay bases de datos, en cada base de datos hay esquemas y en cada esquema hay tablas. Ahora hemos recorrido ese camino con nuestras manos: **servidor** `PostgreSQL@localhost` → **base de datos** `postgres` → **esquema** `public` → **tablas**.

- **Databases**: las bases de datos de este servidor. Se ve una, `postgres`, porque no hemos marcado la casilla **Show all databases**: DBeaver muestra solo la base de datos que hemos nombrado en la conexión.
- **Schemas**: los esquemas. Un esquema es como una sección de la sala de archivo: una base de datos puede dividirse en varios esquemas, y las tablas están dentro de los esquemas. El esquema `public` existe en todas las bases de datos nuevas. Si no nombramos el esquema, todo se crea en él.
- `postgres` y `public` aparecen en negrita. Significa que las notas irán justo aquí. Lo veremos también en la barra de herramientas.
- Dentro de `public` hay carpetas según el tipo de cosas que guarda la base de datos. La principal es **Tables**, las tablas. No tiene flecha **>**, así que está vacía: en la base de datos por defecto no hay tablas. Nuestras tablas aparecerán en nuestra base de datos. **Views** son preguntas guardadas; llegaremos a ellas más adelante. **Indexes** son índices que aceleran la búsqueda. **Functions** son funciones, acciones ya preparadas. Las demás carpetas no nos hacen falta por ahora.
- Debajo de `public` hay más carpetas de la base de datos, entre ellas **Extensions**: las extensiones activadas en esta base de datos. Aquí llegará PostGIS cuando lo activemos en nuestra propia base de datos.

Ninguna carpeta de `public` tiene flecha: el esquema está vacío. Es la imagen honesta de un servidor nuevo.

## Abrimos una hoja para las notas

Las notas se escriben en el editor SQL. Seleccionamos la línea `PostgreSQL@localhost` en **Connections**, pulsamos **SQL ▾** en la barra de herramientas y en el menú elegimos **New SQL script**. Lo mismo hace la combinación de teclas `^]` (Control y el corchete de cierre).

![Fig. 9. Menú SQL (1): New SQL script (2).](../../images/ch01/01-04-09-sql-menu.png)

En la zona de trabajo se ha abierto una pestaña, y la ventana ha cambiado bastante:

![Fig. 10. Editor SQL: botones de transacción y modo Auto (1), adónde irá la nota (2), pestaña de la hoja (3), botón Execute SQL query (4), hoja para las notas (5).](../../images/ch01/01-04-10-editor.png)

La recorremos por números.

**1. Commit, Rollback y Auto.** Estos botones se encargan de guardar los cambios en la base de datos. Commit y Rollback están apagados porque en el campo pone **Auto**: cada cambio se guarda al momento. Ahora no cambiamos nada, solo preguntamos, así que volveremos a ellos más adelante.

**2. Adónde irá la nota.** `PostgreSQL@localhost` y `public@postgres`: a este servidor, a la base de datos `postgres` y al esquema `public`. Son los mismos `postgres` y `public` que aparecen en negrita en el árbol. Si algún día el servidor responde «esa tabla no existe», lo primero es mirar aquí: quizá la nota ha ido a otra base de datos.

**3. Pestaña de la hoja.** `<PostgreSQL@localhost> Script`. Entre ángulos está el nombre de la conexión: la hoja sabe a quién enviar lo que escribimos. El título de la ventana repite la misma dirección.

**4. Execute SQL query.** El triángulo naranja es el botón principal del editor: envía al servidor la nota en la que está el cursor. Si ponemos el ratón encima, DBeaver muestra el nombre y la combinación de teclas: **Execute SQL query (⌘↩)**, es decir, Command y Return. En Windows y Linux, Control y Enter [2]. Debajo hay algunos botones más, cuyos nombres también se ven al poner el ratón encima. Necesitaremos dos: **Execute SQL in new tab** ejecuta y muestra la respuesta en una pestaña nueva, y **Execute SQL script** ejecuta una tras otra todas las notas de la hoja.

**5. La hoja.** Un campo grande donde escribimos las notas.

## La primera nota

Hacemos clic en la hoja y escribimos una línea:

```sql
SELECT 1 + 1;
```

La vemos palabra por palabra:

- `SELECT` significa «selecciona», «muestra». Con esta palabra empieza casi cualquier pregunta a una base de datos.
- `1 + 1` es lo que pedimos que muestre. De momento no son datos de una tabla, sino una simple expresión: todavía no tenemos tablas.
- `;` marca el final de la nota, como el punto al final de una frase. Con él, DBeaver entiende dónde acaba una nota y empieza otra [2].

Antes de ejecutarla, intentamos adivinar la respuesta. La costumbre de predecir primero y comprobar después es la mejor manera de aprender: si la respuesta coincide, sabemos que lo hemos entendido; si no, enseguida se ve dónde nos hemos equivocado.

Ponemos el cursor en la línea y pulsamos `⌘↩`. Debajo de la hoja se abre un panel con la respuesta:

![Fig. 11. La primera respuesta: la nota (1), la misma nota encima de la respuesta (2), la respuesta, una tabla con la columna ?column? y el valor 2 (3), formas de mostrarla Grid, Text, Record (4), línea de resumen (5).](../../images/ch01/01-04-11-first-result.png)

La respuesta es 2, claro. Pero más importante que el dos es la forma de la respuesta: **es una tabla**. Una fila (a la izquierda, su número, `1`) y una columna. A cualquier pregunta `SELECT` el servidor responde con una tabla, aunque la respuesta sea un solo número. Es una de las ideas principales de todo el libro: como la respuesta es siempre una tabla, se le pueden volver a hacer preguntas, y así se construyen las consultas complejas.

Miramos la respuesta con más atención.

- **El texto verde encima de la tabla** (2) es la nota a la que corresponde esta respuesta. Es cómodo para comprobar que se ha ejecutado justo lo que queríamos.
- **`?column?`** (3) es el nombre de la columna. No le hemos dicho al servidor cómo llamar al resultado, y PostgreSQL ha puesto un nombre provisional. Los signos de interrogación significan justo eso: «no sé cómo llamarlo».
- **`123`** delante del nombre es un icono de DBeaver: en esta columna hay números.
- **Grid, Text, Record** (4) son tres formas de mostrar la misma respuesta. Ahora está abierta **Grid**, la cuadrícula normal.
- **La línea de resumen** (5), `1 row(s) fetched - 0.004s`, dice que se ha recibido una fila y que el servidor ha respondido en 4 milésimas de segundo; después vienen la fecha y la hora. Conviene leer esta línea después de cada consulta: es la primera en avisar si ha llegado un número de filas distinto del que esperábamos.
- **Value**, a la derecha, repite el valor de la celda seleccionada. Es útil cuando el texto no cabe en la celda.
- El campo **200** debajo de la tabla es cuántas filas recoge DBeaver del servidor de una vez. Ahora no importa, pero cuando haya decenas de miles de filas en una tabla, nos acordaremos de él.

## Le damos nombre a la columna

Pasamos a una línea nueva y escribimos la segunda nota:

```sql
SELECT 1 + 1 AS answer;
```

`AS` significa «como», «con el nombre». Pedimos: «muestra 1 + 1 con el nombre `answer`». Los nombres los escribimos sin tildes ni eñes y sin espacios.

Dejamos el cursor en la segunda línea y volvemos a pulsar `⌘↩`. El valor es el mismo, 2, pero la columna se llama ahora `answer`.

Nos fijamos en dos cosas. La primera: en la hoja ya hay dos notas, pero el servidor ha ejecutado una, la que tenía el cursor. Encima de la respuesta pone en verde `SELECT 1 + 1 AS answer`. La segunda: DBeaver colorea la nota. Las palabras del lenguaje SQL (`SELECT`, `AS`) salen azules, el nombre `answer` sale de otro color, y los números, en blanco. Si una palabra no se ha vuelto azul, lo más probable es que tenga una errata: el color avisa del error antes de ejecutar.

## El servidor habla de sí mismo

La tercera nota:

```sql
SELECT version();
```

Aquí hay algo nuevo: `version()` es una **función**. Una función es una acción ya preparada que el servidor sabe hacer por sí mismo. Los paréntesis detrás del nombre significan «ejecútala». La función `version()` devuelve una línea de texto sobre el servidor [3].

Cursor en la tercera línea, `⌘↩`:

![Fig. 12. Respuesta de version(): la columna con el texto (1), el texto completo en el panel Value (2).](../../images/ch01/01-04-12-version.png)

La columna `version` lleva el icono **`A-Z`**: contiene texto. Ya hemos visto los dos iconos: `123` para números y `A-Z` para texto. El texto es largo y no cabe en la celda, así que aquí está entero:

```text
PostgreSQL 18.7 (Postgres.app) on aarch64-apple-darwin23.6.0, compiled by Apple clang version 15.0.0 (clang-1500.3.9.4), 64-bit
```

Lo leemos por partes:

- **PostgreSQL 18.7** es la versión del servidor: 18 es la versión principal, y 7, el número de corrección dentro de ella.
- **(Postgres\.app)** es quien ha compilado y empaquetado el servidor.
- **on aarch64-apple-darwin23.6.0** dice para qué sistema se ha compilado el servidor. Darwin es el núcleo de macOS.
- **compiled by Apple clang…** dice con qué programa se ha convertido el código fuente en un programa que funciona.
- **64-bit** es la arquitectura del programa.

En Windows y Linux la línea será distinta, pero empezará igual: con el nombre y la versión de PostgreSQL. Esta misma línea ya la vimos en la ventana **Connection test** (fig. 6): DBeaver ha averiguado la versión del servidor de la misma manera.

## Un error a propósito

Los mensajes de error son el principal interlocutor de un programador. Aprendemos a leerlos desde el primer día, mientras los errores son sencillos. Escribimos una nota estropeada, en la que al signo más le falta el segundo número:

```sql
SELECT 1 +;
```

¿Qué hará el servidor: la ejecutará a medias, se quedará callado o dirá algo? Lo adivinamos, y después, `⌘↩`.

![Fig. 13. Error: el icono junto a la línea (1), el mensaje del servidor (2), la nota (3) y el texto que ha recibido el servidor (4), el botón Go to Error (5), la línea, la columna y el carácter en la barra de estado (6).](../../images/ch01/01-04-13-syntax-error.png)

El servidor no ha ejecutado nada y no ha devuelto una tabla, sino un mensaje. Una nota o se ejecuta entera o no se ejecuta en absoluto: «a medias» no existe.

Leemos el mensaje (2) por partes:

- **`SQL Error [42601]`** es el código del error. En PostgreSQL cada error tiene un código de cinco caracteres, y esos códigos siguen el estándar SQL. Los dos primeros caracteres son la clase del error: 42 son los errores en la forma de escribir la nota o en los permisos de acceso. El código 42601 se llama `syntax_error`, error de sintaxis [4].
- **`ERROR: syntax error at end of input`** significa que el servidor ha leído la nota hasta el final y que se ha cortado justo donde esperaba que siguiera.
- **`Position: 11`** es el sitio del error: el número de carácter dentro del texto que ha recibido el servidor.

Qué texto ha recibido el servidor se ve a la derecha (4): `SELECT 1 +`, **sin el punto y coma**. DBeaver quita el punto y coma antes de enviar la nota: lo necesita para dividir la hoja en notas. `SELECT 1 +` tiene diez caracteres contando los espacios, así que el undécimo está justo detrás del signo más. Ahí esperaba el servidor el segundo número.

DBeaver también señala dónde está el error: un triángulo rojo junto a la línea (1) y una línea roja ondulada debajo del final de la línea. El botón **Go to Error** (5) lleva el cursor justo ahí. En la barra de estado (6) pone `4 : 12 : 67`: el cursor está en la línea 4, en la columna 12; es el carácter 67 desde el principio de la hoja.

La nota estropeada ya ha cumplido su función. Borramos esa línea: en la hoja dejamos solo las notas que funcionan.

## Guardamos la hoja

Mientras la hoja no está guardada, su pestaña lleva un punto blanco. Abrimos el menú **File** en la barra superior de la pantalla:

![Fig. 14. Menú File: Save (1) y Save As (2). La captura se hizo después de guardar, por eso Save ya está apagado.](../../images/ch01/01-04-14-file-menu.png)

**Save** (`⌘S`) guarda la hoja. **Save As** guarda una copia con otro nombre en otro sitio. Necesitamos **Save**. Después, el punto blanco de la pestaña se convertirá en una cruz, y la opción **Save** se apagará: ya no hay nada que guardar. Si se abre la ventana **Save as file**, que propone guardar el archivo en otra carpeta, no la necesitamos: pulsamos **Cancel** y miramos si ha desaparecido el punto blanco.

¿Dónde está nuestra hoja? En el panel **Files** abrimos la carpeta **Scripts**:

![Fig. 15. La carpeta Scripts: el archivo Script.sql (1) y su conexión, PostgreSQL@localhost (2).](../../images/ch01/01-04-15-scripts.png)

Es el archivo `Script.sql`. Tiene nuestras tres notas, como texto normal: un archivo así se puede abrir en cualquier editor de texto. En la columna **DataSource** pone `PostgreSQL@localhost`: la hoja recuerda a qué servidor van dirigidas sus notas, y la próxima vez irá directamente a él.

## Trucos de programador

Antes de cada ejecución, adivinamos la respuesta: cuántas filas llegarán, qué columnas, qué números. Lleva un segundo y atrapa los errores mejor que cualquier comprobación.

Después de cada consulta, miramos la línea de resumen `row(s) fetched`. Si esperábamos una fila y han llegado cero o mil, algo va mal, aunque la respuesta parezca correcta.

Los errores se buscan por el código, no por el texto. El texto del mensaje puede cambiar e incluso se traduce a otros idiomas, pero el código sigue siendo el mismo. Por eso la propia documentación de PostgreSQL aconseja a los programas comprobar el código y no el texto [4]. Una búsqueda por `42601 postgresql` encuentra la respuesta antes que una frase del mensaje.

En la barra de herramientas hay un candado. Si ponemos el ratón encima, DBeaver dice: **Make PostgreSQL@localhost read-only**, es decir, convertir la conexión en una conexión de solo lectura. Por una conexión así se puede preguntar, pero no se puede cambiar nada. En el trabajo, con una base de datos importante, es un buen seguro contra un error sin querer.

## Dato curioso

En el Mac donde se han hecho las capturas del libro, la línea de `version()` dice `aarch64`, que es como se designa la arquitectura de los procesadores Apple (M1 y posteriores). Pero este Mac tiene un procesador Intel Core i9, y el sistema se presenta como `x86_64`. El misterio se resuelve fácilmente. El archivo del servidor de Postgres\.app contiene dos programas a la vez, uno para Intel y otro para Apple; el comando `file` muestra «universal binary with 2 architectures». El ordenador arranca el que corresponde a su procesador. Y la línea de `version()` se escribe en el programa una sola vez, al compilarlo, y en ella ha quedado la marca de la máquina en la que se compiló. Conclusión: `version()` muestra de forma fiable la versión de PostgreSQL, pero no conviene analizar su texto para nada más. La documentación de PostgreSQL aconseja expresamente a los programas tomar el número de versión de otro sitio, `server_version_num`, en lugar de analizar esta línea [3].

## Errores posibles

**Test Connection responde que la conexión ha sido rechazada (refused).** DBeaver ha llamado a la puerta 5432 y detrás no había nadie: el servidor no está en marcha. En Mac abrimos Postgres\.app y comprobamos que el servidor está en **Running**; si no, pulsamos **Start**. En Windows abrimos la aplicación **Services**, buscamos el servicio `postgresql-x64-18` y pulsamos **Start**. En Linux arrancamos el servidor en Terminal con la orden `sudo systemctl start postgresql`. Si el servidor está en marcha lo muestra, en Windows y Linux, la orden `pg_isready`: si espera preguntas, responde `accepting connections`. Después, otra vez **Test Connection**.

**En la ventana de Postgres\.app hemos pulsado Don't Allow.** Entonces DBeaver no podrá entrar sin contraseña. Como dice la propia ventana, el permiso se puede cambiar después en la configuración de Postgres\.app.

**El driver no se descarga.** Para **Download** hace falta internet. Nos conectamos a la red y volvemos a pulsar **Test Connection**.

**Se ha ejecutado otra nota.** `⌘↩` ejecuta la nota que tiene el cursor. Ponemos el cursor en la línea correcta y lo comprobamos con el texto verde de encima de la respuesta.

**Al guardar se ha abierto la ventana Save as file.** Esta ventana guarda una copia de la hoja en otro sitio, y no necesitamos ninguna copia. Pulsamos **Cancel**. Si el punto blanco de la pestaña sigue ahí, elegimos en el menú **File → Save**.

## Lo que hemos entendido

Una conexión es la dirección guardada de un servidor: el ordenador (Host), la puerta (Port), la base de datos (Database) y el nombre (Username). DBeaver habla con el servidor a través del driver, un intérprete JDBC que descarga en la primera conexión. En el árbol de la conexión se ve el camino servidor → base de datos → esquema → tablas. Las notas se escriben en una hoja del editor SQL. `⌘↩` ejecuta una nota: la que tiene el cursor. La respuesta a `SELECT` llega siempre en forma de tabla. `AS` da nombre a una columna, y `version()` es una función que habla del servidor. Si una nota está estropeada, el servidor no ejecuta nada y responde con un mensaje que lleva el código, el texto y el sitio del error. La hoja se guarda en la carpeta **Scripts** como un archivo `.sql` normal. Así se conecta cualquier cliente con cualquier servidor PostgreSQL: hacen falta las mismas cuatro cosas, el ordenador, el puerto, la base de datos y el nombre.

## Tres preguntas

**1. ¿Qué cuatro datos necesita DBeaver para encontrar el servidor y entrar?**

:::{dropdown} Respuesta
Host, el ordenador del servidor (en nuestro caso, `localhost`); Port, la puerta (`5432`); Database, la base de datos (`postgres`), y Username, el nombre con el que entramos (`postgres`). En Windows y Linux, al nombre se añade la contraseña.
:::

**2. En la hoja hay tres notas y el cursor está en la segunda. Pulsamos `⌘↩`. ¿Qué se ejecutará y cómo lo comprobamos?**

:::{dropdown} Respuesta
Solo la segunda nota, la que tiene el cursor. Se comprueba con el texto verde de encima de la respuesta: ahí está escrita la nota a la que corresponde la respuesta.
:::

**3. ¿Por qué en la primera respuesta la columna se llamaba `?column?` y cómo se le da un nombre?**

:::{dropdown} Respuesta
No le dimos nombre al resultado, y PostgreSQL puso un nombre provisional. El nombre se lo da la palabra `AS`: `SELECT 1 + 1 AS answer;`.
:::

## Calentamiento

Tres ejercicios sobre lo que ya sabemos y que nos servirá en cada trabajo futuro.

**4. Hemos cerrado la ventana de Postgres\.app. ¿Sigue funcionando el servidor? ¿Podemos hacerle una pregunta ahora?**

:::{dropdown} Respuesta

Sí. La ventana de Postgres\.app es solo un panel de mandos. El servidor funciona en segundo plano mientras no lo paremos con el botón **Stop**.
:::

**5. La ventana de DBeaver ya no tiene el aspecto de siempre: han desaparecido paneles o se han estirado. ¿Cómo la devolvemos a su aspecto inicial?**

:::{dropdown} Respuesta

Con el menú **Window → Reset Perspective**. Un panel concreto que hayamos cerrado se recupera en el mismo menú **Window**, pulsando su nombre.
:::

**6. ¿Por qué el servidor encuentra una fila por sus valores y no por un número, como en Excel?**

:::{dropdown} Respuesta

En una tabla de la base de datos las filas no tienen número, y su orden no significa nada. Una fila se señala por sus valores: en la tabla de llamadas al 112, la fecha, el municipio, la localidad y el tipo de incidencia juntos.
:::

## Fuentes

1. DBeaver, repositorio del proyecto en GitHub (README: DBeaver está escrito en Java y se conecta a las bases de datos mediante JDBC) — https://github.com/dbeaver/dbeaver (consultado el 13.12.2026).
2. DBeaver Documentation, «SQL Execution»: ejecución de la nota bajo el cursor, separador «;» — https://dbeaver.com/docs/dbeaver/SQL-Execution/ ; «Create connection» — https://dbeaver.com/docs/dbeaver/Create-Connection/ (consultado el 13.12.2026).
3. PostgreSQL Documentation, «System Information Functions and Operators»: la función `version()` — https://www.postgresql.org/docs/18/functions-info.html (consultado el 13.12.2026).
4. PostgreSQL Documentation, «Appendix A. PostgreSQL Error Codes»: código 42601 `syntax_error`, clase 42 — https://www.postgresql.org/docs/18/errcodes-appendix.html (consultado el 13.12.2026).
