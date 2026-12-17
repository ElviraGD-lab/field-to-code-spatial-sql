---
title: "Lección 2.2. Primeras preguntas"
---

En la lección 2.1, la tabla de llamadas al 112 llegó entera a la base de datos. Ahora aprendemos a hacerle preguntas. Para eso, la nota `SELECT` tiene varias partes, y cada una se encarga de lo suyo:

- `SELECT`: qué columnas mostrar;
- `FROM`: de qué tabla;
- `WHERE`: qué filas coger;
- `ORDER BY`: en qué orden ponerlas;
- `LIMIT`: cuántas filas mostrar.

Las iremos añadiendo de una en una. Al final de la lección preguntaremos a la tabla por un suceso real, el 28 de octubre de 2018 en Lena, y veremos dónde puede responder mal la tabla aunque no haya ni un solo error.


## Calentamiento

Respondemos nosotros, sin pista; las respuestas están al final de la lección.

**1.** ¿Qué dos números de control demostraron que el archivo del 112 se había cargado completo?

:::{dropdown} Respuesta
32 847 filas y 35 461 incidencias, la suma de la columna `numero_incidencias`.
:::

**2.** ¿Qué cuenta `count(*)` y qué calcula `sum(numero_incidencias)`?

:::{dropdown} Respuesta
`count(*)` cuenta filas; `sum(numero_incidencias)` suma los valores de la columna en todas las filas.
:::

**3.** ¿Qué nota ejecutamos la primera en cada base de datos nueva y qué respuesta esperamos?

:::{dropdown} Respuesta
`SHOW server_encoding;`; esperamos `UTF8`.
:::

**4.** ¿Por qué hicieron falta cuatro condiciones a la vez para señalar una fila de la tabla del 112?

:::{dropdown} Respuesta
El servidor encuentra una fila por sus valores. Un mismo día, en un mismo lugar, hay varios tipos de incidencia, y un municipio tiene muchas localidades, así que solo la fecha, el municipio, la localidad y el tipo juntos señalan una fila.
:::

## Una hoja nueva

En **Connections** seleccionamos la conexión **pajares** y después **SQL ▾ → New SQL script**. Arriba de la hoja tiene que poner `<pajares>`. Todas las notas de esta lección las escribimos en la misma hoja, cada una en una línea nueva.

## Primer vistazo: `*` y `LIMIT`

```sql
SELECT * FROM calls_112_raw LIMIT 5;
```

`*` detrás de `SELECT` significa «todas las columnas». `LIMIT 5` significa «muestra solo cinco filas». Sin él, DBeaver empezaría a traer la tabla entera en partes de 200 filas. ¿Cuántas columnas tendrá la respuesta y cómo se llamarán? Cinco, con los nombres que les dimos al cargarlas. `⌘↩`:

![Fig. 1. La nota (1); el panel Value (2) ha ocupado el sitio de la derecha y la quinta columna se ha salido por el borde; han llegado 5 filas (3).](../../images/ch02/02-02-01-select-star.png)

Hay cinco columnas, pero en pantalla se ven cuatro: a la derecha, el panel **Value** ha ocupado su sitio, y la quinta columna, `numero_incidencias`, se ha salido por el borde. Debajo de la tabla hay una barra de desplazamiento para mover la respuesta a la derecha. Abajo a la derecha está el número 5: las filas que han llegado.

Han llegado las cinco primeras filas del archivo, del 15/06/2012 al 25/07/2012. Y aquí hay un detalle importante. **Si no se pide expresamente, SQL no promete ningún orden de las filas** [1]: el servidor las entrega como le resulta más cómodo leerlas. Ahora ha coincidido con el orden del archivo porque la tabla acaba de cargarse, pero no podemos fiarnos de eso. Cómo pedir un orden lo veremos un poco más abajo.

## Solo las columnas necesarias

El asterisco va bien para echar un vistazo rápido a una tabla. Pero normalmente no hacen falta todas las columnas, y entonces, en lugar de `*`, las enumeramos separadas por comas. Escribimos la segunda nota en una línea nueva:

```sql
SELECT fecha, concejo, numero_incidencias FROM calls_112_raw LIMIT 5;
```

