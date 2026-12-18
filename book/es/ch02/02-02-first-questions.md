---
title: "Lección 2.2. Primeras preguntas"
---

La tabla de llamadas al 112 ya está entera en nuestra base de datos. Ahora aprendemos a hacerle preguntas. Para eso, la nota `SELECT` tiene varias partes, y cada una se encarga de lo suyo:

- `SELECT`: qué columnas mostrar;
- `FROM`: de qué tabla;
- `WHERE`: qué filas coger;
- `ORDER BY`: en qué orden ponerlas;
- `LIMIT`: cuántas filas mostrar.

Las iremos añadiendo de una en una. Al final de la lección preguntaremos a la tabla por un suceso real, el 28 de octubre de 2018 en Lena, y veremos dónde puede responder mal la tabla aunque no haya ni un solo error.

## Lo que ya sabemos

**Lo que ya tenemos.** En el ordenador funciona el servidor PostgreSQL. Guarda los datos y responde él mismo a las preguntas; los archivos de la base de datos no los abrimos nunca, sino que le hacemos preguntas al servidor con notas en SQL. Las notas las escribimos en DBeaver: él se las envía al servidor y nos muestra la respuesta en forma de tabla. Tenemos nuestra propia base de datos `pajares`, en codificación UTF8 (en ella cada letra española, `ó` o `ñ`, es una sola letra) y con PostGIS activado.

En la base de datos está la tabla `calls_112_raw`: las llamadas al 112 sobre árboles y líneas eléctricas, exactamente como en el archivo. Tiene cinco columnas: `fecha` (la fecha), `concejo` (el municipio), `localidad` (la localidad), `tipo_incidencia` (el tipo de incidencia) y `numero_incidencias` (el número de incidencias). Todos los valores están tal como venían en el archivo; la fecha también es, de momento, solo texto. Que el archivo se cargó entero lo demostraron dos números que coincidieron con la ficha de los datos: 32 847 filas y 35 461 incidencias. Para eso ya escribimos una nota: `SELECT count(*), sum(numero_incidencias) FROM calls_112_raw;`.

**Lo que aún no podemos hacer.** Sabemos contar la tabla entera, pero no preguntarle algo concreto: mostrar solo las columnas que nos hacen falta, tomar las filas de un día o de un municipio, ordenarlas de mayor a menor o encontrar las filas en las que falta un valor.

**Lo que haremos hoy.** Aprenderemos todo eso. Estas partes están en casi todas las notas que escribiremos a partir de ahora, en cualquier base de datos.

## Una hoja nueva

En **Connections** seleccionamos la conexión **pajares** y después **SQL ▾ → New SQL script**. Arriba de la hoja tiene que poner `<pajares>`. Todas las notas de esta lección las escribimos en la misma hoja, cada una en una línea nueva.

## Primer vistazo: `*` y `LIMIT`

```sql
SELECT * FROM calls_112_raw LIMIT 5;
```

`*` detrás de `SELECT` significa «todas las columnas». `LIMIT 5` significa «muestra solo cinco filas». Sin él, DBeaver empezaría a traer la tabla entera en partes de 200 filas: son las filas que recoge del servidor de una vez, y las demás llegan a la pantalla en las partes siguientes. ¿Cuántas columnas tendrá la respuesta y cómo se llamarán? Cinco, con los nombres que les dimos al cargarlas. `⌘↩`:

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

Los iconos de las cabeceras muestran el tipo de la columna: `A-Z` es texto, y `123`, número. Por eso los números van alineados a la derecha y el texto a la izquierda. `fecha` también lleva `A-Z`: para la base de datos, nuestra fecha todavía es solo texto. Lo corregiremos cuando construyamos nuestra propia tabla limpia.

Abajo está la línea de resumen: `5 row(s) fetched - 0.002s`.

Las notas anteriores no las borramos. La hoja se convierte en un cuaderno con todas las preguntas de la lección, y cualquiera de ellas se puede repetir poniendo el cursor en ella.

## Elegimos filas: `WHERE`

Hasta ahora elegíamos columnas. Ahora elegimos filas. Para eso está `WHERE` («donde»): detrás se escribe una condición, y el servidor se queda solo con las filas para las que se cumple.

¿Cuántas filas tiene la tabla del 28 de octubre de 2018, el día de la gran nevada en Asturias?

```sql
SELECT count(*) FROM calls_112_raw WHERE fecha = '28/10/2018';
```

- `WHERE fecha = '28/10/2018'` significa «solo las filas en las que `fecha` es igual a `28/10/2018`».
- El valor va entre **comillas simples**: así se escribe el texto en SQL. Las comillas dobles significan algo muy distinto: con ellas se escriben los nombres de tablas y columnas cuando el nombre lleva mayúsculas, espacios o signos especiales, por ejemplo `"Número de incidencias"`. Un texto entre comillas dobles el servidor lo tomará por el nombre de una columna.
- El texto se compara letra por letra. `'28/10/2018'` se encontrará, pero `'28/10/18'` o `'2018-10-28'` no: en el archivo, la fecha está escrita justo así.

