---
title: "Lección 1.3. La primera base de datos y el orden de trabajo"
---

¿Cómo creamos la base de datos de nuestro proyecto y cómo guardamos cada lección para poder repetirla?

## Dónde nos quedamos

En el ordenador funciona un servidor PostgreSQL con PostGIS. Sabemos hablar con él. En Terminal, detrás del indicador `%`, escribimos `psql -d postgres` y entramos en `psql`: el indicador pasa a ser `postgres=#`. Aquí escribimos SQL, que termina en `;`, y comandos del propio `psql`, que empiezan por `\` y no necesitan `;`. `\q` nos devuelve a Terminal.

Todavía no tenemos una base de datos propia. Hemos entrado en la base de datos `postgres`, que existe en cualquier servidor.

## Qué vamos a hacer

Dos cosas.

La primera: crear la base de datos de nuestro proyecto, `spatial_sql`. En ella vivirán los apoyos, los vanos y los tramos de la línea de 400 kV de Puerto de Pajares, y todo lo que les añadamos.

La segunda: acordar un orden de trabajo que mantendremos durante todo el libro. Cada lección es un archivo con código. Lo escribimos en VS Code, lo guardamos y lo ejecutamos con un solo comando. Dentro de un mes, esos archivos serán nuestro propio manual de referencia, y dentro de un año servirán para montar toda la base de datos de nuevo en otro ordenador.

Primero lo hacemos todo a mano, comando a comando, para ver cada respuesta del servidor. Después borramos la base de datos y la volvemos a montar con un solo archivo.

## Datos de la lección

En esta lección no hay datos: creamos una base de datos vacía.

Las respuestas del servidor de la lección se han obtenido en nuestro Mac (PostgreSQL 18.7, Postgres\.app 2.9.7). Para mostrar cómo es un servidor recién instalado, montamos en el mismo Mac un segundo servidor temporal, todavía vacío, y lo eliminamos después de la lección.

## Paso 1. La carpeta de las lecciones

Durante todo el libro guardaremos los archivos con código en una sola carpeta; dentro, una carpeta por capítulo, y en cada una, un archivo por lección.

```text
spatial-sql-lessons/
└── ch01/
    └── 01_03_first_database.sql
```

El nombre del archivo lo formamos siempre igual: número de capítulo, número de lección, tema de la lección. Letras minúsculas, guion bajo en lugar de espacios, sin tildes ni eñes. Estos nombres se leen igual en cualquier ordenador y se ordenan solos.

Nuestra carpeta la tenemos en `~/projects`. La creamos en Terminal. Los tres comandos se pueden copiar a la vez:

```bash
mkdir -p ~/projects/spatial-sql-lessons/ch01
cd ~/projects/spatial-sql-lessons
pwd
```

Respuesta:

```text
/Users/admin/projects/spatial-sql-lessons
```

- `mkdir -p ~/projects/spatial-sql-lessons/ch01`: crear la carpeta `ch01` junto con todas las carpetas del camino hasta ella, si todavía no existen. `mkdir` es make directory, «crea una carpeta»; `-p`, «crea también las intermedias y no te quejes si ya existen».
- `~`: nuestra carpeta personal. En nuestro Mac es `/Users/admin`; en el tuyo, con tu nombre.
- `cd ~/projects/spatial-sql-lessons`: ir a esta carpeta. `cd` es change directory.
- `pwd`: mostrar en qué carpeta estamos. `pwd` es print working directory.

A partir de esta lección, todos los comandos de ejecución los escribimos estando en la carpeta `spatial-sql-lessons`. Si dudamos de dónde estamos, lo preguntamos:

```bash
pwd
```

En Windows, en PowerShell, los comandos son los mismos:

```powershell
mkdir ~/projects/spatial-sql-lessons/ch01
cd ~/projects/spatial-sql-lessons
pwd
```

## Paso 2. La carpeta en VS Code

Abrimos VS Code y, en él, esta carpeta: menú **File** → **Open Folder…**, elegimos `spatial-sql-lessons`, **Open**. A la izquierda aparece su contenido: de momento, solo la carpeta `ch01`.

Abrimos el Terminal dentro de VS Code: **View** → **Terminal**. Ya está situado en la carpeta `spatial-sql-lessons`. Lo comprobamos en este Terminal:

```bash
pwd
```

Respuesta:

```text
/Users/admin/projects/spatial-sql-lessons
```

Ahora tenemos una sola ventana: arriba estarán los archivos y abajo, el Terminal.

## Paso 3. Qué bases de datos hay ya

Entramos en `psql`. En Terminal:

```bash
psql -d postgres
```

Y en `psql` pedimos la lista de bases de datos:

```sql
\l
```

`\l` es list, «lista de bases de datos». Es un comando de `psql`, sin `;`. En un servidor recién instalado, la respuesta es esta:

```text
                                                  List of databases
   Name    | Owner | Encoding | Locale Provider |   Collate   |    Ctype    | Locale | ICU Rules | Access privileges 
