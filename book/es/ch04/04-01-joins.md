---
title: "Lección 4.1. Unimos tablas"
---

A veces la respuesta está en dos tablas a la vez: las incidencias en una y los habitantes en otra. Hoy aprenderemos a poner una fila de una tabla junto a «su» fila de la otra tabla. El servidor encuentra esa pareja por valores comunes, y veremos dos trampas silenciosas: filas que se multiplican y filas que desaparecen sin decir nada.

## Lo que ya sabemos

**Dónde estamos en el libro.** Todo el libro lleva a un solo objetivo: la base de datos del proyecto Pajares, en la que cada vano de la línea de 400 kV junto al puerto de Pajares tiene su ficha. En la ficha está cuánto bosque hay cerca, qué pendiente tiene el terreno, si ha habido incendios cerca y cuántas llamadas al 112 hubo en esos lugares los días de temporal. Cada uno de estos números está en su propia tabla: las llamadas en una, el bosque en otra, los incendios en una tercera. La ficha es una sola fila construida a partir de muchas tablas. Así que, sin saber unir tablas, no habrá ficha. Hoy lo aprendemos con las dos tablas que ya tenemos.

**Lo que ya tenemos.** En los tres primeros capítulos construimos la base. Instalamos el servidor PostgreSQL y el cliente DBeaver, creamos la base de datos `pajares`, cargamos en ella dos archivos reales y aprendimos a hacer preguntas a una tabla. En la base de datos hay dos tablas:

- `calls_112`: las llamadas al 112 por árboles y líneas eléctricas. Una fila es un día, un municipio, una localidad y un tipo de incidencia juntos, y en la última columna, `incidents`, cuántas incidencias de ese tipo hubo. En total, 32 847 filas y 35 461 incidencias.
- `population`: la población de los municipios según el INE. Una fila es un municipio y un año: cuánta gente vivía allí. 78 municipios durante 31 años, de 1996 a 2026: 2418 filas. Cada municipio tiene además un código del INE, `ine_code`.

Sabemos seleccionar filas con una condición (`WHERE`), contarlas (`count`), sumarlas (`sum`) y repartirlas en montones (`GROUP BY`).

**Lo que aún no podemos hacer.** Responder a una pregunta que necesita las dos tablas a la vez. Por ejemplo: ¿cuántas incidencias hay por cada mil habitantes?

**Lo que haremos hoy y para qué.** Aprenderemos a unir dos tablas y a comprobar que, al unirlas, nada se ha multiplicado ni se ha perdido. Es el primer ladrillo de la ficha del vano.

Todas las notas de la lección las escribimos en DBeaver, en una hoja nueva de la base de datos `pajares`: en **Connections** seleccionamos **pajares** y después **SQL ▾ → New SQL script**. Una nota es un bloque gris. Ponemos el cursor en ella y pulsamos `⌘↩`. Entre una nota y otra dejamos una línea en blanco. Justo debajo de cada bloque se dice qué responderá el servidor.

## 1. ¿Dónde hay más problemas: en Gijón o en Lena?

Empezamos con una pregunta sencilla. Tomamos 2025 y sumamos las incidencias de dos municipios. Esto ya sabemos hacerlo: una tabla, una condición y montones.

```sql
SELECT municipality, sum(incidents) AS incidents
FROM calls_112
WHERE municipality IN ('Gijón', 'Lena')
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY municipality;
```

Dos filas: Gijón, `241`; Lena, `58`.

**La primera idea:** en Gijón hay cuatro veces más incidencias, así que allí hay más problemas.

Paremos un momento. ¿Es justo comparar estos dos números? Gijón es la ciudad más grande de Asturias, y Lena, un municipio de montaña. Veamos cuánta gente vive en cada uno. Esta pregunta ya es para otra tabla:

```sql
SELECT municipality, population
FROM population
WHERE municipality IN ('Gijón', 'Lena')
  AND year = 2025;
```

Gijón, `269,894` personas; Lena, `10,382`. Las comas entre los miles las pone DBeaver para que los números grandes se lean mejor. En Gijón vive unas 26 veces más gente.

Más gente significa más casas, más carreteras, más cables, más ojos que verán un árbol caído y más teléfonos desde los que alguien llamará. Por eso, que haya más incidencias en una ciudad grande no significa todavía que allí las cosas vayan peor.

