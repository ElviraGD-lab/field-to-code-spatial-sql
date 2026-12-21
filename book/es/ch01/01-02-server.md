---
title: "Lección 1.2. Instalamos el servidor"
---

La lección tiene una sola idea: el servidor es un programa sin la ventana de siempre. Funciona en segundo plano y espera preguntas. Vamos a instalarlo, ponerlo en marcha y aprender a ver que de verdad funciona.

## Lo que ya sabemos

**Lo que ya tenemos.** Sabemos cómo funciona una base de datos. Es una sala de archivo con su archivero. El archivero es el servidor PostgreSQL: guarda los datos, cuida de ellos y responde a las preguntas. Las preguntas se le pasan en notas escritas en SQL, a través de un cliente: la ventanilla en la que escribimos la nota y leemos la respuesta. La respuesta llega siempre en forma de tabla, y el servidor encuentra la fila que buscamos por sus valores, no por un número.

**Lo que aún no podemos hacer.** Hacer ni una sola pregunta de verdad: en nuestro ordenador no hay servidor, y no hay a quién entregar la nota.

**Lo que haremos hoy.** Instalaremos al archivero en nuestro ordenador: pondremos el servidor PostgreSQL con PostGIS y aprenderemos a comprobar que funciona.

## Qué instalamos exactamente

Instalamos dos cosas, y es importante no confundirlas.

- **PostgreSQL** es el propio servidor, nuestro archivero. Guarda los datos y responde a las preguntas.
- **PostGIS** es un complemento del servidor. Estos complementos se llaman extensiones (en inglés, extension). PostGIS enseña a PostgreSQL a entender puntos, líneas y polígonos. Sin él, el servidor conoce números, texto y fechas, pero no sabe qué son las coordenadas de un apoyo o el contorno de un bosque.

Una extensión se activa en dos pasos. Primero, sus archivos se instalan en el ordenador junto al servidor: es lo que hacemos hoy. Después se activa con un comando SQL en la base de datos donde hace falta; eso lo haremos cuando tengamos nuestra propia base de datos. Es como un diccionario que hemos comprado y puesto en la estantería: ya está en casa, pero empezaremos a usarlo cuando lo abramos.

Usamos **PostgreSQL 18 con PostGIS 3.6**. Todas las respuestas del servidor de este libro se han obtenido con esta versión. En noviembre de 2026 salió PostgreSQL 19, pero es muy nueva, y para aprender necesitamos la versión con la que todo está comprobado.

## La puerta del servidor: el puerto

Hay una palabra nueva sin la que ya no podemos seguir.

El servidor funciona en segundo plano y espera preguntas. Pero ¿cómo lo encuentra el cliente? En un ordenador funcionan muchos programas a la vez, y cada uno que espera visitas recibe su propia puerta con un número. Ese número se llama **puerto**. La puerta de PostgreSQL suele ser la número **5432**.

Cuando conectemos DBeaver con el servidor, le diremos: el servidor está en este mismo ordenador, puerta 5432. Así encuentra el cliente al archivero.

De aquí sale una regla sencilla: en una puerta solo puede trabajar un servidor. Si en el ordenador ya hay otro PostgreSQL que ocupa la puerta 5432, el segundo no puede ponerse ahí. Lo vemos en «Errores posibles».

## En Mac: Postgres\.app

En Mac, lo más sencillo es instalar Postgres\.app. Es una aplicación normal que ya lleva dentro el servidor PostgreSQL y PostGIS. Funciona en cualquier Mac, con procesador Intel o Apple Silicon, desde macOS 10.15.

**1. Lo descargamos.** Abrimos la página de descargas:

```text
https://postgresapp.com/downloads.html
```

Arriba de la página está la versión nueva, Postgres\.app 3.0 con PostgreSQL 19. Esa no la cogemos. Más abajo buscamos la línea **v2.9.7, PostgreSQL 18** y descargamos el archivo `Postgres-2.9.7-18.dmg`, de unos 123 MB. Dentro vienen PostgreSQL 18.7 y PostGIS 3.6.3 [1].

**2. Lo pasamos a Applications.** Abrimos el archivo `.dmg` descargado. En la ventana vemos el icono del elefante de Postgres\.app y la carpeta Applications. Arrastramos el elefante a la carpeta. Así la aplicación queda donde viven todos los programas del Mac y se abre desde allí [5].

