---
title: "Lección 1.2. El puesto de trabajo"
---

¿Qué instalamos en el ordenador y cómo comprobamos que el servidor nos responde?

## Dónde nos quedamos

Sabemos cómo está organizado el lugar donde van a vivir nuestros datos. Hay un **servidor**: el programa `postgres`, el único que guarda los datos y responde a las preguntas. Hay un **cliente**: el programa con el que hacemos las preguntas; el nuestro se llama `psql`. El servidor espera a los clientes en el **puerto** 5432. Dentro del servidor los datos están ordenados por niveles: base de datos → esquema → tabla → fila y columna → valor.

De momento es solo un mapa. En el ordenador todavía no hay nada instalado.

## Qué vamos a hacer

Instalamos todo lo necesario para trabajar con el libro y comprobamos que el servidor responde de verdad.

| Programa | Qué es para nosotros |
|---|---|
| Terminal | la ventana en la que escribimos comandos para el ordenador |
| PostgreSQL con PostGIS | el servidor de la base de datos y su parte espacial |
| `psql` | el cliente: en él hablamos con el servidor; se instala junto con PostgreSQL |
| VS Code | el editor en el que escribimos y guardamos los archivos con el código |
| QGIS | para ver en el mapa las capas de la base de datos |

Al final de la lección el servidor nos responderá a dos preguntas: qué versión tiene y en qué puerto hablamos con él. Y aprenderemos a distinguir los dos mundos en los que trabajaremos durante todo el libro: Terminal y `psql`. Confundirlos es el error más frecuente al principio.

## Datos de la lección

En esta lección no hay datos. No cargamos nada: solo hablamos con el servidor. Le preguntamos su versión, los parámetros de conexión y si PostGIS está en el ordenador.

Todas las respuestas del servidor de la lección se han obtenido en nuestro MacBook con procesador Intel: macOS 26.7.1, Postgres\.app 2.9.7, PostgreSQL 18.7, PostGIS 3.6.3.

## Paso 1. Terminal

**Terminal** es la ventana en la que damos órdenes al ordenador con palabras, en lugar de pulsar botones. Un comando es el nombre de un programa y, separadas por espacios, las indicaciones para él. Escribimos una línea y pulsamos Enter; el ordenador la ejecuta e imprime la respuesta.

Cómo abrirlo:

- **Mac:** pulsar Cmd + barra espaciadora, escribir `Terminal`, Enter.
- **Windows:** buscar Terminal o PowerShell en el menú Inicio.
- **Linux:** buscar Terminal en el menú de programas.

En Mac, dentro de Terminal funciona el intérprete de comandos `zsh`. Delante del cursor está el **indicador**: un signo que dice «espero un comando». En `zsh` el indicador termina en `%`. A su izquierda suelen aparecer el nombre del ordenador y la carpeta en la que estamos; cada uno tiene los suyos, así que en el libro escribimos el indicador abreviado: `%`.

Recordemos este signo: `%` significa «estamos en Terminal». No hay que escribirlo: lo pone el propio Terminal. En los bloques de código del libro no aparece el indicador. En el bloque está solo lo que escribimos, y se puede copiar entero. Lo que responde el ordenador se muestra debajo, en un bloque aparte, tras la palabra «Respuesta:».

## Paso 2. Instalamos PostgreSQL con PostGIS

Aquí es donde más se diferencian los sistemas. Elegimos el nuestro.

### Mac: Postgres\.app

Postgres\.app es un programa para Mac que ya trae el servidor PostgreSQL, el cliente `psql`, otras herramientas de línea de comandos y PostGIS. Funciona tanto en Mac con procesador Intel como en Mac con Apple Silicon; necesita macOS 11 o posterior.

