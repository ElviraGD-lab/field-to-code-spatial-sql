---
title: "Lección 3.1. Seleccionar con más detalle"
---

Las preguntas reales a los datos son más amplias que una sola condición con el signo `=`: vale una cosa u otra, hace falta un intervalo de fechas, el nombre tiene que contener una palabra, no hay valor en absoluto. Hoy veremos cuatro herramientas para estas preguntas: `OR` e `IN`, `BETWEEN`, `LIKE` e `ILIKE`. Y una trampa silenciosa: por qué el valor vacío `NULL` no se puede comparar con `=`.

## Lo que ya sabemos

**Lo que ya tenemos.** En la base de datos `pajares` está nuestra tabla limpia `calls_112`: 32 847 filas y 35 461 incidencias. Tiene cinco columnas con nombres en inglés: `incident_date` es una fecha de verdad (tipo `date`); `municipality`, el municipio; `locality`, la localidad; `incident_type`, el tipo de incidencia, e `incidents`, el número de incidencias de la fila. Donde no figura la localidad hay `NULL`, «no hay valor»; son 9533 filas. Sabemos seleccionar filas con `WHERE` y una condición con el signo `=`, y unir dos condiciones con `AND` cuando tienen que cumplirse las dos. Sabemos ordenar filas (`ORDER BY`), tomar las primeras (`LIMIT`), contar filas (`count(*)`) y sumar (`sum()`).

**Lo que aún no podemos hacer.** Las preguntas reales son más amplias: «Lena **o** Mieres», «cualquiera de tres tipos», «los días **del** 27 **al** 29 de octubre», «un nombre en el que **aparece** una palabra». Con un solo `=` y `AND` esto no se puede preguntar.

**Lo que haremos hoy.** Aprenderemos a escribir estas condiciones y veremos por qué el valor vacío `NULL` no se puede buscar con `=`.

## Una hoja nueva

En **Connections** seleccionamos **pajares** y después **SQL ▾ → New SQL script**. Todas las notas de la lección las escribimos en esta hoja, cada una en una línea nueva.

## «O»: `OR`

Nos interesan las líneas eléctricas. En la tabla hay dos tipos de registros sobre ellas: `Caída de tendido eléctrico o poste` (se ha caído un conductor o un apoyo) y `Árbol o rama sobre tendido eléctrico` (un árbol o una rama sobre los conductores). ¿Cuántas filas e incidencias hay en total de estos dos tipos?

Con `AND` no se puede preguntar así: `AND` exige que las dos condiciones se cumplan **a la vez**, y cada fila tiene un solo tipo. Necesitamos que se cumpla **al menos una** de las opciones. Para eso está `OR` («o»):

```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE incident_type = 'Caída de tendido eléctrico o poste'
   OR incident_type = 'Árbol o rama sobre tendido eléctrico';
```

El servidor recorre la tabla fila a fila y a cada una le hace dos preguntas. Si al menos una respuesta es «sí», la fila pasa:

| Tipo de la fila | Primera condición | Segunda condición | `OR` |
|---|---|---|---|
| `Caída de tendido eléctrico o poste` | sí | no | **sí** |
| `Árbol o rama sobre tendido eléctrico` | no | sí | **sí** |
| `Caída de árbol` | no | no | no |

Esta es la tabla completa de `OR` y, para comparar, la de `AND`:

| Primera | Segunda | `AND` | `OR` |
|---|---|---|---|
| sí | sí | sí | sí |
| sí | no | no | sí |
| no | sí | no | sí |
| no | no | no | no |

`AND` es estricto: solo deja pasar si las dos veces es «sí». `OR` es generoso: solo rechaza la fila si las dos veces es «no».

Antes de ejecutar, hacemos una estimación. La respuesta tiene que ser menor que las 32 847 filas de toda la tabla: en ella hay muchos otros tipos, por ejemplo árboles caídos sobre las carreteras. `⌘↩`:

![Fig. 1. La nota con OR (1) y la respuesta: 4888 filas y 5037 incidencias (2).](../../images/ch03/03-01-01-or.png)

**4888 filas, 5037 incidencias** entre 2012 y 2026. Hay más incidencias que filas: una fila puede representar varios casos en un día.

Hemos partido la nota en cuatro líneas y hemos puesto `OR` al principio de una línea, debajo de `WHERE`. Al servidor le da igual dónde están los saltos de línea: lee la nota hasta el punto y coma. Los saltos son para las personas, para que cada condición quede en su propia línea.

## Más corto: `IN`

Cuando el mismo campo se compara con varios valores, `OR` alarga la nota: hay que repetir `incident_type =` cada vez. Para estos casos existe `IN` («en la lista»):

