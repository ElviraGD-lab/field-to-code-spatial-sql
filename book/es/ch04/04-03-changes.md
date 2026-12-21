---
title: "Lección 4.3. Cambiamos los datos con seguridad"
---

En una base de datos no se puede señalar una celda con el dedo: se corrigen y se borran todas las filas que cumplen una condición. Hoy aprenderemos a cambiar y borrar filas de forma que sepamos de antemano cuántas filas cambiarán. Y de forma que un error se pueda borrar, como un lápiz, mientras el cambio no esté guardado.

## Lo que ya sabemos

**Dónde estamos en el libro.** Nuestro objetivo es la base de datos del proyecto Pajares, con la ficha de cada vano de la línea. Hasta ahora la base de datos solo crecía: cargábamos archivos, construíamos tablas y poníamos reglas. Pero una base de datos viva cambia todo el tiempo. Llega una nueva descarga de llamadas al 112, y hay que añadir filas. Aparece una errata en un nombre, y hay que corregirla. Las filas que sobran hay que quitarlas. Un solo cambio descuidado puede estropear los datos en los que se apoyan todas las fichas, y no habrá de dónde recuperarlos. Hoy aprendemos a cambiar los datos como se hace en las empresas: primero la predicción, después el cambio, después la comprobación, y solo entonces el «sí» definitivo.

**Lo que ya tenemos.** En la base de datos hay cuatro tablas relacionadas, con claves: las llamadas, `calls_112`; la población, `population`; el diccionario, `municipality_codes`, y la tabla de referencia de municipios, `municipalities`. Sabemos crear tablas (`CREATE TABLE`), cambiar su estructura (`ALTER TABLE`), borrarlas (`DROP TABLE`, y con `IF EXISTS`, solo si la tabla existe), añadir filas (`INSERT`) y seleccionar filas con una condición `WHERE`.

**Lo que aún no podemos hacer.** Cambiar lo que ya está escrito: corregir un valor en una fila o borrar una parte de las filas.

**Lo que haremos hoy y para qué.** Aprenderemos a corregir y borrar filas y, sobre todo, a hacerlo de forma que un error se pueda deshacer. Hace falta cada vez que llegan a la base de datos del proyecto datos nuevos o correcciones.

Las notas las escribimos en DBeaver, en una hoja nueva de la base de datos `pajares` (**SQL ▾ → New SQL script**). Una nota es un bloque gris y una pulsación de `⌘↩`. Justo debajo de cada bloque se dice qué responderá el servidor. Si el texto de la hoja se desplaza de repente a la derecha, no pasa nada: al servidor no le importan las sangrías. Se puede devolver a su sitio enseguida con `⌘Z`, o más tarde con `⌘A` y después `⇧⇥`.

## 1. ¿Dónde vamos a aprender a cambiar datos?

El problema de la lección es este. En los datos del 112, las localidades están escritas en mayúsculas y en castellano. La localidad de Campumanes, en Lena, está escrita como `CAMPOMANES`. Para el mapa queremos corregirla a la forma local: `Campumanes`.

Primero nos preguntamos: ¿dónde lo probamos? La tabla de llamadas de verdad la necesitamos entera en todas las lecciones siguientes. Si nos equivocamos en ella, será difícil dejarlo todo como estaba. Por eso aprenderemos con una **copia de trabajo**: una tabla aparte en la que copiaremos las llamadas de Lena. En el trabajo se hace lo mismo: primero se prueba en una copia.

La copia la llamaremos `calls_lena`. Y aquí aparece la primera dificultad: puede haber quedado una tabla con ese nombre de ejercicios anteriores. Entonces la nota «crea la tabla `calls_lena`» terminará con el error `relation "calls_lena" already exists`, código `42P07`, y la lección no podrá seguir.

**La primera idea:** abrir la lista de tablas y mirar.

Se puede, pero la vista engaña, y la lección tiene que funcionar a cualquiera, haya hecho lo que haya hecho antes. Es más seguro decirle al servidor: «quita la tabla **si existe**». Si la tabla no existe, el servidor no hará nada, y no habrá error. La tabla de prácticas antigua no nos hace falta: la copia la vamos a crear de nuevo ahora.

