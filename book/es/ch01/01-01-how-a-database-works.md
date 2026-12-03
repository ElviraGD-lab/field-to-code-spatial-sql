---
title: "Lección 1.1. Cómo está organizada una base de datos"
---

¿Dónde está guardada la altura del apoyo N06 y cómo se llega hasta ella?

## Dónde nos quedamos

Estamos en el principio. Todavía no tenemos base de datos y los programas no están instalados. Tenemos los datos de la línea de 400 kV de Puerto de Pajares: un archivo con 33 apoyos. Y tenemos una pregunta cómoda para empezar: ¿qué altura tiene el apoyo N06?

## Qué vamos a hacer

En esta lección no instalamos nada y no escribimos nada. Entendemos cómo está organizado el lugar donde van a vivir nuestros datos y nos dibujamos un mapa: de qué se compone una base de datos y cómo se encuentra en ella un número concreto.

Para que el mapa no sea inventado, nos asomamos a una base de datos ya montada en nuestro ordenador y miramos sus respuestas reales. La nuestra la montaremos nosotros mismos, desde cero.

Para qué le sirve al proyecto: todos los pasos siguientes —crear una tabla, cargar datos, hacer una pregunta— son movimientos por este mapa. Cuando sabes dónde está cada cosa, los comandos dejan de ser conjuros.

## Datos de la lección

| Qué | Valor |
|---|---|
| Archivo | `data/towers.csv` en el repositorio del libro |
| Qué contiene | los apoyos de la línea de 400 kV de Puerto de Pajares, una fila por apoyo |
| Filas | 33 |
| Columnas | 8: `label`, `sections`, `x`, `y`, `ground_z_m`, `height_m`, `slope_deg`, `anchor_candidate` |
| De dónde viene | proyecto Pajares; la posición de los apoyos es de OpenStreetMap, comprobada con la ortofoto y el LiDAR del PNOA |
| Licencia | ODbL 1.0, © OpenStreetMap contributors; «PNOA cedido por © Instituto Geográfico Nacional»; «Obra derivada de MDT02-cob2 2015-2021 CC-BY 4.0 scne.es» |

En esta lección necesitamos cuatro columnas:

- `label`: la etiqueta del apoyo, por ejemplo `N06`. Cada apoyo tiene la suya y las etiquetas no se repiten.
- `ground_z_m`: la altitud del terreno en la base del apoyo sobre el nivel del mar, en metros.
- `height_m`: la altura del propio apoyo, en metros.
- `slope_deg`: la pendiente de la ladera bajo el apoyo, en grados.

## Paso 1. Un número en un archivo

Mientras los datos están en un archivo CSV, encontrar la altura de N06 es fácil: abrimos el archivo, buscamos la fila que empieza por `N06` y contamos hasta la columna que nos interesa.

Para 33 filas y una sola persona, con eso basta. Las dificultades empiezan después. El archivo lo puede abrir y cambiar cualquiera, y nadie comprueba que en la columna de la altura no haya entrado una palabra. Dos personas no pueden editarlo a la vez. Y la pregunta «qué apoyos miden más de 35 metros en este municipio» ya exige dos archivos y trabajo manual.

La base de datos lo resuelve poniendo un programa entre nosotros y los datos.

## Paso 2. Servidor y cliente

Ese programa se llama **servidor**. En PostgreSQL el servidor es un programa de nombre `postgres`. Está siempre en marcha y espera. Solo él abre los archivos con los datos, solo él escribe en ellos. Nosotros no abrimos esos archivos nunca.

Nosotros trabajamos a través de otro programa: el **cliente**. El cliente envía la pregunta al servidor y muestra la respuesta. El cliente puede ser cualquier cosa: `psql`, donde vamos a escribir los comandos; QGIS, cuando muestra una capa de la base de datos; un programa en Python.

El resultado es una conversación:

```text
client (psql, QGIS, Python)  --- question --->  server (postgres)
client                       <--- answer ----   server
```