Comparémoslo con una clase del colegio. En una clase hay 10 alumnos y 3 suspensos; en otra, 100 alumnos y 10 suspensos. ¿Dónde van peor? En la primera: allí suspende uno de cada tres, y en la segunda, uno de cada diez. Para comparar de forma justa, dividimos el número de suspensos entre el número de alumnos. Con las incidencias, igual: dividimos las incidencias entre los habitantes. Para que no salgan fracciones diminutas, se calcula por cada 1000 habitantes. Ese número se llama **tasa**.

**En pocas palabras:** una tasa es el número de sucesos dividido entre el tamaño del grupo.

Nadie va a hacer estas divisiones de cabeza. Usamos el servidor como calculadora: una nota sin `FROM` simplemente calcula lo que hemos escrito.

```sql
SELECT round(241 * 1000.0 / 269894, 2) AS gijon_per_1000,
       round(58 * 1000.0 / 10382, 2) AS lena_per_1000;
```

- `241 * 1000.0 / 269894`: multiplicamos las incidencias de Gijón por 1000 y dividimos entre sus habitantes.
- `1000.0` lo escribimos con punto y cero. Si dividimos un número entero entre otro entero, el servidor descarta la parte decimal, y a Gijón le saldría 0.
- `round(…, 2)`: redondear a dos decimales después del punto.

`0.89` y `5.59`. En Gijón hay 0,89 incidencias por cada 1000 habitantes, y en Lena, 5,59. El panorama se ha dado la vuelta: por cada mil habitantes, en Lena hay más de seis veces más incidencias.

**Regla.** Cuando los grupos son de distinto tamaño, no se comparan cantidades, sino tasas: el número de sucesos se divide entre el tamaño del grupo.

## 2. Los números están en tablas distintas

Para dos municipios hemos copiado los números a mano en la calculadora. ¿Y si necesitamos las tasas de los 78 municipios y de todos los años? Son 78 × 31 parejas «municipio-año». Ya no se puede copiar a mano: tiene que dividir el servidor.

Pero el servidor divide números que están **en la misma fila**. Y las incidencias están en `calls_112`, y los habitantes, en `population`. Así que a cada fila de llamadas hay que encontrarle su fila de población y ponerla a su derecha:

| fila de llamada (de `calls_112`) | + | su fila de población (de `population`) |
|---|---|---|
| día, municipio, localidad, tipo, incidencias | | municipio, año, habitantes |

¿Cómo sabrá el servidor qué fila de población es «la suya»? Hagamos nosotros su trabajo con filas reales. Tomamos el 28 de octubre de 2018, el día de la gran nevada, y la localidad de Campumanes, en Lena. En los datos del 112 está escrita en mayúsculas y en castellano: `CAMPOMANES`.

```sql
SELECT incident_date, municipality, locality, incident_type, incidents
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date = '2018-10-28'
  AND locality = 'CAMPOMANES'
ORDER BY incident_type;
```

Tres filas, todas del 28 de octubre de 2018, Lena, CAMPOMANES:

| incident_type | incidents |
|---|---|
| Árbol o rama sobre vía o vehículo | 2 |
| Caída de árbol | 2 |
| Caída de tendido eléctrico o poste | 1 |

Ese día, en una misma localidad, hubo tres tipos de incidencia distintos, con 5 incidencias en total.

Ahora miramos la población de Lena en algunos años alrededor de 2018:

```sql
SELECT municipality, year, population
FROM population
WHERE municipality = 'Lena'
  AND year BETWEEN 2016 AND 2020
ORDER BY year;
```

Cinco filas: 2016, `11,430`; 2017, `11,278`; 2018, `11,086`; 2019, `10,890`; 2020, `10,701`. La población de Lena baja un poco cada año.

¿Cuál de estas filas es la pareja de nuestras llamadas? Respondemos enseguida: la de 2018, con 11 086 habitantes. Y ahora lo más importante: **¿por qué** lo hemos decidido así? Hemos comparado dos valores:

| qué comparamos | en la fila de la llamada | en la fila de población | ¿coincide? |
|---|---|---|---|
| municipio | Lena | Lena | sí |
| año | 2018 (de la fecha 2018-10-28) | 2018 | sí |

Coinciden los dos valores: las dos filas hablan de lo mismo.

Los valores con los que se reconoce que una fila de una tabla y una fila de otra hablan de lo mismo se llaman **clave** (en inglés, *key*).

**En pocas palabras:** la clave son los valores con los que las filas de dos tablas se encuentran unas a otras.

Nuestra clave tiene dos valores: el municipio y el año. Y fijémonos: no hemos mirado en qué posición está la fila en la tabla. El orden de las filas en una base de datos no significa nada. Las filas se encuentran solo por sus valores.