1. Descargar Postgres\.app de https://postgresapp.com/downloads.html y moverlo a la carpeta Applications. Justo ahí: en otro sitio, algunas funciones pueden no funcionar.
2. Abrir Postgres\.app con doble clic.
3. Pulsar **Initialize**. Postgres\.app crea el servidor y lo pone en marcha. En la ventana del programa aparecen bases de datos y, en la barra de menús del Mac, el icono de un elefante.

   ![Ventana de Postgres\.app](../../images/ch01/01-02-1-postgres-app.png)

   Así se ve la ventana de Postgres\.app en nuestro Mac. A la izquierda, el servidor: PostgreSQL 18, puerto 5432. Arriba a la derecha, **Running**: el servidor está en marcha; el botón **Stop** lo apaga y **Start** lo vuelve a encender. Debajo, las bases de datos de este servidor. Justo después de **Initialize** hay tres: una base de datos con el nombre del usuario del Mac (en nuestro caso, `admin`), `postgres` y `template1`. Las demás bases de datos de la imagen son bases de trabajo nuestras, de otros proyectos.
4. Hacer que Terminal encuentre `psql`. Para ello ejecutamos una vez en Terminal el comando de la web de Postgres\.app:

```bash
sudo mkdir -p /etc/paths.d &&
echo /Applications/Postgres.app/Contents/Versions/latest/bin | sudo tee /etc/paths.d/postgresapp
```

Lo vemos en detalle, porque veremos comandos así a menudo.

- `sudo`: «ejecuta como administrador». El Mac pedirá la contraseña del ordenador. Mientras la escribimos, en pantalla no aparece nada; es lo normal.
- `mkdir -p /etc/paths.d`: crear la carpeta `/etc/paths.d` si todavía no existe. `mkdir` es make directory, «crea una carpeta»; `-p`, «no te quejes si ya existe».
- `&&`: «si el primer comando ha ido bien, ejecuta el segundo».
- `echo /Applications/…/bin`: imprimir la dirección de la carpeta donde están `psql` y los demás programas de Postgres\.app.
- `|`: «pasa lo impreso al comando siguiente».
- `sudo tee /etc/paths.d/postgresapp`: escribir esa dirección en el archivo `postgresapp`.

Qué hemos conseguido. Terminal tiene una lista de carpetas en las que busca los programas: el **PATH**. Le hemos añadido la carpeta de Postgres\.app. Ahora, cuando escribimos `psql`, Terminal sabe dónde encontrarlo.

5. Cerrar Terminal y volver a abrirlo: el PATH nuevo solo se lee al abrir la ventana.

En la web de Postgres\.app está ahora la versión 3.0, con PostgreSQL 19.0 y PostGIS 3.7.0. Nuestro Mac funciona con PostgreSQL 18.7 y PostGIS 3.6.3. Para lo que hacemos en el libro, sirven las dos versiones. En Terminal, en el paso 3, a ti te aparecerá 19 en lugar de 18; es normal.

### Windows: el instalador de EDB

La página oficial de PostgreSQL para Windows lleva al instalador de la empresa EDB: https://www.postgresql.org/download/windows/

1. Descargar el instalador de la versión que queramos y ejecutarlo.
2. En el paso **Select Components**, dejar marcados **PostgreSQL Server**, **Command Line Tools** (ahí está `psql`) y **Stack Builder**.
3. Inventar una contraseña para el usuario `postgres` y apuntarla: hará falta en cada conexión.
4. Dejar el puerto 5432.
5. Al final, el instalador propone abrir **Stack Builder**. Aceptamos, elegimos nuestro servidor y, en el apartado **Spatial Extensions**, PostGIS, y lo instalamos.
6. El instalador no añade `psql` al PATH por su cuenta. Añadimos a mano la carpeta `C:\Program Files\PostgreSQL\18\bin` (en lugar de 18, nuestra versión) a la variable de entorno Path y volvemos a abrir Terminal.

### Linux (Ubuntu y Debian)

Los paquetes los tomamos del repositorio oficial del proyecto PostgreSQL (apt.postgresql.org): allí están siempre las versiones más recientes.

