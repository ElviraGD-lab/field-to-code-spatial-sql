---
title: "Lección 1.1. Cómo está organizada una base de datos"
---

¿Dónde va a vivir en la base de datos un número real, y cómo se llega hasta él?

Estamos en el principio: no tenemos base de datos y los programas no están instalados. Lo que sí tenemos es un archivo real: las incidencias del servicio 112 Asturias relacionadas con árboles y líneas eléctricas, de 2012 a 2026. Antes de instalar nada, conviene entender dónde se guardan estos datos y cómo se les pregunta después. Todo lo que haremos a partir de ahora (crear tablas, cargar archivos, hacer preguntas) es moverse por un mismo mapa. Cuando tenemos el mapa en la cabeza, los comandos dejan de ser conjuros: sabemos dónde estamos y adónde vamos.

Para que el mapa no sea abstracto, tomamos un número. El 28 de octubre de 2018, el día de la nevada temprana de nieve húmeda, en Campomanes (municipio de Lena) el 112 registró dos incidencias de «Caída de árbol». Ahora ese número está en un archivo. Vamos a seguir cómo vivirá en la base de datos: quién lo guarda, en qué dirección está y cómo se le pide.

Una imagen nos servirá para toda la lección: una base de datos es un archivo con un archivero. Las carpetas y los registros están ordenados en estanterías, pero nosotros no vamos a las estanterías. Le escribimos al archivero una nota («dame esto») y él mismo lo encuentra, lo comprueba y nos trae la respuesta. El archivero es el servidor; la nota, una consulta en el lenguaje SQL.

En esta lección no instalamos nada. Nos bastan el navegador, un lápiz y la cabeza.

## Un número en un archivo

El archivo se llama `sepa_112_trees_powerlines_2012_2026.csv` y está en la carpeta `data/` del repositorio del libro. Es una extracción que el servicio de emergencias de Asturias (SEPA) hizo a petición el 19 de noviembre de 2026: tiene 32 847 filas y dice cuántas incidencias de cada tipo hubo cada día, en qué municipio (concejo) y en qué localidad. Se pueden usar con la atribución «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.», y recordando que son llamadas al 112, no daños comprobados.

Abrimos el archivo directamente en el navegador:

```text
https://raw.githubusercontent.com/ElviraGD-lab/field-to-code-spatial-sql/main/data/sepa_112_trees_powerlines_2012_2026.csv
```

El navegador mostrará simplemente texto. Un CSV es eso, texto: cada línea es un registro y los valores están separados por un signo. Aquí el signo es el punto y coma, y la primera línea tiene los nombres de las columnas:

```text
Fecha;Concejo;Localidad;Tipo de incidencia;Número de incidencias
```

Fecha, municipio, localidad, tipo de incidencia y número de incidencias. Buscamos nuestro día con la búsqueda en la página (Cmd + F en Mac, Ctrl + F en Windows y Linux):

```text
28/10/2018;Lena;CAMPOMANES
```

Aparecerán tres líneas seguidas: tres tipos distintos de incidencias en Campomanes ese día:

```text
28/10/2018;Lena;CAMPOMANES;Caída de tendido eléctrico o poste;1
28/10/2018;Lena;CAMPOMANES;Caída de árbol;2
28/10/2018;Lena;CAMPOMANES;Árbol o rama sobre vía o vehículo;2
```

Nuestro número está en la segunda: «Caída de árbol», 2. Ahora buscamos `28/10/2018;Lena;;`. Aparecerán líneas en las que entre `Lena` y el tipo de incidencia no hay nada: el operador no registró la localidad. En el archivo hay muchas líneas así, y conviene recordarlo: un hueco también es información, y la base de datos tiene que saber tratarlo.

El número lo hemos encontrado en un segundo, porque sabíamos qué buscar. Pero si intentamos hacerle al archivo una pregunta más difícil, enseguida chocamos con sus límites. El archivo no comprueba nada: en la columna de un número se puede escribir una palabra y en una fecha, «31/02/2019», y no dirá nada; el error aparecerá al cabo de un mes en un informe. El archivo no entiende nada: para él, `28/10/2018` son ocho cifras y dos barras; no sabe que es una fecha ni que va después de `27/10/2018`. La pregunta «cuántas incidencias hubo en cada municipio durante el temporal» exige recorrer las 32 847 filas y sumar, y la pregunta «dónde está esto en el mapa» exige además un segundo conjunto, con los límites de los municipios. Y si dos personas trabajan con el archivo, al cabo de un mes cada una tiene su copia y nadie sabe cuál es la correcta.