## 3. Cómo decirle al servidor qué fila es «la suya»

El servidor no adivina como nosotros. Hace exactamente lo que le hemos escrito. Vamos a comprobarlo: le decimos menos de lo que sabemos nosotros, solo «el municipio tiene que coincidir», y vemos qué hace con las tres filas de Campumanes.

```sql
SELECT c.incident_type, c.incidents, p.year, p.population
FROM calls_112 c
JOIN population p ON p.municipality = c.municipality
WHERE c.municipality = 'Lena'
  AND c.incident_date = '2018-10-28'
  AND c.locality = 'CAMPOMANES'
ORDER BY p.year, c.incident_type;
```

Vamos parte por parte.

- `FROM calls_112 c`: tomamos la tabla de llamadas. La letra `c` detrás del nombre es su nombre corto, para no escribir el largo más adelante.
- `JOIN population p`: «une con la tabla de población», cuyo nombre corto es `p`. En inglés, `JOIN` significa «unir».
- `ON p.municipality = c.municipality`: «forman pareja las filas en las que el municipio de la población es igual al municipio de la llamada». Después de la palabra `ON` («por») se escribe la condición de la clave.
- `c.incident_type`, `p.year`: el punto significa «columna de esta tabla»: el tipo de incidencia de las llamadas y el año de la población. Las dos tablas tienen una columna `municipality`, y sin el nombre corto el servidor no sabría a cuál de las dos nos referimos.
- `WHERE`: como antes, dejamos solo las tres filas de Campumanes.
- `ORDER BY p.year, c.incident_type`: ordenar la respuesta por año y, dentro de cada año, por tipo.

El servidor responde con una tabla de `93` filas. Nos desplazamos por ella. Primero vienen nuestras tres llamadas con el año 1996 y una población de 14 323; después, las mismas tres llamadas con 1997; luego con 1998, y así hasta 2026. En 1997 la población está vacía, `[NULL]`: el INE no tiene cifras de ese año.

¿Por qué 93? Veamos cómo ha trabajado el servidor con una fila de llamada, la de «Caída de árbol»:

| fila de población de Lena | ¿coincide el municipio? | ¿pareja? |
|---|---|---|
| Lena, 1996 | sí | sí |
| Lena, 1997 | sí | sí |
| … | sí | sí |
| Lena, 2026 | sí | sí |

El municipio coincide en las 31 filas de Lena, y no le hemos pedido nada más. Así que la fila de llamada ha recibido 31 parejas. Lo mismo han hecho las otras dos filas: 3 × 31 = 93.

¿Por qué es peligroso? En las tres filas había 5 incidencias. En las 93 filas, cada incidencia está repetida 31 veces. Si las sumamos, salen 155. El servidor no mostrará ningún error: simplemente responderá con un número equivocado.

Así que no le hemos dado al servidor la clave entera: nosotros encontramos la pareja con dos valores, y a él le hemos dicho uno. Añadimos el segundo, el año:

```sql
SELECT c.incident_type, c.incidents, p.year, p.population
FROM calls_112 c
JOIN population p ON p.municipality = c.municipality
                 AND p.year = extract(year FROM c.incident_date)
WHERE c.municipality = 'Lena'
  AND c.incident_date = '2018-10-28'
  AND c.locality = 'CAMPOMANES';
```

Lo nuevo aquí es la segunda parte de la condición, después de `AND`:

- `extract(year FROM c.incident_date)`: «saca el año de la fecha de la llamada». La fecha 2018-10-28 tiene el año 2018.
- `p.year = …`: el año de la fila de población tiene que ser igual a ese año.

Ahora la respuesta tiene `3` filas. Cada llamada ha encontrado exactamente una pareja: el año 2018, con 11 086 habitantes. Justo lo que encontramos nosotros a ojo.

Una nota así, con `JOIN`, se llama **unión** (en inglés, *join*).

**En pocas palabras:** una unión forma parejas «fila de una tabla + fila de otra» donde se cumple la condición que sigue a `ON`, y de cada pareja hace una fila de la respuesta.

**Regla.** A una fila de la primera tabla le tiene que corresponder exactamente una fila de la segunda. Si le corresponden más, a la clave le falta algo, y las filas se multiplicarán.

## 4. Lo comprobamos en toda la tabla

Con tres filas lo hemos visto todo a ojo. Con 32 847 filas, a ojo no se ve nada. Por eso le pedimos al servidor solo dos números: cuántas filas han salido y cuántas incidencias hay en ellas. Recordemos que la tabla de llamadas tiene 32 847 filas y 35 461 incidencias. Si la unión es honesta, los números tienen que seguir siendo los mismos.