Ahora `count(*)` no cuenta toda la tabla, sino solo las filas que han pasado por `WHERE`. Primero se filtra y después se cuenta.

![Fig. 3. El filtro por fecha (1) y la respuesta: 227 filas (2).](../../images/ch02/02-02-03-where-count.png)

227 filas en un solo día. ¿Es mucho o poco? Por ahora solo sabemos contar las filas de un día, y todavía no podemos compararlo con los demás. Cómo contar las filas de cada día a la vez y encontrar los días más duros lo veremos cuando aprendamos a sacar totales por grupos.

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

Primero las filas se ordenan por el número de incidencias y, si el número es igual, por la segunda columna. Ahora la sexta será siempre la fila del 02/11/2023 de Gijón. Nos fijamos en algo raro: el 21/12/2019 es anterior, pero ha quedado detrás. Nuestra fecha es texto, y el texto se ordena por los primeros caracteres, de izquierda a derecha: `02` va antes que `21`, y el año y el mes, que están al final, casi no entran en la comparación. El servidor solo podrá ordenar bien las fechas cuando la fecha sea una fecha de verdad; eso lo haremos al construir nuestra propia tabla limpia.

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

Cuando construyamos nuestra propia tabla limpia, convertiremos estas cadenas vacías en un `NULL` de verdad.

## Guardamos la hoja

Guardamos la hoja (`⌘S`) y le cambiamos el nombre: botón derecho en la pestaña de la hoja → **Rename File** → `02_02_first_questions.sql`. Es el script de la lección 2.2, y a partir de aquí lo llamamos así.

![Fig. 9. La hoja guardada con el nombre 02_02_first_questions (1).](../../images/ch02/02-02-09-saved.png)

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

**En lugar de los valores más grandes llegan los más pequeños.** En `ORDER BY` falta `DESC`, y las filas se han ordenado de menor a mayor: así ordena el servidor por defecto. Añadimos `DESC`.

**Las fechas más tempranas no son las más tempranas.** En la tabla en bruto la fecha es texto, y se ordena por los primeros caracteres: `01/01/2014` queda antes que `15/06/2012`. Mientras la fecha se guarde como texto, no se puede ordenar en el tiempo.

## Lo que hemos entendido

La nota `SELECT` se monta con partes en un orden estricto: `SELECT` elige las columnas; `FROM`, la tabla; `WHERE` filtra las filas; `ORDER BY` las ordena, y `LIMIT` corta el número que hace falta. El texto se escribe entre comillas simples y se compara letra por letra. `AND` exige que se cumplan las dos condiciones. Sin `ORDER BY` no hay orden prometido, y con valores iguales el orden se fija con una segunda clave de ordenación. En nuestra tabla, una fila no es una llamada, sino un grupo de incidencias iguales, así que las incidencias se suman, no se cuentan. `NULL` es la ausencia de valor y se busca con `IS NULL`. La cadena vacía `''` es un valor, y se busca con `= ''`. Estas cinco partes de la nota funcionan con cualquier tabla de cualquier base de datos: solo cambian los nombres de las tablas y las columnas y los valores de las condiciones.

## Tres preguntas

**1. ¿Por qué, sin `ORDER BY`, no podemos fiarnos del orden de las filas de la respuesta, aunque hoy coincida con el orden del archivo?**

:::{dropdown} Respuesta

SQL no promete ningún orden de las filas si no se pide expresamente. El servidor entrega las filas como le resulta más cómodo leerlas, y después de cambios en la tabla ese orden puede cambiar.
:::

**2. Para Lena el 28/10/2018 hay 15 filas en la tabla. ¿Se puede decir que hubo 15 incidencias?**

:::{dropdown} Respuesta

No. Una fila es un grupo de incidencias iguales: día, municipio, localidad y tipo. Cuántas hubo está en `numero_incidencias`. El número de incidencias lo da la suma de esa columna, no el recuento de filas.
:::

**3. ¿Por qué `WHERE localidad IS NULL` ha devuelto 0, si en la tabla hay celdas vacías?**

:::{dropdown} Respuesta

Las celdas vacías guardan una cadena vacía, `''`, no `NULL`. Una cadena vacía es un valor, y `IS NULL` no la encuentra. Esas filas se encuentran con `WHERE localidad = ''`.
:::

## Calentamiento

Los cinco primeros ejercicios recorren los pasos de la lección en orden, solo que con otro día y otro municipio: el 3 de noviembre de 2019 y Siero. Escribimos todas las notas en la misma hoja, debajo de las notas de la lección.

**4. ¿Cuántas filas tiene la tabla del 3 de noviembre de 2019?**

:::{dropdown} Respuesta

