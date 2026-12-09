---
title: "Lección 1.2. El puesto de trabajo"
---

¿Qué instalamos en el ordenador para trabajar con una base de datos como se trabaja en una empresa?

En la lección anterior vimos cómo está organizada una base de datos: los datos los guarda el servidor, y nosotros le hacemos preguntas a través de un programa cliente. Hoy montamos todo eso en nuestro ordenador. La lección es práctica: instalamos los programas, los configuramos y ejecutamos los primeros comandos. Cada paso está detallado: dónde pulsar, qué se abre y qué debe salir.

Al final de la lección tendremos cuatro cosas:

1. **Un servidor PostgreSQL con la extensión PostGIS.** Guarda los datos y responde a las preguntas. PostGIS le enseña a entender puntos, líneas y polígonos.
2. **DBeaver**, el programa en el que escribimos los comandos SQL y vemos las respuestas del servidor.
3. **La base de datos del proyecto, `pajares`**, con PostGIS activado. En ella irán todos nuestros datos en las lecciones siguientes.
4. **Una carpeta de trabajo con el primer archivo `.sql`**: un registro de comandos que se puede volver a ejecutar en cualquier momento.

La lección va en cinco etapas. Cada una termina con una comprobación: si en la pantalla aparece lo mismo que en la comprobación, la etapa está hecha y podemos seguir.

| Etapa | Qué hacemos | Para qué |
|---|---|---|
| 1 | instalamos el servidor PostgreSQL con PostGIS | sin servidor no hay base de datos |
| 2 | instalamos y configuramos DBeaver | a través de él hablamos con el servidor |
| 3 | conectamos DBeaver con el servidor | el cliente tiene que saber dónde está el servidor y quién pregunta |
| 4 | creamos la base de datos `pajares` | el proyecto tiene su propia base de datos |
| 5 | escribimos el archivo receta y activamos PostGIS | todo lo que construye la base de datos tiene que quedar escrito |

## La idea principal: dos programas y la conversación entre ellos

Antes de instalar nada, dibujamos el cuadro que vamos a montar durante toda la lección. Sin él, DBeaver parece una caja negra: ventanas, botones, y no se entiende qué pasa.

Empezamos por lo más importante. Una base de datos no es un archivo que abrimos, como un CSV o una hoja de Excel. Una base de datos es un **programa servidor**. Está siempre en marcha en segundo plano, guarda ella misma los datos en su carpeta y espera preguntas. A sus datos no puede acercarse nadie directamente, tampoco nosotros. Con el servidor solo se puede **hablar**: enviarle un comando en SQL y recibir la respuesta. El programa con el que hablamos se llama **cliente**.

![Fig. 1. El puesto de trabajo: los clientes a la izquierda, el servidor con las bases de datos a la derecha y el archivo receta abajo.](../../images/ch01/01-02-a-workplace.svg)

En nuestro ordenador vivirán tres cosas distintas, cada una en su sitio:

1. **El servidor PostgreSQL** con sus bases de datos. Lo enciende y lo apaga Postgres\.app (en Windows y Linux, un servicio del sistema). Los datos están en la carpeta del servidor; en Mac es `~/Library/Application Support/Postgres/var-18`. A esa carpeta no vamos nunca: allí solo manda el servidor.
2. **El cliente DBeaver**, la ventana en la que escribimos los comandos y vemos las respuestas. Sus conexiones DBeaver las guarda en su propia configuración.
3. **El archivo `.sql`** de nuestra carpeta de trabajo: texto normal, un registro de comandos. Por sí solo no hace nada mientras no enviemos sus comandos al servidor.

De aquí se deduce enseguida algo que conviene entender desde el primer día. Si cerramos DBeaver, el servidor sigue funcionando y las bases de datos están intactas. Si borramos el archivo `.sql`, la base de datos no cambia: no sabe nada del archivo. Si paramos el servidor, DBeaver se abrirá, pero cualquier pregunta se quedará sin respuesta.

**¿Y Postgres\.app es un cliente?** No. Postgres\.app es el interruptor y el cuadro de mandos del servidor: los botones Start y Stop y la lista de bases de datos. Si hacemos doble clic en una base de datos en su ventana, se abre Terminal con el programa `psql`, y eso sí es un cliente, solo que de texto: los comandos se escriben en una línea y las respuestas llegan como texto. «Directamente» con el servidor no habla nadie. DBeaver, `psql`, QGIS, un script en Python: todos son clientes que, de distintas maneras, pasan al servidor los mismos comandos SQL.

**Comparémoslo con lo que conocemos de Python.** En VS Code escribimos un archivo `.py`, y lo ejecuta Python. VS Code es el editor; Python, el que ejecuta. Aquí la separación es la misma: DBeaver es el editor donde escribimos el `.sql` y miramos las respuestas, y PostgreSQL es el que ejecuta. Hay una sola diferencia, pero es la principal. Un programa en Python se ejecuta y termina, y sus datos están en archivos que abrimos nosotros mismos. El servidor no termina: está siempre en marcha y guarda los datos consigo, y nosotros solo le enviamos comandos.

**¿Para qué DBeaver, si existe `psql`?** `psql` va bien para automatizar: con él se ejecutan scripts ya hechos, y al final de la parte II lo necesitaremos. Pero para aprender y trabajar cada día es más cómodo DBeaver. Muestra la organización de la base de datos como un árbol (bases de datos, esquemas, tablas, columnas), presenta las respuestas en tablas ordenadas, guarda nuestros archivos y sabe trabajar con decenas de servidores distintos, igual en Mac, Windows y Linux. Por eso estos programas están en los puestos de trabajo de las empresas.