```bash
sudo apt install -y postgresql-common
sudo /usr/share/postgresql-common/pgdg/apt.postgresql.org.sh
sudo apt update
sudo apt install postgresql-18 postgresql-18-postgis-3
```

Las dos primeras líneas añaden el repositorio, la tercera actualiza la lista de paquetes y la cuarta instala el servidor PostgreSQL 18 y PostGIS para él. En lugar de 18 se puede instalar la 19.

En Linux el usuario principal del servidor se llama `postgres`, y nos conectaremos al servidor en su nombre: `sudo -u postgres psql`.

## Paso 3. Terminal encuentra psql

Abrimos una ventana nueva de Terminal y preguntamos la versión del cliente:

```bash
psql --version
```

Respuesta:

```text
psql (PostgreSQL) 18.7 (Postgres.app)
```

- `psql`: el nombre del programa.
- `--version`: «di tu versión y no hagas nada más».

La respuesta significa dos cosas. Terminal ha encontrado `psql`, así que el PATH está bien configurado. Y nuestro cliente es la versión 18.7.

Si en lugar de esto Terminal responde `command not found`, mira el apartado «Errores posibles».

## Paso 4. Entramos en la conversación con el servidor

En Terminal:

```bash
psql -d postgres
```

Respuesta:

```text
psql (18.7 (Postgres.app))
Type "help" for help.

postgres=#
```

- `psql`: arrancamos el cliente.
- `-d postgres`: conectarse a la base de datos llamada `postgres`. Esta base de datos existe en cualquier servidor PostgreSQL: la crea el propio servidor la primera vez que arranca. Todavía no tenemos una base de datos propia, así que entramos en esta.

En Windows el comando es más largo:

```powershell
psql -U postgres -d postgres
```

`-U postgres`: entrar con el usuario `postgres`; después, `psql` pedirá la contraseña que inventamos al instalar.

En Linux:

```bash
sudo -u postgres psql -d postgres
```

Miremos el nuevo indicador: `postgres=#`. Ya no es el de `zsh`, sino el de `psql`, y cada una de sus partes significa algo:

| Parte | Qué significa |
|---|---|
| `postgres` | el nombre de la base de datos a la que estamos conectados |
| `=` | el cliente espera un comando nuevo |
| `#` | hemos entrado como superusuario, un usuario que en el servidor puede hacerlo todo. Un usuario normal tiene en este lugar `>` |

Recordemos también este signo: `=#` significa «estamos en `psql`, hablando con el servidor».

## Paso 5. Primera pregunta: la versión del servidor

Escribimos detrás de `postgres=#`:

```sql
SELECT version();
```

- `SELECT`: «selecciona», «muestra».
- `version()`: una función que devuelve la versión del servidor. Los paréntesis detrás del nombre dicen que es una función y que hay que ejecutarla. Entre los paréntesis no hay nada: esta función no necesita nada.
- `;`: el comando ha terminado y se puede ejecutar.

Respuesta:

```text
                                                             version                                                             
---------------------------------------------------------------------------------------------------------------------------------
 PostgreSQL 18.7 (Postgres.app) on aarch64-apple-darwin23.6.0, compiled by Apple clang version 15.0.0 (clang-1500.3.9.4), 64-bit
(1 row)
```

El servidor responde con una tabla, como a cualquier consulta: arriba, el nombre de la columna, `version`; debajo de la raya, el valor; abajo, cuántas filas. Lo principal del valor es su comienzo: `PostgreSQL 18.7`. El servidor funciona, y es la versión 18.

La línea es larga. Si la ventana de Terminal es estrecha, la respuesta puede abrirse en un modo de lectura aparte, y abajo aparece `(END)`. No se ha roto nada: pulsamos `q` y volvemos a `psql`. Más detalles en «Errores posibles».

## Paso 6. Segunda pregunta: dónde estamos conectados

```sql
\conninfo
```

