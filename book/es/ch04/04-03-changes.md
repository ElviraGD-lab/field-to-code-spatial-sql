---
title: "Lección 4.3. Cambiamos los datos con seguridad"
---

## Lo que ya sabemos

**Lo que ya tenemos.** Cuatro tablas relacionadas, con claves. Sabemos crear tablas, cambiar su estructura, añadir filas y seleccionarlas con una condición `WHERE`.

**Lo que aún no podemos hacer.** Corregir un valor en una fila ya escrita. Borrar una parte de las filas. Deshacer un cambio si nos equivocamos. Y ejecutar una nota por segunda vez sin que choque con una clave.

**Lo que haremos hoy.** Cómo se corrigen los datos en una base de datos y cómo conseguir que un error se pueda deshacer.

## La idea equivocada: «corregir es como en Excel»

En Excel vemos una celda, hacemos clic en ella y escribimos el valor nuevo. Parece que en una base de datos es igual.

Pero en una base de datos no se puede señalar una celda con el dedo. **Describimos qué filas hay que cambiar** con una condición: «donde la localidad esté escrita como CAMPOMANES». Y el servidor cambia **todas** las filas que encajan con la descripción.

Un ejemplo sobre el papel, un registro de seis filas:

| fila | localidad |
|---|---|
| 1 | CAMPOMANES |
| 2 | POLA DE LENA |
| 3 | CAMPOMANES |
| 4 | PAJARES |
| 5 | (vacío) |
| 6 | CAMPOMANES |

«Cambia la localidad a Campumanes donde sea CAMPOMANES»: cambiarán las filas 1, 3 y 6. «Cambia la localidad a Campumanes», sin condición: cambiarán las seis, y Pajares también pasará a ser Campumanes.

**Un error en la condición cambia las filas que no son, y una condición olvidada las cambia todas.**

## Concepto 1. La copia de trabajo

**En pocas palabras:** para aprender y probar hay que usar una copia de la tabla, no la de verdad.

Las llamadas de verdad las necesitamos enteras en todas las lecciones siguientes. Por eso hacemos una copia de las llamadas de Lena y la cambiamos a ella. En el trabajo se hace lo mismo.

## Concepto 2. El cambio con una condición

**En pocas palabras:** la nota «cambia» dice qué valor escribir en qué columna y en qué filas.

La nota suena como una frase: «cambia la tabla, escribe en la columna este valor, donde se cumpla la condición». Las filas que no cumplen la condición se quedan como estaban.

## Concepto 3. El borrado con una condición

**En pocas palabras:** la nota «borra» quita las filas que cumplen la condición. La tabla en sí se queda.

Sin condición se borran todas las filas, y la tabla queda vacía.

## Concepto 4. La predicción

**En pocas palabras:** antes de cambiar, contamos las filas que cumplen la misma condición.

Nos preguntamos: ¿cuántas filas vamos a cambiar? La respuesta la da un recuento con la misma condición. Si después el servidor dice que ha cambiado otro número, es que la condición describe otras filas de las que pensábamos.

## Concepto 5. La transacción

**En pocas palabras:** una transacción es un grupo de cambios que se guardan todos juntos o no se guardan.

Imaginemos que las correcciones de la libreta de campo primero las escribimos a lápiz. Comprobamos si cuadran las sumas y si no hemos tocado una fila ajena, y solo después las repasamos con bolígrafo. Si algo no está bien, borramos el lápiz.
- `BEGIN`: hemos cogido el lápiz.
- Los cambios que vienen después solo los vemos nosotros; para los demás, la tabla sigue como antes.
- `COMMIT`: lo hemos repasado con bolígrafo, y los cambios están guardados.
- `ROLLBACK`: lo hemos borrado, como si no hubiera pasado nada.

Sin `BEGIN`, cada nota es su propia pequeña transacción, que el servidor repasa con bolígrafo enseguida. Después ya no se puede deshacer.

## Concepto 6. Una transacción rota

**En pocas palabras:** si dentro de una transacción una nota termina con un error, el servidor no ejecuta nada más hasta que se cierre la transacción.

El servidor razona así: en este grupo de cambios algo ha ido mal, y todo lo que había en él es sospechoso. Por eso no ejecuta ni siquiera un simple recuento. Solo hay una salida: `ROLLBACK`, y después empezar de nuevo.