```sql
DROP TABLE IF EXISTS calls_lena;
```

- `DROP TABLE calls_lena`: «quita la tabla `calls_lena`» con todas sus filas. No se puede deshacer.
- `IF EXISTS`: «si existe». Sin estas palabras, el servidor respondería con un error si la tabla no existiera.

DBeaver lo volverá a preguntar en la ventana **Execute drop queries**: no marcamos la casilla y pulsamos **OK**. La respuesta es `Updated Rows 0`. Si la tabla no existía, abajo puede abrirse el panel **Output** con el mensaje `table "calls_lena" does not exist, skipping`, «la tabla no existe, la salto». No es un error, sino una aclaración del servidor.

Esta nota funciona igual exista la tabla o no. Se puede ejecutar tantas veces como queramos. Volveremos a esta idea al final de la lección.

Ahora creamos la copia. Es una forma nueva de nota, «crea una tabla con la respuesta de una consulta»:

```sql
CREATE TABLE calls_lena AS
SELECT *
FROM calls_112
WHERE municipality = 'Lena';
```

- `CREATE TABLE calls_lena AS`: «crea la tabla `calls_lena` igual que la respuesta de la nota de abajo».
- `SELECT * FROM calls_112 WHERE municipality = 'Lena'`: todas las columnas (`*`) de todas las filas de Lena.

`Updated Rows 584`. En la copia han entrado las columnas y las filas, pero no las claves ni las reglas: la copia es solo una tabla con datos. Abajo a la derecha, DBeaver mostrará un mensaje sobre una orden que cambia la estructura de la base de datos; se puede cerrar.

Cuadramos la copia con la tabla de origen: filas e incidencias.

```sql
SELECT count(*), sum(incidents)
FROM calls_lena;
```

`584` y `617`, como Lena en la tabla de llamadas.

## 2. ¿Cómo decirle al servidor qué filas corregir?

**La primera idea:** como en Excel, buscar la celda con CAMPOMANES, hacer clic y escribir el valor nuevo.

Pero en una base de datos no se puede señalar una celda con el dedo: las filas no tienen un sitio fijo. Como ya sabemos, las filas se encuentran solo por sus valores. Así que, para corregir, también **describimos** qué filas hay que cambiar: «donde la localidad esté escrita como CAMPOMANES». Y el servidor cambia **todas** las filas que encajan con esa descripción.

Es como un aviso por la megafonía del colegio: «Todos los alumnos de 5.º B, al gimnasio». El director no nombra a cada uno. Describe quién tiene que ir, y van todos los que encajan con la descripción. Si se equivoca en la descripción, irán los que no son.

Veamos qué localidades hay en nuestra copia y cuántas filas tiene cada una. Tomamos las seis más frecuentes:

```sql
SELECT locality, count(*)
FROM calls_lena
GROUP BY locality
ORDER BY count(*) DESC
LIMIT 6;
```

| locality | count |
|---|---|
| [NULL] | 185 |
| POLA DE LENA | 63 |
| CAMPOMANES | 32 |
| SOTIELLO | 24 |
| MUÑÓN FONDERO | 19 |
| VILLALLANA | 18 |

Lo que más hay son filas sin localidad (185); después, Pola de Lena (63), y después, nuestro Campumanes (32).

Antes de cambiar, nos preguntamos: ¿cuántas filas vamos a cambiar? La respuesta la da un recuento con **la misma condición** que tendrá la corrección. Lo llamaremos **predicción**:

```sql
SELECT count(*)
FROM calls_lena
WHERE locality = 'CAMPOMANES';
```

`32`. Si después de la corrección el servidor dice que ha cambiado otro número de filas, es que nuestra condición describe otras filas de las que pensábamos.

Ahora, la propia nota de corrección. Se lee como una frase: «cambia la tabla, escribe en la columna este valor, donde se cumpla la condición»:

```sql
UPDATE calls_lena
SET locality = 'Campumanes'
WHERE locality = 'CAMPOMANES';
```