Este comando empieza por una barra invertida, `\`. Estos comandos no son SQL: los ejecuta el propio `psql`, no el servidor. Por eso no necesitan `;` detrás. `conninfo` es connection information, «información de la conexión».

Respuesta:

```text
     Connection Information
      Parameter       |  Value   
----------------------+----------
 Database             | postgres
 Client User          | admin
 Socket Directory     | /tmp
 Server Port          | 5432
 Options              | 
 Protocol Version     | 3.0
 Password Used        | false
 GSSAPI Authenticated | false
 Backend PID          | 22935
 SSL Connection       | false
 Superuser            | on
 Hot Standby          | off
(12 rows)
```

Nos interesan cuatro filas:

- `Database | postgres`: estamos en la base de datos `postgres`.
- `Client User | admin`: hemos entrado con el usuario `admin`. Postgres\.app crea un usuario con el mismo nombre que el usuario del Mac; en nuestro Mac es `admin`. Tú tendrás el tuyo. En Windows y Linux aquí aparecerá `postgres`.
- `Server Port | 5432`: el servidor escucha en el puerto 5432.
- `Superuser | on`: somos superusuario. Es el mismo `#` del indicador.

`Backend PID` es el número del proceso que el servidor ha abierto para nuestra conversación. Cambia con cada conexión; a ti te saldrá otro número.

## Paso 7. ¿Está PostGIS?

PostGIS es una **extensión** de PostgreSQL: un complemento que enseña al servidor a trabajar con puntos, líneas y polígonos. Lo hemos instalado junto con el servidor. Comprobamos que el servidor lo ve:

```sql
SELECT name, default_version, installed_version
FROM pg_available_extensions
WHERE name IN ('postgis', 'postgis_raster')
ORDER BY name;
```

La vemos palabra por palabra.

- `SELECT name, default_version, installed_version`: mostrar tres columnas: el nombre de la extensión, la versión que hay en el ordenador y la versión activada en esta base de datos.
- `FROM pg_available_extensions`: del catálogo del servidor donde están todas las extensiones que puede activar. Los nombres de los catálogos del servidor empiezan por `pg_`.
- `WHERE name IN ('postgis', 'postgis_raster')`: solo las filas en las que el nombre es uno de los dos que van entre paréntesis. `postgis` trabaja con vectores; `postgis_raster`, con raster.
- `ORDER BY name`: ordenar las filas por nombre.
- `;`: fin del comando. El comando ocupa cuatro líneas, y es normal: el servidor lee hasta `;`, no hasta el final de la línea.

Respuesta:

```text
      name      | default_version | installed_version 
----------------+-----------------+-------------------
 postgis        | 3.6.3           | 
 postgis_raster | 3.6.3           | 
(2 rows)
```

PostGIS 3.6.3 está en el ordenador. La columna `installed_version` está vacía: en la base de datos `postgres` la extensión no está activada. Así debe ser. La extensión se activa por separado en cada base de datos donde se necesita; lo haremos en nuestra base de datos cuando lleguemos a la geometría.

## Paso 8. Salimos

```sql
\q
```

`\q` es quit, «salir». Otra vez es un comando de `psql`, sin `;`. El indicador `postgres=#` desaparece y vemos el conocido `%`: hemos vuelto a Terminal.

## Paso 9. Dos mundos

Ya hemos estado en los dos mundos. Conviene mantenerlos separados desde el primer día.

| | Terminal (`zsh`) | `psql` |
|---|---|---|
| Indicador | `%` | `postgres=#` |
| Quién ejecuta | el ordenador | el servidor de la base de datos o el propio `psql` |
| Qué escribimos aquí | nombres de programas: `psql --version`, `psql -d postgres` | SQL: `SELECT version();` y comandos con `\`: `\conninfo`, `\q` |
| Cómo termina un comando | Enter | SQL: `;` y Enter; comando con `\`: solo Enter |
| Cómo pasar al otro mundo | `psql -d postgres` | `\q` |

La regla es sencilla: antes de escribir un comando, miramos el indicador. `%`: hablamos con el ordenador. `=#`: con el servidor.

