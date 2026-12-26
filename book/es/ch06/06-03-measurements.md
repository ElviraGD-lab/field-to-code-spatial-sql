---
title: "Lección 6.3. Coordenadas y mediciones"
---

En la base de datos ya hay tres capas: los puntos de los incendios, los municipios y el bosque. Pero cada capa está escrita en su propio sistema de referencia de coordenadas, y el servidor se niega a compararlas entre sí. Hoy aprenderemos a transformar las coordenadas de un sistema a otro, a medir superficies y longitudes en metros de verdad, y elegiremos un solo sistema en el que toda nuestra Asturias se calcule igual.

## Lo que ya sabemos

**Dónde estamos en el libro.** La ficha del vano de la línea está hecha toda de medidas: cuántos metros hay del apoyo al bosque, qué superficie de bosque hay en la franja junto a la línea, a qué distancia hubo un incendio. La respuesta a estas preguntas es un número en metros o en hectáreas. Hasta ahora solo hemos ido metiendo capas en la base de datos; hoy empezamos a medir. Es el último paso de la preparación: después empezaremos a preguntar qué está dónde y qué hay cerca.

**Lo que ya tenemos.** Tres capas en la base de datos `pajares`:

| tabla | qué contiene | columna | sistema |
|---|---|---|---|
| `firms_2025` | 30 751 puntos de incendios de 2025 | `geom` | 4326: grados, WGS 84 |
| `municipalities_ign` | 8132 municipios de España | `geom` | 4258: grados, ETRS89 |
| `forest_mfe25` | 33 726 teselas de bosque de Asturias | `geom` | 25830: metros, ETRS89, UTM huso 30 |

Sabemos que el SRID es el número del sistema de referencia de coordenadas, y lo comprobamos en `geometry_columns`. Sabemos que `ST_SetSRID` solo escribe el número en la figura, pero no transforma las coordenadas. Hemos visto que el servidor se niega a calcular la distancia entre figuras con números distintos: el error `Operation on mixed SRID geometries`. Y recordamos que un grado de latitud son unos 111 kilómetros.

**Lo que aún no podemos hacer.** Obtener la superficie de un municipio en kilómetros cuadrados o una distancia en metros. Y comparar dos capas con sistemas de referencia de coordenadas distintos.

**Lo que haremos hoy y para qué.** Veremos qué mide el servidor cuando las coordenadas están en grados. Aprenderemos a transformar las coordenadas con la función `ST_Transform` y a medir con las funciones `ST_Area`, `ST_Length` y `ST_Perimeter`. Entenderemos por qué se ha acordado calcular toda Asturias en el sistema 25830, aunque su oeste esté en otro huso, y cuánto cuesta eso en porcentaje. Conoceremos el tipo `geography`, que mide directamente sobre el elipsoide de la Tierra, y compararemos sus números con la estadística oficial de Asturias. Al final añadiremos a las capas columnas en el sistema 25830, y el servidor podrá por primera vez comparar un municipio con el bosque.

Las notas las ejecutamos en DBeaver, en una hoja nueva de la base de datos `pajares`: en **Connections** seleccionamos **pajares** y después **SQL ▾ → New SQL script**. Una nota es un bloque gris y una pulsación de `⌘↩` con el cursor dentro de ella; entre una nota y otra dejamos una línea en blanco. La lección añade una columna nueva a las tablas `municipalities_ign` y `firms_2025`; no cambia las columnas antiguas.

## 1. ¿Qué superficie tiene Siero?

Empezamos por la pregunta más sencilla. La superficie de una figura la calcula la función `ST_Area` [1].

**La primera idea:** `ST_Area` devolverá la superficie de Siero en metros o kilómetros cuadrados.

```sql
SELECT ST_Area(geom)
FROM municipalities_ign
WHERE nameunit = 'Siero';
```

La respuesta:

```text
0.023437814540591222
```

Dos centésimas… ¿de qué? El servidor no sabe qué es la Tierra ni qué son los metros. Ve una figura cuyos vértices están escritos con los números `x` e `y`, y calcula fielmente la superficie en esas mismas unidades. En la capa `municipalities_ign`, las unidades son grados. Así que la respuesta son 0,023 «grados cuadrados». La primera idea era equivocada: aquí no hay ni metros ni kilómetros.

**En pocas palabras:** una función de medida responde en las unidades del sistema de referencia de coordenadas de la figura. Si la figura está en grados, la respuesta está en grados.

**Regla.** Antes de medir, miramos en qué unidades está la figura. Una medida en grados no es ni una superficie ni una longitud sobre el terreno.

## 2. ¿Se pueden pasar los grados a metros con un solo factor?

¿Quizá baste con multiplicar? Un grado de latitud son unos 111 kilómetros.

**La primera idea:** un grado cuadrado es un cuadrado de 111 por 111 kilómetros. Multiplicamos 0,023 por 111 · 111 y obtenemos kilómetros cuadrados.