## Concepto 7. Ejecutar otra vez

**En pocas palabras:** una nota se puede escribir de forma que una segunda ejecución no rompa nada.

Si escribimos en el diccionario una fila que ya existe, el servidor la rechaza por la clave. Pero podemos decir de antemano qué hacer en ese caso: «si esa fila ya existe, no hagas nada». Es `ON CONFLICT DO NOTHING`. Del mismo modo, una tabla se crea «si todavía no existe» (`IF NOT EXISTS`). Un script hecho con notas así se puede ejecutar otra vez sin miedo, por ejemplo después de un fallo.

## Lo escribimos en SQL

Cómo ejecutamos: una nota es un bloque gris y una pulsación de `⌘↩`. Si el texto de la hoja se ha desplazado a la derecha, no pasa nada: al servidor no le importan las sangrías. Se puede devolver a la izquierda con `⌘Z` justo después, o con `⌘A` y luego `⇧⇥`.

**Paso 1. La copia:**

```sql
CREATE TABLE calls_lena AS
SELECT *
FROM calls_112
WHERE municipality = 'Lena';
```

«Crea una tabla con la respuesta de la nota». En la copia entran las columnas y las filas, pero no las claves ni las reglas.

`Updated Rows 584`.

![Fig. 1. La copia creada (1): Updated Rows 584 (2); el mensaje de DBeaver (3).](../../images/ch04/04-03-01-copy.png)

Cuadramos la copia con la tabla de origen:

```sql
SELECT count(*), sum(incidents) FROM calls_lena;
```

`584` y `617`.

**Paso 2. El cambio con predicción.** La predicción:

```sql
SELECT count(*) FROM calls_lena WHERE locality = 'CAMPOMANES';
```

`32`. El cambio:

```sql
UPDATE calls_lena
SET locality = 'Campumanes'
WHERE locality = 'CAMPOMANES';
```

- `UPDATE calls_lena`: «cambia la tabla».
- `SET locality = 'Campumanes'`: «escribe en la columna este valor». Aquí `=` significa «escribe».
- `WHERE locality = 'CAMPOMANES'`: «donde la localidad sea ahora esta». Aquí `=` significa «compara».

`Updated Rows 32`, como en la predicción.

![Fig. 2. UPDATE (1): Updated Rows 32 (2).](../../images/ch04/04-03-02-update.png)

La comprobación:

```sql
SELECT count(*) FROM calls_lena WHERE locality = 'Campumanes';
```

`32`.

**Paso 3. Un error que deshacemos.** Cogemos el lápiz:

```sql
BEGIN;
```

`Updated Rows 0`. El campo **Auto** de arriba no cambia: hemos abierto la transacción con una orden escrita para el servidor, no con un botón de DBeaver.

«Olvidamos» la condición:

```sql
UPDATE calls_lena
SET locality = 'Campumanes';
```

DBeaver lo volverá a preguntar en la ventana **Execute dangerous queries**: es una nota sin `WHERE`, y se pueden perder datos. Las palabras de la ventana están un poco revueltas, pero el sentido es ese. En el trabajo real, aquí se pulsa **Cancel**. Ahora nos equivocamos a propósito y dentro de una transacción, así que pulsamos **OK**.

![Fig. 3. El aviso de una nota sin WHERE (1); pulsamos OK (2).](../../images/ch04/04-03-04-dangerous-query.png)

`Updated Rows 584`: han cambiado todas las filas. Lo comprobamos:

```sql
SELECT count(*) FROM calls_lena WHERE locality = 'Campumanes';
```

`584`: tanto Pola de Lena como Pajares se han convertido en Campumanes. Borramos el lápiz:

```sql
ROLLBACK;
```

`Updated Rows 0`. Lo comprobamos:

```sql
SELECT count(*) FROM calls_lena WHERE locality = 'Campumanes';
```

`32`, como antes del error.

![Fig. 4. Después de ROLLBACK (1), otra vez 32 (2).](../../images/ch04/04-03-06-rollback.png)

**Paso 4. Un cambio que guardamos.** Para un mapa por localidades, quitamos las filas sin localidad. La predicción:

```sql
SELECT count(*) FROM calls_lena WHERE locality IS NULL;
```

`185`. Cogemos el lápiz:

```sql
BEGIN;
```

