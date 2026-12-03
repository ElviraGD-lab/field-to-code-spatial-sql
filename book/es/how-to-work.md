---
title: "Cómo trabajar con este libro"
---

## Qué da este libro

Al final del libro sabemos hacer lo que hace un ingeniero geoespacial que trabaja con una base de datos:

- diseñar las tablas para nuestra tarea y relacionarlas entre sí;
- cargar en la base de datos información de CSV, GeoPackage, shapefile y raster;
- hacer a los datos una pregunta en SQL: seleccionar filas, calcular totales por grupos, unir varias tablas;
- hacer una pregunta espacial en PostGIS: qué está dentro de qué, qué está cerca de qué, cuántos metros y cuántas hectáreas;
- entender por qué una consulta es lenta y acelerarla con un índice;
- montar de nuevo toda la base de datos con un solo comando en cualquier ordenador;
- pasar el resultado a otro sitio: a QGIS, a Python, a un archivo;
- explicar con palabras cualquier decisión propia, a un compañero o en una entrevista de trabajo.

Todo esto lo hacemos sobre una sola base de datos: la línea de 400 kV de Puerto de Pajares, sus 33 apoyos y 34 vanos, y las capas que la rodean.

## Qué no da este libro

El libro no te convierte en administrador de servidores: no tocamos la replicación, las bases de datos en la nube ni el ajuste del rendimiento del servidor. Tampoco entran el cálculo de rutas sobre una red (pgRouting), la topología ni la publicación de mapas en internet.

Tampoco enseña lo que enseñan otros libros de la serie: programación en Python, imágenes de satélite, estadística, LiDAR. Donde hace falta ese conocimiento, nombramos el libro en el que se explica.

Y no es un manual de referencia. De los cientos de funciones de PostGIS tomamos las que necesita nuestra base de datos, pero cada una la vemos hasta el final.

## Qué hay que saber de antemano

Bastan tres cosas.

- Manejar con soltura archivos y carpetas en tu ordenador.
- Conocer QGIS a nivel de usuario: qué es una capa, una tabla de atributos, un sistema de coordenadas.
- Leer inglés sencillo. Los comandos, los nombres de las funciones y los mensajes de error del servidor están en inglés; cada uno lo traducimos y lo explicamos, pero habrá que verlos todos los días.

No hace falta saber de bases de datos, de SQL ni de programación. A trabajar en el terminal también aprendemos desde el primer paso.

## Qué hay que instalar

Todos los programas son gratuitos.

| Programa | Para qué |
|---|---|
| PostgreSQL 18 con la extensión PostGIS 3.6 | el servidor de la base de datos y su parte espacial |
| `psql` | el programa con el que hablamos con el servidor; se instala junto con PostgreSQL |
| Terminal | la ventana donde ejecutamos los comandos |
| VS Code | el editor donde escribimos y guardamos los archivos con el código |
| QGIS | para ver en el mapa las capas de la base de datos |

Más adelante, en sus capítulos, harán falta Python, Docker y DuckDB. No hay que instalarlos de antemano.

Cómo instalarlo y comprobarlo todo se explica en la lección 1.2, por separado para Mac, Windows y Linux. Nosotros trabajamos en Mac; donde los otros sistemas son distintos, se dice en ese mismo punto de la lección. El libro está comprobado con PostgreSQL 18 y PostGIS 3.6.

## Cómo está organizada una lección

Cada lección desarrolla un tema y responde a una pregunta sobre nuestra base de datos. Los apartados van siempre en el mismo orden, para que en cualquier lección sea fácil encontrar lo que se busca.

| Apartado | Qué contiene |
|---|---|
| Dónde nos quedamos | qué hay ahora en la base de datos y qué sabemos hacer ya |
| Qué vamos a hacer | la idea general: qué queremos conseguir y para qué |
| Datos de la lección | qué tomamos, de dónde, cuántas filas, qué licencia |
| Pasos | de uno en uno: el código, la explicación de cada palabra, la respuesta del servidor, qué significa |
| Dato curioso | algo vivo sobre el tema de la lección |
| Trucos de programador | técnicas que ahorran tiempo en el trabajo |
| Términos nuevos | las palabras de la lección con una explicación breve |
| Errores posibles | el mensaje del servidor, la causa, la solución |
| Lo que ya sabemos hacer | lo que ya hacemos por nuestra cuenta y lo que se ha añadido a la base de datos |
| Con tus datos | dónde poner tus archivos y qué debe salir |
| Tres preguntas para pensar | sobre lo más importante de la lección; la respuesta está bajo un botón |
| Tres ejercicios | uno sobre el tema de la lección y dos de repaso; las respuestas están bajo un botón |
| Fuentes | todo lo que hemos usado, con enlaces |

La lección no se apoya en el recuerdo de las lecciones anteriores. Todo lo necesario para entenderla se explica en ella de nuevo: qué significa cada palabra del comando y para qué está ahí. Está hecho así a propósito. Repetir mientras se trabaja es precisamente la forma de recordar.

## Cómo está organizado el código de la lección