Imaginemos un globo terráqueo. Las líneas de latitud, los paralelos, van de lado a lado, y la distancia entre dos paralelos vecinos es casi igual en todas partes: unos 111 kilómetros por grado. Pero las líneas de longitud, los meridianos, se juntan hacia los polos, como los gajos de una naranja. En el ecuador, entre dos meridianos vecinos hay 111 kilómetros; en el polo, cero. A la latitud de Asturias, unos 43 grados, hay algo intermedio. ¿Cuánto exactamente? La distancia entre meridianos disminuye como el coseno de la latitud. Usamos el servidor como calculadora:

```sql
SELECT round((111 * cos(radians(43)))::numeric, 1);
```

- `radians(43)`: pasar 43 grados a radianes; la función `cos` espera el ángulo en radianes.
- `cos(…)`: el coseno.
- `::numeric` y `round(…, 1)`: redondear a un decimal. La función `round` con número de decimales solo funciona con el tipo `numeric`, así que primero convertimos a ese tipo.

La respuesta es `81.2`. En Asturias, un grado de longitud son unos 81 kilómetros, no 111. Así que nuestro «grado cuadrado» no es un cuadrado, sino un rectángulo de 111 por 81 kilómetros. Y en Madrid, más al sur, es más ancho, y en París, más estrecho. La primera idea era equivocada: no existe un solo factor para toda la Tierra, y ni siquiera para una sola Asturias sería exacto.

**Regla.** Los grados no se pueden pasar a metros con un solo número: la longitud de un grado de longitud depende de la latitud. Para medir en metros hay que transformar las coordenadas.

## 3. ¿Cómo se transforman las coordenadas a metros?

Las coordenadas de un sistema a otro las transforma la función **`ST_Transform`** [2]. Se le da una figura y el número del sistema nuevo. Tomamos el punto de FIRMS junto a la acería de Gijón, cuyos grados conocemos:

```sql
SELECT ST_AsText(geom), ST_AsText(ST_Transform(geom, 25830))
FROM firms_2025
WHERE acq_date = '2025-01-01'
  AND acq_time = '0127'
ORDER BY frp
LIMIT 1;
```

La respuesta:

```text
POINT(-5.73265 43.52991)    POINT(279185.4098028926 4823291.243000207)
```

El mismo punto sobre el terreno, pero con otros números. En el sistema 25830 está a 279 185 metros en `x` y a 4 823 291 metros en `y`. ¿Qué metros son esos? El sistema 25830 es la proyección **UTM** (Universal Transverse Mercator), huso 30. La Tierra se corta en franjas, los husos, de 6 grados de longitud de ancho, y cada franja se despliega sobre una hoja plana. El huso 30 va de 6 grados de longitud oeste a cero, y su centro es el meridiano de 3 grados de longitud oeste [3]. Para que en la hoja no haya números negativos, al centro del huso se le ha dado `x` = 500 000 metros. Y la `y` son metros desde el ecuador.

Lo comprobamos. Un punto a la misma latitud, pero justo sobre el meridiano de 3 grados de longitud oeste, tiene que recibir `x` = 500 000:

```sql
SELECT ST_AsText(ST_Transform(ST_SetSRID(ST_MakePoint(-3, 43.52991), 4326), 25830));
```

La respuesta:

```text
POINT(499999.9999999993 4819663.135777954)
```

500 000 metros, con una exactitud de millonésimas. Nuestro punto de Gijón está al oeste del centro del huso: 279 185 son 220 kilómetros más a la izquierda. Todo cuadra.

Ahora, la superficie de Siero. Transformamos la figura al 25830 y solo después medimos:

```sql
SELECT ST_Area(ST_Transform(geom, 25830)) / 1000000 AS km2
FROM municipalities_ign
WHERE nameunit = 'Siero';
```

`ST_Area` en metros ha dado metros cuadrados; dividimos entre un millón, porque en un kilómetro cuadrado hay 1000 × 1000 = 1 000 000 de metros cuadrados. La respuesta es `211.04724992556334`: unos 211 kilómetros cuadrados. Parece correcto: el propio ayuntamiento dice que su superficie es de 211,23 km² [10].

**En pocas palabras:** `ST_Transform(figura, SRID)` transforma las coordenadas de cada vértice a otro sistema. La figura sigue siendo la misma sobre el terreno; cambian los números.

¿Y qué pasa si en lugar de `ST_Transform` usamos por error la conocida `ST_SetSRID`?

```sql
SELECT ST_Area(ST_SetSRID(geom, 25830))
FROM municipalities_ign
WHERE nameunit = 'Siero';
```

`0.023437814540591222`: el mismo número que en el apartado 1. Solo que ahora el servidor está convencido de que son metros cuadrados: «la superficie de Siero son dos centésimas de metro cuadrado». No hay error, pero la respuesta no tiene sentido. `ST_SetSRID` no ha transformado ni un solo vértice; solo ha cambiado la etiqueta: los grados siguen siendo grados, y en la etiqueta pone «metros».