El servidor y el cliente pueden estar en ordenadores distintos: el servidor en la sala de servidores de la empresa, los clientes en las mesas de los ingenieros. En nuestro caso los dos estarán en un mismo ordenador, el nuestro. La conversación no cambia por eso.

El servidor tiene un número de puerta a la que llaman los clientes: el **puerto**. En PostgreSQL suele ser el 5432. En nuestro ordenador el servidor responde justo en ese.

Esto funciona igual en Mac, Windows y Linux.

## Paso 3. Qué hay dentro del servidor

Dentro del servidor los datos están ordenados por niveles, como en un buen archivo.

```text
server (port 5432)
└── database: spatial_sql
    └── schema: public
        └── table: towers
            ├── row:    label = 'N06'
            └── column: height_m
                └── value: 78.9
```

Lo recorremos de arriba abajo.

El **servidor** guarda una o varias bases de datos.

La **base de datos** (database) es un proyecto aparte. Las bases de datos de un mismo servidor están cerradas unas a otras: cuando nos conectamos a una, vemos solo esa. La nuestra se llamará `spatial_sql`.

El **esquema** (schema) es un apartado dentro de la base de datos, como una carpeta dentro de un proyecto. En cada base de datos nueva ya existe el esquema `public`. Si no nombramos el esquema, la tabla se crea en él. Durante mucho tiempo nos bastará solo con `public`.

La **tabla** (table) es un listado de objetos de un mismo tipo. En la tabla `towers` hay apoyos y solo apoyos.

La **fila** (row) es un objeto. Una fila, un apoyo.

La **columna** (column) es una propiedad común a todos los objetos. La columna tiene nombre y tipo: en `height_m` solo puede haber números.

El **valor** (value) está en el cruce de una fila y una columna.

Ahora la altura del apoyo N06 tiene una dirección completa:

| Nivel | En nuestro caso |
|---|---|
| servidor | nuestro ordenador, puerto 5432 |
| base de datos | `spatial_sql` |
| esquema | `public` |
| tabla | `towers` |
| fila | aquella donde `label` es igual a `N06` |
| columna | `height_m` |

## Paso 4. Una tabla no es una hoja de Excel

Estos son los tres primeros apoyos por orden alfabético y el apoyo N06, tal como los muestra el servidor:

```text
 label | sections | ground_z_m | height_m | slope_deg 
-------+----------+------------+----------+-----------
 A01   | A        |    1423.75 |     30.8 |       1.8
 A02   | A        |    1393.99 |     36.1 |       8.5
 A03   | A        |     1356.3 |     31.5 |       4.6
(3 rows)
```

Y el apoyo N06:

```text
 label | sections | ground_z_m | height_m | slope_deg 
-------+----------+------------+----------+-----------
 N06   | N        |    1139.27 |     78.9 |      10.8
(1 row)
```

Parece una tabla conocida, pero hay una diferencia importante. En una hoja de Excel la fila tiene número: «la sexta fila». En una tabla de una base de datos las filas no tienen número y su orden no significa nada. El servidor puede devolverlas en cualquier orden si no le hemos pedido otra cosa.

Por eso una fila no se encuentra por su posición, sino por un valor. No necesitamos «la sexta fila», sino «la fila donde `label` es igual a `N06`». Para eso hace falta una columna cuyos valores no se repitan.

La columna se encuentra por su nombre. Nos fijamos en cómo se llaman las nuestras: el nombre lleva la unidad de medida. `height_m` es la altura en metros, `slope_deg` es la pendiente en grados. El número 78,9 no dice por sí solo si son metros o pies; el nombre de la columna sí lo dice.

## Paso 5. Qué aspecto tiene una pregunta

La pregunta al servidor se llama **consulta** (query) y se escribe en el lenguaje **SQL**. Esta es la nuestra:

```sql
SELECT height_m
FROM towers
WHERE label = 'N06';
```

La vemos palabra por palabra.