```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE incident_type IN ('Caída de tendido eléctrico o poste',
                        'Árbol o rama sobre tendido eléctrico');
```

`incident_type IN (…)` significa «el tipo está en esta lista». Los valores entre paréntesis van separados por comas, cada uno entre comillas simples. La documentación de PostgreSQL dice claramente que `IN` es una forma abreviada de una cadena de `=` y `OR` [1]. Por lo tanto, la respuesta tiene que coincidir con la anterior hasta la unidad.

![Fig. 2. La misma tarea con IN (1); la respuesta es la misma: 4888 y 5037 (2).](../../images/ch03/03-01-02-in.png)

Coincide. Dos notas de aspecto distinto le hacen al servidor la misma pregunta. En la lista puede haber cinco o veinte valores, y entonces `IN` es mucho más cómodo de leer y de comprobar.

## La trampa: `AND` junto con `OR`

Acotamos la pregunta al municipio de Lena, donde está el puerto de Pajares. Necesitamos las filas en las que el municipio es Lena **y** el tipo es uno de los dos. Lo más natural es añadir la condición con `AND`:

```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_type = 'Caída de tendido eléctrico o poste'
   OR incident_type = 'Árbol o rama sobre tendido eléctrico';
```

**Predicción.** Hacemos una estimación. Asturias tiene 78 municipios, y Lena es uno de ellos. En toda Asturias hubo 4888 filas sobre líneas. Así que en Lena tiene que haber bastantes menos: decenas, quizá un par de centenares. `⌘↩`:

![Fig. 3. La nota sin paréntesis (1) y la respuesta: 544 filas y 553 incidencias (2).](../../images/ch03/03-01-03-and-or-trap.png)

**544 filas.** Sospechosamente muchas para un solo municipio. El servidor no ha dado ningún error: la nota es gramaticalmente correcta. La cuestión es **cómo** la ha leído el servidor.

`AND` y `OR` tienen distinta fuerza. `AND` une con más fuerza, y el servidor lo aplica primero, igual que en aritmética la multiplicación se hace antes que la suma [2]. Recordemos: 2 × 3 + 4 = 10, no 14, porque primero se hace 2 × 3 y después + 4. Aquí pasa lo mismo. El servidor ha leído nuestra nota así:

```text
(municipality = 'Lena' AND incident_type = 'Caída de tendido eléctrico o poste')
OR
incident_type = 'Árbol o rama sobre tendido eléctrico'
```

Es decir, «caídas de línea en Lena **o** árboles sobre los conductores en cualquier punto de Asturias». Lo comprobamos con dos filas:

| Fila | ¿Lena y caída? | ¿Árbol sobre los conductores? | `OR` |
|---|---|---|---|
| Lena, `Caída de tendido eléctrico o poste` | sí | no | sí |
| Gijón, `Árbol o rama sobre tendido eléctrico` | no | sí | **sí** |

La fila de Gijón ha pasado, aunque pedíamos Lena. El servidor no ha hecho lo que queríamos decir, sino lo que hemos escrito.

Lo corregimos con paréntesis. Como en aritmética, los paréntesis dicen: «esto primero»:

```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE municipality = 'Lena'
  AND (incident_type = 'Caída de tendido eléctrico o poste'
    OR incident_type = 'Árbol o rama sobre tendido eléctrico');
```

Ahora el servidor decide primero si el tipo vale y después exige que sea Lena.

![Fig. 4. La nota con paréntesis (1) y la respuesta: 63 filas y 65 incidencias (2).](../../images/ch03/03-01-04-parentheses.png)

**63 filas y 65 incidencias.** Esto sí parece verdad: decenas, como habíamos estimado. Hemos detectado la trampa solo porque habíamos estimado la respuesta de antemano. Sin la estimación, 544 habría parecido un número normal.

El orden de fuerza de las palabras lógicas es este: primero `NOT` («no»), después `AND` y después `OR` [2]. No hace falta memorizarlo. Basta con una regla: **si en la condición hay `AND` y `OR`, ponemos siempre paréntesis**, aunque sin ellos el resultado también fuera correcto. Los paréntesis no cuestan nada, y quien lo lea ve enseguida lo que queríamos decir.

Con `IN` no hay trampa: `municipality = 'Lena' AND incident_type IN (…)` se leerá bien, porque toda la lista va entre sus propios paréntesis.

## Un intervalo: `BETWEEN`