| función | qué hace con las coordenadas | cuándo hace falta |
|---|---|---|
| `ST_SetSRID(figura, SRID)` | nada, solo escribe el número del sistema | la figura no tiene número o lo tiene mal, y las coordenadas ya están en ese sistema |
| `ST_Transform(figura, SRID)` | transforma cada vértice | hay que pasar la figura de un sistema a otro |

**Regla.** Para medir en metros, una figura en grados se transforma con `ST_Transform` a un sistema en metros. `ST_SetSRID` no sirve para esto: cambia la etiqueta, no las coordenadas.

## 4. ¿Por qué toda Asturias se calcula en el huso 30, si su oeste está en el huso 29?

El huso 30 empieza en los 6 grados de longitud oeste. ¿Y dónde termina Asturias por el oeste? La longitud más pequeña de una figura la devuelve la función `ST_XMin`:

```sql
SELECT min(ST_XMin(geom))
FROM municipalities_ign
WHERE codnut2 = 'ES12';
```

`-7.182488914`. El oeste de Asturias llega casi a los 7,2 grados de longitud oeste, es decir, bastante más allá del borde del huso 30. Todo lo que está al oeste de los 6 grados (Taramundi, Vegadeo, Castropol, los Oscos y otros municipios junto al río Eo) pertenece, según las reglas de UTM, al huso 29 (sistema 25829).

**La primera idea:** entonces hay que calcular la Asturias occidental en el 25829 y el resto en el 25830, cada parte en su huso.

Antes de partir Asturias en dos, medimos cuánto cuesta el error. ¿Por qué hay un error fuera del huso? Una hoja plana no puede asentarse exactamente sobre la Tierra curva. UTM está hecha de modo que en el centro del huso el mapa es un poco más pequeño que la Tierra, con escala 0,9996, y hacia los bordes la escala crece [3]; fuera del huso, el mapa ya está estirado. Tomamos dos municipios: Taramundi, en el extremo oeste, y Llanes, en el este. Calculamos la superficie de cada uno en el huso 30, en el huso 29 y, para comparar, sobre el elipsoide, como si el mapa no se hubiera desplegado sobre un plano. Qué es `::geography` lo veremos en el apartado siguiente; de momento, tomamos ese número como la superficie «sobre la Tierra de verdad».

```sql
SELECT nameunit,
       round((ST_Area(ST_Transform(geom, 25830)) / 1000000)::numeric, 3) AS zone_30,
       round((ST_Area(ST_Transform(geom, 25829)) / 1000000)::numeric, 3) AS zone_29,
       round((ST_Area(geom::geography) / 1000000)::numeric, 3) AS ellipsoid
FROM municipalities_ign
WHERE nameunit IN ('Taramundi', 'Llanes')
ORDER BY nameunit;
```

La respuesta:

```text
Llanes      262.867   263.462   262.934
Taramundi    82.319    82.148    82.164
```

Leemos fila a fila.

- **Taramundi** (oeste, huso 29): en el huso 30, la superficie es 0,155 km² mayor que la real; en su huso, el 29, casi exacta.
- **Llanes** (este, huso 30): en el huso 30, casi exacta; en el huso ajeno, el 29, medio kilómetro cuadrado mayor.

¿Cuánto es eso en porcentaje? Calculamos, para Taramundi y Llanes, cuánto se aleja la superficie en el huso 30 de la superficie sobre el elipsoide:

```sql
SELECT nameunit,
       round(((ST_Area(ST_Transform(geom, 25830)) - ST_Area(geom::geography))
              / ST_Area(geom::geography) * 100)::numeric, 2) AS error_pct
FROM municipalities_ign
WHERE nameunit IN ('Taramundi', 'Llanes')
ORDER BY nameunit;
```

`Llanes`, `-0.03`; `Taramundi`, `0.19`. En el extremo oeste de Asturias, el huso 30 se equivoca en dos décimas por ciento, y en el este, en tres centésimas.

¿Y qué daría la primera idea, la de los dos husos? Dos trozos de la misma Asturias en dos sistemas distintos. Entonces, una tesela de bosque junto al río Eo y el municipio de al lado volverían a estar en sistemas distintos, y el servidor volvería a negarse a compararlos. Cada pregunta que cruzara el meridiano de 6 grados se convertiría en transformaciones de ida y vuelta. El precio de esa exactitud es complicar todo el trabajo, y la ganancia, dos décimas por ciento. La primera idea era equivocada, no porque sea inexacta, sino porque rompe lo principal: una capa, un sistema.

Por eso, para Asturias se ha acordado calcularlo todo en un solo sistema, el 25830, huso 30. Así lo hizo también el ministerio: el mapa forestal MFE25 de toda Asturias, del Eo al Deva, está en el 25830; lo vimos al cargarlo. Y la superficie de las teselas de la columna `superficie` la calculó el ministerio en este mismo sistema. Lo comprobamos con la primera tesela de la tabla, que está en el extremo oeste, junto al límite con Galicia:

```sql
SELECT superficie, ST_Area(geom) / 10000 AS area_ha
FROM forest_mfe25
WHERE ogc_fid = 1;
```

