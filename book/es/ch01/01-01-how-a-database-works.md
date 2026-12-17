---
title: "Lección 1.1. Qué es una base de datos"
---

En esta lección no instalamos nada. Solo nos hace falta el navegador. Vamos a entender una cosa: qué es una base de datos y cómo se habla con ella. Todo lo demás del libro crecerá a partir de esta imagen.

## Primero miramos un archivo normal

Toda la vida trabajamos con archivos: CSV, shapefile, la tabla de un levantamiento. Tomamos nuestro archivo real: las llamadas al 112 Asturias sobre árboles y líneas. Lo abrimos directamente en el navegador:

```text
https://raw.githubusercontent.com/ElviraGD-lab/field-to-code-spatial-sql/main/data/sepa_112_trees_powerlines_2012_2026.csv
```

El navegador mostrará simplemente texto. Un CSV es eso, texto: una línea es un registro, y los valores dentro de la línea están separados por un signo. Aquí es el punto y coma. La primera línea tiene los nombres de las columnas:

```text
Fecha;Concejo;Localidad;Tipo de incidencia;Número de incidencias
```

Fecha, municipio, localidad, tipo de incidencia y cuántas incidencias de ese tipo hubo.

Buscamos en la página un día: el 28 de octubre de 2018, cuando la nieve partía los árboles. La búsqueda en la página es Cmd + F en Mac y Ctrl + F en Windows y Linux. Buscamos:

```text
28/10/2018;Lena;CAMPOMANES
```

Aparecerán tres líneas. Es Campumanes, en el municipio de Lena; en los datos su nombre está escrito como `CAMPOMANES`.

```text
28/10/2018;Lena;CAMPOMANES;Caída de tendido eléctrico o poste;1
28/10/2018;Lena;CAMPOMANES;Caída de árbol;2
28/10/2018;Lena;CAMPOMANES;Árbol o rama sobre vía o vehículo;2
```

En la segunda línea: ese día cayeron árboles en Campumanes, y hay registradas 2 incidencias. Este número será nuestro ejemplo durante toda la lección.

Lo hemos encontrado en un segundo, porque sabíamos qué buscar. Pero ahora imaginemos una pregunta más difícil: ¿qué día, en todos estos años, hubo más incidencias? Para eso hay que recorrer las 32 847 filas, sumar los números por días y comparar los días entre sí. A simple vista es imposible [3].

Y no es el único problema del archivo. El archivo no comprueba nada: en la columna de un número se puede escribir una palabra, y en una fecha, un 31 de febrero, y no dirá nada. El archivo no entiende nada: para él, `28/10/2018` son solo ocho cifras y dos barras; no sabe que es una fecha. Y si dos personas trabajan con el archivo, al cabo de un mes cada una tiene su copia, y nadie sabe cuál es la correcta [4].

Necesitamos a alguien que guarde los datos, los vigile y responda a las preguntas.

## La sala de archivo y el archivero

Imaginemos una sala de archivo. Las carpetas y los registros están en las estanterías, pero nosotros no vamos a las estanterías. Le escribimos al archivero una nota: «Tráigame esto, por favor». Él mismo encuentra lo que hace falta, lo comprueba y nos trae la respuesta.

Una base de datos funciona exactamente igual.

- **El archivero es el servidor.** Un programa que está siempre en marcha y espera preguntas. Nuestro servidor se llama PostgreSQL. No tiene ventana: funciona sin que se vea, en segundo plano. Sus archivos de datos solo los abre él, y por eso puede responder de ellos: comprueba cada registro y no deja que se estropeen los datos.
- **La nota es la consulta.** Se escribe en el lenguaje SQL.
- **La respuesta** vuelve en forma de una tabla pequeña.

Los archivos de la base de datos no los abrimos nunca nosotros mismos, igual que no vamos a las estanterías de la sala de archivo.

## La ventanilla del archivero: el cliente

Para escribir la nota y leer la respuesta hace falta otro programa más. Se llama cliente. El cliente no guarda nada: es solo una ventanilla al servidor [2].

Hay muchos clientes, y todos hablan con el servidor de la misma manera, en SQL:

- **DBeaver**: la ventana en la que los ingenieros escriben consultas y ven las respuestas. Es con el que más trabajaremos.
- **QGIS**: también es un cliente cuando muestra una capa de la base de datos.
- **Python**: un script puede preguntar él solo a la base de datos.
- **psql**: un cliente para la línea de comandos que se instala junto con PostgreSQL.

![Fig. 1. Un servidor y varios clientes. Los clientes hacen preguntas en SQL y muestran las respuestas; el servidor guarda las bases de datos y responde.](../../images/ch01/01-01-a-server-clients.svg)

En una empresa, el servidor suele estar en un ordenador aparte, y los clientes, en las mesas de los ingenieros. Un ingeniero abre una capa en QGIS, una compañera escribe una consulta en DBeaver, y por la noche un script en Python recoge los registros nuevos. Hay tres clientes, pero un solo archivero, y por eso todos tienen los mismos datos. En nuestro caso, el servidor y el cliente estarán en el mismo portátil, pero la conversación no cambia por eso.

## Una nota en SQL

Esta es la nota que devolverá nuestro número, las 2 incidencias «Caída de árbol» en Campumanes el 28 de octubre de 2018:

```sql
SELECT incidents
FROM calls_112
WHERE incident_date = '2018-10-28'
  AND municipality = 'Lena'
  AND locality = 'CAMPOMANES'
  AND incident_type = 'Caída de árbol';
```

Se lee casi como una frase normal. La vemos palabra por palabra.

- `SELECT incidents`: «muestra la columna `incidents`», es decir, el número de incidencias.
- `FROM calls_112`: «de la tabla `calls_112`». Así llamaremos a la tabla de llamadas al 112 cuando la metamos en la base de datos.
- `WHERE`: «donde». Después vienen las condiciones: qué filas necesitamos.
- `incident_date = '2018-10-28'`: la fecha es igual al 28 de octubre de 2018. En SQL la fecha se escribe así: año, mes, día.
- `AND`: «y». La fila tiene que cumplir todas las condiciones a la vez.
- El texto y las fechas van entre comillas simples: `'Lena'`. Así distingue el servidor un valor del nombre de una columna.
- `;` al final es como el punto de una frase: la nota ha terminado.

Los nombres de las columnas en la base de datos los pondremos nosotros, en inglés: `incident_date` en lugar de `Fecha`, `incidents` en lugar de `Número de incidencias`. Con espacios y tildes en los nombres es incómodo trabajar; lo veremos con más detalle en la lección en la que cargaremos el archivo.

¿Qué pasa cuando enviamos la nota? Recorre siempre el mismo camino:

![Fig. 2. El camino de una consulta: del cliente al servidor y de vuelta.](../../images/ch01/01-01-b-query-path.svg)

El cliente envía el texto al servidor. El servidor busca en sus datos y devuelve la respuesta. El cliente nos la muestra. La respuesta tiene siempre forma de tabla:

```text
 incidents
-----------
         2
(1 row)
```

Arriba, el nombre de la columna; debajo de la raya, el valor; abajo, cuántas filas tiene la respuesta. Es el mismo número que encontramos a simple vista. Solo que ahora lo ha encontrado el servidor, por una condición, y con la misma rapidez encontrará cualquier otro entre 32 847 filas.

¿Y si no hay filas que cumplan la condición? Entonces la respuesta estará vacía:

```text
 incidents
-----------
(0 rows)
```

No es un error, es una respuesta honesta: no hay filas así. Pero una respuesta vacía siempre conviene revisarla. Si escribimos `'LENA'` en lugar de `'Lena'`, la respuesta también estará vacía, aunque en Lena sí hubo incidencias. Para el servidor son simplemente textos distintos.

## Cómo encuentra el servidor una fila

Aquí hay una diferencia importante con Excel. En Excel cada fila tiene un número. En una tabla de una base de datos las filas no tienen número, y su orden no significa nada. El servidor encuentra una fila por sus valores: «aquella cuya fecha es tal y cuyo municipio es tal».

**Predicción.** Antes de mirar la tabla de abajo, hagamos nuestra propia estimación: ¿cuántas filas del archivo corresponden solo al día 28 de octubre de 2018: una, decenas o cientos? Una pista: aquel día la nieve rompió árboles por toda Asturias, y solo en Campumanes encontramos tres filas.