- `UPDATE calls_lena`: «cambia la tabla `calls_lena`». La palabra `update` significa «actualizar».
- `SET locality = 'Campumanes'`: «escribe en la columna `locality` el valor Campumanes». Aquí el signo `=` significa «escribe».
- `WHERE locality = 'CAMPOMANES'`: «en las filas en las que la localidad sea ahora CAMPOMANES». Aquí el signo `=` significa «compara».

El mismo signo funciona de forma distinta en una misma nota: después de `SET` escribe, y después de `WHERE` compara.

`Updated Rows 32`, como en la predicción.

Comprobamos el resultado:

```sql
SELECT count(*)
FROM calls_lena
WHERE locality = 'Campumanes';
```

`32`. Las demás filas se han quedado como estaban: la condición no las describía.

**Regla.** En una base de datos no se corrige una celda, sino todas las filas que cumplen la condición. Por eso, primero la predicción, un recuento con la misma condición; después la corrección, y después la comprobación.

## 3. ¿Y si nos equivocamos en la condición?

¿Qué pasa si olvidamos `WHERE`? La condición describe qué filas cambiar. Sin condición encaja cada fila. La predicción sin condición es simplemente el número de filas de la tabla:

```sql
SELECT count(*)
FROM calls_lena;
```

`584`. Así que una nota sin `WHERE` escribirá Campumanes en las 584 filas: en Pola de Lena, en Sotiello y en las filas sin localidad.

**La primera idea:** no pasa nada; si ocurre, lo corregimos otra vez.

Pero pensemos cómo corregirlo exactamente. Después de un error así, en las 584 filas pondrá Campumanes. ¿Cuáles eran antes POLA DE LENA y cuáles SOTIELLO? Ese conocimiento se ha borrado: el servidor no guarda los valores antiguos. Es imposible volver atrás, como no sea creando otra vez la copia a partir de la tabla de verdad. Y si el error hubiera ocurrido en la tabla de verdad, no habría de dónde sacar una copia.

Así que hace falta una forma de hacer primero el cambio, mirar el resultado y solo después decidir si se guarda o se borra.

Imaginemos una libreta de campo. Las correcciones primero las escribimos a lápiz: comprobamos si cuadran las sumas y si no hemos tocado una fila ajena, y solo después las repasamos con bolígrafo. Si algo no está bien, borramos el lápiz, y la libreta queda como si no hubiera pasado nada. En una base de datos, ese «lápiz» se llama **transacción** (en inglés, *transaction*).

**En pocas palabras:** una transacción es un grupo de cambios que se guardan todos juntos o no se guardan.

Tres palabras manejan el lápiz:

| palabra | qué significa | en la libreta |
|---|---|---|
| `BEGIN` | «empezar» | hemos cogido el lápiz: lo que venga después todavía no es definitivo |
| `COMMIT` | «confirmar» | lo hemos repasado con bolígrafo: los cambios están guardados |
| `ROLLBACK` | «deshacer» | hemos borrado el lápiz: como si no hubiera pasado nada |

¿Y cómo era hasta ahora, sin `BEGIN`? Cada nota era una pequeña transacción aparte, que el servidor repasaba con bolígrafo enseguida. Por eso, `Updated Rows 32` en el apartado anterior significaba: ya está guardado, no se puede deshacer.

Hacemos el error a propósito, pero ya con el lápiz. Cogemos el lápiz:

```sql
BEGIN;
```

`Updated Rows 0`. El campo **Auto** de la barra de DBeaver, arriba, no cambia: hemos abierto la transacción con una nota para el servidor, no con un botón de DBeaver.

Ahora «olvidamos» la condición:

```sql
UPDATE calls_lena
SET locality = 'Campumanes';
```

DBeaver detecta él mismo el peligro y lo vuelve a preguntar en la ventana **Execute dangerous queries**. En la ventana pone: `You are about to execute calls_lena statement without a WHERE clause on "<missing argument>". Possible data loss. Are you sure?` DBeaver ha puesto el nombre de la tabla donde debería ir la palabra `UPDATE`, y en lugar del nombre de la tabla ha escrito `<missing argument>`, «valor no puesto». El sentido es: «va a ejecutar una nota sin `WHERE`; se pueden perder datos; ¿está seguro?». En el trabajo real, aquí se pulsa **Cancel** y se añade la condición. Ahora nos equivocamos a propósito y con el lápiz en la mano, así que pulsamos **OK**.