`2.17009115006` y `2.1700911500625137`: la superficie en hectáreas (en una hectárea hay 10 000 metros cuadrados) que el ministerio escribió en el archivo coincide con la superficie en el 25830 hasta el undécimo decimal.

**Regla.** Para toda Asturias usamos un solo sistema, el 25830, ETRS89 / UTM huso 30, incluso para el oeste, que está en el huso 29. El error de superficie allí es de un 0,2 %, y una capa en un solo sistema importa más que esa exactitud. El precio del convenio lo hemos medido, no adivinado.

## 5. ¿Cómo se mide directamente sobre la Tierra, sin mapa plano?

En el apartado anterior tomamos la superficie «real» con `::geography`. ¿Qué es eso?

PostGIS tiene un segundo tipo para las figuras: **`geography`** [4]. En él, las coordenadas se guardan en grados de latitud y longitud, como en el 4326 o el 4258. Pero las medidas no se calculan sobre un plano, sino sobre el elipsoide, una superficie que reproduce la forma de la Tierra. Y la respuesta está siempre en metros: la superficie, en metros cuadrados; la longitud y la distancia, en metros [4]. `geom::geography` es la conocida escritura `::`, «lee esto como otro tipo»: lee esta geometría como geography.

**En pocas palabras:** `geography` es una figura en grados que el servidor mide sobre el elipsoide de la Tierra y cuya medida da en metros.

**La primera idea:** si `geography` mide sobre la Tierra de verdad, y el 25830 sobre una hoja desplegada, `geography` tendría que coincidir con las superficies oficiales.

Las superficies oficiales de los municipios de Asturias las publica SADEI, el servicio regional de estadística [11]. Calculamos la superficie de toda Asturias de dos maneras:

```sql
SELECT round((sum(ST_Area(ST_Transform(geom, 25830))) / 1000000)::numeric, 2) AS zone_30,
       round((sum(ST_Area(geom::geography)) / 1000000)::numeric, 2) AS ellipsoid
FROM municipalities_ign
WHERE codnut2 = 'ES12';
```

`10612.85` y `10605.23`. Según SADEI, la superficie de Asturias es de 10 605,234 km² [11]. Con el elipsoide coincide hasta la centésima de kilómetro cuadrado, y el huso 30 da 7,6 km² más. Los municipios coinciden igual: según SADEI, Taramundi tiene 82,164 km², y Llanes, 262,934 km² [11], exactamente lo que obtuvimos sobre el elipsoide en el apartado anterior. La primera idea se ha confirmado: los números de `geography` coinciden con la estadística oficial. Cómo calcula exactamente SADEI no lo dice su página, pero las respuestas son iguales hasta la milésima.

Digamos también con franqueza lo que no ha coincidido. Para Siero, SADEI da 211,241 km² [11], y sobre el elipsoide nos sale menos:

```sql
SELECT ST_Area(geom::geography) / 1000000 AS km2
FROM municipalities_ign
WHERE nameunit = 'Siero';
```

`210.9703967548809`: 0,27 km² menos. Por qué en Siero no ha coincidido, y en los demás sí, hasta el metro, no lo sabemos; lo más probable es que SADEI y nuestra capa tengan versiones distintas del límite de Siero. No lo hemos comprobado.

Entonces, ¿para qué el 25830, si `geography` es más exacta? `geography` tiene su precio. Tiene menos funciones que la geometría normal, y calcula más despacio [4]. La documentación de PostGIS aconseja: para un territorio local pequeño, la geometría normal en una proyección adecuada; `geography`, para datos de todo un país, un continente o el mundo entero [4]. Asturias es un territorio local pequeño.

| | `geometry` en el 25830 | `geography` |
|---|---|---|
| coordenadas | metros sobre la hoja plana del huso 30 | grados |
| dónde mide | sobre un plano | sobre el elipsoide de la Tierra |
| unidades de la respuesta | metros | siempre metros |
| exactitud en Asturias | hasta un 0,2 % en el oeste | como la de la estadística oficial |
| funciones | todas las funciones de PostGIS | menos |
| velocidad | más rápida | más lenta |

**Regla.** Cada día, en Asturias, trabajamos con `geometry` en el 25830: todas las funciones, metros, un solo sistema. Cuando hace falta una superficie o una longitud «como en la estadística oficial», o los datos abarcan un territorio enorme, usamos `geography`.

## 6. ¿Cómo se mide una longitud?

La longitud de una línea la mide la función **`ST_Length`** [5]. En nuestras tablas todavía no hay líneas, pero sabemos hacer una línea con dos puntos, con la función `ST_MakeLine`. Unimos dos puntos de FIRMS: el de la acería de Gijón y el foco más potente de 2025, de 1147 megavatios.

Las coordenadas de los dos puntos ya las hemos visto: el foco, `POINT(-4.85648 43.11369)`; la acería, `POINT(-5.73265 43.52991)`.