Hay también un tercer estado, `postgres-#`. El signo `-` en lugar de `=` significa que `psql` ha recibido el principio de un comando y espera la continuación, porque todavía no ha llegado `;`. Escribimos una consulta sin `;` y pulsamos Enter:

```sql
SELECT version()
```

En pantalla:

```text
postgres=# SELECT version()
postgres-#
```

El servidor no ha respondido nada, pero el indicador ha cambiado. En una línea nueva escribimos solo `;` y Enter:

```sql
;
```

El servidor ha ejecutado la consulta y ha respondido como siempre: las dos líneas se han unido en un solo comando. Así que `postgres-#` no es un error, sino la pregunta «¿ya está?». Si el comando está terminado, ponemos `;`. Si hemos empezado algo equivocado, borramos el comando empezado:

```sql
\r
```

`\r` es reset, «restablecer». Respuesta:

```text
Query buffer reset (cleared).
```

## Paso 10. VS Code

Los comandos de una línea es cómodo escribirlos directamente en Terminal. Pero las consultas irán creciendo, y las guardaremos en archivos. Para eso hace falta un editor. Usamos **VS Code**: es gratuito, funciona en Mac, Windows y Linux, y tiene su propio Terminal.

1. Descargarlo de https://code.visualstudio.com e instalarlo.
2. Abrir el Terminal dentro de VS Code: menú **View** → **Terminal**. A la derecha de esa opción del menú, VS Code muestra la combinación de teclas que abre el Terminal más rápido. Depende de la distribución del teclado, así que la miramos en el menú.

Ahora, en una sola ventana, arriba está el archivo con el código y abajo, el Terminal en el que lo ejecutamos. Cómo crear los archivos de la lección y ejecutarlos lo veremos cuando tengamos nuestra propia base de datos.

## Paso 11. QGIS

QGIS nos hará falta para ver en el mapa los datos de la base de datos. Sabe conectarse a PostGIS directamente.

En https://qgis.org/download/ hay ahora dos versiones: la última, QGIS 4.4.0, y la versión con soporte extendido, QGIS 3.44.16 (LTR). Para el libro sirve cualquiera. Nosotros tenemos QGIS 4.4.

## Dato curioso

PostgreSQL saca una versión principal nueva una vez al año, y cada una tiene soporte durante cinco años. PostgreSQL 19 salió el 19 de noviembre de 2026 y recibirá correcciones hasta noviembre de 2031. Nuestra 18 salió el 25 de septiembre de 2025; su soporte dura hasta el 14 de noviembre de 2030. El segundo número de la versión, por ejemplo el 6 de 18.6, es el número de corrección: no trae funciones nuevas, solo arreglos. Por eso 18.6 y 18.7 son para nosotros lo mismo, y 18 y 19 son versiones distintas. Lo hemos comprobado en primera persona: mientras preparábamos la lección, actualizamos Postgres\.app de 2.9.6 a 2.9.7 y el servidor de 18.6 a 18.7, y todas las respuestas de la lección siguieron iguales, salvo el número de versión.

Y un detalle que puede sorprender a quien tiene un Mac con Intel. En la respuesta a `SELECT version();` nuestro servidor escribe `aarch64-apple-darwin`, que es como se llaman los procesadores Apple Silicon, y nosotros tenemos Intel. Hemos revisado el propio archivo del programa: dentro de `postgres` de Postgres\.app hay dos programas a la vez, uno para Intel (`x86_64`) y otro para Apple Silicon (`arm64`), y el Mac arranca el suyo. Que la línea de versión nombre Apple Silicon es una particularidad de cómo se compila Postgres\.app. En el trabajo no influye: el servidor funciona en nuestro Mac con Intel.

## Trucos de programador