**3. Lo abrimos y pulsamos Initialize.** Abrimos Postgres\.app desde la carpeta Applications. La primera vez nos ofrecerá el botón **Initialize**. Lo pulsamos.

¿Qué pasa en ese momento? Postgres\.app crea la carpeta donde el servidor guardará sus datos, coloca en ella unas cuantas bases de datos del sistema y pone en marcha el servidor. En Mac, esa carpeta está aquí:

```text
~/Library/Application Support/Postgres/var-18
```

`~` es nuestra carpeta personal, y `var-18` significa «datos del servidor de la versión 18». Recordamos la ruta para saber dónde está, y no volvemos a entrar: en esa carpeta solo manda el servidor, como el archivero en su almacén.

**4. Miramos la ventana.** Esto es lo que vemos cuando el servidor funciona:

![Fig. 1. Postgres\.app: el servidor funciona, Running (1); los botones Stop y Start (2).](../../images/ch01/01-02-00-postgres-app.png)

Leemos la ventana por partes.

- A la izquierda pone `PostgreSQL 18` y, debajo, `Port 5432 – v18`. Es nuestro servidor: versión 18, puerta 5432.
- En el centro pone **Running**, con una marca verde. Significa que el servidor funciona y espera preguntas.
- A la derecha están los botones **Stop** y **Start**. Stop para el servidor y Start lo vuelve a poner en marcha. Ahora Start está apagado: el servidor ya está en marcha.

Postgres\.app no es el servidor ni un cliente. Es el interruptor y el cuadro de mandos: pone en marcha y para el servidor y muestra en qué estado está. Las preguntas se las haremos a través del cliente, DBeaver.

En Mac no hace falta contraseña: Postgres\.app deja entrar sin contraseña a los programas del mismo ordenador. Pero cuando un programa nuevo se conecta al servidor por primera vez, Postgres\.app nos pide permiso. Lo veremos cuando conectemos DBeaver con el servidor.

## En Windows: el instalador de EDB

En Windows, el servidor se instala con el instalador oficial de la empresa EDB [5]. Describimos este camino según la documentación: no lo hemos recorrido en nuestro ordenador.

1. Abrimos la página `https://www.enterprisedb.com/downloads/postgres-postgresql-downloads` y descargamos PostgreSQL 18 para Windows x86-64.
2. Ejecutamos el instalador. En la ventana **Select Components** lo dejamos todo como está: ya vienen marcados el servidor y Stack Builder, un asistente para instalar complementos.
3. En la ventana **Password** inventamos una contraseña para el usuario `postgres` y **la apuntamos**. `postgres` es el usuario principal del servidor, el que lo puede hacer todo. En Windows, sin esta contraseña DBeaver no se conectará al servidor.
4. El puerto lo dejamos en `5432`, y el idioma (locale), por defecto.
5. En la última ventana dejamos marcada la casilla para abrir **Stack Builder** y pulsamos **Finish**.
6. En Stack Builder elegimos en la lista nuestro servidor PostgreSQL 18, abrimos el apartado **Spatial Extensions**, marcamos PostGIS para PostgreSQL 18 y seguimos la instalación hasta el final. Así los archivos de PostGIS quedan junto al servidor [3].

En Windows, el servidor funciona como un servicio del sistema: arranca solo al encender el ordenador y no tiene una ventana aparte que haga de interruptor.

## En Linux (Ubuntu, Debian)

En Linux, el servidor se instala desde el repositorio oficial de paquetes de PostgreSQL [2]. Este camino también lo describimos según la documentación, sin probarlo en nuestro ordenador. Todos los comandos los ejecutamos en Terminal.

Primero añadimos ese repositorio:

```bash
sudo apt install -y postgresql-common
```

```bash
sudo /usr/share/postgresql-common/pgdg/apt.postgresql.org.sh
```

Lo vemos por partes. `sudo` ejecuta el comando con permisos de administrador; el sistema pedirá la contraseña. `apt install` instala un paquete, y `-y` evita la pregunta «¿seguro que lo instalo?». `postgresql-common` es un paquete pequeño con herramientas comunes de PostgreSQL. El segundo comando ejecuta un script de ese paquete, que añade el repositorio oficial donde están las versiones recientes de PostgreSQL y PostGIS.

