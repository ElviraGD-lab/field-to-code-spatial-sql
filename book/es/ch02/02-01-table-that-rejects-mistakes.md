---
title: "Lección 2.1. Una tabla que no acepta errores"
---

¿Cómo describimos un apoyo para que la base de datos rechace sola los datos incorrectos?

## Dónde nos quedamos

En el ordenador funciona un servidor PostgreSQL con PostGIS. Hablamos con él a través del cliente `psql`. En Terminal escribimos `psql -d nombre_de_la_base` y entramos: dentro escribimos SQL, que termina en `;`, y comandos del propio `psql`, que empiezan por `\`. `\q` nos devuelve a Terminal.

Tenemos la base de datos del proyecto, `spatial_sql`. Está vacía: no tiene tablas. Tenemos la carpeta `spatial-sql-lessons` y, dentro, la carpeta `ch01` con los archivos de las lecciones. Cada lección la escribimos en un archivo `.sql` y la ejecutamos con un solo comando, `psql -f`. La primera línea de ese archivo es `\set ON_ERROR_STOP on`: después del primer error, `psql` se detiene.

## Qué vamos a hacer

Hoy aparece en la base de datos la primera tabla: los apoyos de la línea de 400 kV de Puerto de Pajares.

Es fácil confundir una tabla de la base de datos con una hoja de Excel: tiene las mismas filas y columnas. La diferencia está en lo esencial. En una celda de la hoja se puede escribir cualquier cosa: un número, una palabra, nada, el mismo apoyo por segunda vez. La hoja no comprueba nada. Una columna de una tabla de la base de datos sabe desde el principio qué valores pueden vivir en ella, y la tabla sabe por qué columna se distinguen unas filas de otras. Son reglas, y el servidor las comprueba cada vez que se escribe algo. Una fila incorrecta, sencillamente, no la acepta.

El orden es este:

1. descargamos el archivo de los apoyos y miramos qué contiene;
2. para cada columna decidimos de qué clase son sus valores, es decir, elegimos el **tipo**;
3. decidimos por qué columna se distinguen los apoyos entre sí: es la **clave**;
4. escribimos la tabla en el archivo de la lección y lo ejecutamos;
5. escribimos en la tabla un apoyo real y después intentamos romper la tabla con filas incorrectas, para ver cómo las rechaza el servidor.

Para qué le sirve al proyecto. Todo lo que sabremos de cada vano (longitud, desnivel, municipio, bosque cercano) saldrá de la tabla de apoyos. Si en ella acaba una altura `29,6` con coma, que el servidor leería como texto, o un mismo apoyo dos veces, cada cálculo posterior heredará el error sin decir nada. Las reglas de la tabla son la primera línea de defensa: el error se detiene en la entrada y no aparece al cabo de un mes en un informe.

Hoy no vamos a cargar los 33 apoyos. La tarea de hoy son las reglas. Al final de la lección, la tabla quedará vacía y preparada.

## Datos de la lección

| Qué | Valor |
|---|---|
| Archivo | `towers.csv` del repositorio del libro: https://raw.githubusercontent.com/ElviraGD-lab/field-to-code-spatial-sql/main/data/towers.csv |
| Qué contiene | los apoyos de la línea de 400 kV de Puerto de Pajares, una fila por apoyo |
| Filas | 33 apoyos y una fila con los nombres de las columnas |
| Columnas | 8: `label`, `sections`, `x`, `y`, `ground_z_m`, `height_m`, `slope_deg`, `anchor_candidate` |
| Tamaño | 1764 bytes |
| De dónde viene | proyecto Pajares; la posición de los apoyos es de OpenStreetMap, comprobada con la ortofoto y el LiDAR del PNOA; las altitudes y las pendientes, del LiDAR del PNOA y del relieve MDT02 |
| Licencia | ODbL 1.0, © OpenStreetMap contributors; «PNOA cedido por © Instituto Geográfico Nacional»; «Obra derivada de MDT02-cob2 2015-2021 CC-BY 4.0 scne.es» |

Cómo usamos hoy el archivo: miramos sus columnas para elegir los tipos y tomamos los valores de tres apoyos, N06, N07 y N03, para las pruebas.

Las respuestas del servidor de la lección se han obtenido en nuestro Mac (PostgreSQL 18.7). En Windows y Linux son las mismas; donde los comandos cambian, se indica al lado.

## Paso 1. Descargamos el archivo de los apoyos

Los archivos de datos los guardaremos en la carpeta `data`, dentro de `spatial-sql-lessons`, junto a las carpetas de los capítulos. En Terminal (en VS Code, abajo), estando en `spatial-sql-lessons`:

```bash
mkdir -p data
curl -L -o data/towers.csv https://raw.githubusercontent.com/ElviraGD-lab/field-to-code-spatial-sql/main/data/towers.csv
```

- `mkdir -p data`: crear la carpeta `data`. `-p`, no quejarse si ya existe.
- `curl`: un programa que descarga un archivo desde una dirección de internet. En Mac está siempre; en Linux, casi siempre.
- `-L`: si el sitio dice «el archivo se ha mudado, ahora está en otra dirección», ir a la dirección nueva. GitHub lo hace a veces; sin `-L` descargaríamos, en lugar del archivo, una página corta con ese mensaje.
- `-o data/towers.csv`: dónde guardarlo y con qué nombre. `-o` es output. Sin él, `curl` volcaría el contenido del archivo directamente en Terminal.
- Lo último es la dirección del archivo.

En Windows, en PowerShell:

```powershell
mkdir data
curl.exe -L -o data/towers.csv https://raw.githubusercontent.com/ElviraGD-lab/field-to-code-spatial-sql/main/data/towers.csv
```

En Windows escribimos precisamente `curl.exe`, con la terminación. En PowerShell, `curl` a secas puede resultar ser otro comando: un alias de `Invoke-WebRequest`, que no tiene los parámetros `-L` y `-o`. `curl.exe` es el `curl` de verdad, y viene con Windows 10 y 11.

Si Linux responde `curl: command not found`, hay que instalar el programa. En Ubuntu y Debian:

```bash
sudo apt install curl
```

Mientras el archivo se descarga, `curl` dibuja una pequeña tabla con el avance de la descarga. Cuando la descarga ha terminado, en ella aparece:

En pantalla:

```text
  % Total    % Received % Xferd  Average Speed   Time    Time     Time  Current
                                 Dload  Upload   Total   Spent    Left  Speed