- **Flecha arriba.** Tanto en Terminal como en `psql`, la flecha ↑ recupera el comando anterior. No hace falta escribirlo otra vez: lo corregimos y pulsamos Enter.
- **Tab.** Empieza a escribir el nombre de un comando o de una tabla y pulsa Tab: `psql` lo completa solo o muestra las opciones.
- **La ayuda dentro de psql.** Un manual siempre a mano que no necesita internet. La lista de todos los comandos de `psql` con `\`:

  ```sql
  \?
  ```

  La lista de comandos SQL:

  ```sql
  \h
  ```

  Cómo se escribe un comando, por ejemplo `SELECT`:

  ```sql
  \h SELECT
  ```

  Una respuesta larga se abrirá en el paginador; se sale con la tecla `q`.
- **El indicador avisa.** Si en lugar de `postgres=#` aparece `postgres'#`, hay una comilla abierta sin cerrar. Si aparece `postgres(#`, hay un paréntesis abierto. `psql` espera a que lo cerremos.
- **Respuestas largas sin paginador.** Este comando apaga el modo de lectura aparte hasta el final de la conversación, y las respuestas largas se imprimen directamente en la ventana:

  ```sql
  \pset pager off
  ```

## Términos nuevos

| En español | English | Qué es |
|---|---|---|
| Terminal | Terminal | la ventana donde escribimos comandos para el ordenador |
| intérprete de comandos | shell | el programa que ejecuta los comandos en Terminal; en Mac es `zsh` |
| indicador | prompt | el signo delante del cursor: «espero un comando»; `%` en Terminal, `postgres=#` en `psql` |
| PATH | PATH | la lista de carpetas en las que Terminal busca los programas |
| metacomando | meta-command, backslash command | un comando que ejecuta el propio `psql`; empieza por `\` y no necesita `;` |
| función | function | una acción preparada del servidor que devuelve un valor; se escribe con paréntesis: `version()` |
| extensión | extension | un complemento de PostgreSQL; PostGIS es una extensión |
| superusuario | superuser | un usuario que en el servidor puede hacerlo todo; en el indicador, `#` |
| paginador | pager | el modo en el que una respuesta larga se muestra por páginas; se sale con `q` |

## Errores posibles

Todos los casos se han obtenido en nuestro Mac.

**Hemos copiado el comando con el signo `%`.** Hemos escrito en Terminal `% psql --version`, con el signo del indicador al principio. Respuesta:

```text
fg: no current job
```

Para `zsh`, el signo `%` al principio de la línea no es un adorno, sino el comienzo de un comando: así designa `zsh` los trabajos que se ejecutan en segundo plano, e intenta traer ese trabajo a la ventana (`fg` es foreground, «a primer plano»). No tenemos trabajos en segundo plano; de ahí la respuesta «no hay trabajo actual». Solución: escribir el comando sin `%`. Si copiamos también las líneas de la respuesta, Terminal intentará ejecutarlas y dará más errores, por ejemplo `zsh: missing end of string`. Por eso, del bloque de código copiamos solo el bloque, y el bloque de la respuesta solo lo leemos.

**Terminal no encuentra psql.** Hemos escrito:

```bash
psql --version
```

Respuesta:

```text
zsh: command not found: psql
```

Terminal no sabe dónde está `psql`: la carpeta de Postgres\.app no está en el PATH. Solución: ejecutar el comando del paso 2, punto 4, cerrar Terminal y volver a abrirlo. En Windows, añadir la carpeta `bin` a la variable Path y volver a abrir también Terminal.

**El servidor no responde.** Para mostrar este error hemos llamado a una puerta tras la que no espera nadie, el puerto 5433:

```bash
psql -p 5433 -d postgres
```

Respuesta:

```text
psql: error: connection to server on socket "/tmp/.s.PGSQL.5433" failed: No such file or directory
	Is the server running locally and accepting connections on that socket?
```