El camino de cada comando ya lo conocemos: el cliente envía el texto al servidor, el servidor lo ejecuta en la base de datos de la conexión y devuelve la respuesta. En DBeaver ese camino es así. DBeaver toma el comando en el que está el cursor. A través del driver, un pequeño programa traductor, envía su texto al servidor, a la dirección de la conexión: `localhost`, puerto `5432`. El servidor ejecuta el comando en la base de datos a la que está conectada la conexión y devuelve la respuesta: una tabla, si hemos preguntado, o un informe, si hemos cambiado algo. DBeaver dibuja la respuesta en la parte de abajo de la ventana. Cada vez que pulsamos las teclas, ponemos en marcha ese camino.

Toda la lección consiste en montar ese cuadro por partes. La etapa 1 instala el servidor. La 2, el cliente. La 3 traza la línea entre ellos: la conexión. La 4 crea dentro del servidor nuestra base de datos. La 5 escribe el archivo receta y activa PostGIS dentro de la base de datos. Después de cada etapa conviene volver a la figura 1 y buscar en ella lo que acabamos de hacer.

Casi todas las capturas de pantalla de la lección están hechas en Mac; unas pocas, en un ordenador de pruebas con Linux, donde las ventanas son casi iguales. En Mac conviene recordar tres cosas: los menús File, Edit, SQL Editor y los demás no están en la ventana del programa, sino en la barra superior de la pantalla; el botón derecho del ratón es un clic con dos dedos en el trackpad o un clic con la tecla Control pulsada; donde en Windows y Linux se pulsa Ctrl, en Mac a menudo se pulsa ⌘ (Command).

## Etapa 1. El servidor PostgreSQL con PostGIS

PostgreSQL es un programa servidor. No tiene ventana: funciona en segundo plano, guarda los datos y espera preguntas. PostGIS es una extensión, un conjunto de tipos y funciones para la geometría. Una extensión se activa en dos pasos. Primero, sus archivos se instalan en el ordenador junto con el servidor: es lo que hacemos ahora. Después, con un comando SQL, se activa en la base de datos que la necesita: eso será en la etapa 5.

La versión es PostgreSQL 18 con PostGIS 3.6: todas las respuestas del servidor del libro se han obtenido con ella.

### En Mac: Postgres\.app

Postgres\.app es una aplicación normal que ya trae el servidor y PostGIS.

1. Abrimos la página https://postgresapp.com/downloads.html.
2. Descargamos **Postgres\.app with PostgreSQL 18** (el archivo `Postgres-2.9.7-18.dmg`, 123 MB). La primera línea de la página es la versión 19; esa no la cogemos.
3. Abrimos el archivo descargado y arrastramos el icono de Postgres\.app a la carpeta Applications.
4. Abrimos Postgres\.app desde la carpeta Applications y pulsamos **Initialize**. El servidor creará sus archivos y se pondrá en marcha.

5. Comprobamos: en la ventana de Postgres\.app pone **Running** con una marca verde. Si el servidor está parado, pulsamos **Start**.

![Fig. 2. Postgres\.app: el servidor funciona, Running (1); los botones Stop y Start (2).](../../images/ch01/01-02-00-postgres-app.png)

En Mac no hace falta contraseña: Postgres\.app deja entrar sin contraseña a los programas del mismo ordenador. Pero cuando un programa nuevo se conecta por primera vez, pide permiso; lo veremos en la etapa 3.

### En Windows: el instalador de EDB

1. Abrimos https://www.enterprisedb.com/downloads/postgres-postgresql-downloads y descargamos la versión 18 para Windows x86-64.
2. Ejecutamos el instalador. En la ventana **Select Components** lo dejamos todo como está.
3. En la ventana **Password** inventamos una contraseña para el usuario `postgres` y **la apuntamos**: la necesitaremos en la etapa 3.
4. El puerto lo dejamos en `5432`, y el idioma (locale), por defecto.
5. En la última ventana dejamos marcada la casilla para abrir Stack Builder y pulsamos **Finish**.
6. En Stack Builder elegimos en la lista nuestro servidor PostgreSQL 18, abrimos el apartado **Spatial Extensions**, marcamos PostGIS para PostgreSQL 18 y seguimos la instalación hasta el final.

### En Linux (Ubuntu, Debian)

Añadimos el repositorio oficial de PostgreSQL.

En Terminal:

```bash
sudo apt install -y postgresql-common
sudo /usr/share/postgresql-common/pgdg/apt.postgresql.org.sh
```

Instalamos el servidor y PostGIS:

```bash
sudo apt install -y postgresql-18 postgresql-18-postgis-3
```

Ponemos una contraseña al usuario `postgres` (el comando la pedirá dos veces; la apuntamos):

```bash
sudo -u postgres psql -c '\password postgres'
```

El PostGIS de este repositorio puede ser más nuevo que la 3.6. Para nuestras lecciones no importa.

**Comprobación de la etapa 1.** El servidor está instalado y en marcha: en Mac, Postgres\.app dice Running; en Windows y Linux, el servidor funciona solo, como un servicio. Nos aseguraremos del todo en la etapa 3, cuando el servidor responda a DBeaver.

## Etapa 2. DBeaver: instalación y primera configuración

DBeaver es un cliente para bases de datos. En él escribiremos los comandos SQL, los ejecutaremos y miraremos las respuestas del servidor. Es gratuito, igual en Mac, Windows y Linux, y sabe trabajar con decenas de servidores distintos.

