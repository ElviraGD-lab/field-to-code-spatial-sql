---
title: "Lección 1.3. Cómo es la ventana de DBeaver"
---

Con DBeaver trabajaremos todo el libro, así que hoy vemos con calma cómo está hecho. La idea de la lección: la ventana de DBeaver solo parece llena de botones. En realidad está formada por unas pocas partes, y cada una tiene su función. Cuando sabemos qué hay, dónde y para qué, el programa deja de imponer. La conexión con el servidor y la primera nota las haremos justo después, cuando la ventana ya nos resulte familiar.

## Lo que ya sabemos

**Lo que ya tenemos.** En nuestro ordenador está instalado el servidor PostgreSQL, junto con los archivos de PostGIS. Funciona en segundo plano y espera preguntas en la puerta número 5432, el puerto. El servidor no tiene ventana: se habla con él a través de un cliente, la ventanilla en la que escribimos notas en SQL y leemos las respuestas. La respuesta llega siempre en forma de tabla.

**Lo que aún no podemos hacer.** Hablar con el servidor: todavía no tenemos cliente.

**Lo que haremos hoy.** Instalaremos el cliente, DBeaver, y veremos con calma su ventana: de qué partes está formada y para qué sirve cada una.

## Qué es DBeaver

DBeaver es un programa cliente para bases de datos. En él se escriben notas en SQL, se envían al servidor y se miran las respuestas. Es gratuito (la versión Community), se ve igual en Mac, Windows y Linux, y sabe hablar no solo con PostgreSQL, sino con decenas de bases de datos más: SQLite, MySQL, Oracle, SQL Server y otras. Por eso se ve a menudo en los puestos de trabajo de las empresas: si aprendemos DBeaver una vez, podremos trabajar con cualquier base de datos que nos encontremos en el trabajo.

Retengamos desde ya lo principal: DBeaver no guarda datos. Los datos están en el servidor. DBeaver solo guarda nuestras conexiones (cómo encontrar el servidor) y nuestros textos con notas. Si cerramos DBeaver, el servidor sigue funcionando y los datos se quedan donde están.

## Instalamos DBeaver

**1. Lo descargamos.** Abrimos la página de descargas:

```text
https://dbeaver.io/download/
```

Cogemos **DBeaver Community**, versión 26.3.0 [1]. Todas las capturas del libro están hechas con ella.

**2. Elegimos el archivo para nuestro ordenador.**

- **Mac.** Hay dos archivos: para procesadores Apple Silicon y para Intel. Qué procesador tenemos se ve en el menú Apple → **About This Mac**, en la línea **Chip** (Apple M1, M2…) o **Processor** (Intel).
- **Windows**: el instalador EXE.
- **Linux**: el paquete DEB (Ubuntu, Debian) o RPM (Fedora).

**3. Lo instalamos.** En Mac abrimos el archivo descargado y arrastramos DBeaver a la carpeta Applications: así se instala cualquier programa en Mac. En Windows y Linux lo instalamos como cualquier programa.

**4. Primer arranque.** La primera vez que se abre, DBeaver puede mostrar el asistente de configuración **Configure DBeaver**: unas cuantas páginas con el botón **Next**. En la página del idioma dejamos **English**: así los nombres en pantalla coincidirán con el libro. En la última página desmarcamos la base de datos de prácticas (sample database) y el «consejo del día» (Tip of the day): la base de datos de prácticas no nos hace falta, porque tendremos la nuestra. Lo demás lo dejamos como está. Si el asistente no aparece, no pasa nada: DBeaver abre directamente la ventana principal.

## La ventana entera

Esta es la ventana principal de DBeaver recién instalado. Todavía no hay conexiones, así que mucho está vacío o apagado. La recorremos por números.

![Fig. 1. Ventana principal de DBeaver: título (1), barra de herramientas Toolbar (2), panel Connections (3) con la pestaña vecina Projects (4), panel Files (5), zona de trabajo (6), botones del panel (7), barra de estado (8), búsqueda (9).](../../images/ch01/01-03-01-window-parts.png)

Si hemos trabajado con QGIS, la organización nos resultará conocida. En QGIS, a la izquierda están los paneles Browser y Layers, y en el centro, el mapa. En DBeaver, a la izquierda también hay paneles con listas y en el centro una zona de trabajo, solo que en lugar del mapa ahí se abren pestañas en las que escribimos las notas.

**1. Título de la ventana.** Ahora solo pone `DBeaver 26.3.0`. Cuando empecemos a trabajar, aquí aparecerán el nombre de la conexión y el del archivo con las notas. Así siempre sabemos dónde estamos.