Así que hace falta alguien que guarde los datos, los entienda y responda a las preguntas. Eso es el servidor de la base de datos.

## Quién guarda los datos: servidor y cliente

El servidor es un programa. En PostgreSQL se llama `postgres`. Está siempre en marcha y espera preguntas. Sus archivos de datos solo los abre él y solo él escribe en ellos; nosotros no tocamos nunca esos archivos, igual que no vamos a las estanterías del archivo. Precisamente por eso el servidor puede cumplir sus promesas: comprobar cada registro, para que no entre una palabra en una columna de números; atender a mucha gente a la vez; no dejar que se estropeen los datos.

Nosotros hablamos con el servidor a través de otro programa: el cliente. El cliente envía la pregunta y muestra la respuesta, y el cliente puede ser cualquier cosa. DBeaver, donde los ingenieros escriben SQL. QGIS, cuando muestra una capa de la base de datos. Un script en Python. O `psql`, un cliente para la línea de comandos que se instala junto con PostgreSQL. La conversación es siempre la misma: el cliente envía una pregunta en SQL y el servidor responde.

![Fig. 1. Un servidor y varios clientes: los clientes hacen preguntas en SQL y muestran las respuestas; el servidor guarda las bases de datos y responde.](../../images/ch01/01-01-a-server-clients.svg)

El servidor y los clientes pueden estar en ordenadores distintos: el servidor, en la sala de servidores de la empresa; los clientes, en las mesas de los ingenieros. En nuestro caso los dos estarán en el mismo portátil, pero la conversación no cambia por eso.

Para que el cliente encuentre el servidor, necesita saber cuatro cosas: en qué ordenador está el servidor (host; el propio ordenador se llama `localhost`), a qué puerta llamar (port; en PostgreSQL suele ser la 5432), quién pregunta (user: de eso depende lo que se le permite) y con qué base de datos trabajamos (database). Esto funciona igual en Mac, Windows y Linux.

Nos ponemos a prueba con tres casos de una semana de trabajo normal. Un ingeniero abre en QGIS la capa de municipios de la base de datos de la empresa. Una compañera escribe una consulta en DBeaver, en su portátil, contra la misma base de datos. Un script en Python recoge de ella cada noche los registros nuevos. ¿Dónde está aquí el servidor y dónde los clientes? Servidor hay uno: el PostgreSQL de la empresa. QGIS, DBeaver y el script son tres clientes. Son distintos, pero preguntan al mismo archivero y, por eso, los tres tienen los mismos datos. Ese es el sentido: clientes hay muchos, pero la verdad es una.

## La dirección de un número

Ahora miramos dentro del servidor. Los datos están ordenados por niveles, como en un buen archivo: edificio, sección, armario, registro, fila, casilla. Para nuestro número quedará así:

```text
server (localhost, port 5432)
└── database: pajares
    └── schema: public
        └── table: calls_112
            ├── row:    incident_date = 2018-10-28, municipality = 'Lena',
            │           locality = 'CAMPOMANES', incident_type = 'Caída de árbol'
            └── column: incidents
                └── value: 2
```

Lo recorremos de arriba abajo. El servidor guarda una o varias bases de datos. Una base de datos es un proyecto aparte, y las bases de datos de un mismo servidor están cerradas unas a otras: al conectarnos a una, vemos solo esa. A nuestra base de datos la llamaremos `pajares`. Dentro de la base de datos hay apartados, los esquemas, como las secciones de un archivo. En cada base de datos nueva ya existe el esquema `public`, y si no nombramos el esquema, todo se crea en él.