Quien haya trabajado con VS Code reconocerá muchas cosas: a la izquierda, un panel con una lista; en el centro, pestañas con texto; abajo, un panel con los resultados. Solo que en VS Code a la izquierda están los archivos, y en DBeaver, las conexiones con las bases de datos.

### Instalación

1. Abrimos https://dbeaver.io/download/ y descargamos **DBeaver Community** (versión 26.3.0).
2. Para Mac hay dos archivos: para Apple Silicon y para Intel. Cuál hace falta se ve en el menú Apple → About This Mac, en la línea Chip o Processor. En Windows cogemos el instalador (EXE); en Linux, el paquete DEB o RPM.
3. Lo instalamos como cualquier programa (en Mac, arrastramos DBeaver a la carpeta Applications) y lo abrimos.

### El asistente del primer arranque

La primera vez se abrirá el asistente **Configure DBeaver**: unas cuantas páginas con el botón **Next** abajo.

1. **Language**: dejamos English; así los nombres de los botones coincidirán con el libro. Next.
2. **Appearance**: el tema, a nuestro gusto; lo demás no lo tocamos. Next.
3. **Features**: desmarcamos las tres casillas: no necesitamos funciones adicionales. Next.

![Fig. 3. La página Features: desmarcamos las tres casillas (1) y pulsamos Next (2).](../../images/ch01/01-02-01-wizard-features.png)

4. **Data collection**: si enviamos estadísticas o no, lo decidimos nosotros. Next.
5. **Final steps**: desmarcamos las dos casillas: la base de datos de prácticas «sample database» no nos hace falta, porque tendremos la nuestra, y «Tip of the day» distrae. Pulsamos **Apply**.

![Fig. 4. Final steps: desmarcamos las dos casillas (1) y pulsamos Apply (2).](../../images/ch01/01-02-02-wizard-final.png)

Se abrirá la ventana principal de DBeaver. Si a la derecha aparece otro panel más, se puede cerrar con la cruz de su pestaña.

### Cómo es la ventana

Ahora la ventana está casi vacía. Así es cuando el trabajo está en marcha; en la fig. 5, el final de esta lección:

![Fig. 5. La ventana de DBeaver durante el trabajo.](../../images/ch01/01-02-03-window-map.png)

1. **Connections**: la lista de conexiones con los servidores. Es como el panel de archivos de VS Code, solo que aquí son conexiones.
2. **Editor SQL**: la pestaña en la que escribimos los comandos. Encima del texto está el nombre de la pestaña: entre ángulos, `<pajares>`, la conexión por la que irán los comandos, y después el nombre del archivo.
3. **Botones de ejecución**: el triángulo naranja ejecuta un comando; el botón con una hoja de papel (el tercero desde arriba), el archivo entero.
4. **Resultados**: aquí llega la respuesta del servidor: una tabla (Results) o un informe de ejecución (Statistics).
5. **Output**: los mensajes del servidor que no son una respuesta en forma de tabla.
6. **Conexión y esquema activos**: adónde irán ahora los comandos.

### Dos ajustes antes del primer comando

Los dos se hacen en la misma ventana. Para qué sirven: el primero hará que el código en pantalla sea igual que en el libro; el segundo quitará las sugerencias emergentes que estorban al escribir.

1. Abrimos la configuración: en Mac, el menú **DBeaver → Settings**; en Windows y Linux, el menú **Window → Preferences**.
2. En el campo de búsqueda de arriba a la izquierda escribimos `Formatting` y elegimos **SQL Editor → Formatting**.
3. En la línea **Keyword case** elegimos **Upper**. Ahora DBeaver escribe solo las palabras SQL en mayúsculas: tecleamos `select` y obtenemos `SELECT`. Al servidor le da igual, pero a nosotros nos resulta más cómodo: las palabras SQL se ven enseguida.
4. Pulsamos **Apply** (la ventana no la cerramos).

![Fig. 6. La búsqueda (1), el apartado Formatting (2), Keyword case: Upper (3), Apply (4).](../../images/ch01/01-02-04-pref-keyword.png)

5. En el campo de búsqueda escribimos `Completion` y elegimos **SQL Editor → Code Completion**.
6. Desmarcamos la casilla **Enable auto activation**. Sin ella, DBeaver no abre solo la lista de sugerencias mientras escribimos ni mete en el texto nada que sobre. Cuando nos haga falta una sugerencia, se puede pedir a mano: Ctrl+Space.
7. Pulsamos **Apply and Close**.

![Fig. 7. Desmarcamos Enable auto activation (1) y pulsamos Apply and Close (2).](../../images/ch01/01-02-05-pref-completion.png)

**Comprobación de la etapa 2.** DBeaver está abierto, y el panel Connections de la izquierda está vacío.

## Etapa 3. La conexión con el servidor

Una conexión es una anotación en DBeaver sobre cómo encontrar el servidor. Tiene cuatro cosas: en qué ordenador está el servidor (host), a qué «puerta» llamar (port), quién pregunta (user) y con qué base de datos trabajamos (database). Todavía no tenemos bases de datos propias, así que nos conectamos a la base de datos `postgres`: existe en cualquier servidor precisamente para los primeros pasos.

1. Arriba a la izquierda, en la barra de herramientas, pulsamos el botón con un enchufe y un signo más: **New Database Connection**.

![Fig. 8. El botón New Database Connection.](../../images/ch01/01-02-06-new-connection.png)

2. Se abrirá la ventana **Select your database**. Hacemos clic en **PostgreSQL** (el elefante azul) y pulsamos **Next**.

![Fig. 9. Elegimos PostgreSQL (1) y pulsamos Next (2).](../../images/ch01/01-02-07-select-postgresql.png)