```sql
WITH points AS (
    SELECT ST_SetSRID(ST_MakePoint(-4.85648, 43.11369), 4326) AS fire,
           ST_SetSRID(ST_MakePoint(-5.73265, 43.52991), 4326) AS plant
)
SELECT ST_Length(ST_MakeLine(fire, plant)) AS degrees,
       ST_Length(ST_Transform(ST_MakeLine(fire, plant), 25830)) AS zone_30_m,
       ST_Length(ST_MakeLine(fire, plant)::geography) AS ellipsoid_m
FROM points;
```

En el paso `points` hacemos dos puntos y les damos los nombres `fire` y `plant`, y en el paso siguiente los unimos con una línea y la medimos de tres maneras. La respuesta:

```text
0.9700066789976247    84790.97082392244    84788.40696378102
```

Lo mismo que con la superficie. En grados, `0.97`, un número sin sentido. En el huso 30, 84 790,97 metros; sobre el elipsoide, 84 788,41. Unos 85 kilómetros, y las dos maneras se separan en 2,6 metros.

¿Y si le pedimos la longitud a un polígono?

```sql
SELECT ST_Length(ST_Transform(geom, 25830))
FROM municipalities_ign
WHERE nameunit = 'Siero';
```

`0`. Para un polígono, `ST_Length` responde siempre cero: una superficie no tiene longitud [5]. La longitud del límite de un polígono la mide otra función, **`ST_Perimeter`**, el perímetro [6]:

```sql
SELECT ST_Perimeter(ST_Transform(geom, 25830)) / 1000 AS km
FROM municipalities_ign
WHERE nameunit = 'Siero';
```

`93.97993923010961`: el límite de Siero mide unos 94 kilómetros.

Este número ayuda a entender la diferencia con SADEI del apartado anterior. Las líneas de los límites tienen una incertidumbre de unos 40 metros. Una franja de 40 metros de ancho a lo largo de un límite de 94 kilómetros, ¿cuántos kilómetros cuadrados son?

```sql
SELECT 94 * 0.04;
```

`3.76` km². La imprecisión del propio límite puede mover la superficie de Siero varios kilómetros cuadrados, y la diferencia de 0,27 km² está dentro de esa imprecisión.

**Regla.** La longitud de una línea la mide `ST_Length`, y la longitud del límite de un polígono, `ST_Perimeter`; las dos, en las unidades del sistema, así que primero pasamos a metros. `ST_Length` de un polígono es siempre cero.

## 7. ¿Cómo se llevan todas las capas a un mismo sistema?

Hemos acordado trabajar en el 25830. Pero nuestros municipios están en el 4258, y los puntos, en el 4326. Se puede escribir `ST_Transform` cada vez en la nota, pero es incómodo: es largo, es fácil olvidarlo, y el servidor transformará miles de figuras con cada pregunta.

**La primera idea:** sobrescribimos la columna `geom` directamente en el 25830, y así todo estará en un mismo sistema.

No conviene hacerlo. La columna `geom` son los datos tal como los entregó la fuente. Si la sobrescribimos, perderemos las coordenadas originales, y ya no se podrán comparar con el archivo del IGN. Es mejor dejar la columna original como está y añadir al lado una columna de trabajo, `geom_25830`. Así se hace con cualquier dato original: el original no se toca, se trabaja con una copia.

Añadimos la columna a los municipios. La regla de la columna: solo multipolígonos y solo en el 25830:

```sql
ALTER TABLE municipalities_ign
ADD COLUMN geom_25830 geometry(MultiPolygon, 25830);
```

`Updated Rows 0`: la columna ha aparecido, vacía. La rellenamos con las figuras transformadas:

```sql
UPDATE municipalities_ign
SET geom_25830 = ST_Transform(geom, 25830);
```

`Updated Rows 8132`. Lo mismo con los puntos de FIRMS, solo que con la regla de columna para puntos:

```sql
ALTER TABLE firms_2025
ADD COLUMN geom_25830 geometry(Point, 25830);
```

`Updated Rows 0`.

```sql
UPDATE firms_2025
SET geom_25830 = ST_Transform(geom, 25830);
```

`Updated Rows 30751`. El bosque ya está en el 25830; no hace falta añadirle nada. Lo comprobamos en la lista de columnas de geometría:

```sql
SELECT f_table_name, f_geometry_column, srid, type
FROM geometry_columns
ORDER BY f_table_name, f_geometry_column;
```

Cinco filas:

```text
firms_2025          geom         4326   POINT
firms_2025          geom_25830   25830  POINT
forest_mfe25        geom         25830  POLYGON
municipalities_ign  geom         4258   MULTIPOLYGON
municipalities_ign  geom_25830   25830  MULTIPOLYGON
```

Ahora cada capa tiene una columna en el 25830. Comprobamos que la transformación ha conservado la superficie: la superficie de Siero en la columna nueva, sin ningún `ST_Transform` en la nota:

```sql
SELECT ST_Area(geom_25830) / 1000000 AS km2
FROM municipalities_ign
WHERE nameunit = 'Siero';
```

