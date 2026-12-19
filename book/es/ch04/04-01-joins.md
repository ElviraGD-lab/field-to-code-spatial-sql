---
title: "Lección 4.1. Unimos tablas"
---

## Lo que ya sabemos

**Lo que ya tenemos.** Dos tablas.
- `calls_112`, las llamadas al 112. Una fila es un día, un municipio, una localidad y un tipo de incidencia juntos, más el número de incidencias. En total, 32 847 filas y 35 461 incidencias.
- `population`, la población. Una fila es un municipio y un año, más el número de habitantes. Hay 78 municipios durante 31 años (1996–2026), es decir, 2418 filas. Cada municipio tiene un nombre y un código del INE.

De momento sabemos hacer preguntas a una sola tabla: seleccionar filas, contarlas y repartirlas en montones.

**Lo que aún no podemos hacer.** En 2025, en Gijón hubo 241 incidencias, y en Lena, 58. ¿Dónde dan más quebraderos de cabeza a la gente los árboles y las líneas? No se pueden comparar cantidades sin más: en Gijón viven 269 894 personas, y en Lena, 10 382. Hace falta una proporción: cuántas incidencias hay por cada 1000 habitantes. Pero las incidencias están en una tabla, y los habitantes, en otra.

En nuestra base de datos casi todo está organizado así: la fila de una llamada solo conoce el nombre del municipio, y los habitantes, el código y todo lo demás sobre el municipio están en otra tabla. La respuesta sale de dos tablas.

**Lo que haremos hoy.** Aprenderemos a unir dos tablas de forma que a cada fila de una tabla le toque la fila correcta de la otra. Y aprenderemos a comprobar que, al hacerlo, nada se ha multiplicado ni se ha perdido.

## La idea equivocada: «poner las tablas una al lado de otra»

Tomamos tres llamadas y dos filas de población:

| llamada | municipio |
|---|---|
| 1 | Lena |
| 2 | Gijón |
| 3 | Lena |

| municipio | habitantes |
|---|---|
| Gijón | 269 894 |
| Lena | 10 382 |

Lo primero que se nos ocurre es poner las tablas una al lado de otra, fila con fila. Entonces a la primera llamada, la de Lena, se le pegará la población de Gijón, y la tercera llamada se quedará sin pareja.

El orden de las filas en una tabla no significa nada. Una tabla no sabe cuál de sus filas habla «de lo mismo» que una fila de otra tabla. **Las filas no se unen por su posición, sino por un valor común.**

## Concepto 1. La clave

**En pocas palabras:** la clave es un valor que está en las dos tablas y con el que una fila de una tabla se encuentra en la otra.

Nos preguntamos: ¿por qué rasgo entenderíamos nosotros mismos que dos filas hablan de lo mismo? En nuestro ejemplo, por el nombre del municipio. La llamada de Lena busca en la tabla de población la fila de Lena:

| llamada | municipio | habitantes |
|---|---|---|
| 1 | Lena | 10 382 |
| 2 | Gijón | 269 894 |
| 3 | Lena | 10 382 |

Salen tres filas, tantas como llamadas. Cada llamada ha encontrado exactamente una pareja.

## Concepto 2. La unión

**En pocas palabras:** una unión es una tabla nueva en la que cada fila está formada por una pareja de filas de dos tablas con la misma clave. En español, unión; en inglés, *join*.

El servidor lo hace así: recorre las parejas «fila de la primera tabla + fila de la segunda» y se queda con las que tienen la misma clave. Todo lo demás se deduce de esta regla tan sencilla.

## Concepto 3. Cuántas parejas tiene una fila

**En pocas palabras:** una fila de la primera tabla recibe tantas parejas como filas con su clave haya en la segunda.

Cambiamos el ejemplo. Supongamos que en la tabla de población Lena tiene dos filas, la de 2024 y la de 2025. Entonces cada llamada de Lena encontrará dos parejas, y de tres llamadas saldrán cinco filas. Las llamadas de Lena se contarán dos veces, la suma de incidencias crecerá, y el servidor no mostrará ningún error.

En la tabla real, cada municipio tiene 31 filas, una por año. Si unimos solo por el nombre, cada llamada se multiplicará por 31: 32 292 filas de llamadas dan 32 292 × 31 = 1 001 052 filas.

De aquí sale la **primera regla de la unión**: a cada valor de la clave le tiene que corresponder como mucho una fila en la segunda tabla. Antes de unir nos preguntamos: ¿cuántas filas de la segunda tabla encajarán con una fila nuestra?

## Concepto 4. Una clave de dos valores

**En pocas palabras:** si un valor no basta para encontrar una única fila, la clave se forma con varios.

Una fila de población es un municipio **y** un año. Así que la llamada tiene que buscar su municipio **y** el año de su fecha: la llamada del 28 de octubre de 2018 de Lena busca la fila «Lena, 2018». Esa fila es única, y ya no hay multiplicación.