Miramos cuántos valores hacen falta para nuestra fila:

| Qué hemos indicado | Cuántas filas cumplen |
|---|---|
| solo la fecha, 28.10.2018 | 227 |
| la fecha y el municipio de Lena | 15 |
| la fecha, Lena y CAMPOMANES | 3 |
| la fecha, Lena, CAMPOMANES y el tipo «Caída de árbol» | 1 |

Si hemos dicho «cientos», la predicción era correcta: en un solo día hay 227 filas. Una fila no es un día, sino una combinación de día, lugar y tipo de incidencia.

Solo los cuatro valores juntos señalan una única fila. Por eso nuestra nota tiene cuatro condiciones. Recordémoslo: la pregunta «¿qué identifica a una fila?» es una de las principales en la organización de cualquier base de datos, y volveremos a ella.


## Encuentra el error

Cada nota de abajo está escrita sin un solo error de lenguaje: el servidor la ejecutará y no dirá ni una palabra. Pero la respuesta no será la que queríamos: el número 2 de incidencias de «Caída de árbol» en Campumanes el 28 de octubre de 2018. Buscamos qué falla y lo corregimos.

**1.** La nota ha devuelto una respuesta vacía `(0 rows)`:

```sql
SELECT incidents
FROM calls_112
WHERE incident_date = '2018-10-28'
  AND municipality = 'LENA'
  AND locality = 'CAMPOMANES'
  AND incident_type = 'Caída de árbol';
```

:::{dropdown} Respuesta
En la condición está `'LENA'` en mayúsculas, y en los datos el municipio está escrito `Lena`. Para el servidor son textos distintos, por eso no ha encajado ninguna fila. Lo corregimos: `municipality = 'Lena'`.
:::

**2.** La nota ha devuelto tres filas en lugar de un número:

```sql
SELECT incidents
FROM calls_112
WHERE incident_date = '2018-10-28'
  AND municipality = 'Lena'
  AND locality = 'CAMPOMANES';
```

:::{dropdown} Respuesta
Falta la cuarta condición, el tipo de incidencia. En Campumanes aquel día hay tres filas, una por cada tipo, y el servidor ha devuelto las tres: `1`, `2`, `2`. Añadimos `AND incident_type = 'Caída de árbol'`.
:::

**3.** La nota ha devuelto una respuesta vacía, aunque el lugar es el correcto:

```sql
SELECT incidents
FROM calls_112
WHERE incident_date = '2018-10-28'
  AND municipality = 'Lena'
  AND locality = 'Campumanes'
  AND incident_type = 'Caída de árbol';
```

:::{dropdown} Respuesta
Campumanes es el nombre del lugar en los mapas, pero en los datos está escrito como `CAMPOMANES`. El servidor compara el texto letra por letra. Lo corregimos: `locality = 'CAMPOMANES'`.
:::

## Práctica

Todavía no tenemos base de datos, así que respondemos razonando, con el archivo en el navegador (búsqueda con Cmd + F o Ctrl + F) y con notas en papel. Las respuestas están al final de la lección.

**4.** Decimos quién es quién en nuestra imagen de la sala de archivo: PostgreSQL, DBeaver, la nota `SELECT …`, QGIS con una capa de la base de datos, un script en Python.

:::{dropdown} Respuesta
PostgreSQL es el servidor (el archivero). DBeaver es un cliente (la ventanilla). La nota `SELECT …` es una consulta en SQL. QGIS con una capa de la base de datos también es un cliente. El script en Python también es un cliente.
:::

**5.** ¿De qué partes se compone la respuesta del servidor que hemos visto en esta lección?

:::{dropdown} Respuesta
Arriba, el nombre de la columna; bajo la raya, los valores; abajo del todo, cuántas filas tiene la respuesta, por ejemplo `(1 row)`.
:::

**6.** ¿Qué devuelve esta nota? Buscamos la respuesta en el archivo.

```sql
SELECT incidents
FROM calls_112
WHERE incident_date = '2018-10-28'
  AND municipality = 'Lena'
  AND locality = 'CAMPOMANES'
  AND incident_type = 'Árbol o rama sobre vía o vehículo';
```