`211.04724992556334`: el mismo número que en el apartado 3.

Y por fin, la pregunta a la que el servidor ya se negó una vez: ¿a qué distancia de Siero está la primera tesela de bosque? Entonces el municipio estaba en el 4258, y el bosque, en el 25830. Ahora usamos la columna de trabajo:

```sql
SELECT ST_Distance(m.geom_25830, f.geom)
FROM municipalities_ign m, forest_mfe25 f
WHERE m.nameunit = 'Siero'
  AND f.ogc_fid = 1;
```

`96028.97430430951`: unos 96 kilómetros. El servidor ha respondido: las dos figuras están en un mismo sistema, y la respuesta está en metros. La tesela número 1 está en el extremo oeste de Asturias, por eso está lejos de Siero.

**Regla.** La columna de geometría original no se toca. Al lado añadimos una columna de trabajo en el 25830 (`ADD COLUMN geom_25830 geometry(tipo, 25830)` y después `UPDATE … SET geom_25830 = ST_Transform(geom, 25830)`) y la comprobamos en `geometry_columns`. A partir de ahí, todas las capas las comparamos por sus columnas en el 25830.

## Con cualquier otro dato

Cada vez que hay que medir algo, nos preguntamos:

1. **¿En qué unidades está la figura?** El SRID, en `geometry_columns`. En grados no se puede medir; primero hay que transformar.
2. **¿A qué sistema transformamos?** Al sistema métrico de nuestro territorio, uno solo para todas las capas: para Asturias, el 25830. Para otro territorio, su huso UTM o el sistema nacional, y el convenio lo dejamos escrito.
3. **¿Transformar o cambiar la etiqueta?** Transforma `ST_Transform`. `ST_SetSRID`, solo cuando se ha perdido el número y las coordenadas ya están en el sistema correcto.
4. **¿Con qué medimos?** La superficie, con `ST_Area`; la longitud de una línea, con `ST_Length`; el límite de un polígono, con `ST_Perimeter`; la distancia, con `ST_Distance`. La respuesta está en metros: la superficie la dividimos entre 1 000 000 para tener km² o entre 10 000 para tener hectáreas.
5. **¿Con qué exactitud?** En el centro de un huso UTM, casi exacta; en los bordes y fuera de ellos el error crece; el precio lo medimos comparando con `geography`. Para números «como en la estadística oficial» y para territorios enormes, `geography`.
6. **¿Cómo lo guardamos?** La columna original se queda; al lado, una columna de trabajo en el sistema común.

## Guardamos la hoja

`⌘S` → botón derecho en la pestaña → **Rename File** → `06_03_measurements.sql`.

## Trucos de programador

Una capa se puede transformar en el mismo momento de cargarla. `ogr2ogr` tiene la opción `-t_srs`, *target spatial reference system*, «sistema al que transformar» [7]. Por ejemplo, así los municipios habrían llegado a la base de datos directamente en el 25830:

```bash
ogr2ogr -f PostgreSQL PG:"host=localhost port=5432 dbname=pajares user=postgres" lineas_limite.gpkg recintos_municipales_inspire_peninbal_etrs89 -nln municipalities_ign_25830 -t_srs EPSG:25830
```

Esta orden no la ejecutamos: ya tenemos una columna de trabajo. Pero en un proyecto se hace a menudo así: el archivo original se queda intacto en la carpeta de datos, y la capa llega a la base de datos directamente en el sistema común. No hay que confundirla con la opción parecida `-a_srs`: esta, como `ST_SetSRID`, solo asigna el número del sistema, sin transformar nada [7].

## Dato curioso

El foco más potente de 2025 de nuestra tabla FIRMS, de 1147 megavatios, no está en Asturias. Si buscamos el municipio dentro del cual está ese punto (cómo se hace lo veremos muy pronto), sale Posada de Valdeón, un municipio de la provincia de León en los Picos de Europa. En el archivo de toda España del año no hay un píxel más potente: de noche, el 18 de agosto, a las 03:16 en tiempo universal, el satélite lo registró como el foco más fuerte del país. El límite de Asturias es una línea en el mapa, pero el fuego no conoce límites: por eso, en la parte del libro dedicada al proyecto miraremos también el lado leonés de la línea.

## Errores posibles

**La superficie de Siero es `0.023`.** La figura está en grados, y la respuesta, en «grados cuadrados». Antes de `ST_Area` transformamos la figura: `ST_Area(ST_Transform(geom, 25830))`.

**La superficie en «metros cuadrados» ha salido diminuta, aunque el SRID es 25830.** En lugar de `ST_Transform` se ha usado `ST_SetSRID`: el número ha cambiado, y las coordenadas siguen en grados.

**`function round(double precision, integer) does not exist`, código `42883`.** `round` con número de decimales solo funciona con `numeric`, y las funciones de PostGIS responden con un número `double precision`. Convertimos el tipo: `round((ST_Area(...) / 1000000)::numeric, 2)`.