Primero, la unión solo por el municipio:

```sql
SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN population p ON p.municipality = c.municipality;
```

`1,001,052` filas y `1,081,094` incidencias: más de un millón. Cada fila de llamada ha recibido 31 parejas, como las tres filas de Campumanes.

Ahora, con la clave completa, municipio y año:

```sql
SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date);
```

`32,292` filas y `34,874` incidencias.

Ya no hay multiplicación. Pero comparemos con la tabla de llamadas: allí hay 32 847 filas, y aquí, 32 292. Se han perdido 555 filas, y con ellas, 587 incidencias. Si calculáramos las tasas con esta respuesta, algunos municipios tendrían menos incidencias de las que tienen en realidad.

**Regla.** Después de cada unión, comparamos el número de filas y la suma con la tabla de partida. Si hay más, las filas se han multiplicado. Si hay menos, se han perdido.

## 5. ¿Adónde han ido las 555 filas?

**La primera idea:** la unión muestra todas las filas de llamadas; simplemente, a algunas se les ha pegado algo que no es.

Lo comprobamos con filas reales. Tomamos el municipio de Franco (El) y el 5 de enero de 2025. Primero miramos sin más las llamadas de ese día:

```sql
SELECT incident_date, municipality, locality, incident_type, incidents
FROM calls_112
WHERE municipality = 'Franco (El)'
  AND incident_date = '2025-01-05';
```

Dos filas con una incidencia cada una: una sin localidad (`[NULL]`), del tipo «Árbol o rama sobre vía o vehículo», y otra en la localidad de MENDONES, del tipo «Caída de árbol».

Ahora unimos estas dos filas con la población por la clave completa:

```sql
SELECT c.incident_date, c.locality, c.incidents, p.year, p.population
FROM calls_112 c
JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date)
WHERE c.municipality = 'Franco (El)'
  AND c.incident_date = '2025-01-05';
```

Una tabla vacía y el letrero `No data`. Las dos filas han desaparecido. Así que la primera idea era equivocada. `JOIN` deja en la respuesta solo las parejas. Una fila que no ha encontrado pareja desaparece sin decir nada.

Para ver las filas sin pareja existe otra unión, la **unión por la izquierda** (en inglés, *left join*).

**En pocas palabras:** la unión por la izquierda deja todas las filas de la tabla izquierda, la que está delante de la palabra `JOIN`; si no hay pareja, las columnas de la tabla derecha se quedan vacías.

La diferencia, con nuestras dos filas:

| | `JOIN` | `LEFT JOIN` |
|---|---|---|
| fila con pareja | se queda, y a la derecha están los datos de la pareja | se queda, y a la derecha están los datos de la pareja |
| fila sin pareja | **desaparece** | **se queda**, y a la derecha hay `[NULL]` |

Cambiamos una sola palabra de la nota:

```sql
SELECT c.incident_date, c.locality, c.incidents, p.year, p.population
FROM calls_112 c
LEFT JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date)
WHERE c.municipality = 'Franco (El)'
  AND c.incident_date = '2025-01-05';
```

Las dos filas de llamadas han vuelto, pero en las columnas `year` y `population` las dos tienen `[NULL]`: no se ha encontrado pareja en la tabla de población.

¿Por qué? Preguntemos a la tabla de población cómo está escrito allí este municipio. Buscamos por una parte del nombre, sin fijarnos en las mayúsculas (`ILIKE`). `DISTINCT` después de `SELECT` significa «cada fila distinta de la respuesta, una sola vez»: si no, Franco se repetiría 31 veces, una por año.

```sql
SELECT DISTINCT municipality, ine_code
FROM population
WHERE municipality ILIKE '%franco%';
```

Una fila: `Franco, El`, con el código `33023`. En los datos del 112 es `Franco (El)`, con paréntesis, y en el INE, `Franco, El`, con coma. Para nosotros es el mismo lugar. Para el servidor son dos textos distintos, y la igualdad `p.municipality = c.municipality` no se cumple.

Buscamos todos los municipios así de una vez. Usamos la unión por la izquierda y dejamos las filas que tienen el lado derecho vacío:

```sql
SELECT c.municipality, count(*) AS n_rows, sum(c.incidents) AS n_incidents
FROM calls_112 c
LEFT JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date)
WHERE p.ine_code IS NULL
GROUP BY c.municipality;
```