```sql
SELECT count(*) FROM calls_112_raw WHERE fecha = '03/11/2019';
```

306 filas. La fecha se escribe tal como está en el archivo: `'03/11/2019'`, entre comillas simples.
:::

**5. ¿Cuántas de ellas son de Siero, y cuántas incidencias hubo allí?**

:::{dropdown} Respuesta

```sql
SELECT count(*), sum(numero_incidencias)
FROM calls_112_raw
WHERE fecha = '03/11/2019' AND concejo = 'Siero';
```

13 filas y 17 incidencias. Hay más incidencias que filas: en una fila puede haber varias incidencias iguales, así que las incidencias se suman con `sum` y las filas se cuentan con `count(*)`.
:::

**6. Mostramos las tres filas de Siero de ese día con más incidencias. ¿Dónde hubo más?**

:::{dropdown} Respuesta

```sql
SELECT * FROM calls_112_raw
WHERE fecha = '03/11/2019' AND concejo = 'Siero'
ORDER BY numero_incidencias DESC
LIMIT 3;
```

La primera fila es LUGONES, con 3 incidencias «Caída de árbol». `DESC` pone primero los valores más grandes, y `LIMIT 3` corta tres filas cuando ya están ordenadas.
:::

**7. En el segundo y el tercer puesto hay dos filas con el mismo número de incidencias, 2 cada una. ¿Qué añadimos a la nota para que su orden no dependa del azar?**

:::{dropdown} Respuesta

Una segunda clave de ordenación: `ORDER BY numero_incidencias DESC, tipo_incidencia`. Con el mismo número de incidencias, el servidor ordenará las filas por el tipo de incidencia, y el orden será siempre el mismo.
:::

**8. ¿En cuántas filas de Siero de ese día no figura la localidad? Lo comprobamos de las dos formas, con `IS NULL` y con `= ''`.**

:::{dropdown} Respuesta

```sql
SELECT count(*) FROM calls_112_raw
WHERE fecha = '03/11/2019' AND concejo = 'Siero' AND localidad IS NULL;

SELECT count(*) FROM calls_112_raw
WHERE fecha = '03/11/2019' AND concejo = 'Siero' AND localidad = '';
```

`IS NULL` da 0 y `= ''` da 4. La respuesta correcta es 4: en las celdas vacías hay una cadena vacía, no `NULL`.

Los tres últimos ejercicios son sobre lo que hemos visto antes y que nos servirá en cada trabajo futuro.
:::

**9. ¿Con qué nota comprobamos la tabla cargada con la ficha de los datos, y qué tiene que devolver para `calls_112_raw`?**

:::{dropdown} Respuesta

```sql
SELECT count(*), sum(numero_incidencias) FROM calls_112_raw;
```

32 847 filas y 35 461 incidencias. El número de filas demuestra que han llegado todas las filas, y la suma, que los valores han caído en las columnas correctas.
:::

**10. ¿Con qué nota se comprueba la codificación de la base de datos, y qué respuesta necesitamos?**

:::{dropdown} Respuesta

`SHOW server_encoding;`, con la respuesta `UTF8`. Solo en esta codificación cada letra como `ó` o `ñ` cuenta como una sola letra.
:::

**11. ¿Cómo damos nuestro propio nombre a una columna de la respuesta? ¿Qué devuelve `SELECT 1 + 1 AS result;`?**

:::{dropdown} Respuesta

El nombre se escribe después de la palabra `AS`. El servidor devolverá una fila: la columna se llama `result` y contiene el número 2.
:::

## Fuentes

1. PostgreSQL 18 Documentation, 7.6. LIMIT and OFFSET: sin `ORDER BY`, el orden de las filas es desconocido y `LIMIT` devuelve una parte imprevisible de las filas — https://www.postgresql.org/docs/18/queries-limit.html (consultado el 14.12.2026).
2. PostgreSQL 18 Documentation, 7.5. Sorting Rows (ORDER BY): sin ordenación, las filas se devuelven en un orden indeterminado; `ASC` es el orden por defecto — https://www.postgresql.org/docs/18/queries-order.html (consultado el 14.12.2026).
3. PostgreSQL 18 Documentation, 9.2. Comparison Functions and Operators: `IS NULL`; comparar con `NULL` da `NULL`, es decir, «desconocido» — https://www.postgresql.org/docs/18/functions-comparison.html (consultado el 14.12.2026).
4. Oracle Database SQL Language Reference, Nulls: Oracle guarda un texto de longitud cero como `NULL` — https://docs.oracle.com/en/database/oracle/oracle-database/26/sqlrf/Nulls.html (consultado el 14.12.2026).
5. Ficha de los datos del libro, `data/README.md` — https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md. Datos: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» Todos los números de la lección se han obtenido con consultas a la tabla `calls_112_raw` el 14.12.2026, y los del calentamiento, el 18.12.2026.