100  1764  100  1764    0     0    769      0  0:00:02  0:00:02 --:--:--   769
```

Lo importante aquí son los cuatro primeros números: `100` por ciento, `1764` bytes en total, `100` por ciento y `1764` bytes recibidos. El archivo ha llegado entero. La velocidad y el tiempo serán distintos para cada uno.

Ahora miramos qué hemos descargado. Las cuatro primeras líneas del archivo:

```bash
head -n 4 data/towers.csv
```

Respuesta:

```text
label,sections,x,y,ground_z_m,height_m,slope_deg,anchor_candidate
N01,N,274101.61,4766898.64,1124.15,28.6,7.5,false
N02,N,274178.44,4766662.48,1060.78,36.1,18.0,false
N03,N,274313.17,4766250.94,1067.22,29.3,25.2,true
```

`head` es «cabeza»: mostrar el principio del archivo. `-n 4`, cuatro líneas.

Y cuántas líneas tiene:

```bash
wc -l data/towers.csv
```

Respuesta:

```text
      34 data/towers.csv
```

`wc` es word count, «cuenta»; `-l` es lines, líneas. 34 líneas: una con los nombres de las columnas y 33 apoyos. Así debe ser.

En Windows, las mismas dos comprobaciones:

```powershell
Get-Content data/towers.csv -TotalCount 4
(Get-Content data/towers.csv).Count
```

`Get-Content` lee el archivo; `-TotalCount 4`, solo las cuatro primeras líneas. En la segunda línea, `.Count` dice cuántas líneas ha leído. Las respuestas son las mismas: las cuatro líneas de arriba y `34`.

Es un archivo en formato **CSV** (comma-separated values, «valores separados por comas»): texto normal, una línea por registro, valores separados por comas y, en la primera línea, los nombres de las columnas. Lo abre cualquier programa, desde el Bloc de notas hasta QGIS.

## Paso 2. Qué valores hay en cada columna

Recorremos las columnas y, para cada una, nos preguntamos: ¿de qué clase son los valores que contiene? De la respuesta depende el **tipo de la columna**: la regla que dice qué valores deja entrar el servidor.

| Columna | Ejemplo | Qué es | Tipo |
|---|---|---|---|
| `label` | `N06` | la etiqueta del apoyo | `text` |
| `sections` | `N` o `N,A,B,C` | el tramo de la línea en el que está el apoyo | `text` |
| `x` | `274442.13` | coordenada hacia el este, m (ETRS89 / UTM 30N, EPSG:25830) | `numeric` |
| `y` | `4765099.16` | coordenada hacia el norte, m | `numeric` |
| `ground_z_m` | `1139.27` | altitud del terreno en la base del apoyo sobre el nivel del mar, m | `numeric` |
| `height_m` | `78.9` | altura del propio apoyo, m | `numeric` |
| `slope_deg` | `10.8` | pendiente de la ladera bajo el apoyo, grados | `numeric` |
| `anchor_candidate` | `false` | si el apoyo puede ser de anclaje: sí o no | `boolean` |

Nos fijamos en los nombres de las columnas: la unidad de medida va en el propio nombre. `height_m` son metros; `slope_deg`, grados. El número 78,9 no dice por sí solo si son metros o pies; el nombre de la columna sí lo dice.

Ahora, cada uno de los tres tipos.

**`text`** es cualquier texto, de cualquier longitud. La etiqueta `N06` es texto: lleva una letra. `sections` también es texto: en la mayoría de las filas hay una sola letra, pero en dos apoyos aparece `N,A,B,C` y `S,A,B,C`. Esos dos apoyos están donde se juntan los tramos de la línea. De momento guardamos el valor tal como está escrito en el archivo, como una cadena de texto.

PostgreSQL tiene otros tipos para texto, por ejemplo `varchar(10)`: un texto de 10 caracteres como máximo. La documentación de PostgreSQL dice claramente que no hay diferencia de velocidad entre ellos y que, en la mayoría de los casos, conviene usar `text` o `varchar` [1]. Usamos `text`: no tenemos ningún motivo para limitar la longitud de la etiqueta.

**`numeric`** es un número, también con parte decimal, y se guarda **exacto**. Es una palabra importante. Hay otro tipo para números con decimales: `double precision`, un número de coma flotante. Es más rápido, pero muchos números los guarda de forma aproximada. Lo comprobamos nosotros mismos. Entramos en la base de datos:

```bash
psql -d spatial_sql
```

En Windows:

```powershell
psql -U postgres -d spatial_sql
```

En Linux:

```bash
sudo -u postgres psql -d spatial_sql
```

Y le pedimos al servidor que sume 0,1 y 0,2 dos veces: con números `numeric` y con números `double precision`.

```sql
SELECT 0.1 + 0.2 AS numeric_sum,
       0.1::double precision + 0.2::double precision AS float_sum;