**2. Toolbar, la barra de herramientas.** Una fila de botones para las tareas más frecuentes. De izquierda a derecha:

- **Enchufe con un signo más: New Database Connection**, para crear una conexión con el servidor. Con él empezaremos cuando conectemos DBeaver con el servidor.
- **Tres enchufes apagados**: los botones de conexión, para conectarse al servidor, volver a conectarse y desconectarse. Están apagados porque todavía no hay nada a lo que conectarse.
- **SQL ▾**: abre el editor de notas. Funcionará cuando haya una conexión.
- **Velocímetro: Dashboard**, un panel con gráficos en directo de la carga del servidor. Sin conexión no hay nada que mostrar (lo vemos más abajo).
- **Cubos: Database Tasks**, la lista de tareas que DBeaver sabe hacer por su cuenta (exportar, copiar una base de datos).
- **Candado**: apagado; también tiene que ver con el trabajo con una conexión. Volveremos a él cuando conectemos DBeaver con el servidor.
- **Lupa ▾**: búsqueda.

Los botones no son siempre los mismos: cuando abrimos el editor de notas, en la barra aparecen botones nuevos, propios del editor.

**3. Connections, la lista de conexiones.** Es el panel principal de DBeaver: cada línea es un servidor y una base de datos a los que DBeaver sabe conectarse. Ahora la lista está vacía. La línea **Filter connections by name** busca dentro de la lista; nos servirá cuando haya muchas conexiones. Desde aquí entraremos en la base de datos y veremos cómo está organizada: esquemas, tablas, columnas. (En la documentación de DBeaver este panel se llama Database Navigator; en pantalla, Connections.)

**4. Projects, los proyectos.** Es la pestaña vecina del mismo panel. DBeaver organiza las conexiones y los archivos con notas en proyectos, como en carpetas. Ya tenemos un proyecto, que DBeaver ha creado solo: **General**. Con este proyecto nos basta para todo el libro.

**5. Files, el contenido del proyecto.** El panel que está debajo de Connections muestra qué hay en el proyecto General. Hay cuatro carpetas:

- **Scripts**: aquí guarda DBeaver nuestros archivos con notas. Es la carpeta principal para nosotros.
- **Bookmarks**: marcadores de sitios concretos de la base de datos.
- **Diagrams**: esquemas de las tablas y de las relaciones entre ellas. Nos harán falta más adelante, cuando tengamos varias tablas.
- **Dashboards**: paneles de gráficos guardados. En el libro no los necesitaremos.

La columna **DataSource** dirá a qué conexión pertenece cada archivo.

**6. Zona de trabajo.** Es la parte más grande de la ventana. Ahora está vacía, y DBeaver muestra en ella las combinaciones de teclas más frecuentes. Por ejemplo, **New Database Connection ^⇧N**: el signo ^ es la tecla Control, y ⇧, Shift. Cuando abramos el editor, aquí aparecerá una pestaña para las notas y, debajo, las respuestas del servidor.

**7. Botones del panel.** Cada panel tiene dos botones a la derecha de su título. **—** minimiza el panel, y **□** lo amplía a toda la ventana; si lo pulsamos otra vez, vuelve a su sitio. La cruz de la pestaña cierra el panel.

**8. Barra de estado.** `CET` es la zona horaria del ordenador, y `en`, el idioma. Cuando nos conectemos a una base de datos, aquí aparecerá información sobre la conexión.

**9. Búsqueda**, arriba a la derecha: otra entrada a la búsqueda de DBeaver.

## Experimento: pulsamos un botón

La mejor manera de entender cómo funciona un programa es con las manos. Pulsamos dos botones de la barra de herramientas y vemos qué pasa.

Pulsamos el **velocímetro** (Dashboard). DBeaver responde con una ventana:

![Fig. 2. Dashboard sin conexión: «Cannot open dashboard - no database connection selected.».](../../images/ch01/01-03-02-dashboard-no-connection.png)

«Cannot open dashboard - no database connection selected.» significa «no puedo abrir el panel: no hay ninguna conexión seleccionada». No es una avería, sino una respuesta honesta: los gráficos necesitan un servidor, y todavía no hay conexión. Pulsamos **OK**.

Pulsamos los **cubos** (Database Tasks). En la ventana aparece un panel nuevo:

![Fig. 3. Panel Database Tasks: a la izquierda, las tareas (Name, Last Run, Last Result, Type); a la derecha, cuándo se ejecutaron y con qué resultado.](../../images/ch01/01-03-03-database-tasks.png)