Tomamos la gran nevada de finales de octubre de 2018 en Asturias. Tomamos tres días alrededor del 28 de octubre y preguntamos cuántos registros hubo del 27 al 29 de octubre, ambos incluidos. Para un intervalo existe `BETWEEN … AND …` («entre … y …»):

```sql
SELECT count(*) AS n_rows, sum(incidents) AS n_incidents
FROM calls_112
WHERE incident_date BETWEEN '2018-10-27' AND '2018-10-29';
```

- `BETWEEN '2018-10-27' AND '2018-10-29'` significa «no antes del 27 y no después del 29». Los dos extremos **entran** en el intervalo [3].
- Es lo mismo que `incident_date >= '2018-10-27' AND incident_date <= '2018-10-29'`, solo que más corto [3]. Aquí `>=` significa «mayor o igual», y `<=`, «menor o igual».
- Las fechas las escribimos como año-mes-día: así el servidor las entiende sin ayuda.
- La palabra `AND` es aquí parte de `BETWEEN`, no el «y» lógico. Solo separa el principio y el final del intervalo.

`BETWEEN` funciona bien porque `incident_date` se guarda como fecha. Si hiciéramos esta pregunta a la tabla en bruto, donde la fecha es texto, el servidor compararía letra por letra, y el intervalo atraparía días que no tienen nada que ver. Por ejemplo, para el servidor el texto `28/03/2015` está «entre» `27/10/2018` y `29/10/2018`: compara los primeros caracteres, `28` va entre `27` y `29`, y el año, al final de la cadena, casi no participa. Por eso los intervalos de fechas solo se los preguntamos a una tabla en la que la fecha se guarda como fecha.

Hacemos una estimación. Solo el 28 de octubre hay 227 filas en la tabla. Así que en tres días habrá más de 227 filas.

![Fig. 5. La nota con BETWEEN (1) y la respuesta: 324 filas y 361 incidencias (2).](../../images/ch03/03-01-05-between.png)

**324 filas y 361 incidencias en tres días.** De las 324 filas, 227 corresponden a un solo día, el 28 de octubre: ese día se concentró la mayor parte de las llamadas.

## Parte de un texto: `LIKE`

Ahora buscamos el propio Pajares. El nombre de la localidad está en `locality`. No sabemos con seguridad cómo está escrito: simplemente `PAJARES` o, por ejemplo, con una aclaración entre paréntesis, como algunas localidades de esta tabla. Por eso no buscamos una coincidencia exacta, sino **parte del texto**. Para eso está `LIKE` («se parece a»), con un patrón:

```sql
SELECT incident_date, municipality, locality, incident_type, incidents
FROM calls_112
WHERE locality LIKE '%PAJARES%'
ORDER BY incident_date;
```

En el patrón hay dos caracteres especiales [4]:

- `%` significa «cualquier carácter, en cualquier cantidad, también ninguno»;
- `_` significa «exactamente un carácter cualquiera».

El patrón siempre se compara con el texto completo [4]. Por eso `'%PAJARES%'` significa: «primero cualquier cosa, después `PAJARES`, después cualquier cosa». Es decir, la palabra puede estar en cualquier sitio. Ejemplos:

| Valor | `LIKE '%PAJARES%'` | `LIKE 'PAJ%'` | `LIKE 'PAJARES'` |
|---|---|---|---|
| `PAJARES` | sí | sí | sí |
| `CAMPOMANES` | no | no | no |

La última columna muestra que `LIKE` sin `%` ni `_` solo busca la coincidencia exacta, como `=`.

Esta vez no pedimos un recuento, sino las filas mismas, y las ordenamos por fecha con `ORDER BY`: las filas quedarán de la fecha más temprana a la más tardía.

![Fig. 6. La nota con LIKE (1); en la columna locality, PAJARES en todas las filas (2); han llegado 13 filas (3).](../../images/ch03/03-01-06-like-pajares.png)

**13 filas**, todas en Lena, y en todas el nombre está escrito igual: `PAJARES`. En pantalla se ven 11 filas; las otras dos aparecen al desplazarse. El número 13 lo escribe DBeaver en la línea de abajo.

Qué se ve en estas filas. Lo más frecuente son árboles en la carretera. Hay tres registros de `Falta de suministro eléctrico`, es decir, se fue la luz, y uno de ellos, el 3 de noviembre de 2019, con dos incidencias. Ese mismo día cayó la fila con más incidencias de toda la tabla: Gijón, 19 incidencias «Caída de árbol». De caída de un conductor o un apoyo en el propio Pajares hay un registro, del 5 de noviembre de 2025.

## Mayúsculas y minúsculas: `ILIKE`