Ahora la hoja tiene dos notas. Las notas se separan con punto y coma, y `⌘↩` ejecuta la que tiene el cursor. Ponemos el cursor en la segunda línea y ejecutamos:

![Fig. 2. La segunda nota (1); los iconos de tipo en las cabeceras, A-Z para texto y 123 para números (2); la línea de resumen (3).](../../images/ch02/02-02-02-select-columns.png)

Hay tres columnas, y aparecen **en el orden en que las hemos enumerado**. `numero_incidencias` es la quinta en la tabla y la tercera en la respuesta. El orden de las columnas de la respuesta lo decide `SELECT`, no la tabla.

Los iconos de las cabeceras muestran el tipo de la columna: `A-Z` es texto, y `123`, número. Por eso los números van alineados a la derecha y el texto a la izquierda. `fecha` también lleva `A-Z`: para la base de datos, nuestra fecha todavía es solo texto. Lo corregiremos en la lección 2.3.

Abajo está la línea de resumen: `5 row(s) fetched - 0.002s`.

Las notas anteriores no las borramos. La hoja se convierte en un cuaderno con todas las preguntas de la lección, y cualquiera de ellas se puede repetir poniendo el cursor en ella.

## Elegimos filas: `WHERE`

Hasta ahora elegíamos columnas. Ahora elegimos filas. Para eso está `WHERE` («donde»): detrás se escribe una condición, y el servidor se queda solo con las filas para las que se cumple.

¿Cuántas filas tiene la tabla del 28 de octubre de 2018, el día de la nevada del prólogo?

```sql
SELECT count(*) FROM calls_112_raw WHERE fecha = '28/10/2018';
```

- `WHERE fecha = '28/10/2018'` significa «solo las filas en las que `fecha` es igual a `28/10/2018`».
- El valor va entre **comillas simples**: así se escribe el texto en SQL. Las comillas dobles son para los nombres de tablas y columnas.
- El texto se compara letra por letra. `'28/10/2018'` se encontrará, pero `'28/10/18'` o `'2018-10-28'` no: en el archivo, la fecha está escrita justo así.

Ahora `count(*)` no cuenta toda la tabla, sino solo las filas que han pasado por `WHERE`. Primero se filtra y después se cuenta.

![Fig. 3. El filtro por fecha (1) y la respuesta: 227 filas (2).](../../images/ch02/02-02-03-where-count.png)

227 filas en un solo día. ¿Es mucho o poco? Por ahora solo sabemos contar las filas de un día, y todavía no podemos compararlo con los demás. En la lección 3.3, «Totales por grupos», veremos cómo contar las filas de cada día a la vez y encontrar los días más duros.

La columna de la respuesta se llama `count`: no le hemos dado nombre con `AS`, y el servidor la ha llamado como la función.

## Dos condiciones: `AND`

Concretamos la pregunta: ¿qué pasó ese día en el municipio de Lena, al que pertenece Campumanes? Necesitamos las filas en las que se cumplen **las dos** condiciones, y para eso está `AND` («y»):

```sql
SELECT * FROM calls_112_raw WHERE fecha = '28/10/2018' AND concejo = 'Lena';
```

`AND` deja pasar una fila solo si se cumplen la primera condición y la segunda. Nos fijamos en `'Lena'`: así están escritos los municipios en el archivo, con mayúscula inicial. Las localidades de la columna `localidad` están en mayúsculas: `CAMPOMANES`. Con `'LENA'` aquí no encontraríamos nada.

![Fig. 4. Dos condiciones con AND (1); las filas de Campumanes (2); una caída de cable o poste (3); han llegado 15 filas (4).](../../images/ch02/02-02-04-where-and.png)

Son 15 filas, y en tres de ellas pone `CAMPOMANES`. Una de ellas es `Caída de tendido eléctrico o poste`. Son justo los registros que necesitamos para la pregunta sobre los árboles y las líneas. Pero el registro solo dice qué cayó, no por qué: si fue un árbol, la tabla no lo dice.