-----------+-------+----------+-----------------+-------------+-------------+--------+-----------+-------------------
 postgres  | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | 
 template0 | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | =c/admin         +
           |       |          |                 |             |             |        |           | admin=CTc/admin
 template1 | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | =c/admin         +
           |       |          |                 |             |             |        |           | admin=CTc/admin
(3 rows)
```

La tabla es ancha, pero ahora nos interesan las dos primeras columnas.

- `Name`: el nombre de la base de datos.
- `Owner`: el propietario, el usuario que la ha creado y puede hacer con ella de todo. En nuestro caso, `admin`.

Hay tres bases de datos que existen en cualquier servidor desde el principio:

- `postgres`: una base de datos para el trabajo de servicio, en la que se puede entrar cuando todavía no hay una propia. Es lo que hemos hecho.
- `template0` y `template1`: plantillas. Cuando creamos una base de datos nueva, el servidor la hace como copia de `template1`. En las plantillas no se guardan datos propios.

Postgres\.app, la primera vez que arranca, crea una base de datos más, con el mismo nombre que el usuario del Mac. Por eso en tu lista puede haber una fila más. En un servidor que lleva tiempo funcionando puede haber muchas bases de datos.

Las demás columnas dicen en qué codificación se guarda el texto (`UTF8`: cualquier alfabeto) y con qué reglas se ordenan las letras. De momento no hay nada que cambiar en ellas.

## Paso 4. Creamos la base de datos

```sql
CREATE DATABASE spatial_sql;
```

- `CREATE`: «crea».
- `DATABASE`: «una base de datos».
- `spatial_sql`: su nombre.
- `;`: fin del comando.

Respuesta:

```text
CREATE DATABASE
```

El servidor responde con el nombre del comando ejecutado: significa que todo ha ido bien. Es un comando de definición de la estructura: cambia la organización del servidor, que ahora tiene una base de datos más.

Sobre el nombre. El servidor pasa los nombres a minúsculas. Si escribimos `CREATE DATABASE Spatial_Test;`, la base de datos se llamará `spatial_test`. Por eso escribimos los nombres directamente en minúsculas, unimos las palabras con guion bajo y no usamos espacios, guiones, tildes ni eñes.

## Paso 5. Lo comprobamos

```sql
\l
```

Respuesta:

```text
                                                   List of databases
    Name     | Owner | Encoding | Locale Provider |   Collate   |    Ctype    | Locale | ICU Rules | Access privileges 
-------------+-------+----------+-----------------+-------------+-------------+--------+-----------+-------------------
 postgres    | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | 
 spatial_sql | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | 
 template0   | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | =c/admin         +
             |       |          |                 |             |             |        |           | admin=CTc/admin
 template1   | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | =c/admin         +
             |       |          |                 |             |             |        |           | admin=CTc/admin