```

- `SELECT`: «selecciona»; aquí, «calcula y muestra».
- `0.1 + 0.2`: un número escrito con punto el servidor lo toma por su cuenta como `numeric`.
- `::double precision`: «toma este número como de tipo `double precision`». El signo `::` convierte un valor a otro tipo.
- `AS numeric_sum`: el nombre de la columna en la respuesta. `AS` es «como», «con el nombre».

Respuesta:

```text
 numeric_sum |      float_sum      
-------------+---------------------
         0.3 | 0.30000000000000004
(1 row)
```

`numeric` ha dado exactamente 0,3. `double precision`, 0,30000000000000004: en él, el número 0,1 no se guarda exacto, sino como la fracción más próxima que sabe escribir el procesador. Para las coordenadas y las altitudes de los apoyos necesitamos precisión al centímetro, y queremos que en la base de datos esté exactamente el número que figura en el archivo. La documentación lo aconseja así: donde se necesita exactitud, usar `numeric` [2]. El precio, dicho con franqueza: los cálculos con `numeric` son bastante más lentos [2]. Para 33 apoyos no importa. Para millones de puntos LiDAR, la elección sería otra.

¿Por qué no números enteros, `integer`? Las altitudes, las pendientes y las coordenadas tienen parte decimal, e `integer` no la guarda.

Salimos de `psql`:

```sql
\q
```

**`boolean`** es un valor lógico: «sí» (`true`), «no» (`false`) o «desconocido» (vacío). En la columna `anchor_candidate` la pregunta es justo esa: si el apoyo puede ser de anclaje, es decir, estar donde la línea gira o termina y el conductor queda fijado sin juego.

## Paso 3. La clave: el apoyo se encuentra por su etiqueta

Una fila de una tabla de la base de datos no se encuentra por su número, sino por un valor. El orden de las filas en la tabla no significa nada: no existe «la sexta fila»; existe «la fila donde `label` es igual a `N06`». Para que esa dirección lleve siempre a una sola fila, hace falta una columna cuyos valores:

- no se repitan nunca;
- no estén nunca vacíos.

Esa columna se llama **clave primaria** (primary key). En nuestro caso es `label`: cada apoyo tiene su propia etiqueta, y todos los apoyos la tienen.

¿Por qué no las coordenadas? Las coordenadas de un apoyo pueden precisarse: hoy las hemos tomado de la ortofoto; mañana, de un levantamiento topográfico. La etiqueta seguirá siendo la misma. La clave tiene que ser algo que no cambie en el objeto.

Cuando declaremos `label` como clave primaria, el servidor vigilará él solo las dos condiciones. Ahora lo veremos.

## Paso 4. Escribimos el archivo de la lección

Creamos la carpeta del segundo capítulo:

```bash
mkdir -p ch02
```

En Windows:

```powershell
mkdir ch02
```

En VS Code, en la carpeta `ch02`, creamos el archivo `02_01_create_table.sql`: botón derecho sobre `ch02` → **New File…**. Escribimos en él:

```sql
-- Lesson 2.1. A table that will not accept a mistake

-- Stop at the first error
\set ON_ERROR_STOP on

-- Start from an empty table every time we run this file
DROP TABLE IF EXISTS towers;

-- One row per tower of the 400 kV line at Puerto de Pajares
-- x, y: ETRS89 / UTM zone 30N (EPSG:25830), metres
CREATE TABLE towers (
    label            text PRIMARY KEY,  -- tower label, e.g. N06; never repeated
    sections         text,              -- section(s) of the line: N, A, B, C, S
    x                numeric,           -- easting, m
    y                numeric,           -- northing, m
    ground_z_m       numeric,           -- ground elevation at the tower base, m
    height_m         numeric,           -- tower height, m
    slope_deg        numeric,           -- terrain slope under the tower, degrees
    anchor_candidate boolean            -- may be an anchor tower: true or false
);

-- The description of the new table
\d towers
```

Lo vemos línea por línea.

- `--`: comentario; el servidor se salta todo lo que va desde `--` hasta el final de la línea. Los comentarios los escribimos en inglés, como el código.
- `\set ON_ERROR_STOP on`: un comando de `psql`: si algún comando del archivo termina con un error, no seguir.
- `DROP TABLE IF EXISTS towers;`: borrar la tabla `towers` si existe. `DROP TABLE` es «borra la tabla»; `IF EXISTS`, «si existe»: si la tabla no existe, el servidor no se detiene con un error, solo escribe un aviso y sigue. Gracias a esta línea, el archivo se puede ejecutar tantas veces como queramos: cada vez la tabla se crea de nuevo, vacía. El precio también está claro: todo lo que hubiera en la tabla desaparece. Mientras la tabla es de prácticas y está vacía, es justo lo que necesitamos.
- `CREATE TABLE towers ( … );`: «crea la tabla `towers`». Entre paréntesis van las columnas, separadas por comas. Detrás de la última columna no hay coma. El comando termina con `;` después del paréntesis de cierre.
- Cada línea dentro de los paréntesis es una columna: primero el **nombre**, después el **tipo**. `label text` es la columna `label`, de tipo `text`.
- `PRIMARY KEY` detrás del tipo de `label`: esta columna es la clave primaria.
- El servidor no tiene en cuenta los espacios entre el nombre y el tipo: los hemos alineado para que los tipos queden en columna y se lean de un vistazo.
- `\d towers`: un comando de `psql`: «describe la tabla `towers`». `\d` es describe.

Guardamos: Cmd + S en Mac, Ctrl + S en Windows y Linux.

## Paso 5. Lo ejecutamos

En Terminal, estando en `spatial-sql-lessons`:

```bash
psql -d spatial_sql -f ch02/02_01_create_table.sql
```

En Windows:

```powershell
psql -U postgres -d spatial_sql -f ch02/02_01_create_table.sql
```

En Linux:

```bash
sudo -u postgres psql -d spatial_sql -f ch02/02_01_create_table.sql
```

Nos conectamos directamente a `spatial_sql`: la tabla tiene que vivir en la base de datos de nuestro proyecto.

Respuesta:

```text
psql:ch02/02_01_create_table.sql:7: NOTICE:  table "towers" does not exist, skipping
DROP TABLE
CREATE TABLE
                    Table "public.towers"
      Column      |  Type   | Collation | Nullable | Default 
