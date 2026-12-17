---
title: "Lección 3.2. Calculamos en la consulta"
---

Hasta ahora, el servidor nos devolvía los valores tal como están en la tabla, o contaba filas enteras. Hoy vamos a calcular directamente en la nota, fila a fila: sacar de una fecha el año y el mes, rotular las filas con una regla propia mediante `CASE`, trabajar con texto y poner una marca comprensible en lugar de `NULL`. Saldrán columnas nuevas que no existen en la tabla: el servidor las calcula solo para nuestra respuesta.

Trabajamos con la tabla `calls_112` de la lección 2.3.


## Calentamiento

Respondemos nosotros, sin pista; las respuestas están al final de la lección.

**1.** ¿Cuál de las dos palabras ejecuta primero el servidor, `AND` u `OR`, y qué se deduce de ello?

:::{dropdown} Respuesta
`AND`: une con más fuerza, como la multiplicación en aritmética. Por eso, en una nota con `AND` y `OR`, siempre ponemos paréntesis.
:::

**2.** ¿Entran los extremos del intervalo en `BETWEEN '2018-10-27' AND '2018-10-29'`?

:::{dropdown} Respuesta
Sí, entran los dos: es lo mismo que `>= '2018-10-27' AND <= '2018-10-29'`.
:::

**3.** ¿Por qué la nota `WHERE locality = 'VILLANUEVA'` no responde a una pregunta sobre un solo pueblo?

:::{dropdown} Respuesta
Hay 14 `VILLANUEVA`, en 14 municipios distintos. El lugar lo da la pareja «municipio + localidad».
:::

**4.** ¿En qué se diferencian `count(*)` y `count(locality)`?

:::{dropdown} Respuesta
`count(*)` cuenta todas las filas; `count(locality)`, solo las filas en las que `locality` tiene valor, no `NULL`.
:::

## Una hoja nueva

En **Connections** seleccionamos **pajares** y después **SQL ▾ → New SQL script**. Todas las notas de la lección las escribimos en esta hoja, cada una en una línea nueva.

## El año y el mes de una fecha: `extract`

Volvemos a las 13 filas de Pajares de la lección 3.1 y les preguntamos algo nuevo: en qué año y en qué mes ocurrió cada una. De una fecha se puede sacar cualquiera de sus partes:

```sql
SELECT incident_date,
       extract(year FROM incident_date) AS year,
       extract(month FROM incident_date) AS month,
       incident_type,
       incidents
FROM calls_112
WHERE locality = 'PAJARES'
ORDER BY incident_date;
```

Vamos palabra por palabra:

- **`extract(year FROM incident_date)`**: «saca el año de la fecha». Entre paréntesis va primero **qué** sacar (`year`, el año; `month`, el mes, de 1 a 12), después la palabra `FROM` y **de dónde** [1].
- Este `FROM` no tiene nada que ver con el `FROM calls_112` de más abajo. Igual que en la lección 3.1 el `AND` de dentro de `BETWEEN` no era el «y» lógico. En SQL las palabras se repiten, y su sentido lo da el sitio que ocupan en la nota.
- **`AS year`, `AS month`**: los nombres de las columnas nuevas de la respuesta.
- **`WHERE locality = 'PAJARES'`**: en la lección 3.1 vimos que el nombre está escrito exactamente así, de modo que ya no hace falta `LIKE`; basta con `=`.

Cómo trabaja el servidor con una nota así. Para cada fila de Pajares **calcula** dos valores nuevos. Tomemos la primera fila: la fecha `2016-02-15`. De ella, `extract(year …)` dará 2016, y `extract(month …)`, 2. En la tabla no hay columnas así ni las habrá: el servidor las ha calculado solo para esta respuesta, como `n_rows` en la lección 3.1.

| `incident_date` | `year` | `month` |
|---|---|---|
| 2016-02-15 | 2016 | 2 |
| 2017-10-13 | 2017 | 10 |

`⌘↩`:

![Fig. 1. La nota con extract (1); las columnas nuevas year y month con el icono 123 (2); han llegado 13 filas (3).](../../images/ch03/03-02-01-extract.png)

**13 filas**, las mismas que en la lección 3.1. `year` y `month` llevan el icono `123`: `extract` devuelve un **número** [1], y por eso DBeaver ha alineado los valores a la derecha.

El año aparece como `2,016`. Es la coma inglesa de los miles que ya conocemos de la lección 3.1: DBeaver la pone en cualquier número mayor que 999. En `23,314` no molestaba, pero un año con coma se lee de forma muy rara. Dentro de un paso veremos cómo evitarlo.