No hemos creado ninguna tarea, así que las tablas están vacías. Ese trabajo lo haremos con comandos: es más claro y fácil de repetir. Cerramos el panel con la cruz de la pestaña **Database Tasks**.

Qué hemos aprendido con el experimento: muchos botones abren paneles o ventanas nuevos. Así no se rompe nada. Si aparece algo que sobra, se cierra con la cruz de su pestaña y la ventana vuelve a quedar limpia. Y si hemos cerrado sin querer un panel que necesitamos, se recupera desde el menú **Window** de la barra superior de la pantalla:

![Fig. 4. Menú Window: los paneles Connections, Projects, Files, Database Tasks; debajo, Show View, Customize Perspective, Reset Perspective, Preferences.](../../images/ch01/01-03-04-window-menu.png)

En el centro del menú aparecen los paneles. Llevan una marca los que están abiertos ahora: en nuestro caso, **Connections** y **Files**. Un clic en un panel sin marca lo vuelve a abrir. **Show View** lleva a la lista completa de paneles de DBeaver [2]. Y **Reset Perspective** devuelve toda la ventana a como estaba recién instalada, por si nos hemos liado del todo con los paneles.

## Dos ajustes antes de la primera nota

DBeaver tiene cientos de ajustes, pero ahora nos hacen falta dos. Los dos van de lo mismo: que el texto en pantalla se vea como en el libro y que el programa no estorbe al escribir.

**1. Abrimos la configuración.** En Mac, en la barra superior de la pantalla, a la izquierda, el menú **DBeaver → Settings**. En Windows y Linux, el menú **Window → Preferences**. Se abre la ventana **Preferences**, con un árbol largo de apartados a la izquierda. No hace falta buscar a ojo: para eso está el campo de búsqueda de arriba.

**2. Las palabras SQL, en mayúsculas.**

1. En el campo de búsqueda escribimos `keyword`. El árbol se reduce a unas pocas líneas.
2. Elegimos **Formatting** (dentro de **SQL Editor**).
3. En la línea **Keyword case** elegimos **Upper**.
4. Pulsamos **Apply**. La ventana no la cerramos.

![Fig. 5. Búsqueda de keyword (1), apartado Formatting (2), Keyword case: Upper (3), Apply (4).](../../images/ch01/01-03-05-pref-keyword.png)

Qué hemos hecho: le hemos dicho a DBeaver que las palabras del lenguaje SQL se escriben en mayúsculas. Cuando DBeaver da formato él mismo al texto de una nota, sigue este ajuste. Al servidor le da igual, pero a nosotros nos resulta más fácil leer: las palabras del lenguaje SQL se ven enseguida y no se confunden con los nombres de las tablas y las columnas. En el ejemplo que hay debajo de los ajustes se ve cómo queda.

**3. Sugerencias, solo cuando las pedimos.**

1. Borramos `keyword` y escribimos en la búsqueda `completion`.
2. Elegimos **Code Completion** (dentro de **SQL Editor**).
3. Desmarcamos la casilla **Enable auto activation**.
4. Pulsamos **Apply and Close**.

![Fig. 6. Búsqueda de completion (1), apartado Code Completion (2), casilla Enable auto activation desmarcada (3), Apply and Close (4).](../../images/ch01/01-03-06-pref-completion.png)

Qué hemos hecho: mientras escribimos, DBeaver ya no saca por su cuenta la lista de sugerencias. A quien empieza, esas sugerencias le estorban: saltan a mitad de una palabra, y un Enter sin querer mete en el texto lo que no es. Cuando nos haga falta una sugerencia, la pedimos nosotros con **Control + Space** (Control y la barra espaciadora).

## Trucos de programador

Si la ventana se ve rara (un panel ha desaparecido o se ha estirado), no hay que buscarlo a ojo. El menú **Window** conoce todos los paneles y recupera cualquiera, y **Window → Reset Perspective** devuelve toda la ventana a su aspecto inicial.

El ajuste que buscamos se encuentra más fácilmente con la búsqueda de la ventana **Preferences**, por una sola palabra en inglés: `keyword`, `completion`, `font`. Así se encuentra un ajuste en segundos, aunque no sepamos en qué apartado está.

Conviene aprenderse las combinaciones de teclas que DBeaver muestra en la zona de trabajo vacía. Trabajar con el teclado es más rápido que buscar botones con el ratón.

## Dato curioso