Después viene la tabla, un listado de objetos de un mismo tipo. En la tabla `calls_112` estarán los registros del 112 y nada más. Una fila de la tabla es un registro: cuántas incidencias de un tipo hubo un día en un lugar. Una columna es una propiedad común a todas las filas, y la columna no tiene solo un nombre, también un tipo. En `incidents` solo puede haber números enteros; en `incident_date`, solo fechas. Aquí pasa la gran frontera entre una tabla y un archivo: la tabla sabe qué contiene. En el cruce de una fila y una columna está el valor: nuestro número 2.

Los nombres de las columnas en la base de datos los pondremos nosotros, en inglés, en minúsculas y con guion bajo. En los nombres del archivo hay espacios y tildes (`Número de incidencias`), y con esos nombres es incómodo trabajar en SQL: habría que ponerlos entre comillas cada vez. Quedará así: `Fecha` será `incident_date`, de tipo «fecha»; `Concejo`, `municipality`; `Localidad`, `locality` (aquí a veces hay huecos); `Tipo de incidencia`, `incident_type`, y `Número de incidencias`, `incidents`, un número entero.

Y otra diferencia con el Excel de siempre, quizá la más importante. En Excel la fila tiene un número: nuestra fila del archivo es la 9413. En una tabla de una base de datos las filas no tienen número y su orden no significa nada: si no hemos pedido ordenarlas, el servidor tiene derecho a devolver las filas en cualquier orden. Por eso una fila no se encuentra por su posición, sino por sus valores: «aquella cuya fecha es tal y cuyo municipio es tal». La columna se encuentra por su nombre.

Intentamos escribir la dirección completa de nuestro número. El servidor: nuestro ordenador, `localhost`, puerto 5432. La base de datos: `pajares`. El esquema: `public`. La tabla: `calls_112`. La columna: `incidents`. ¿Y la fila?... Aquí está lo interesante. Con la fecha no basta: el 28 de octubre de 2018 hay 227 filas en la tabla. Con la fecha y el municipio tampoco: en Lena, ese día, hay 15 filas. Incluso con la localidad quedan tres filas: los tres tipos de incidencias que vimos en el navegador. Solo los cuatro valores juntos (fecha, municipio, localidad y tipo) señalan una única fila. Recordemos esta observación: la pregunta «por qué reconocemos una fila» es una de las principales en la organización de cualquier base de datos, y volveremos a ella.

## Cómo pedir un número: la consulta

La nota para el archivero se llama consulta (query) y se escribe en el lenguaje SQL. Esta es la consulta que devolverá nuestro número:

```sql
SELECT incidents
FROM calls_112
WHERE incident_date = '2018-10-28'
  AND municipality = 'Lena'
  AND locality = 'CAMPOMANES'
  AND incident_type = 'Caída de árbol';
```

Se lee casi como una frase: «selecciona (`SELECT`) el número de incidencias de (`FROM`) la tabla `calls_112` donde (`WHERE`) la fecha es el 28 de octubre de 2018, y (`AND`) el municipio es Lena, y la localidad es Campomanes, y el tipo es Caída de árbol». `AND` exige que la fila cumpla las cuatro condiciones a la vez. El texto va entre comillas simples: así distingue el servidor el valor `'Lena'` del nombre de una columna. La fecha la escribimos como `'2018-10-28'`, año-mes-día: en SQL es lo habitual, y así la entiende cualquier servidor. El punto y coma del final es como el punto de una frase: el comando ha terminado.

Ponemos la consulta junto a la dirección. `FROM` ha nombrado la tabla; `WHERE`, la fila, y `SELECT`, la columna. ¿Y dónde están el servidor, la base de datos y el esquema? El servidor y la base de datos los elegimos una vez, al conectarnos, y el esquema lo pone el servidor por su cuenta: como no lo hemos nombrado, es `public`.

¿Qué pasa cuando el cliente envía esta consulta? Recorre un camino de cinco pasos:

![Fig. 2. El camino de una consulta: del cliente al servidor y de vuelta.](../../images/ch01/01-01-b-query-path.svg)

El cliente toma el texto de la consulta y lo envía al servidor, a la dirección y el puerto que indicamos al conectarnos. El servidor ejecuta la consulta en la base de datos a la que nos hemos conectado y devuelve la respuesta: una tabla pequeña o un mensaje de error. El cliente muestra la respuesta. Cada pregunta que hacemos a la base de datos, sencilla o complicada, recorre este camino.