Miremos ahora la columna `month`. La última fila, la decimotercera, no cabe en la pantalla, pero la vimos en la lección 3.1: 2026-03-03, marzo. Repartimos los meses:

| Meses | Filas | Cuántas |
|---|---|---|
| noviembre–marzo (11, 12, 1, 2, 3) | 1, 3, 4, 5, 6, 7, 8, 9, 11, 12, 13 | 11 |
| los demás (10, 6) | 2, 10 | 2 |

11 de los 13 registros caen en los meses de noviembre a marzo. Es una observación sobre 13 filas de una sola localidad, no una conclusión: son muy pocas filas para afirmar nada. Pero plantea la pregunta correcta, y volveremos a ella cuando sepamos contar por grupos en toda la tabla.

## La fecha como texto: `to_char`

En la lección 2.3, la función `to_date` convertía el texto `15/06/2012` en una fecha según el patrón `DD/MM/YYYY`. Tiene una pareja que trabaja en sentido contrario: **`to_char` toma una fecha y la escribe como texto según un patrón** [2]. Los patrones son los que ya conocemos, más uno nuevo:

```sql
SELECT incident_date,
       to_char(incident_date, 'YYYY') AS year_text,
       to_char(incident_date, 'MM') AS month_num,
       to_char(incident_date, 'Mon') AS month_name,
       incident_type
FROM calls_112
WHERE locality = 'PAJARES'
ORDER BY incident_date;
```

- **`'YYYY'`**: el año con cuatro cifras.
- **`'MM'`**: el número del mes con dos cifras, de `01` a `12` [2]. Febrero no se escribirá `2`, sino `02`, con un cero delante.
- **`'Mon'`**: el nombre corto del mes, con mayúscula inicial, tres letras en inglés: `Feb`, `Oct`, `Jan` [2].

En qué se diferencia de `extract`:

| Fecha | `extract(month …)` | `to_char(…, 'MM')` | `to_char(…, 'Mon')` |
|---|---|---|---|
| 2016-02-15 | 2, número | `02`, texto | `Feb`, texto |
| 2017-10-13 | 10, número | `10`, texto | `Oct`, texto |

![Fig. 2. La nota con to_char (1); tres columnas nuevas con el icono A-Z (2).](../../images/ch03/03-02-02-to-char.png)

Las tres columnas nuevas llevan el icono `A-Z`: `to_char` siempre devuelve texto. Los valores van alineados a la izquierda, como cualquier texto. En el año no hay coma: para DBeaver, `'2016'` son cuatro caracteres seguidos, como una palabra, y la coma de los miles solo la pone en los números. Y `MM` ha dado, tal como debía, el cero delante: `02`, `01`, `06`.

De aquí sale una regla sencilla:

| Hace falta | Usamos | Obtenemos |
|---|---|---|
| contar, comparar, sumar | `extract` | un número |
| leer, mostrar en un informe | `to_char` | un texto |

El texto tiene un precio. Los meses como texto se comparan como palabras, letra por letra: por orden alfabético, `Apr` va antes que `Jan`, y `Dec`, antes que `Feb`. Es el mismo problema que con las fechas como texto de la lección 2.3. Por eso ordenamos y contamos por el número o por la fecha, y el texto lo dejamos para la vista.

## Un rótulo propio: `CASE`

Hemos visto que los registros de Pajares caen sobre todo en los meses de noviembre a marzo. Vamos a pedirle al servidor que rotule él mismo cada fila: a qué periodo pertenece. Para eso existe `CASE`, «elección según condiciones»:

```sql
SELECT incident_date,
       extract(month FROM incident_date) AS month,
       CASE
           WHEN extract(month FROM incident_date) IN (11, 12, 1, 2, 3) THEN 'Nov-Mar'
           ELSE 'Apr-Oct'
       END AS season,
       incident_type
FROM calls_112
WHERE locality = 'PAJARES'
ORDER BY incident_date;
```

`CASE` es una pequeña tabla de reglas dentro de la nota. Quien haya usado la función SI de Excel la reconocerá, solo que escrita con palabras:

- **`CASE`** abre la elección.
- **`WHEN condición THEN valor`**: «cuando la condición se cumpla, escribe este valor». La condición aquí es conocida: el mes `IN` una lista, de la lección 3.1.
- **`ELSE valor`**: «en todos los demás casos, escribe esto».
- **`END`** cierra la elección, y `AS season` le da nombre a la columna nueva.

