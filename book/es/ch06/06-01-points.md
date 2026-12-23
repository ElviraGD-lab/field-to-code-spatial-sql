---
title: "Lección 6.1. Puntos a partir de coordenadas"
site:
  hide_footer_links: true
---

Hasta ahora, un lugar en nuestra base de datos era solo un nombre: el municipio de Lena, la localidad de CAMPOMANES. El servidor no sabía dónde está eso en la Tierra y no podía responder qué hay cerca y qué hay lejos. Hoy llegan a la base de datos los primeros datos con coordenadas: los puntos donde un satélite ha visto calor. Aprenderemos a convertir dos números, la latitud y la longitud, en un punto que el servidor entiende como un lugar, y veremos por primera vez nuestros datos en un mapa.

## Lo que ya sabemos

**Dónde estamos en el libro.** Empieza la segunda parte del libro: el espacio en la base de datos. La ficha del vano de la línea, a la que lleva todo el libro, está hecha toda de preguntas sobre lugares: cuántas llamadas hubo cerca del vano, qué bosque hay alrededor, si la carretera está lejos, si hubo un incendio en la franja junto a la línea. A estas preguntas no se puede responder con nombres: «cerca» y «dentro» son cosas de coordenadas. Por eso, primero necesitamos que el servidor sepa guardar un lugar. El lugar más sencillo es un punto. Empezamos por él: con puntos se construyen después las líneas (nuestra línea eléctrica) y los polígonos (los municipios, las zonas de bosque).

**Lo que ya tenemos.** La base de datos `pajares` con la extensión PostGIS: la instalamos cuando creamos la base de datos, y entonces vimos también la tabla de sistemas de referencia de coordenadas `spatial_ref_sys`. Sabemos cargar un archivo ajeno con la orden `COPY` en una tabla en bruto, donde todo es texto, y después hacer con ella una tabla limpia con los tipos correctos. Sabemos crear una tabla a partir de la respuesta de una nota (`CREATE TABLE … AS`), añadir una columna (`ALTER TABLE`) y rellenarla (`UPDATE`).

**Lo que aún no podemos hacer.** Decirle al servidor que dos números son un solo lugar en la Tierra. Sin eso, no responderá a ninguna pregunta de «dónde».

**Lo que haremos hoy y para qué.** Cargaremos los focos de calor que el satélite vio sobre España en 2025. Veremos qué es una geometría, cómo se hace un punto con la latitud y la longitud sin cambiarlas de sitio, qué es un sistema de referencia de coordenadas (SRID) y cómo se lee un punto a simple vista (WKT). Al final haremos una columna en la que solo hay puntos y los veremos en un mapa.

Las notas las ejecutamos en DBeaver, en una hoja nueva de la base de datos `pajares`: en **Connections** seleccionamos **pajares** y después **SQL ▾ → New SQL script**. Una nota es un bloque gris y una pulsación de `⌘↩` con el cursor dentro de ella. Entre una nota y otra dejamos una línea en blanco, y dentro de una nota no dejamos líneas en blanco. La lección crea en la base de datos dos tablas nuevas: la tabla en bruto `firms_raw` y la tabla limpia `firms_2025`, con una columna de puntos. No cambia las tablas de las lecciones anteriores.

## Preparamos los datos

Nuestros puntos vienen del sistema **FIRMS** de la NASA (Fire Information for Resource Management System, «sistema de información sobre incendios»). Reúne los focos de calor que ven los satélites y los reparte gratis. Tomamos el archivo anual de España de 2025 del instrumento VIIRS del satélite Suomi NPP.

1. Abrimos en el navegador la dirección https://firms.modaps.eosdis.nasa.gov/data/country/viirs-snpp/2025/viirs-snpp_2025_Spain.csv y el navegador no mostrará una página, sino que descargará directamente el archivo `viirs-snpp_2025_Spain.csv` en la carpeta **Downloads**. Ocupa unos 2,4 megabytes.
2. En Finder movemos el archivo a la carpeta de datos del libro, `~/projects/spatial-sql-lessons/data/`. No le cambiamos el nombre: en el resto del libro, este archivo se llama solo `viirs-snpp_2025_Spain.csv`. El nombre lo dice todo: el instrumento (VIIRS), el satélite (S-NPP), el año y el país.
3. Obtenemos la ruta completa del archivo, como ya hicimos con el archivo de población: seleccionamos el archivo en Finder, pulsamos el botón derecho del ratón y mantenemos pulsada `⌥` (Option). En el menú aparecerá **Copy "viirs-snpp_2025_Spain.csv" as Pathname**. La ruta pasará al portapapeles; nos hará falta en el apartado 1.

