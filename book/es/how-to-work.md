---
title: "Cómo trabajar con este libro"
---

## Qué obtendremos y qué no

El libro tiene un solo objetivo: que después de leerlo podamos llegar a una empresa y trabajar solos con una base de datos espacial, sin que nadie nos lleve de la mano. Eso significa instalar PostgreSQL con PostGIS, traer a la base de datos información de CSV, shapefile, GeoPackage y raster, diseñar las tablas para la tarea, hacer preguntas a los datos en SQL y PostGIS, comprobar que podemos fiarnos de la respuesta, hacerlo rápido y de forma repetible, y entregar el resultado a QGIS, a un archivo, a Python y a los compañeros. Y saber explicar con palabras cualquier decisión propia, a un compañero o en una entrevista de trabajo.

La base la aprendemos con datos reales y grandes de Asturias: incidencias del 112, municipios, mapa forestal, focos de incendio, carreteras, líneas eléctricas, relieve. Cuando tenemos la base, construimos sobre ella la base de datos del proyecto Pajares: la línea de 400 kV de Puerto de Pajares y todo lo que sabemos de cada uno de sus vanos.

Conviene decir también desde el principio lo que no hay en el libro. No nos convierte en administradores de servidores: no tocamos la replicación, las bases de datos en la nube ni el ajuste fino del servidor. No incluye el cálculo de rutas sobre una red (pgRouting), la topología, la programación dentro de la base de datos (triggers, PL/pgSQL) ni la publicación de mapas en internet. Todo eso se apoya en la misma base y se aprende en el trabajo, cuando haga falta. El libro tampoco enseña lo que enseñan otros libros de la serie (Python, imágenes de satélite, estadística, LiDAR); donde hace falta ese conocimiento, nombramos el libro en el que se explica. Y no es un manual de referencia: de los cientos de funciones de PostGIS tomamos aquellas sin las que no se hace ningún trabajo, pero cada una la entendemos hasta el final.

## Qué hace falta saber antes

Hay que manejar con soltura archivos y carpetas en tu ordenador, conocer QGIS a nivel de usuario (qué es una capa, una tabla de atributos, un sistema de coordenadas) y no tener miedo al inglés sencillo: los comandos, los nombres de las funciones, los botones de los programas y los mensajes del servidor estarán en inglés, y cada uno lo explicaremos. No hace falta saber de bases de datos, de SQL ni de programación.

## Qué instalar

Todos los programas son gratuitos y funcionan en Mac, Windows y Linux.

| Programa | Para qué lo usamos |
|---|---|
| PostgreSQL 18 con PostGIS 3.6 | el servidor de la base de datos y su parte espacial |
| DBeaver Community | el programa de trabajo: aquí escribimos y ejecutamos SQL, vemos las tablas, las relaciones entre ellas y la geometría en el mapa |
| QGIS | vemos en el mapa las capas de la base de datos y comprobamos el resultado |
| `ogr2ogr` (del paquete GDAL) | trae archivos a la base de datos (CSV, shapefile, GeoPackage) con un mismo comando |

Terminal lo necesitaremos solo para dos cosas: traer un archivo a la base de datos y ejecutar el script que monta la base de datos entera. Todo lo demás ocurre en DBeaver. Así se trabaja también en las empresas: las consultas se escriben en un cliente como DBeaver o directamente en QGIS, los archivos se cargan con `ogr2ogr` y la línea de comandos vive en los scripts. Python y Docker harán falta hacia el final del libro; no hay que instalarlos de antemano. Cómo instalarlo todo en cada sistema lo veremos en la lección sobre el puesto de trabajo. El libro está comprobado con PostgreSQL 18 y PostGIS 3.6.

## Cómo es una lección

Cada lección es un tema visto entero. Empezamos por dónde estamos ahora y qué nos falta, y miramos la tarea desde arriba: qué tarea es, para qué sirve en el trabajo y cómo se resuelve en general. Después, la lección avanza por partes. En cada parte primero entendemos cómo funciona la cosa, luego la hacemos con nuestras manos y miramos la respuesta real del servidor, y después acordamos en pocas palabras qué se deduce de ello. Al final de la lección reunimos lo que hemos aprendido, qué comandos hemos aprendido y qué conviene recordar para siempre.

Después vienen unos apartados fijos. Técnicas que ahorran tiempo en el trabajo. Algo vivo sobre el tema de la lección. Los errores más frecuentes, con el texto del mensaje del servidor y cómo salir de ellos. Las palabras nuevas de la lección. Cómo repetir la lección con tus datos. Y tres preguntas para pensar y tres ejercicios: uno sobre el tema de la lección y dos de repaso de lo anterior; las respuestas están ocultas bajo un botón.