Ahora, algo importante sobre cómo está organizada esta tabla. **Una fila no es una llamada.** Una fila es una combinación de «día + municipio + localidad + tipo de incidencia», y en `numero_incidencias` está cuántas incidencias de ese tipo hubo. La fila 3 de la figura significa cuatro casos de «Árbol o rama sobre vía o vehículo» en Lena sin localidad indicada. Por eso aquí hay 15 filas, pero más incidencias. A la pregunta «cuántas incidencias hubo» responde la suma de la columna `numero_incidencias`, no el recuento de filas. Por eso, al cotejar la tabla con la fuente, hacen falta los dos números: `count(*)` y `sum()`. Y una advertencia de la descripción de los datos: un mismo caso puede aparecer en varias filas, así que la suma es el número de incidencias registradas, no el de casos distintos.

## El orden: `ORDER BY`

El orden de las filas se pide con `ORDER BY` («ordenar por»). Buscamos las filas con más incidencias de toda la tabla:

```sql
SELECT * FROM calls_112_raw ORDER BY numero_incidencias DESC LIMIT 5;
```

- `ORDER BY numero_incidencias` significa «ordena las filas por el número de incidencias».
- `DESC` (descending, «descendente») significa «de mayor a menor». Sin él, las filas irían en orden ascendente: es el orden por defecto, `ASC` [2].
- `LIMIT 5` ahora significa «las cinco primeras **después** de ordenar». Por eso el orden de las partes de la nota es estricto: `SELECT … FROM … WHERE … ORDER BY … LIMIT`.

![Fig. 5. Orden descendente (1): 19, 13, 12, 10, 9 (2).](../../images/ch02/02-02-05-order-by.png)

En primer lugar está el 03/11/2019 en Gijón: 19 incidencias de «Caída de árbol» en una sola fila.

Arriba del todo están las ciudades grandes, Gijón y Avilés. Es un recordatorio de la naturaleza de los datos: la tabla cuenta **llamadas al 112**, no daños. Donde hay más gente y más calles con árboles, hay más llamadas. Para Pajares no importa la ciudad, sino la ladera de montaña bajo la línea, y allí una sola incidencia puede pesar más que diez en una ciudad.

## Cuando los valores son iguales

El valor 9 aparece una sola vez en la tabla, así que nuestras cinco filas están bien definidas. Pero el valor 8 aparece en tres filas. Si pidiéramos `LIMIT 6`, la sexta sería una de esas tres, y el servidor no promete cuál [1]. Hoy puede ser una y, después de cambios en la tabla, otra.

Para que la respuesta no dependa del azar, se añade una segunda clave de ordenación:

```sql
SELECT * FROM calls_112_raw ORDER BY numero_incidencias DESC, fecha LIMIT 6;
```

Primero las filas se ordenan por el número de incidencias y, si el número es igual, por la segunda columna. Ahora la sexta será siempre la fila del 02/11/2023 de Gijón. Nos fijamos en algo raro: el 21/12/2019 es anterior, pero ha quedado detrás. Nuestra fecha es texto, y el texto se ordena por los primeros caracteres: `02` va antes que `21`. Volveremos a esto en la lección 2.3.

## No hay valor: `NULL`

Nos queda ocuparnos de las celdas vacías de `localidad` que vimos desde el principio. En SQL, para «no hay valor» existe una palabra especial, **`NULL`**. No es un cero ni una cadena vacía, sino una marca: aquí no hay nada escrito, el valor es desconocido.

`NULL` no se puede comprobar con el `=` normal. Comparar con algo desconocido da también un resultado desconocido, no un «sí» ni un «no» [3], y esa fila no pasará por `WHERE`. Por eso, para `NULL` hay una comprobación propia, `IS NULL` («es nulo»):

```sql
SELECT count(*) FROM calls_112_raw WHERE localidad IS NULL;
```

**Predicción.** ¿Cuántas filas esperamos? Hemos visto muchas celdas vacías.

![Fig. 6. La comprobación IS NULL (1), y la respuesta: 0 (2).](../../images/ch02/02-02-06-is-null.png)

**Cero.** Hemos visto con nuestros propios ojos celdas vacías, y `IS NULL` no ha encontrado ninguna. Así que esas celdas no son `NULL`. Lo que tienen es una **cadena vacía**: un texto de longitud cero, que en SQL se escribe `''`, dos comillas simples seguidas.