------------------+---------+-----------+----------+---------
 label            | text    |           | not null | 
 sections         | text    |           |          | 
 x                | numeric |           |          | 
 y                | numeric |           |          | 
 ground_z_m       | numeric |           |          | 
 height_m         | numeric |           |          | 
 slope_deg        | numeric |           |          | 
 anchor_candidate | boolean |           |          | 
Indexes:
    "towers_pkey" PRIMARY KEY, btree (label)

```

Leemos la respuesta de arriba abajo.

- `NOTICE:  table "towers" does not exist, skipping`: un aviso, no un error: «la tabla `towers` no existe, me lo salto». Es la línea 7, `DROP TABLE IF EXISTS`. La tabla, efectivamente, todavía no existía. Un `NOTICE` no detiene el archivo, ni siquiera con `ON_ERROR_STOP`: solo lo detiene un `ERROR`.
- `DROP TABLE` y `CREATE TABLE`: el servidor confirma que ha ejecutado los dos comandos.
- `Table "public.towers"`: la tabla `towers` del esquema `public`. La dirección completa de una tabla es el esquema y el nombre, separados por un punto.
- Después vienen las columnas por orden, con sus tipos. Todo como lo hemos escrito.
- `Nullable`: si la columna puede estar vacía. En `label` aparece `not null`: «no puede estar vacía». Nosotros no lo hemos escrito: lo ha hecho `PRIMARY KEY`. En las demás columnas aquí no hay nada, es decir, se permiten valores vacíos.
- `Collation` y `Default` están vacías de momento. `Collation` son las reglas para comparar texto (por ejemplo, cómo ordenar las letras); `Default`, el valor que el servidor pone por su cuenta si no le damos ninguno. Ahora no los necesitamos.
- `Indexes: "towers_pkey" PRIMARY KEY, btree (label)`: para la clave, el servidor ha creado un índice llamado `towers_pkey`: el nombre de la tabla y `pkey`, primary key. Con este índice, el servidor encuentra rápido una fila por su etiqueta y comprueba igual de rápido si ya existe. `btree` es el tipo de índice; qué es, ahora no necesitamos saberlo.

La primera tabla de nuestra base de datos ya existe. Tiene 8 columnas y ninguna fila.

## Paso 6. El primer apoyo, según las reglas

Ahora escribimos en la tabla un apoyo real. Las pruebas las hacemos a mano, comando a comando: no hace falta guardarlas en un archivo. Entramos en la base de datos:

```bash
psql -d spatial_sql
```

En Windows, `psql -U postgres -d spatial_sql`; en Linux, `sudo -u postgres psql -d spatial_sql`, como en el paso 2.

Tomamos el apoyo N06 del archivo: `N06,N,274442.13,4765099.16,1139.27,78.9,10.8,false`. Lo escribimos con el comando `INSERT`:

```sql
INSERT INTO towers (label, sections, x, y, ground_z_m, height_m, slope_deg, anchor_candidate)
VALUES ('N06', 'N', 274442.13, 4765099.16, 1139.27, 78.9, 10.8, false);
```

- `INSERT INTO towers`: «inserta en la tabla `towers`». `INSERT` es el comando que añade filas.
- `(label, sections, …)`: en qué columnas ponemos los valores, por orden.
- `VALUES ( … )`: los propios valores, en el mismo orden que las columnas: el primer valor va a `label`, el segundo a `sections`, y así sucesivamente.
- El texto va entre comillas simples: `'N06'`, `'N'`. Los números y `false`, sin comillas.
- `;` al final: el comando ha terminado. Lo hemos escrito en dos líneas para que sea cómodo de leer. El servidor espera el `;` y no ejecuta el comando hasta verlo.

Respuesta:

```text
INSERT 0 1
```

El último número es cuántas filas se han escrito: 1. El `0` del medio es un resto de una antigua función de PostgreSQL; hoy siempre es 0.

Miramos la tabla:

```sql
SELECT * FROM towers;
```

`*` significa «todas las columnas».

Respuesta:

```text
 label | sections |     x     |     y      | ground_z_m | height_m | slope_deg | anchor_candidate 
-------+----------+-----------+------------+------------+----------+-----------+------------------
 N06   | N        | 274442.13 | 4765099.16 |    1139.27 |     78.9 |      10.8 | f