(4 rows)
```

Ahora hay cuatro filas y `spatial_sql` está en su sitio. El propietario es `admin`: la hemos creado nosotros.

## Paso 6. Entramos en la base de datos nueva

Seguimos en `postgres`: se ve en el indicador. Pasamos a la nueva:

```sql
\c spatial_sql
```

En pantalla:

```text
You are now connected to database "spatial_sql" as user "admin".
spatial_sql=#
```

- `\c`: connect, «conectarse». Es un comando de `psql`: cierra la conexión con una base de datos y abre otra, sin salir de `psql`.
- `spatial_sql`: a qué base de datos.

`psql` ha respondido adónde y con qué usuario nos hemos conectado, y el indicador ha cambiado a `spatial_sql=#`. Preguntamos también al servidor:

```sql
SELECT current_database();
```

Respuesta:

```text
 current_database 
------------------
 spatial_sql
(1 row)
```

`current_database()` es una función que devuelve el nombre de la base de datos en la que trabajamos ahora. Los paréntesis están vacíos: no necesita nada.

El indicador y esta respuesta dicen lo mismo con palabras distintas. El indicador lo vemos siempre, así que lo miramos antes de cada comando: todo lo que creemos a partir de ahora irá a la base de datos cuyo nombre aparece en el indicador.

## Paso 7. Borramos la base de datos

Ahora quitamos la base de datos para volver a montarla, esta vez con un archivo. De paso aprendemos a borrar: lo necesitaremos cada vez que haya que montar la base de datos desde cero.

Primero intentamos borrar la base de datos en la que estamos:

```sql
DROP DATABASE spatial_sql;
```

Respuesta:

```text
ERROR:  cannot drop the currently open database
```

El servidor se ha negado: no se puede borrar la base de datos a la que estamos conectados ahora. Es razonable: no se puede serrar la rama en la que uno está sentado. Pasamos a `postgres`:

```sql
\c postgres
```

Respuesta:

```text
You are now connected to database "postgres" as user "admin".
```

El indicador vuelve a ser `postgres=#`. Borramos:

```sql
DROP DATABASE spatial_sql;
```

Respuesta:

```text
DROP DATABASE
```

- `DROP`: «borra».
- `DATABASE spatial_sql`: qué base de datos.

`DROP DATABASE` borra la base de datos entera, con todas sus tablas y datos, al momento y sin preguntar «¿está seguro?». El servidor no tiene papelera. Por eso, antes de `DROP`, comprobamos siempre en qué base de datos estamos y qué borramos. Ahora no hay peligro: la base de datos está vacía, y dentro de un minuto la volveremos a montar.

Salimos de `psql`:

```sql
\q
```

## Paso 8. El mismo camino, con un archivo

En VS Code, en la carpeta `ch01`, creamos un archivo nuevo: botón derecho sobre `ch01` → **New File…**, con el nombre `01_03_first_database.sql`. La terminación `.sql` le dice a VS Code que es código SQL, y colorea las palabras.

Escribimos en el archivo:

```sql
-- Lesson 1.3. Our first database

-- Stop at the first error
\set ON_ERROR_STOP on

-- Databases on the server before we start
\l

-- Create the database of our project
CREATE DATABASE spatial_sql;

-- The new database is in the list
\l

-- Move into the new database and ask the server where we are
\c spatial_sql
SELECT current_database();
```

Vemos lo nuevo.

- `--`: comentario; el servidor se salta todo lo que va desde `--` hasta el final de la línea. Los comentarios los escribimos para nosotros y para un compañero: qué hace el comando siguiente y para qué. Según las normas del libro, en inglés, como el propio código.
- `\set ON_ERROR_STOP on`: un comando de `psql`: «si algún comando del archivo termina con un error, no sigas». Sin él, `psql` imprimiría el error y seguiría ejecutando las líneas siguientes como si nada. En un archivo donde cada comando se apoya en el anterior, eso es peligroso.
- Lo demás ya lo hemos escrito a mano en los pasos 3 a 6, en el mismo orden.

Guardamos: Cmd + S en Mac, Ctrl + S en Windows y Linux. El punto blanco junto al nombre del archivo en la pestaña desaparece.

Importante: guardar el archivo no es ejecutarlo. Mientras el archivo está en el disco, el servidor no sabe nada de él. Ejecutarlo es un paso aparte.