Para la base de datos son cosas distintas. `NULL` significa que no hay valor. `''` significa que hay un valor, un texto, solo que tiene cero letras. Como con una hoja de papel: `NULL` es que no hay hoja, y `''` es que hay hoja, pero en blanco. En el archivo CSV no había nada entre dos `;`, y el asistente de importación guardó en la base de datos una cadena vacía, no la marca de «no hay valor».

## Vemos la diferencia

Le pedimos al servidor que muestre los dos valores juntos. Para eso no hace falta una tabla: `SELECT` sabe responder también sin `FROM`: entonces simplemente calcula lo que va detrás.

```sql
SELECT NULL AS nothing, '' AS empty_text;
```

![Fig. 7. NULL lo muestra DBeaver como [NULL] (1), y la cadena vacía, como una celda vacía (2); la pestaña de una respuesta sin FROM se llama Results 1 (3).](../../images/ch02/02-02-07-null-vs-empty.png)

DBeaver muestra `NULL` con el rótulo `[NULL]`, y la cadena vacía, como una celda vacía. Las celdas vacías de `localidad` se parecían a la segunda, no a la primera. La pista estaba en pantalla desde el principio; solo que todavía no sabíamos dónde mirar.

La pestaña de la respuesta se llama `Results 1`: la nota no tiene `FROM`, y DBeaver no puede nombrar la pestaña por una tabla. Los nombres que van después de `AS` aparecen en cursiva en el editor: así distingue DBeaver los nombres que hemos inventado nosotros de los nombres de las columnas de la tabla.

## La pregunta correcta

Como en las celdas vacías hay una cadena vacía, las buscamos comparando con la cadena vacía:

```sql
SELECT count(*) FROM calls_112_raw WHERE localidad = '';
```

![Fig. 8. Comparación con la cadena vacía (1): 9533 filas sin localidad (2).](../../images/ch02/02-02-08-empty-text.png)

Son 9533 filas, el 29 % de la tabla: en casi una de cada tres filas, el lugar solo se conoce con la precisión del municipio. En el propio archivo hay el mismo número de campos `Localidad` vacíos, así que aquí tampoco se ha perdido nada.

Comparamos las dos respuestas a una misma pregunta, «cuántas filas no tienen localidad»:

| Nota | Respuesta |
|---|---|
| `WHERE localidad IS NULL` | 0 |
| `WHERE localidad = ''` | 9533 |

Las dos notas son correctas desde el punto de vista de SQL, y el servidor no se ha quejado de nada. Pero la respuesta correcta solo la ha dado la que tiene en cuenta **cómo han quedado los datos en la base de datos**. Es el error más peligroso: no avisa, y el número que sale parece verosímil.

En la lección 2.3, cuando construyamos la tabla limpia, convertiremos estas cadenas vacías en un `NULL` de verdad.

## Guardamos la hoja

Guardamos la hoja (`⌘S`) y le cambiamos el nombre: botón derecho en la pestaña de la hoja → **Rename File** → `02_02_first_questions.sql`. Es el script de la lección 2.2, y a partir de aquí lo llamamos así.

![Fig. 9. La hoja guardada con el nombre 02_02_first_questions (1).](../../images/ch02/02-02-09-saved.png)


## Encuentra el error

Cada nota se ha ejecutado sin error. Pero la respuesta no contesta a la pregunta que hacíamos. Buscamos por qué y lo corregimos.

**5.** Pregunta: «¿todas las filas tienen localidad?». La nota ha devuelto 0, y hemos decidido que todas la tienen.

```sql
SELECT count(*) FROM calls_112_raw WHERE localidad IS NULL;
```

:::{dropdown} Respuesta
En las celdas vacías no hay `NULL`, sino un texto vacío `''`. `IS NULL` no las ve. La nota correcta es `WHERE localidad = ''`: 9533 filas sin localidad.
:::

**6.** Pregunta: «las cinco filas con más incidencias». En la respuesta hay cinco filas, y en cada una hay una sola incidencia.