El servidor también responderá con una tabla, de una columna y una fila:

```text
 incidents 
-----------
         2
(1 row)
```

Arriba, el nombre de la columna; debajo de la raya, el valor; abajo, cuántas filas tiene la respuesta. Es el mismo número que encontramos a simple vista. La diferencia es que ahora lo ha encontrado el servidor, por una condición, y del mismo modo encontrará cualquier otro entre 32 847 filas. ¿Y si no hay filas así? Preguntamos por el mismo día y el mismo lugar, pero por el tipo «Árbol o rama sobre tendido eléctrico», `'Árbol o rama sobre tendido eléctrico'`. En el navegador no hay una línea así para Campomanes, y el servidor responderá con honestidad con una tabla vacía:

```text
 incidents 
-----------
(0 rows)
```

No es un error. Es una respuesta: no hay filas que cumplan la condición. Pero una respuesta vacía siempre conviene revisarla. Si escribimos `'LENA'` en lugar de `'Lena'`, la respuesta será igual de vacía (para el servidor son textos distintos), aunque en Lena sí hubo incidencias.

La consulta solo pregunta. Pero al servidor no solo se le hacen preguntas, y conviene distinguir desde el primer día cuatro tipos de comandos. Unos describen la organización de la base de datos: crean, modifican y eliminan tablas: `CREATE`, `ALTER`, `DROP`. Otros cambian el contenido: añaden, corrigen y eliminan filas: `INSERT`, `UPDATE`, `DELETE`. Otros reparten permisos, quién puede hacer qué: `GRANT`, `REVOKE`. Y solo los cuartos, las consultas `SELECT`, no cambian nada. De ahí sale una consecuencia sencilla y muy útil: a la base de datos se le puede preguntar todo lo que queramos y sin miedo; con una consulta no se estropea. En cambio, `DROP TABLE calls_112;` borrará la tabla entera, con todas sus filas: esos comandos solo se ejecutan cuando estamos seguros de quererlo.

## Lo que ya sabemos

Un archivo guarda los datos, pero no los entiende ni los comprueba. Una base de datos pone entre nosotros y los datos un servidor, un archivero que guarda, comprueba y responde. Hablamos con él a través de clientes (DBeaver, QGIS, Python), y para conectarse el cliente necesita la dirección, el puerto, el usuario y la base de datos.

Cada valor de la base de datos tiene una dirección completa: servidor → base de datos → esquema → tabla → fila → columna. La columna se encuentra por su nombre y la fila, por sus valores, y a veces para ello hacen falta varias columnas juntas. Una pregunta a la base de datos es una consulta en SQL, y solo lee.

Las palabras que hemos aprendido hoy:

| Comando | Qué hace | Ejemplo |
|---|---|---|
| `SELECT` | qué columnas mostrar en la respuesta | `SELECT incidents` |
| `FROM` | de qué tabla | `FROM calls_112` |
| `WHERE` | qué filas quedarse | `WHERE municipality = 'Lena'` |
| `AND` | une condiciones: tienen que cumplirse todas | `AND locality = 'CAMPOMANES'` |

El texto y las fechas los escribimos entre comillas simples, y el comando lo terminamos con punto y coma.

Y tres cosas que conviene recordar para siempre. Una fila se encuentra por sus valores, no por su número: en una base de datos no existe «la novena fila». `SELECT` es seguro; el cuidado hay que tenerlo con `DROP`, `DELETE` y `UPDATE`. Una respuesta vacía no significa «no existe», sino que es un motivo para revisar la condición.

## Trucos de programador

Antes de ejecutar un comando, conviene mirar a qué base de datos está conectado el cliente. La mitad de los malentendidos de quien empieza son una consulta enviada «a otra base de datos».

Los nombres en la base de datos, en minúsculas y con las palabras separadas por guion bajo: `incident_date`, y no `Fecha de incidente`. Sin espacios, tildes ni mayúsculas, los errores son bastante menos. Y si un número tiene unidad de medida, se escribe en el propio nombre: `height_m`, `area_ha`, `length_km`; dentro de un año no habrá que adivinar en qué está medido.

