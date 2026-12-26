---
title: "Lección 6.2. Las capas llegan a la base de datos"
---

Un punto pudimos hacerlo nosotros mismos: dos números, la latitud y la longitud, y una función. Pero el límite de un municipio no son dos números, sino más de mil puntos unidos en orden, y el mapa forestal de Asturias son decenas de miles de figuras así. Nadie las escribe a mano: llegan ya hechas, en archivos de formatos para mapas. Hoy aprenderemos a pasar esos archivos a la base de datos con el programa `ogr2ogr`, a comprobar el sistema de referencia de coordenadas de cada capa y abriremos por primera vez nuestra base de datos en QGIS.

## Lo que ya sabemos

**Dónde estamos en el libro.** Estamos en la segunda parte del libro: el espacio en la base de datos. La ficha del vano de la línea, a la que lleva todo el libro, pregunta por lugares: en qué municipio está el vano, qué bosque hay alrededor, si hubo un incendio cerca. Los puntos de los incendios ya los tenemos. Para responder «en qué municipio» y «qué bosque», el servidor necesita polígonos: los límites de los municipios y las teselas de bosque. Hoy llegan a la base de datos.

**Lo que ya tenemos.** La base de datos `pajares` con la extensión PostGIS. La tabla `firms_2025`: 30 751 puntos donde el satélite vio calor en 2025, en la columna `geom` de tipo `geometry(Point, 4326)`. Sabemos que una geometría es un solo valor que describe una figura: un punto, una línea o un polígono. Sabemos que el SRID es el número del sistema de referencia de coordenadas, y que sin él las coordenadas son números sin unidades; que el 4326 son grados de latitud y longitud del GPS y de los satélites, y el 25830, metros en el huso 30 para España. Sabemos leer una geometría como texto (`ST_AsText`) y preguntar por su sistema (`ST_SRID`). Además, recordamos que para conectarse con el servidor hacen falta cuatro cosas: el ordenador (Host), la puerta (Port), la base de datos (Database) y el nombre (Username).

**Lo que aún no podemos hacer.** Meter en la base de datos una capa de un mapa ya hecha. Con la orden `COPY` cargábamos tablas CSV, pero el límite de un municipio no está en un archivo así: lo guardan formatos especiales para mapas, GeoPackage y shapefile. `COPY` no los entiende. Y cada uno de esos archivos tiene su propio sistema de referencia de coordenadas, no necesariamente el 4326.

**Lo que haremos hoy y para qué.** Conoceremos el programa `ogr2ogr`, que pasa capas de mapas de un archivo a la base de datos. Pasaremos dos capas: los límites de los municipios de España del Instituto Geográfico Nacional (un archivo GeoPackage) y el mapa forestal de Asturias del ministerio (un shapefile). De cada capa leeremos el sistema de referencia de coordenadas antes de cargarla, y después de cargarla comprobaremos que el servidor ha guardado el mismo. Nos encontraremos con dos trampas reales de la carga. Al final conectaremos QGIS con la base de datos y veremos las dos capas en un mismo mapa. Sin estas dos capas no podremos seguir: las preguntas «qué hay dentro del municipio» y «qué bosque hay junto a la línea» se les hacen precisamente a ellas.

Hoy tenemos dos ventanas de trabajo. Las órdenes `ogr2ogr` y `ogrinfo` las ejecutamos en **Terminal**, que abriremos en el apartado 1. Las notas SQL las ejecutamos, como siempre, en DBeaver, en una hoja nueva de la base de datos `pajares`: en **Connections** seleccionamos **pajares** y después **SQL ▾ → New SQL script**. Una nota es un bloque gris `sql` y una pulsación de `⌘↩` con el cursor dentro de ella; entre una nota y otra dejamos una línea en blanco. Una orden de Terminal es un bloque gris `bash`: copiamos el bloque entero y pulsamos `↩` (Return). La lección crea en la base de datos dos tablas nuevas, `municipalities_ign` y `forest_mfe25`. No cambia las tablas de las lecciones anteriores.

## Preparamos los datos

**Los límites de los municipios.** Los mantiene el Instituto Geográfico Nacional (IGN), y los distribuye su centro de descargas, el CNIG. El conjunto se llama «Límites municipales, provinciales y autonómicos»: los límites de los municipios, las provincias y las comunidades autónomas inscritos en el registro del Estado [12].

1. Abrimos en el navegador la página https://centrodedescargas.cnig.es/CentroDescargas/limites-municipales-provinciales-autonomicos y bajamos hasta la tabla de archivos.
2. La tabla tiene cinco filas. Nos hace falta la fila **Límites y Unidades Administrativas Actuales** con el formato **GeoPackage**, la fecha 26/11/2026 y el tamaño 243.52 MB. En la columna **Descarga** de esa fila pulsamos el icono de descarga, una flecha hacia abajo.
3. El navegador descarga el archivo `lineas_limite.gpkg`. Finder mostrará que ocupa 255,3 MB: la página cuenta el megabyte como 1024 × 1024 bytes, y Finder, como un millón de bytes. El archivo es el mismo.
4. Movemos el archivo a la carpeta de datos del libro, `~/projects/spatial-sql-lessons/data/`. No le cambiamos el nombre.

En la misma página están escritas las condiciones: los datos se pueden usar libremente con la licencia CC BY 4.0, citando la fuente con las palabras «BDLJE CC-BY 4.0 ign.es», y para una obra propia basada en ellos, «Obra derivada de BDLJE CC-BY 4.0 ign.es» [12].

**El mapa forestal.** El Mapa Forestal de España 1:25 000 (MFE25) lo mantiene el Ministerio para la Transición Ecológica y el Reto Demográfico (MITECO). Es el mapa de los bosques con el que trabaja el Inventario Forestal Nacional: cada tesela de bosque está dibujada como un polígono, y tiene anotadas sus especies de árboles.

1. Abrimos la página https://www.miteco.gob.es/es/cartografia-y-sig/ide/descargas/biodiversidad/mfe_asturias.html.
2. Pulsamos el enlace `mfe_principadodeasturias.zip` (84,8 MB, formato shapefile). Este archivo hay que descargarlo precisamente en el navegador: el servidor del ministerio no se lo entrega a los programas.
3. En la carpeta **Downloads** abrimos el archivo comprimido con un doble clic. Al lado aparecerá la carpeta `mfe_principadodeasturias`.
4. Movemos esa carpeta entera a `~/projects/spatial-sql-lessons/data/`.

Las condiciones de la página: el uso es libre y gratuito si se cita al autor, «© Ministerio para la Transición Ecológica y el Reto Demográfico» [13].

## 1. ¿Dónde vive `ogr2ogr` y cómo lo llamamos?

Las capas de mapas las pasa a la base de datos el programa `ogr2ogr`. Forma parte de **GDAL**, una biblioteca libre que sabe leer y escribir cientos de formatos de datos geográficos [1]. Esta misma biblioteca es la que usa QGIS cuando abre un archivo. `ogr2ogr` tiene un hermano pequeño, `ogrinfo`: no pasa nada, solo cuenta qué hay en un archivo [2]. Los dos programas ya están en nuestro ordenador: llegaron junto con Postgres\.app [7].

Estos programas no tienen ventanas ni botones. Con ellos se habla con texto, en el programa **Terminal**. Terminal es una ventanilla para notas, como una hoja de DBeaver, solo que las notas no van al servidor de la base de datos, sino al propio ordenador: «muestra los archivos», «ejecuta un programa».

Abrimos Terminal: `⌘Space`, escribimos `Terminal` y pulsamos `↩`. Aparecerá una ventana con una sola línea. Al principio están el nombre del ordenador, la carpeta y el signo `%`, y detrás parpadea el cursor. Es el **indicador** (en inglés, *prompt*): el ordenador espera una orden. El signo `%` y todo lo que va delante no lo escribimos; en los bloques del libro no aparecen.

Preguntamos si Terminal conoce el programa `ogr2ogr`:

```bash
which ogr2ogr
```

`which` significa «dónde está el programa con este nombre». La respuesta puede ser una de dos.

**La primera idea:** tenemos instalado Postgres\.app, así que Terminal ya conoce sus programas.

Si Terminal ha respondido con una ruta completa, la primera idea es correcta, y podemos pasar a la comprobación de la versión, más abajo:

```text
/Applications/Postgres.app/Contents/Versions/latest/bin/ogr2ogr
```