El archivo es una tabla CSV: las columnas están separadas por comas, y en la primera fila están los nombres de las columnas. Si lo abrimos en cualquier editor de texto, las primeras filas son así:

```text
latitude,longitude,bright_ti4,scan,track,acq_date,acq_time,satellite,instrument,confidence,version,bright_ti5,frp,daynight,type
43.52404,-5.72818,300.72,0.41,0.61,2025-01-01,0127,N,VIIRS,n,2,276.45,3.89,N,2
43.52613,-5.73577,347.92,0.41,0.61,2025-01-01,0127,N,VIIRS,n,2,280.28,11.24,N,2
```

## 1. ¿Qué hay escrito en una fila del archivo?

Primero ponemos el archivo en la base de datos tal cual, sin suposiciones: una tabla en bruto con todas las columnas de texto. Los nombres de las columnas los tomamos de la primera fila del archivo.

```sql
CREATE TABLE firms_raw (
    latitude    text,
    longitude   text,
    bright_ti4  text,
    scan        text,
    track       text,
    acq_date    text,
    acq_time    text,
    satellite   text,
    instrument  text,
    confidence  text,
    version     text,
    bright_ti5  text,
    frp         text,
    daynight    text,
    type        text
);
```

`Updated Rows 0`: la tabla está creada y todavía no tiene filas.

Ahora le pedimos al servidor que lea el archivo. En lugar de `<name>` pegamos entera la ruta del portapapeles, entre comillas simples.

```sql
COPY firms_raw
FROM '/Users/<name>/projects/spatial-sql-lessons/data/viirs-snpp_2025_Spain.csv'
WITH (FORMAT csv, HEADER true);
```

- `FORMAT csv`: «es un archivo CSV». El separador de un CSV es, por defecto, la coma, como en el nuestro, así que no hace falta escribir `DELIMITER`.
- `HEADER true`: «la primera fila son los nombres de las columnas, no son datos».

`Updated Rows 30751`. Lo comparamos con las filas de la tabla:

```sql
SELECT count(*)
FROM firms_raw;
```

`30751`. Miramos las primeras filas:

```sql
SELECT *
FROM firms_raw
LIMIT 3;
```

Tres filas, las mismas que en el archivo: latitud `43.52404`, longitud `-5.72818`, fecha `2025-01-01`, hora `0127`, y así sucesivamente.

¿Qué significa una fila? El satélite pasa sobre España y mira la Tierra en cuadraditos, **píxeles**, de unos 375 por 375 metros. Si en algún píxel hace mucho más calor que alrededor, el instrumento lo marca como foco. Una fila del archivo es uno de esos píxeles en una pasada. Veamos las columnas que nos harán falta [3]:

| columna | qué significa |
|---|---|
| `latitude`, `longitude` | latitud y longitud del **centro del píxel**, no del lugar exacto del fuego |
| `acq_date` | fecha de la pasada |
| `acq_time` | hora de la pasada en tiempo universal (UTC): `0127` son las 01:27 |
| `confidence` | cuánta seguridad tiene el instrumento: `l`, baja; `n`, normal; `h`, alta |
| `frp` | potencia radiada por el fuego en el píxel, en megavatios |
| `daynight` | `D`, de día; `N`, de noche |
| `type` | qué es, según el servicio: `0`, probablemente arde vegetación; `2`, otra fuente de calor fija en tierra; `3`, sobre el agua [4] |

La última columna es importante. No todo punto es un incendio forestal. Lo contamos:

```sql
SELECT type, count(*)
FROM firms_raw
GROUP BY type
ORDER BY type;
```

`0`, 27 444; `2`, 3292; `3`, 15. Más o menos uno de cada diez puntos no es vegetación, sino una fuente de calor fija: así ve el instrumento los lugares que están calientes todo el tiempo, por ejemplo los grandes hornos industriales. Lo recordaremos: cuando contemos los incendios junto a la línea, habrá que separar esos puntos.