![Fig. 1. El aviso de una nota sin WHERE (1); pulsamos OK (2).](../../images/ch04/04-03-04-dangerous-query.png)

`Updated Rows 584`: han cambiado todas las filas, exactamente como en la predicción. Lo comprobamos:

```sql
SELECT count(*)
FROM calls_lena
WHERE locality = 'Campumanes';
```

`584`: Pola de Lena, Pajares y las filas sin localidad se han convertido en Campumanes. Borramos el lápiz:

```sql
ROLLBACK;
```

`Updated Rows 0`. Lo comprobamos otra vez:

```sql
SELECT count(*)
FROM calls_lena
WHERE locality = 'Campumanes';
```

`32`, como antes del error. Las demás localidades han vuelto a su sitio: el servidor recordó los valores antiguos justo hasta que decidimos si guardar el cambio o no.

**Regla.** Antes de un cambio que puede salir mal, cogemos el lápiz: `BEGIN`. Después del cambio comprobamos el resultado y solo entonces decidimos: `COMMIT` o `ROLLBACK`.

## 4. Borramos filas y guardamos el cambio

El segundo problema. Para un mapa por localidades no hacen falta las filas sin localidad: no se pueden poner en el mapa. Las quitamos de la copia.

Borrar funciona igual que corregir: describimos las filas con una condición, y el servidor borra todas las que encajan. Así que el orden también es el mismo: predicción, lápiz, cambio, comprobación, decisión. La predicción:

```sql
SELECT count(*)
FROM calls_lena
WHERE locality IS NULL;
```

`185`. Así que después de borrar tienen que quedar 584 − 185 = 399 filas. Cogemos el lápiz:

```sql
BEGIN;
```

`Updated Rows 0`. Borramos:

```sql
DELETE FROM calls_lena
WHERE locality IS NULL;
```

- `DELETE FROM calls_lena`: «borra filas de la tabla `calls_lena`». La tabla en sí se queda; solo se van las filas.
- `WHERE locality IS NULL`: «las que tienen la localidad vacía». Sin condición se borrarían todas las filas, y la tabla quedaría vacía.

`Updated Rows 185`, como en la predicción. Comprobamos cuántas filas quedan:

```sql
SELECT count(*)
FROM calls_lena;
```

`399` = 584 − 185. Todo cuadra, así que lo repasamos con bolígrafo:

```sql
COMMIT;
```

`Updated Rows 0`. Ahora el cambio está guardado. La última comprobación, filas e incidencias:

```sql
SELECT count(*), sum(incidents)
FROM calls_lena;
```

`399` filas y `407` incidencias.

## 5. ¿Y si dentro de una transacción hay un error?

Si una nota dentro de una transacción termina con un error, ¿funcionarán las demás como siempre? Lo comprobamos. Cogemos el lápiz:

```sql
BEGIN;
```

`Updated Rows 0`. Intentamos escribir una fecha con una errata, el 32 de octubre:

```sql
UPDATE calls_lena
SET incident_date = '2018-10-32'
WHERE locality = 'Campumanes';
```

El servidor responde:

```text
SQL Error [22008]: ERROR: date/time field value out of range: "2018-10-32"
  Hint: Perhaps you need a different "DateStyle" setting.
  Position: 39
```

«El valor de la fecha está fuera del intervalo permitido». Esa fecha no existe. La pista sobre `DateStyle` (la forma de escribir las fechas) aquí no sirve: el problema no está en la forma de escribirla, sino en que octubre no tiene día 32.

Ahora pedimos lo más sencillo, contar las filas:

```sql
SELECT count(*)
FROM calls_lena;
```

El servidor responde:

```text
SQL Error [25P02]: ERROR: current transaction is aborted, commands ignored until end of transaction block
```