3. DBeaver preguntará qué driver usar. Dejamos el primero, que ya está seleccionado, **PostgreSQL standard driver**, y pulsamos **Next**.
4. Se abrirá la pestaña **Main**. Comprobamos los campos: DBeaver ya los ha rellenado solo.
   - **Host:** `localhost`, «este ordenador»; **Port:** `5432`; **Database:** `postgres`.
   - **Username:** `postgres`, el usuario principal del servidor.
   - **Password:** en Mac lo dejamos vacío. En Windows escribimos la contraseña del instalador; en Linux, la que pusimos con el comando `\password`. La casilla **Save password** no la desmarcamos.
5. Pulsamos **Test Connection**, abajo a la izquierda.

![Fig. 10. Host, Port y Database (1), Username y Password (2), Test Connection (3).](../../images/ch01/01-02-08-main-tab.png)

6. La primera vez, DBeaver dirá que necesita los archivos del driver (**Download driver files**). Pulsamos **Download**. El driver es un pequeño programa traductor con el que DBeaver habla precisamente con PostgreSQL. Se descarga una sola vez.

![Fig. 11. Descargamos el driver: Download.](../../images/ch01/01-02-09-download-driver.png)

7. En Mac, en ese momento Postgres\.app preguntará si DBeaver puede conectarse sin contraseña. Pulsamos **OK**: este permiso se da una sola vez.

![Fig. 12. Postgres\.app pide permiso para DBeaver: OK (1).](../../images/ch01/01-02-09b-postgres-permission.png)
8. Aparecerá la ventana **Connected**: en la línea Server, la versión del servidor (en Mac empieza por `PostgreSQL 18.7 (Postgres.app)`); en la línea Driver, la versión del driver. Es la comprobación principal: el servidor funciona y responde. Pulsamos **OK**.

![Fig. 13. El servidor ha respondido: en la línea Server, su versión (1). Pulsamos OK (2).](../../images/ch01/01-02-10-connected.png)

9. Pulsamos **Finish**.

Encima de los campos de la pestaña Main hay una línea URL: `jdbc:postgresql://localhost:5432/postgres`. Son los mismos datos en una sola línea: programa, ordenador, puerto, base de datos. Líneas así aparecen a menudo en la configuración de los programas.

**Comprobación de la etapa 3.** En el panel Connections de la izquierda ha aparecido la línea `PostgreSQL@localhost`.

## Etapa 4. La base de datos del proyecto, `pajares`

En un mismo servidor pueden vivir muchas bases de datos, cerradas unas a otras. El proyecto Pajares tendrá la suya. La creamos con un comando SQL.

1. En el panel Connections hacemos clic con el **botón derecho** en la línea `PostgreSQL@localhost`.
2. En el menú elegimos **SQL Editor → New SQL script**. Se abrirá una pestaña nueva y vacía, `<PostgreSQL@localhost> Script`. Entre ángulos está la conexión por la que irán los comandos.

![Fig. 14. Clic derecho en la conexión (1) → SQL Editor (2) → New SQL script (3). En la captura la conexión ya se llama pajares, como se llamará después de esta etapa; el camino es el mismo.](../../images/ch01/01-02-11-new-script-menu.png)

En la barra de herramientas también hay un botón **SQL**, pero abre la lista de scripts ya creados. Un archivo nuevo es más seguro abrirlo así, con el clic derecho en la conexión: así queda ligado desde el principio a la conexión correcta.

3. Hacemos clic en la pestaña y escribimos el comando.

En DBeaver:

```sql
CREATE DATABASE pajares;
```

`CREATE` es «crea»; `DATABASE`, qué exactamente; `pajares`, el nombre. El punto y coma es el final del comando.

4. Lo ejecutamos: con el cursor en la línea del comando, pulsamos **Ctrl+Enter** (en Mac, **⌘↩**: las teclas Command y Return). También se puede con el ratón: el triángulo naranja a la izquierda del texto.
5. Abajo se abrirá la pestaña **Statistics**:

En pantalla:

```text
Name          Value
Updated Rows  0
Execute time  0.194s
Start time    Tue Dec 08 23:47:05 CET 2026
Finish time   Tue Dec 08 23:47:05 CET 2026
Query         CREATE DATABASE pajares
```

![Fig. 15. El comando (1) y el informe de ejecución Statistics (2).](../../images/ch01/01-02-12-create-database.png)

El tiempo será distinto para cada uno. Lo importante es que no hay error. «Updated Rows 0» significa que no ha cambiado ningún dato: el comando ha creado una base de datos nueva y vacía. Si abajo a la derecha aparece el mensaje «DDL statement(s) were executed», se puede cerrar.

Ahora, algo importante. La conexión sigue mirando a la base de datos `postgres`: una conexión es un servidor y una base de datos. La base de datos nueva ha aparecido al lado, pero no estamos en ella. Cambiamos la conexión a `pajares`.

6. Hacemos clic con el botón derecho (en Mac, con dos dedos o con la tecla Control) en `PostgreSQL@localhost` y elegimos **Edit Connection**.

![Fig. 16. Clic derecho en la conexión (1) → Edit Connection (2).](../../images/ch01/01-02-13-edit-connection.png)

7. En el campo **Database** borramos `postgres` y escribimos `pajares`.
8. En el campo **Connection name**, abajo, escribimos `pajares`: por el nombre se ve enseguida adónde estamos conectados.
9. Pulsamos **OK**.

![Fig. 17. Database: pajares (1), Connection name: pajares (2), OK (3).](../../images/ch01/01-02-14-connection-pajares.png)

10. DBeaver preguntará: «Connection "pajares" has been changed. Do you want to reconnect?». Pulsamos **Yes**. Cuidado: el botón resaltado en azul es No.