Pero en un Mac recién instalado la respuesta suele ser otra:

```text
ogr2ogr not found
```

El programa está en el disco, pero Terminal no lo ve. ¿Por qué? Cuando escribimos el nombre de un programa, Terminal no busca por todo el disco. Solo mira en una lista corta de carpetas que se llama **PATH** («ruta»). La carpeta de Postgres\.app no está en esa lista.

**En pocas palabras:** el PATH es la lista de carpetas en las que Terminal busca un programa por su nombre.

Es como un teléfono en el que se llama por el nombre de la lista de contactos. Una persona puede vivir en la casa de al lado, pero si no está en los contactos, el teléfono no la encontrará por su nombre. Añadimos la carpeta de Postgres\.app a los «contactos» de Terminal. La orden la da la propia documentación de Postgres\.app [7]:

```bash
sudo mkdir -p /etc/paths.d && echo /Applications/Postgres.app/Contents/Versions/latest/bin | sudo tee /etc/paths.d/postgresapp
```

- `sudo`: «ejecutar como administrador». Terminal pedirá `Password:`, que es la contraseña con la que entramos en el Mac. Al escribirla no aparecen los caracteres, ni siquiera asteriscos: es así a propósito. Escribimos la contraseña y pulsamos `↩`.
- `mkdir -p /etc/paths.d`: crear la carpeta del sistema `paths.d`, si todavía no existe. En ella guarda el Mac las líneas adicionales del PATH.
- `echo … | sudo tee /etc/paths.d/postgresapp`: escribir la ruta de la carpeta de programas de Postgres\.app en el archivo `postgresapp` de esa carpeta.

Como respuesta, Terminal repetirá la ruta escrita. Terminal lee la lista PATH cuando se abre, así que lo cerramos (`⌘Q`) y lo volvemos a abrir. Ahora comprobamos la versión:

```bash
ogr2ogr --version
```

La respuesta:

```text
GDAL 3.8.5, released 2024/04/02
```

Terminal ha encontrado el programa por su nombre.

**En Windows y Linux.** En Windows, `ogr2ogr` y `ogrinfo` se instalan junto con QGIS desde el paquete OSGeo4W, y las órdenes se ejecutan en la ventana **OSGeo4W Shell** [11]. En Linux (Ubuntu, Debian), los programas de GDAL están en el paquete `gdal-bin` [11]. Estos caminos los describimos según la documentación; no los hemos probado en nuestro ordenador.

El último paso de la preparación es entrar en la carpeta de datos, para no escribir cada vez la ruta larga del archivo:

```bash
cd ~/projects/spatial-sql-lessons/data
```

`cd` es *change directory*, «cambiar de carpeta». `~` es la carpeta personal del usuario. Terminal no responderá nada, pero ahora en el indicador aparece `data`: estamos en la carpeta de datos. Miramos qué hay en ella:

```bash
ls
```

`ls` es *list*, «mostrar el contenido de la carpeta». Entre los archivos tienen que estar `lineas_limite.gpkg` y la carpeta `mfe_principadodeasturias`. Todas las órdenes de la lección las ejecutamos a partir de ahora desde aquí, desde la carpeta `data`.

**Regla.** Los programas sin ventanas se ejecutan en Terminal por su nombre. Terminal solo los busca en las carpetas de la lista PATH: si un programa sale «not found», su carpeta se añade al PATH, no se busca otro programa.

## 2. ¿Qué hay en un archivo GeoPackage?

Empezamos por los límites de los municipios. Antes de cargar nada, miramos qué hay dentro del archivo.

**La primera idea:** un archivo es una capa de un mapa, igual que un archivo CSV es una tabla.

Se lo preguntamos a `ogrinfo`:

```bash
ogrinfo lineas_limite.gpkg
```

La respuesta:

```text
INFO: Open of `lineas_limite.gpkg'
      using driver `GPKG' successful.
1: ll_autonomicas_histo_inspire_peninbal_etrs89 (Multi Line String)
2: ll_autonomicas_vigentes_inspire_canarias_wgs84 (Multi Line String)
3: ll_autonomicas_vigentes_inspire_peninbal_etrs89 (Multi Line String)
4: ll_municipales_histo_inspire_canarias_wgs84 (Multi Line String)
5: ll_municipales_histo_inspire_peninbal_etrs89 (Multi Line String)
6: ll_municipales_vigentes_inspire_canarias_wgs84 (Multi Line String)
7: ll_municipales_vigentes_inspire_peninbal_etrs89 (Multi Line String)
8: ll_provinciales_histo_inspire_peninbal_etrs89 (Multi Line String)
9: ll_provinciales_vigentes_inspire_peninbal_etrs89 (Multi Line String)
10: recintos_autonomicas_inspire_canarias_wgs84 (Multi Polygon)
11: recintos_autonomicas_inspire_peninbal_etrs89 (Multi Polygon)
12: recintos_municipales_inspire_canarias_wgs84 (Multi Polygon)
13: recintos_municipales_inspire_peninbal_etrs89 (Multi Polygon)
14: recintos_provinciales_inspire_canarias_wgs84 (Multi Polygon)
15: recintos_provinciales_inspire_peninbal_etrs89 (Multi Polygon)
16: Zona neutral Marruecos-Ceuta (Multi Line String)
17: Zona neutral Marruecos-Melilla (Multi Line String)
18: layer_styles (None)
```

La primera línea: el archivo se ha abierto con el «driver» `GPKG`, la parte de GDAL que sabe leer GeoPackage. Después no viene una capa, sino dieciocho líneas. La primera idea era equivocada.

**GeoPackage** es un formato abierto para datos geográficos. Dentro del archivo `.gpkg` hay una pequeña base de datos SQLite: puede tener tantas tablas como se quiera, y cada una con su geometría [6]. No es una hoja de papel, sino toda una carpeta de mapas en un solo archivo.

**En pocas palabras:** un GeoPackage es un solo archivo con una pequeña base de datos de varias capas dentro.

¿Cómo elegimos la capa que necesitamos? Leemos los nombres por partes:

| parte del nombre | qué significa |
|---|---|
| `recintos` | polígonos: los propios territorios (tipo `Multi Polygon`) |
| `ll` | las líneas de los límites, sin relleno (tipo `Multi Line String`) |
| `municipales`, `provinciales`, `autonomicas` | municipios, provincias, comunidades autónomas |
| `vigentes`, `histo` | límites vigentes e históricos |
| `peninbal_etrs89` | la península y las islas Baleares (y con ellas Ceuta y Melilla), sistema ETRS89 |
| `canarias_wgs84` | las islas Canarias, sistema WGS 84 |

Entre paréntesis, detrás del nombre, `ogrinfo` escribe el tipo de geometría de la capa. La última línea, `layer_styles (None)`, es una tabla auxiliar con los estilos de presentación para QGIS: no tiene geometría.

Nos hacen falta los territorios de los municipios de la península, donde están Asturias y León. Es la capa 13: `recintos_municipales_inspire_peninbal_etrs89`.

**Regla.** Un GeoPackage es una caja con muchas capas. Primero miramos la lista de capas (`ogrinfo` con el nombre del archivo) y elegimos la que necesitamos por su nombre; cargamos solo esa.

## 3. ¿En qué sistema de referencia de coordenadas está esta capa?

Ya hemos elegido la capa. Ahora, la pregunta más importante antes de cargarla: en qué sistema de referencia de coordenadas están escritos sus puntos.

**La primera idea:** los límites estarán seguramente en grados de latitud y longitud, así que será el 4326, como los puntos de FIRMS.

Lo comprobamos. Le pedimos a `ogrinfo` un resumen de una sola capa:

```bash
ogrinfo -so -nomd lineas_limite.gpkg recintos_municipales_inspire_peninbal_etrs89
```

- `-so` es *summary only*, «solo el resumen»: no enumerar todas las entidades, sino mostrar lo principal: el número de entidades, la extensión de la capa, el sistema de referencia de coordenadas y las columnas [2].
- `-nomd` es *no metadata*, «sin metadatos». En este archivo, la capa lleva una descripción larga para QGIS; sin esta opción ocuparía toda la pantalla [2].
- Al final van el nombre del archivo y el nombre de la capa.

La respuesta es larga. Mostramos el principio y el final, y cambiamos la parte del medio por puntos suspensivos:

```text
Layer name: recintos_municipales_inspire_peninbal_etrs89
Geometry: Multi Polygon
Feature Count: 8132
Extent: (-9.301516, 35.170445) - (4.327785, 43.792380)
Layer SRS WKT:
GEOGCRS["ETRS89",
    ENSEMBLE["European Terrestrial Reference System 1989 ensemble",
…
        ELLIPSOID["GRS 1980",6378137,298.257222101,
…
    ID["EPSG",4258]]
Data axis to CRS axis mapping: 2,1
FID Column = fid
Geometry Column = geom
INSPIREID: String (24.0)
COUNTRY: String (2.0)
NATLEV: String (128.0)
NATLEVNAME: String (254.0)
NATCODE: String (32.0)
NAMEUNIT: String (128.0)
CODNUT1: String (16.0)
CODNUT2: String (16.0)
CODNUT3: String (16.0)
```

Leemos de arriba abajo:

- `Feature Count: 8132`: la capa tiene 8132 entidades.
- `Extent`: el rectángulo en el que cabe toda la capa: de `-9.3` a `4.3` en `x` y de `35.2` a `43.8` en `y`. Son grados: la longitud va de la costa occidental de Galicia al este de las islas Baleares, y la latitud, de los territorios españoles junto a la costa de África a la costa norte de Galicia.
- `Layer SRS WKT`: la descripción del sistema de referencia de coordenadas en texto WKT. La primera palabra, `GEOGCRS`, significa «sistema geográfico»: grados sobre un elipsoide. El nombre del sistema es `ETRS89`, y en la última línea de la descripción está su número: `ID["EPSG",4258]`.
- `Geometry Column = geom`: la geometría está en el archivo en la columna `geom`. Debajo vienen las columnas normales; son nueve.

El número es el 4258, no el 4326. La primera idea era equivocada: que sean grados no significa que sea el 4326.

¿En qué se diferencian estos dos sistemas? Los dos miden en grados de latitud y longitud. **WGS 84** (4326) es el sistema mundial del GPS. **ETRS89** (4258) es el europeo: está ligado a la parte estable de la placa euroasiática y se mueve con Europa [8]. Desde 2007, ETRS89 es el sistema de referencia oficial de España para la península y las islas Baleares: toda la cartografía oficial del país tiene que estar en él [8]. Por eso el IGN entrega sus límites en ETRS89. La diferencia se ve incluso en la descripción: en la línea `ELLIPSOID` aparece el elipsoide `GRS 1980`, no el elipsoide WGS 84.

Para nuestros límites, la diferencia entre los dos sistemas sobre el terreno es pequeña: el propio CNIG dice que los dos sistemas son compatibles con WGS 84, y que las líneas de los límites tienen una incertidumbre de unos 40 metros [12]. Pero para el servidor, el 4258 y el 4326 son dos números distintos. No comparará sin más entidades con números distintos; lo veremos en el apartado 8. Por eso el número del sistema no lo adivinamos por el aspecto de los números, sino que lo leemos en el archivo.

**En pocas palabras:** el sistema de referencia de coordenadas de una capa está escrito en el propio archivo; `ogrinfo -so` muestra su descripción y, en la última línea, el número EPSG.

Otro detalle de la respuesta: `Data axis to CRS axis mapping: 2,1`. Según las normas del sistema 4258, primero va la latitud, pero en el archivo primero está escrita la `x`, la longitud. Esta línea dice: «en los datos, los ejes están al revés que en la definición del sistema». GDAL lo sabe y lo tendrá en cuenta él solo; a nosotros solo nos importa recordar lo que ya sabemos: en una geometría, `x` es la longitud.

**Regla.** Antes de cargar una capa, leemos su sistema de referencia de coordenadas: `ogrinfo -so -nomd archivo capa`, la línea `ID["EPSG",…]` al final de la descripción. Hay grados en sistemas distintos: 4326, 4258 y otros.

## 4. ¿Cómo se pasa una capa a la base de datos?

Sabemos qué capa necesitamos y en qué sistema está. La pasamos. La orden es larga, así que la vemos antes de ejecutarla.

```bash
ogr2ogr -f PostgreSQL PG:"host=localhost port=5432 dbname=pajares user=postgres" lineas_limite.gpkg recintos_municipales_inspire_peninbal_etrs89 -nln municipalities_ign
```

La leemos por orden. En `ogr2ogr`, el orden es siempre este: **adónde** → **de dónde** → **qué capa** → opciones [1].

| parte de la orden | qué significa |
|---|---|
| `ogr2ogr` | el programa: pasar una capa de un formato a otro |
| `-f PostgreSQL` | *format*: adónde escribimos, a una base de datos PostgreSQL |
| `PG:"host=localhost port=5432 dbname=pajares user=postgres"` | la dirección de la base de datos: las mismas cuatro cosas que en la conexión de DBeaver, el ordenador, la puerta, la base de datos y el nombre [3] |
| `lineas_limite.gpkg` | de dónde: nuestro archivo, en la carpeta actual |
| `recintos_municipales_inspire_peninbal_etrs89` | qué capa del archivo tomar |
| `-nln municipalities_ign` | *new layer name*: cómo llamar a la tabla en la base de datos. Sin esta opción, la tabla recibiría el nombre largo de la capa |

El nombre `municipalities_ign` está elegido para no confundir la tabla nueva con la tabla `municipalities`, donde tenemos los 78 municipios de Asturias con sus códigos del INE y sus nombres: `ign` quiere decir «del IGN».

Copiamos la orden entera y pulsamos `↩`. La primera vez que Terminal llama a la puerta de la base de datos, Postgres\.app puede pedir permiso, como lo pidió para DBeaver: «Terminal quiere conectarse sin contraseña». Pulsamos **OK**.

Durante unos quince segundos no pasa nada, y después vuelve a aparecer el indicador. Y ya está: ni «terminado», ni un número de filas. En Terminal es lo habitual: si un programa se calla y devuelve el indicador, es que todo ha ido sin errores. Si hay un error, lo dirá con la palabra `ERROR`.

Pero no nos fiamos del silencio. Pasamos a DBeaver. En **Connections** desplegamos **pajares → Schemas → public → Tables** y pulsamos `F5`, para que DBeaver vuelva a pedir al servidor la lista de tablas. Ha aparecido la tabla `municipalities_ign`. ¿Cuántas filas tiene?

```sql
SELECT count(*)
FROM municipalities_ign;
```

`8132`, tantas como el `Feature Count` del archivo. No se ha perdido ninguna entidad.

Ahora lo principal: qué sistema de referencia de coordenadas ha guardado el servidor en la nueva columna de geometría. PostGIS tiene una lista ya hecha de todas las columnas de geometría de la base de datos: **`geometry_columns`**. No es una tabla normal, sino una vista: PostGIS la construye a partir de las tablas internas del servidor [10]. Tiene una fila por cada columna de geometría: en qué tabla está, cómo se llama la columna, qué SRID tiene y qué tipo de figuras.

```sql
SELECT f_table_name, f_geometry_column, srid, type
FROM geometry_columns;
```

Dos filas:

```text
firms_2025          geom   4326   POINT
municipalities_ign  geom   4258   MULTIPOLYGON
```

`ogr2ogr` ha leído él solo el sistema de la capa en el archivo y lo ha escrito en la regla de la columna: `geometry(MultiPolygon, 4258)`. El número es el mismo que leímos con `ogrinfo` antes de cargar. La columna de geometría se llama `geom`, como en el archivo, y como la columna de puntos de FIRMS.

**En pocas palabras:** `geometry_columns` es la lista de todas las columnas de geometría de la base de datos: tabla, columna, SRID y tipo. Es lo primero que miramos después de cargar una capa.

Miramos las columnas de la tabla. En DBeaver hacemos doble clic en `municipalities_ign`, en el árbol, y abrimos la pestaña **Columns**. Los nombres de las columnas son los del archivo, pero en minúsculas: `inspireid`, `natcode`, `nameunit`, `codnut2`. Así lo hace `ogr2ogr` por defecto [3]: PostgreSQL pasa por su cuenta a minúsculas los nombres sin comillas, y con mayúsculas en los nombres habría que escribir comillas cada vez. La primera columna, `fid`, es el número de la entidad; se ha convertido en la clave primaria. Además, `ogr2ogr` ha construido sobre la columna `geom` un índice espacial; qué es eso lo veremos cuando aceleremos las búsquedas por lugar.