«La transacción actual está interrumpida; las órdenes no se ejecutan hasta el final de la transacción». El servidor razona así: en este grupo de cambios algo ha ido mal, y todo lo que había en él es sospechoso. Por eso no ejecuta ni siquiera un recuento mientras no cerremos la transacción.

Solo se puede cerrar de una manera: borrando el lápiz.

```sql
ROLLBACK;
```

`Updated Rows 0`. El servidor vuelve a responder:

```sql
SELECT count(*)
FROM calls_lena;
```

`399`: lo que guardamos en el apartado anterior.

**Regla.** Después de un error dentro de una transacción, el servidor espera un `ROLLBACK`. Lo ejecutamos y empezamos de nuevo.

## 6. Una nota que se puede ejecutar otra vez

Volvamos a la idea del principio de la lección. La nota `DROP TABLE IF EXISTS` funciona igual exista la tabla o no. ¿Para qué sirve? Las notas se reúnen en un script, un archivo que se ejecuta entero. Si el script se corta a mitad de camino, por ejemplo porque se pierde la conexión con el servidor, lo natural es volver a ejecutarlo sin más. Pero entonces las primeras notas se ejecutarán por segunda vez. ¿Qué les pasará?

Lo comprobamos con el diccionario. Lena ya está en él. Una escritura normal chocará con la clave primaria:

```sql
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Lena', '33033');
```

El error `23505`: `duplicate key value violates unique constraint "municipality_codes_pkey"`. Un script con una nota así se detendrá al ejecutarlo otra vez.

Pero al servidor se le puede decir de antemano qué hacer si hay una repetición: «si esa fila ya existe, no hagas nada»:

```sql
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Lena', '33033')
ON CONFLICT DO NOTHING;
```

- `ON CONFLICT`: «en caso de choque», es decir, si la fila nueva incumple la clave.
- `DO NOTHING`: «no hagas nada».

`Updated Rows 0`, y no hay error. Ejecutemos esta nota las veces que la ejecutemos, el diccionario no cambiará.

Del mismo modo se puede escribir la creación de una tabla: `CREATE TABLE IF NOT EXISTS`, «crea la tabla si todavía no existe». Lo comprobamos con la tabla de referencia de municipios, que ya tenemos:

```sql
CREATE TABLE IF NOT EXISTS municipalities (
    ine_code text PRIMARY KEY,
    name     text NOT NULL
);
```

`Updated Rows 0`, y no hay error. DBeaver abrirá abajo el panel **Output** con el mensaje `relation "municipalities" already exists, skipping`, «la tabla ya existe, la salto». La tabla de referencia se ha quedado como estaba, con sus 78 filas. Sin las palabras `IF NOT EXISTS`, la misma nota habría terminado con el error `42P07`.

**Regla.** Las notas de un script se escriben de forma que ejecutarlas otra vez no rompa nada: `IF EXISTS`, `IF NOT EXISTS`, `ON CONFLICT DO NOTHING`.

## 7. Quitamos la copia

La copia ha cumplido su función. La tabla de llamadas de verdad no ha cambiado en ningún momento. Borramos la copia:

```sql
DROP TABLE calls_lena;
```

DBeaver lo volverá a preguntar en la ventana **Execute drop queries**; no marcamos la casilla y pulsamos **OK**. `Updated Rows 0`.

## Con cualquier otro dato

Cualquier cambio de datos, en cualquier base de datos, sigue el mismo orden:

| paso | qué hacemos | para qué |
|---|---|---|
| 1. Copia o transacción | probamos en una copia, y en la tabla de verdad, solo después de `BEGIN` | para que un error se pueda borrar |
| 2. Predicción | un recuento con la misma condición | saber de antemano cuántas filas cambiarán |
| 3. Cambio | `UPDATE … SET … WHERE` o `DELETE FROM … WHERE` | el propio trabajo |
| 4. Comprobación | ¿coincide `Updated Rows` con la predicción?, ¿el resultado es correcto? | atrapar el error antes de guardar |
| 5. Decisión | `COMMIT` o `ROLLBACK` | guardar o borrar |

