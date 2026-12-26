---
title: "Lección 7.1. Qué está dónde"
site:
  hide_footer_links: true
---

Ahora todas nuestras capas están en un mismo sistema de referencia de coordenadas, y el servidor está listo para compararlas. Hoy le haremos la primera pregunta espacial de verdad: ¿está este punto en este municipio? Veremos que la palabra «dentro» tiene varios sentidos distintos, y que el servidor los distingue con más rigor que nosotros cuando hablamos. Sobre todo donde un punto o una tesela de bosque cae justo en el límite.

## Lo que ya sabemos

**Dónde estamos en el libro.** Empieza el capítulo 7: preguntas sobre el lugar. La ficha del vano pregunta: en qué municipio está el apoyo, cuántos incendios hubo en ese municipio, qué bosque crece en la franja junto a la línea. Todas estas preguntas empiezan por una sola: si una figura está dentro de otra o la toca. Hoy aprendemos a hacer esta pregunta bien.

**Lo que ya tenemos.** Las tres capas tienen una columna en el sistema 25830, en metros:

| tabla | columna de trabajo | qué contiene |
|---|---|---|
| `firms_2025` | `geom_25830` | 30 751 puntos de incendios de 2025 |
| `municipalities_ign` | `geom_25830` | 8132 municipios de España, multipolígonos |
| `forest_mfe25` | `geom` | 33 726 teselas de bosque de Asturias |

Sabemos medir la distancia entre figuras (`ST_Distance`), tomar la coordenada más pequeña y la más grande de una figura (`ST_XMin`, `ST_XMax`) y las coordenadas de un punto (`ST_X`, `ST_Y`). Sabemos dar nombre a una respuesta intermedia en un paso `WITH` y poner dos tablas separadas por una coma en `FROM`, para que el servidor forme parejas con sus filas. Sabemos que las líneas de los límites del IGN tienen una incertidumbre de unos 40 metros.

**Lo que aún no podemos hacer.** Preguntar al servidor «¿está este punto dentro de este municipio?» y obtener como respuesta un sí o un no.

**Lo que haremos hoy y para qué.** Conoceremos las tres funciones-pregunta principales de PostGIS: `ST_Intersects` («¿tienen algún punto en común?»), `ST_Within` («¿está entero dentro?») y `ST_Contains` («¿contiene entero?»). Veremos por qué un mismo punto puede estar «en» tres municipios a la vez y en ninguno de ellos. Y comprobaremos si una tesela de bosque de Asturias está siempre en un solo municipio. De eso depende cómo contaremos después los incendios y el bosque por municipios.

Las notas las ejecutamos en DBeaver, en una hoja nueva de la base de datos `pajares`: en **Connections** seleccionamos **pajares** y después **SQL ▾ → New SQL script**. Una nota es un bloque gris y una pulsación de `⌘↩` con el cursor dentro de ella; entre una nota y otra dejamos una línea en blanco. La lección no cambia nada en las tablas: solo pregunta.

## 1. ¿En qué municipio está la acería de Gijón?

Tomamos un punto de FIRMS conocido: la primera noche del año, la acería de la costa. Tiene la potencia más pequeña de los puntos de la pasada de las 01:27, `frp = 2.49`, así que es fácil encontrarlo:

```sql
SELECT acq_date, acq_time, frp, ST_X(geom_25830), ST_Y(geom_25830)
FROM firms_2025
WHERE acq_date = '2025-01-01'
  AND acq_time = '0127'
  AND frp = 2.49;
```

Una fila: `2025-01-01`, `0127`, `2.49`, `279185.4098028926`, `4823291.243000207`. Son la `x` y la `y` del punto en metros del huso 30.

**La primera idea:** un punto está en un municipio si su `x` cae entre el borde más occidental y el más oriental del municipio, y su `y`, entre el más meridional y el más septentrional. Eso sabemos hacerlo: los bordes los dan `ST_XMin`, `ST_XMax`, `ST_YMin` y `ST_YMax`.

Lo comprobamos con dos vecinos: Gijón y Carreño, el municipio que está al oeste:

```sql
SELECT m.nameunit,
       ST_X(p.geom_25830) BETWEEN ST_XMin(m.geom_25830) AND ST_XMax(m.geom_25830)
   AND ST_Y(p.geom_25830) BETWEEN ST_YMin(m.geom_25830) AND ST_YMax(m.geom_25830) AS in_box
FROM municipalities_ign m, firms_2025 p
WHERE m.nameunit IN ('Gijón', 'Carreño')
  AND p.acq_date = '2025-01-01'
  AND p.acq_time = '0127'
  AND p.frp = 2.49;
```

`BETWEEN … AND …` significa «entre»: es verdadero si el número no es menor que el primero ni mayor que el segundo. La respuesta:

```text
Gijón     true
Carreño   true
```

Es la primera respuesta del libro en la que la columna no tiene ni un número ni un texto, sino un «sí» o un «no»: el tipo `boolean`. `true` significa «sí», y `false`, «no». DBeaver puede mostrarlos con las palabras `true` y `false` o con iconos, un cuadradito con una marca y un cuadradito vacío; depende de su configuración, el sentido es el mismo.

El punto ha «caído» en los dos municipios a la vez. Pero la acería está sobre un solo terreno, no sobre dos. La primera idea era equivocada. ¿Por qué?

Los cuatro bordes no son el límite del municipio, sino un rectángulo en el que cabe el municipio. Ese rectángulo se llama **rectángulo envolvente** (en inglés, *bounding box*). Los municipios no son rectangulares, y el rectángulo de Carreño abarca un trozo del terreno de Gijón: justo donde está la acería. Es como una caja de zapatos: la bota cabe en la caja, pero en la caja queda mucho sitio que no es bota.

**En pocas palabras:** el rectángulo envolvente es el rectángulo más pequeño, con los lados paralelos a los ejes `x` e `y`, en el que cabe una figura. Es más tosco que la propia figura.

Hace falta una comprobación por el propio límite, no por la caja. La hace la función **`ST_Intersects`**, «¿se cortan?»: es verdadera si las dos figuras tienen al menos un punto en común [1].

```sql
SELECT m.nameunit, ST_Intersects(m.geom_25830, p.geom_25830)
FROM municipalities_ign m, firms_2025 p
WHERE m.nameunit IN ('Gijón', 'Carreño')
  AND p.acq_date = '2025-01-01'
  AND p.acq_time = '0127'
  AND p.frp = 2.49;
```

La respuesta:

```text
Gijón     true
Carreño   false
```

Ahora sí: la acería está en Gijón. El servidor ha comprobado el punto con el límite real, no con la caja.

Lo curioso es que el propio PostGIS empieza por la misma caja que nuestra primera idea. `ST_Intersects` compara primero, deprisa, los rectángulos envolventes, y solo en las figuras cuyas cajas se cortan comprueba los límites reales [1]. La caja es un buen primer paso rápido, pero no es la respuesta. Cómo acelera esto la búsqueda lo veremos cuando hablemos del índice espacial.

**Regla.** Si un punto ha caído en una figura lo decide `ST_Intersects` con el límite real. La comparación con los bordes (`ST_XMin`…`ST_YMax`) solo comprueba el rectángulo envolvente y da coincidencias de más.

## 2. ¿«Dentro» y «contiene» son lo mismo?

`ST_Intersects` responde a la pregunta más amplia: si hay algún punto en común. Pero a menudo queremos preguntar con más rigor: si el punto está **entero dentro** del municipio. Para eso hay dos funciones:

- **`ST_Within(A, B)`**: «A está dentro de B»;
- **`ST_Contains(A, B)`**: «A contiene a B».

**La primera idea:** son dos comprobaciones distintas, y para un punto en un municipio las dos responderán «sí» en cualquier orden.

Preguntamos por la acería y Gijón todas las variantes a la vez:

```sql
SELECT ST_Within(p.geom_25830, m.geom_25830)   AS point_within_municipality,
       ST_Contains(m.geom_25830, p.geom_25830) AS municipality_contains_point,
       ST_Within(m.geom_25830, p.geom_25830)   AS municipality_within_point,
       ST_Contains(p.geom_25830, m.geom_25830) AS point_contains_municipality
FROM municipalities_ign m, firms_2025 p
WHERE m.nameunit = 'Gijón'
  AND p.acq_date = '2025-01-01'
  AND p.acq_time = '0127'
  AND p.frp = 2.49;
```

La respuesta:

```text
true   true   false   false
```

Las dos primeras respuestas son «sí», y las dos últimas, «no». La primera idea se ha equivocado dos veces. Primero, `ST_Within` y `ST_Contains` no son dos comprobaciones distintas, sino la misma leída desde cada extremo: «el punto está dentro del municipio» y «el municipio contiene el punto» son la misma afirmación. La documentación lo dice así: `ST_Contains` es la inversa de `ST_Within`, es decir, `ST_Contains(A, B)` es lo mismo que `ST_Within(B, A)` [2]. Segundo, el orden importa: el municipio no está dentro del punto, y el punto no contiene el municipio.

Es como las frases «el libro está en el cajón» y «el cajón contiene el libro». El sentido es el mismo, pero si cambiamos de sitio el libro y el cajón, sale algo falso.

En `ST_Intersects` el orden no importa: un punto en común de A con B es lo mismo que de B con A.

| función | pregunta | ¿importa el orden? |
|---|---|---|
| `ST_Intersects(A, B)` | ¿tienen A y B al menos un punto en común? | no |
| `ST_Within(A, B)` | ¿está A entero dentro de B? | sí |
| `ST_Contains(A, B)` | ¿contiene A entero a B?; es lo mismo que `ST_Within(B, A)` | sí |

**Regla.** `ST_Within` y `ST_Contains` son una misma comprobación desde cada extremo. Leemos la escritura como una frase, «la primera figura está dentro de la segunda» o «la primera figura contiene a la segunda», y vigilamos que la frase sea verdad.

## 3. ¿Cuántos focos hay en un municipio?

Ahora no un punto, sino todos. ¿Cuántos puntos de FIRMS de 2025 hay en Lena? Necesitamos una figura, Lena, y todos los puntos que están dentro de ella. Primero, con un paso `WITH`, tomamos la figura de Lena y le damos un nombre, y después la ponemos al lado de la tabla de puntos:

```sql
WITH lena AS (
    SELECT geom_25830 AS g
    FROM municipalities_ign
    WHERE nameunit = 'Lena'
)
SELECT p.acq_date, p.type, p.confidence
FROM firms_2025 p, lena
WHERE ST_Within(p.geom_25830, lena.g)
ORDER BY p.acq_date;
```

En el paso `lena` hay una sola fila, así que las parejas «punto + Lena» son simplemente todos los puntos, y `WHERE` deja los que están dentro. La respuesta son tres filas:

```text
2025-04-01   0   n
2025-04-01   0   n
2025-04-01   0   n
```

**La primera idea:** tres puntos son tres incendios en Lena en un año.

Miremos las propias filas: las tres son del mismo día, el 1 de abril, de tipo `0` (vegetación), con seguridad normal. Los píxeles de FIRMS miden unos 375 metros, y un mismo frente de fuego enciende a menudo varios píxeles vecinos en una sola pasada. Tres puntos del mismo día son, muy probablemente, un incendio visto por tres píxeles. La primera idea era equivocada: el número de puntos no es el número de incendios. Cómo se agrupan los puntos vecinos lo veremos más adelante; de momento recordamos esto: lo que contamos son píxeles.

¿Y dónde hay muchos? Tomamos Cangas del Narcea, el municipio más grande de Asturias:

```sql
WITH cangas AS (
    SELECT geom_25830 AS g
    FROM municipalities_ign
    WHERE nameunit = 'Cangas del Narcea'
)
SELECT count(*)
FROM firms_2025 p, cangas
WHERE ST_Within(p.geom_25830, cangas.g);
```

`328` puntos.

**Regla.** Los puntos que hay dentro de una figura se seleccionan con `WHERE ST_Within(punto, figura)`. El número de puntos de FIRMS es el número de píxeles con calor, no el número de incendios.