`-p 5433`: conectarse al puerto 5433. El cliente se ha encontrado, pero en esa dirección no hay servidor. La segunda línea hace la pregunta correcta: «¿está en marcha el servidor?». La misma respuesta, pero con 5432, aparecerá si el servidor está apagado. Solución: abrir Postgres\.app y pulsar **Start** (en Windows y Linux el servidor suele arrancar solo al encender el ordenador).

**Hemos escrito SQL en Terminal.** Se nos ha olvidado conectarnos y hemos escrito la consulta directamente detrás de `%`:

```sql
SELECT version();
```

En pantalla:

```text
function>
```

`zsh` no sabe SQL. La palabra con paréntesis `version()` la ha tomado por el comienzo de una función suya y ahora espera la continuación: el indicador ha cambiado a `function>`. Solución: pulsar Control + C, que interrumpe el comando empezado, y vuelve a aparecer `%`. Después, conectarse:

```bash
psql -d postgres
```

**Se nos ha olvidado `;`.** Hemos escrito en `psql`:

```sql
SELECT version()
```

En pantalla:

```text
postgres=# SELECT version()
postgres-#
```

No hay error: `psql` espera el final del comando. Escribimos en una línea nueva:

```sql
;
```

**La respuesta se ha abierto aparte, con `(END)` abajo.** La respuesta larga no cabía en la ventana y `psql` la ha mostrado en el paginador. Aquí no se pueden escribir comandos: las letras cuentan como órdenes del paginador. Pulsamos `q` y volvemos a `psql`. Para que no se repita, podemos escribir una vez en `psql`:

```sql
\pset pager off
```

Respuesta:

```text
Pager usage is off.
```

## Lo que ya sabemos hacer

- Instalar PostgreSQL con PostGIS en Mac, Windows o Linux y comprobar que el servidor responde.
- Distinguir los dos mundos por el indicador: `%`, Terminal; `=#`, `psql`; `-#`, `psql` espera el final del comando.
- Entrar en `psql`, preguntar al servidor por la versión y la conexión, y salir.
- Comprobar si el servidor ve PostGIS.

Todavía no tenemos una base de datos propia, pero el servidor con PostGIS funciona.

## Con tus datos

En esta lección no hay datos propios, pero cada uno tiene su ordenador. Rellena la tabla con lo que ha respondido tu servidor. Te servirá si algo no funciona: son justo los datos que se piden al avisar de un error.

| Qué | Comando | En nuestro caso | En tu caso |
|---|---|---|---|
| sistema | — | macOS 26.7.1, Intel | |
| versión del cliente | `psql --version` en Terminal | 18.7 | |
| versión del servidor | `SELECT version();` en `psql` | 18.7 | |
| usuario | `\conninfo`, fila Client User | `admin` | |
| puerto | `\conninfo`, fila Server Port | 5432 | |
| PostGIS | consulta a `pg_available_extensions` | 3.6.3 | |

Si las versiones del cliente y del servidor no coinciden, no pasa nada, pero conviene saberlo: el cliente se puede actualizar por separado.

## Tres preguntas para pensar

**1. ¿Por qué detrás de `SELECT version()` hace falta `;` y detrás de `\conninfo` no?**

:::{dropdown} Respuesta
`SELECT version();` es un comando SQL. Lo ejecuta el servidor, y el servidor solo sabe dónde termina gracias a `;`: un comando puede ocupar muchas líneas. `\conninfo` es un comando del propio `psql`; siempre ocupa una línea y termina con ella. Por eso no necesita `;`.
:::

**2. Ves el indicador `postgres-#`. ¿Qué ha pasado y qué hacemos?**

:::{dropdown} Respuesta
`psql` ha recibido el principio de un comando sin `;` y espera la continuación: el `-` en lugar de `=` significa «el comando no ha terminado». Si el comando está escrito entero, ponemos `;` y Enter. Si hemos empezado algo equivocado, `\r` borra el comando empezado.
:::