Ahora instalamos el servidor y PostGIS:

```bash
sudo apt install -y postgresql-18 postgresql-18-postgis-3
```

Comprobamos que el servidor funciona y en qué puerta espera:

```bash
pg_lsclusters
```

La orden muestra una línea por cada servidor del ordenador: la versión `18`, el nombre `main`, el puerto y el estado `online`. Si en el ordenador ya había otro PostgreSQL y la puerta 5432 está ocupada, el servidor nuevo se pondrá en la siguiente puerta libre, la `5433`. Entonces, en la lección sobre la conexión, en el campo del puerto escribimos `5433`.

`postgresql-18` es el servidor de la versión 18, y `postgresql-18-postgis-3`, PostGIS para él. Después de la instalación, el servidor arranca solo, como un servicio del sistema.

Ponemos una contraseña al usuario principal, `postgres`; DBeaver la necesitará:

```bash
sudo -u postgres psql -c '\password postgres'
```

`sudo -u postgres` ejecuta el comando en nombre del usuario del sistema `postgres`. `psql` es el cliente de línea de comandos: una ventanilla al servidor como DBeaver, pero sin ventanas; las notas se escriben como texto directamente en Terminal. `-c` ejecuta un solo comando y sale. `\password postgres` pone una contraseña al usuario `postgres`; el comando la pedirá dos veces. La apuntamos.

El PostGIS de este repositorio puede ser más nuevo que la 3.6. Para nuestras lecciones no importa.

## Cómo saber que el servidor funciona

Esta es la parte principal de la lección. El servidor no tiene una ventana en la que esté «abierto», como un documento. Entonces, ¿cómo sabemos que está ahí?

- **En Mac** miramos la ventana de Postgres\.app: **Running**, con una marca verde.
- **En Windows y Linux**, el servidor funciona como un servicio y arranca solo al encender el ordenador.

Ahora hacemos un experimento mental. Cerramos la ventana de Postgres\.app con la cruz, sin pulsar Stop. ¿Funciona el servidor? Sí. Solo hemos cerrado el cuadro de mandos; el archivero sigue sentado en su almacén esperando notas. El servidor solo lo para el botón **Stop**.

Después de reiniciar el Mac, conviene abrir Postgres\.app y echar un vistazo: si no pone Running, pulsamos **Start**.

La prueba definitiva la tendremos cuando el servidor responda a nuestra primera nota desde DBeaver.

## Trucos de programador

Apuntamos la versión del servidor y el puerto: PostgreSQL 18, puerto 5432. Cada vez que algo no conecta, lo primero que se comprueba es justo esto: si el servidor funciona y en qué puerta está.

Un solo servidor basta para todo. Dentro de un servidor caben todas las bases de datos que queramos, y para un proyecto nuevo no se instala un servidor nuevo, sino una base de datos nueva. Dos servidores PostgreSQL en un mismo ordenador son una causa frecuente de líos: se pelean por la puerta 5432.

En la carpeta de datos del servidor (`var-18`) no entramos ni tocamos nada. Todo lo que haya que hacer con los datos se hace con comandos, a través del cliente.

## Dato curioso

El símbolo de PostgreSQL es un elefante, y tiene nombre: Slonik [4]. La idea nació en la correspondencia entre los desarrolladores: uno de ellos propuso un animal para el logotipo, preguntó qué tal un elefante y en el mismo mensaje recordó la novela de Agatha Christie *Los elefantes pueden recordar*. Un elefante que no olvida nada es un buen símbolo para un programa que guarda datos durante años.

Por eso Postgres\.app también nos recibe con un elefante.

## Errores posibles

**El puerto 5432 ya está ocupado.** Postgres\.app avisa de que no puede poner en marcha el servidor porque la puerta 5432 está ocupada. Significa que en el ordenador ya funciona otro PostgreSQL, por ejemplo uno instalado antes de otra manera. Primero hay que averiguar de dónde viene y pararlo: dos servidores no caben en la misma puerta.

**En Windows hemos olvidado la contraseña del usuario `postgres`.** Sin ella, DBeaver no se conectará. Lo más sencillo es reinstalar el servidor mientras todavía no tiene nuestros datos, y esta vez apuntar la contraseña.