Y una costumbre que distingue a un ingeniero con experiencia: antes de cambiar o borrar algo, mirar primero con una consulta `SELECT` las filas a las que va a afectar.

## Dato curioso

PostgreSQL nació de un proyecto universitario. El trabajo en el sistema POSTGRES empezó en 1986 en la Universidad de California en Berkeley, bajo la dirección del profesor Michael Stonebraker. Entonces no tenía el lenguaje SQL: lo añadieron en 1994 dos estudiantes de doctorado, Andrew Yu y Jolly Chen. De ahí viene el nombre actual: Postgres más SQL. Y entre los primeros usos de POSTGRES, la documentación nombra varios sistemas de información geográfica, así que los datos geográficos y esta base de datos se conocen desde el principio.

## Errores posibles

Los errores los comunica el propio servidor PostgreSQL, y cualquier cliente muestra su texto. Estos son los más frecuentes los primeros días.

Si la tabla no existe (estamos conectados a otra base de datos o nos hemos equivocado en el nombre), el servidor dirá:

```text
ERROR:  relation "calls_112" does not exist
LINE 1: SELECT incidents FROM calls_112 WHERE municipality = 'Lena';
                              ^
```

`relation` es como el servidor llama a una tabla, y la flecha `^` señala dónde ha tropezado. Comprobamos a qué base de datos estamos conectados y el nombre de la tabla.

Si intentamos llegar a la base de datos vecina escribiendo su nombre delante de la tabla, el servidor se negará: las bases de datos están cerradas unas a otras:

```text
ERROR:  cross-database references are not implemented: "pajares.public.calls_112"
```

Solo hay una salida: conectarnos a la base de datos donde está la tabla.

Si nos equivocamos en el nombre de una columna, por ejemplo escribiendo `incident` en lugar de `incidents`, el servidor no solo señalará el sitio, sino que nos sugerirá qué queríamos decir, probablemente:

```text
ERROR:  column "incident" does not exist
LINE 1: SELECT incident FROM calls_112 WHERE municipality = 'Lena';
               ^
HINT:  Perhaps you meant to reference the column "calls_112.incidents".
```

Por eso los mensajes del servidor hay que leerlos hasta el final, hasta la línea `HINT`.

Y el error más traicionero: aquel del que el servidor no dice nada. Escribimos `'lena'` en minúsculas y obtenemos una respuesta vacía, `(0 rows)`, sin una sola palabra de reproche. Para el servidor, `Lena` y `lena` son textos distintos.

## Términos nuevos

| En español | English | Qué es |
|---|---|---|
| servidor | server | el programa que guarda los datos y responde a las preguntas |
| cliente | client | el programa que hace preguntas al servidor y muestra las respuestas |
| dirección del servidor | host | el ordenador en el que funciona el servidor; el propio ordenador es `localhost` |
| puerto | port | el número con el que el cliente encuentra el servidor; en PostgreSQL suele ser el 5432 |
| base de datos | database | un proyecto independiente en el servidor |
| esquema | schema | un apartado dentro de la base de datos; por defecto, `public` |
| tabla | table | un conjunto de registros de un mismo tipo |
| fila | row | un registro |
| columna | column | una propiedad, con nombre y tipo |
| tipo | data type | qué valores puede guardar una columna: números, fechas, texto |
| valor | value | lo que está en el cruce de una fila y una columna |
| consulta | query | una pregunta al servidor en el lenguaje SQL |

## Con tus datos

Toma cualquier tabla tuya (sondeos, estacas, apoyos, parcelas, un diario de mediciones) y escribe la dirección completa de uno de sus valores: cómo llamarías a la base de datos (`my_project`), a la tabla (en plural: `wells`, `plots`), a la columna (con la unidad, si la tiene: `depth_m`). Y después, lo más interesante: ¿por qué columnas reconoces un registro sin equivocarte? Si para eso tienes que usar muchas columnas, o directamente no te bastan, eso es lo primero en lo que conviene pensar antes de meter los datos en la base de datos.

## Tres preguntas para pensar

**1. ¿Por qué no abrimos nunca nosotros mismos los archivos de la base de datos, como abrimos un CSV?**