## 4. ¿Y si el punto está justo en el límite?

Hasta ahora, los puntos estaban en algún sitio en medio del municipio. ¿Y si un punto está exactamente sobre la línea del límite? Tomamos un punto así a propósito: el primer vértice del límite de Siero. Para sacarlo hacen falta tres pasos, y cada uno lo da su propia función [4]:

1. `ST_GeometryN(geom_25830, 1)`: la primera parte del multipolígono. Siero solo tiene una, pero la función hace falta igualmente: la función siguiente solo trabaja con un polígono.
2. `ST_ExteriorRing(…)`: el límite exterior del polígono, una línea cerrada.
3. `ST_PointN(…, 1)`: el primer punto de esa línea.

```sql
SELECT ST_AsText(ST_PointN(ST_ExteriorRing(ST_GeometryN(geom_25830, 1)), 1))
FROM municipalities_ign
WHERE nameunit = 'Siero';
```

`POINT(271570.9999840148 4810703.000034133)`: un punto del límite de Siero.

**La primera idea:** un vértice del límite de Siero es un punto de Siero, así que está en Siero, y solo en él.

Preguntamos por este punto a todos los municipios de Asturias que tienen algún punto en común con él, y qué dicen de él `ST_Within` y `ST_Contains`:

```sql
WITH v AS (
    SELECT ST_PointN(ST_ExteriorRing(ST_GeometryN(geom_25830, 1)), 1) AS pt
    FROM municipalities_ign
    WHERE nameunit = 'Siero'
)
SELECT m.nameunit,
       ST_Intersects(m.geom_25830, v.pt) AS intersects,
       ST_Within(v.pt, m.geom_25830)     AS within,
       ST_Contains(m.geom_25830, v.pt)   AS contains
FROM municipalities_ign m, v
WHERE m.codnut2 = 'ES12'
  AND ST_Intersects(m.geom_25830, v.pt);
```

La respuesta:

```text
Siero     true   false   false
Llanera   true   false   false
Oviedo    true   false   false
```

Tres municipios, y en ninguno el punto está «dentro». La primera idea se equivoca en los dos sentidos. Este vértice es el sitio donde se juntan tres límites: Siero, Llanera y Oviedo. `ST_Intersects` les dice «sí» a los tres: el punto es de cada uno de ellos. Y `ST_Within` y `ST_Contains` les dicen «no» a los tres.

¿Por qué? Para el servidor, cada figura tiene tres partes: el **interior**, todo lo que está estrictamente dentro; el **límite**, la propia línea, y el **exterior**, todo lo demás. «Contiene», según las reglas de PostGIS, significa dos cosas: ningún punto de B está fuera de A, y los interiores de A y B tienen al menos un punto en común [2]. Un punto sobre la línea del límite tiene como interior a él mismo, y no cae en el interior del municipio. La documentación lo advierte claramente: un polígono no contiene los puntos que solo están en su límite [2].

Es como la valla entre dos fincas. El poste de la valla está en el límite. ¿De quién es? Según `ST_Intersects`, de los dos vecinos; según `ST_Within`, de nadie.

Para nuestro trabajo salen de aquí dos conclusiones, y las dos importan:

- Si contamos con `ST_Intersects`, un punto del límite se contará en cada vecino: dos o tres veces.
- Si contamos con `ST_Within`, no se contará en ninguno.

Que un punto de FIRMS caiga exactamente sobre la línea es muy poco probable. Pero en el proyecto tendremos apoyos de la línea y vértices de vanos, y las líneas y los polígonos se trazan a menudo por los mismos puntos. Allí, el límite es lo habitual.

**Regla.** Un punto sobre la línea del límite corta todas las figuras que se juntan en él, pero no está dentro de ninguna. Si contamos con `ST_Intersects`, nos arriesgamos a contarlo varias veces; si contamos con `ST_Within`, a perderlo.

## 5. ¿Una tesela de bosque está siempre en un solo municipio?

Un punto está dentro o en el límite. Pero un polígono puede estar en dos municipios a la vez. Lo comprobamos con la primera tesela del mapa forestal, en el oeste de Asturias.