**Regla.** Una fila del archivo FIRMS es un píxel de unos 375 metros en el que el satélite vio calor en una pasada. Las coordenadas son el centro del píxel, no el lugar del fuego. Y no toda fila es un incendio: lo dice la columna `type`.

## 2. ¿Dos números ya son un lugar?

Cada fila tiene una latitud y una longitud. Parece que basta con eso.

**La primera idea:** el lugar ya lo tenemos. Convertimos las columnas en números, y el servidor podrá trabajar con las coordenadas.

Pensemos en lo que preguntaremos en el proyecto: qué focos están *dentro* del municipio de Lena, cuáles están *a menos de 500 metros* de la línea, *cuántos metros* hay del foco al apoyo. Para el servidor, `43.52404` y `-5.72818` son dos números sueltos, como la edad y la estatura de un alumno. Sabe sumarlos y compararlos, pero no sabe que juntos significan un solo lugar en la esfera de la Tierra. No sabe que `-5.7` son grados y no metros. Para dos números no tiene las palabras «dentro» y «cerca».

Hace falta un tipo de datos en el que un solo valor sea un lugar entero. En PostGIS se llama **geometry** («geometría»).

**En pocas palabras:** una geometría es un solo valor que describe una figura en el espacio: un punto, una línea o un polígono.

Comparémoslo con la dirección de un sobre. La calle, el número y la ciudad escritos en tres papelitos distintos todavía no son una dirección: el cartero no entenderá que van juntos. La dirección es todo junto en un mismo sobre. Una geometría es ese sobre para las coordenadas.

El tipo `geometry` y las funciones para trabajar con él aparecieron en la base de datos cuando instalamos la extensión PostGIS. Los nombres de estas funciones empiezan por `ST_` (*spatial type*, «tipo espacial»).

**Regla.** Dos columnas con números todavía no son un lugar. Un lugar, en la base de datos, es un valor de tipo `geometry`.

## 3. ¿Cómo se hace un punto con dos números?

Un punto con dos números lo hace la función `ST_MakePoint`. Tomamos la primera fila del archivo: latitud 43.52404, longitud -5.72818.

**La primera idea:** siempre decimos «latitud y longitud», así que lo escribiremos así: primero la latitud.

```sql
SELECT ST_AsText(ST_MakePoint(43.52404, -5.72818));
```

`ST_AsText` muestra la geometría como un texto que entiende una persona. La respuesta:

```text
POINT(43.52404 -5.72818)
```

Es la escritura **WKT** (*well-known text*, «texto bien conocido»): la palabra `POINT` y, entre paréntesis, dos números separados por un espacio: `x` e `y`.

**En pocas palabras:** WKT es la escritura de una geometría como texto: el tipo de figura y sus coordenadas, por ejemplo `POINT(x y)`.

Recordemos la gráfica del colegio. `x` es el eje horizontal, a derecha e izquierda. `y` es el vertical, arriba y abajo. En el mapa del mundo, derecha e izquierda son el este y el oeste, es decir, la **longitud**. Arriba y abajo son el norte y el sur, es decir, la **latitud**. Así que `x` es la longitud, e `y`, la latitud. Así lo dice directamente la documentación de PostGIS [1].

Y nosotros hemos puesto la latitud en el lugar de `x`. El servidor ha construido sin rechistar un punto a 43,5 grados de longitud este y 5,7 grados de latitud sur. Eso no es Asturias, sino el océano Índico, al este de la costa de África. El servidor no ha dado ningún error: para él es un punto normal. La primera idea era equivocada, y es uno de los errores más frecuentes al trabajar con mapas.

Lo correcto es poner primero la longitud:

```sql
SELECT ST_AsText(ST_MakePoint(-5.72818, 43.52404));
```

La respuesta:

```text
POINT(-5.72818 43.52404)
```

El signo menos en la longitud significa «al oeste de Greenwich»: Asturias está al oeste del meridiano cero.

**Regla.** En `ST_MakePoint`, primero va `x`, la longitud, y después `y`, la latitud. Decimos «latitud y longitud», pero escribimos al revés.

## 4. ¿Sabe el servidor que son grados en la Tierra?

Ya tenemos el punto. Pero los números solos no bastan: `-5.72818` pueden ser grados, metros o cuadritos de un cuaderno. Le preguntamos al servidor en qué sistema de referencia de coordenadas está nuestro punto. Lo dice la función `ST_SRID`:

```sql
SELECT ST_SRID(ST_MakePoint(-5.72818, 43.52404));
```

`0`. Cero significa «desconocido». El servidor no sabe a qué Tierra ni a qué unidades corresponden estos números.

El número de un sistema de referencia de coordenadas se llama **SRID** (*spatial reference identifier*, «número del sistema de referencia»). Ya hemos visto un número así: 25830, metros en el huso 30 para España. Las coordenadas de FIRMS son grados de latitud y longitud en el sistema **WGS 84** [3]. Es el mismo sistema con el que trabaja el GPS. Su número es el 4326. Lo buscamos en la tabla de sistemas de referencia de coordenadas:

```sql
SELECT srid, auth_name, auth_srid, srtext
FROM spatial_ref_sys
WHERE srid = 4326;
```

Una fila: `4326`, `EPSG`, `4326`, y la descripción `srtext` empieza por `GEOGCS["WGS 84"`. `GEOGCS` significa «sistema de coordenadas geográficas»: grados sobre el elipsoide de la Tierra. `EPSG` es la organización que lleva la lista común de estos sistemas; por sus números los conocen todos los programas.

**En pocas palabras:** el SRID es el número del sistema de referencia de coordenadas; dice en qué Tierra y en qué unidades están escritas las coordenadas del punto.

Es como las unidades en un problema de física. Un resultado de «15» sin unidades no significa nada: ¿15 metros, 15 kilómetros o 15 segundos? El SRID son las unidades y el origen de las coordenadas.

Le decimos al servidor que nuestro punto está en el sistema 4326. Eso lo hace `ST_SetSRID`:

```sql
SELECT ST_AsEWKT(ST_SetSRID(ST_MakePoint(-5.72818, 43.52404), 4326));
```

`ST_AsEWKT` es el mismo texto WKT, pero junto con el SRID (la E es de *extended*, «ampliado»):

```text
SRID=4326;POINT(-5.72818 43.52404)
```

Ahora el punto lo tiene todo: las coordenadas y el sistema en el que hay que leerlas.

`ST_SetSRID` no recalcula las coordenadas. Solo escribe en el punto el número del sistema. Si ponemos un número equivocado, el servidor nos creerá y calculará mal. Por eso el SRID siempre lo tomamos de la descripción de los datos, no lo adivinamos.

**Regla.** Un punto sin SRID son números sin unidades. El número del sistema lo ponemos con `ST_SetSRID` en el mismo momento en que hacemos el punto, y lo tomamos de la descripción de los datos: para la latitud y la longitud del GPS y de los satélites es el 4326.

## 5. ¿Cómo se guardan los puntos en una tabla?

Ahora hacemos la tabla limpia. Primero, las columnas normales con los tipos correctos, como hicimos con la población:

```sql
CREATE TABLE firms_2025 AS
SELECT acq_date::date AS acq_date,
       acq_time,
       latitude::double precision AS latitude,
       longitude::double precision AS longitude,
       confidence,
       frp::numeric AS frp,
       type::integer AS type
FROM firms_raw;
```

- `::date`, `::numeric`, `::integer`: «lee este texto como una fecha, un número, un número entero».
- `double precision`: un número de coma flotante. Así acepta PostGIS las coordenadas.

`Updated Rows 30751`.

Ahora añadimos una columna para los puntos:

```sql
ALTER TABLE firms_2025
ADD COLUMN geom geometry(Point, 4326);
```

- `geom` es el nombre de la columna. Así se llama la columna de geometría en muchas bases de datos, y así la llamaremos en todo el libro.
- `geometry(Point, 4326)`: no una geometría cualquiera, sino **solo puntos** y **solo en el sistema 4326**. Es una regla de la columna, como `NOT NULL` o `CHECK`: el servidor no dejará entrar en la columna una línea ni un punto en otro sistema.

`Updated Rows 0`: la columna ha aparecido, pero de momento está vacía. La rellenamos con puntos hechos con la latitud y la longitud de cada fila:

```sql
UPDATE firms_2025
SET geom = ST_SetSRID(ST_MakePoint(longitude, latitude), 4326);
```

La longitud primero, la latitud después, el sistema 4326. `Updated Rows 30751`.

Comprobamos que cada fila tiene su punto y que todos son del mismo sistema:

```sql
SELECT count(*), count(geom), min(ST_SRID(geom)), max(ST_SRID(geom))
FROM firms_2025;
```