Para `LIKE`, una mayúscula y una minúscula son caracteres distintos. Lo comprobamos escribiendo el nombre en minúsculas:

```sql
SELECT count(*) AS n_rows FROM calls_112 WHERE locality LIKE '%pajares%';
```

![Fig. 7. LIKE con minúsculas (1): 0 filas (2).](../../images/ch03/03-01-07-like-lower.png)

**0 filas.** No es un error, sino la respuesta honesta a nuestra pregunta: no hay filas en las que ponga `pajares` en minúsculas. Es una trampa silenciosa del mismo tipo que la cadena vacía de la tabla en bruto: allí `IS NULL` respondía honestamente 0, porque en las celdas vacías había un texto de cero letras y no `NULL`. El servidor no se equivoca: responde honestamente a la pregunta que hemos escrito, no a la que queríamos hacer. La respuesta parece creíble, y si no sabemos cómo están escritos los datos, podemos concluir que en Pajares no pasó nada.

PostgreSQL tiene `ILIKE`: lo mismo que `LIKE`, pero sin distinguir mayúsculas y minúsculas [4]:

```sql
SELECT count(*) AS n_rows FROM calls_112 WHERE locality ILIKE '%pajares%';
```

![Fig. 8. La nota con ILIKE (1): 13 filas (2); el aviso de DBeaver sobre la columna de la respuesta (3).](../../images/ch03/03-01-08-ilike.png)

**13 filas**, las mismas que con `LIKE '%PAJARES%'`.

Si dejamos el ratón quieto sobre la columna de la respuesta, DBeaver muestra un aviso:

- **`Column: n_rows int8`**: el tipo de la columna de la respuesta, `int8`, un número entero de 8 bytes. `count()` siempre devuelve un entero así de grande, por si la tabla es muy grande.
- **`Read-only: No corresponding table column`**: «solo lectura: esta columna no existe en la tabla». El 13 lo ha calculado el servidor, no lo ha sacado de la tabla, y por eso no se puede corregir en la celda.

`ILIKE` es una comodidad propia de PostgreSQL; la norma SQL no lo tiene [4]. En otras bases de datos, para buscar sin distinguir mayúsculas, primero se pasa todo el texto a minúsculas o a mayúsculas. Cómo se hace lo veremos cuando aprendamos a trabajar con texto dentro de una nota.

## Un nombre, muchos lugares

A Pajares lo hemos encontrado con una sola condición sobre `locality`, y las 13 filas han salido en Lena. Pero no siempre hay tanta suerte. Los nombres de las localidades de Asturias se repiten: hay pueblos con el mismo nombre en municipios distintos. Preguntamos en cuántos municipios hay una localidad `VILLANUEVA`:

```sql
SELECT count(DISTINCT municipality) AS n_municipalities
FROM calls_112
WHERE locality = 'VILLANUEVA';
```

`count(DISTINCT municipality)` cuenta los municipios distintos entre las filas seleccionadas.

**Predicción.** ¿Un municipio, varios o muchos?

**14 municipios.** Bajo un mismo nombre, `VILLANUEVA`, hay 14 pueblos distintos en distintos puntos de Asturias. La nota `WHERE locality = 'VILLANUEVA'` los sumaría juntos, y ni el servidor ni DBeaver avisarían de ello.

Por eso, en la tabla del 112 un lugar no lo da un nombre, sino una **pareja**: el municipio y la localidad. La forma correcta de preguntar por Pajares es esta:

```sql
SELECT count(*) AS n_rows
FROM calls_112
WHERE municipality = 'Lena' AND locality = 'PAJARES';
```

La respuesta es la misma, 13 filas: en la tabla solo hay un Pajares. Pero la nota con dos condiciones vale para cualquier localidad, y la de una sola, solo mientras el nombre no se repita. Cómo organizar una tabla en la que el lugar siempre se da con dos columnas juntas lo veremos cuando hablemos de las claves de una tabla.

## Por qué `= NULL` no funciona

En la tabla limpia, las localidades vacías son un `NULL` de verdad, «valor desconocido». Son 9533 filas. Intentemos encontrarlas con la comparación normal `=`. Pero antes veamos cómo compara el servidor con `NULL`.

Imaginemos que nos preguntan: «¿La localidad de esta fila es PAJARES?». Y en la fila pone «desconocido». La respuesta honesta no es «sí» ni «no», sino «no lo sé». Quizá era Pajares y no se anotó. O quizá no.

El servidor razona igual. Una comparación con `NULL` mediante `=` no da «sí» ni «no», sino **una tercera respuesta, «desconocido»**, que también es `NULL` [3]. Incluso `NULL = NULL` es «desconocido»: dos valores desconocidos pueden coincidir o no.