En un bloque de código está solo lo que escribimos. Se puede copiar entero y pegar en Terminal o en `psql`. En los bloques no hay signos del indicador: el `%` al principio de la línea de Terminal o el `postgres=#` de `psql` los escribe el propio programa, y no hay que teclearlos. Si copiamos el `%` junto con el comando, Terminal responderá con un error incomprensible.

Lo que responde el ordenador o el servidor se muestra debajo, en un bloque aparte, tras la palabra «Respuesta:». Ese bloque no se copia: lo comparamos con lo que vemos en nuestra pantalla. Cuando importa lo que aparece en pantalla junto con el indicador, el bloque lleva el rótulo «En pantalla:».

Antes de cada bloque se dice dónde hay que escribirlo: en Terminal o en `psql`.

## Cómo estudiar para que salga bien

**Ejecutar cada comando nosotros mismos.** Una consulta leída se olvida; una consulta ejecutada se queda. Después de cada comando comparamos la respuesta del servidor con la que está impresa en la lección. Si coincide, seguimos. Si no coincide, ese es el punto más útil de la lección: hay que encontrar por qué.

**Leer los errores.** El servidor dice casi siempre de forma directa qué no le ha gustado y en qué línea. El apartado «Errores posibles» muestra los más frecuentes.

**Una lección, un archivo.** El código de cada lección lo guardamos en un archivo aparte, en nuestra carpeta. Cómo se hace se muestra en la lección 1.3. Dentro de un mes esos archivos serán un manual de referencia propio.

**No saltarse los ejercicios de repaso.** Dos ejercicios de cada tres vuelven a temas anteriores. Llevan unos minutos, y son justo ellos los que hacen pasar el conocimiento de «lo he leído» a «sé hacerlo».

**Primero pensar, después abrir la respuesta.** Las respuestas están ocultas bajo un botón precisamente para eso.

**Probar con tus datos.** El apartado «Con tus datos» está en todas las lecciones. Sirve cualquier tabla tuya con objetos y coordenadas: sondeos, estacas, postes, parcelas.

**Ir por orden.** Cada lección añade a la base de datos algo sobre lo que se apoya la siguiente.

## Los archivos del libro y qué se puede hacer con ellos

El libro, el código y los datos están en un repositorio abierto: https://github.com/ElviraGD-lab/field-to-code-spatial-sql

| Carpeta | Qué contiene | Licencia |
|---|---|---|
| `book/` | el texto de las lecciones en español y en inglés | CC BY 4.0 |
| `code/` | el código de cada lección: `code/chNN/NN_MM_slug.sql`, el mismo que en la lección y en el mismo orden | Apache-2.0 |
| `data/` | los archivos de datos pequeños que cargan las lecciones y `README.md`, la ficha de los datos | cada conjunto tiene la suya, indicada en la ficha |

El texto se puede usar y adaptar citando a la autora. El código se puede llevar a proyectos propios, también a los de trabajo. Con los datos hay que tener más cuidado: cada conjunto tiene su fuente y su atribución, y todo ello está anotado en `data/README.md`. Por ejemplo, el archivo de los apoyos contiene información de OpenStreetMap y se distribuye con la licencia ODbL.

Los conjuntos grandes no están en el repositorio. En la ficha de los datos se dice de dónde obtener cada uno.

El script de cada lección se ejecuta entero, de arriba abajo. El comando exacto para ejecutarlo en Mac, Windows y Linux está en la propia lección. Si la lección escribe su propio archivo, el script de `code/` es ese mismo archivo, línea por línea, así que el número de línea de un mensaje de error coincide con el de la lección.

## Dónde avisar de los errores

Si hay un error en el texto o el código no funciona, escríbenos con un issue: https://github.com/ElviraGD-lab/field-to-code-spatial-sql/issues/new

Para que podamos resolverlo rápido, indica:

1. el enlace a la lección y el idioma en el que la lees;
2. qué está mal: la frase, el número o la línea de código;
3. cómo debería ser, si lo sabes;
4. si el código no funciona: el comando exacto, el texto completo del error, tu sistema y las versiones de PostgreSQL y PostGIS. Las muestran las consultas `SELECT version();` y `SELECT postgis_full_version();`.

Las correcciones las hacemos nosotros, a partir de estos mensajes: las versiones en español y en inglés salen de un mismo texto y deben seguir siendo iguales. Las preguntas sobre el contenido y las ideas también se pueden enviar así.

## Fuentes

1. Repositorio del libro — https://github.com/ElviraGD-lab/field-to-code-spatial-sql ; normas para avisar de errores: archivo `CONTRIBUTING.md` del repositorio.
2. Ficha de los datos del libro: archivo `data/README.md` del repositorio.
3. Licencias: CC BY 4.0 — https://creativecommons.org/licenses/by/4.0/ ; Apache License 2.0 — https://www.apache.org/licenses/LICENSE-2.0 ; Open Database Licence 1.0 — https://opendatacommons.org/licenses/odbl/1-0/
4. PostgreSQL, versiones con soporte — https://www.postgresql.org/support/versioning/ ; PostGIS — https://postgis.net/ (comprobado el 01.12.2026).