```sql
SELECT * FROM calls_112_raw ORDER BY numero_incidencias LIMIT 5;
```

:::{dropdown} Respuesta
Sin `DESC` las filas van en orden ascendente, y primero salen los valores más pequeños. Añadimos `DESC`: `ORDER BY numero_incidencias DESC`.
:::

**7.** Pregunta: «las cinco primeras filas de la tabla en el tiempo». Hoy la respuesta empieza por 15/06/2012 y parece correcta.

```sql
SELECT * FROM calls_112_raw LIMIT 5;
```

:::{dropdown} Respuesta
Sin `ORDER BY` el servidor no promete ningún orden; la coincidencia con el archivo es casualidad de una carga reciente. El orden se pide de forma explícita:

```sql
SELECT * FROM calls_112_raw ORDER BY fecha LIMIT 5;
```

Pero ni así tendremos todavía las fechas más antiguas: veamos la pregunta siguiente.
:::

**8.** Pregunta: «las tres fechas más antiguas». La respuesta es tres veces `01/01/2014`, aunque los datos empiezan en 2012.

```sql
SELECT fecha FROM calls_112_raw ORDER BY fecha LIMIT 3;
```

:::{dropdown} Respuesta
Nuestra fecha es un texto, y el texto se ordena por sus primeros caracteres: `01/01/2014` empieza por `01` y va antes que `15/06/2012`. Las fechas solo se pueden ordenar bien cuando la columna sea de tipo `date`, y eso lo haremos al construir la tabla limpia.
:::

## Práctica

Escribimos todas las notas en la misma hoja, debajo de las notas de la lección.

**9.** ¿Cuántas filas y cuántas incidencias hay en la tabla el 3 de noviembre de 2019?

:::{dropdown} Respuesta
```sql
SELECT count(*) AS n_rows, sum(numero_incidencias) AS n_incidents
FROM calls_112_raw
WHERE fecha = '03/11/2019';
```

306 filas y 423 incidencias.
:::

**10.** ¿Y cuántas de ellas en Lena?

:::{dropdown} Respuesta
```sql
SELECT count(*) AS n_rows, sum(numero_incidencias) AS n_incidents
FROM calls_112_raw
WHERE fecha = '03/11/2019' AND concejo = 'Lena';
```

2 filas y 3 incidencias.
:::

**11.** Mostramos las cinco filas de Lena con más incidencias. Para que la respuesta no dependa del azar, añadimos una segunda clave de orden. ¿Cuántas incidencias hay en la primera fila?

:::{dropdown} Respuesta
```sql
SELECT * FROM calls_112_raw
WHERE concejo = 'Lena'
ORDER BY numero_incidencias DESC, fecha
LIMIT 5;
```

En la primera fila hay 4 incidencias. En Lena hay tres filas así (04/02/2018, 05/02/2018 y 28/10/2018), y detrás dos filas con 3.
:::

**12.** ¿En cuántas filas de Lena no figura la localidad?

:::{dropdown} Respuesta
```sql
SELECT count(*) FROM calls_112_raw WHERE concejo = 'Lena' AND localidad = '';
```

185 filas.
:::

**13.** ¿Cuántas filas del tipo «Caída de árbol» hay el 28/10/2018 en toda la tabla?

:::{dropdown} Respuesta
```sql
SELECT count(*) FROM calls_112_raw
WHERE fecha = '28/10/2018' AND tipo_incidencia = 'Caída de árbol';
```

72 filas.
:::

**14.** ¿Qué devuelve la nota `SELECT NULL = NULL;` y por qué?

:::{dropdown} Respuesta
`[NULL]`: comparar con algo desconocido da algo desconocido. El servidor no puede decir si dos valores que no conoce son iguales. Por eso, para el vacío hay una comprobación aparte: `IS NULL`.
:::

**15.** Ponemos las partes de la nota en el orden correcto: `LIMIT 5`, `FROM calls_112_raw`, `ORDER BY fecha`, `WHERE concejo = 'Lena'`, `SELECT *`.

:::{dropdown} Respuesta
```sql
SELECT * FROM calls_112_raw WHERE concejo = 'Lena' ORDER BY fecha LIMIT 5;
```