:::{dropdown} Respuesta
Una fila con el valor 2: en el archivo es la línea `28/10/2018;Lena;CAMPOMANES;Árbol o rama sobre vía o vehículo;2`.
:::

**7.** ¿Cuántas filas del archivo cumplen la fecha 28/10/2018, el municipio Lena y el tipo «Caída de árbol» si no indicamos la localidad? Buscamos en el navegador `28/10/2018;Lena;` y contamos las filas de ese tipo.

:::{dropdown} Respuesta
7 filas: CAMPOMANES con 2 incidencias; FRECHA (LA), LLANOS DE SOMERÓN, NAVIDIELLO, PARANA y SAN MARTINO con una cada una; y una fila más con una incidencia.
:::

**8.** En la respuesta a la pregunta 7 hay una fila especial. ¿Por qué?

:::{dropdown} Respuesta
Tiene la localidad vacía: en el archivo no hay nada entre los dos puntos y coma, `28/10/2018;Lena;;Caída de árbol;1`. El lugar de la incidencia no está anotado. Qué hacer con estas filas lo veremos cuando los datos estén en la base de datos.
:::

**9.** ¿Por qué en SQL la fecha se escribe `'2018-10-28'` y no `28/10/2018`, como en el archivo?

:::{dropdown} Respuesta
En SQL la fecha se escribe como año-mes-día y siempre entre comillas simples. Esa forma es la misma en todos los países, y el servidor no confundirá el 10 de octubre con un mes 28.
:::

**10.** ¿Cambia la respuesta si la misma nota no la envía DBeaver, sino un script en Python?

:::{dropdown} Respuesta
No. La respuesta la da el servidor; el cliente solo entrega la nota y muestra la respuesta. El mismo servidor y la misma nota dan la misma respuesta.
:::

**11.** Pasamos a SQL: «muestra el tipo de incidencia de la tabla `calls_112` donde la fecha es el 28 de octubre de 2018, el municipio es Lena y la localidad es CAMPOMANES». ¿Cuántas filas devolverá el servidor?

:::{dropdown} Respuesta
```sql
SELECT incident_type
FROM calls_112
WHERE incident_date = '2018-10-28'
  AND municipality = 'Lena'
  AND locality = 'CAMPOMANES';
```

Tres filas, una por cada tipo de incidencia: «Caída de tendido eléctrico o poste», «Caída de árbol» y «Árbol o rama sobre vía o vehículo».
:::

## Explícalo con tus palabras

Primero respondemos nosotros, en voz alta o en papel, como se lo explicaríamos a un compañero, y luego lo comparamos con la sección «Lo que hemos entendido».

**12.** ¿Qué pasa entre el momento en que pulsamos «ejecutar» en DBeaver y el momento en que aparece la tabla con la respuesta? Lo explicamos sin las palabras «servidor» y «cliente», solo con la sala de archivo y el archivero.

:::{dropdown} Respuesta
Más o menos así: escribimos una nota y la entregamos en la ventanilla de la sala de archivo. El archivero la lee, va él mismo a las estanterías, encuentra las filas que cumplen las condiciones y nos devuelve una pequeña tabla. La ventanilla nos la muestra. Nosotros no vamos a las estanterías.
:::

**13.** ¿En qué se diferencia una fila de una tabla de una base de datos de una fila de Excel?

:::{dropdown} Respuesta
En Excel una fila tiene un número, y se puede encontrar por él. En una tabla de una base de datos no hay números y el orden de las filas no significa nada: el servidor encuentra una fila solo por los valores de sus columnas.
:::

## Lo que hemos entendido

Una base de datos es una sala de archivo con un archivero. El archivero es el servidor PostgreSQL: guarda los datos, los vigila y responde. Hablamos con él a través de un cliente, por ejemplo DBeaver. Las preguntas las escribimos en el lenguaje SQL, y la respuesta llega siempre en forma de tabla. El servidor no encuentra una fila por su número, sino por sus valores.

Una nota `SELECT` solo lee. A la base de datos se le puede preguntar todo lo que queramos: con una pregunta no se estropea.

## Trucos de programador

Los nombres en la base de datos se escriben en minúsculas, y las palabras se unen con guion bajo: `incident_date`, y no `Fecha de incidente`. Sin espacios, tildes ni mayúsculas, los errores son muchos menos.