**`ST_Length` de un polígono ha devuelto `0`.** Un polígono no tiene longitud. La longitud de su límite la mide `ST_Perimeter`.

**`Operation on mixed SRID geometries`, código `XX000`.** En una misma nota hay figuras en sistemas distintos. Usamos las columnas de trabajo `geom_25830` o transformamos una figura al sistema de la otra.

**`Geometry SRID (4258) does not match column SRID (25830)`, código `22023`.** En el `UPDATE` se ha olvidado `ST_Transform`, y metemos en la columna del 25830 una figura en el 4258. La regla de la columna no la deja entrar: escribimos `SET geom_25830 = ST_Transform(geom, 25830)`.

**`column "geom_25830" of relation "municipalities_ign" already exists`, código `42701`.** La columna ya está añadida; por ejemplo, la nota `ALTER TABLE` se ha ejecutado por segunda vez. No se ha roto nada: pasamos al `UPDATE`.

## Lo que hemos entendido

Solo se puede medir en metros, y los grados los transforma a metros `ST_Transform`.

- Una función de medida responde en las unidades del sistema de la figura: en el 4258, la superficie de Siero son 0,023 «grados cuadrados».
- Un grado de longitud en Asturias son unos 81 kilómetros, no 111: no existe un solo factor para los grados.
- `ST_Transform` transforma cada vértice; `ST_SetSRID` solo cambia la etiqueta.
- Toda Asturias la calculamos en el 25830 (ETRS89 / UTM 30), incluso el oeste, que está en el huso 29: el error de superficie allí es de un 0,2 %, y un solo sistema para todas las capas importa más. Lo mismo hizo el ministerio en el MFE25.
- `geography` mide sobre el elipsoide y responde siempre en metros; sus superficies han coincidido con la estadística oficial de SADEI. Para el trabajo local es más cómoda `geometry` en una proyección.
- `ST_Area` es la superficie; `ST_Length`, la longitud de una línea, y `ST_Perimeter`, el límite de un polígono.
- La columna original la conservamos, y al lado, la columna de trabajo `geom_25830`. Con ella, el servidor ha comparado por fin un municipio con el bosque.

Ahora todas nuestras capas se pueden comparar entre sí. Más adelante empezaremos a preguntar qué está dónde: qué puntos están dentro de qué municipio.

## Tres preguntas

**1. ¿Por qué `ST_Area` de un municipio en el 4258 responde con un número pequeño y no con kilómetros cuadrados?**

:::{dropdown} Respuesta

El servidor calcula la superficie en las unidades en las que están escritas las coordenadas de la figura. En el 4258 son grados, y la respuesta está en «grados cuadrados». Y un grado cuadrado no se pasa a km² con un solo factor: en Asturias, un grado de longitud es más corto que un grado de latitud (unos 81 y 111 kilómetros). Hay que transformar la figura con `ST_Transform` a un sistema en metros.
:::

**2. ¿En qué se diferencia `ST_Transform(geom, 25830)` de `ST_SetSRID(geom, 25830)`?**

:::{dropdown} Respuesta

`ST_Transform` transforma las coordenadas de cada vértice, y la misma figura sobre el terreno recibe números nuevos, en metros del huso 30. `ST_SetSRID` no cambia las coordenadas: solo escribe un número de sistema nuevo. Los grados siguen siendo grados, pero el servidor cree que son metros, y todas las medidas salen sin sentido.
:::

**3. El oeste de Asturias está en el huso 29. ¿Por qué calculamos de todos modos toda Asturias en el 25830?**

:::{dropdown} Respuesta

Porque las capas que hay que comparar tienen que estar en un mismo sistema: si no, en cada pregunta junto al meridiano de 6 grados el servidor se negaría o exigiría transformaciones. El precio lo hemos medido: en el extremo oeste, la superficie en el huso 30 es un 0,2 % mayor que la real, más o menos, y en el este, unas centésimas por ciento. Lo mismo hizo el ministerio en el mapa forestal MFE25.
:::

## Calentamiento

Los cinco primeros ejercicios recorren los pasos de la lección con otro municipio: Lena.

**4. ¿Qué responderá `ST_Area` con la columna original `geom` de Lena? ¿En qué unidades está?**

:::{dropdown} Respuesta

```sql
SELECT ST_Area(geom)
FROM municipalities_ign
WHERE nameunit = 'Lena';
```

`0.03516780867355304`, en «grados cuadrados»: la columna `geom` está en el sistema 4258.
:::

**5. ¿Qué superficie tiene Lena en kilómetros cuadrados en el sistema 25830?**

:::{dropdown} Respuesta

```sql
SELECT round((ST_Area(ST_Transform(geom, 25830)) / 1000000)::numeric, 3)
FROM municipalities_ign
WHERE nameunit = 'Lena';
```

`318.355` km².
:::

**6. ¿Qué superficie tiene Lena sobre el elipsoide y cuánta da SADEI?**

:::{dropdown} Respuesta

```sql
SELECT round((ST_Area(geom::geography) / 1000000)::numeric, 3)
FROM municipalities_ign
WHERE nameunit = 'Lena';
```