## Concepto 5. Una fila sin pareja

**En pocas palabras:** la unión solo deja las parejas. Una fila que no ha encontrado pareja desaparece sin decir nada.

La unión por nombre y año da 32 292 filas, y las llamadas son 32 847. Así que se han perdido 555 filas. ¿De quién son?

Para verlas existe otra unión, la **unión por la izquierda** (`LEFT JOIN`). Deja todas las filas de la primera tabla y, donde no hay pareja, pone un vacío (`NULL`). Solo queda seleccionar las filas con el vacío.

Aparecen dos municipios: Franco (El), con 365 filas, y Regueras (Las), con 190. En la tabla del INE están escritos como «Franco, El» y «Regueras, Las». Es el mismo lugar, solo que escrito de otra manera.

De aquí sale la **segunda regla de la unión**: la clave tiene que estar escrita igual en las dos tablas.

## Concepto 6. El código en lugar del nombre

**En pocas palabras:** los nombres se escriben de formas distintas, pero el código se asigna una vez y no cambia.

En el INE, cada municipio tiene un código de cinco cifras. Las dos primeras son la provincia (33 es Asturias), y las tres siguientes, el propio municipio: el de Lena es `33033`. En los datos del 112 no hay códigos, solo nombres.

Por eso creamos una pequeña tabla que hace de **diccionario**: «nombre en los datos del 112 → código del INE», 78 filas.
- En 76 municipios, los nombres de las dos tablas coinciden, y el código se puede tomar de la tabla de población.
- Dos municipios los escribimos a mano.

Ahora el camino es este: la llamada encuentra su nombre en el diccionario (está escrito exactamente igual, porque el diccionario se ha hecho con las propias llamadas), y a través del código encuentra la población.

## Concepto 7. La comprobación de la unión

**En pocas palabras:** después de unir, el número de filas y la suma tienen que coincidir con la tabla de partida.

En las llamadas hay 32 847 filas y 35 461 incidencias. Si después de unir hay más filas, se han multiplicado: se ha incumplido la primera regla. Si hay menos, se han perdido: se ha incumplido la segunda. Esta comprobación se hace cada vez, y ocupa una sola nota.

## La respuesta a nuestra pregunta

Incidencias por cada 1000 habitantes en 2025: en Lena, 5,59; en Gijón, 0,89, y en toda Asturias, 3,17 (3210 incidencias para 1 013 529 habitantes). La primera es Ponga: 29 incidencias para 576 habitantes, es decir, 50,35.

Qué significa esta medida y qué no:
- **La incidencia se anota en el lugar donde ocurrió, no donde vive quien llama.** Por Lena pasan la carretera y el puerto hacia León. La mitad de las incidencias de Lena en 2025 (29 de 58) son árboles o ramas sobre la vía. Caen sobre todos los que circulan, pero nosotros dividimos solo entre los habitantes.
- **Un denominador pequeño hace que el número sea inestable.** Pesoz tiene 134 habitantes. Seis incidencias dan 44,78 por cada 1000, y una incidencia más subiría el número casi 7,5.
- **La medida compara lugares, pero no dice dónde es más peligroso.** Para eso hacen falta otros denominadores: la longitud de las carreteras, la longitud de las líneas, la superficie de bosque.

## Lo escribimos en SQL

Toda la lógica ya está clara; solo falta escribirla. Abrimos una hoja nueva para la base de datos `pajares` (**SQL ▾ → New SQL script**).

Cómo ejecutamos: una nota es un bloque gris y una pulsación de `⌘↩` con el cursor dentro de ella. Justo debajo del bloque se dice qué responderá el servidor.

**Paso 1. Unimos solo por el nombre y vemos qué pasa:**

```sql
SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN population p ON p.municipality = c.municipality;
```

- `calls_112 c` y `population p` son nombres cortos de las tablas, para no escribir los largos.
- `JOIN population p ON …`: «une con la tabla de población; hay pareja donde se cumple la condición que sigue a `ON`».
- `p.municipality = c.municipality` es la condición: el nombre de la población es igual al nombre de la llamada.

Respuesta: `1,001,052` filas y `1,081,094` incidencias. Las filas se han multiplicado por 31: es el concepto 3.

![Fig. 1. Toda la tabla, con el nombre como clave: 1 001 052 filas y 1 081 094 incidencias (1).](../../images/ch04/04-01-02-multiplied.png)

**Paso 2. Añadimos el año a la clave:**

```sql
SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date);
```

`AND p.year = extract(year FROM c.incident_date)` es la segunda condición de la clave: el año de la fila de población es igual al año de la fecha de la llamada.

Respuesta: `32,292` filas y `34,874` incidencias. No hay multiplicación, pero para llegar a 32 847 faltan 555 filas.