`Updated Rows 0`. Borramos:

```sql
DELETE FROM calls_lena
WHERE locality IS NULL;
```

`DELETE FROM calls_lena`: «borra filas de la tabla»; `WHERE locality IS NULL`: «las que tienen la localidad vacía».

`Updated Rows 185`, como en la predicción. Lo comprobamos:

```sql
SELECT count(*) FROM calls_lena;
```

`399` = 584 − 185. Cuadra, así que lo repasamos con bolígrafo:

```sql
COMMIT;
```

`Updated Rows 0`. La última comprobación:

```sql
SELECT count(*), sum(incidents) FROM calls_lena;
```

`399` filas y `407` incidencias.

![Fig. 5. Después de COMMIT (1): 399 y 407 (2).](../../images/ch04/04-03-07-commit.png)

**Paso 5. Una transacción rota:**

```sql
BEGIN;
```

`Updated Rows 0`. Una fecha con una errata, el 32 de octubre:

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

Esa fecha no existe. La pista sobre `DateStyle` no sirve de nada: el problema no es el formato, sino la propia fecha.

![Fig. 6. La fecha con errata (1) y el rechazo (2).](../../images/ch04/04-03-08-bad-date.png)

Ahora, el recuento más sencillo:

```sql
SELECT count(*) FROM calls_lena;
```

El servidor responde:

```text
SQL Error [25P02]: ERROR: current transaction is aborted, commands ignored until end of transaction block
```

«La transacción está interrumpida; las órdenes no se ejecutan hasta que termine»: es el concepto 6.

![Fig. 7. El SELECT (1) no se ejecuta: la transacción está interrumpida (2).](../../images/ch04/04-03-09-aborted.png)

Cerramos la transacción:

```sql
ROLLBACK;
```

`Updated Rows 0`. El servidor vuelve a responder:

```sql
SELECT count(*) FROM calls_lena;
```

`399`.

**Paso 6. Ejecutar otra vez.** Una escritura normal de una fila que ya existe:

```sql
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Lena', '33033');
```

El error `23505`: Lena ya existe. Lo mismo, pero diciendo qué hacer si se repite:

```sql
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Lena', '33033')
ON CONFLICT DO NOTHING;
```

`Updated Rows 0`, y no hay error. Ejecutemos esta nota las veces que la ejecutemos, el diccionario no cambiará.

**Paso 7. Quitamos la copia:**

```sql
DROP TABLE calls_lena;
```

DBeaver lo volverá a preguntar en la ventana **Execute drop queries**; no marcamos la casilla y pulsamos **OK**. `Updated Rows 0`. La tabla de llamadas de verdad no ha cambiado en ningún momento.

## Con cualquier otro dato

El orden es el mismo en cualquier base de datos:
1. Una copia o una transacción.
2. La predicción: un recuento con la misma condición.
3. El cambio.
4. La comprobación.
5. La decisión: `COMMIT` o `ROLLBACK`.

Un caso frecuente es una entrega nueva de datos. Supongamos que el INE ha enviado una tabla de municipios en la que el municipio con el código `33023` no se llama «Franco, El», sino «El Franco». Ya tenemos una fila con ese código, y un `INSERT` simple chocará con la clave. Hace falta la segunda forma: «si esa fila ya existe, actualízala con los valores de la entrega nueva». La probamos dentro de una transacción y después la deshacemos.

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
- `DO UPDATE SET name = EXCLUDED.name`: «entonces actualiza su nombre». `EXCLUDED` es la fila que intentábamos insertar y que el servidor no ha insertado por la repetición, es decir, los datos de la entrega nueva.

`Updated Rows 1`: la fila con el código `33023` se ha actualizado, y no ha aparecido ninguna fila nueva. Lo deshacemos:

```sql
ROLLBACK;
```

`Updated Rows 0`. En la tabla de referencia vuelve a poner «Franco, El».

## Guardamos la hoja

`⌘S` → **Rename File** → `04_03_changes.sql`. Las hojas se renombran y se borran solo en DBeaver. Si se borra el archivo en Finder mientras la hoja está abierta, DBeaver mostrará `File not found`.

## Trucos de programador

A una nota de cambio se le puede pedir que muestre las filas que ha cambiado: para eso se escribe al final `RETURNING *`. Lo probamos dentro de una transacción y después lo deshacemos.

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