Buscamos Siero y miramos qué tiene anotado el municipio:

```sql
SELECT natcode, nameunit, codnut2, codnut3, ST_NPoints(geom)
FROM municipalities_ign
WHERE nameunit = 'Siero';
```

`34033333066`, `Siero`, `ES12`, `ES120`, `1089`.

- `natcode` es el código nacional. Sus cinco últimas cifras, `33066`, son el código del INE del municipio de Siero: 33 es la provincia de Asturias, y 066, el número del municipio.
- `codnut2` y `codnut3` son los códigos de las regiones europeas NUTS: `ES12` es el Principado de Asturias, y `ES120`, la provincia de Asturias.
- `ST_NPoints(geom)` es una función que cuenta los vértices de una figura. El límite de Siero son 1089 puntos. Por eso estas figuras no se escriben a mano.

¿Y el tipo `MULTIPOLYGON`, por qué «multi»? Porque un municipio no siempre es un solo trozo de tierra. Contamos los trozos con la función `ST_NumGeometries`, que devuelve de cuántas partes está hecha una figura:

```sql
SELECT nameunit, ST_NumGeometries(geom) AS parts
FROM municipalities_ign
WHERE codnut2 = 'ES12'
ORDER BY parts DESC
LIMIT 3;
```

`Valdés`, 213; `Cudillero`, 125; `Gozón`, 64. Son municipios de la costa: cada islote y cada roca junto a la costa es un trozo aparte del mismo municipio. Un polígono con varias partes se llama **multipolígono** (en inglés, *MultiPolygon*).

La última comprobación es de sentido. Asturias tiene 78 municipios, y todos están en nuestra tabla `municipalities`. ¿Han llegado también los 78 en la capa nueva? Los buscamos por el código del INE. En la tabla nueva, el código está escondido al final de `natcode`; los cinco últimos caracteres de un texto los devuelve la función `right(texto, 5)`:

```sql
SELECT right('34033333066', 5);
```

`33066`. Ahora unimos la capa nueva de Asturias con la tabla `municipalities` por el código. Nos hace falta un `LEFT JOIN`: así, un municipio de la capa nueva se quedará en la respuesta aunque no encuentre pareja en `municipalities`, y entonces `count(m.ine_code)` no lo contará.

```sql
SELECT count(*) AS ign_asturias, count(m.ine_code) AS found
FROM municipalities_ign g
LEFT JOIN municipalities m
  ON m.ine_code = right(g.natcode, 5)
WHERE g.codnut2 = 'ES12';
```

`78`, `78`: en la capa nueva hay 78 municipios de Asturias, y cada uno ha encontrado pareja en nuestra tabla. Los hemos unido por el código, y no por el nombre, y con razón: dos municipios tienen el nombre escrito de forma distinta en las dos fuentes. En la tabla del INE son `Franco, El` y `Regueras, Las`, y en la del IGN, `El Franco` y `Las Regueras`. El código es el mismo.

**Regla.** Una capa la pasa `ogr2ogr` en el orden «adónde → de dónde → qué capa → opciones». Después de cargarla, tres comprobaciones: el número de filas frente al `Feature Count`, el SRID y el tipo de `geometry_columns` frente a lo que mostró `ogrinfo`, y una comprobación de sentido frente a los datos que ya tenemos.

## 5. ¿Qué pasa si cargamos la capa otra vez?

Imaginemos un día normal de trabajo: lanzamos la orden, nos distraemos, no recordamos si llegó al final y la lanzamos otra vez. O hemos corregido algo en el archivo y queremos cargarlo de nuevo.

**La primera idea:** la tabla ya existe, así que `ogr2ogr` se negará y dirá que ya existe, o la sustituirá por una nueva.

Lo comprobamos. Lanzamos la misma orden otra vez:

```bash
ogr2ogr -f PostgreSQL PG:"host=localhost port=5432 dbname=pajares user=postgres" lineas_limite.gpkg recintos_municipales_inspire_peninbal_etrs89 -nln municipalities_ign
```

Otra vez quince segundos de silencio y el indicador. Ni una palabra de error. Contamos las filas en DBeaver:

```sql
SELECT count(*), count(DISTINCT natcode)
FROM municipalities_ign;
```

`16264`, `8132`. Hay el doble de filas, y municipios distintos sigue habiendo 8132: cada municipio está ahora dos veces en la tabla. `ogr2ogr` ha añadido la capa, sin decir nada, al final de la tabla existente. La primera idea era equivocada, y es un error peligroso: si después contamos los incendios por municipios, cada incendio se contará dos veces, y el servidor no dirá nada.

Para volver a cargar una capa, hay que decirle a `ogr2ogr` claramente qué hacer con la tabla antigua [1]:

| opción | qué hace |
|---|---|
| `-overwrite` | borrar la tabla antigua, crearla de nuevo, vacía, y después cargar la capa |
| `-append` | añadir las entidades al final de la tabla antigua (es lo que acabamos de hacer sin querer) |

Arreglamos la tabla: cargamos otra vez, con `-overwrite` al final de la orden.

```bash
ogr2ogr -f PostgreSQL PG:"host=localhost port=5432 dbname=pajares user=postgres" lineas_limite.gpkg recintos_municipales_inspire_peninbal_etrs89 -nln municipalities_ign -overwrite
```

Y lo comprobamos:

```sql
SELECT count(*), count(DISTINCT natcode)
FROM municipalities_ign;
```

`8132`, `8132`: cada municipio está otra vez una sola vez.

**Regla.** Una carga repetida de `ogr2ogr` en una tabla que ya existe añade filas, no las sustituye, y no dice nada. Volvemos a cargar solo con `-overwrite`, y después de cada carga contamos las filas.

## 6. ¿De qué está hecho un shapefile?

La segunda capa es el mapa forestal. Ha llegado en otro formato: **shapefile**. Es uno de los formatos de capas de mapas más antiguos: lo describió la empresa Esri en la década de 1990 [5], y todavía lo entienden casi todos los programas de mapas, también QGIS y GDAL [4]. Miramos qué hay en la carpeta:

```bash
ls mfe_principadodeasturias
```

La respuesta:

```text
MFE_12.CPG
MFE_12.dbf
MFE_12.prj
MFE_12.sbn
MFE_12.sbx
MFE_12.shp
MFE_12.shp.xml
MFE_12.shx
MaximaActualidadMFE25_50_Dic2021_dd.xlsx
```

**La primera idea:** el shapefile es el archivo `MFE_12.shp`, y lo demás son anexos de los que se puede prescindir.

Pero no es así. Un shapefile no es un archivo, sino un conjunto de archivos con el mismo nombre y distintas terminaciones. Tres de ellos son obligatorios [5]:

| archivo | qué contiene |
|---|---|
| `.shp` | las propias figuras: las coordenadas de los vértices |
| `.shx` | el índice: dónde empieza cada figura dentro del archivo `.shp` |
| `.dbf` | la tabla de atributos: una fila por cada figura (el antiguo formato de tablas dBASE) |

Los demás no son obligatorios, pero dos de ellos son muy importantes para nosotros [4]:

| archivo | qué contiene |
|---|---|
| `.prj` | el sistema de referencia de coordenadas de la capa, en texto |
| `.cpg` | la codificación del texto del `.dbf`: cómo leer las letras `ñ`, `á` |
| `.sbn`, `.sbx` | un índice espacial para los programas de Esri |
| `.shp.xml` | la descripción de la capa (metadatos) |

El último archivo de la carpeta, una tabla de Excel, no forma parte del shapefile: es el diccionario del MFE25, donde se explican los códigos y las columnas.

Sin el `.prj`, las figuras siguen ahí, pero la capa no sabrá cuál es su sistema de referencia de coordenadas: las coordenadas se convertirán en números sin unidades. Por eso los archivos de un shapefile siempre se copian y se mueven juntos, todo el conjunto.

Echamos un vistazo a la «ficha» del sistema de referencia de coordenadas. La orden `cat` muestra el contenido de un archivo de texto:

```bash
cat mfe_principadodeasturias/MFE_12.prj
```

La respuesta es una sola línea larga:

```text
PROJCS["ETRS_1989_UTM_Zone_30N",GEOGCS["GCS_ETRS_1989",DATUM["D_ETRS_1989",SPHEROID["GRS_1980",6378137.0,298.257222101]],PRIMEM["Greenwich",0.0],UNIT["Degree",0.0174532925199433]],PROJECTION["Transverse_Mercator"],PARAMETER["False_Easting",500000.0],PARAMETER["False_Northing",0.0],PARAMETER["Central_Meridian",-3.0],PARAMETER["Scale_Factor",0.9996],PARAMETER["Latitude_Of_Origin",0.0],UNIT["Meter",1.0]]
```

Es el mismo lenguaje WKT, pero en la variante antigua de Esri. Leemos lo principal: `PROJCS` significa «sistema proyectado», es decir, las coordenadas no están en grados, sino sobre un mapa plano; `ETRS_1989_UTM_Zone_30N` es ETRS89, proyección UTM, huso 30 del hemisferio norte; `UNIT["Meter",1.0]`: la unidad es el metro. En este archivo no hay número EPSG. ¿Lo reconocerá GDAL? Le pedimos el resumen:

```bash
ogrinfo -so -nomd mfe_principadodeasturias/MFE_12.shp MFE_12
```

Un shapefile tiene una sola capa, y su nombre es el del archivo sin la terminación: `MFE_12`. Mostramos las líneas de la respuesta que nos interesan:

```text
Layer name: MFE_12
Geometry: Polygon
Feature Count: 33726
Extent: (161252.756900, 4754676.134700) - (377635.823400, 4838812.428600)
Layer SRS WKT:
PROJCRS["ETRS89 / UTM zone 30N",
…
    ID["EPSG",25830]]
Data axis to CRS axis mapping: 1,2
Poligon: Integer64 (10.0)
…
Shape_Area: Real (19.11)
```

GDAL ha comparado la descripción del `.prj` con la lista EPSG y ha encontrado él solo el número: `ID["EPSG",25830]` [4]. Es el mismo sistema 25830: metros en el huso 30 para España. La capa tiene 33 726 teselas de bosque.

Miremos el `Extent`. Los números son muy distintos de los de los límites: no `-9…4`, sino cientos de miles y millones. Son metros. `x` son metros desde una línea convencional del huso UTM, e `y`, metros desde el ecuador. ¿Cuántos metros hay del ecuador a Asturias? Asturias está a unos 43 grados de latitud norte, y un grado de latitud son unos 111 kilómetros. Usamos el servidor como calculadora:

```sql
SELECT 43 * 111;
```

`4773` kilómetros, es decir, unos 4,8 millones de metros. En el `Extent`, la `y` va de 4 754 676 a 4 838 812 metros. Cuadra: es Asturias, y son metros.

**Regla.** Un shapefile es un conjunto de archivos con el mismo nombre: `.shp`, `.shx` y `.dbf` son obligatorios, y el sistema de referencia de coordenadas lo guarda el `.prj`. Siempre los movemos juntos. Por el `Extent` se ven enseguida las unidades: números pequeños, grados; cientos de miles y millones, metros. El número exacto del sistema lo muestra `ogrinfo`.

## 7. ¿Por qué el servidor no ha querido aceptar el mapa forestal?

Pasamos la segunda capa con la misma orden. Hay tres diferencias: otro archivo, otro nombre de tabla y una opción más. Un shapefile, a diferencia de un GeoPackage, no tiene nombre para la columna de geometría, y sin una indicación `ogr2ogr` la llamaría `wkb_geometry` [3]. Queremos `geom`, como en todo el libro. El nombre de la columna lo fija una opción de creación de capa: `-lco` (*layer creation option*, «opción de creación de capa»), y detrás, `GEOMETRY_NAME=geom`.

```bash
ogr2ogr -f PostgreSQL PG:"host=localhost port=5432 dbname=pajares user=postgres" mfe_principadodeasturias/MFE_12.shp -nln forest_mfe25 -lco GEOMETRY_NAME=geom
```

**La primera idea:** la orden es la misma que para los límites, solo cambia el archivo, así que el resultado también será el mismo: silencio y una tabla nueva.

A los pocos segundos, Terminal responde:

```text
ERROR 1: COPY statement failed.
ERROR:  numeric field overflow
DETAIL:  A field with precision 18, scale 11 must round to an absolute value less than 10^7.
CONTEXT:  COPY forest_mfe25, line 888, column shape_area: "11014240.39470000006"
```

El servidor se ha negado. La primera idea era equivocada. Vemos la respuesta línea a línea.

- `COPY statement failed`: `ogr2ogr` pasa las entidades al servidor con la misma orden `COPY` con la que cargábamos las tablas CSV. Y `COPY` no ha salido bien.
- `numeric field overflow`: «desbordamiento de un campo numérico»: un número no ha cabido en la columna.
- `DETAIL`: el detalle: la columna está definida como un número de 18 cifras, de ellas 11 detrás de la coma. Así que delante de la coma solo quedan 7 cifras, y el número tiene que ser menor de 10 millones.
- `CONTEXT`: dónde: en la línea 888, la columna `shape_area`, el valor `11014240.39470000006`. Aquí hay 8 cifras delante de la coma.

¿De dónde sale una columna con esas cifras? Del propio archivo. En el resumen de `ogrinfo` ponía `Shape_Area: Real (19.11)`: en la tabla `.dbf`, el ancho de cada columna está declarado de antemano. `ogr2ogr` ha trasladado fielmente esa promesa a la base de datos y ha creado una columna `numeric(18,11)`: «no más de 7 cifras delante de la coma». Y el archivo no ha cumplido su promesa: una tesela tiene una superficie de 11 014 240 metros cuadrados, más de 1100 hectáreas, y no cabe en el ancho declarado. El servidor no acepta ese número, y hace bien: no va a recortar los datos sin decir nada.

¿Y qué ha pasado con la tabla? Lo miramos en DBeaver:

```sql
SELECT count(*)
FROM forest_mfe25;
```

El servidor responde:

```text
SQL Error [42P01]: ERROR: relation "forest_mfe25" does not exist
```

La tabla no existe en absoluto, aunque las primeras 887 filas estaban bien. Así funciona una transacción: un grupo de cambios que se guardan todos juntos o no se guardan. Como las correcciones a lápiz en la libreta de campo: mientras no se repasan con bolígrafo, se pueden borrar, y la libreta queda como si no hubiera pasado nada. La carga ha fallado, y el servidor ha borrado todo lo que había llegado a escribir, junto con la propia tabla. Es una buena noticia: no tenemos una tabla a medias a la que le falta la mitad del bosque sin que lo sepamos.

¿Cómo se carga entonces? Hay que decirle a `ogr2ogr` que no traslade los anchos declarados en el `.dbf`, sino que use tipos holgados. Eso lo hace otra opción de creación de capa, `PRECISION=NO` («sin precisión»). Con ella, `ogr2ogr` crea columnas `double precision` para los números con decimales, `integer` o `bigint` para los enteros, y `varchar` sin límite de longitud para el texto [3].

```bash
ogr2ogr -f PostgreSQL PG:"host=localhost port=5432 dbname=pajares user=postgres" mfe_principadodeasturias/MFE_12.shp -nln forest_mfe25 -lco GEOMETRY_NAME=geom -lco PRECISION=NO
```

Cada opción de creación de capa se escribe con su propio `-lco`. Silencio y el indicador: la carga ha ido bien. Lo comprobamos como con los límites: filas, SRID y tipo.

```sql
SELECT count(*)
FROM forest_mfe25;
```

`33726`, como el `Feature Count` del archivo.

```sql
SELECT f_table_name, f_geometry_column, srid, type
FROM geometry_columns;
```

Tres filas:

```text
firms_2025          geom   4326   POINT
forest_mfe25        geom   25830  POLYGON
municipalities_ign  geom   4258   MULTIPOLYGON
```

El bosque tiene `geom`, el número 25830, como mostró `ogrinfo`, y el tipo `POLYGON`: así está declarada la capa en el propio archivo (`Geometry: Polygon`). La clave primaria es la columna `ogc_fid`: así llama `ogr2ogr` al número de la entidad cuando el archivo no tiene su propia columna de números [3].

**Regla.** La tabla `.dbf` declara el ancho de cada columna, y los datos no siempre caben en él. Si la carga falla con `numeric field overflow`, añadimos `-lco PRECISION=NO`. Una carga fallida no deja nada en la base de datos, así que basta con repetirla.