`30751`, `30751`, `4326`, `4326`: no hay puntos vacíos, y todos tienen el sistema 4326.

Y leemos los puntos al revés. `ST_X` devuelve la `x` del punto, y `ST_Y`, la `y`:

```sql
SELECT ST_AsText(geom), ST_X(geom), ST_Y(geom), longitude, latitude
FROM firms_2025
WHERE acq_date = '2025-01-01'
  AND acq_time = '0127'
ORDER BY frp
LIMIT 3;
```

En cada fila, `ST_X` es igual a la longitud, y `ST_Y`, a la latitud. Por ejemplo, la primera fila: `POINT(-5.73265 43.52991)`, `-5.73265`, `43.52991`, `-5.73265`, `43.52991`. Los puntos están bien hechos.

Comprobamos la regla de la columna. Intentamos meter en ella una línea, una geometría hecha con dos puntos (`ST_MakeLine`):

```sql
INSERT INTO firms_2025 (acq_date, geom)
VALUES ('2025-01-01',
        ST_SetSRID(ST_MakeLine(ST_MakePoint(-5.7, 43.5), ST_MakePoint(-5.6, 43.4)), 4326));
```

El servidor responde:

```text
SQL Error [22023]: ERROR: Geometry type (LineString) does not match column type (Point)
```

«El tipo de geometría, una línea, no coincide con el tipo de la columna, un punto». La fila no se ha añadido: la columna nos protege de la confusión.

**Regla.** Los puntos los guardamos en una columna `geometry(Point, 4326)`: en ella solo hay puntos y solo en un sistema de referencia de coordenadas. En cuanto hacemos la columna, comprobamos que cada fila tiene su punto y que `ST_X` y `ST_Y` coinciden con la longitud y la latitud.

## 6. ¿Dónde están estos puntos en el mapa?

Los números están comprobados. Pero la comprobación principal de un lugar se hace a simple vista, en el mapa. Tomamos los puntos del primer día del año:

```sql
SELECT acq_date, acq_time, type, confidence, frp, geom
FROM firms_2025
WHERE acq_date = '2025-01-01'
ORDER BY acq_time;
```

14 filas. Las cinco primeras tienen la hora `0127`, el tipo `2` y coordenadas casi iguales: unos 43,52 grados de latitud y -5,73 grados de longitud.

DBeaver sabe mostrar la geometría en un mapa [5]. La respuesta de una nota, DBeaver la muestra en una de varias vistas: **Grid**, una tabla, y **Text**, texto simple. Cuando en la respuesta hay una columna de geometría, aparece una tercera vista, **Spatial**: un mapa. La vista se cambia con las pestañas verticales **Grid**, **Text** y **Spatial**, en el borde izquierdo del panel de la respuesta. Pulsamos **Spatial**: en lugar de la tabla aparece un mapa, y en él, nuestros puntos. Debajo del mapa está la lista de mapas base, los mapas de fondo sobre los que DBeaver pone los puntos; nosotros tenemos **OpenStreetMap**. Al lado está escrito el sistema de referencia de coordenadas del mapa: **EPSG:4326**, el mismo que el de nuestros puntos. Para volver a la tabla, la pestaña **Grid**.

![Fig. 1. Pestaña Spatial (1), puntos del primer día en Gijón (2), lista de mapas base (3). Mapa base © OpenStreetMap contributors.](../../images/ch06/06-01-01-spatial.png)

En el mapa se ve que ocho puntos del primer día están casi en el mismo sitio: en Gijón, cerca de la costa. El satélite vio ese lugar dos veces durante la noche, a las 01:27 y a las 03:08. En el mapa base, ese lugar tiene el rótulo «Acería de Veriña – ArcelorMittal»: es una acería, no un bosque. Ahí está el tipo `2`, la fuente de calor fija: los hornos de la fábrica están calientes todo el tiempo, y por eso el satélite marca ese lugar una y otra vez. Los otros seis puntos están en el centro y en el sur de España; para verlos, alejamos el mapa con el botón **−**.

Y ahora veamos en el mapa el error del apartado 3, el punto con la latitud y la longitud cambiadas de sitio:

```sql
SELECT ST_SetSRID(ST_MakePoint(43.52404, -5.72818), 4326) AS wrong_point;
```

En el mapa, el punto aparecerá en el océano Índico, lejos de España. El mapa muestra enseguida lo que los números esconden.