![Fig. 2. La clave del nombre y el año: 32 292 filas y 34 874 incidencias (1).](../../images/ch04/04-01-03-name-and-year.png)

**Paso 3. Buscamos las filas sin pareja:**

```sql
SELECT c.municipality, count(*) AS n_rows, sum(c.incidents) AS n_incidents
FROM calls_112 c
LEFT JOIN population p
  ON p.municipality = c.municipality
 AND p.year = extract(year FROM c.incident_date)
WHERE p.ine_code IS NULL
GROUP BY c.municipality;
```

- `LEFT JOIN` deja todas las llamadas, y en las que no tienen pareja, las columnas de población quedan vacías.
- `WHERE p.ine_code IS NULL` deja justo esas filas.

Respuesta: dos filas. `Franco (El)`, 365 filas y 389 incidencias; `Regueras (Las)`, 190 filas y 198 incidencias.

![Fig. 3. La condición «lado derecho vacío» (2) y las filas perdidas: Franco (El) y Regueras (Las) (1).](../../images/ch04/04-01-04-left-join.png)

**Paso 4. Construimos el diccionario.** Creamos una tabla vacía:

```sql
CREATE TABLE municipality_codes (
    name_112 text NOT NULL,
    ine_code text NOT NULL
);
```

`Updated Rows 0`: la tabla está creada y de momento vacía.

![Fig. 4. La tabla diccionario creada: Updated Rows 0 (1); el mensaje de DBeaver sobre la orden nueva (2).](../../images/ch04/04-01-05-create-dictionary.png)

Metemos en ella los 76 municipios cuyos nombres coinciden:

```sql
INSERT INTO municipality_codes (name_112, ine_code)
SELECT DISTINCT c.municipality, p.ine_code
FROM calls_112 c
JOIN population p
  ON p.municipality = c.municipality
 AND p.year = 2026;
```

Tomamos de la unión las parejas «nombre-código». `DISTINCT` deja cada pareja una sola vez. El año 2026 se toma solo para que cada municipio tenga una sola fila de población.

`Updated Rows 76`.

Escribimos a mano los dos municipios que están escritos de otra manera:

```sql
INSERT INTO municipality_codes (name_112, ine_code)
VALUES ('Franco (El)', '33023'),
       ('Regueras (Las)', '33054');
```

`Updated Rows 2`.

Comprobamos el diccionario con la primera regla: tiene que tener 78 filas, 78 nombres distintos y 78 códigos distintos.

```sql
SELECT count(*), count(DISTINCT name_112), count(DISTINCT ine_code)
FROM municipality_codes;
```

`78`, `78`, `78`. A cada nombre le corresponde una fila, y a cada código, también.

**Paso 5. Unimos las tres tablas y comprobamos:**

```sql
SELECT count(*), sum(c.incidents)
FROM calls_112 c
JOIN municipality_codes m ON m.name_112 = c.municipality
JOIN population p
  ON p.ine_code = m.ine_code
 AND p.year = extract(year FROM c.incident_date);
```

Primero la llamada encuentra su nombre en el diccionario, y después, por el código y el año, la población.

`32,847` filas y `35,461` incidencias: exactamente como en la tabla de llamadas. Nada se ha multiplicado ni se ha perdido.

**Paso 6. Respondemos a la pregunta de la lección:**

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

Repartimos las llamadas de 2025 por municipios, sumamos las incidencias y dividimos entre los habitantes. `1000.0` lo escribimos con parte decimal para que la división no descarte los decimales.

77 filas: Degaña no tuvo llamadas en 2025. La primera es Ponga, con 50,35. Lena tiene 5,59, y Gijón, 0,89.

## Con cualquier otro dato

Cada vez que unimos tablas (las llamadas con la población, las llamadas con el diccionario, el diccionario con la población) nos hacemos las mismas tres preguntas:
1. **¿Con qué valor encuentra una fila de una tabla la fila de la otra?** Es la clave.
2. **¿Cuántas filas de la segunda tabla encajan con una fila nuestra?** Tiene que ser una. Si son más, a la clave le falta algo: así pasó cuando olvidamos el año.
3. **¿Todas han encontrado pareja?** Lo comprobamos con `LEFT JOIN … IS NULL`. Si alguna no la ha encontrado, buscamos por qué la clave está escrita de otra manera.

Y al final cuadramos el número de filas y la suma con la tabla de partida.

## Guardamos la hoja

`⌘S` y después botón derecho en la pestaña de la hoja → **Rename File** → `04_01_joins.sql`. Las hojas se renombran y se borran solo en DBeaver, no en Finder.

## Trucos de programador

La primera regla se puede comprobar antes de unir: ¿hay claves repetidas en la segunda tabla?

```sql
SELECT municipality, year, count(*)
FROM population
GROUP BY municipality, year
HAVING count(*) > 1;
```