Para la pregunta «¿el valor es desconocido?» hay una comprobación especial, `IS NULL`. No compara dos valores, sino que pregunta por el propio valor, y su respuesta siempre es concreta: «sí» o «no» [3].

Se lo preguntamos al servidor directamente, sin tabla:

```sql
SELECT NULL = NULL AS null_equals_null,
       'PAJARES' = NULL AS text_equals_null,
       NULL IS NULL AS null_is_null;
```

![Fig. 9. Tres preguntas (1); iconos boolean en las columnas (2); las respuestas: [NULL], [NULL] y [v] (3).](../../images/ch03/03-01-09-null-compare.png)

| Columna | Pregunta | Respuesta |
|---|---|---|
| `null_equals_null` | ¿lo desconocido es igual a lo desconocido? | `[NULL]`, desconocido |
| `text_equals_null` | ¿PAJARES es igual a lo desconocido? | `[NULL]`, desconocido |
| `null_is_null` | ¿este valor es desconocido? | `[v]`, sí |

`[v]` es como muestra DBeaver **true**, «sí»: una marca de verificación entre corchetes.

Fijémonos en los iconos junto a los nombres de las columnas: un cuadradito con una marca. Es el tipo **boolean**, «sí/no», igual que `A-Z` indica texto y `123`, número. Las dos primeras columnas también son de tipo boolean: el servidor entiende que `=` plantea una pregunta de «sí o no». Pero no puede responderla, y escribe honestamente «desconocido».

Así que a una pregunta de «sí o no», el servidor puede dar tres respuestas: sí, no y desconocido. Y `WHERE` deja en la respuesta solo las filas en las que la condición ha dado «sí». Las filas con «no» y las filas con «desconocido» se descartan igual [5]:

| Respuesta de la condición para la fila | ¿Entra en el resultado? |
|---|---|
| sí | sí |
| no | no |
| desconocido | **no** |

Ahora contamos las filas de la tabla de tres maneras. Escribimos tres notas y las ejecutamos de una en una: el cursor en la línea y `⌘↩`.

```sql
SELECT count(*) AS n_rows FROM calls_112 WHERE locality = NULL;
```

`0`: ninguna fila.

```sql
SELECT count(*) AS n_rows FROM calls_112 WHERE locality IS NULL;
```

9533 filas.

```sql
SELECT count(*) AS n_rows FROM calls_112 WHERE locality IS NOT NULL;
```

23 314 filas. Lo nuevo aquí es `IS NOT NULL`: «el valor es conocido», es decir, la localidad está anotada. `NOT` da la vuelta a la pregunta.

Recorremos dos filas como lo hace el servidor. Tomamos la fila del 5 de noviembre de 2025 de Pajares y cualquier fila en la que la localidad no esté anotada:

| Condición | Fila con `PAJARES` | Fila con `NULL` |
|---|---|---|
| `locality = NULL` | desconocido → no la cogemos | desconocido → no la cogemos |
| `locality IS NULL` | no → no la cogemos | **sí → la cogemos** |
| `locality IS NOT NULL` | **sí → la cogemos** | no → no la cogemos |

`= NULL` no cogerá ninguna fila. En cambio, `IS NULL` e `IS NOT NULL` dividen la tabla en dos partes sin resto: cada fila cae exactamente en una.

Hacemos una estimación: la tabla tiene 32 847 filas en total, y en 9533 de ellas la localidad no está anotada. Por lo tanto, la primera nota tiene que devolver 0; la segunda, 9533, y la tercera, todas las demás filas.

![Fig. 10. Las tres notas (1); la respuesta de la tercera: 23 314 (2); en, la configuración inglesa de DBeaver (3).](../../images/ch03/03-01-10-is-not-null.png)

Las respuestas: **0**, **9533** y **23 314**. Lo comprobamos: 9533 + 23 314 = 32 847, exactamente todas las filas de la tabla. `IS NULL` e `IS NOT NULL` dividen de verdad la tabla sin resto, y `= NULL` no ha encontrado ninguna de las 9533 filas que buscábamos.

Otro detalle de la figura: el número aparece como `23,314`. Aquí la coma no es decimal. DBeaver trabaja con la configuración inglesa (abajo, en la barra de estado, pone `en`), y en inglés la coma separa los miles. En muchos países, también en España, la coma separa la parte decimal, así que estos números se leen mal con facilidad. En el texto del libro escribimos los números grandes con un espacio: 23 314.

## Guardamos la hoja

