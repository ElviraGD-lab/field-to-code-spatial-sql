---
title: "Lección 1.1. Cómo funciona PostgreSQL"
---

(es-ch01-l01-lesson)=
## Dónde lo dejamos

Tenemos una pregunta: qué vanos de las líneas del Puerto de Pajares están más amenazados por el bosque y los incendios. Y tenemos los primeros datos del proyecto: la tabla de apoyos de las líneas de 400 kV, en un archivo CSV, con 33 filas, una por apoyo. Lo que todavía no tenemos es una base de datos.

## Qué queremos saber

**La idea principal de la lección: una base de datos no se abre como un archivo, se le pregunta. Los datos los guarda un programa servidor, y ese programa responde a cualquiera que le haga una pregunta.**

La pregunta del ingeniero: ¿de qué partes se compone PostgreSQL y en qué lugar de su interior va a vivir nuestra tabla de apoyos?

Nuestra hipótesis. Anotamos en una frase en qué se diferencia una base de datos de una carpeta llena de archivos CSV. Al final de la lección lo comparamos.

El plan:

1. quién guarda los datos y quién hace las preguntas;
2. dónde está la tabla dentro del servidor;
3. cómo son una pregunta y su respuesta.

## Datos de partida

| Qué | Dónde | De dónde sale |
|---|---|---|
| Tabla de apoyos: etiqueta del apoyo `label`, tramos de línea `lines`, altura del apoyo en metros `height_m` y cinco columnas más | archivo `data/towers.csv` en la carpeta del libro, 33 filas | proyecto Pajares: apoyos de OpenStreetMap (© colaboradores de OpenStreetMap, ODbL 1.0), alturas a partir del LiDAR PNOA («PNOA cedido por © Instituto Geográfico Nacional», CC BY 4.0) |

En esta lección todavía no cargamos el archivo. Solo vemos adónde va a ir.

## Paso 1. Quién guarda los datos y quién hace las preguntas

Un archivo CSV está en el disco y no hace nada por sí mismo. Lo abre un programa, por ejemplo QGIS: lo lee entero y lo cierra.

PostgreSQL funciona de otra manera. Es un programa **servidor**: se arranca una vez y a partir de ahí sigue funcionando en segundo plano. Es él quien guarda los datos, los vigila y responde a las preguntas. Nosotros no tocamos directamente sus archivos.

El servidor escucha en una «puerta» con número. Esa puerta se llama **puerto**, y en PostgreSQL suele ser el **5432**. Quien quiere preguntar algo llama a esa puerta.

El programa que llama al servidor se llama **cliente**. Vamos a usar varios:

- **psql**: el cliente de texto que usamos en el Terminal. Es con el que más trabajamos;
- **QGIS**: enseña en el mapa las tablas de la base de datos;
- **Python**: lee las tablas de la base de datos dentro de un programa.

Todos los clientes hablan con el servidor en el mismo idioma: **SQL**. La conversación siempre es la misma:

```
cliente (psql)  ──  pregunta en SQL  ──►  servidor PostgreSQL (puerto 5432)
cliente (psql)  ◄──  respuesta: tabla  ──  servidor PostgreSQL
```

**Por eso QGIS, psql y un programa en Python pueden ver los mismos apoyos a la vez, y todos ven exactamente lo mismo.**

## Paso 2. Dónde está la tabla dentro del servidor

Dentro del servidor todo va encajado, una cosa dentro de otra. Repartimos nuestros apoyos por niveles:

```
servidor PostgreSQL        (un programa en el ordenador)
└── base spatial_sql       (una base por proyecto)
    └── esquema public     (carpeta dentro de la base)
        └── tabla towers   (apoyos)
            ├── fila: N01 | N | 28.6
            ├── fila: N02 | N | 36.1
            └── ... 33 filas en total
```

Lo recorremos de arriba abajo:

1. **Servidor.** Un solo programa. En un servidor pueden vivir muchas bases de datos.
2. **Base de datos** (database). Un mundo aparte: las tablas de una base no ven las tablas de otra. Para el proyecto vamos a crear la base `spatial_sql`.
3. **Esquema** (schema). Una carpeta dentro de la base de datos. Toda base nueva trae ya el esquema `public`, y trabajamos en él.
4. **Tabla** (table). Un conjunto de filas del mismo tipo: los apoyos por un lado, los vanos por otro.
5. **Fila y columna.** Una fila es un apoyo. Una columna es una característica de todos los apoyos, por ejemplo la altura. Cada columna tiene un **tipo**, y el servidor no nos deja meter la palabra «alto» en la columna de la altura. En un archivo CSV se puede escribir cualquier cosa.

La dirección completa de una tabla se escribe con un punto: `public.towers`. Se parece a la ruta de un archivo: primero la carpeta y luego el nombre.

Y ya que estamos, PostGIS. Es una **extensión** (extension): un complemento que enseña al servidor a entender la geometría. Sin PostGIS, una columna guarda números y texto. Con PostGIS, también puede guardar el punto de un apoyo o la línea de un vano. PostGIS no es un programa aparte ni un servidor aparte: se activa dentro de la base de datos con un solo comando, `CREATE EXTENSION postgis`.

## Paso 3. Cómo son una pregunta y su respuesta