(1 row)
```

El apoyo está en su sitio. Los números son exactamente los del archivo. `false` lo muestra `psql` abreviado: `f` (y `true`, `t`).

## Paso 7. Intentamos romper la tabla

Ahora, lo principal. Intentamos escribir en la tabla lo que no debería estar en ella y miramos qué responde el servidor. Cada prueba es un comando en `psql`.

**Una palabra en lugar de un número.** El apoyo N07, pero en la altura, en lugar de 29,6, la palabra `'high'`:

```sql
INSERT INTO towers (label, sections, x, y, ground_z_m, height_m, slope_deg, anchor_candidate)
VALUES ('N07', 'N', 274607.71, 4764577.31, 1252.19, 'high', 9.2, true);
```

Respuesta:

```text
ERROR:  invalid input syntax for type numeric: "high"
LINE 2: ...LUES ('N07', 'N', 274607.71, 4764577.31, 1252.19, 'high', 9....
                                                             ^
```

- `ERROR:  invalid input syntax for type numeric: "high"`: «"high" no se puede leer como un número de tipo `numeric`».
- `LINE 2:`: en la segunda línea del comando. La línea es larga y `psql` solo ha mostrado un trozo: los puntos suspensivos significan «aquí hay más texto».
- `^`: la flecha debajo del sitio donde ha tropezado el servidor: debajo de `'high'`.

La fila no se ha escrito: ni N07 ni una parte de ella. El servidor acepta una fila entera o no la acepta en absoluto.

**Un número con coma.** Esta prueba es de la vida real. En España, como en casi toda la Europa continental, la parte decimal se separa con coma: `29,6`. Excel con la configuración española guarda así los números en CSV. Probamos:

```sql
INSERT INTO towers (label, sections, x, y, ground_z_m, height_m, slope_deg, anchor_candidate)
VALUES ('N07', 'N', 274607.71, 4764577.31, 1252.19, '29,6', 9.2, true);
```

Respuesta:

```text
ERROR:  invalid input syntax for type numeric: "29,6"
LINE 2: ...LUES ('N07', 'N', 274607.71, 4764577.31, 1252.19, '29,6', 9....
                                                             ^
```

El servidor solo lee los números con punto: `29.6`. Con coma, para él es texto, y no lo deja entrar en una columna de números. Si la columna fuera `text`, `29,6` entraría sin decir nada en la base de datos, y al cabo de un mes la suma de las alturas acabaría en el error «no se puede sumar texto», o peor aún: alguien convertiría ese texto en número y perdería la parte decimal.

**Un segundo N06.** El apoyo N06 ya existe. Lo escribimos otra vez:

```sql
INSERT INTO towers (label, sections, x, y, ground_z_m, height_m, slope_deg, anchor_candidate)
VALUES ('N06', 'N', 274442.13, 4765099.16, 1139.27, 78.9, 10.8, false);
```

Respuesta:

```text
ERROR:  duplicate key value violates unique constraint "towers_pkey"
DETAIL:  Key (label)=(N06) already exists.
```

- `duplicate key value violates unique constraint "towers_pkey"`: «un valor de clave repetido incumple la regla de unicidad `towers_pkey`». Es el mismo índice de la clave que vimos en `\d towers`.
- `DETAIL:  Key (label)=(N06) already exists.`: el detalle: la clave `label` con el valor `N06` ya existe.

Una regla de la base de datos se llama **restricción** (constraint). La clave primaria es una restricción: «los valores no se repiten y no están vacíos».

**Un apoyo sin etiqueta.** Escribimos un apoyo sin nombrar `label` en absoluto:

```sql
INSERT INTO towers (sections, x, y, ground_z_m, height_m, slope_deg, anchor_candidate)
VALUES ('N', 274607.71, 4764577.31, 1252.19, 29.6, 9.2, true);
```

Respuesta:

```text
ERROR:  null value in column "label" of relation "towers" violates not-null constraint
DETAIL:  Failing row contains (null, N, 274607.71, 4764577.31, 1252.19, 29.6, 9.2, t).
```

- `null value in column "label"`: en la columna `label` hay un valor vacío. En una base de datos, el valor vacío se llama **NULL**: «no hay valor, es desconocido». No es un cero ni un texto vacío.
- `violates not-null constraint`: incumple la restricción «no vacío» que puso la clave primaria.
- `DETAIL: Failing row contains (null, N, …)`: la fila que no ha pasado. En primer lugar está `null`: no hay etiqueta.

**«Quizás» en lugar de «sí» o «no».**

```sql
INSERT INTO towers (label, sections, x, y, ground_z_m, height_m, slope_deg, anchor_candidate)
VALUES ('N07', 'N', 274607.71, 4764577.31, 1252.19, 29.6, 9.2, 'maybe');
```

Respuesta:

```text
ERROR:  invalid input syntax for type boolean: "maybe"
LINE 2: ...', 'N', 274607.71, 4764577.31, 1252.19, 29.6, 9.2, 'maybe');
                                                              ^
```

En una columna `boolean` hay tres posibilidades: sí, no y NULL. «Quizás» no es una de ellas.

Cinco pruebas, cinco rechazos. Ahora vemos dónde acaban las reglas. Dos pruebas que el servidor **sí aceptará**.

**`'yes'` en lugar de `true`:**

```sql
INSERT INTO towers (label, sections, x, y, ground_z_m, height_m, slope_deg, anchor_candidate)
VALUES ('N07', 'N', 274607.71, 4764577.31, 1252.19, 29.6, 9.2, 'yes');
```

Respuesta:

```text
INSERT 0 1
```

No es un error del servidor, sino una regla suya: para «sí» entiende `true`, `yes`, `on` y `1`; para «no», `false`, `no`, `off` y `0`, en mayúsculas o en minúsculas [3]. Lo que ha escrito, claro, no es la palabra `yes`, sino el valor «sí».

**`n06` en minúsculas:**

```sql
INSERT INTO towers (label, sections, x, y, ground_z_m, height_m, slope_deg, anchor_candidate)
VALUES ('n06', 'N', 274442.13, 4765099.16, 1139.27, 78.9, 10.8, false);
```

Respuesta:

```text
INSERT 0 1
```

Esto sí es un error en los datos, y el servidor lo ha dejado pasar. Para él, `N06` y `n06` son textos distintos y, por tanto, claves distintas. Miramos qué hay ahora en la tabla:

```sql
SELECT label, height_m, anchor_candidate FROM towers;
```

Respuesta:

```text
 label | height_m | anchor_candidate 
-------+----------+------------------
 N06   |     78.9 | f
 N07   |     29.6 | t
 n06   |     78.9 | f
(3 rows)
```

Ahora tenemos el apoyo N06 dos veces, con dos etiquetas. El tipo y la clave comprueban lo que les hemos encargado: que el valor sea un número y que la etiqueta no se repita letra por letra. Que la etiqueta debe ir en mayúsculas, el servidor no lo sabe. Esas reglas también se pueden escribir en la tabla, pero el tipo y la clave no las dan. De aquí sale una lección para todo el libro: la base de datos comprueba exactamente lo que le hemos encargado, y nada más.

Salimos:

```sql
\q
```

## Paso 8. La tabla, limpia otra vez

En la tabla hay tres filas de prueba. Necesitamos la tabla limpia. Para eso está en el archivo `DROP TABLE IF EXISTS`: ejecutamos el archivo otra vez.

```bash
psql -d spatial_sql -f ch02/02_01_create_table.sql
```

En Windows y Linux, los mismos comandos que en el paso 5.

Respuesta:

```text
DROP TABLE
CREATE TABLE
                    Table "public.towers"
      Column      |  Type   | Collation | Nullable | Default 
------------------+---------+-----------+----------+---------
 label            | text    |           | not null | 
 sections         | text    |           |          | 
 x                | numeric |           |          | 
 y                | numeric |           |          | 
 ground_z_m       | numeric |           |          | 
 height_m         | numeric |           |          | 
 slope_deg        | numeric |           |          | 
 anchor_candidate | boolean |           |          | 
Indexes:
    "towers_pkey" PRIMARY KEY, btree (label)

```

Ya no aparece el aviso `NOTICE`: esta vez la tabla existía, y `DROP TABLE` la ha borrado junto con las filas de prueba. Comprobamos que la tabla está vacía con un solo comando, sin entrar en `psql`:

```bash
psql -d spatial_sql -c "SELECT count(*) FROM towers;"
```

En Windows, `psql -U postgres -d spatial_sql -c "SELECT count(*) FROM towers;"`; en Linux, `sudo -u postgres psql -d spatial_sql -c "SELECT count(*) FROM towers;"`.

- `-c "…"`: ejecutar un solo comando, el que va entre comillas, y salir. `-c` es command.
- `count(*)`: contar las filas.

Respuesta:

```text
 count 
-------
     0
(1 row)
```

Cero filas. La tabla está preparada para recibir 33 apoyos, y entre ellos no aceptará ni una palabra en la columna de la altura, ni un número con coma, ni un segundo apoyo con la misma etiqueta.

## Dato curioso

En 2016, un grupo de genetistas dirigido por Mark Ziemann revisó los materiales complementarios de los artículos de 18 revistas científicas publicados entre 2005 y 2015: tablas de Excel con listas de genes [4]. Excel decide por defecto, por su cuenta, qué hay en cada celda. El nombre del gen SEPT2 lo tomaba por una fecha, el 2 de septiembre, y lo guardaba como fecha. Encontraron errores en 704 artículos de los 3597 que tenían listas de genes: aproximadamente uno de cada cinco. En 2021, Ziemann y otros coautores repitieron la revisión con más artículos: los errores aparecieron ya en el 30,9 % de ellos [5].

Es justo lo contrario de lo que hemos hecho hoy. La hoja de Excel adivina el tipo de cada celda por separado y corrige los datos sin decir nada. La columna de la base de datos conoce su tipo de antemano: un valor que no le corresponde no lo corrige, sino que lo rechaza y dice por qué.

## Trucos de programador

- **`\d nombre_tabla` es lo primero que hacemos con una tabla desconocida.** En un segundo se ven las columnas, los tipos, qué puede estar vacío y cuál es la clave.
- **Las unidades, en el nombre de la columna.** `height_m`, `slope_deg`, `ground_z_m`. Dentro de medio año nadie recordará en qué está la pendiente, pero el nombre lo dirá.
- **`numeric` o `double precision`.** Donde importa el número exacto (coordenadas, altitudes, dinero), `numeric`. Donde hay millones de números y lo que importa es la velocidad y no la última cifra, `double precision`.
- **Antes de cargar un CSV, miramos el separador decimal.** Con `head` en Mac y Linux, con `Get-Content` en Windows: si los números llevan coma y no punto, primero hay que poner el archivo en orden.
- **`DROP TABLE IF EXISTS`, solo en archivos de prácticas y de montaje.** Donde la tabla tiene datos reales, esa línea al principio del archivo los borrará cada vez que lo ejecutemos.

## Términos nuevos

| En español | English | Qué es |
|---|---|---|
| tipo de datos | data type | la regla que dice qué valores puede guardar una columna: texto, número, «sí / no» |
| `text` | text | un texto de cualquier longitud |
| `numeric` | numeric | un número exacto con parte decimal |
| `double precision` | double precision | un número de coma flotante: rápido, pero muchos valores los guarda de forma aproximada |
| `boolean` | boolean | un valor lógico: `true`, `false` o NULL |
| clave primaria | primary key | la columna cuyos valores no se repiten ni están vacíos; con ella se encuentra una fila |
| restricción | constraint | una regla de la tabla que el servidor comprueba cada vez que se escribe algo |
| NULL | NULL | «no hay valor, es desconocido»; no es un cero ni un texto vacío |
| CSV | CSV, comma-separated values | un archivo de texto: una línea por registro, valores separados por comas |
| `CREATE TABLE` | CREATE TABLE | el comando para crear una tabla con columnas y reglas |
| `DROP TABLE IF EXISTS` | DROP TABLE IF EXISTS | el comando para borrar una tabla si existe; si no existe, solo un aviso |
| `INSERT` | INSERT | el comando para añadir una fila a una tabla |
| aviso | notice | un mensaje del servidor que, a diferencia de un error, no detiene el trabajo |

## Errores posibles

**Una coma de más después de la última columna.** Si en `CREATE TABLE` ponemos una coma también después de la última columna (`anchor_candidate boolean,`), el servidor espera otra columna y, en su lugar, ve un paréntesis:

```text
psql:ch02/02_01_create_table.sql:7: NOTICE:  table "towers" does not exist, skipping
DROP TABLE
psql:ch02/02_01_create_table.sql:20: ERROR:  syntax error at or near ")"
LINE 10: );
         ^
```

`DROP TABLE` se ha ejecutado y `CREATE TABLE`, no. `syntax error at or near ")"`: «error de escritura junto a `)`». Hay dos números de línea y cuentan de forma distinta. `:20:` es la línea del archivo: `psql` indica la línea donde termina el comando, es decir, `);`. `LINE 10:` es la línea dentro del propio comando `CREATE TABLE`, contando desde su primera línea. La flecha está debajo del paréntesis, pero la causa está en la línea de encima: ahí sobra una coma. La quitamos, guardamos y lo ejecutamos de nuevo.

**La tabla ya existe.** Si quitamos del archivo dos líneas (el comentario `-- Start from an empty table every time we run this file` y `DROP TABLE IF EXISTS towers;`), la primera ejecución funciona y la segunda se detiene:

```text
psql:ch02/02_01_create_table.sql:18: ERROR:  relation "towers" already exists
```

La línea 18 es `);`, donde en ese archivo termina `CREATE TABLE`. `relation` es como llama el servidor a las tablas. La tabla `towers` ya existe y no se puede crear otra con el mismo nombre. La solución es justo esa primera línea, `DROP TABLE IF EXISTS towers;`.

**La tabla se ha creado en otra base de datos.** Si ejecutamos el archivo con `-d postgres` en lugar de `-d spatial_sql`, la tabla `towers` aparecerá en la base de datos `postgres`. No habrá error, pero la tabla no estará en la base de datos del proyecto. Por eso miramos el `-d` del comando de ejecución. Si ha pasado, borramos la tabla sobrante en `postgres` con el comando `DROP TABLE towers;` y ejecutamos el archivo con la base de datos correcta.

**Errata en el nombre de la base de datos:**

```text
psql: error: connection to server on socket "/tmp/.s.PGSQL.5432" failed: FATAL:  database "spatial_sq" does not exist
```

La base de datos `spatial_sq` no existe: al nombre le falta una letra. Comprobamos qué hemos escrito detrás de `-d`.

**`curl` en Windows no entiende `-L`.** Si en PowerShell escribimos `curl` sin `.exe`, puede responder no `curl`, sino `Invoke-WebRequest`, que dirá que no conoce el parámetro `L`. Escribimos `curl.exe`.

**En la tabla hay «un apoyo de más».** Si un apoyo se ha escrito con la etiqueta en minúsculas, como `n06`, el servidor no lo notará: para él es una etiqueta nueva. Las etiquetas se escriben tal como están en el archivo.

## Lo que ya sabemos hacer

- Elegir el tipo de una columna según los valores que contiene: `text`, `numeric`, `boolean`.
- Crear una tabla con un archivo: `CREATE TABLE` con tipos y clave primaria y, al principio, `DROP TABLE IF EXISTS`, para poder ejecutar el archivo de nuevo.
- Leer la descripción de una tabla con `\d`: columnas, tipos, qué no puede estar vacío, la clave.
- Escribir una fila con el comando `INSERT` y leer la respuesta del servidor a una fila incorrecta: dónde está el error y por qué.

En la base de datos `spatial_sql` hay ahora una tabla, `towers`: 8 columnas, la clave `label` y, de momento, ninguna fila. A la ficha del vano la lección no le ha añadido nada. A la confianza en los datos, en cambio, le ha añadido una regla: una palabra o un número con coma en una columna de números, un segundo apoyo con la misma etiqueta y un apoyo sin etiqueta no entrarán en la base de datos.

## Con tus datos

Toma una tabla tuya de puntos: sondeos, estacas, postes, árboles de una parcela de muestreo.

1. Apunta las columnas y, para cada una, pregúntate qué contiene: ¿texto, un número exacto, «sí / no»? Ese será el tipo.
2. Busca la columna que es distinta en cada punto y que está siempre: el número del sondeo, el número de la estaca. Esa es la clave. Si no existe una columna así, conviene crearla.
3. En `ch02` crea el archivo `02_01_my_points.sql` siguiendo el modelo de la lección, con la tabla `my_points` y tus columnas. Ejecútalo con `-d spatial_sql`.
4. Escribe una fila real y después intenta escribir en una columna de números un valor tuyo con coma y una segunda fila con la misma clave. El servidor debe responder con los mismos errores que en el paso 7.

## Tres preguntas para pensar

**1. En un archivo CSV todos los valores son simple texto. ¿Por qué no hemos hecho todas las columnas de tipo `text`? Así no se rompería nada.**

:::{dropdown} Respuesta
Justo por eso. En una columna `text` cabe todo: `78.9`, `29,6` y `high`. Un error en los datos entraría en la base de datos sin decir nada y aparecería más tarde, al sumar o comparar las alturas. El tipo `numeric` lo detiene en la entrada y dice qué valor es incorrecto y dónde. El tipo no es un formato de presentación, sino una regla.
:::

**2. El segundo `N06` no ha pasado, y `n06` sí. ¿Qué nos dice esto sobre lo que comprueba exactamente la clave primaria?**

:::{dropdown} Respuesta
La clave comprueba que el valor no se repita letra por letra y que no esté vacío. No sabe que `n06` y `N06` son el mismo apoyo escrito de dos maneras. El significado de los datos lo conocemos nosotros, no el servidor. Por eso la clave es la primera línea de defensa, pero no la última.
:::

**3. ¿Para qué empieza el archivo de la lección con `DROP TABLE IF EXISTS towers;` y cuándo es peligrosa esa línea?**

:::{dropdown} Respuesta
Para poder ejecutar el archivo tantas veces como queramos: la tabla se crea de nuevo cada vez y obtenemos siempre el mismo estado de la base de datos. Es peligrosa donde la tabla tiene datos reales: cada ejecución de ese archivo los borrará. En un archivo de prácticas y en un archivo que monta la base de datos desde cero a partir de los archivos de origen está en su sitio; en una base de datos de trabajo, no.
:::

## Tres ejercicios

**1. Escribe en la tabla el apoyo N03 del archivo (`N03,N,274313.17,4766250.94,1067.22,29.3,25.2,true`). Después intenta escribir un apoyo con la etiqueta `X01` y la pendiente `'25.2 deg'`, nombrando solo esas dos columnas. ¿Qué responderá el servidor y por qué?**

:::{dropdown} Respuesta
En `psql`, en la base de datos `spatial_sql`:

```sql
INSERT INTO towers (label, sections, x, y, ground_z_m, height_m, slope_deg, anchor_candidate)
VALUES ('N03', 'N', 274313.17, 4766250.94, 1067.22, 29.3, 25.2, true);
```

Respuesta:

```text
INSERT 0 1
```

La segunda prueba:

```sql
INSERT INTO towers (label, slope_deg) VALUES ('X01', '25.2 deg');
```

Respuesta:

```text
ERROR:  invalid input syntax for type numeric: "25.2 deg"
LINE 1: ...ERT INTO towers (label, slope_deg) VALUES ('X01', '25.2 deg'...
                                                             ^
```

`'25.2 deg'` no es un número: lleva la unidad de medida. Las unidades viven en el nombre de la columna (`slope_deg`), y en la columna solo va el número. Las demás columnas no las hemos nombrado, y el servidor las habría dejado vacías, con NULL: a ellas se les permite. La fila no ha pasado solo por la pendiente.
:::

**2. ¿Qué altura tiene el apoyo N03? Responde con una consulta.**

:::{dropdown} Respuesta

```sql
SELECT height_m FROM towers WHERE label = 'N03';
```

Respuesta:

```text
 height_m 
----------
     29.3
(1 row)
```

`SELECT`, qué columna mostrar; `FROM`, de qué tabla; `WHERE`, qué fila: aquella en la que la etiqueta es igual a `N03`. La etiqueta va entre comillas simples porque es texto. Si todavía no has escrito el apoyo N03 (ejercicio 1), la respuesta será `(0 rows)`: no hay error, pero tampoco hay esa fila.
:::

**3. ¿Qué tablas hay en la base de datos `spatial_sql`? Responde con un comando de `psql`, no con una consulta SQL.**

:::{dropdown} Respuesta

```sql
\dt
```

Respuesta:

```text
         List of tables
 Schema |  Name  | Type  | Owner 
--------+--------+-------+-------
 public | towers | table | admin
(1 row)
```

`\dt` es describe tables, «muestra las tablas». Tenemos una sola tabla, `towers`, en el esquema `public`. `Owner` es quién la ha creado: en nuestro Mac, el usuario `admin`; en tu caso, tu nombre de usuario o `postgres`.

Después de los ejercicios, en la tabla está N03. Para dejar la tabla vacía de nuevo, ejecutamos otra vez el archivo de la lección, como en el paso 8.
:::

## Fuentes

1. PostgreSQL 18 Documentation, 8.3. Character Types (la recomendación sobre `text`, `varchar` y `char`) — https://www.postgresql.org/docs/18/datatype-character.html (comprobado el 04.12.2026).
2. PostgreSQL 18 Documentation, 8.1. Numeric Types (`numeric`, tipo exacto; `real` y `double precision`, aproximados; velocidad) — https://www.postgresql.org/docs/18/datatype-numeric.html (comprobado el 04.12.2026).
3. PostgreSQL 18 Documentation, 8.6. Boolean Type — https://www.postgresql.org/docs/18/datatype-boolean.html (comprobado el 04.12.2026).
4. Ziemann M., Eren Y., El-Osta A. (2016). Gene name errors are widespread in the scientific literature. *Genome Biology* 17:177. https://doi.org/10.1186/s13059-016-1044-7
5. Abeysooriya M., Soria M., Kasu M. S., Ziemann M. (2021). Gene name errors: Lessons not learned. *PLOS Computational Biology* 17(7): e1008984. https://doi.org/10.1371/journal.pcbi.1008984
6. PostgreSQL 18 Documentation: 5.1. Table Basics — https://www.postgresql.org/docs/18/ddl-basics.html ; 5.5. Constraints — https://www.postgresql.org/docs/18/ddl-constraints.html ; CREATE TABLE — https://www.postgresql.org/docs/18/sql-createtable.html ; INSERT — https://www.postgresql.org/docs/18/sql-insert.html
7. CS50's Introduction to Databases with SQL, Lecture 2: Designing (tipos de datos, `CREATE TABLE`, restricciones) — https://cs50.harvard.edu/sql/notes/2/
8. Microsoft, «Tar and Curl Come to Windows!» (curl incluido en Windows 10 desde la compilación 17063) — https://devblogs.microsoft.com/commandline/tar-and-curl-come-to-windows/

Datos de los apoyos: proyecto Pajares; contienen información de OpenStreetMap, © OpenStreetMap contributors (ODbL 1.0); «PNOA cedido por © Instituto Geográfico Nacional»; «Obra derivada de MDT02-cob2 2015-2021 CC-BY 4.0 scne.es».