![Fig. 18. Nos volvemos a conectar: Yes.](../../images/ch01/01-02-15-reconnect-yes.png)

**Comprobación de la etapa 4.** A la izquierda, la conexión se llama `pajares`; en la barra de herramientas de arriba pone `pajares` y `public@pajares`, y la pestaña del editor empieza por `<pajares>`.

![Fig. 19. La conexión pajares (1), la base de datos activa (2), la pestaña del editor (3).](../../images/ch01/01-02-16-connected-pajares.png)

La pestaña `<pajares> Script` con el comando `CREATE DATABASE` se puede cerrar: ese comando se ejecuta una sola vez y no hace falta guardarlo.

## Etapa 5. La receta en un archivo y PostGIS

Los comandos escritos en una pestaña desaparecen cuando se cierra la pestaña. En una empresa no se trabaja así: todo lo que construye la base de datos (bases de datos, extensiones, tablas, carga de datos) se escribe en archivos `.sql` y se guarda en la carpeta del proyecto. Un archivo así es una receta: cualquier compañero, y nosotros mismos dentro de medio año, lo abrirá, leerá qué se ha hecho y lo ejecutará otra vez.

La primera receta dará el segundo paso con PostGIS (lo activará en la base de datos `pajares`) y comprobará que todo funciona.

### La carpeta de trabajo

Todos los archivos de las lecciones del libro estarán en una sola carpeta, `spatial-sql-lessons`, dentro de la carpeta `projects` de la carpeta personal.

1. En Mac abrimos Finder, vamos a la carpeta personal (Go → Home), entramos en `projects` (si no existe, File → New Folder, con el nombre `projects`) y creamos en ella la carpeta `spatial-sql-lessons`. En Windows, lo mismo en el Explorador de archivos: `%USERPROFILE%\projects\spatial-sql-lessons`.

O con un solo comando.

En Mac y Linux, en Terminal:

```bash
mkdir -p ~/projects/spatial-sql-lessons
```

En Windows, en PowerShell:

```powershell
New-Item -ItemType Directory -Force "$HOME\projects\spatial-sql-lessons"
```

### Un archivo nuevo

2. Abrimos un archivo nuevo igual que en la etapa 4 (fig. 14): clic derecho en `pajares` → **SQL Editor → New SQL script**. Se abrirá una pestaña vacía, `<pajares> Script`.

3. Escribimos en la pestaña el texto de la receta.

En DBeaver:

```sql
-- Lesson 1.2. Workplace
-- Run in the database pajares.

CREATE EXTENSION IF NOT EXISTS postgis;

SELECT postgis_full_version();

SELECT version();
```

Vemos las líneas.

- `--`: comentario; el servidor se salta estas líneas, son para las personas. Arriba escribimos qué archivo es y en qué base de datos hay que ejecutarlo.
- `CREATE EXTENSION IF NOT EXISTS postgis;`: activa PostGIS en la base de datos actual. El servidor toma los archivos de PostGIS instalados en la etapa 1 y crea en la base de datos `pajares` todo lo que describen: el tipo `geometry`, cientos de funciones, la tabla de sistemas de coordenadas. `IF NOT EXISTS` es «si todavía no existe»: si la extensión ya está activada, el comando no hace nada y no lo considera un error. Gracias a estas tres palabras, la receta se puede ejecutar tantas veces como queramos.
- `SELECT postgis_full_version();`: pregunta a PostGIS su versión. `postgis_full_version()` es una función: un nombre con paréntesis que devuelve un valor.
- `SELECT version();`: pregunta la versión del propio servidor PostgreSQL.

Entre los comandos hay líneas vacías. Así se leen mejor, y DBeaver entiende con más precisión dónde acaba un comando y empieza otro.

### Guardamos el archivo en la carpeta

4. Menú **File → Save As**.

![Fig. 20. El menú File (1) → Save As (2).](../../images/ch01/01-02-18-menu-save-as.png)

5. En la ventana de guardar escribimos el nombre del archivo, `01_02_workplace.sql`, elegimos la carpeta `spatial-sql-lessons` y pulsamos **Save**.

![Fig. 21. El nombre del archivo (1), la carpeta spatial-sql-lessons (2), Save (3).](../../images/ch01/01-02-18b-save-dialog.png)

Un simple Ctrl+S aquí no sirve: DBeaver guardaría el script en su carpeta de servicio, muy dentro de su configuración, donde es difícil encontrarlo. Save As pone el archivo donde le digamos. Después, cuando el archivo ya está en nuestra carpeta, Ctrl+S (⌘S) lo guarda en el mismo sitio.

6. La pestaña pasará a llamarse `<pajares> 01_02_workplace.sql`: ahora es nuestro archivo, ligado a la conexión `pajares`.

### Ejecutamos comando a comando

7. Hacemos clic en la línea `CREATE EXTENSION IF NOT EXISTS postgis;` y pulsamos **Ctrl+Enter** (⌘↩). DBeaver ejecuta solo el comando en el que está el cursor. Abajo, Statistics, sin error.

![Fig. 22. El botón «ejecutar comando» (1), el comando bajo el cursor (2), el informe Statistics (3).](../../images/ch01/01-02-20-run-one.png)

8. Hacemos clic en la línea `SELECT postgis_full_version();` y otra vez **Ctrl+Enter** (⌘↩). Esto ya es una consulta, así que abajo se abre la pestaña **Results**: una tabla de una columna y una fila. La línea es larga; si hacemos clic en la celda, a la derecha, en el panel **Value**, se verá el texto entero.