- `LEFT JOIN` deja las 32 847 filas de llamadas.
- `WHERE p.ine_code IS NULL` deja solo aquellas en las que el código de la tabla de población está vacío, es decir, las que no han encontrado pareja. Usamos precisamente el código: en cada fila real de población está rellenado.
- `GROUP BY` reparte las filas perdidas por municipios.

Dos filas: `Franco (El)`, 365 filas y 389 incidencias; `Regueras (Las)`, 190 filas y 198 incidencias. En total, 555 filas y 587 incidencias: justo las que faltaban. En el INE, el segundo municipio está escrito como `Regueras, Las`.

**Regla.** La clave tiene que estar escrita igual en las dos tablas. Si no, las filas no encontrarán pareja y desaparecerán sin decir nada.

## 6. Con qué sustituir el nombre: el código

Podríamos corregir sin más los dos nombres. Pero preguntémonos: ¿se puede confiar en los nombres? Los escriben personas y servicios distintos: con paréntesis o con coma, en castellano o en asturiano, con tilde o sin ella. En la próxima descarga de datos puede aparecer una tercera forma de escribirlos.

Para eso el INE tiene el código. A cada municipio se le ha asignado un código de cinco cifras: las dos primeras son la provincia (33 es Asturias), y las tres siguientes, el propio municipio. El de Lena es `33033`, y el de Franco, `33023`. El código se asigna una vez y no cambia. Por eso el código es una clave fiable, y el nombre no.

El problema es que en los datos del 112 no hay códigos, solo nombres. Así que hace falta un intermediario: una tabla pequeña en la que a cada nombre de los datos del 112 le corresponde un código del INE. La llamaremos **diccionario**. El camino de una llamada hasta la población tendrá dos pasos:

| paso | de dónde | adónde | por qué |
|---|---|---|---|
| 1 | fila de llamada | fila del diccionario | por el nombre: está escrito igual, porque el diccionario lo haremos con las propias llamadas |
| 2 | fila del diccionario | fila de población | por el código y el año |

Creamos la tabla vacía del diccionario, con dos columnas:

```sql
CREATE TABLE municipality_codes (
    name_112 text NOT NULL,
    ine_code text NOT NULL
);
```

`Updated Rows 0`: la tabla está creada y todavía no tiene filas. Abajo a la derecha, DBeaver mostrará un mensaje de que se ha ejecutado una orden que cambia la estructura de la base de datos; se puede cerrar.

El código lo guardamos como texto (`text`), no como número: un código no se suma ni se divide, y en un número se perderían los ceros iniciales, si los hubiera.

En 76 municipios, los nombres de las dos tablas coinciden, y su código se puede tomar directamente de la unión:

```sql
INSERT INTO municipality_codes (name_112, ine_code)
SELECT DISTINCT c.municipality, p.ine_code
FROM calls_112 c
JOIN population p
  ON p.municipality = c.municipality
 AND p.year = 2026;
```

- `INSERT INTO … SELECT`: «mete en la tabla lo que responda la nota».
- La unión da las parejas «nombre de las llamadas – código de la población».
- El año 2026 solo sirve para que cada municipio tenga una única fila de población. Sin él, cada pareja se repetiría 31 veces.
- `DISTINCT` deja cada pareja una sola vez: Lena tiene cientos de llamadas, pero en el diccionario hace falta una sola fila.

`Updated Rows 76`.

Los dos municipios que están escritos de otra manera los añadimos a mano. Sus códigos los acabamos de ver en la tabla de población:

```sql
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Franco (El)', '33023'),
       ('Regueras (Las)', '33054');
```

`Updated Rows 2`.

Comprobamos el diccionario con nuestra primera regla: a cada nombre, una fila; a cada código, una fila. Así que tiene que haber el mismo número de filas, de nombres distintos y de códigos distintos:

```sql
SELECT count(*), count(DISTINCT name_112), count(DISTINCT ine_code)
FROM municipality_codes;
```

`78`, `78`, `78`.

## 7. Unimos a través del diccionario

Primero comprobamos el diccionario con la fila de Franco (El) que antes desaparecía. Ahora la nota tiene dos uniones seguidas: llamada → diccionario por el nombre, y diccionario → población por el código y el año.

```sql
SELECT c.incident_date, c.locality, c.incidents, p.year, p.population
FROM calls_112 c
JOIN municipality_codes m ON m.name_112 = c.municipality
JOIN population p
  ON p.ine_code = m.ine_code
 AND p.year = extract(year FROM c.incident_date)
WHERE c.municipality = 'Franco (El)'
  AND c.incident_date = '2025-01-05';
```