**Regla.** En cuanto hacemos los puntos, los miramos en el mapa. Un punto en el océano o en otro continente casi siempre significa que la latitud y la longitud están cambiadas de sitio.

## Con cualquier otro dato

Cada vez que en los datos hay coordenadas, nos preguntamos:

1. **¿En qué columnas están las coordenadas y qué significan?** Leemos la descripción de los datos: el centro de un píxel, el lugar de un instrumento, una dirección. De eso depende lo preciso que es el punto.
2. **¿Qué sistema de referencia de coordenadas es?** Lo tomamos de la descripción de los datos, no lo adivinamos. Los grados de latitud y longitud del GPS y de los satélites son el 4326.
3. **¿Qué es `x` y qué es `y`?** `x` es la longitud, e `y`, la latitud: `ST_SetSRID(ST_MakePoint(longitude, latitude), 4326)`.
4. **¿Dónde se guarda?** En una columna `geometry(Point, SRID)`, para que no entre nada ajeno.
5. **¿Cómo se comprueba?** El número de puntos, `ST_SRID`, `ST_X` y `ST_Y` frente a las columnas de origen, y el mapa.

## Guardamos la hoja

`⌘S` → botón derecho en la pestaña → **Rename File** → `06_01_points.sql`.

## Trucos de programador

Desde la versión 3.2 de PostGIS, un punto con su sistema de referencia de coordenadas se puede hacer con una sola función: `ST_Point(x, y, srid)` [2]. Es lo mismo que `ST_SetSRID(ST_MakePoint(x, y), srid)`, pero más corto:

```sql
SELECT ST_AsEWKT(ST_Point(-5.72818, 43.52404, 4326));
```

`SRID=4326;POINT(-5.72818 43.52404)`: el mismo punto. Nosotros tenemos PostGIS 3.6, así que esta forma funciona. En las bases de datos antiguas, con PostGIS anterior a la 3.2, queda `ST_SetSRID(ST_MakePoint(…))`, por eso conviene conocer las dos. El orden es el mismo: primero la longitud.

## Dato curioso

El instrumento VIIRS del satélite Suomi NPP vio incendios por primera vez el 19 de enero de 2012: ese día lo pusieron en funcionamiento [6]. Nuestra tabla de llamadas al 112 empieza en el verano de ese mismo 2012. Así que para cada año de nuestra tabla de llamadas hay también focos de este satélite: dos registros independientes de lo que pasaba en Asturias, el de las personas que llamaban y el que se hizo desde la órbita.

## Errores posibles

**`function st_makepoint(text, text) does not exist`, código `42883`.** A `ST_MakePoint` se le han pasado columnas de la tabla en bruto, y allí todo es texto. Primero convertimos el texto en número: `latitude::double precision`.

**Un punto en el océano o en la otra punta del mundo.** La latitud y la longitud están cambiadas de sitio. En `ST_MakePoint`, primero va la longitud.

**`ST_SRID` devuelve `0`.** El punto se ha hecho sin `ST_SetSRID`. El servidor no conoce su sistema de referencia de coordenadas.

**`Geometry type (LineString) does not match column type (Point)`, código `22023`.** Se intenta meter otra figura en una columna de puntos. Comprobamos que lo que metemos es de verdad un punto.

**`Geometry SRID (25830) does not match column SRID (4326)`.** El punto está en un sistema de referencia de coordenadas distinto del de la columna. El número del sistema tiene que coincidir con el del tipo de la columna.

**`could not open file … for reading: No such file or directory`.** La ruta de `COPY` está mal. La ruta la tomamos de Finder con **Copy … as Pathname**, entera, entre comillas simples.

## Lo que hemos entendido

Un lugar en la base de datos no son dos números, sino un solo valor de tipo `geometry`.

- Una fila de FIRMS es un píxel de unos 375 metros en el que el satélite vio calor; las coordenadas son el centro del píxel, y la columna `type` dice si es un incendio o una fuente de calor fija.
- Un punto lo hace `ST_MakePoint(x, y)`: `x` es la longitud, e `y`, la latitud. Si las cambiamos de sitio, el punto se irá al océano sin ningún error.
- El SRID es el número del sistema de referencia de coordenadas. Sin él, un punto son números sin unidades. Lo ponemos con `ST_SetSRID` y lo tomamos de la descripción de los datos: la latitud y la longitud del GPS y de los satélites son el 4326 (WGS 84).
- WKT es el texto de la geometría, legible para una persona: `POINT(-5.72818 43.52404)`. Lo muestran `ST_AsText` y, junto con el SRID, `ST_AsEWKT`.
- Los puntos los guardamos en una columna `geometry(Point, 4326)` y los comprobamos: el número de puntos, el SRID, `ST_X` y `ST_Y`, y el mapa.