![Fig. 23. La consulta (1), la respuesta en la tabla (2), el texto completo de la respuesta en el panel Value (3).](../../images/ch01/01-02-21-postgis-version.png)

En Mac la respuesta es esta (hemos acortado el centro de la parte PROJ: ahí hay rutas de carpetas del ordenador):

Respuesta:

```text
POSTGIS="3.6.3 3d12666" [EXTENSION] PGSQL="180" GEOS="3.14.1-CAPI-1.20.5" PROJ="9.7.1 NETWORK_ENABLED=OFF … " (compiled against PROJ 9.7.1) LIBXML="2.15.4" LIBJSON="0.18" LIBPROTOBUF="1.5.2" WAGYU="0.5.0 (Internal)"
```

Es la ficha de la herramienta. `POSTGIS="3.6.3"` es la versión de PostGIS. `[EXTENSION]`: PostGIS está activado en esta base de datos como extensión. `PGSQL="180"`: compilado para PostgreSQL 18. Después vienen las bibliotecas en las que se apoya. GEOS hace las operaciones geométricas: intersecciones, buffers, uniones. PROJ convierte coordenadas de un sistema a otro, por ejemplo de ETRS89 / UTM 30N, en el que están hechos los mapas de Asturias, a latitud y longitud. LIBXML, LIBJSON y LIBPROTOBUF leen y escriben formatos: GML y KML, GeoJSON, teselas vectoriales. Si en la respuesta aparecen `POSTGIS=` y `[EXTENSION]`, PostGIS funciona en nuestra base de datos.

9. Hacemos clic en la línea `SELECT version();` y **Ctrl+Enter** (⌘↩).

Respuesta:

```text
PostgreSQL 18.7 (Postgres.app) on aarch64-apple-darwin23.6.0, compiled by Apple clang version 15.0.0 (clang-1500.3.9.4), 64-bit
```

Esta es la respuesta en Mac. En Windows y Linux la línea es distinta, pero empieza por `PostgreSQL 18`.

### Ejecutamos el archivo entero

10. Pulsamos **Alt+X** (en Mac, **⌥X**: las teclas Option y X) o el botón con una hoja de papel, el tercero desde arriba a la izquierda del texto. DBeaver ejecutará todos los comandos del archivo por orden, de arriba abajo.

![Fig. 24. El botón «ejecutar el archivo entero» (1), el mensaje en Output (2), las pestañas con los resultados (3).](../../images/ch01/01-02-22-run-script.png)

Abajo aparecerán las pestañas **Results 1** y **Results 1 (2)**, una por cada consulta, y **Statistics 1**, donde la línea Queries dice 3. A la derecha se abrirá el panel **Output** con el mensaje:

En pantalla:

```text
extension "postgis" already exists, skipping
```

No es un error, sino un aviso (notice): la extensión ya existe y el servidor se ha saltado el comando. Justo lo que pedimos con las palabras `IF NOT EXISTS`. Sin ellas, la segunda ejecución acabaría en error; lo veremos en el apartado «Errores posibles».

### Comprobamos que la receta se repite

11. Cerramos la pestaña `01_02_workplace.sql` con la cruz.
12. Volvemos a abrir el archivo: menú **File → Open File**, carpeta `spatial-sql-lessons`, archivo `01_02_workplace.sql`. DBeaver recuerda que el archivo está ligado a la conexión `pajares`, y la pestaña vuelve a empezar por `<pajares>`.
13. Ejecutamos el archivo entero: **Alt+X** (⌥X).

**Comprobación de la etapa 5.** Tres consultas, PostGIS en su sitio, ningún error. La receta se puede ejecutar tantas veces como queramos, y siempre da lo mismo.

## Lo que ya sabemos

Volvemos a la figura 1: ahora cada una de sus partes está en nuestro ordenador y funciona. El puesto de trabajo para una base de datos son dos programas distintos. El servidor PostgreSQL funciona en segundo plano, guarda los datos y responde. DBeaver es la ventana a través de la cual hablamos con él. Si cerramos DBeaver, el servidor sigue funcionando y las bases de datos siguen en su sitio. Una conexión en DBeaver es un ordenador, un puerto, un usuario y una base de datos; para trabajar con otra base de datos, se cambia la conexión o se crea una nueva.

PostGIS se activa en dos pasos: los archivos se instalan en el ordenador junto con el servidor, y en la base de datos lo activa el comando `CREATE EXTENSION`. Todo lo que construye la base de datos lo escribimos en un archivo `.sql` con un comentario arriba, y lo escribimos de forma que se pueda ejecutar otra vez: `IF NOT EXISTS`.

| Comando | Qué hace | Ejemplo |
|---|---|---|
| `CREATE DATABASE` | crea una base de datos nueva en el servidor | `CREATE DATABASE pajares;` |
| `CREATE EXTENSION` | activa una extensión en la base de datos actual | `CREATE EXTENSION postgis;` |
| `IF NOT EXISTS` | crea solo si todavía no existe | `CREATE EXTENSION IF NOT EXISTS postgis;` |
| `postgis_full_version()` | la versión de PostGIS y de sus bibliotecas | `SELECT postgis_full_version();` |
| `version()` | la versión del servidor PostgreSQL | `SELECT version();` |
| `--` | comentario: el servidor se lo salta | `-- Run in the database pajares.` |

| Acción en DBeaver | Windows, Linux | Mac |
|---|---|---|
| ejecutar el comando bajo el cursor | Ctrl+Enter | ⌘↩ |
| ejecutar el archivo entero | Alt+X | ⌥X |
| archivo SQL nuevo | menú SQL Editor → New SQL script | lo mismo |
| guardar en nuestra carpeta | File → Save As | lo mismo |