El servidor recorre esta elección en cada fila:

| Fecha | Mes | ¿El mes está en la lista (11, 12, 1, 2, 3)? | `season` |
|---|---|---|---|
| 2016-02-15 | 2 | sí → `THEN` | `Nov-Mar` |
| 2017-10-13 | 10 | no → `ELSE` | `Apr-Oct` |

Dos cosas más sobre `CASE` [3]:

- Puede haber varias condiciones `WHEN`, una debajo de otra. El servidor las comprueba **de arriba abajo** y se detiene en la primera que se cumple; las demás ya no las mira. El orden de las condiciones importa.
- Si no escribimos `ELSE` y no se cumple ninguna condición, el resultado es `NULL`, «valor desconocido».

Los rótulos `'Nov-Mar'` y `'Apr-Oct'` los hemos inventado nosotros: es texto normal entre comillas, como `'PAJARES'`. Nombramos los periodos por sus meses, y no «invierno» y «verano», para que el rótulo diga exactamente lo que comprueba la regla.

![Fig. 3. La elección CASE (1); la columna nueva season (2).](../../images/ch03/03-02-03-case.png)

`season` lleva el icono `A-Z`: los rótulos son texto. `Apr-Oct` aparece en las filas 2 (octubre) y 10 (junio), y en todas las demás, `Nov-Mar`. Las filas 12 y 13 quedan fuera de la pantalla; son noviembre y marzo. En total, 11 filas `Nov-Mar` y 2 filas `Apr-Oct`, como habíamos contado en el primer paso.

En esta respuesta el mes aparece sin coma: `2`, `10`. La coma de los miles solo aparece en los números mayores que 999.

Lo importante de este paso. Hace un momento rotulábamos las filas a ojo, mirando una captura. Ahora el rótulo lo pone el servidor, con la regla que le hemos escrito. A ojo se pueden revisar 13 filas, pero no 32 847, y a la regla le da igual cuántas filas haya.

## Trabajamos con texto

Tomamos el día de la nevada, el 28 de octubre de 2018, en Lena: en la lección 2.2 vimos que ese día allí hay 15 filas. Miramos los nombres de las localidades y le pedimos al servidor que los transforme de tres maneras:

```sql
SELECT locality,
       initcap(locality) AS locality_title,
       length(locality) AS n_letters,
       municipality || ' / ' || locality AS place,
       incident_type
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date = '2018-10-28'
ORDER BY locality;
```