Un caso frecuente en el trabajo es una descarga de datos nueva. Supongamos que el INE ha enviado una tabla de municipios en la que el municipio con el código `33023` no se llama «Franco, El», sino «El Franco». Ya tenemos una fila con ese código, y un `INSERT` simple chocará con la clave. `DO NOTHING` tampoco sirve: dejaría el nombre antiguo. Hace falta una tercera forma: «si esa fila ya existe, actualízala con los valores de la descarga nueva». La probamos con el lápiz y después la borramos.

```sql
BEGIN;
```

`Updated Rows 0`.

```sql
INSERT INTO municipalities (ine_code, name)
VALUES ('33023', 'El Franco')
ON CONFLICT (ine_code) DO UPDATE
SET name = EXCLUDED.name;
```

- `ON CONFLICT (ine_code)`: «si se repite el código». Entre paréntesis va la clave con la que el servidor busca la fila ya escrita.
- `DO UPDATE SET name = EXCLUDED.name`: «entonces actualiza su nombre». `EXCLUDED` («excluida») es la fila que intentábamos insertar y que el servidor no ha insertado por la repetición, es decir, los datos de la descarga nueva.

`Updated Rows 1`: la fila con el código `33023` se ha actualizado, y no ha aparecido ninguna fila nueva. Borramos el lápiz:

```sql
ROLLBACK;
```

`Updated Rows 0`. En la tabla de referencia vuelve a poner «Franco, El».

## Guardamos la hoja

`⌘S` → botón derecho en la pestaña → **Rename File** → `04_03_changes.sql`. Las hojas se renombran y se borran solo en DBeaver. Si se borra el archivo de la hoja en Finder mientras la hoja está abierta, DBeaver mostrará en la pestaña `File not found`.

## Trucos de programador

A una nota de cambio se le puede pedir que muestre las filas que ha cambiado: para eso se escribe al final `RETURNING *`, «devuelve todas las columnas de las filas cambiadas». Lo probamos con el lápiz y después lo borramos.

```sql
BEGIN;
```

`Updated Rows 0`.

```sql
UPDATE municipalities
SET name = 'El Franco'
WHERE ine_code = '33023'
RETURNING *;
```

En lugar de un número, DBeaver muestra la propia fila cambiada: `33023`, `El Franco`. Así se ve enseguida que ha cambiado justo lo que queríamos.

```sql
ROLLBACK;
```

`Updated Rows 0`. La tabla de referencia está como antes:

```sql
SELECT * FROM municipalities WHERE ine_code = '33023';
```

`Franco, El`.

## Dato curioso

El sentido estricto de la transacción lo dio Jim Gray, de IBM, en la década de 1970: es una unidad de trabajo que se hace entera o no se hace, aunque a mitad de camino se corte la luz [3]. En 1998 recibió el premio Turing por sus trabajos sobre bases de datos y procesamiento de transacciones [3]. Cada vez que escribimos `BEGIN` y `ROLLBACK`, usamos lo que se inventó entonces.

## Errores posibles

**`relation "calls_lena" already exists`, código `42P07`.** Ha quedado una tabla con ese nombre de ejercicios anteriores o de una vez anterior que se hizo la lección. Ejecutamos `DROP TABLE IF EXISTS calls_lena;` y creamos la copia de nuevo.

**Han cambiado más filas que en la predicción.** La condición describe otras filas. Si la nota iba después de `BEGIN`, ejecutamos `ROLLBACK`. Si iba sin transacción, el cambio ya está guardado.

**La ventana «Execute dangerous queries».** La nota no tiene `WHERE`. Casi siempre es un error: pulsamos **Cancel** y añadimos la condición.

**`current transaction is aborted`, código `25P02`.** Antes hubo un error en esta transacción. Ejecutamos `ROLLBACK` y empezamos de nuevo.

**El aviso `there is no transaction in progress`, código `25P01`.** No es un error, sino un aviso: se ha ejecutado `COMMIT` o `ROLLBACK` sin una transacción abierta. El servidor no ha hecho nada. Si no hubo `BEGIN`, todos los cambios anteriores ya están guardados.