Conviene recordar para siempre tres cosas. Antes de ejecutar un comando, miramos por qué conexión va a ir: es el texto entre ángulos de la pestaña. PostGIS se activa en cada base de datos por separado. Y lo que no está en un archivo `.sql`, dentro de un mes no lo podrá repetir nadie, ni siquiera nosotros.

## Trucos de programador

Los archivos los nombramos de manera que se ordenen solos y no den problemas en ningún sistema: número de lección, guiones bajos, sin tildes ni eñes, sin espacios. `01_02_workplace.sql` siempre quedará entre `01_01` y `02_01`.

Las primeras líneas de cualquier script son un comentario: qué hace y en qué base de datos hay que ejecutarlo. Un script ajeno sin esa línea, un ingeniero con experiencia primero lo lee y solo después lo ejecuta.

La ventana Connected con la versión del servidor es el mejor primer paso cuando algo no funciona. Si Test Connection pasa, el servidor está vivo, y la causa hay que buscarla en el comando, no en la instalación.

## Dato curioso

PostGIS lo creó una pequeña consultora, Refractions Research, de Victoria (Canadá), como proyecto de investigación sobre bases de datos espaciales. La documentación de PostGIS nombra como primer desarrollador a Dave Blasby, y como cofundador del proyecto, a Paul Ramsey. El curso de PostGIS, en sus primeros capítulos, hace lo mismo que nosotros hoy: crea una base de datos, activa la extensión con el comando `CREATE EXTENSION postgis;` y la comprueba con la función `postgis_full_version()`. Solo que allí la base de datos se llama `nyc` y contiene Nueva York, y la nuestra es `pajares` y contiene Asturias.

## Errores posibles

**Test Connection: conexión rechazada.** El servidor no está en marcha o la conexión tiene otro puerto:

```text
Connection to localhost:5432 refused. Check that the hostname and port are correct and that the postmaster is accepting TCP/IP connections.
```

`postmaster` es el nombre antiguo del servidor PostgreSQL. En Mac comprobamos si Postgres\.app está en marcha; en Windows y Linux, si funciona el servicio de PostgreSQL. Y revisamos el puerto: `5432`.

**Contraseña incorrecta** (Windows, Linux):

```text
FATAL: password authentication failed for user "postgres"
```

Abrimos Edit Connection y escribimos la contraseña que pusimos al instalar.

**En Mac hemos pulsado «Don't Allow» en la ventana de Postgres\.app.** La conexión se rechazará con un mensaje que dice que Postgres\.app ha denegado la conexión sin contraseña («rejected "trust" authentication»). Tiene arreglo: en Postgres\.app, en el menú Postgres → Settings, buscamos DBeaver en la lista de programas y le permitimos conectarse.

**La base de datos ya existe.** `CREATE DATABASE pajares;` se ha ejecutado por segunda vez:

```text
SQL Error [42P04]: ERROR: database "pajares" already exists
```

La base de datos ya está creada; no hay que hacer nada. Así se ve en DBeaver: en lugar de una tabla, un mensaje de error.

![Fig. 25. Error: la base de datos pajares ya existe (1).](../../images/ch01/01-02-23-error-exists.png)

**La extensión ya existe.** `CREATE EXTENSION postgis;` sin `IF NOT EXISTS`, ejecutado por segunda vez:

```text
SQL Error [42710]: ERROR: extension "postgis" already exists
```

No se ha roto nada, pero un script así no se puede ejecutar otra vez. Por eso en la receta escribimos `IF NOT EXISTS`.

**La función no existe.** `SELECT postgis_full_version();` se ha ejecutado por una conexión con la base de datos `postgres`, no con `pajares`:

```text
SQL Error [42883]: ERROR: function postgis_full_version() does not exist
  Hint: No function matches the given name and argument types. You might need to add explicit type casts.
```

La función solo existe donde la extensión está activada. Miramos la pestaña: qué conexión aparece entre ángulos. El mismo error sale con una errata en el nombre de la función, por ejemplo `postgis_ful_version()`.

**Se ha ejecutado «otro» comando.** Ctrl+Enter ejecuta el comando en el que está el cursor. Si entre los comandos no hay una línea vacía o un punto y coma, DBeaver puede tomar dos comandos por uno. Dejamos una línea vacía entre los comandos.

## Términos nuevos

| En español | English | Qué es |
|---|---|---|
| extensión | extension | un conjunto de tipos y funciones que se activa en una base de datos con el comando `CREATE EXTENSION` |
| PostGIS | PostGIS | la extensión de PostgreSQL para datos espaciales |
| conexión | connection | un ajuste del cliente: ordenador, puerto, usuario, base de datos |
| driver | driver | el programa con el que el cliente habla con un tipo concreto de servidor |
| superusuario | superuser | un usuario que en el servidor puede hacerlo todo; en nuestro caso, `postgres` |
| editor SQL | SQL editor | la pestaña de DBeaver donde se escriben y ejecutan los comandos |
| script | script | un archivo `.sql` con comandos que se ejecutan por orden |
| comentario | comment | el texto que va detrás de `--` y que el servidor se salta |
| función | function | un comando con nombre y paréntesis que devuelve un valor: `version()` |
| aviso | notice | un mensaje del servidor que no es un error |

## Con tus datos