Guardamos la hoja (`⌘S`) y le cambiamos el nombre: botón derecho en la pestaña de la hoja → **Rename File** → `03_01_filters.sql`.

![Fig. 11. La hoja guardada con el nombre 03_01_filters (1).](../../images/ch03/03-01-11-saved.png)

## Trucos de programador

Antes de cada ejecución estimamos la respuesta: mayor o menor que el número anterior, decenas o miles. La trampa de `AND` y `OR` la hemos cazado solo porque esperábamos decenas y hemos recibido 544. El servidor no sabe lo que queríamos decir; solo lo sabemos nosotros.

Cuando en una condición aparecen `AND` y `OR`, ponemos siempre paréntesis, aunque sin ellos el resultado fuera correcto. Dentro de un mes, ni nosotros ni un compañero nos acordaremos de qué palabra es más fuerte.

Con `NULL` nunca comparamos mediante `=` o `<>`, solo con `IS NULL` e `IS NOT NULL`. El servidor no avisará: devolverá un cero sin decir nada, y ese cero parecerá una respuesta honesta.

Antes de buscar en un texto, miramos cómo está escrito: en mayúsculas, en minúsculas, con tildes. En nuestra tabla, las localidades están en mayúsculas, los municipios empiezan por mayúscula, y en los tipos de incidencia hay letras con tilde: `Árbol`, `Caída`. `'Arbol o rama sobre tendido eléctrico'`, sin tilde, no encontrará nada.

Para comprobar cuántas filas se han quedado fuera, es práctico dividir la tabla en partes sin resto, como hemos hecho con `IS NULL` e `IS NOT NULL`. Si las partes no suman la tabla entera, hay un error en la condición.

## Dato curioso

El error de `= NULL` es tan frecuente que PostgreSQL tiene un ajuste especial, `transform_null_equals`. Si se activa, el servidor sustituye él solo `x = NULL` por `x IS NULL` [6]. Por defecto está desactivado, porque según la norma SQL `x = NULL` siempre da «desconocido». ¿Para qué se creó entonces? La documentación da el motivo: los filtros de los formularios de Microsoft Access generan consultas con `= NULL`, y quien trabaja con la base de datos a través de Access puede necesitar este ajuste [6]. Allí mismo se dice que no es un remedio para el código mal escrito: el ajuste cambia solo la forma exacta `= NULL`, y las demás comparaciones, por ejemplo con `IN`, se quedan como estaban [6]. Nosotros no lo activamos: escribimos bien.

## Errores posibles

**En Lena salen sospechosamente muchas filas.** En la condición hay `AND` y `OR` sin paréntesis. Ponemos paréntesis alrededor de la parte con `OR`.

**`syntax error at end of input`, código `42601`.** Falta cerrar un paréntesis: el servidor ha leído la nota hasta el final y no ha encontrado su pareja [7]. Contamos los paréntesis de apertura y de cierre.

**`unterminated quoted string`, el mismo código `42601`.** Falta cerrar una comilla: el valor tiene una comilla simple en lugar de dos [7].

**`BETWEEN` ha devuelto 0 filas, aunque hay datos de esos días.** Los extremos están al revés: `BETWEEN '2018-10-29' AND '2018-10-27'`. Primero va el valor menor y después el mayor.

**`LIKE` ha devuelto 0, aunque el valor seguro que existe.** Comprobamos las mayúsculas y minúsculas (o escribimos `ILIKE`) y los caracteres `%`: sin ellos, `LIKE` busca la coincidencia exacta.

**La búsqueda por tipo de incidencia no ha encontrado nada.** El valor no está escrito igual letra por letra: falta una tilde, sobra un espacio, cambia la primera letra. Lo más seguro es copiar el valor de la respuesta del servidor.

**`= NULL` o `<> NULL` ha devuelto 0.** Es lo esperado: comparar con `NULL` siempre da «desconocido» [3]. Escribimos `IS NULL` o `IS NOT NULL`.

**`BETWEEN` sobre la tabla en bruto devuelve días que no son.** En `calls_112_raw` la fecha es texto, y `BETWEEN` lo compara por los primeros caracteres: en el intervalo `'27/10/2018'`…`'29/10/2018'` entra también `28/03/2015`. Los intervalos de fechas solo se los preguntamos a la tabla limpia `calls_112`.

**`NOT IN` devuelve 0 filas.** En la lista de `NOT IN` hay un `NULL`, por ejemplo `locality NOT IN ('PAJARES', NULL)`. En cada fila el servidor comprueba «distinto de `PAJARES` y distinto de `NULL`», pero comparar con `NULL` da «desconocido», y la fila no pasa. `NULL` no se escribe en la lista: `locality NOT IN ('PAJARES')`. Las filas sin localidad tampoco pasarán esa condición, porque para ellas la comparación da el mismo «desconocido». Si las queremos en la respuesta, las añadimos de forma explícita: `locality NOT IN ('PAJARES') OR locality IS NULL`.

