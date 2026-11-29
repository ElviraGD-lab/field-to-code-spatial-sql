---
title: "Lección 3.3. Qué apoyos están en una pendiente fuerte"
---

(es-ch03-l03-lesson)=
## Dónde lo dejamos

Ya sabemos calcular valores nuevos directamente en la respuesta: sumamos la cota del terreno y la altura del apoyo y encontramos los puntos más altos de la línea. Pero los números no siempre son lo más práctico. Al ingeniero que planifica el trabajo sobre el terreno, muchas veces no le sirve una pendiente de 18,6°, sino una respuesta sencilla: la pendiente es suave, media o fuerte.

## Qué queremos saber

**La idea principal de la lección: el servidor sabe convertir un número en una palabra, una clase, directamente en la respuesta, y la tabla no cambia.**

La pregunta del ingeniero: ¿qué apoyos están en una pendiente fuerte? Para la brigada de mantenimiento, la pendiente bajo un apoyo significa acceso, maquinaria y tiempo de trabajo.

Nuestra hipótesis: las pendientes fuertes no estarán en la cresta del puerto, donde las tres líneas van por terreno llano, sino más abajo, en las líneas N y S.

El plan:

1. enseñarle al servidor a poner una clase con tres apoyos;
2. repartir todos los apoyos en clases;
3. quedarnos solo con los de pendiente fuerte y comprobar la respuesta de otra forma.

## Datos de partida

| Magnitud | Nombre en la tabla | De dónde sale |
|---|---|---|
| Pendiente del terreno en la base del apoyo, en grados | `slope_deg` | calculada a partir del modelo digital del terreno MDT02, Instituto Geográfico Nacional (CC BY 4.0) |

Los límites de las clases son una elección nuestra, de trabajo, para echar un primer vistazo al corredor. No son una norma:

- **suave** (`gentle`): menos de 10°;
- **media** (`medium`): de 10° a 20°;
- **fuerte** (`steep`): 20° o más.

En esta lección nos importa el método, no los límites en sí. Si nos hace falta una norma para el trabajo de la maquinaria en pendiente, pondremos sus números en la misma consulta.

## Paso 1. Convertimos un número en una clase

Nos conectamos a la base de datos desde la carpeta del libro:

```bash
cd ~/projects/field-to-code-spatial-sql
psql -d spatial_sql
```

Cogemos tres apoyos con pendientes muy distintas: C01, en la cresta, N06 y N03. La consulta es larga, así que la escribimos en varias líneas. Mientras no haya punto y coma, psql espera a que sigamos y muestra el prompt `-#`.

```sql
SELECT label, slope_deg,
       CASE
           WHEN slope_deg < 10 THEN 'gentle'
           WHEN slope_deg < 20 THEN 'medium'
           ELSE 'steep'
       END AS slope_class
FROM towers
WHERE label IN ('C01', 'N06', 'N03');
```

Qué hay de nuevo:

- `CASE … END`: «elige un valor según unas condiciones». Es una sola columna de la respuesta y, como a cualquier columna calculada, le damos nombre con `AS`;
- `WHEN condición THEN valor`: «si la condición se cumple, este es el valor». El servidor comprueba las condiciones de arriba abajo y se queda con la **primera** que se cumple. Las demás ya no las mira;
- `ELSE`: «en todos los demás casos»;
- `'gentle'`: es texto, así que va entre comillas simples. Los nombres de las clases los escribimos en inglés, como todo lo que va en el código.

La respuesta:

```
 label | slope_deg | slope_class
-------+-----------+-------------
 N03   |      25.2 | steep
 N06   |      10.8 | medium
 C01   |       1.7 | gentle
(3 rows)
```

Veamos cómo lo ha decidido el servidor para N06. ¿10,8 < 10? No: la primera condición no se cumple. ¿10,8 < 20? Sí: clase `medium`. Por eso en la segunda condición no hace falta escribir «desde 10»: todo lo que está por debajo de 10 ya se lo ha llevado la primera condición.

Las filas no salen en el orden en que escribimos las etiquetas. Es normal: si no se lo pedimos expresamente, el servidor no promete ningún orden.

## Paso 2. Clases para todos los apoyos

Quitamos la línea del `WHERE`, y el servidor reparte en clases toda la tabla. Lo más cómodo es pulsar la flecha hacia arriba, borrar la última línea y poner `;` después de `FROM towers`:

```sql
SELECT label, slope_deg,
       CASE
           WHEN slope_deg < 10 THEN 'gentle'
           WHEN slope_deg < 20 THEN 'medium'
           ELSE 'steep'
       END AS slope_class
FROM towers;
```

La respuesta tiene 33 filas:

```
 label | slope_deg | slope_class
-------+-----------+-------------
 N01   |       7.5 | gentle
 N02   |      18.0 | medium
 N03   |      25.2 | steep
 N04   |      18.6 | medium
 N05   |      15.5 | medium
 N06   |      10.8 | medium
 N07   |       9.2 | gentle
 N08   |       7.7 | gentle
 N09   |       6.0 | gentle
 N10   |      10.2 | medium
 S01   |       9.2 | gentle
 S02   |      15.7 | medium
 S03   |      13.0 | medium
 S04   |      24.7 | steep
 S05   |      23.2 | steep
 S06   |      14.7 | medium
 A01   |       1.8 | gentle
 A02   |       8.5 | gentle
 A03   |       4.6 | gentle
 A04   |       9.6 | gentle
 A05   |      13.2 | medium
 B01   |       2.0 | gentle
 B02   |       2.6 | gentle
 B03   |       4.1 | gentle
 B04   |      13.8 | medium
 B05   |       7.0 | gentle
 B06   |      14.1 | medium
 C01   |       1.7 | gentle
 C02   |       7.6 | gentle
 C03   |       1.8 | gentle
 C04   |      15.9 | medium
 C05   |      18.5 | medium
 C06   |      11.5 | medium
(33 rows)
```