- `SELECT`: «selecciona». Detrás va el nombre de la columna que queremos ver: `height_m`.
- `FROM`: «de». Detrás va el nombre de la tabla: `towers`.
- `WHERE`: «donde». Detrás va la condición con la que el servidor elige las filas: `label = 'N06'`, es decir, «la etiqueta es igual a N06».
- `'N06'` va entre comillas simples porque es un texto y no el nombre de una columna o de una tabla.
- `;` al final es el punto de la frase. Con él el servidor entiende que el comando ha terminado.

Respuesta:

```text
 height_m 
----------
     78.9
(1 row)
```

Arriba está el nombre de la columna, debajo de la raya el valor y entre paréntesis cuántas filas tiene la respuesta. El apoyo N06 mide 78,9 m. Es el apoyo más alto de nuestro tramo, más del doble que sus vecinos.

Comparamos la consulta con la dirección del paso 3. `FROM` ha nombrado la tabla, `WHERE` la fila y `SELECT` la columna. ¿Y dónde están el servidor, la base de datos y el esquema? El servidor y la base de datos los elegimos una sola vez, al conectarnos. El esquema lo pone el servidor por su cuenta: si no se dice otra cosa, es `public`.

También se puede nombrar el esquema de forma explícita. La respuesta es la misma:

```sql
SELECT height_m
FROM public.towers
WHERE label = 'N06';
```

Respuesta:

```text
 height_m 
----------
     78.9
(1 row)
```

## Paso 6. Cuatro tipos de comandos

Todo lo que le vamos a decir al servidor se divide en cuatro tipos. Conviene saber desde el primer día cuáles de ellos son seguros.

| Tipo | Qué hace | Palabras principales | ¿Cambia algo? |
|---|---|---|---|
| definición de la estructura (Data Definition, abreviado DDL) | crea, modifica y elimina tablas | `CREATE`, `ALTER`, `DROP` | sí, la estructura de la base de datos |
| modificación de los datos (Data Manipulation, abreviado DML) | añade, corrige y elimina filas | `INSERT`, `UPDATE`, `DELETE` | sí, el contenido de las tablas |
| consulta (query) | pregunta | `SELECT` | no |
| permisos (privileges) | decide quién puede hacer qué | `GRANT`, `REVOKE` | sí, los permisos de los usuarios |

La consecuencia principal: `SELECT` solo lee. Con una consulta no se puede estropear nada. A la base de datos se le puede preguntar todo lo que queramos y sin miedo.

## Dato curioso

PostgreSQL nació de un proyecto universitario. El trabajo en el sistema POSTGRES empezó en 1986 en la Universidad de California en Berkeley, bajo la dirección del profesor Michael Stonebraker. Entonces no tenía el lenguaje SQL: lo añadieron en 1994 dos estudiantes de doctorado, Andrew Yu y Jolly Chen. De ahí viene el nombre actual: Postgres y SQL.

Y un detalle más, agradable para nosotros: la documentación de PostgreSQL nombra, entre los primeros usos de POSTGRES, varios sistemas de información geográfica. Los datos geográficos y esta base de datos se conocen desde el principio.

## Trucos de programador

- **Mirar dónde estás.** En `psql`, delante de cada comando está escrito el nombre de la base de datos a la que estamos conectados: `spatial_sql=#`. La costumbre de echarle un vistazo antes del comando evita la mitad de los malentendidos.
- **La unidad en el nombre de la columna.** `height_m`, `slope_deg`, `length_m`. Dentro de un año no habrá que adivinar en qué está medido.
- **Nombres en minúsculas y palabras separadas por guion bajo.** `ground_z_m`, y no `GroundZ`. Es lo habitual, y así hay menos errores con las mayúsculas.
- **Primero `SELECT`.** Antes de cambiar algo, un ingeniero con experiencia mira primero con una consulta las filas que va a modificar.

## Términos nuevos