Todavía no tenemos servidor, así que en esta lección no ejecutamos nada. Solo leemos cómo es una conversación en psql. No hace falta memorizar nada.

La pregunta: ¿qué apoyos miden más de 35 metros?

```sql
SELECT label, height_m
FROM towers
WHERE height_m > 35;
```

Lo leemos línea a línea:

- `SELECT label, height_m`: «muéstrame las columnas etiqueta y altura». SELECT significa «seleccionar»;
- `FROM towers`: «de la tabla de apoyos». FROM significa «de»;
- `WHERE height_m > 35;`: «solo las filas en las que la altura pasa de 35 metros». WHERE significa «donde». El punto y coma significa «pregunta terminada».

Con nuestros datos, la respuesta del servidor es una tabla de 10 filas. Este es el principio:

```
 label | height_m
-------+----------
 N02   |     36.1
 N06   |     78.9
 A02   |     36.1
```

El servidor nos ha devuelto una tabla, y nadie ha abierto ningún archivo.

`SELECT` solo mira: después de ejecutarlo, los datos siguen igual. Pero hay comandos que sí cambian algo:

- `CREATE TABLE` crea una tabla;
- `INSERT`, `UPDATE` y `DELETE` añaden, corrigen y borran filas;
- `GRANT` decide quién puede hacer qué.

En la documentación, estos grupos tienen nombres en siglas (DDL, DML y otros). No hace falta aprendérselos. Lo importante es coger una costumbre: antes de ejecutar un comando, preguntarnos si cambia algo.

## Qué ha salido

- Los datos viven dentro del **servidor**, y las preguntas las hacemos a través de un **cliente**.
- El orden de los niveles es este: servidor → base de datos → esquema → tabla → fila y columna.
- Nuestra futura tabla es `public.towers`, en la base `spatial_sql`.

Comparamos con nuestra hipótesis. La diferencia principal con una carpeta de archivos CSV es esta: una base de datos es un programa en marcha que guarda los datos por sí mismo, comprueba los tipos y responde a muchos clientes a la vez.

## Si algo no queda claro

- **«¿El servidor es otro ordenador?»** No, es un programa. Puede funcionar en nuestro propio ordenador, y así lo vamos a tener. En una empresa el servidor suele estar en una máquina aparte, pero funciona igual.
- **«¿Esquema y base de datos son lo mismo?»** No. Un esquema es una carpeta dentro de una base de datos. Desde una base podemos leer tablas de distintos esquemas, pero no podemos leer así las tablas de otra base.

:::{admonition} Tus datos
Para nuestro propio proyecto sirve cualquier tabla en la que cada fila sea un objeto: apoyos, pozos, puntos de observación, parcelas. Merece la pena apuntar antes sus columnas y pensar qué hay en cada una: un número, un texto o un «sí / no».
:::

## Resumen

**Conceptos:** servidor, cliente, puerto 5432, base de datos, esquema `public`, tabla, fila, columna, tipo de columna, extensión PostGIS; comandos que preguntan y comandos que cambian.

**Código:** `SELECT … FROM … WHERE …;`, de momento solo leído.

**Lo esencial:** no abrimos los datos, le preguntamos al servidor.

## Preguntas para un ingeniero

1. *Un compañero ha abierto la tabla de apoyos en QGIS, y nosotros la estamos mirando en psql al mismo tiempo. ¿Estamos viendo copias distintas?*

   :::{dropdown} Respuesta

   No. Los dos clientes preguntan al mismo servidor, así que ven las mismas filas.
   :::

2. *¿Por qué el servidor no nos deja escribir «alto» en la columna de la altura?*

   :::{dropdown} Respuesta

   Porque la columna tiene un tipo (número), y el servidor comprueba cada valor. Así los datos quedan protegidos de errores que en un CSV pasan sin que nadie se dé cuenta.
   :::

## Ejercicios

1. **Recordar.** Ordenamos los cinco niveles de mayor a menor: tabla, servidor, fila, base de datos, esquema.

2. **Escribir una consulta.** La tabla `towers` tiene una columna `slope_deg`: la pendiente del terreno bajo el apoyo, en grados. Escribimos en papel una consulta que muestre la etiqueta y la pendiente de los apoyos con más de 20 grados de pendiente. Todavía no tenemos dónde ejecutarla, así que comparamos el texto.

3. **Recordar lo anterior.** ¿Por qué no podemos usar sin comprobarlas las detecciones de incendio del archivo FIRMS?

[Respuestas](#es-ch01-l01)

## La pregunta abierta

Ya sabemos cómo funciona el servidor, pero todavía no lo tenemos. ¿Cómo instalamos PostgreSQL en nuestro ordenador y cómo nos aseguramos de que el servidor funciona y responde?

## Fuentes

- PostgreSQL 18 Documentation, «Architectural Fundamentals» — https://www.postgresql.org/docs/18/tutorial-arch.html (consultado el 29/11/2026)
- PostgreSQL 18 Documentation, «Connection Settings», parámetro `port` — https://www.postgresql.org/docs/18/runtime-config-connection.html (consultado el 29/11/2026)
- PostGIS Manual — https://postgis.net/docs/ (consultado el 29/11/2026)