Cada lección se apoya en las anteriores y añade algo nuevo. Si hace falta algo de antes, lo recordamos en una frase, y cada palabra del código la explicamos allí donde aparece.

## Cómo es el código

Antes de cada bloque de código se dice dónde escribirlo: en DBeaver, si es SQL; en Terminal, si es un comando para el ordenador. En el propio bloque está solo lo que escribimos, y se puede copiar entero. Al principio de la línea no hay signos como `%` o `$`: los pone el propio programa, y si los copiamos junto con el comando, Terminal responderá con un error incomprensible.

La respuesta del servidor va debajo, en un bloque aparte, tras la palabra «Respuesta:». No se copia: se compara con la nuestra. Donde Windows o Linux se diferencian de Mac, sus variantes están en el mismo sitio, al lado.

## Cómo estudiar para que salga bien

Lo principal es ejecutar cada comando nosotros mismos. Una consulta leída se olvida antes de la noche; una consulta ejecutada se queda. Después de cada comando comparamos nuestra respuesta con la de la lección. Si coincide, seguimos. Si no coincide, ese es el punto más útil de la lección: conviene pararse y buscar por qué. El servidor casi siempre dice de forma directa qué no le ha gustado y dónde; sus mensajes hay que leerlos hasta el final.

El código de cada lección lo guardamos en un archivo `.sql` aparte, en la carpeta de trabajo. Dentro de un mes esos archivos serán un manual de referencia propio, y al final del libro se montará con ellos toda la base de datos.

Los ejercicios de repaso no conviene saltárselos: llevan unos minutos, y son justo ellos los que hacen pasar el conocimiento de «lo he leído» a «sé hacerlo». La respuesta es mejor abrirla después de haber pensado uno mismo. Y si tienes a mano datos propios (sondeos, estacas, apoyos, parcelas), merece la pena probarlos en cada lección: así el conocimiento se vuelve enseguida de trabajo.

## Los archivos del libro

El texto, el código y los datos están en un repositorio abierto: https://github.com/ElviraGD-lab/field-to-code-spatial-sql

| Carpeta | Qué contiene | Licencia |
|---|---|---|
| `book/` | el texto de las lecciones en español y en inglés | CC BY 4.0 |
| `code/` | el código de cada lección, `code/chNN/NN_MM_slug.sql`, el mismo que en la lección | Apache-2.0 |
| `data/` | archivos de datos pequeños y `README.md`, la ficha de los datos | cada conjunto tiene la suya |

El texto se puede usar y adaptar citando la autoría; el código se puede llevar a proyectos propios, también a los de trabajo. Con los datos hay que tener más cuidado: cada conjunto tiene su fuente y su atribución, y todo ello está anotado en `data/README.md`. Los datos del 112 Asturias, por ejemplo, solo se pueden usar con la atribución de la fuente y la fecha de extracción, y los datos de OpenStreetMap se distribuyen con la licencia ODbL. Los conjuntos grandes no están en el repositorio: los descargamos en la propia lección, de la fuente oficial.

## Si encuentras un error

Si hay un error en el texto o el código no funciona, escríbenos con un issue: https://github.com/ElviraGD-lab/field-to-code-spatial-sql/issues/new

Para resolverlo rápido necesitamos el enlace a la lección y el idioma en el que la lees; qué está mal exactamente (la frase, el número o la línea de código); y cómo debería ser, si lo sabes. Si el código no funciona, el comando exacto, el texto completo del error, tu sistema y las versiones de PostgreSQL y PostGIS: las muestran las consultas `SELECT version();` y `SELECT postgis_full_version();`. Las correcciones las hacemos nosotros, para que las versiones en español y en inglés sigan siendo iguales. Las preguntas sobre el contenido y las ideas también se pueden enviar así.

## Fuentes

1. Repositorio del libro — https://github.com/ElviraGD-lab/field-to-code-spatial-sql ; normas para avisar de errores: archivo `CONTRIBUTING.md` del repositorio.
2. Ficha de los datos del libro: archivo `data/README.md` del repositorio.
3. Licencias: CC BY 4.0 — https://creativecommons.org/licenses/by/4.0/ ; Apache License 2.0 — https://www.apache.org/licenses/LICENSE-2.0 ; Open Database Licence 1.0 — https://opendatacommons.org/licenses/odbl/1-0/
4. PostgreSQL, versiones con soporte — https://www.postgresql.org/support/versioning/ ; PostGIS — https://postgis.net/ (comprobado el 01.12.2026).
5. DBeaver Community — https://dbeaver.io/ ; GDAL, `ogr2ogr` — https://gdal.org/programs/ogr2ogr.html (comprobado el 06.12.2026).