Más adelante traeremos a la base de datos los límites de los municipios y otras capas del mapa, y podremos preguntar cuántos focos hubo dentro de Lena y qué hay cerca de la línea.

## Tres preguntas

**1. ¿Por qué en `ST_MakePoint` la longitud va primero?**

:::{dropdown} Respuesta

`ST_MakePoint(x, y)` recibe primero `x` y después `y`. En el mapa, `x` es la dirección este-oeste, es decir, la longitud, e `y` es la dirección norte-sur, es decir, la latitud.
:::

**2. ¿Qué cambia si hacemos un punto sin `ST_SetSRID`?**

:::{dropdown} Respuesta

El punto tendrá el SRID 0, «desconocido». Las coordenadas serán las mismas, pero el servidor no sabrá que son grados de latitud y longitud en la Tierra, y no podrá calcular bien las distancias ni compararlo con puntos de otros sistemas.
:::

**3. ¿Por qué es mejor una columna `geometry(Point, 4326)` que una columna `geometry` sin más?**

:::{dropdown} Respuesta

Tiene dos reglas: solo puntos y solo el sistema 4326. El servidor no dejará entrar una línea ni un punto en otro sistema de referencia de coordenadas, y en una misma columna no acabarán cosas que no se pueden comparar.
:::

## Calentamiento

Los cinco primeros ejercicios recorren los pasos de la lección con la misma tabla `firms_2025`.

**4. ¿Cuántos puntos hay en los que el instrumento tiene una seguridad alta (`confidence = 'h'`)?**

:::{dropdown} Respuesta

```sql
SELECT count(*)
FROM firms_2025
WHERE confidence = 'h';
```

`3020`.
:::

**5. ¿Dónde y cuándo vio el satélite el foco más potente del año? Mostrar el punto como texto WKT.**

:::{dropdown} Respuesta

```sql
SELECT acq_date, acq_time, frp, ST_AsText(geom)
FROM firms_2025
ORDER BY frp DESC NULLS LAST
LIMIT 1;
```

`2025-08-18`, `0316`, `1147.04`, `POINT(-4.85648 43.11369)`: de noche, el 18 de agosto, con una potencia de 1147 megavatios.
:::

**6. Comprobar este punto: ¿coinciden `ST_X` y `ST_Y` con la longitud y la latitud, y qué SRID tiene?**

:::{dropdown} Respuesta

```sql
SELECT ST_X(geom), ST_Y(geom), longitude, latitude, ST_SRID(geom)
FROM firms_2025
WHERE acq_date = '2025-08-18'
  AND acq_time = '0316'
  AND frp = 1147.04;
```

`-4.85648`, `43.11369`, `-4.85648`, `43.11369`, `4326`: todo coincide.
:::

**7. ¿Qué mostrará `ST_AsEWKT` si en este punto cambiamos de sitio la latitud y la longitud?**

:::{dropdown} Respuesta

```sql
SELECT ST_AsEWKT(ST_SetSRID(ST_MakePoint(latitude, longitude), 4326))
FROM firms_2025
WHERE acq_date = '2025-08-18'
  AND acq_time = '0316'
  AND frp = 1147.04;
```

`SRID=4326;POINT(43.11369 -4.85648)`: 43 grados de longitud este, el océano Índico. El servidor no protesta: solo pueden comprobarlo el mapa o nosotros mismos.
:::

**8. ¿Cuántos puntos hay en cada mes de 2025?**

:::{dropdown} Respuesta

```sql
SELECT extract(month FROM acq_date)::int AS month, count(*)
FROM firms_2025
GROUP BY month
ORDER BY month;
```

12 filas. El mes con más puntos es agosto: `21161`. Es más de dos tercios de todo el año.
:::

Los tres últimos ejercicios son sobre lo que ya hemos visto.

**9. ¿Qué día de 2025 vio el satélite más focos?**

:::{dropdown} Respuesta