## Paso 9. Ejecutamos el archivo

En el Terminal de la parte de abajo de VS Code, estando en la carpeta `spatial-sql-lessons`:

```bash
psql -d postgres -f ch01/01_03_first_database.sql
```

- `psql -d postgres`: conectarse a la base de datos `postgres`, como antes. Empezamos desde ella porque `spatial_sql` todavía no existe.
- `-f ch01/01_03_first_database.sql`: no esperar comandos del teclado, sino ejecutar todos los comandos de este archivo por orden y salir. `-f` es file. La ruta del archivo se cuenta desde la carpeta en la que estamos.

En Windows:

```powershell
psql -U postgres -d postgres -f ch01/01_03_first_database.sql
```

En Linux:

```bash
sudo -u postgres psql -d postgres -f ch01/01_03_first_database.sql
```

Respuesta en Mac:

```text
                                                  List of databases
   Name    | Owner | Encoding | Locale Provider |   Collate   |    Ctype    | Locale | ICU Rules | Access privileges 
-----------+-------+----------+-----------------+-------------+-------------+--------+-----------+-------------------
 postgres  | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | 
 template0 | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | =c/admin         +
           |       |          |                 |             |             |        |           | admin=CTc/admin
 template1 | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | =c/admin         +
           |       |          |                 |             |             |        |           | admin=CTc/admin
(3 rows)

CREATE DATABASE
                                                   List of databases
    Name     | Owner | Encoding | Locale Provider |   Collate   |    Ctype    | Locale | ICU Rules | Access privileges 
-------------+-------+----------+-----------------+-------------+-------------+--------+-----------+-------------------
 postgres    | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | 
 spatial_sql | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | 
 template0   | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | =c/admin         +
             |       |          |                 |             |             |        |           | admin=CTc/admin
 template1   | admin | UTF8     | libc            | en_US.UTF-8 | en_US.UTF-8 |        |           | =c/admin         +
             |       |          |                 |             |             |        |           | admin=CTc/admin
(4 rows)

You are now connected to database "spatial_sql" as user "admin".
 current_database 
------------------
 spatial_sql
(1 row)

```

Son exactamente las respuestas que obtuvimos a mano en los pasos 3 a 6, solo que seguidas. Después del último comando, `psql` se ha cerrado solo, y estamos otra vez en Terminal, en `%`.

## Paso 10. Lo ejecutamos por segunda vez

¿Qué pasa si ejecutamos el mismo archivo otra vez?

```bash
psql -d postgres -f ch01/01_03_first_database.sql
```

El primer `\l` imprimirá la lista con `spatial_sql`, y después:

```text
psql:ch01/01_03_first_database.sql:10: ERROR:  database "spatial_sql" already exists
```

Leemos este mensaje por partes.

- `psql:ch01/01_03_first_database.sql:10:`: en qué archivo y en qué línea. `psql` cuenta todas las líneas del archivo, incluidas las vacías y los comentarios, igual que VS Code las numera a la izquierda. La línea 10 es `CREATE DATABASE spatial_sql;`.
- `ERROR:  database "spatial_sql" already exists`: ya existe una base de datos con ese nombre, y no se puede crear otra con el mismo nombre.

Gracias a `ON_ERROR_STOP`, `psql` se ha detenido después del error: el segundo `\l`, `\c` y `SELECT` no se han ejecutado. No se ha estropeado nada: la base de datos creada la primera vez sigue en su sitio.

Así debe ser: este archivo crea la base de datos una sola vez. Si hay que montarla de nuevo, primero la borramos desde la base de datos `postgres`. En Terminal entramos en `psql`:

```bash
psql -d postgres
```

En `psql` borramos la base de datos y salimos:

```sql
DROP DATABASE spatial_sql;
\q
```

Después volvemos a ejecutar el archivo en Terminal:

```bash
psql -d postgres -f ch01/01_03_first_database.sql
```

## Cómo trabajamos en cada lección

A partir de esta lección, todas las lecciones siguen el mismo camino.