**3. La consulta a `pg_available_extensions` ha mostrado PostGIS en la versión 3.6.3, pero la columna `installed_version` está vacía. ¿Funciona PostGIS?**

:::{dropdown} Respuesta
PostGIS está instalado en el ordenador y el servidor lo ve: lo dice la columna `default_version`. Que `installed_version` esté vacía solo significa que en la base de datos `postgres` la extensión no está activada. La extensión se activa en cada base de datos por separado, allí donde se necesita.
:::

## Tres ejercicios

**1. Haz de nuevo todo el camino, sin ayuda: abre Terminal, averigua la versión de `psql`, entra en la base de datos `postgres`, averigua el puerto del servidor y sal. Apunta cada comando y el indicador tras el que lo has escrito.**

:::{dropdown} Respuesta

En Terminal, detrás de `%`:

```bash
psql --version
```

```bash
psql -d postgres
```

En `psql`, detrás de `postgres=#`:

```sql
\conninfo
```

```sql
\q
```

El puerto es el 5432, fila `Server Port` de la respuesta de `\conninfo`. Después de `\q` volvemos a estar en Terminal, y delante del cursor vuelve a estar `%`.

En Windows, el segundo comando es:

```powershell
psql -U postgres -d postgres
```

En Linux:

```bash
sudo -u postgres psql -d postgres
```
:::

**2. Nombra en tu ordenador el cliente, el servidor y el puerto. ¿Dónde están guardados físicamente ahora los datos con los que trabaja el servidor? ¿Podemos abrir esos archivos nosotros mismos?**

:::{dropdown} Respuesta
El cliente es `psql` (más adelante también lo será QGIS). El servidor es el programa `postgres`; en Mac lo pone en marcha Postgres\.app. El puerto es el 5432. Los datos están en archivos de nuestro propio ordenador, pero solo el servidor los abre y los cambia. Nosotros no los abrimos: todo lo que necesitamos de los datos se lo preguntamos al servidor a través del cliente.
:::

**3. Hoy hemos enviado al servidor dos consultas: `SELECT version();` y la consulta a `pg_available_extensions`. ¿Ha cambiado alguna de ellas algo en el servidor? ¿A cuál de los cuatro tipos de comandos (definición de la estructura, modificación de los datos, consulta, permisos) pertenecen las dos?**

:::{dropdown} Respuesta
Las dos son consultas: empiezan por `SELECT` y solo leen. No han cambiado nada en el servidor. Los comandos `\conninfo` y `\q` ni siquiera son SQL: los ejecuta `psql` y no pertenecen a los cuatro tipos de comandos del servidor.
:::

## Fuentes

1. Postgres\.app, instalación y descarga: https://postgresapp.com/ ; https://postgresapp.com/downloads.html
2. PostgreSQL, instalación en Windows (instalador de EDB): https://www.postgresql.org/download/windows/ ; EDB, «Installing PostgreSQL on Windows»: https://www.enterprisedb.com/docs/supported-open-source/postgresql/installing/windows/
3. PostgreSQL, instalación en Ubuntu: https://www.postgresql.org/download/linux/ubuntu/
4. PostGIS, instalación en Windows y en Ubuntu: https://postgis.net/documentation/getting_started/install_windows/ ; https://postgis.net/documentation/getting_started/install_ubuntu/
5. PostgreSQL 18 Documentation, «psql» (metacomandos, indicadores, paginador): https://www.postgresql.org/docs/18/app-psql.html
6. PostgreSQL, política de versiones y fechas de soporte: https://www.postgresql.org/support/versioning/
7. Visual Studio Code, «Terminal Basics»: https://code.visualstudio.com/docs/terminal/getting-started
8. QGIS, descarga: https://qgis.org/download/

Páginas comprobadas el 02.12.2026. Las respuestas del servidor se han obtenido con PostgreSQL 18.7 (Postgres\.app 2.9.7), macOS 26.7.1, Intel.