**En Linux sale `Unable to locate package postgresql-18`.** El sistema no ha encontrado el paquete: el repositorio oficial no se ha añadido. Repetimos los dos primeros comandos y volvemos a instalar el servidor.

**En Linux DBeaver se conecta, pero ve el servidor antiguo.** En el ordenador hay dos PostgreSQL, y el nuevo se ha puesto en la puerta `5433`. Miramos el puerto con la orden `pg_lsclusters` y lo escribimos en la conexión.

## Lo que hemos entendido

El servidor PostgreSQL es un programa sin la ventana de siempre. Funciona en segundo plano, guarda los datos en su carpeta y espera preguntas en la puerta número 5432, el puerto. PostGIS es una extensión que enseña al servidor a entender la geometría; hoy hemos instalado sus archivos, y la activaremos cuando creemos nuestra propia base de datos.

En Mac, el servidor se maneja con Postgres\.app: Running significa que funciona, y Stop y Start son el interruptor. Cerrar la ventana no es parar el servidor. Así se instala y se comprueba un servidor PostgreSQL en cualquier ordenador: solo cambian el programa de instalación y la forma de encenderlo.

## Tres preguntas

**1. ¿En qué se diferencia PostgreSQL de PostGIS?**

:::{dropdown} Respuesta
PostgreSQL es el propio servidor: guarda los datos y responde a las preguntas. PostGIS es una extensión, un complemento del servidor que le enseña a trabajar con puntos, líneas y polígonos. Hoy hemos instalado sus archivos; lo activaremos en nuestra base de datos.
:::

**2. ¿Para qué necesita el cliente saber el número de puerto?**

:::{dropdown} Respuesta
En el ordenador funcionan muchos programas, y cada uno que espera visitas escucha en su propia puerta con número. El puerto le dice al cliente a qué puerta llamar. En PostgreSQL suele ser la 5432.
:::

**3. Hemos cerrado la ventana de Postgres\.app. ¿Podemos hacerle ahora una pregunta al servidor?**

:::{dropdown} Respuesta
Sí. La ventana de Postgres\.app es solo el cuadro de mandos. El servidor sigue funcionando en segundo plano mientras no lo paremos con el botón Stop.
:::

## Calentamiento

Tres ejercicios sobre lo que ya sabemos y que nos servirá en cada nota que escribamos.

**4. ¿De qué tres partes consta una nota que encuentra un número en una tabla, y qué hace cada parte?**

:::{dropdown} Respuesta

`SELECT` dice qué mostrar (qué columna), `FROM` de qué tabla y `WHERE` qué filas tomar (la condición). Por ejemplo: `SELECT incidents FROM calls_112 WHERE …`.
:::

**5. ¿Por qué en la nota se escribe `'Lena'` y no `'LENA'` ni `Lena`?**

:::{dropdown} Respuesta

El texto va entre comillas simples, y el servidor lo compara letra por letra. En los datos el municipio está escrito `Lena`, con la primera letra en mayúscula, así que `'LENA'` no encontrará nada. Y sin comillas, el servidor tomará la palabra por el nombre de una columna.
:::

**6. ¿Con qué se unen las condiciones si la fila tiene que cumplirlas todas a la vez?**

:::{dropdown} Respuesta

Con la palabra `AND`: `WHERE incident_date = '2018-10-28' AND municipality = 'Lena'`. La fila pasa solo si se cumplen todas las condiciones.
:::

## Fuentes

1. Postgres\.app, «Downloads» — https://postgresapp.com/downloads.html (consultado el 12.12.2026).
2. PostgreSQL, «Linux downloads (Ubuntu)» — https://www.postgresql.org/download/linux/ubuntu/ (consultado el 12.12.2026).
3. PostGIS, «Installing PostGIS on Windows» y «Installing PostGIS on Ubuntu» — https://postgis.net/documentation/getting_started/install_windows/ ; https://postgis.net/documentation/getting_started/install_ubuntu/ (consultado el 12.12.2026).
4. PostgreSQL Wiki, «Logo» — https://wiki.postgresql.org/wiki/Logo (consultado el 12.12.2026).
5. *Introduction to PostGIS*, «Installation» — https://postgis.net/workshops/postgis-intro/installation.html (consultado el 20.12.2026).