- **`initcap(locality)`**: cada palabra con la primera letra en mayúscula y el resto en minúsculas: `CAMPOMANES` → `Campomanes`. El nombre viene de *initial capitals*, «mayúsculas iniciales». Para la función, una palabra es una serie de letras y cifras seguidas entre otros caracteres [4].
- **`length(locality)`**: cuántos caracteres tiene el texto [4]. Los espacios y los paréntesis también cuentan.
- **`||`**: dos barras verticales, que **pegan** textos [4]. `municipality || ' / ' || locality` significa: el municipio, después el texto `' / '` y después la localidad. En el teclado del Mac, la barra `|` se escribe con `⌥` + `1` en la distribución española y con `⇧` + `\` en la inglesa.

**Predicción.** ¿Qué saldrá en la columna `place` en las filas sin localidad, es decir, con `NULL`? ¿Solo `Lena / `, una celda vacía u otra cosa?

Para una fila:

| `locality` | `initcap` | `length` | `municipality \|\| ' / ' \|\| locality` |
|---|---|---|---|
| `CAMPOMANES` | `Campomanes` | 10 | `Lena / CAMPOMANES` |

![Fig. 4. La nota con funciones de texto (1); initcap no conoce las reglas del español (2); en las filas sin localidad, todo es [NULL] (3).](../../images/ch03/03-02-04-text.png)

**15 filas.** Vamos columna por columna.

**`initcap`** ha acertado casi siempre: `Campomanes`, `Frecha (La)`, `San Martino`. Pero en las filas 6 y 7 pone `Llanos De Somerón`. En español, la palabra `de` se escribe con minúscula, y la función no sabe idiomas: pone en mayúscula la primera letra de cada palabra. En un informe, este resultado habrá que revisarlo a ojo.

**`length`** da números con el icono `123`. `CAMPOMANES` tiene 10 caracteres. `LLANOS DE SOMERÓN`, 17: seis letras, un espacio, dos letras, un espacio y otras siete letras. La `Ó` con tilde cuenta como un solo carácter.

**`||`** ha pegado los textos: `Lena / CAMPOMANES`. Pero en las filas 13 a 15, donde la localidad no está anotada, en `place` pone **`[NULL]`**: ha desaparecido todo el texto, aunque `Lena` sí está en esas filas.

La lógica es la misma que con `NULL = NULL` en la lección 3.1. Le pedimos «pega a `Lena / ` un texto desconocido». Si pegamos algo desconocido, el resultado también es desconocido. El servidor no adivina ni se salta el hueco: responde honestamente `NULL`. Así se comportan casi todos los cálculos: **si al menos una parte es desconocida, todo el resultado es desconocido.**

Las filas con `NULL` han quedado al final. Hemos ordenado las filas por `locality`, y por defecto, al ordenar de forma ascendente, el valor desconocido va después de todos los conocidos [5].

| `locality` | `length` | `place` |
|---|---|---|
| `CAMPOMANES` | 10 | `Lena / CAMPOMANES` |
| `NULL` | `NULL` | `NULL`: también ha desaparecido `Lena` |

## Una marca en lugar de `NULL`: `coalesce`

En un informe, una fila sin lugar queda mal. Hay que decirle al servidor: «si la localidad es desconocida, escribe en su lugar una marca comprensible». Para eso existe `coalesce` [3]:

```sql
SELECT locality,
       coalesce(locality, '(not recorded)') AS locality_filled,
       municipality || ' / ' || coalesce(locality, '(not recorded)') AS place
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date = '2018-10-28'
ORDER BY locality;
```

- **`coalesce(locality, '(not recorded)')`**: «toma `locality`, y si ahí hay `NULL`, toma `'(not recorded)'`». El servidor recorre los valores entre paréntesis de izquierda a derecha y devuelve el primero que no es `NULL` [3].
- La marca la escribimos nosotros, entre comillas. `'(not recorded)'` significa «no registrado»; los paréntesis sirven para que nadie confunda la marca con el nombre de un lugar real.

En la documentación, `coalesce` está junto a `NULLIF`, de la lección 2.3, y son dos operaciones opuestas:

| Función | Qué hace | Ejemplo |
|---|---|---|
| `NULLIF(a, b)` | convierte un valor en `NULL` | cadena vacía `''` → `NULL` |
| `coalesce(a, b)` | convierte `NULL` en un valor | `NULL` → `'(not recorded)'` |

![Fig. 5. La nota con coalesce (1); en la tabla sigue habiendo [NULL] (2); en la respuesta, la marca (3).](../../images/ch03/03-02-05-coalesce.png)

En las filas 13 a 15, en `locality_filled` pone `(not recorded)`, y en `place`, `Lena / (not recorded)`. Las filas 1 a 12 no han cambiado: en ellas `locality` es conocida, y `coalesce` la toma primero.

Aquí el orden importa. El servidor calcula la expresión de dentro hacia fuera, como la aritmética con paréntesis: primero `coalesce(locality, '(not recorded)')` convierte `NULL` en texto, y solo después `||` pega ese texto a `Lena / `.

En la columna `locality` sigue habiendo `[NULL]`. `coalesce` no cambia nada en la tabla: en `calls_112` hay `NULL`, e `IS NULL` sigue encontrando 9 533 filas. Así está pensado: en la tabla guardamos la verdad («no lo sabemos»), y en el informe, para la vista, escribimos un rótulo comprensible. La documentación describe precisamente este uso habitual de `coalesce`: poner un valor en lugar de `NULL` cuando los datos se sacan para mostrarlos [3].

## Buscar sin distinguir mayúsculas en cualquier base de datos: `lower`

En la lección 3.1 encontramos Pajares con `ILIKE` y vimos que `ILIKE` solo existe en PostgreSQL. Esta es la forma que funciona en cualquier base de datos SQL: **primero pasar todo el texto a minúsculas o a mayúsculas, y después comparar.**

```sql
SELECT count(*) AS n_rows
FROM calls_112
WHERE lower(locality) LIKE '%pajares%';
```

- **`lower(locality)`**: el mismo texto, pero con todas las letras en minúscula: `PAJARES` → `pajares`, `LLANOS DE SOMERÓN` → `llanos de somerón`. La función inversa, `upper`, pone todas las letras en mayúscula [4].
- La función está **dentro de `WHERE`**. Hasta ahora calculábamos columnas nuevas en `SELECT`, pero también se puede calcular en la condición: en cada fila, el servidor primero pasa `locality` a minúsculas y solo después lo compara con el patrón.

| `locality` | `lower(locality)` | `LIKE '%pajares%'` |
|---|---|---|
| `PAJARES` | `pajares` | sí |
| `CAMPOMANES` | `campomanes` | no |
| `NULL` | `NULL` | desconocido → no la cogemos |

El patrón lo escribimos en minúsculas, porque a la izquierda ahora siempre hay minúsculas. Con el patrón `'%PAJARES%'`, la respuesta volvería a ser 0.

![Fig. 6. La nota con lower (1): 13 filas (2).](../../images/ch03/03-02-06-lower.png)

**13 filas**, exactamente como con `ILIKE` en la lección 3.1:

| Forma | Dónde funciona | Cómo piensa el servidor |
|---|---|---|
| `locality ILIKE '%pajares%'` | solo en PostgreSQL | compara sin mirar mayúsculas y minúsculas |
| `lower(locality) LIKE '%pajares%'` | en cualquier base de datos SQL | pasa todas las letras a minúscula y después compara |

La coincidencia también es una comprobación: dos caminos independientes han llegado al mismo número.

## Guardamos la hoja

Guardamos la hoja (`⌘S`) y le cambiamos el nombre: botón derecho en la pestaña de la hoja → **Rename File** → `03_02_expressions.sql`.

![Fig. 7. La hoja guardada con el nombre 03_02_expressions (1); el aviso de DBeaver sobre una columna de la tabla (2).](../../images/ch03/03-02-07-saved.png)

En la captura se ha quedado el aviso de DBeaver que apareció al dejar el ratón sobre la columna `locality` en una de las respuestas. Sus dos primeras líneas ya las entendemos: la columna `locality`, el tipo `text`, la tabla `pajares.public.calls_112`. La tercera, `Read-only: No unique key. Row modification is not available.`, dice que las filas de esta tabla no se pueden corregir directamente en la cuadrícula de DBeaver: la tabla no tiene una **clave única**, una columna que distinga cada fila de todas las demás. Sin ella, DBeaver no sabe qué fila exactamente tiene que cambiar. Las claves las veremos en la lección 4.2.


## Encuentra el error

El servidor ha ejecutado todas las notas sin error. Buscamos por qué la respuesta no es la buena.

**5.** Queríamos rotular las filas con tres o más incidencias como `'three or more'`. Pero ninguna fila tiene ese rótulo, ni siquiera la de 19 incidencias.

```sql
SELECT incidents,
       CASE
           WHEN incidents >= 1 THEN 'one or more'
           WHEN incidents >= 3 THEN 'three or more'
       END AS size