1. En la carpeta del capítulo, un archivo nuevo `NN_MM_tema.sql`.
2. Escribimos en él los comandos de la lección por orden y, encima de cada uno, un comentario `--`: qué hace.
3. Guardamos: Cmd + S.
4. En Terminal, estando en `spatial-sql-lessons`, ejecutamos: `psql -d … -f chNN/NN_MM_….sql`.
5. Comparamos cada respuesta del servidor con la lección. Si no coincide, buscamos la causa antes de seguir.
6. Las pruebas cortas, comando a comando en `psql`, a mano. Todo lo que debe quedarse, en el archivo.

## Dato curioso

¿Por qué hay dos plantillas? `template1` es la que el servidor copia para cada base de datos nueva. Si ponemos algo en ella, por ejemplo activamos una extensión, aparecerá en todas las bases de datos creadas después. `template0` es el modelo de reserva, limpio: no se modifica nunca, y a partir de él se puede crear una base de datos totalmente vacía aunque alguien haya estropeado `template1`. La documentación de PostgreSQL lo aconseja así: no cambiar nada en `template0`.

## Trucos de programador

- **Un archivo, una lección, un resultado.** Si una lección se puede volver a montar ejecutando un archivo, un error a mitad de la lección deja de dar miedo: borramos, corregimos el archivo y lo ejecutamos de nuevo.
- **`\set ON_ERROR_STOP on` al principio de cada archivo.** Sin él, un error en la tercera línea no detendrá la décima, y habrá que desenredar un lío de consecuencias.
- **El número de línea en el error.** `psql` escribe `archivo:línea:` delante de cada error de un archivo. En VS Code los números de línea están a la izquierda del texto: buscamos el que toca y miramos esa línea y la de encima.
- **`;` en el archivo, detrás de cada comando SQL.** Si se nos olvida, el servidor pegará ese comando con el siguiente.
- **Primero miramos el indicador, después escribimos `DROP`.**

## Términos nuevos

| En español | English | Qué es |
|---|---|---|
| carpeta personal | home folder | la carpeta del usuario; en Terminal su nombre corto es `~` |
| carpeta de trabajo | working directory | la carpeta en la que estamos ahora en Terminal; la muestra `pwd` |
| ruta | path | la dirección de un archivo o de una carpeta: `ch01/01_03_first_database.sql` |
| propietario de la base de datos | owner | el usuario que ha creado la base de datos y puede hacer con ella de todo |
| plantilla | template | la base de datos que el servidor copia para crear una nueva; `template1` y `template0` |
| comentario | comment | texto para personas; en SQL empieza por `--` |
| archivo SQL | SQL file, script | un archivo con comandos SQL y de `psql` que se ejecutan por orden |

## Errores posibles

Todos los casos se han obtenido en nuestro Mac.

**La base de datos ya existe.** Hemos ejecutado el archivo de la lección por segunda vez. Respuesta:

```text
psql:ch01/01_03_first_database.sql:10: ERROR:  database "spatial_sql" already exists
```

El archivo ya se había ejecutado y la base de datos está creada. Si hay que montarla de nuevo, la borramos desde la base de datos `postgres` y volvemos a ejecutar el archivo, como en el paso 10.

**Borramos la base de datos en la que estamos.** Hemos escrito `DROP DATABASE spatial_sql;` estando conectados a la propia `spatial_sql`. Respuesta:

```text
ERROR:  cannot drop the currently open database
```

Primero pasamos a otra base de datos:

```sql
\c postgres
```

Después borramos:

```sql
DROP DATABASE spatial_sql;
```

**Errata en el nombre de la base de datos.** Hemos escrito en `psql`:

```sql
\c spatial_sq
```

Respuesta:

```text
\connect: connection to server on socket "/tmp/.s.PGSQL.5432" failed: FATAL:  database "spatial_sq" does not exist
```

`\connect` es el nombre completo del comando `\c`. El servidor ha respondido que esa base de datos no existe. Nos hemos quedado en la base de datos donde estábamos. Miramos cómo se llama de verdad la base de datos:

```sql
\l
```