## 8. ¿Se pueden comparar capas en sistemas de referencia de coordenadas distintos?

Ahora hay en la base de datos tres capas de Asturias, y cada una tiene su sistema: los puntos de FIRMS, el 4326; los municipios, el 4258; el bosque, el 25830.

**La primera idea:** las tres capas describen la misma Asturias, así que el servidor puede compararlas entre sí directamente.

Lo comprobamos con una pregunta sencilla: ¿a qué distancia de Siero está la primera tesela de bosque de la tabla? La distancia entre dos figuras la calcula la función `ST_Distance`. Hablaremos de ella con detalle cuando empecemos a preguntar «qué hay cerca»; ahora solo nos importa cómo responderá el servidor.

```sql
SELECT ST_Distance(m.geom, f.geom)
FROM municipalities_ign m, forest_mfe25 f
WHERE m.nameunit = 'Siero'
  AND f.ogc_fid = 1;
```

`FROM municipalities_ign m, forest_mfe25 f`: dos tablas separadas por una coma: el servidor formará parejas con sus filas, y `WHERE` dejará una sola pareja, Siero y la tesela número 1. El servidor responde:

```text
SQL Error [XX000]: ERROR: ST_Distance: Operation on mixed SRID geometries (MultiPolygon, 4258) != (Polygon, 25830)
```

«Operación con geometrías de SRID mezclados: un multipolígono en 4258 no es igual a un polígono en 25830». El servidor se niega. La primera idea era equivocada.

Y hace bien. Las coordenadas de Siero son grados, alrededor de `-5.6` y `43.4`. Las de la tesela de bosque son metros, cientos de miles y millones. Si restamos sin más unos números de otros, sale un disparate: como sumar 15 metros y 15 segundos. Primero hay que pasar las dos figuras a un mismo sistema de referencia de coordenadas. Cómo se hace es el tema de la lección siguiente.

**Regla.** El servidor solo compara figuras en un mismo sistema de referencia de coordenadas y se niega si los números son distintos. Por eso comprobamos el SRID de cada capa en el mismo momento de cargarla: después, cada pregunta de «qué hay dónde» empieza por tener todas las capas en un mismo sistema.

## 9. ¿Cómo vemos nuestras capas en un mapa en QGIS?

DBeaver muestra en un mapa la geometría de una nota. Pero para trabajar con un mapa (ver varias capas a la vez, colorearlas, acercarse) es más cómodo **QGIS**. Es un programa libre para mapas, y para nuestra base de datos es un cliente más, una ventanilla al servidor como DBeaver.

**Instalamos QGIS.** En la página https://qgis.org/download/ hay dos versiones: la más nueva, QGIS 4.4, y la versión con soporte largo, **Long Term Release (LTR)**, QGIS 3.44 [9]. La LTR cambia menos, y la nueva recibe antes las funciones nuevas. Para esta lección sirve cualquiera de las dos: las ventanas y los botones que necesitamos se llaman igual en ambas. Las figuras de la lección están hechas en QGIS 4.4. En el Mac descargamos el instalador DMG, lo abrimos y movemos QGIS a la carpeta Applications, como cualquier programa. En Windows lo instalamos con el instalador MSI u OSGeo4W, y en Linux, según las instrucciones para nuestro sistema de esa misma página.

**Conectamos QGIS con la base de datos.** Para ello hacen falta las mismas cuatro cosas que para DBeaver y para `ogr2ogr`.

1. Abrimos QGIS y, en la página de inicio, hacemos doble clic en **New Empty Project**: un proyecto nuevo vacío.
2. A la izquierda está el panel **Browser**, un explorador de todas las fuentes de datos. En él hay una línea **PostgreSQL** con el icono de un elefante. Pulsamos en ella con el botón derecho y elegimos **New Connection…**.
3. Se abrirá la ventana **Create a New PostgreSQL Connection** [9]. Rellenamos:
   - **Name:** `pajares`: así se llamará la conexión en la lista;
   - **Host:** `localhost`, **Port:** `5432`, **Database:** `pajares`. En el Mac, el campo **Host** se puede dejar vacío, como en la figura 1: entonces QGIS se conecta con el servidor de este mismo ordenador, es decir, con el mismo `localhost`, pero por un canal interno del Mac, sin «puerta» de red;
   - más abajo, en la parte **Authentication**, en la pestaña **Basic**: **User name**, `postgres`; **Password**, en el Mac, lo dejamos vacío. En Windows y Linux escribimos la contraseña del usuario `postgres` y marcamos la casilla **Store**, a la derecha de la contraseña, para que QGIS no la pida cada vez. Debajo de la contraseña, QGIS avisa: `Warning: credentials stored as plain text in project file`: la contraseña guardada está en el archivo del proyecto como texto legible. Por eso un archivo de proyecto con contraseña no se le da a nadie.
4. Pulsamos **Test Connection**. Postgres\.app pedirá permiso para QGIS, como en su día para DBeaver (fig. 2); pulsamos **OK**. Arriba de la ventana aparecerá una franja con el texto `Connection to pajares was successful.`: «la conexión con pajares se ha establecido».
5. Pulsamos **OK**. La ventana se cerrará.

![Fig. 1. Ventana Create a New PostgreSQL Connection: nombre de la conexión, ordenador, puerta y base de datos (1), nombre de usuario en la pestaña Basic (2), Test Connection (3), casilla Also list tables with no geometry (4), OK (5).](../../images/ch06/06-02-01-qgis-connection.png)

![Fig. 2. Postgres\.app: QGIS quiere conectarse sin contraseña. Pulsamos OK (1).](../../images/ch06/06-02-02-postgres-permission.png)

En **Browser**, junto a la línea **PostgreSQL**, ha aparecido una flecha. Desplegamos: **pajares → public**. Dentro hay tres capas: `firms_2025`, `forest_mfe25` y `municipalities_ign`. Las tablas `calls_112`, `population` y las demás no están aquí. ¿Por qué? QGIS muestra por defecto solo las tablas con columna de geometría: en la ventana de la conexión hay una casilla, **Also list tables with no geometry** («mostrar también las tablas sin geometría»), y está desmarcada [9]. Para el mapa solo hacen falta las capas.

**Ponemos las capas en el mapa.** Arrastramos con el ratón `municipalities_ign` desde **Browser** hasta el gran campo blanco: es el campo del mapa. Aparecerán los municipios de España. Después arrastramos `forest_mfe25`. Las dos capas aparecerán en el panel **Layers**, arriba a la izquierda: la capa de arriba se dibuja encima de la de abajo. Las teselas de bosque han quedado encima de los municipios como una mancha oscura en el norte de la península, justo donde está Asturias (fig. 3). Los colores de las capas los elige QGIS por su cuenta, al azar, así que a otra persona le pueden salir distintos. Acercamos el mapa a Asturias con la rueda del ratón: las teselas de bosque quedan dentro de los límites de Asturias, sin un desplazamiento visible.

![Fig. 3. Dos capas de la base de datos en QGIS: panel Layers (1), línea PostgreSQL en el panel Browser (2), el bosque MFE25 en el lugar de Asturias (3), sistema de referencia de coordenadas del proyecto EPSG:4258 (4).](../../images/ch06/06-02-03-qgis-map.png)

Pero las dos capas tienen sistemas de referencia de coordenadas distintos, y el servidor acaba de negarse a compararlas. ¿Por qué QGIS las pone juntas? Miremos la esquina inferior derecha de la ventana de QGIS: pone `EPSG:4258`. Es el sistema de referencia de coordenadas del **proyecto**, el SRC de todo el mapa. QGIS lo ha tomado de la primera capa que pusimos, y cada capa siguiente la transforma al vuelo al sistema del proyecto, solo para mostrarla. En la base de datos, el bosque sigue en 25830.

Es cómodo, pero ahí mismo está la trampa. En el mapa las capas coinciden, y es fácil pensar que se puede trabajar con ellas juntas directamente. Pero una nota SQL recibirá lo que hay en la base de datos: dos sistemas distintos. Por eso nos fiamos de lo que vemos en el mapa para saber que los datos están en su sitio, pero el SRID lo comprobamos en `geometry_columns`.