El orden es estricto: `SELECT … FROM … WHERE … ORDER BY … LIMIT`.
:::

**16.** Además del número de columnas, ¿en qué se diferencian las respuestas a `SELECT * FROM calls_112_raw LIMIT 5;` y a `SELECT fecha, concejo FROM calls_112_raw LIMIT 5;`?

:::{dropdown} Respuesta
En nada, salvo en las columnas: las filas son las mismas si el servidor las devuelve en el mismo orden. Pero sin `ORDER BY` el orden no está prometido, y las cinco filas de las dos respuestas pueden ser distintas.
:::

## Explícalo con tus palabras

**17.** ¿En qué se diferencia `NULL` de un texto vacío `''`? Lo explicamos con una hoja de papel.

:::{dropdown} Respuesta
`NULL`: no hay hoja; el valor es desconocido. `''`: hay hoja, pero en blanco; el valor existe y es un texto de cero letras. Por eso `IS NULL` encuentra lo primero y `= ''`, lo segundo.
:::

**18.** ¿Por qué no podemos fiarnos del orden de las filas sin `ORDER BY`, aunque parezca correcto?

:::{dropdown} Respuesta
El servidor entrega las filas como le resulta más cómodo leerlas. Después de la carga eso coincide con el archivo, pero tras unos cambios o en otro servidor el orden puede ser otro. Un orden en el que se puede confiar solo lo da `ORDER BY`.
:::

## Lo que hemos entendido

La nota `SELECT` se monta con partes en un orden estricto: `SELECT` elige las columnas; `FROM`, la tabla; `WHERE` filtra las filas; `ORDER BY` las ordena, y `LIMIT` corta el número que hace falta. El texto se escribe entre comillas simples y se compara letra por letra. `AND` exige que se cumplan las dos condiciones. Sin `ORDER BY` no hay orden prometido, y con valores iguales el orden se fija con una segunda clave de ordenación. En nuestra tabla, una fila no es una llamada, sino un grupo de incidencias iguales, así que las incidencias se suman, no se cuentan. `NULL` es la ausencia de valor y se busca con `IS NULL`. La cadena vacía `''` es un valor, y se busca con `= ''`.

## Trucos de programador

Antes de hacerle preguntas a una tabla, averiguamos cómo está escrito en ella el «nada»: `NULL`, cadena vacía, cero, `-`, `N/A`. Una sola comprobación, `count(*)` con `IS NULL` y con `= ''`, ahorra días de búsqueda de una conclusión equivocada.

Escribimos todas las preguntas en la misma hoja y no borramos las anteriores. Dentro de una semana se verá cómo llegamos a la respuesta, y cualquier paso se podrá repetir.

`LIMIT` sin `ORDER BY` solo sirve para echar un vistazo a la tabla. Si algo depende de la respuesta, el orden lo fijamos de forma explícita.

Antes de ejecutar, decimos la respuesta que esperamos, aunque sea aproximada. Así, un número inesperado, como el cero de `IS NULL`, salta a la vista enseguida.

## Dato curioso

En PostgreSQL, la cadena vacía y `NULL` son cosas distintas: así lo exige el estándar SQL. Pero no todas las bases de datos funcionan así. Oracle Database, una de las bases de datos más extendidas en las grandes empresas, guarda un texto de longitud cero como `NULL` [4]. Allí, nuestra nota `WHERE localidad IS NULL` encontraría las 9533 filas, y `WHERE localidad = ''`, ninguna. La misma pregunta y los mismos datos, pero en bases de datos distintas las respuestas son opuestas. Por eso, al pasar a una base de datos nueva, lo primero es averiguar cómo guarda lo vacío.

## Errores posibles

**La consulta no ha encontrado ninguna fila, aunque seguro que las hay.** Lo más probable es que el texto no esté escrito letra por letra igual: otra combinación de mayúsculas y minúsculas (`'LENA'` en lugar de `'Lena'`), un espacio de más, otro formato de fecha. Miramos cómo es el valor en la propia tabla y lo copiamos de ahí.