**Hemos abierto una transacción y la hemos olvidado.** Otros programas no ven nuestros cambios y se quedan esperando si quieren cambiar esas mismas filas. Cada `BEGIN` lo cerramos justo después de comprobar.

**El texto de la hoja se ha desplazado a la derecha.** No afecta a las notas. Lo devolvemos con `⌘Z` o con `⌘A` y después `⇧⇥`.

## Lo que hemos entendido

En una base de datos no se señala una celda: se describen las filas con una condición, y el servidor cambia todas las filas que la cumplen.

- `UPDATE … SET … WHERE` cambia valores, y `DELETE FROM … WHERE` borra filas. Sin `WHERE` se ve afectada toda la tabla, y los valores antiguos ya no se pueden recuperar después de guardar.
- Por eso, primero la predicción: un recuento con la misma condición.
- La transacción funciona como un lápiz: después de `BEGIN`, los cambios se pueden comprobar y guardar (`COMMIT`) o borrar (`ROLLBACK`). Después de un error dentro de una transacción solo sirve `ROLLBACK`.
- `IF EXISTS`, `IF NOT EXISTS` y `ON CONFLICT DO NOTHING` hacen que las notas se puedan ejecutar otra vez sin peligro.
- `ON CONFLICT (clave) DO UPDATE SET … = EXCLUDED.…` actualiza una fila ya escrita con los valores de una descarga nueva.
- Los cambios conviene probarlos en una copia, y la copia la da `CREATE TABLE … AS`.

Este orden lo usaremos cada vez que lleguen datos nuevos a la base de datos del proyecto: predicción, lápiz, cambio, comprobación, decisión.

## Tres preguntas

**1. ¿Por qué es peligrosa una nota `UPDATE` sin `WHERE`, y por qué no se puede «corregir otra vez» sin más?**

:::{dropdown} Respuesta

La condición describe qué filas cambiar. Sin condición encaja cada fila, y cambia toda la tabla: en nuestro caso, las 584 filas se convirtieron en Campumanes. No se puede volver atrás porque los valores antiguos se han borrado: ya no hay forma de saber qué filas eran Pola de Lena y cuáles Sotiello.
:::

**2. ¿Qué hacen `BEGIN`, `COMMIT` y `ROLLBACK`?**

:::{dropdown} Respuesta

`BEGIN` abre una transacción: los cambios que vienen después todavía no son definitivos. `COMMIT` los guarda todos a la vez, y `ROLLBACK` los deshace todos. Sin `BEGIN`, cada nota se guarda enseguida.
:::

**3. ¿Por qué la primera nota de la lección es `DROP TABLE IF EXISTS calls_lena`?**

:::{dropdown} Respuesta

Puede haber quedado una tabla con ese nombre de ejercicios anteriores, y entonces `CREATE TABLE calls_lena` terminaría con el error `42P07`. `IF EXISTS` quita la tabla si existe y no hace nada si no existe. La nota funciona igual en los dos casos, así que la lección se puede empezar tantas veces como queramos.
:::

## Calentamiento

Los cinco primeros ejercicios recorren los pasos de la lección con una copia de las llamadas de Teverga.

**4. Creamos la copia `calls_teverga` de forma que las notas se puedan ejecutar otra vez. ¿Cuántas filas tiene?**

:::{dropdown} Respuesta

Primero quitamos la copia, si ha quedado de la vez anterior (DBeaver lo volverá a preguntar; pulsamos **OK**):

```sql
DROP TABLE IF EXISTS calls_teverga;
```

`Updated Rows 0`. Creamos la copia:

```sql
CREATE TABLE calls_teverga AS
SELECT *
FROM calls_112
WHERE municipality = 'Teverga';
```

`Updated Rows 107`.
:::

**5. Corregimos `SAN MARTIN` a `San Martín`: primero la predicción, después el cambio.**

:::{dropdown} Respuesta

La predicción:

```sql
SELECT count(*) FROM calls_teverga WHERE locality = 'SAN MARTIN';
```

`9`. El cambio:

```sql
UPDATE calls_teverga
SET locality = 'San Martín'
WHERE locality = 'SAN MARTIN';
```