Dos filas, las dos con el año 2025 y `3,728` habitantes. Las filas que desaparecían sin decir nada han encontrado su pareja.

Ahora, toda la tabla. Si todo está bien, tienen que salir exactamente las mismas que en la tabla de llamadas:

```sql
SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN municipality_codes m ON m.name_112 = c.municipality
JOIN population p
  ON p.ine_code = m.ine_code
 AND p.year = extract(year FROM c.incident_date);
```

`32,847` filas y `35,461` incidencias. Nada se ha multiplicado y nada se ha perdido.

## 8. La respuesta a nuestra pregunta

Ahora el servidor puede calcular las tasas de todos los municipios a la vez:

```sql
SELECT p.municipality,
       p.population,
       sum(c.incidents) AS incidents,
       round(sum(c.incidents) * 1000.0 / p.population, 2) AS per_1000
FROM calls_112 c
JOIN municipality_codes m ON m.name_112 = c.municipality
JOIN population p
  ON p.ine_code = m.ine_code
 AND p.year = extract(year FROM c.incident_date)
WHERE c.incident_date BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY p.municipality, p.population
ORDER BY per_1000 DESC;
```

- La unión es la misma que acabamos de comprobar, más la condición del año 2025.
- `GROUP BY` reparte las filas por municipios. La población también está en `GROUP BY`, porque la mostramos.
- `sum(c.incidents) * 1000.0 / p.population`: la tasa por cada 1000 habitantes, como en la calculadora, solo que ahora el servidor toma él mismo los números de las tablas.

77 filas: Degaña no tuvo llamadas en 2025, así que no tiene fila. La primera es Ponga: 29 incidencias para 576 habitantes, `50.35` por cada 1000. Lena, `5.59`; Gijón, `0.89`: los mismos números que dio la calculadora.

¿Qué significa esta tasa y qué no significa? Veamos primero qué incidencias tuvo Lena en 2025:

```sql
SELECT incident_type, sum(incidents) AS incidents
FROM calls_112
WHERE municipality = 'Lena'
  AND incident_date BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY incident_type
ORDER BY incidents DESC;
```

Cinco filas. La primera es «Árbol o rama sobre vía o vehículo», un árbol o una rama sobre la carretera: `29` de 58 incidencias, justo la mitad.

- **La incidencia se anota donde ocurrió, no donde vive quien llamó.** Por Lena pasan la autopista y el puerto hacia León. Los árboles sobre la carretera les caen a todos los que circulan, pero nosotros dividimos solo entre los habitantes de Lena.
- **Un denominador pequeño hace que el número sea inestable.** Pesoz tiene 134 habitantes, y seis incidencias dan 44,78 por cada 1000. Una incidencia más subiría la tasa casi otros 7,5. Por eso, los primeros puestos de una lista así casi siempre son para los municipios más pequeños.
- **La tasa compara lugares, pero no dice dónde es más peligroso.** Para eso hacen falta otros denominadores: la longitud de las carreteras, la longitud de las líneas, la superficie de bosque. Los tendremos cuando la base de datos tenga un mapa.

## Con cualquier otro dato

Cada vez que hay que unir dos tablas, nos hacemos las mismas cuatro preguntas:

1. **¿Por qué valores entenderíamos nosotros mismos que dos filas hablan de lo mismo?** Tomamos una fila real y le buscamos pareja a ojo. Esos valores son la clave.
2. **¿Cuántas filas de la segunda tabla encajan con una nuestra?** Tiene que ser una. Si son más, a la clave le falta algo.
3. **¿Todas las filas han encontrado pareja?** Lo comprobamos con una unión por la izquierda y la condición `… IS NULL`.
4. **¿Cuadran el número de filas y la suma con la tabla de partida?** Una nota corta al final.

## Guardamos la hoja

`⌘S` y después botón derecho en la pestaña de la hoja → **Rename File** → `04_01_joins.sql`. Las hojas se renombran y se borran solo en DBeaver, no en Finder.

## Trucos de programador

La primera regla se puede comprobar antes de unir: ¿hay claves repetidas en la segunda tabla? Si cada pareja «municipio + año» aparece una sola vez en la población, ninguna llamada encontrará más de una pareja.

```sql
SELECT municipality, year, count(*)
FROM population
GROUP BY municipality, year
HAVING count(*) > 1;
```

Una tabla vacía y `No data`: no hay repeticiones. `HAVING` es una condición que el servidor comprueba después de repartir en montones: «deja los montones con más de una fila». Conviene hacer esta comprobación antes de cada unión nueva.