| En español | English | Qué es |
|---|---|---|
| servidor | server | el programa que guarda los datos y responde a las preguntas |
| cliente | client | el programa que hace preguntas al servidor y muestra las respuestas |
| puerto | port | el número con el que el cliente encuentra al servidor en el ordenador; en PostgreSQL suele ser el 5432 |
| base de datos | database | un conjunto de datos independiente en el servidor, un proyecto |
| esquema | schema | un apartado dentro de la base de datos; por defecto, `public` |
| tabla | table | un conjunto de objetos de un mismo tipo |
| fila | row | un objeto |
| columna | column | una propiedad, con nombre y tipo |
| valor | value | lo que está en el cruce de una fila y una columna |
| consulta | query | una pregunta al servidor en el lenguaje SQL |
| SQL | SQL | el lenguaje con el que se habla con una base de datos |

## Errores posibles

Los cuatro casos se han obtenido en nuestro servidor.

**Nos hemos conectado a otra base de datos.** La tabla está en una base de datos y nosotros preguntamos en otra:

```text
ERROR:  relation "towers" does not exist
LINE 1: SELECT height_m FROM towers WHERE label = 'N06';
                             ^
```

`relation` es como el servidor llama a una tabla. Nos dice: aquí no hay ninguna con ese nombre. La flecha `^` señala el lugar. Solución: mirar a qué base de datos estamos conectados y conectarnos a la correcta.

**Intento de mirar en la base de datos vecina.** Las bases de datos están cerradas unas a otras, y el nombre completo con la base de datos no ayuda:

```text
ERROR:  cross-database references are not implemented: "spatial_sql.public.towers"
```

La solución es la misma: conectarnos a la base de datos donde está la tabla.

**Error en el nombre de la columna.** Hemos escrito `height` en lugar de `height_m`:

```text
ERROR:  column "height" does not exist
LINE 1: SELECT height FROM towers WHERE label = 'N06';
               ^
HINT:  Perhaps you meant to reference the column "towers.height_m".
```

El servidor no solo ha señalado el lugar: en la línea `HINT` también nos sugiere qué columna queríamos decir, probablemente. Los mensajes del servidor hay que leerlos hasta el final.

**Error sin mensaje.** Hemos escrito la etiqueta en minúsculas, `'n06'`:

```text
 height_m 
----------
(0 rows)
```

No hay error, pero tampoco hay respuesta: cero filas. Para el servidor, `N06` y `n06` son textos distintos. Es el caso más traicionero, porque el servidor no se queja de nada. La regla: una respuesta vacía es un motivo para revisar la condición, y no para concluir «no hay apoyos así».

## Lo que ya sabemos hacer

- Dar la dirección completa de cualquier valor de la base de datos: servidor → base de datos → esquema → tabla → fila y columna → valor.
- Encontrar una fila por un valor y no por su posición: «la fila donde `label` es igual a `N06`», y no «la sexta fila».
- Leer una consulta sencilla palabra por palabra: `SELECT`, qué columna; `FROM`, de qué tabla; `WHERE`, qué filas.
- Distinguir una consulta que solo lee (`SELECT`) de los comandos que cambian la base de datos (`CREATE`, `INSERT`, `UPDATE`, `DELETE`, `DROP`, `GRANT`).

Esta lección no ha añadido nada ni a la base de datos ni a la ficha del vano: todavía no tenemos una base de datos propia.

## Con tus datos

Toma cualquier tabla tuya: sondeos, estacas, postes, parcelas. Rellena la misma dirección para un valor de esa tabla.

| Nivel | En tu caso |
|---|---|
| servidor | tu ordenador |
| base de datos | el nombre de tu proyecto, en minúsculas, por ejemplo `my_project` |
| esquema | `public` |
| tabla | cómo se llama el tipo de objetos, en plural: `wells`, `plots` |
| fila | ¿por qué columna reconoces el objeto? Sus valores no deben repetirse |
| columna | el nombre de la propiedad con la unidad de medida: `depth_m` |

Si en tus datos no hay una columna con la que reconocer el objeto sin equivocarte, eso es lo primero que conviene arreglar antes de cargarlos en la base de datos.