**La primera idea:** el mapa forestal de Asturias está dibujado para Asturias, así que cada una de sus teselas está dentro de un municipio de Asturias.

```sql
SELECT m.nameunit, m.codnut3, ST_Within(f.geom, m.geom_25830) AS within
FROM forest_mfe25 f, municipalities_ign m
WHERE f.ogc_fid = 1
  AND ST_Intersects(f.geom, m.geom_25830);
```

La respuesta:

```text
Navia de Suarna   ES112   false
Ibias             ES120   false
```

La tesela corta dos municipios, y no está entera en ninguno. Ibias es Asturias (`ES120`). Pero Navia de Suarna es un municipio de la provincia de Lugo, en Galicia (`ES112`). Una tesela del mapa forestal de Asturias, según los límites del IGN, está en parte en Galicia. La primera idea era equivocada.

¿Cómo puede ser? El mapa forestal lo dibujó el ministerio, y los límites, el IGN, con materiales distintos y en momentos distintos. Los límites tienen una incertidumbre de unos 40 metros, y una tesela de 2,17 hectáreas cruza fácilmente una línea así. Eso no significa que uno de los mapas esté mal: pasa siempre que se ponen una encima de otra capas de fuentes distintas.

¿Cuántas teselas así tiene un municipio? Contamos las teselas de bosque que cortan Lena:

```sql
WITH lena AS (
    SELECT geom_25830 AS g
    FROM municipalities_ign
    WHERE nameunit = 'Lena'
)
SELECT count(*)
FROM forest_mfe25 f, lena
WHERE ST_Intersects(f.geom, lena.g);
```

`1224`. Y ahora las que están enteras en Lena:

```sql
WITH lena AS (
    SELECT geom_25830 AS g
    FROM municipalities_ign
    WHERE nameunit = 'Lena'
)
SELECT count(*)
FROM forest_mfe25 f, lena
WHERE ST_Within(f.geom, lena.g);
```

`1077`. La diferencia son 147 teselas: las que cruzan el límite de Lena. Si contamos el bosque de Lena con `ST_Intersects`, esas 147 teselas se contarán enteras en Lena y también en sus vecinos. Si lo contamos con `ST_Within`, no estarán en ninguno.

Ninguna de las dos respuestas sirve cuando necesitamos la superficie de bosque de un municipio. El camino correcto es cortar la tesela por el límite y quedarse con el trozo que está dentro. Eso lo aprenderemos cuando lleguemos a la superposición de capas. De momento, lo principal es saber que esas teselas existen y cuántas son.

**Regla.** Un polígono puede cortar varias figuras y no estar entero en ninguna. Antes de contar polígonos por otros polígonos, comprobamos cuántos cruzan los límites: `ST_Intersects` menos `ST_Within`.

## Con cualquier otro dato

Cada vez que preguntamos «qué está dónde», nos preguntamos:

1. **¿Están las dos figuras en un mismo sistema?** Usamos las columnas de trabajo `geom_25830`.
2. **¿Qué pregunta estamos haciendo en realidad?** Si hay algún punto en común, `ST_Intersects`. Si está entero dentro, `ST_Within(qué, dónde)` o, desde el otro extremo, `ST_Contains(dónde, qué)`.
3. **¿Es correcto el orden?** Leemos la escritura en voz alta, como una frase.
4. **¿Qué pasa con el límite?** Un punto sobre la línea corta todos los vecinos y no está en ninguno. Decidimos de antemano cómo contarlo.
5. **¿Qué pasa con los polígonos del límite?** Contamos cuántos cruzan el límite (`ST_Intersects` menos `ST_Within`). Si hace falta la superficie, habrá que cortarlos.
6. **¿No estaremos comparando solo cajas?** La comparación con `ST_XMin`…`ST_YMax` es el rectángulo envolvente, no la figura.

## Guardamos la hoja

`⌘S` → botón derecho en la pestaña → **Rename File** → `07_01_where_things_are.sql`.

## Trucos de programador