FROM calls_112
ORDER BY incidents DESC
LIMIT 5;
```

:::{dropdown} Respuesta
`CASE` comprueba las condiciones de arriba abajo y se detiene en la primera que se cumple. Para la fila de 19 incidencias, la primera condición, `>= 1`, ya se cumple, y el servidor no llega a la segunda. La condición más estrecha va primero:

```sql
CASE
    WHEN incidents >= 3 THEN 'three or more'
    WHEN incidents >= 1 THEN 'one or more'
END
```
:::

**6.** Queríamos la lista de los meses en el orden del calendario. La respuesta empieza por `Apr`, `Aug`, `Dec`.

```sql
SELECT DISTINCT to_char(incident_date, 'Mon') AS month_name
FROM calls_112
ORDER BY month_name;
```

:::{dropdown} Respuesta
`to_char(…, 'Mon')` es un texto, y `ORDER BY` lo ordena alfabéticamente. Ordenamos por el número del mes y dejamos el nombre para mostrarlo:

```sql
SELECT DISTINCT extract(month FROM incident_date) AS month,
       to_char(incident_date, 'Mon') AS month_name
FROM calls_112
ORDER BY month;
```
:::

**7.** Queríamos encontrar Pajares sin distinguir mayúsculas, de una forma que sirva en cualquier base de datos. La respuesta es 0.

```sql
SELECT count(*) FROM calls_112 WHERE lower(locality) LIKE '%PAJARES%';
```

:::{dropdown} Respuesta
A la izquierda, `lower(locality)` siempre está en minúsculas, y el patrón está en mayúsculas. `pajares` nunca es igual a `PAJARES`. El patrón va en minúsculas: `'%pajares%'`, 13 filas.
:::

**8.** Queríamos contar las filas de los meses de noviembre a marzo. La respuesta es 0.

```sql
SELECT count(*)
FROM calls_112
WHERE extract(month FROM incident_date) BETWEEN 11 AND 3;
```

:::{dropdown} Respuesta
`BETWEEN 11 AND 3` significa «no menor que 11 y no mayor que 3», y no hay números así. Un intervalo que cruza el fin de año no se puede escribir con números: hace falta una lista:

```sql
WHERE extract(month FROM incident_date) IN (11, 12, 1, 2, 3)
```
:::

## Práctica

**9.** ¿Cuántas filas de Lena caen en los meses de noviembre a marzo?

:::{dropdown} Respuesta
```sql
SELECT count(*)
FROM calls_112
WHERE municipality = 'Lena'
  AND extract(month FROM incident_date) IN (11, 12, 1, 2, 3);