**Toda la base de datos en una ventana.** En **Browser** solo vemos las capas. Toda la base de datos, con todas sus tablas, se puede ver en la ventana **DB Manager**: menú **Database → DB Manager…**. A la izquierda desplegamos **PostgreSQL → pajares → public** (fig. 4). Aquí ya están todas nuestras tablas, y el icono de cada una dice qué es: una cuadrícula, una tabla normal sin geometría (`calls_112`, `population`); puntos, una capa de puntos (`firms_2025`); un polígono, una capa de polígonos (`forest_mfe25`, `municipalities_ign`); un marco verde, una vista (`day_totals`, `day_totals_saved` y `geometry_columns`, a la que hemos preguntado hoy). Es la misma base de datos que en DBeaver: los clientes son distintos, pero la sala de archivo es una sola.

![Fig. 4. DB Manager: todas las tablas y vistas del esquema public de la base de datos pajares (1).](../../images/ch06/06-02-04-db-manager.png)

**Regla.** QGIS se conecta con la base de datos con las mismas cuatro cosas que cualquier cliente, y muestra las tablas con geometría como capas. Los sistemas de referencia de coordenadas distintos los lleva al vuelo al sistema del proyecto, pero solo en pantalla; en la base de datos todo sigue como estaba.

## Con cualquier otro dato

Cada vez que nos llega una capa de un mapa en un archivo, nos preguntamos:

1. **¿Qué hay dentro del archivo?** `ogrinfo archivo`: la lista de capas. En un GeoPackage puede haber muchas; un shapefile tiene una sola capa, pero el conjunto tiene varios archivos, y todos hacen falta juntos.
2. **¿Qué sistema de referencia de coordenadas es?** `ogrinfo -so -nomd archivo capa`: el número en `ID["EPSG",…]`. No lo adivinamos por el aspecto de los números: hay grados en el 4326, el 4258 y otros sistemas, y metros en distintos husos.
3. **¿Cómo llamamos a la tabla y a la columna?** `-nln nombre_de_la_tabla`; si la fuente no tiene nombre para la columna de geometría, `-lco GEOMETRY_NAME=geom`.
4. **¿La tabla ya existe?** Volvemos a cargar solo con `-overwrite`. Sin él, las filas se añaden.
5. **¿La carga ha fallado?** Leemos `ERROR` y `DETAIL`. Para un shapefile con `numeric field overflow`, `-lco PRECISION=NO`. Después del error no hay tabla; repetimos.
6. **¿Cómo lo comprobamos?** El número de filas frente al `Feature Count`, el SRID y el tipo de `geometry_columns` frente a lo que mostró `ogrinfo`, una comprobación de sentido frente a datos que ya conocemos, y una mirada al mapa en QGIS.

## Guardamos la hoja

`⌘S` → botón derecho en la pestaña → **Rename File** → `06_02_layers.sql`.

## Trucos de programador

`ogrinfo` no solo sabe mirar en archivos, sino también en la base de datos. En lugar del nombre de un archivo, le damos la misma dirección de la base de datos que a `ogr2ogr`:

```bash
ogrinfo PG:"host=localhost port=5432 dbname=pajares user=postgres"
```

La respuesta:

```text
INFO: Open of `PG:host=localhost port=5432 dbname=pajares user=postgres'
      using driver `PostgreSQL' successful.
1: firms_2025 (Point)
2: municipalities_ign (Multi Polygon)
3: forest_mfe25 (Polygon)
```

Para GDAL, la base de datos es un conjunto de capas como un archivo GeoPackage: las mismas tres capas que ve QGIS. Por eso `ogr2ogr` también funciona en los dos sentidos: si cambiamos de sitio el «adónde» y el «de dónde», sacará una tabla de la base de datos a un archivo; por ejemplo, para dar una capa a un compañero que no tiene la base de datos.

## Dato curioso

En la página del conjunto del CNIG se dice que las líneas de los límites municipales tienen una incertidumbre de unos 40 metros [12]. Muchos límites se describieron en su día con palabras en actas, después se dibujaron en los mapas de papel de la época y solo después se digitalizaron; cada paso añadía imprecisión. Allí mismo se dice que algunos tramos de los límites son «provisionales»: no tienen documento jurídico, y la línea se trazó solo para cerrar el polígono. Para nosotros es una lección importante: si un apoyo de la línea está a unos pocos metros del límite de un municipio, con esta capa no se puede decir en qué municipio está. La precisión de la respuesta no puede ser mejor que la precisión de los datos.

## Errores posibles

**`zsh: command not found: ogr2ogr`.** Terminal no ha encontrado el programa: su carpeta no está en la lista PATH. Añadimos la carpeta de Postgres\.app al PATH (apartado 1) y volvemos a abrir Terminal.

**`lineas_limite.gpkg: No such file or directory`.** El programa no ha encontrado el archivo en la carpeta actual. En `ogrinfo`, detrás viene la línea `unable to open`, y en `ogr2ogr`, una lista larga de los drivers con los que ha intentado abrir el archivo: no son muchos errores, sino uno solo. Entramos en la carpeta de datos, `cd ~/projects/spatial-sql-lessons/data`, y comprobamos con `ls` que el archivo está allí.

**`Couldn't fetch requested layer 'recintos_municipales'!`.** El nombre de la capa está mal. Copiamos el nombre entero de la respuesta de `ogrinfo`.

**`FATAL: database "pajares" does not exist`.** Hay un error en el nombre de la base de datos en la dirección `PG:"…"`, o la conexión ha ido a otro servidor. `ogr2ogr` no crea la base de datos: tiene que existir ya.

**La tabla tiene el doble de filas que el archivo.** La carga se lanzó por segunda vez sin `-overwrite`, y `ogr2ogr` añadió la capa sin decir nada. Cargamos otra vez con `-overwrite` y contamos las filas.

**`numeric field overflow` al cargar un shapefile.** Los datos no caben en el ancho de columna declarado en el `.dbf`. Añadimos `-lco PRECISION=NO`.

**`Operation on mixed SRID geometries`, código `XX000`.** En una misma nota se han encontrado figuras en sistemas de referencia de coordenadas distintos. El servidor no las compara; primero hay que llevarlas a un mismo sistema.

**En la ventana de Postgres\.app se pulsó Don't Allow.** Entonces Terminal o QGIS no podrán entrar sin contraseña. El permiso se puede cambiar después en los ajustes de Postgres\.app.

**En Windows y Linux, `ogr2ogr` responde con un error de contraseña (`no password supplied` o `password authentication failed`).** En estos sistemas, el servidor solo deja entrar con contraseña, y en la dirección no está o está mal. Hay que añadir a la dirección de la base de datos la contraseña del usuario `postgres`: `PG:"host=localhost port=5432 dbname=pajares user=postgres password=<password>"`, donde en lugar de `<password>` va la contraseña que se puso al instalar el servidor [3].

## Lo que hemos entendido

Las capas de mapas no llegan a la base de datos a mano, sino con el programa `ogr2ogr`, y en cada capa comprobamos el sistema de referencia de coordenadas antes y después de cargarla.

- `ogr2ogr` y `ogrinfo` son programas de la biblioteca GDAL; se ejecutan en Terminal, que busca los programas en las carpetas de la lista PATH.
- Un GeoPackage es un solo archivo con una pequeña base de datos y muchas capas; un shapefile es un conjunto de archivos `.shp`, `.shx` y `.dbf`, y el sistema de referencia de coordenadas lo guarda el `.prj`.
- `ogrinfo -so -nomd` muestra, antes de cargar, el número de entidades, el `Extent` y el sistema de referencia de coordenadas con su número EPSG. Que sean grados no significa que sea el 4326: los límites del IGN están en el 4258 (ETRS89), y el bosque del MFE25, en metros, en el 25830.
- `ogr2ogr` escribe en el orden «adónde → de dónde → qué capa → opciones»: `-f PostgreSQL`, la dirección `PG:"…"`, el archivo, la capa, `-nln`, `-lco`. El sistema de referencia de coordenadas lo traslada él solo del archivo a la regla de la columna.
- Una carga repetida sin `-overwrite` duplica las filas sin decir nada; una carga fallida no deja nada.
- Después de cargar: el número de filas, `geometry_columns`, una comprobación de sentido y el mapa.
- El servidor no compara figuras en sistemas de referencia de coordenadas distintos, y QGIS solo las pone juntas en pantalla.

Ahora en la base de datos están los puntos de los incendios, los límites de los municipios y el bosque, pero en tres sistemas de referencia de coordenadas distintos. Más adelante aprenderemos a pasar las capas a un mismo sistema y a medir distancias y superficies en metros.