## Dato curioso

Los códigos del INE con los que hoy hemos sustituido los nombres se asignaron a los municipios desde 1970, por orden alfabético dentro de cada provincia [3]. A un municipio nuevo se le da un código que empieza por nueve, y el código de un municipio desaparecido no se vuelve a usar nunca [3]. Por eso el código es más fiable que el nombre: el nombre puede cambiar, incluso de idioma, pero el código queda unido al lugar para siempre.

## Errores posibles

**Después de unir hay más filas que en la tabla de partida.** Las filas se han multiplicado: a una fila le han encajado varias filas de la segunda tabla. A la clave le falta algo, como nos pasó sin el año.

**Hay menos filas que en la tabla de partida.** Una parte de las filas no ha encontrado pareja y ha desaparecido. Las buscamos con una unión por la izquierda y `… IS NULL`, y miramos cómo está escrita la clave en las dos tablas.

**`column reference "municipality" is ambiguous`, código `42702`.** Hay una columna con ese nombre en las dos tablas, y el servidor no sabe cuál tomar. Escribimos delante de la columna el nombre corto de la tabla: `c.municipality`.

**`relation "municipality_codes" already exists`, código `42P07`.** El diccionario ya está creado, por ejemplo porque ya se hizo la lección una vez. Las notas `CREATE TABLE` e `INSERT` no se ejecutan otra vez: las filas ya están en el diccionario. Pasamos directamente a la comprobación `78`, `78`, `78`.

## Lo que hemos entendido

Cuando la respuesta está en dos tablas, a cada fila de una tabla hay que encontrarle su fila en la otra. Las filas no se encuentran por su posición en la tabla, sino por valores comunes: la clave. Hemos encontrado la clave como la busca una persona: tomamos una fila real y nos preguntamos por qué reconocemos su pareja.

- La unión `JOIN … ON` forma parejas de filas cuya clave coincide y deja solo las parejas.
- Si a la clave le falta algo, las filas se multiplican: así pasó hasta que añadimos el año.
- Si la clave está escrita de forma distinta, las filas desaparecen sin decir nada: así pasó con Franco (El) y Regueras (Las).
- La unión por la izquierda, `LEFT JOIN`, deja todas las filas de la tabla izquierda; con la condición `… IS NULL`, muestra las filas sin pareja.
- Los nombres no son fiables, los códigos sí, y el diccionario traduce unos en otros.
- Después de unir, el número de filas y la suma tienen que coincidir con la tabla de partida.

Así se unen tablas cualesquiera en cualquier base de datos. En la ficha del vano uniremos así las llamadas, el bosque, los incendios y el relieve.

## Tres preguntas

**1. ¿Por qué, al unir solo por el municipio, las tres filas de Campumanes se han convertido en 93?**

:::{dropdown} Respuesta

Lena tiene 31 filas en la tabla de población, una por año, y en todas el municipio es Lena. Cada una de las tres filas de llamada ha encontrado 31 parejas: 3 × 31 = 93. No le dimos al servidor la clave entera: nos olvidamos del año.
:::

**2. ¿Por qué han desaparecido al unir las filas de Franco (El), y cómo las hemos encontrado?**

:::{dropdown} Respuesta

En la tabla de población, este municipio está escrito como «Franco, El», y en las llamadas, como «Franco (El)». Para el servidor son textos distintos, la pareja no se ha encontrado, y `JOIN` solo deja las parejas. Las hemos encontrado con la unión por la izquierda: deja todas las filas de llamadas, y en las filas sin pareja las columnas de población quedan vacías.
:::

**3. ¿Para qué hace falta el diccionario «nombre → código»?**

:::{dropdown} Respuesta

Los nombres se escriben de formas distintas, pero el código del INE se asigna una vez y no cambia. En los datos del 112 no hay códigos, así que el diccionario traduce el nombre a un código, y con el código y el año la llamada encuentra exactamente una fila de población.
:::

## Calentamiento

Los cinco primeros ejercicios recorren en orden los pasos de la lección con los datos de 2019.

**4. Unimos las filas de Aller de 2019 con la población solo por el municipio. ¿Cuántas filas salen y por qué?**

:::{dropdown} Respuesta

```sql
SELECT count(*)
FROM calls_112 c
JOIN population p ON p.municipality = c.municipality
WHERE c.municipality = 'Aller'
  AND c.incident_date BETWEEN '2019-01-01' AND '2019-12-31';
```