Para el caso del «punto en el límite», PostGIS tiene una función más: **`ST_Covers(A, B)`**, «A cubre a B»; la documentación dice que es una relación más amplia que `ST_Contains` [2]. Para ella, el límite es parte de la figura. Le preguntamos por el mismo vértice de Siero:

```sql
WITH v AS (
    SELECT ST_PointN(ST_ExteriorRing(ST_GeometryN(geom_25830, 1)), 1) AS pt
    FROM municipalities_ign
    WHERE nameunit = 'Siero'
)
SELECT m.nameunit, ST_Covers(m.geom_25830, v.pt) AS covers
FROM municipalities_ign m, v
WHERE m.codnut2 = 'ES12'
  AND ST_Intersects(m.geom_25830, v.pt);
```

`Siero`, `Llanera`, `Oviedo`: todos `true`. A diferencia de `ST_Contains`, `ST_Covers` considera suyo un punto del límite. Por eso, cuando hace falta «dentro o en el límite», se usa `ST_Covers` y no `ST_Contains`. Pero tampoco resuelve el problema de «de quién es el poste»: un poste en el límite de tres municipios se lo da a los tres.

## Dato curioso

Todas estas funciones, `ST_Intersects`, `ST_Within`, `ST_Contains` y `ST_Covers`, responden a preguntas sobre un mismo cuadro: cómo se cortan el interior, el límite y el exterior de dos figuras. Si escribimos todas las parejas (el interior, el límite y el exterior de una figura frente a esas mismas tres partes de la otra), sale una tabla de tres por tres. En cada casilla se escribe qué ha salido en el corte: nada, un punto, una línea o una superficie. Esta tabla se llama **DE-9IM** (Dimensionally Extended 9-Intersection Model). El propio planteamiento, comparar figuras por los cortes de sus interiores, límites y exteriores, viene de la norma Simple Features del consorcio OGC, y allí mismo se definen las preguntas ya hechas, como «contiene» y «se cortan» [3]. Una función ya hecha es un nombre corto para una pregunta frecuente, y la tabla completa para cualquier pareja de figuras la da la función `ST_Relate` [3].

## Errores posibles

**`Operation on mixed SRID geometries`, código `XX000`.** En la nota se han encontrado las columnas originales `geom`, en sistemas distintos. Usamos las columnas de trabajo `geom_25830`.

**Un punto ha «caído» en dos municipios vecinos.** Se han comparado las coordenadas con los bordes (`ST_XMin`, `ST_XMax`…), es decir, con el rectángulo envolvente. Lo comprobamos con la figura: `ST_Intersects`.

**`ST_Within` ha devuelto `false`, aunque en el mapa todo está dentro.** Comprobamos el orden: `ST_Within(qué, dónde)`. Si el orden es correcto, puede que la figura esté en el límite o se salga unos metros.

**Un punto del límite no se ha contado en ninguno.** `ST_Within` y `ST_Contains` no consideran suyo el límite. Si hace falta «dentro o en el límite», `ST_Covers`.

**La suma por municipios es mayor que el total de objetos.** Los objetos de los límites se han contado en cada vecino con `ST_Intersects`.

## Lo que hemos entendido

La pregunta «qué está dónde» el servidor la resuelve con los límites reales, y la palabra «dentro» tiene varios sentidos precisos.

- La comparación con los bordes de una figura es el rectángulo envolvente, una caja tosca: el punto de la acería «cayó» en Gijón y también en Carreño.
- `ST_Intersects` pregunta si hay algún punto en común; el orden no importa. Con ella, la acería está solo en Gijón.
- `ST_Within(A, B)` y `ST_Contains(B, A)` son una misma comprobación, «A entero dentro de B», desde cada extremo; el orden importa.
- El número de puntos de FIRMS es el número de píxeles, no de incendios: los tres puntos de Lena son un solo día.
- Un punto sobre la línea del límite corta a todos los vecinos (el vértice de Siero, tres municipios), pero no está dentro de ninguno. `ST_Covers` considera suyo el límite.
- Un polígono puede estar en varias figuras a la vez: una tesela de bosque de Asturias está en parte en Galicia; en Lena, 147 teselas de 1224 cruzan su límite.