Piensa en tu proyecto, el que vendrá después de este libro. ¿Cómo llamarías a su base de datos? Corto, en minúsculas, sin tildes ni eñes y sin espacios: `wells`, `survey_2027`. Créala igual que hoy `pajares`: el comando `CREATE DATABASE` por la conexión con la base de datos `postgres`, después una conexión nueva con la base de datos nueva y el archivo `00_setup.sql` en la carpeta del proyecto, con un comentario arriba y el comando `CREATE EXTENSION IF NOT EXISTS postgis;`. Será la primera página del diario de tu proyecto.

## Tres preguntas para pensar

**1. Hemos cerrado DBeaver. ¿Funciona el servidor y está intacta la base de datos `pajares`?**

:::{dropdown} Respuesta
Sí. El servidor y el cliente son programas distintos. DBeaver es solo la ventana a través de la cual preguntamos. El servidor funciona por su cuenta, y la base de datos la guarda él. Si abrimos DBeaver otra vez, la conexión `pajares` estará en su sitio, y la base de datos también.
:::

**2. PostGIS lo instalamos junto con el servidor. ¿Para qué ha hecho falta entonces el comando `CREATE EXTENSION`?**

:::{dropdown} Respuesta
La instalación solo ha puesto los archivos de PostGIS en el ordenador. La extensión la activa cada base de datos por su cuenta: `CREATE EXTENSION` crea en la base de datos actual los tipos y las funciones de PostGIS. Por eso en `pajares` hay PostGIS, y en la base de datos `postgres` no, y allí no se encontrará `postgis_full_version()`.
:::

**3. ¿Por qué es mejor un archivo con `IF NOT EXISTS` que los mismos comandos escritos en una pestaña y ejecutados uno a uno?**

:::{dropdown} Respuesta
El archivo se queda: en él se ve qué se ha hecho, y se puede ejecutar de nuevo en otro servidor, en una base de datos limpia, en el ordenador de un compañero. Y `IF NOT EXISTS` lo hace seguro al repetirlo: la segunda ejecución no falla con un error, sino que se salta lo que ya existe.
:::

## Tres ejercicios

**1. Añade al final del archivo `01_02_workplace.sql` la consulta `SELECT current_database();`: la función `current_database()` devuelve el nombre de la base de datos a la que estamos conectados. Guarda el archivo (Ctrl+S o ⌘S). Ejecuta primero solo este comando y después el archivo entero. ¿Qué mostrará la consulta nueva y cuántas consultas habrá en Statistics?**

:::{dropdown} Respuesta
El comando solo devolverá una fila: `pajares`. El archivo entero ejecutará ahora cuatro consultas: en Statistics, la línea Queries dirá 4, y habrá una pestaña de resultados más.
:::

**2. Recordemos la dirección completa de un valor en la base de datos: servidor → base de datos → esquema → tabla → fila → columna. ¿Qué partes de la dirección las fija la conexión de DBeaver y cuáles hay que escribir en la consulta?**

:::{dropdown} Respuesta
La conexión fija el servidor (Host `localhost`, Port `5432`) y la base de datos (Database `pajares`), y además el usuario en cuyo nombre se hacen las preguntas. El esquema lo pondrá el servidor por su cuenta, `public`; se ve en la barra de herramientas: `public@pajares`. La tabla, la fila y la columna las nombra la consulta: `FROM`, `WHERE` y `SELECT`.
:::

**3. Clasifica los comandos de hoy según su tipo: ¿cuáles describen la organización de la base de datos y cuáles solo preguntan? `CREATE DATABASE pajares;`, `CREATE EXTENSION IF NOT EXISTS postgis;`, `SELECT postgis_full_version();`, `SELECT version();`.**

:::{dropdown} Respuesta
La organización la describen `CREATE DATABASE` y `CREATE EXTENSION`: crean la base de datos y objetos dentro de ella. `SELECT postgis_full_version();` y `SELECT version();` son consultas: no cambian nada y se pueden ejecutar tantas veces como queramos sin ningún `IF NOT EXISTS`.
:::

## Fuentes

1. Postgres\.app: página principal (conexión con psql); Downloads; Installing Postgres\.app; Client App Permissions — https://postgresapp.com/ ; https://postgresapp.com/downloads.html ; https://postgresapp.com/documentation/install.html ; https://postgresapp.com/documentation/app-permissions.html
2. EDB, Installing PostgreSQL on Windows — https://www.enterprisedb.com/docs/supported-open-source/postgresql/installing/windows/
3. PostGIS, Installing on Windows — https://postgis.net/documentation/getting_started/install_windows/
4. PostgreSQL, Linux downloads (Ubuntu) — https://www.postgresql.org/download/linux/ubuntu/
5. DBeaver, Download; SQL Execution — https://dbeaver.io/download/ ; https://dbeaver.com/docs/dbeaver/SQL-Execution/
6. PostgreSQL 18 Documentation: CREATE DATABASE; CREATE EXTENSION; System Information Functions — https://www.postgresql.org/docs/18/sql-createdatabase.html ; https://www.postgresql.org/docs/18/sql-createextension.html ; https://www.postgresql.org/docs/18/functions-info.html
7. PostGIS 3.6 Manual: Introduction; PostGIS_Full_Version — https://postgis.net/docs/manual-3.6/postgis_introduction.html ; https://postgis.net/docs/manual-3.6/PostGIS_Full_Version.html
8. *Introduction to PostGIS*, «3. Installation» y «4. Creating a Spatial Database» — https://postgis.net/workshops/postgis-intro/installation.html ; https://postgis.net/workshops/postgis-intro/creating_db.html

Páginas comprobadas del 06 al 09.12.2026. Las respuestas del servidor del texto son de PostgreSQL 18.7, PostGIS 3.6.3 (Postgres\.app 2.9.7); las ventanas de DBeaver, de DBeaver Community 26.3.0.