## Tres preguntas para pensar

**1. ¿Por qué no abrimos nosotros mismos los archivos de la base de datos, como abrimos un CSV?**

:::{dropdown} Respuesta
Porque con ellos trabaja solo el servidor. Así puede comprobar cada registro, atender a muchos clientes a la vez y responder de que los datos no están estropeados. Si cualquiera pudiera editar los archivos, ninguna de esas promesas se podría cumplir.
:::

**2. En la consulta `SELECT height_m FROM towers WHERE label = 'N06';` no se nombran ni el servidor, ni la base de datos, ni el esquema. ¿Cómo sabe el servidor dónde buscar?**

:::{dropdown} Respuesta
El servidor y la base de datos los elegimos antes, al conectarnos: el cliente se conecta a un servidor y a una base de datos. El esquema lo ha puesto el servidor por su cuenta: si no se nombra, es `public`.
:::

**3. ¿Por qué no se puede pedir «la sexta fila de la tabla»?**

:::{dropdown} Respuesta
En una tabla de una base de datos las filas no tienen número ni un orden fijo. La fila se encuentra por un valor: «aquella donde `label` es igual a `N06`». Por eso la tabla necesita una columna cuyos valores no se repitan.
:::

## Tres ejercicios

Todavía no tenemos los programas instalados, así que los tres ejercicios son en papel.

**1. ¿Qué pendiente tiene la ladera bajo el apoyo S04? Escribe la dirección completa de ese valor y la consulta que lo devuelve.**

:::{dropdown} Respuesta
Dirección: servidor, nuestro ordenador, puerto 5432; base de datos `spatial_sql`; esquema `public`; tabla `towers`; la fila donde `label` es igual a `S04`; columna `slope_deg`.

```sql
SELECT slope_deg
FROM towers
WHERE label = 'S04';
```

Respuesta:

```text
 slope_deg 
-----------
      24.7
(1 row)
```

La pendiente es de 24,7°.
:::

**2. Clasifica los comandos en los cuatro tipos: `CREATE TABLE`, `SELECT`, `UPDATE`, `GRANT`, `DROP TABLE`, `INSERT`. ¿Cuál de ellos no cambia nada?**

:::{dropdown} Respuesta
Definición de la estructura: `CREATE TABLE`, `DROP TABLE`. Modificación de los datos: `UPDATE`, `INSERT`. Consulta: `SELECT`. Permisos: `GRANT`. El único que no cambia nada es `SELECT`.
:::

**3. En la tabla del paso 4, busca la altitud del terreno en la base del apoyo A02. ¿Qué palabra de la consulta se encarga de elegir la fila y cuál de elegir la columna?**

:::{dropdown} Respuesta
1393,99 m: la fila donde `label` es igual a `A02`, columna `ground_z_m`. La fila la elige `WHERE`; la columna, `SELECT`.
:::

## Fuentes

1. PostgreSQL 18 Documentation, «1.2. Architectural Fundamentals» — https://www.postgresql.org/docs/18/tutorial-arch.html
2. PostgreSQL Documentation, «Managing Databases: Overview» — https://www.postgresql.org/docs/18/manage-ag-overview.html
3. PostgreSQL Documentation, capítulo «Data Definition», apartados «Schemas» y «Privileges» — https://www.postgresql.org/docs/current/ddl-schemas.html ; https://www.postgresql.org/docs/18/ddl-priv.html
4. PostgreSQL 18 Documentation, «A Brief History of PostgreSQL» — https://www.postgresql.org/docs/18/history.html

Páginas comprobadas el 01.12.2026. Las respuestas del servidor se han obtenido con PostgreSQL 18.6.

Datos de los apoyos: proyecto Pajares; contienen información de OpenStreetMap, © OpenStreetMap contributors (ODbL 1.0); «PNOA cedido por © Instituto Geográfico Nacional». Altitudes del terreno y pendientes: «Obra derivada de MDT02-cob2 2015-2021 CC-BY 4.0 scne.es».