Más adelante haremos esta pregunta no para un municipio, sino para todos a la vez, y contaremos los incendios de cada municipio de Asturias.

## Tres preguntas

**1. ¿Por qué comparar las coordenadas de un punto con `ST_XMin`, `ST_XMax`, `ST_YMin` y `ST_YMax` de un municipio no dice si el punto está en el municipio?**

:::{dropdown} Respuesta

Estos cuatro números definen el rectángulo envolvente, la caja en la que cabe el municipio. El municipio no es rectangular, y la caja abarca terreno ajeno. El punto de la acería cayó en la caja de Gijón y también en la de Carreño. Con el límite real responde `ST_Intersects`.
:::

**2. ¿En qué se diferencian `ST_Within(p, m)` y `ST_Contains(m, p)`?**

:::{dropdown} Respuesta

En nada: son una misma comprobación, «el punto p está entero dentro del municipio m», escrita desde cada extremo. Lo importante es no confundir el orden: `ST_Within(m, p)` pregunta si el municipio está dentro del punto, y responderá «no».
:::

**3. El vértice donde se juntan los límites de Siero, Llanera y Oviedo, ¿en qué municipio está?**

:::{dropdown} Respuesta

Según `ST_Intersects`, en los tres: es de cada uno de ellos. Según `ST_Within` y `ST_Contains`, en ninguno: está en el límite, no en el interior. Por eso, si contamos con `ST_Intersects`, se contará tres veces, y con `ST_Within`, ninguna. Cómo contar estos puntos lo decidimos de antemano.
:::

## Calentamiento

Los cinco primeros ejercicios recorren los pasos de la lección con otros datos: el foco más potente de 2025 (`frp = 1147.04`), Somiedo y Lena.

**4. ¿En qué municipio está el foco más potente de 2025? Comprobarlo con `ST_Intersects`.**

:::{dropdown} Respuesta

```sql
SELECT m.nameunit, m.codnut3
FROM municipalities_ign m, firms_2025 p
WHERE p.frp = 1147.04
  AND ST_Intersects(m.geom_25830, p.geom_25830);
```

`Posada de Valdeón`, `ES413`: la provincia de León.
:::

**5. ¿Está este foco dentro de Posada de Valdeón? Preguntarlo con `ST_Within` y, desde el otro extremo, con `ST_Contains`. ¿Qué responderá `ST_Contains` si confundimos el orden?**

:::{dropdown} Respuesta

```sql
SELECT ST_Within(p.geom_25830, m.geom_25830)   AS point_within,
       ST_Contains(m.geom_25830, p.geom_25830) AS municipality_contains,
       ST_Contains(p.geom_25830, m.geom_25830) AS point_contains
FROM municipalities_ign m, firms_2025 p
WHERE m.nameunit = 'Posada de Valdeón'
  AND p.frp = 1147.04;
```

`true`, `true`, `false`: el punto está dentro del municipio, el municipio lo contiene, y el punto no contiene el municipio.
:::

**6. ¿Cuántos puntos de FIRMS de 2025 hay en Somiedo?**

:::{dropdown} Respuesta

```sql
WITH somiedo AS (
    SELECT geom_25830 AS g
    FROM municipalities_ign
    WHERE nameunit = 'Somiedo'
)
SELECT count(*)
FROM firms_2025 p, somiedo
WHERE ST_Within(p.geom_25830, somiedo.g);
```

`196`.
:::

**7. Tomar el primer vértice del límite de Lena. ¿En qué municipios está según `ST_Intersects` y según `ST_Within`?**

:::{dropdown} Respuesta

```sql
WITH v AS (
    SELECT ST_PointN(ST_ExteriorRing(ST_GeometryN(geom_25830, 1)), 1) AS pt
    FROM municipalities_ign
    WHERE nameunit = 'Lena'
)
SELECT m.nameunit, ST_Within(v.pt, m.geom_25830) AS within
FROM municipalities_ign m, v
WHERE ST_Intersects(m.geom_25830, v.pt);
```