```

299 filas.
:::

**10.** ¿Cuántas filas hay en toda la tabla del año 2019? El año lo sacamos de la fecha.

:::{dropdown} Respuesta
```sql
SELECT count(*) FROM calls_112 WHERE extract(year FROM incident_date) = 2019;
```

3054 filas.
:::

**11.** ¿Cuántos caracteres tiene el nombre de localidad más largo de la tabla? (Pista: `max()` también funciona con un valor calculado.)

:::{dropdown} Respuesta
```sql
SELECT max(length(locality)) FROM calls_112;
```

43 caracteres: `BARCENA (LA) (SAMTA EULALIA DE LAS DORIGAS)`.
:::

**12.** ¿Qué devuelve `initcap('BARCENA (LA)')`?

:::{dropdown} Respuesta
`Barcena (La)`.
:::

**13.** ¿Qué devuelve `coalesce(NULL, NULL, 'x')`?

:::{dropdown} Respuesta
`x`: `coalesce` devuelve el primer valor, empezando por la izquierda, que no es `NULL`.
:::

**14.** Rotulamos cada fila según su número de incidencias: 1, `'single'`; 2 o 3, `'few'`; 4 o más, `'many'`. ¿Cuántas filas llevarán el rótulo `'many'`? Lo contamos con una nota aparte con `WHERE`.

:::{dropdown} Respuesta
```sql
SELECT incidents,
       CASE
           WHEN incidents = 1 THEN 'single'
           WHEN incidents <= 3 THEN 'few'
           ELSE 'many'
       END AS size
FROM calls_112;