`868`. Aller tiene 28 filas en 2019, y cada una ha encontrado 31 parejas: 28 × 31 = 868.
:::

**5. Añadimos el año a la clave. ¿Cuántas filas e incidencias hay ahora?**

:::{dropdown} Respuesta

```sql
SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date)
WHERE c.municipality = 'Aller'
  AND c.incident_date BETWEEN '2019-01-01' AND '2019-12-31';
```

`28` filas y `29` incidencias, como Aller en la tabla de llamadas. Cada fila ha encontrado una pareja.
:::

**6. ¿Qué filas de 2019 no encuentran pareja al unir por el municipio y el año?**

:::{dropdown} Respuesta

```sql
SELECT c.municipality, count(*) AS n_rows, sum(c.incidents) AS n_incidents
FROM calls_112 c
LEFT JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date)
WHERE p.ine_code IS NULL
  AND c.incident_date BETWEEN '2019-01-01' AND '2019-12-31'
GROUP BY c.municipality;
```

Franco (El), 36 filas y 38 incidencias, y Regueras (Las), 21 filas y 21 incidencias. Son los mismos dos municipios que en la lección.
:::

**7. Unimos las llamadas de 2019 con la población a través del diccionario. ¿Coincide la respuesta con la tabla de llamadas?**

:::{dropdown} Respuesta

```sql
SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN municipality_codes m ON m.name_112 = c.municipality
JOIN population p
  ON p.ine_code = m.ine_code
 AND p.year = extract(year FROM c.incident_date)
WHERE c.incident_date BETWEEN '2019-01-01' AND '2019-12-31';
```

`3054` filas y `3373` incidencias: las mismas que tiene la tabla de llamadas en 2019. No se ha perdido ni multiplicado nada.
:::

**8. ¿Qué municipio fue el primero en incidencias por cada 1000 habitantes en 2019, y cuántas tuvo Lena?**

:::{dropdown} Respuesta

Es la nota del apartado 8, solo que con el intervalo `BETWEEN '2019-01-01' AND '2019-12-31'`. El primero es Pesoz: 8 incidencias para 147 habitantes, 54,42 por cada 1000. Lena tiene 54 incidencias para 10 890 habitantes, 4,96 por cada 1000. Y otra vez arriba está un municipio de unos ciento cincuenta habitantes.
:::

Los tres últimos ejercicios son sobre lo que ya hemos visto.

**9. ¿Cuántos municipios tenían en 2025 10 000 habitantes o más?**

:::{dropdown} Respuesta

```sql
SELECT count(*)
FROM population
WHERE year = 2025
  AND population >= 10000;
```

`19`.
:::

**10. ¿Qué pasa si se carga el archivo del INE con la orden `COPY` sin `HEADER true`?**

:::{dropdown} Respuesta

La línea con los nombres de las columnas entrará en la tabla como una fila de datos normal: `COPY` informará de 7348 filas en lugar de 7347.
:::

**11. ¿Cómo se convierte el texto `'10.382'` de la tabla del INE en el número 10382?**

:::{dropdown} Respuesta

`CAST(replace('10.382', '.', '') AS integer)`. Aquí el punto separa los miles, así que primero lo quitamos y después convertimos el texto en un número entero.
:::

## Fuentes

1. PostgreSQL 18 Documentation, 7.2.1.1. Joined Tables — https://www.postgresql.org/docs/18/queries-table-expressions.html (consultado el 18.12.2026).
2. PostgreSQL 18 Documentation, Appendix A. PostgreSQL Error Codes: `42702`, `42P07` — https://www.postgresql.org/docs/18/errcodes-appendix.html (consultado el 18.12.2026).
3. INE, «Relación de Municipios y sus Códigos por Provincias», metadatos: código de cinco cifras; códigos desde 1970, por orden alfabético dentro de la provincia; los municipios nuevos reciben códigos que empiezan por 9; los códigos de los municipios desaparecidos no se vuelven a usar — https://www.ine.es/dynt3/metadatos/es/RespuestaDatos.html?oper=185 (consultado el 18.12.2026).
4. INE, «Asturias: Población por municipios y sexo» (tabla 2886) — https://www.ine.es/jaxiT3/Tabla.htm?t=2886 (consultado el 20.12.2026). CC BY 4.0, «Elaboración propia con datos extraídos del sitio web del INE: www.ine.es».
5. Ficha de los datos del libro, `data/README.md` — https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md (consultado el 20.12.2026). «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» Todos los números de la lección se han obtenido con consultas a la base de datos.