Tres filas: `Lena`, `Quirós` y `San Emiliano`, todas con `false`. Es el sitio donde se juntan tres municipios, y San Emiliano ya es León. Igual que el vértice de Siero, el punto corta a todos y no está dentro de ninguno.
:::

**8. ¿Cuántas teselas de bosque cortan Somiedo y cuántas están enteras en él? ¿Cuántas teselas cruzan su límite?**

:::{dropdown} Respuesta

```sql
WITH somiedo AS (
    SELECT geom_25830 AS g
    FROM municipalities_ign
    WHERE nameunit = 'Somiedo'
)
SELECT count(*)
FROM forest_mfe25 f, somiedo
WHERE ST_Intersects(f.geom, somiedo.g);
```

`809`.

```sql
WITH somiedo AS (
    SELECT geom_25830 AS g
    FROM municipalities_ign
    WHERE nameunit = 'Somiedo'
)
SELECT count(*)
FROM forest_mfe25 f, somiedo
WHERE ST_Within(f.geom, somiedo.g);
```

`686`. La diferencia: 123 teselas cruzan el límite de Somiedo.
:::

Los tres últimos ejercicios son sobre lo que ya hemos visto.

**9. ¿Qué superficie tiene Cangas del Narcea en kilómetros cuadrados (en el sistema 25830, con un decimal)?**

:::{dropdown} Respuesta

```sql
SELECT round((ST_Area(geom_25830) / 1000000)::numeric, 1)
FROM municipalities_ign
WHERE nameunit = 'Cangas del Narcea';
```

`824.6` km².
:::

**10. ¿Cuántos habitantes tenía toda Asturias en 2026?**

:::{dropdown} Respuesta

```sql
SELECT sum(population)
FROM population
WHERE year = 2026;
```

`1021412`.
:::

**11. ¿Cuántos municipios tiene la provincia de León (`codnut3 = 'ES413'`) en la capa del IGN?**

:::{dropdown} Respuesta

```sql
SELECT count(*)
FROM municipalities_ign
WHERE codnut3 = 'ES413';
```

`215`.
:::

## Fuentes

1. PostGIS Documentation, ST_Intersects: «Geometries intersect if they have any point in common»; comparación de rectángulos envolventes e índice espacial — https://postgis.net/docs/ST_Intersects.html (consultado el 25.12.2026).
2. PostGIS Documentation, ST_Contains: definición mediante el interior, el límite y el exterior; «polygons and lines do not contain lines and points lying fully in their boundary»; «ST_Contains is the converse of ST_Within»; ST_Covers, «a more inclusive relationship» — https://postgis.net/docs/ST_Contains.html; ST_Within — https://postgis.net/docs/ST_Within.html; ST_Covers — https://postgis.net/docs/ST_Covers.html (consultado el 25.12.2026).
3. PostGIS Documentation, 5.1 Determining Spatial Relationships: DE-9IM, OGC Simple Features, ST_Relate — https://postgis.net/docs/using_postgis_query.html (consultado el 25.12.2026).
4. PostGIS Documentation, ST_GeometryN, ST_ExteriorRing, ST_PointN — https://postgis.net/docs/ST_GeometryN.html, https://postgis.net/docs/ST_ExteriorRing.html, https://postgis.net/docs/ST_PointN.html (consultado el 25.12.2026).
5. Datos: CNIG, Límites municipales, provinciales y autonómicos, GeoPackage, versión 26/11/2026 — https://centrodedescargas.cnig.es/CentroDescargas/limites-municipales-provinciales-autonomicos. «BDLJE CC-BY 4.0 ign.es».
6. Datos: MITECO, Mapa Forestal de España 1:25 000 (MFE25), Principado de Asturias — https://www.miteco.gob.es/es/cartografia-y-sig/ide/descargas/biodiversidad/mfe_asturias.html. «© Ministerio para la Transición Ecológica y el Reto Demográfico».
7. Datos: NASA FIRMS, VIIRS S-NPP, archivo anual de España de 2025 — https://firms.modaps.eosdis.nasa.gov/data/country/viirs-snpp/2025/viirs-snpp_2025_Spain.csv. El agradecimiento a FIRMS, como en la lección sobre los puntos.