Una tabla vacía y `No data`: ninguna pareja «nombre + año» se repite, así que cada llamada encontrará como mucho una fila. Es una buena costumbre hacer esta comprobación antes de cada unión nueva.

## Dato curioso

Los códigos del INE que hemos usado hoy se asignaron a los municipios desde 1970, por orden alfabético dentro de cada provincia [3]. A un municipio nuevo se le da un código que empieza por nueve, y el código de un municipio desaparecido no se vuelve a usar nunca [3]. Por eso el código es más fiable que el nombre: el nombre puede cambiar, incluso de idioma, pero el código queda unido al lugar para siempre.

## Errores posibles

**Después de unir hay más filas que en la tabla de partida.** Las filas se han multiplicado: a una fila le han encajado varias filas de la segunda tabla. A la clave le falta algo, como nos pasó sin el año.

**Hay menos filas que en la tabla de partida.** Una parte de las filas no ha encontrado pareja. Las buscamos con `LEFT JOIN … IS NULL` y miramos cómo está escrita la clave en las dos tablas.

**`column reference "municipality" is ambiguous`, código `42702`.** Hay una columna con ese nombre en las dos tablas, y el servidor no sabe cuál tomar. Escribimos el nombre de la tabla delante de la columna: `c.municipality`.

**`relation "municipality_codes" already exists`, código `42P07`.** El diccionario ya está creado. No hace falta ejecutar otra vez la nota `CREATE TABLE`.

## Lo que hemos entendido

Las tablas no se unen por el orden de las filas, sino por un valor común: la clave. La unión forma parejas de filas con la misma clave, así que una fila recibe tantas parejas como filas con su clave haya en la segunda tabla. De aquí salen dos reglas:
- a cada valor de la clave, como mucho una fila en la segunda tabla; si no, las filas se multiplican;
- la clave está escrita igual en las dos tablas; si no, las filas desaparecen sin decir nada.

Si un valor no basta, la clave se forma con varios, como «municipio + año». Las filas sin pareja las encuentra `LEFT JOIN … IS NULL`. Los nombres no son fiables, los códigos sí, y el diccionario traduce unos en otros. Después de unir, el número de filas y la suma tienen que coincidir con la tabla de partida.

## Tres preguntas

**1. ¿Por qué, al unir solo por el nombre, ha habido 31 veces más filas?**

:::{dropdown} Respuesta

En la tabla de población, cada municipio tiene 31 filas, una por año. Cada llamada ha encontrado 31 parejas. Se ha incumplido la primera regla: a cada valor de la clave le tiene que corresponder una fila en la segunda tabla.
:::

**2. ¿Por qué han desaparecido al unir las filas de Franco (El), y cómo las hemos encontrado?**

:::{dropdown} Respuesta

En la tabla del INE, este municipio está escrito como «Franco, El». La clave está escrita de otra manera, la pareja no se ha encontrado, y la unión simple solo deja las parejas. Las hemos encontrado con `LEFT JOIN`: deja todas las llamadas, y en las filas sin pareja las columnas de población quedan vacías.
:::

**3. ¿Para qué hace falta el diccionario «nombre → código»?**

:::{dropdown} Respuesta

Los nombres se escriben de formas distintas, pero el código del INE se asigna una sola vez. El diccionario traduce el nombre de los datos del 112 a un código, y con el código y el año la llamada encuentra exactamente una fila de población.
:::

## Calentamiento

Los cinco primeros ejercicios recorren en orden los pasos de la lección con los datos de 2019.

**4. Unimos las filas de Aller de 2019 con la población solo por el nombre. ¿Cuántas filas salen?**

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

**5. Añadimos el año a la clave. ¿Cuántas filas hay ahora?**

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

**6. ¿Qué filas de 2019 no encuentran pareja al unir por el nombre y el año?**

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

Es la nota del paso 6, solo que con el intervalo `BETWEEN '2019-01-01' AND '2019-12-31'`. El primero es Pesoz: 8 incidencias para 147 habitantes, 54,42 por cada 1000. Lena tiene 54 incidencias para 10 890 habitantes, 4,96 por cada 1000. Y otra vez, lo alto de la lista lo ocupa un municipio de unos ciento cincuenta habitantes.

Los tres últimos ejercicios son sobre lo que ya hemos visto.
:::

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
4. INE, «Asturias: Población por municipios y sexo» (tabla 2886) — https://www.ine.es/jaxiT3/Tabla.htm?t=2886. CC BY 4.0, «Elaboración propia con datos extraídos del sitio web del INE: www.ine.es».
5. Ficha de los datos del libro, `data/README.md` — https://github.com/ElviraGD-lab/field-to-code-spatial-sql/blob/main/data/README.md. «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» Todos los números de la lección se han obtenido con consultas a la base de datos.