**No se encuentra el archivo.** Lo hemos ejecutado desde otra carpeta:

```bash
psql -d postgres -f ch01/01_03_first_database.sql
```

Respuesta:

```text
psql: error: ch01/01_03_first_database.sql: No such file or directory
```

La ruta `ch01/…` se cuenta desde la carpeta en la que estamos. Comprobamos dónde estamos:

```bash
pwd
```

Vamos a la carpeta de las lecciones y lo ejecutamos de nuevo:

```bash
cd ~/projects/spatial-sql-lessons
psql -d postgres -f ch01/01_03_first_database.sql
```

**Se nos ha olvidado `;` entre dos comandos.** Si en un archivo escribimos

```sql
SELECT 1
SELECT 2;
```

y lo ejecutamos (el nuestro se llamaba `ch01/two_queries.sql`), el servidor recibirá un solo comando, `SELECT 1 SELECT 2`, y responderá:

```text
psql:ch01/two_queries.sql:2: ERROR:  syntax error at or near "2"
LINE 2: SELECT 2;
               ^
```

El error aparece en la segunda línea, pero la causa está al final de la primera: ahí falta `;`. Conviene recordar esta regla: la causa la buscamos en la línea de encima de la que señala la flecha `^`.

**Hemos cambiado el archivo y la respuesta es la misma.** El archivo no está guardado: en la pestaña, junto al nombre, hay un punto blanco. Guardamos (Cmd + S) y lo ejecutamos de nuevo. El servidor ejecuta lo que está en el disco, no lo que se ve en la ventana.

## Lo que ya sabemos hacer

- Crear la base de datos del proyecto y borrarla: `CREATE DATABASE`, `DROP DATABASE`, recordando que el borrado no se puede deshacer.
- Ver la lista de bases de datos (`\l`) y pasar de una a otra (`\c`) sin salir de `psql`.
- Escribir una lección en un archivo `.sql` y ejecutarla con un solo comando, `psql -f`.
- Leer un error de un archivo: `archivo:línea:` y el texto.

En el servidor está la base de datos `spatial_sql`, vacía. La crea el archivo `ch01/01_03_first_database.sql`. En ella vivirá todo lo demás: los apoyos, los vanos, los tramos y, al final, la ficha de cada vano.

## Con tus datos

Para tu proyecto hace falta tu propia base de datos. Haz con él lo mismo:

- el nombre de la base de datos, breve, sobre el proyecto, en minúsculas y con guion bajo: `wells_survey`, `forest_plots`;
- la carpeta para los archivos: `my-project-lessons/ch01/` o como te resulte cómodo, pero con la misma regla: un capítulo, una carpeta; una lección, un archivo;
- el archivo `01_03_create_database.sql`: el mismo que en el paso 8, pero con el nombre de tu base de datos.

Comprobación: después de ejecutar el archivo, `\l` muestra tu base de datos, y la última respuesta es `current_database` con su nombre.

## Tres preguntas para pensar

**1. ¿Por qué ejecutamos el archivo de la lección conectándonos a la base de datos `postgres` y no a `spatial_sql`?**

:::{dropdown} Respuesta
Porque es este archivo el que crea `spatial_sql`. Mientras no se ejecuta, esa base de datos no existe y no podemos conectarnos a ella. En cambio, `postgres` existe siempre en cualquier servidor. Desde ella creamos la base de datos nueva y después pasamos a ella con el comando `\c`.
:::

**2. ¿Qué cambiaría si quitáramos del archivo la línea `\set ON_ERROR_STOP on` y lo ejecutáramos por segunda vez?**

:::{dropdown} Respuesta
`CREATE DATABASE` terminaría igualmente con el error «la base de datos ya existe», pero `psql` no se detendría: ejecutaría el segundo `\l`, pasaría a `spatial_sql` y respondería al `SELECT`. Al final veríamos una respuesta normal y podríamos no darnos cuenta del error de más arriba. Con `ON_ERROR_STOP`, el error es lo último que vemos, y es difícil pasarlo por alto.
:::