`Updated Rows 9`, como en la predicción.
:::

**6. Con el lápiz, borramos las filas sin localidad y comprobamos el número de filas.**

:::{dropdown} Respuesta

```sql
BEGIN;
```

`Updated Rows 0`.

```sql
DELETE FROM calls_teverga
WHERE locality IS NULL;
```

`Updated Rows 37`.

```sql
SELECT count(*) FROM calls_teverga;
```

`70` = 107 − 37.
:::

**7. Guardamos el cambio y comprobamos las filas y las incidencias.**

:::{dropdown} Respuesta

```sql
COMMIT;
```

`Updated Rows 0`.

```sql
SELECT count(*), sum(incidents) FROM calls_teverga;
```

`70` filas y `74` incidencias.
:::

**8. Escribimos Teverga en el diccionario de forma que la nota se pueda repetir, y borramos la copia.**

:::{dropdown} Respuesta

```sql
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Teverga', '33072')
ON CONFLICT DO NOTHING;
```

`Updated Rows 0`: Teverga ya existe, y no hay error. Borramos la copia (DBeaver lo volverá a preguntar; pulsamos **OK**):

```sql
DROP TABLE calls_teverga;
```

`Updated Rows 0`.
:::

Los tres últimos ejercicios son sobre lo que ya hemos visto.

**9. ¿En qué año tuvo Lena más incidencias?**

:::{dropdown} Respuesta

```sql
SELECT extract(year FROM incident_date) AS year, sum(incidents) AS incidents
FROM calls_112
WHERE municipality = 'Lena'
GROUP BY extract(year FROM incident_date)
ORDER BY sum(incidents) DESC
LIMIT 1;
```

En 2018, con `98` incidencias.
:::

**10. ¿Cuántas localidades distintas tiene anotadas Lena?**

:::{dropdown} Respuesta

```sql
SELECT count(DISTINCT locality)
FROM calls_112
WHERE municipality = 'Lena';
```

`72`. `count(DISTINCT …)` no cuenta el valor vacío.
:::

**11. ¿Cuántas incidencias por cada 1000 habitantes tuvo Lena en 2018?**

:::{dropdown} Respuesta

```sql
SELECT sum(c.incidents) AS incidents,
       p.population,
       round(sum(c.incidents) * 1000.0 / p.population, 2) AS per_1000
FROM calls_112 c
JOIN municipality_codes m ON m.name_112 = c.municipality
JOIN population p ON p.ine_code = m.ine_code
                 AND p.year = extract(year FROM c.incident_date)
WHERE c.municipality = 'Lena'
  AND extract(year FROM c.incident_date) = 2018
GROUP BY p.population;
```

98 incidencias para 11 086 habitantes, `8.84` por cada 1000.
:::

## Fuentes

1. PostgreSQL 18 Documentation, UPDATE, DELETE, INSERT (ON CONFLICT), CREATE TABLE AS, CREATE TABLE (IF NOT EXISTS), DROP TABLE — https://www.postgresql.org/docs/18/sql-commands.html (consultado el 19.12.2026). Códigos `42P07`, `22008`, `25P02`, `25P01`, `23505` — Appendix A. PostgreSQL Error Codes, https://www.postgresql.org/docs/18/errcodes-appendix.html (consultado el 20.12.2026).
2. PostgreSQL 18 Documentation, 3.4. Transactions — https://www.postgresql.org/docs/18/tutorial-transactions.html (consultado el 19.12.2026).
3. A.M. Turing Award, Jim Gray — https://amturing.acm.org/award_winners/gray_3649936.cfm (consultado el 19.12.2026).
4. INE, «Asturias: Población por municipios y sexo» (tabla 2886) — https://www.ine.es/jaxiT3/Tabla.htm?t=2886 (consultado el 20.12.2026). CC BY 4.0, «Elaboración propia con datos extraídos del sitio web del INE: www.ine.es».
5. Ficha de los datos del libro, `data/README.md` — https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md (consultado el 20.12.2026). «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» Todos los números de la lección se han obtenido con consultas a la base de datos.