```sql
SELECT acq_date, count(*) AS points
FROM firms_2025
GROUP BY acq_date
ORDER BY points DESC
LIMIT 1;
```

`2025-08-17`, `3520` puntos.
:::

**10. ¿Qué parte de todos los puntos del año aportó agosto? Calcularlo con una función de ventana.**

:::{dropdown} Respuesta

La ventana la calculamos en un paso, y agosto lo seleccionamos en el siguiente: `WHERE` se ejecuta antes que la ventana, y si seleccionamos agosto directamente, la ventana solo lo verá a él.

```sql
WITH months AS (
    SELECT extract(month FROM acq_date)::int AS month, count(*) AS points
    FROM firms_2025
    GROUP BY month
),
shares AS (
    SELECT month, points,
           round(points * 100.0 / sum(points) OVER (), 1) AS share
    FROM months
)
SELECT month, points, share
FROM shares
WHERE month = 8;
```

`8`, `21161`, `68.8`: agosto aportó el 68,8 % de todos los puntos del año.
:::

**11. ¿Cómo busca el servidor los puntos de un día, el 1 de enero? Mirar el plan, poner un índice por fecha y volver a mirarlo.**

:::{dropdown} Respuesta

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM firms_2025
WHERE acq_date = '2025-01-01';
```

`Seq Scan on firms_2025`, 14 filas encontradas, `Rows Removed by Filter: 30737`: no hay índice, y el servidor recorre toda la tabla.

```sql
CREATE INDEX firms_2025_acq_date_idx
ON firms_2025 (acq_date);
```

`Updated Rows 0`.

```sql
EXPLAIN (ANALYZE)
SELECT *
FROM firms_2025
WHERE acq_date = '2025-01-01';
```

Ahora en el plan aparece `Bitmap Index Scan on firms_2025_acq_date_idx`, con las mismas 14 filas y ninguna descartada.
:::

## Fuentes

1. PostGIS Documentation, ST_MakePoint — https://postgis.net/docs/ST_MakePoint.html (consultado el 23.12.2026).
2. PostGIS Documentation, ST_Point — https://postgis.net/docs/ST_Point.html (consultado el 23.12.2026).
3. NASA LANCE, VIIRS (S-NPP) I Band 375 m Active Fire Product, VNP14IMGTDL_NRT: descripción de las columnas — https://modaps.modaps.eosdis.nasa.gov/services/about/products/viirs-land-c2-nrt/vnp14imgtdl_nrt.html; NASA Earthdata, Active Fire Data Attributes for MODIS and VIIRS — https://www.earthdata.nasa.gov/data/tools/firms/active-fire-data-attributes-modis-viirs; LANCE FIRMS, Active Fire Text Files Readme: «If adding data to a GIS, please use the WGS84 coordinate system» — https://nrt3.modaps.eosdis.nasa.gov/archive/FIRMS/README.pdf (consultado el 23.12.2026).
4. NASA LANCE, VIIRS (NOAA-21) 375 m Active Fire, VJ214IMGTDL_NRT: valores de la columna Type — https://www.earthdata.nasa.gov/learn/find-data/near-real-time/firms/vj214imgtdlnrt (consultado el 23.12.2026).
5. DBeaver Documentation, Working with Spatial/GIS data — https://dbeaver.com/docs/dbeaver/Working-with-Spatial-GIS-data/ (consultado el 23.12.2026).
6. W. Schroeder, L. Giglio, VIIRS Collection 2 Active Fire 375 m Product User's Guide, version 1.2, junio de 2025 — https://www.earthdata.nasa.gov/s3fs-public/2025-06/VIIRS_C2_AF-375m_User_Guide_1.2.pdf (consultado el 23.12.2026).
7. Datos: NASA FIRMS, VIIRS S-NPP, archivo anual de España de 2025 — https://firms.modaps.eosdis.nasa.gov/data/country/viirs-snpp/2025/viirs-snpp_2025_Spain.csv (descargado el 23.12.2026; 30 751 filas). «We acknowledge the use of data and/or imagery from NASA's Fire Information for Resource Management System (FIRMS) (https://earthdata.nasa.gov/firms), part of NASA's Land, Atmosphere Near real-time Capability for Earth observations (LANCE) (https://earthdata.nasa.gov/lance) and NASA's Earth Science Data and Information System (ESDIS).»
