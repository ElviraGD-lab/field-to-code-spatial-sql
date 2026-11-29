---
title: "Lección 3.2. A qué altitud sobre el nivel del mar está la parte de arriba de un apoyo"
---

(es-ch03-l02-lesson)=
## Dónde lo dejamos

En la tabla `towers` tenemos 33 apoyos de las líneas de 400 kV del Puerto de Pajares, el puerto de montaña entre Asturias y León. Ya sabemos elegir las columnas que necesitamos y quedarnos solo con las filas que cumplen una condición: así encontramos los diez apoyos de más de 35 metros. Pero hasta ahora solo hemos mirado lo que ya estaba en la tabla.

## Qué queremos saber

**La idea principal de la lección: el servidor no solo enseña lo que hay en la tabla. También calcula valores nuevos directamente en la respuesta, sin cambiar nada en la propia tabla.**

La pregunta del ingeniero: ¿a qué altitud sobre el nivel del mar está la parte de arriba de cada apoyo, y dónde están los puntos más altos de la línea? La altitud nos hace falta, por ejemplo, para comparar los apoyos con la altura de las nubes o con el viento a distintas alturas que da la previsión. Y en la tabla no la tenemos: tenemos la cota del terreno en la base y la altura del propio apoyo.

Nuestra hipótesis: los puntos más altos no estarán en los apoyos más altos, sino donde el terreno está más alto, es decir, en la cresta del puerto.

El plan:

1. sumar dos columnas directamente en la consulta;
2. darle al resultado un nombre claro;
3. redondearlo al metro;
4. quedarnos solo con los apoyos cuya parte de arriba pasa de 1450 metros.

## Datos de partida

| Magnitud | Nombre en la tabla | De dónde sale |
|---|---|---|
| Cota del terreno en la base del apoyo, m sobre el nivel del mar | `ground_z_m` | modelo digital del terreno MDT02, con paso de malla de 2 m, Instituto Geográfico Nacional (CC BY 4.0) |
| Altura del apoyo desde el suelo hasta arriba, m | `height_m` | modelo de alturas de los objetos a partir del LiDAR PNOA, proyecto Pajares |

Altitud de la parte de arriba del apoyo = cota del terreno + altura del apoyo. En la lección no hay más números.

Las dos magnitudes vienen de fuentes distintas, así que el resultado es una estimación con una precisión de unas pocas decenas de centímetros, no una cota exacta.

## Paso 1. Sumamos dos columnas

Nos conectamos a la base de datos desde la carpeta del libro:

```bash
cd ~/projects/field-to-code-spatial-sql
psql -d spatial_sql
```

Primero miramos tres apoyos, para que la respuesta sea corta: N01, al principio de la línea N; N06, el que es extrañamente alto; y A01, junto a la cima del puerto.

```sql
SELECT label, ground_z_m, height_m, ground_z_m + height_m FROM towers WHERE label IN ('N01', 'N06', 'A01');
```

Qué hay de nuevo:

- `ground_z_m + height_m`: en la lista de columnas no hay un nombre de columna, sino una expresión. En cada fila, el servidor coge los dos números y los suma;
- `label IN ('N01', 'N06', 'A01')`: «la etiqueta está en esta lista». Es una forma corta de escribir tres condiciones unidas con `OR`.

La respuesta:

```
 label | ground_z_m | height_m | ?column?
-------+------------+----------+----------
 N01   |    1124.15 |     28.6 |  1152.75
 N06   |    1139.27 |     78.9 |  1218.17
 A01   |    1423.75 |     30.8 |  1454.55
(3 rows)
```

El servidor ha calculado la suma en cada fila. Y en la tabla no ha cambiado nada: la columna nueva solo existe en esta respuesta.

**Lo comprobamos de otra forma, a mano:** para N01, 1124,15 + 28,6 = 1152,75. Coincide.

## Paso 2. Le damos un nombre al resultado

La cabecera `?column?` significa «columna sin nombre»: el servidor no sabe cómo llamar a la suma. Se lo ponemos nosotros:

```sql
SELECT label, ground_z_m, height_m, ground_z_m + height_m AS top_z_m FROM towers WHERE label IN ('N01', 'N06', 'A01');
```

`AS top_z_m` significa «llama a esto `top_z_m`», es decir, «altitud de la parte de arriba en metros». Es un alias de columna, y sigue la misma regla que los nombres de las columnas: letras latinas en minúscula y `_` entre palabras. La respuesta:

```
 label | ground_z_m | height_m | top_z_m
-------+------------+----------+---------
 N01   |    1124.15 |     28.6 | 1152.75
 N06   |    1139.27 |     78.9 | 1218.17
 A01   |    1423.75 |     30.8 | 1454.55
(3 rows)
```

## Paso 3. Redondeamos

Aquí los centímetros no significan nada: la estimación solo es precisa hasta unas pocas decenas de centímetros. Redondeamos al metro:

```sql
SELECT label, round(ground_z_m + height_m) AS top_z_m FROM towers WHERE label IN ('N01', 'N06', 'A01');
```

`round(...)` es la función que «redondea al entero». La respuesta:

```
 label | top_z_m
-------+---------
 N01   |    1153
 N06   |    1218
 A01   |    1455
(3 rows)
```

Si queremos un decimal, le pasamos a la función un segundo número: cuántas cifras decimales hay que dejar. `round(ground_z_m + height_m, 1)` da 1152,8, 1218,2 y 1454,6.

## Paso 4. Filtramos por el valor calculado

Ahora, la pregunta de toda la lección: ¿en qué puntos de la línea la parte de arriba del apoyo pasa de 1450 metros?

```sql
SELECT label, ground_z_m, height_m, ground_z_m + height_m AS top_z_m FROM towers WHERE ground_z_m + height_m > 1450;
```

En la condición `WHERE` hemos escrito la misma expresión que en la lista de columnas. La respuesta:

```
 label | ground_z_m | height_m | top_z_m
-------+------------+----------+---------
 A01   |    1423.75 |     30.8 | 1454.55
 B01   |    1422.31 |     31.1 | 1453.41
 C01   |    1424.41 |     31.2 | 1455.61
(3 rows)
```

Tres apoyos, uno en cada línea: A, B y C. Su altura es la normal, unos 31 metros, pero el terreno sobre el que están pasa de los 1420 metros. Es la cresta del puerto, donde las tres líneas van juntas.

¿Por qué en el `WHERE` no hemos escrito simplemente `top_z_m > 1450`? Probemos:

```sql
SELECT label, ground_z_m + height_m AS top_z_m FROM towers WHERE top_z_m > 1450;
```

```
ERROR:  column "top_z_m" does not exist
LINE 1: ...round_z_m + height_m AS top_z_m FROM towers WHERE top_z_m > ...
                                                             ^
```

El servidor incluso nos señala con una flecha la palabra en la que ha tropezado. No procesa la consulta en el orden en que la leemos nosotros. Primero coge la tabla (`FROM`), luego filtra las filas (`WHERE`), y solo al final calcula las columnas de la respuesta y les pone nombre (`SELECT … AS`). Cuando trabaja el `WHERE`, el nombre `top_z_m` todavía no existe. Por eso en la condición escribimos la expresión completa.

## Qué ha salido

Comparamos con nuestra hipótesis. Se ha confirmado: los puntos más altos de la línea son A01, B01 y C01 (1453–1456 m), y no son los apoyos más altos, sino los que están en el terreno más alto. En cambio, el apoyo más alto, N06 (78,9 m), está abajo: su parte de arriba queda a solo 1218 metros.

El servidor ha calculado una magnitud nueva para cada apoyo, le ha puesto nombre, la ha redondeado y ha filtrado las filas con ella. Y la tabla se ha quedado exactamente como estaba.

## Si algo falla