En lugar de un número, DBeaver muestra la propia fila cambiada: `33023`, `El Franco`.

![Fig. 8. UPDATE con RETURNING (1) muestra la fila cambiada (2).](../../images/ch04/04-03-12-returning.png)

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

**Han cambiado más filas que en la predicción.** La condición describe otras filas. Si la nota iba después de `BEGIN`, ejecutamos `ROLLBACK`. Si iba sin transacción, el cambio ya está guardado.

**La ventana «Execute dangerous queries».** La nota no tiene `WHERE`. Casi siempre es un error: pulsamos **Cancel** y añadimos la condición.

**`current transaction is aborted`, código `25P02`.** Antes hubo un error en la transacción. Ejecutamos `ROLLBACK` y empezamos de nuevo.

**`there is no transaction in progress`.** Se ha ejecutado `COMMIT` o `ROLLBACK` sin una transacción abierta. Si no hubo `BEGIN`, todo está ya guardado.

**Hemos abierto una transacción y la hemos olvidado.** Otros programas no ven nuestros cambios y se quedan esperando si quieren cambiar esas mismas filas. Cada `BEGIN` lo cerramos justo después de comprobar.

**El texto de la hoja se ha desplazado a la derecha.** No afecta a las notas. Lo devolvemos con `⌘Z` o con `⌘A` y después `⇧⇥`.

## Lo que hemos entendido

En una base de datos no se señala una celda: se describen las filas con una condición, y el servidor cambia todas las filas que la cumplen.
- `UPDATE … SET … WHERE` cambia valores, y `DELETE FROM … WHERE` borra filas. Sin `WHERE` se ve afectada toda la tabla.
- Por eso, primero la predicción: un recuento con la misma condición.
- La transacción funciona como un lápiz: después de `BEGIN`, los cambios se pueden comprobar y guardar (`COMMIT`) o borrar (`ROLLBACK`). Después de un error dentro de una transacción solo sirve `ROLLBACK`.
- `ON CONFLICT DO NOTHING` e `IF NOT EXISTS` hacen que las notas se puedan ejecutar otra vez sin peligro.
- Los cambios conviene probarlos en una copia, y la copia la da `CREATE TABLE … AS`.

## Tres preguntas

**1. ¿Por qué es peligrosa una nota `UPDATE` sin `WHERE`?**

:::{dropdown} Respuesta

La condición describe qué filas cambiar. Sin condición encaja cada fila, y cambia toda la tabla. En nuestro caso, las 584 filas se convirtieron en Campumanes.
:::

**2. ¿Qué hacen `BEGIN`, `COMMIT` y `ROLLBACK`?**

:::{dropdown} Respuesta

`BEGIN` abre una transacción: los cambios que vienen después no están guardados definitivamente. `COMMIT` los guarda todos a la vez, y `ROLLBACK` los deshace todos. Sin `BEGIN`, cada nota se guarda enseguida.
:::

**3. ¿Por qué una nota con `ON CONFLICT DO NOTHING` se puede ejecutar muchas veces?**

:::{dropdown} Respuesta

El servidor se salta sin error la fila que ya existe y añade las nuevas. Después de cada ejecución, el resultado es el mismo.
:::

## Calentamiento

Los cinco primeros ejercicios recorren los pasos de la lección con una copia de las llamadas de Teverga.

**4. Creamos la copia `calls_teverga`. ¿Cuántas filas tiene?**

:::{dropdown} Respuesta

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

`Updated Rows 9`.
:::

**6. Dentro de una transacción, borramos las filas sin localidad y comprobamos el número de filas.**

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

Los tres últimos ejercicios son sobre lo que ya hemos visto.
:::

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

1. PostgreSQL 18 Documentation, UPDATE, DELETE, INSERT (ON CONFLICT), CREATE TABLE AS — https://www.postgresql.org/docs/18/sql-commands.html (consultado el 19.12.2026).
2. PostgreSQL 18 Documentation, 3.4. Transactions — https://www.postgresql.org/docs/18/tutorial-transactions.html (consultado el 19.12.2026).
3. A.M. Turing Award, Jim Gray — https://amturing.acm.org/award_winners/gray_3649936.cfm (consultado el 19.12.2026).
4. Ficha de los datos del libro, `data/README.md` — https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md.