`318.196` km². Según SADEI, 318,197 km² [11]: coincide hasta la milésima. El huso 30 da 0,16 km² más.
:::

**7. ¿Cuánto mide el límite de Lena en kilómetros?**

:::{dropdown} Respuesta

```sql
SELECT round((ST_Perimeter(geom_25830) / 1000)::numeric, 1)
FROM municipalities_ign
WHERE nameunit = 'Lena';
```

`95.2` kilómetros. Usamos la columna de trabajo `geom_25830`: ya está en metros.
:::

**8. ¿A cuántos kilómetros de Lena estuvo el foco más potente de 2025 (`frp = 1147.04`)?**

:::{dropdown} Respuesta

```sql
SELECT round((ST_Distance(m.geom_25830, p.geom_25830) / 1000)::numeric, 1)
FROM municipalities_ign m, firms_2025 p
WHERE m.nameunit = 'Lena'
  AND p.frp = 1147.04;
```

`67.9` kilómetros. Las dos figuras están en columnas de trabajo del 25830, así que el servidor las compara sin negarse.
:::

Los tres últimos ejercicios son sobre lo que ya hemos visto.

**9. ¿Cuántas incidencias hay anotadas en total en las llamadas al 112 de 2018?**

:::{dropdown} Respuesta

```sql
SELECT sum(incidents)
FROM calls_112
WHERE extract(year FROM incident_date) = 2018;
```

`2705`.
:::

**10. ¿Cómo cambió la población de Lena de 2025 a 2026?**

:::{dropdown} Respuesta

```sql
SELECT year, population
FROM population
WHERE municipality = 'Lena'
  AND year IN (2025, 2026)
ORDER BY year;
```

2025, `10382`; 2026, `10560`: 178 habitantes más.
:::

**11. ¿Qué día de 2025 vio el satélite más fuentes de calor fijas (`type = 2`)?**

:::{dropdown} Respuesta

```sql
SELECT acq_date, count(*) AS points
FROM firms_2025
WHERE type = 2
GROUP BY acq_date
ORDER BY points DESC
LIMIT 1;
```

`2025-06-18`, `30` puntos.
:::

## Fuentes

1. PostGIS Documentation, ST_Area — https://postgis.net/docs/ST_Area.html (consultado el 25.12.2026).
2. PostGIS Documentation, ST_Transform — https://postgis.net/docs/ST_Transform.html (consultado el 25.12.2026).
3. EPSG:25830, ETRS89 / UTM zone 30N: ámbito de uso «Europe between 6°W and 0°W», meridiano central −3°, escala 0,9996 — https://epsg.io/25830 (consultado el 25.12.2026).
4. PostGIS Documentation, 4.3 Geography Data Type: medidas en metros sobre el esferoide, menos funciones, más lento, cuándo elegir geography — https://postgis.net/docs/using_postgis_dbmanagement.html (consultado el 25.12.2026).
5. PostGIS Documentation, ST_Length — https://postgis.net/docs/ST_Length.html (consultado el 25.12.2026).
6. PostGIS Documentation, ST_Perimeter — https://postgis.net/docs/ST_Perimeter.html (consultado el 25.12.2026).
7. GDAL Documentation, ogr2ogr: `-t_srs`, `-a_srs` — https://gdal.org/en/stable/programs/ogr2ogr.html (consultado el 25.12.2026).
8. Datos: CNIG, Límites municipales, provinciales y autonómicos, GeoPackage, versión 26/11/2026 — https://centrodedescargas.cnig.es/CentroDescargas/limites-municipales-provinciales-autonomicos. «BDLJE CC-BY 4.0 ign.es».
9. Datos: MITECO, Mapa Forestal de España 1:25 000 (MFE25), Principado de Asturias — https://www.miteco.gob.es/es/cartografia-y-sig/ide/descargas/biodiversidad/mfe_asturias.html. «© Ministerio para la Transición Ecológica y el Reto Demográfico».
10. Ayuntamiento de Siero, «Siero en cifras. Resumen general»: «Tiene una superficie total de 211,23 km2» — https://www.ayto-siero.es/descarga/65/resumen-general/4325/resumen-general.pdf (consultado el 25.12.2026).
11. SADEI, Superficie según estratos de altura — Asturias (tabla 01020406): Asturias 10 605,234 km², Taramundi 82,164, Llanes 262,934, Lena 318,197, Siero 211,241 — https://www.sadei.es/sadei/Resources/PX/Databases/01/02/04/01020406.xlsx; descripción del conjunto — https://datos.gob.es/es/catalogo/a03002951-superficie-segun-estratos-de-altura-asturias (descargado el 25.12.2026).
12. Datos: NASA FIRMS, VIIRS S-NPP, archivo anual de España de 2025 — https://firms.modaps.eosdis.nasa.gov/data/country/viirs-snpp/2025/viirs-snpp_2025_Spain.csv. El agradecimiento a FIRMS, como en la lección sobre los puntos.