SELECT count(*) FROM calls_112 WHERE incidents >= 4;
```

111 filas llevarán el rótulo `'many'`. Para comprobarlo: `'single'`, 30 768 filas; `'few'`, 1968; junto con `'many'`, las 32 847.
:::

**15.** ¿Cómo mostramos con `to_char` la fecha `2018-10-28` en la forma `28.10.2018`?

:::{dropdown} Respuesta
```sql
SELECT to_char(DATE '2018-10-28', 'DD.MM.YYYY');
```

`DATE '2018-10-28'` es la forma de escribir una fecha directamente en una nota, sin tabla.
:::

**16.** ¿Cuántas filas y cuántos tipos de incidencia distintos encuentra `WHERE lower(incident_type) LIKE '%tendido%'`?

:::{dropdown} Respuesta
```sql
SELECT count(*), count(DISTINCT incident_type)
FROM calls_112
WHERE lower(incident_type) LIKE '%tendido%';
```

4888 filas y 2 tipos: los dos tipos de líneas eléctricas. Son las mismas filas que dan esos dos tipos si los enumeramos con `IN`.
:::

## Explícalo con tus palabras

**17.** ¿Cuándo usamos `extract` y cuándo `to_char`? Lo explicamos con el ejemplo del mes.

:::{dropdown} Respuesta
`extract` da un número: se compara, se suma y se ordena bien, el 2 va antes que el 10. `to_char` da un texto para leer: `Feb`, `02`. Ordenar por él es peligroso: `Apr` irá antes que `Jan`.
:::

**18.** ¿Por qué `Lena / ` ha desaparecido entero en las filas sin localidad, y por qué `coalesce` no cambia la tabla?

:::{dropdown} Respuesta
Pegar un texto a un valor desconocido da algo desconocido: `'Lena / ' || NULL` da `NULL`. `coalesce` pone el rótulo solo en la respuesta de la nota; en la tabla sigue habiendo `NULL`, y así debe ser: la tabla guarda la verdad, y el informe la muestra de forma clara.
:::

## Lo que hemos entendido

El servidor sabe calcular directamente en la nota, fila a fila, y devolver el resultado en columnas nuevas que no existen en la tabla. `extract` saca de una fecha el año o el mes como número, con el que se puede calcular. `to_char` escribe una fecha como texto según un patrón (`YYYY`, `MM`, `Mon`); es la pareja de `to_date`. `CASE WHEN … THEN … ELSE … END` rotula las filas con nuestra regla; las condiciones se comprueban de arriba abajo, y sin `ELSE` las filas que no cumplen ninguna reciben `NULL`. `initcap`, `length`, `lower` y `upper` trabajan con texto, y `||` pega textos. Si en un cálculo interviene `NULL`, todo el resultado pasa a ser desconocido. `coalesce` pone nuestra marca en lugar de `NULL` sin tocar la tabla. `lower(…) LIKE` busca sin distinguir mayúsculas y minúsculas en cualquier base de datos.

## Trucos de programador

Para calcular guardamos y usamos números y fechas; para la vista, texto. Ordenar por `to_char(…, 'Mon')` coloca los meses por orden alfabético, no de calendario; ordenar por la fecha o por `extract` los coloca bien.

En la tabla guardamos la verdad; en el informe, un rótulo. `NULL` en `locality` significa «no lo sabemos», y no hay que convertirlo en la tabla en `'(not recorded)'`: entonces `IS NULL` dejaría de encontrar esas filas, y `count(locality)` empezaría a contar las marcas como si fueran lugares reales. La marca la pone `coalesce` en el momento de mostrar los datos.

En `CASE`, el orden de los `WHEN` es parte del sentido. Primero escribimos las condiciones más estrechas y después las más amplias: el servidor se detendrá en la primera que se cumpla.

Los rótulos que inventamos nosotros (`'Nov-Mar'`, `'(not recorded)'`) los nombramos según lo que significan de verdad. Un rótulo «invierno» prometería más de lo que comprueba la regla.

Dos notas que llegan al mismo número por caminos distintos son una comprobación barata y fiable. Ya lo hicimos con `OR` e `IN`, con `IS NULL` e `IS NOT NULL`, y ahora con `ILIKE` y `lower(…) LIKE`.

## Dato curioso

PostgreSQL tiene dos formas de pegar textos, y con `NULL` se comportan de forma distinta. El operador `||`, si una parte es desconocida, devuelve `NULL`, como vimos en la figura 4. En cambio, de la función `concat` la documentación dice claramente que los argumentos `NULL` se omiten: `concat('abcde', 2, NULL, 22)` da `abcde222` [4]. ¿Es práctico? No siempre. `concat(municipality, ' / ', locality)`, en una fila sin localidad, daría `Lena / `, con la barra al final y sin ninguna señal de que el lugar es desconocido. El operador `||` al menos muestra honestamente `NULL`, y `coalesce` da una marca que se ve y se entiende. Al elegir la herramienta, elegimos también cómo se verá en el informe lo que no sabemos.

## Errores posibles

**El año aparece como `2,016`.** No es un error, sino la coma inglesa de los miles en el número que devuelve `extract`. Para mostrar el año usamos `to_char(…, 'YYYY')`.

**Los meses no han salido en orden de calendario.** Hemos ordenado por el texto de `to_char(…, 'Mon')`. Ordenamos por la fecha o por `extract(month …)`.

**`syntax error at or near "AS"`, código `42601`.** A `CASE` le falta el `END` de cierre, y el servidor ha llegado hasta `AS season` sin encontrar el final de la elección [6].

**`operator does not exist: text | unknown`, código `42883`.** Se ha escrito una sola barra `|` en lugar de dos, `||`. La palabra `unknown` se refiere aquí al texto entre comillas `' / '`: el servidor todavía no ha decidido su tipo [6].

**`COALESCE types text and integer cannot be matched`, código `42804`.** La marca es de otro tipo que la columna: `coalesce(locality, 0)`. Para una columna de texto, la marca también tiene que ser texto, entre comillas [6].

**`lower(…) LIKE` ha devuelto 0.** El patrón está escrito en mayúsculas. A la izquierda, después de `lower`, siempre hay minúsculas, así que el patrón también lo escribimos en minúsculas.

**`place` está vacío en algunas filas.** En una de las partes que se pegan hay `NULL`. Envolvemos esa parte en `coalesce`.

## Tres preguntas

**19. ¿En qué se diferencian `extract(month FROM incident_date)` y `to_char(incident_date, 'MM')`?**

:::{dropdown} Respuesta
`extract` devuelve un número (para febrero, 2), con el que se puede calcular y ordenar correctamente. `to_char` devuelve un texto según un patrón (para febrero, `02`, con un cero delante); es cómodo para mostrar, pero se compara letra por letra.
:::

**20. ¿Por qué en las filas sin localidad `municipality || ' / ' || locality` ha dado `NULL`, si `municipality` es conocido?**

:::{dropdown} Respuesta
Si al menos una parte del cálculo es desconocida, todo el resultado es desconocido. Al pegar un texto conocido con uno desconocido, el servidor no puede saber qué ha salido, y responde `NULL`.
:::

**21. ¿Qué habrá en la columna `season` si quitamos de nuestro `CASE` la línea `ELSE 'Apr-Oct'`?**

:::{dropdown} Respuesta
En las 11 filas de los meses de noviembre a marzo seguirá poniendo `Nov-Mar`. En las dos filas de octubre y de junio no se cumplirá ninguna condición, y sin `ELSE` el servidor pondrá `NULL`.
:::

## Ejercicio

**22.** Rotulemos las filas de Pajares no por meses, sino por tipo de incidencia. Que el servidor añada la columna `group_name`: para `Caída de tendido eléctrico o poste` y `Árbol o rama sobre tendido eléctrico`, `'line'`; para `Falta de suministro eléctrico`, `'no power'`, y para todas las demás, `'other'`. ¿Cuántas filas de Pajares recibirá cada rótulo?

:::{dropdown} Respuesta
La nota:

```sql
SELECT incident_date,
       incident_type,
       CASE
           WHEN incident_type IN ('Caída de tendido eléctrico o poste',
                                  'Árbol o rama sobre tendido eléctrico') THEN 'line'
           WHEN incident_type = 'Falta de suministro eléctrico' THEN 'no power'
           ELSE 'other'
       END AS group_name