- **La columna sale con la cabecera `?column?`.** No le hemos dado nombre a la expresión. Añadimos `AS nombre`.
- **`ERROR: column "top_z_m" does not exist`** en la condición `WHERE`. El nombre que ponemos con `AS` todavía no existe cuando se ejecuta el `WHERE`. En la condición escribimos la expresión completa.
- **`ERROR: function round(numeric, numeric) does not exist`.** El segundo número de `round` tiene que ser entero: `round(x, 1)`, no `round(x, 1.5)`.
- **En lugar de la suma sale algo raro.** Comprobamos que estamos sumando las columnas correctas: la cota del terreno con la altura del apoyo, y no, por ejemplo, con la coordenada `y`.

## Tus datos

En nuestra propia tabla calculamos igual: la expresión con las columnas va en la lista que sigue a `SELECT`, el nombre se pone con `AS` y en la condición `WHERE` repetimos la misma expresión. Solo tiene sentido sumar magnitudes en las mismas unidades: metros con metros.

## Código de referencia

Todas las consultas de la lección están en el archivo `code/ch03/03_02_top_height.sql`, en la carpeta del libro. Para ejecutarlo desde la carpeta del libro:

```bash
psql -d spatial_sql -f code/ch03/03_02_top_height.sql
```

La última consulta del archivo tiene que devolver tres filas: A01, B01 y C01.

## Resumen

**Conceptos:** expresión en la lista de columnas, alias de columna, redondeo, orden en que el servidor procesa una consulta.

**Código:** `ground_z_m + height_m`, `AS top_z_m`, `round(...)`, `round(..., 1)`, `IN (...)`.

**Lo esencial:** el servidor calcula valores nuevos directamente en la respuesta, sin tocar la tabla. El nombre que ponemos con `AS` solo aparece después del `WHERE`, y por eso en la condición escribimos la expresión completa.

## Preguntas para un ingeniero

1. *Después de la consulta con `ground_z_m + height_m AS top_z_m`, ¿ha aparecido en la tabla `towers` una columna `top_z_m`?*

   :::{dropdown} Respuesta

   No. La columna calculada solo existe en esa respuesta. La tabla sigue igual que antes.
   :::

2. *¿Por qué el punto más alto de la línea no está en el apoyo más alto?*

   :::{dropdown} Respuesta

   Porque la altitud de la parte de arriba es la suma de la cota del terreno y de la altura del apoyo. Los apoyos de la cresta del puerto son normales, de unos 31 metros, pero el terreno sobre el que están pasa de los 1420 metros. N06 mide más del doble, pero está a 1139 metros.
   :::

## Ejercicios

1. **Recordar.** ¿Con qué palabra de la consulta le damos nombre a una columna calculada?

2. **Corregir.** Un compañero escribe `SELECT label, ground_z_m + height_m AS top_z_m FROM towers WHERE top_z_m > 1400;` y le sale un error. ¿Cómo hay que corregir la condición?

3. **Recordar lo anterior.** ¿Qué palabra deja una fila en la respuesta solo si se cumplen las dos condiciones a la vez?

[Respuestas](#es-ch03-l02)

## La pregunta abierta

Ya sabemos calcular números. Pero muchas veces al ingeniero no le hace falta la pendiente en grados, sino una clase: suave, media o fuerte. ¿Cómo le pedimos al servidor que reparta los apoyos en esas clases directamente en la respuesta?

## Fuentes

- PostgreSQL 18 Documentation, Mathematical Functions and Operators (`round`) — https://www.postgresql.org/docs/18/functions-math.html (consultado el 29.11.2026)
- PostgreSQL 18 Documentation, SELECT: the SELECT List, column aliases — https://www.postgresql.org/docs/18/sql-select.html (consultado el 29.11.2026)
- Cota del terreno: MDT02, Instituto Geográfico Nacional, CC BY 4.0; altura de los apoyos: LiDAR PNOA, «PNOA cedido por © IGN»; apoyos: © colaboradores de OpenStreetMap, ODbL 1.0 (`data/towers.csv`).