Si un número tiene unidad de medida, se escribe en el propio nombre de la columna: `height_m`, `area_ha`, `length_km`. Dentro de un año nadie tendrá que adivinar si son metros o pies.

Y la costumbre principal de un ingeniero con experiencia: antes de cambiar o borrar algo, mirar primero con una consulta `SELECT` las filas a las que va a afectar.

## Dato curioso

PostgreSQL nació de un proyecto universitario. El sistema POSTGRES se empezó a construir en 1986 en la Universidad de California en Berkeley, bajo la dirección del profesor Michael Stonebraker. Entonces no tenía el lenguaje SQL. Lo añadieron en 1994 Andrew Yu y Jolly Chen. De ahí viene el nombre actual: Postgres más SQL.

Y entre los primeros usos de POSTGRES, la documentación nombra varios sistemas de información geográfica. Los datos geográficos y esta base de datos se conocen desde el principio [1].

## Errores posibles

Los errores los comunica el propio servidor, y cualquier cliente muestra su texto. Estos son dos de los más frecuentes los primeros días.

**No existe esa tabla.** El servidor dirá:

```text
ERROR:  relation "calls_112" does not exist
```

`relation` es como el servidor llama a una tabla. Significa que nos hemos equivocado en el nombre o que nos hemos conectado a otra base de datos.

**Una respuesta vacía sin una sola palabra.** Hemos escrito `'lena'` en minúsculas y hemos obtenido `(0 rows)`. El servidor no se queja, porque desde el punto de vista de SQL la consulta es correcta. Simplemente, ese texto no está en los datos. Es el error más traicionero, porque nadie avisa de él.

## Tres preguntas

**14. ¿Por qué no abrimos nunca nosotros mismos los archivos de la base de datos, como abrimos un CSV?**

:::{dropdown} Respuesta
Con ellos trabaja solo el servidor. Solo así puede comprobar cada registro, atender a muchos clientes a la vez y responder de que los datos no están estropeados.
:::

**15. QGIS, DBeaver y un script en Python preguntan a la misma base de datos. ¿Por qué los tres tienen los mismos datos?**

:::{dropdown} Respuesta
Porque los tres son clientes de un mismo servidor. Los datos solo los guarda el servidor; los clientes solo hacen preguntas y muestran las respuestas. No hay copias: la verdad es una.
:::

**16. ¿Por qué han hecho falta cuatro condiciones para señalar una fila de la tabla del 112?**

:::{dropdown} Respuesta
El servidor encuentra una fila por sus valores, no por un número. Un mismo día, en un mismo lugar, puede haber varios tipos de incidencias, y en un mismo municipio hay muchas localidades. Solo la fecha, el municipio, la localidad y el tipo juntos señalan una fila.
:::

## Ejercicio

**17.** Buscamos en el archivo cuántas incidencias de «Caída de tendido eléctrico o poste» (un cable o un poste caído) se registraron en Campumanes el 28 de octubre de 2018, y escribimos la nota que devuelve ese número.

:::{dropdown} Respuesta
En el archivo es la línea `28/10/2018;Lena;CAMPOMANES;Caída de tendido eléctrico o poste;1`: una incidencia. La nota:

```sql
SELECT incidents
FROM calls_112
WHERE incident_date = '2018-10-28'
  AND municipality = 'Lena'
  AND locality = 'CAMPOMANES'
  AND incident_type = 'Caída de tendido eléctrico o poste';
```

El servidor devolverá una fila con el valor 1. Solo cambia la última condición: el tipo de incidencia.
:::

## Fuentes

1. PostgreSQL 18 Documentation, «A Brief History of PostgreSQL» — https://www.postgresql.org/docs/18/history.html
2. PostgreSQL 18 Documentation, «Architectural Fundamentals» — https://www.postgresql.org/docs/18/tutorial-arch.html
3. Harvard, CS50's Introduction to Databases with SQL, Lecture 0: Querying — https://cs50.harvard.edu/sql/notes/0/
4. *Introduction to PostGIS*, «Introduction» — https://postgis.net/workshops/postgis-intro/introduction.html

Datos: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» Los números de la lección se han calculado con esta tabla el 10.12.2026.