FROM calls_112
WHERE locality = 'PAJARES'
ORDER BY incident_date;
```

La respuesta son 13 filas: `line` en una fila (2025-11-05, `Caída de tendido eléctrico o poste`), `no power` en tres (2019-11-03, 2021-01-04, 2023-03-13) y `other` en las nueve restantes. Son las mismas filas que vimos en la lección 3.1; ahora los rótulos los pone el servidor, no nosotros.
:::

## Fuentes

1. PostgreSQL 18 Documentation, 9.9. Date/Time Functions and Operators, `EXTRACT`: devuelve un valor de tipo `numeric`; `YEAR`, el año; `MONTH`, el número del mes, de 1 a 12 — https://www.postgresql.org/docs/18/functions-datetime.html (consultado el 15.12.2026).
2. PostgreSQL 18 Documentation, 9.8. Data Type Formatting Functions: `to_char`; los patrones `YYYY`, `MM` (01–12) y `Mon` (nombre corto del mes, tres letras en inglés) — https://www.postgresql.org/docs/18/functions-formatting.html (consultado el 15.12.2026).
3. PostgreSQL 18 Documentation, 9.18. Conditional Expressions: `CASE`, las condiciones se comprueban en orden hasta la primera que se cumple, y sin `ELSE` el resultado es `NULL`; `COALESCE`, el primer valor que no es `NULL`, a menudo para sustituir valores al mostrar los datos — https://www.postgresql.org/docs/18/functions-conditional.html (consultado el 15.12.2026).
4. PostgreSQL 18 Documentation, 9.4. String Functions and Operators: `||`, `initcap`, `length` (número de caracteres), `lower`, `upper`, `concat` (los argumentos `NULL` se omiten) — https://www.postgresql.org/docs/18/functions-string.html (consultado el 15.12.2026).
5. PostgreSQL 18 Documentation, 7.5. Sorting Rows (`ORDER BY`): por defecto, al ordenar de forma ascendente, `NULL` va al final — https://www.postgresql.org/docs/18/queries-order.html (consultado el 15.12.2026).
6. PostgreSQL 18 Documentation, Appendix A. PostgreSQL Error Codes: `42601` syntax_error, `42883` undefined_function, `42804` datatype_mismatch — https://www.postgresql.org/docs/18/errcodes-appendix.html (consultado el 15.12.2026).
7. Ficha de los datos del libro, `data/README.md` — https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md. Datos: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» Todos los números de la lección son respuestas a consultas a la tabla `calls_112` el 15.12.2026.