## Tres preguntas

**1. ¿Por qué el sistema de referencia de coordenadas de una capa hay que leerlo en el archivo y no adivinarlo por las coordenadas?**

:::{dropdown} Respuesta

Por los números solo se ven las unidades: números pequeños, grados; cientos de miles y millones, metros. Pero hay grados en sistemas distintos (4326, 4258), y metros en husos distintos. El servidor los distingue por el número y no comparará figuras con números distintos. El número exacto lo muestra `ogrinfo -so` en la línea `ID["EPSG",…]`.
:::

**2. La orden de carga se ha lanzado dos veces. ¿Qué hay en la tabla y cómo se arregla?**

:::{dropdown} Respuesta

Cada entidad está dos veces: `ogr2ogr` sin opciones añade la capa a la tabla existente y no dice nada. Lo arreglamos volviendo a cargar la capa con `-overwrite`: borrará la tabla antigua y creará una nueva. Después de cargar, comparamos el número de filas con el `Feature Count`.
:::

**3. Las capas de los municipios y del bosque quedan exactamente una encima de otra en el mapa de QGIS. ¿Significa eso que una nota SQL puede comparar sus figuras directamente?**

:::{dropdown} Respuesta

No. QGIS transforma al vuelo las capas al sistema del proyecto, pero solo para mostrarlas. En la base de datos, los municipios siguen en el 4258, y el bosque, en el 25830, y el servidor se negará con el error `Operation on mixed SRID geometries`. Primero hay que pasar las dos capas a un mismo sistema.
:::

## Calentamiento

Los cinco primeros ejercicios recorren los pasos de la lección con otra capa del mismo archivo: los municipios de las islas Canarias. Las órdenes de Terminal las ejecutamos desde la carpeta `data`.

**4. ¿En qué capa del archivo `lineas_limite.gpkg` están los territorios de los municipios de las islas Canarias?**

:::{dropdown} Respuesta

```bash
ogrinfo lineas_limite.gpkg
```

En la lista de capas es la línea 12: `recintos_municipales_inspire_canarias_wgs84 (Multi Polygon)`. `recintos` son los territorios; `municipales`, los municipios, y `canarias`, las islas Canarias.
:::

**5. ¿Cuántas entidades tiene esta capa y en qué sistema de referencia de coordenadas está?**

:::{dropdown} Respuesta

```bash
ogrinfo -so -nomd lineas_limite.gpkg recintos_municipales_inspire_canarias_wgs84
```

`Feature Count: 88`, y la descripción del sistema empieza por `GEOGCRS["WGS 84"` y termina en `ID["EPSG",4326]]`. Son grados, como en la península, pero el sistema es otro: el 4326, no el 4258.
:::

**6. Pasar esta capa a la base de datos, a la tabla `municipalities_canarias`.**

:::{dropdown} Respuesta

```bash
ogr2ogr -f PostgreSQL PG:"host=localhost port=5432 dbname=pajares user=postgres" lineas_limite.gpkg recintos_municipales_inspire_canarias_wgs84 -nln municipalities_canarias
```

Terminal se calla y devuelve el indicador: la carga ha ido bien.
:::

**7. Comprobar la carga: el número de filas, el SRID y el tipo de la columna de geometría.**

:::{dropdown} Respuesta

```sql
SELECT count(*)
FROM municipalities_canarias;
```

`88`, como el `Feature Count`.

```sql
SELECT f_table_name, f_geometry_column, srid, type
FROM geometry_columns
WHERE f_table_name = 'municipalities_canarias';
```

`municipalities_canarias`, `geom`, `4326`, `MULTIPOLYGON`: el mismo sistema que mostró `ogrinfo`.
:::

**8. ¿Qué municipio de las islas Canarias tiene más partes?**

:::{dropdown} Respuesta

```sql
SELECT nameunit, ST_NumGeometries(geom) AS parts
FROM municipalities_canarias
ORDER BY parts DESC
LIMIT 1;
```

`Santa Cruz de Tenerife`, `254`: un municipio de la costa tiene muchos islotes y rocas, y cada uno es una parte aparte del multipolígono.
:::

Los tres últimos ejercicios son sobre lo que ya hemos visto.

**9. ¿Qué municipio de Asturias era el más poblado en 2026?**

:::{dropdown} Respuesta

```sql
SELECT municipality, population
FROM population
WHERE year = 2026
ORDER BY population DESC
LIMIT 1;
```

`Gijón`, `272039`.
:::

**10. ¿Cuántas incidencias hay anotadas en total en las llamadas al 112 del municipio de Lena?**

:::{dropdown} Respuesta

```sql
SELECT sum(incidents)
FROM calls_112
WHERE municipality = 'Lena';
```

`617`.
:::

**11. ¿Cuántos puntos de FIRMS de 2025 corresponden a cada nivel de seguridad del instrumento?**

:::{dropdown} Respuesta

```sql
SELECT confidence, count(*)
FROM firms_2025
GROUP BY confidence
ORDER BY confidence;
```

`h`, 3020; `l`, 1739; `n`, 25 992: lo más frecuente es que el instrumento tenga una seguridad normal.
:::

## Fuentes

1. GDAL Documentation, ogr2ogr — https://gdal.org/en/stable/programs/ogr2ogr.html (consultado el 24.12.2026).
2. GDAL Documentation, ogrinfo — https://gdal.org/en/stable/programs/ogrinfo.html (consultado el 24.12.2026).
3. GDAL Documentation, PostgreSQL / PostGIS driver: la dirección `PG:`, las opciones `GEOMETRY_NAME`, `PRECISION`, `LAUNDER`, `FID` — https://gdal.org/en/stable/drivers/vector/pg.html (consultado el 24.12.2026).
4. GDAL Documentation, ESRI Shapefile driver: los archivos `.prj`, `.cpg`, `.sbn`, `.sbx` — https://gdal.org/en/stable/drivers/vector/shapefile.html (consultado el 24.12.2026).
5. ESRI Shapefile Technical Description, An ESRI White Paper, July 1998 — https://www.esri.com/content/dam/esrisites/sitecore-archive/Files/Pdfs/library/whitepapers/pdfs/shapefile.pdf (consultado el 24.12.2026).
6. GeoPackage Encoding Standard, Open Geospatial Consortium: «a GeoPackage is the SQLite container» — https://www.geopackage.org/ (consultado el 24.12.2026).
7. Postgres\.app, Command Line Tools: lista de programas (entre ellos `ogr2ogr` y `ogrinfo`) y configuración del PATH — https://postgresapp.com/documentation/cli-tools.html (consultado el 24.12.2026).
8. Real Decreto 1071/2007, de 27 de julio, por el que se regula el sistema geodésico de referencia oficial en España, BOE núm. 207, 29.08.2007 — https://www.boe.es/buscar/act.php?id=BOE-A-2007-15822 (consultado el 24.12.2026).
9. QGIS, Download — https://qgis.org/download/; QGIS 3.44 User Manual, Opening Data: PostgreSQL connection — https://docs.qgis.org/3.44/en/docs/user_manual/managing_data_source/opening_data.html (consultado el 24.12.2026).
10. PostGIS Documentation, The GEOMETRY_COLUMNS View — https://postgis.net/docs/using_postgis_dbmanagement.html (consultado el 24.12.2026).
11. OSGeo4W — https://trac.osgeo.org/osgeo4w/; Ubuntu Packages, gdal-bin — https://packages.ubuntu.com/noble/gdal-bin (consultado el 24.12.2026).
12. Datos: CNIG, Límites municipales, provinciales y autonómicos, archivo «Límites y Unidades Administrativas Actuales», GeoPackage, versión 26/11/2026 — https://centrodedescargas.cnig.es/CentroDescargas/limites-municipales-provinciales-autonomicos (descargado el 24.12.2026; 8132 entidades en la capa `recintos_municipales_inspire_peninbal_etrs89`). «BDLJE CC-BY 4.0 ign.es».
13. Datos: MITECO, Mapa Forestal de España 1:25 000 (MFE25), Principado de Asturias, `mfe_principadodeasturias.zip` — https://www.miteco.gob.es/es/cartografia-y-sig/ide/descargas/biodiversidad/mfe_asturias.html (33 726 teselas en `MFE_12.shp`). «© Ministerio para la Transición Ecológica y el Reto Demográfico».