**`syntax error at or near "WHERE"`** (o `"ORDER"`). Las partes de la nota no están en el orden correcto. El orden correcto es `SELECT … FROM … WHERE … ORDER BY … LIMIT`.

**Se ha ejecutado otra nota.** `⌘↩` ejecuta la nota que tiene el cursor. Ponemos el cursor en la línea correcta.

**`column "Lena" does not exist` o `column "lena" does not exist`.** El texto está escrito entre comillas dobles (`"Lena"`) o sin comillas (`Lena`): el servidor lo ha tomado por un nombre de columna. Sin comillas, además, pasa el nombre a minúsculas. El texto va entre comillas simples.

**`WHERE localidad = NULL` ha devuelto 0 filas.** Así no se busca `NULL`: una comparación con algo desconocido nunca es cierta. Hace falta `IS NULL`.

## Tres preguntas

**19. ¿Por qué, sin `ORDER BY`, no podemos fiarnos del orden de las filas de la respuesta, aunque hoy coincida con el orden del archivo?**

:::{dropdown} Respuesta
SQL no promete ningún orden de las filas si no se pide expresamente. El servidor entrega las filas como le resulta más cómodo leerlas, y después de cambios en la tabla ese orden puede cambiar.
:::

**20. Para Lena el 28/10/2018 hay 15 filas en la tabla. ¿Se puede decir que hubo 15 incidencias?**

:::{dropdown} Respuesta
No. Una fila es un grupo de incidencias iguales: día, municipio, localidad y tipo. Cuántas hubo está en `numero_incidencias`. El número de incidencias lo da la suma de esa columna, no el recuento de filas.
:::

**21. ¿Por qué `WHERE localidad IS NULL` ha devuelto 0, si en la tabla hay celdas vacías?**

:::{dropdown} Respuesta
Las celdas vacías guardan una cadena vacía, `''`, no `NULL`. Una cadena vacía es un valor, y `IS NULL` no la encuentra. Esas filas se encuentran con `WHERE localidad = ''`.
:::

## Ejercicio

**22.** ¿Cuántas **incidencias** (no filas) hubo en Campumanes el 28 de octubre de 2018? Antes de ejecutar, recordamos: ¿en qué columna está el número de incidencias y cómo se llama la localidad en los datos?

:::{dropdown} Respuesta
```sql
SELECT sum(numero_incidencias) AS n_incidents
FROM calls_112_raw
WHERE fecha = '28/10/2018' AND concejo = 'Lena' AND localidad = 'CAMPOMANES';
```

El servidor devolverá **5**: 1 «Caída de tendido eléctrico o poste», 2 «Caída de árbol» y 2 «Árbol o rama sobre vía o vehículo». Y son tres filas. En `WHERE` puede haber tantas condiciones como queramos; cada nueva se añade con `AND`. La nota se puede partir en varias líneas: el servidor la lee hasta el punto y coma.
:::

## Fuentes

1. PostgreSQL 18 Documentation, 7.6. LIMIT and OFFSET: sin `ORDER BY`, el orden de las filas es desconocido y `LIMIT` devuelve una parte imprevisible de las filas — https://www.postgresql.org/docs/18/queries-limit.html (consultado el 14.12.2026).
2. PostgreSQL 18 Documentation, 7.5. Sorting Rows (ORDER BY): sin ordenación, las filas se devuelven en un orden indeterminado; `ASC` es el orden por defecto — https://www.postgresql.org/docs/18/queries-order.html (consultado el 14.12.2026).
3. PostgreSQL 18 Documentation, 9.2. Comparison Functions and Operators: `IS NULL`; comparar con `NULL` da `NULL`, es decir, «desconocido» — https://www.postgresql.org/docs/18/functions-comparison.html (consultado el 14.12.2026).
4. Oracle Database SQL Language Reference, Nulls: Oracle guarda un texto de longitud cero como `NULL` — https://docs.oracle.com/en/database/oracle/oracle-database/26/sqlrf/Nulls.html (consultado el 14.12.2026).
5. Ficha de los datos del libro, `data/README.md` — https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md. Datos: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» Todos los números de la lección se han obtenido con consultas a la tabla `calls_112_raw` el 14.12.2026.