**3. Has corregido el archivo en VS Code y lo has ejecutado, pero la respuesta del servidor no ha cambiado. ¿Qué puede pasar?**

:::{dropdown} Respuesta
Lo más probable es que el archivo no esté guardado: `psql` lee el archivo del disco, no de la ventana de VS Code. Guardamos con Cmd + S y lo ejecutamos de nuevo. La segunda causa posible es que hayamos ejecutado otro archivo o desde otra carpeta; eso se comprueba con `pwd` y con la ruta del comando.
:::

## Tres ejercicios

**1. Escribe el archivo `ch01/01_03_exercise.sql`, que crea la base de datos `lesson_test`, se conecta a ella, comprueba el nombre de la base de datos, vuelve a `postgres`, borra `lesson_test` y muestra la lista de bases de datos. Ejecútalo dos veces seguidas. ¿Por qué la segunda ejecución no termina con un error, a diferencia del archivo de la lección?**

:::{dropdown} Respuesta

```sql
-- Lesson 1.3, exercise 1: create a test database, check it, remove it
\set ON_ERROR_STOP on
CREATE DATABASE lesson_test;
\c lesson_test
SELECT current_database();
\c postgres
DROP DATABASE lesson_test;
\l
```

Lo ejecutamos en Terminal:

```bash
psql -d postgres -f ch01/01_03_exercise.sql
```

Respuesta:

```text
CREATE DATABASE
You are now connected to database "lesson_test" as user "admin".
 current_database 
------------------
 lesson_test
(1 row)

You are now connected to database "postgres" as user "admin".
DROP DATABASE
```

Después, `\l` muestra la lista sin `lesson_test`. La segunda ejecución es igual: el archivo recoge por sí mismo lo que ha creado, así que al empezar la siguiente ejecución la base de datos `lesson_test` ya no existe.
:::

**2. ¿Cómo se averigua la versión de PostgreSQL de dos maneras, desde Terminal y desde `psql`? ¿En qué se diferencia el sentido de estas dos respuestas?**

:::{dropdown} Respuesta
En Terminal:

```bash
psql --version
```

Es la versión del cliente, el programa `psql`. En `psql`:

```sql
SELECT version();
```

Es la versión del servidor: la consulta la ejecuta el servidor. En nuestro Mac las dos son 18.7, pero el cliente y el servidor son programas distintos y sus versiones pueden no coincidir.
:::

**3. Ahora tenemos la base de datos `spatial_sql`. ¿Qué niveles de la dirección «servidor → base de datos → esquema → tabla → fila y columna» existen ya en ella y cuáles todavía no?**

:::{dropdown} Respuesta
Existen el servidor (nuestro ordenador, puerto 5432), la base de datos `spatial_sql` y el esquema `public`, que aparece solo en cada base de datos nueva. Tablas, y por tanto filas y columnas, todavía no hay. La primera tabla, `towers`, la crearemos cuando describamos los apoyos.
:::

## Fuentes

1. PostgreSQL 18 Documentation, «CREATE DATABASE»: https://www.postgresql.org/docs/18/sql-createdatabase.html
2. PostgreSQL 18 Documentation, «DROP DATABASE»: https://www.postgresql.org/docs/18/sql-dropdatabase.html
3. PostgreSQL 18 Documentation, «Template Databases»: https://www.postgresql.org/docs/18/manage-ag-templatedbs.html
4. PostgreSQL 18 Documentation, «psql» (`\l`, `\c`, `\set`, `ON_ERROR_STOP`, `-f`): https://www.postgresql.org/docs/18/app-psql.html
5. Postgres\.app, «Installing and Uninstalling»: https://postgresapp.com/documentation/install.html
6. PostgreSQL 18 Documentation, «Identifiers and Key Words» (los nombres se pasan a minúsculas): https://www.postgresql.org/docs/18/sql-syntax-lexical.html

Páginas comprobadas el 02.12.2026. Las respuestas del servidor se han obtenido con PostgreSQL 18.7 (Postgres\.app 2.9.7), macOS 26.7.1.