## Lo que hemos entendido

`OR` deja pasar una fila si se cumple al menos una condición; `AND`, solo si se cumplen las dos. `IN (…)` es la forma corta de una cadena de `=` y `OR` sobre una misma columna. `AND` une con más fuerza que `OR` y se aplica primero, como la multiplicación antes que la suma; por eso, cuando en una condición hay `AND` y `OR`, ponemos paréntesis. `BETWEEN … AND …` define un intervalo, y los dos extremos entran en él; con fechas funciona bien solo si la columna guarda fechas. `LIKE` busca según un patrón: `%` es cualquier carácter en cualquier cantidad, y `_`, un carácter; `LIKE` distingue mayúsculas y minúsculas, e `ILIKE`, no. Comparar con `NULL` mediante `=` da «desconocido», y `WHERE` descarta esas filas igual que las filas con «no». El valor vacío lo buscamos solo con `IS NULL` e `IS NOT NULL`. Estas condiciones funcionan en cualquier base de datos SQL y con cualquier dato: solo cambian los nombres de las columnas y los valores.

## Tres preguntas

**1. ¿Por qué la primera nota sobre Lena ha devuelto 544 filas, si esperábamos decenas?**

:::{dropdown} Respuesta

`AND` une con más fuerza que `OR`. El servidor ha leído la condición como «(Lena y caída de línea) o árbol sobre los conductores en cualquier sitio», y por eso en la respuesta han entrado los árboles sobre los conductores de toda Asturias. Los paréntesis alrededor de la parte con `OR` corrigen el sentido: 63 filas.
:::

**2. ¿En qué se diferencian `locality LIKE '%PAJARES%'` y `locality LIKE 'PAJARES'`?**

:::{dropdown} Respuesta

El primer patrón encuentra `PAJARES` en cualquier lugar del texto: antes y después de la palabra puede haber cualquier carácter. El segundo patrón, sin `%`, solo coincide con un texto que sea entero igual a `PAJARES`, es decir, funciona como `=`. En nuestra tabla los dos devuelven las mismas 13 filas, porque el nombre solo está escrito así. Pero si en algún sitio pusiera, por ejemplo, `PAJARES (LOS)`, solo lo encontraría el primer patrón.
:::

**3. ¿Por qué `WHERE locality = NULL` ha devuelto 0 filas, y `WHERE locality IS NULL`, 9533?**

:::{dropdown} Respuesta

Comparar con `NULL` mediante `=` da «desconocido» en cada fila, y `WHERE` descarta esas filas igual que las filas con respuesta «no». `IS NULL` pregunta si el propio valor es desconocido, y en las 9533 filas sin localidad responde «sí».
:::

## Calentamiento

Los cinco primeros ejercicios recorren los pasos de la lección en orden con dos municipios vecinos: Mieres y Aller.

**4. ¿Cuántas filas hay de Mieres o de Aller? Lo escribimos con `OR`.**

:::{dropdown} Respuesta

```sql
SELECT count(*) FROM calls_112 WHERE municipality = 'Mieres' OR municipality = 'Aller';
```

1377 filas. `OR` deja pasar una fila si se cumple al menos una condición.
:::

**5. Escribimos lo mismo de forma más corta, con `IN`. ¿Cuántas filas salen?**

:::{dropdown} Respuesta

```sql
SELECT count(*) FROM calls_112 WHERE municipality IN ('Mieres', 'Aller');
```

Las mismas 1377: `IN` es la forma corta de una cadena de `=` y `OR` sobre una misma columna.
:::

**6. ¿Cuántas filas hay de Mieres o de Aller en 2019? ¿Qué pasa si olvidamos los paréntesis?**

:::{dropdown} Respuesta

```sql
SELECT count(*) FROM calls_112
WHERE (municipality = 'Mieres' OR municipality = 'Aller')
  AND incident_date BETWEEN '2019-01-01' AND '2019-12-31';
```

140 filas. Sin paréntesis, la respuesta es 1110: `AND` se aplica antes que `OR`, y el servidor lee la condición como «todas las filas de Mieres de todos los años **o** las de Aller de 2019».
:::

**7. Buscamos las filas de Aller en cuyo nombre de localidad aparece la palabra `PUERTO`, sin preocuparnos de mayúsculas y minúsculas.**

:::{dropdown} Respuesta