:::{dropdown} Respuesta
Porque con ellos trabaja solo el servidor. Solo así puede comprobar cada registro, atender a muchos clientes a la vez y responder de que los datos no están estropeados. Si cualquiera pudiera editar los archivos, ninguna de esas promesas se podría cumplir.
:::

**2. En la consulta no se nombran ni el servidor, ni la base de datos, ni el esquema. ¿Cómo sabe el servidor dónde buscar?**

:::{dropdown} Respuesta
El servidor y la base de datos los elegimos al conectarnos: el cliente se conecta a un servidor y a una base de datos. El esquema lo ha puesto el servidor por su cuenta: si no se nombra, es `public`.
:::

**3. ¿Por qué han hecho falta cuatro columnas para señalar una fila de la tabla del 112?**

:::{dropdown} Respuesta
Una fila se encuentra por sus valores. Un mismo día, en un mismo lugar, puede haber varios tipos de incidencias, y en un mismo municipio hay muchas localidades. Solo la fecha, el municipio, la localidad y el tipo juntos señalan una fila.
:::

## Tres ejercicios

Todavía no tenemos programas, así que los ejercicios son en papel y con el archivo en el navegador.

**1. Busca en el archivo cuántas incidencias de «Caída de tendido eléctrico o poste» (un cable o un poste caído) se registraron en Campomanes el 28.10.2018. Escribe la dirección completa de ese valor y la consulta que lo devuelve.**

:::{dropdown} Respuesta
En el archivo es la línea `28/10/2018;Lena;CAMPOMANES;Caída de tendido eléctrico o poste;1`: una incidencia. Dirección: nuestro ordenador, puerto 5432; base de datos `pajares`; esquema `public`; tabla `calls_112`; la fila en la que la fecha es el 28.10.2018, el municipio Lena, la localidad CAMPOMANES y el tipo Caída de tendido eléctrico o poste; columna `incidents`.

```sql
SELECT incidents
FROM calls_112
WHERE incident_date = '2018-10-28'
  AND municipality = 'Lena'
  AND locality = 'CAMPOMANES'
  AND incident_type = 'Caída de tendido eléctrico o poste';
```

El servidor devolverá una fila con el valor 1.
:::

**2. Clasifica los comandos en los cuatro tipos: `CREATE TABLE`, `SELECT`, `UPDATE`, `GRANT`, `DROP TABLE`, `INSERT`. ¿Cuál de ellos no cambia nada?**

:::{dropdown} Respuesta
La organización de la base de datos la describen `CREATE TABLE` y `DROP TABLE`; el contenido lo cambian `UPDATE` e `INSERT`; los permisos los reparte `GRANT`, y `SELECT` es una consulta. El único que no cambia nada es `SELECT`.
:::

**3. ¿Qué devolverá esta consulta y por qué?**

```sql
SELECT incidents
FROM calls_112
WHERE municipality = 'LENA';
```

:::{dropdown} Respuesta
Una tabla vacía, `(0 rows)`. En los datos el municipio está escrito como `Lena`, y para el servidor `LENA` es otro texto. Aquí la respuesta vacía no significa «en Lena no pasó nada», sino «la condición está mal escrita».
:::

## Fuentes

1. PostgreSQL 18 Documentation, «1.2. Architectural Fundamentals» — https://www.postgresql.org/docs/18/tutorial-arch.html
2. PostgreSQL 18 Documentation, «Managing Databases: Overview» — https://www.postgresql.org/docs/18/manage-ag-overview.html
3. PostgreSQL 18 Documentation, «Data Definition»: «Schemas» y «Privileges» — https://www.postgresql.org/docs/18/ddl-schemas.html ; https://www.postgresql.org/docs/18/ddl-priv.html
4. PostgreSQL 18 Documentation, «A Brief History of PostgreSQL» — https://www.postgresql.org/docs/18/history.html
5. Harvard, CS50's Introduction to Databases with SQL, Lecture 0: Querying — https://cs50.harvard.edu/sql/notes/0/
6. *Introduction to PostGIS*, «2. Introduction» — https://postgis.net/workshops/postgis-intro/introduction.html

Páginas comprobadas el 06.12.2026. Mensajes del servidor: PostgreSQL 18.7.

Datos: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.»