Cada apoyo tiene su clase. En la tabla no ha cambiado nada: la columna `slope_class` solo existe en esta respuesta.

## Paso 3. Solo las pendientes fuertes

Una lista de 33 filas se lee mal. Nos quedamos solo con las pendientes fuertes. La condición la escribimos sobre el número, como ya sabemos hacer, y dejamos la clase en la respuesta para que se vea mejor:

```sql
SELECT label, slope_deg,
       CASE
           WHEN slope_deg < 10 THEN 'gentle'
           WHEN slope_deg < 20 THEN 'medium'
           ELSE 'steep'
       END AS slope_class
FROM towers
WHERE slope_deg >= 20;
```

`>=` significa «mayor o igual». La respuesta:

```
 label | slope_deg | slope_class
-------+-----------+-------------
 N03   |      25.2 | steep
 S04   |      24.7 | steep
 S05   |      23.2 | steep
(3 rows)
```

**Lo comprobamos de otra forma:** contamos esos mismos apoyos y lo comparamos con la lista larga del paso 2, donde `steep` aparece tres veces.

```sql
SELECT count(*) FROM towers WHERE slope_deg >= 20;
```

```
 count
-------
     3
(1 row)
```

Tres y tres: coincide.

## Qué ha salido

La hipótesis se ha confirmado. Hay tres apoyos en pendiente fuerte: N03, S04 y S05, todos en las líneas N y S. En la cresta el terreno es casi llano: A01, B01 y C01 no pasan de 2° de pendiente.

El servidor ha convertido un número en una clase, le ha puesto nombre y la ha enseñado al lado del número. La tabla sigue igual que antes.

## Si algo falla

- **`ERROR: syntax error at or near "FROM"`** después de `CASE`. Lo más probable es que se nos haya olvidado el `END`: cada `CASE` se cierra con la palabra `END`.
- **`ERROR: column "gentle" does not exist`.** El texto está escrito sin comillas simples, y el servidor lo ha tomado por el nombre de una columna. Escribimos `'gentle'`.
- **Algunas filas salen sin clase.** Se nos ha olvidado el `ELSE`: las filas que no cumplen ninguna condición se quedan sin valor. Añadimos `ELSE`.
- **El prompt `-#` no desaparece.** El servidor está esperando el final de la consulta. Ponemos `;` y pulsamos Enter.

## Tus datos

Las clases de nuestra propia tabla las hacemos igual: `CASE`, condiciones de menor a mayor, `ELSE` siempre, y el nombre con `AS`. Los límites de las clases los sacamos de nuestro propio trabajo o de la norma que apliquemos, y anotamos al lado de dónde salen.

## Código de referencia

Todas las consultas de la lección están en el archivo `code/ch03/03_03_slope_class.sql`, en la carpeta del libro. Para ejecutarlo desde la carpeta del libro:

```bash
psql -d spatial_sql -f code/ch03/03_03_slope_class.sql
```

La penúltima consulta del archivo tiene que devolver tres filas: N03, S04 y S05. La última, el número 3.

## Resumen

**Conceptos:** una clase en lugar de un número, condiciones que se comprueban de arriba abajo.

**Código:** `CASE WHEN … THEN … ELSE … END`, `>=`.

**Lo esencial:** `CASE` se queda con la primera condición que se cumple, así que las condiciones van de menor a mayor, y `ELSE` recoge todo lo demás.

## Preguntas para un ingeniero

1. *N06 tiene una pendiente de 10,8°. ¿Por qué ha recibido la clase `medium`, si en la segunda condición no pone «desde 10»?*

   :::{dropdown} Respuesta

   Porque el servidor comprueba las condiciones de arriba abajo y se queda con la primera que se cumple. Todo lo que está por debajo de 10 ya se lo ha llevado la primera condición. A la segunda solo llegan las filas con una pendiente de 10° o más.
   :::

2. *¿Qué pasa si cambiamos el orden de las dos líneas `WHEN`: primero `< 20` y luego `< 10`?*

   :::{dropdown} Respuesta

   Todos los apoyos con una pendiente de menos de 20° recibirán `medium`, y ninguno se quedará con `gentle`. La primera condición, `< 20`, también se cumple para ellos, y el servidor ya no llega a la segunda.
   :::

## Ejercicios

1. **Recordar.** ¿Con qué palabra se cierra un `CASE`?

2. **Completar.** Completamos la consulta para que los apoyos de más de 35 metros reciban la clase `tall`, y los demás, `normal`: `SELECT label, height_m, CASE WHEN height_m > 35 THEN 'tall' ____ 'normal' END AS height_class FROM towers;`

3. **Recordar lo anterior.** ¿Con qué comando de psql cargamos en la tabla el archivo de los apoyos?

[Respuestas](#es-ch03-l03)

## La pregunta abierta

La lista larga de 33 filas salía en un orden cualquiera. Pero el ingeniero necesita una lista que empiece por la pendiente más fuerte, o solo los cinco apoyos más altos. ¿Cómo le pedimos al servidor que ordene la respuesta y que nos enseñe solo el principio de la lista?

## Fuentes

- PostgreSQL 18 Documentation, Conditional Expressions (`CASE`) — https://www.postgresql.org/docs/18/functions-conditional.html (consultado el 29.11.2026)
- Pendiente: calculada a partir del MDT02, «PNOA cedido por © IGN», CC BY 4.0; apoyos: © colaboradores de OpenStreetMap, ODbL 1.0 (`data/towers.csv`).