```sql
SELECT * FROM calls_112 WHERE municipality = 'Aller' AND locality ILIKE '%puerto%';
```

Una fila: PUERTO SAN ISIDRO. `ILIKE` no distingue mayúsculas y minúsculas, y `%` significa «cualquier carácter». Con `LIKE '%puerto%'` la respuesta estaría vacía: en los datos los nombres están en mayúsculas.
:::

**8. ¿En cuántas filas de Mieres no figura la localidad? Lo comprobamos con `= NULL`, `IS NULL` e `IS NOT NULL`.**

:::{dropdown} Respuesta

```sql
SELECT count(*) FROM calls_112 WHERE municipality = 'Mieres' AND locality = NULL;
```

0 filas.

```sql
SELECT count(*) FROM calls_112 WHERE municipality = 'Mieres' AND locality IS NULL;
```

248 filas.

```sql
SELECT count(*) FROM calls_112 WHERE municipality = 'Mieres' AND locality IS NOT NULL;
```

0, 248 y 834. Comparar con `NULL` mediante `=` da «desconocido», y `WHERE` no deja pasar ninguna fila. 248 + 834 = 1082: exactamente todas las filas de Mieres.
:::

Los tres últimos ejercicios son sobre lo que hemos visto antes y que nos servirá en cada trabajo futuro.

**9. ¿Qué hace `to_date(fecha, 'DD/MM/YYYY')`?**

:::{dropdown} Respuesta

Convierte un texto en una fecha según un patrón: `DD` es el día; `MM`, el mes, y `YYYY`, el año. Del texto `28/10/2018` sale la fecha 2018-10-28, y el servidor la comparará como tiempo.
:::

**10. ¿Qué hace `NULLIF(localidad, '')`?**

:::{dropdown} Respuesta

Si `localidad` es igual a la cadena vacía `''`, devuelve `NULL`; si no, devuelve el propio valor. Así la cadena vacía pasa a ser un «no hay valor» de verdad.
:::

**11. ¿Qué prohíben las reglas `NOT NULL` y `CHECK (incidents > 0)` de la columna `incidents`?**

:::{dropdown} Respuesta

`NOT NULL` prohíbe una fila sin número de incidencias, y `CHECK (incidents > 0)`, el cero y los números negativos. El servidor comprueba estas reglas en cada inserción y rechaza la fila que no las cumple.
:::

## Fuentes

1. PostgreSQL 18 Documentation, 9.25. Row and Array Comparisons, `IN`: forma abreviada de `expression = value1 OR expression = value2 OR …` — https://www.postgresql.org/docs/18/functions-comparisons.html (consultado el 15.12.2026).
2. PostgreSQL 18 Documentation, 4.1.6. Operator Precedence, tabla 4.2: `NOT`, después `AND`, después `OR` — https://www.postgresql.org/docs/18/sql-syntax-lexical.html (consultado el 15.12.2026).
3. PostgreSQL 18 Documentation, 9.2. Comparison Functions and Operators: `BETWEEN` incluye los dos extremos y equivale a `a >= x AND a <= y`; los operadores de comparación normales dan `NULL` si uno de los valores es `NULL` (`7 = NULL` y `7 <> NULL`); `IS NULL`, `IS NOT NULL` — https://www.postgresql.org/docs/18/functions-comparison.html (consultado el 15.12.2026).
4. PostgreSQL 18 Documentation, 9.7.1. `LIKE`: `%` y `_`; el patrón se compara con la cadena completa; `ILIKE` no distingue mayúsculas y minúsculas y no forma parte de la norma SQL — https://www.postgresql.org/docs/18/functions-matching.html (consultado el 15.12.2026).
5. PostgreSQL 18 Documentation, 7.2.2. The `WHERE` Clause: la fila se queda si la condición es verdadera; si es falsa o `NULL`, la fila se descarta — https://www.postgresql.org/docs/18/queries-table-expressions.html (consultado el 15.12.2026).
6. PostgreSQL 18 Documentation, 19.13.2. Platform and Client Compatibility, `transform_null_equals`: `off` por defecto; Microsoft Access — https://www.postgresql.org/docs/18/runtime-config-compatible.html (consultado el 15.12.2026).
7. PostgreSQL 18 Documentation, Appendix A. PostgreSQL Error Codes: `42601` syntax_error — https://www.postgresql.org/docs/18/errcodes-appendix.html (consultado el 15.12.2026).
8. Ficha de los datos del libro, `data/README.md` — https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md. Datos: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» Todos los números de la lección son respuestas a consultas a la tabla `calls_112` el 15.12.2026.