DBeaver empezó en 2010 como el proyecto personal de un programador que después sería director técnico de la empresa DBeaver. Entonces estaba de moda poner a los proyectos nombres de animales, y en el nombre apareció un castor [3]. Así que en nuestro puesto de trabajo viven dos animales: el elefante de PostgreSQL guarda y recuerda, y el castor de DBeaver construye.

## Errores posibles

**Hemos cerrado el panel Connections.** La lista de conexiones ha desaparecido. La recuperamos con el menú **Window → Connections**.

**Hemos pulsado un botón y ha salido una ventana de error con «no database connection selected».** No es una avería: el botón necesita una conexión, y todavía no la hay. Pulsamos **OK** y seguimos.

## Lo que hemos entendido

DBeaver es un cliente: solo guarda las conexiones y nuestras notas, y los datos viven en el servidor. La ventana de DBeaver está formada por partes. Arriba, la barra de herramientas **Toolbar**. A la izquierda, **Connections** (la lista de conexiones, con la pestaña vecina **Projects**) y **Files** (las carpetas del proyecto, de las que la principal es **Scripts**). En el centro, la zona de trabajo, donde se abrirá el editor de notas. Abajo, la barra de estado. Los botones de conexión están apagados mientras no hay conexión. Los paneles que sobran se cierran con la cruz, los que necesitamos se recuperan desde el menú **Window**, y **Window → Reset Perspective** devuelve la ventana a su aspecto inicial. Las ventanas de otros clientes de bases de datos están hechas igual: una lista de conexiones, un editor de notas y la respuesta en forma de tabla.

## Tres preguntas

**1. ¿Qué guarda DBeaver y qué guarda el servidor?**

:::{dropdown} Respuesta
DBeaver guarda las conexiones (cómo encontrar el servidor) y nuestros archivos con notas. Los datos los guarda el servidor PostgreSQL. Si cerramos DBeaver, los datos siguen en el servidor.
:::

**2. ¿Por qué ahora los botones de conexión y el candado de la barra de herramientas están apagados?**

:::{dropdown} Respuesta
Necesitan una conexión: conectarse, reconectarse, desconectarse, hacer la conexión de solo lectura. Todavía no hay conexión, así que no tienen con qué trabajar. Está activo el botón New Database Connection, justo aquel con el que empieza todo.
:::

**3. ¿Dónde guardará DBeaver nuestros archivos con notas?**

:::{dropdown} Respuesta
En el proyecto General, en la carpeta Scripts. Se ve en el panel Files.
:::

## Calentamiento

Tres ejercicios sobre lo que ya sabemos y que nos servirá en cada trabajo futuro.

**4. ¿En qué puerta, en qué puerto, espera preguntas el servidor PostgreSQL, y para qué necesita el cliente saber ese número?**

:::{dropdown} Respuesta

Normalmente, en el 5432. En un ordenador hay muchos programas que esperan visitas, y cada uno tiene su puerta con un número. El puerto le dice al cliente a qué puerta llamar.
:::

**5. ¿Cómo sabemos que el servidor funciona, en Mac y en Linux?**

:::{dropdown} Respuesta

En Mac, en la ventana de Postgres\.app, el servidor aparece como **Running**. En Linux, el comando `pg_lsclusters` en Terminal muestra la línea del servidor con la versión, el puerto y el estado `online`.
:::

**6. Escribimos una nota que devuelva el número de incidencias «Caída de árbol» en Campumanes el 28 de octubre de 2018.**

:::{dropdown} Respuesta

```sql
SELECT incidents
FROM calls_112
WHERE incident_date = '2018-10-28'
  AND municipality = 'Lena'
  AND locality = 'CAMPOMANES'
  AND incident_type = 'Caída de árbol';
```

El servidor devolverá una tabla de una fila y una columna: 2. Hacen falta las cuatro condiciones: la fecha, el municipio, la localidad y el tipo juntos señalan una sola fila.
:::

## Fuentes

1. DBeaver, «Download» — https://dbeaver.io/download/ (consultado el 12.12.2026).
2. DBeaver Documentation, «Application Window Overview» y «Views» — https://dbeaver.com/docs/dbeaver/Application-Window-Overview/ ; https://github.com/dbeaver/dbeaver/wiki/Views (consultado el 13.12.2026).
3. DBeaver, «How DBeaver Got Its Name: Story Behind The Scenes» — https://dbeaver.com/2024/10/24/how-dbeaver-got-its-name-story-behind-the-scenes/ (consultado el 12.12.2026).
