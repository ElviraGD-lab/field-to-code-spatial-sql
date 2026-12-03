---
title: "Prólogo. Para qué necesita un ingeniero una base de datos"
---

## De dónde viene este libro

Este libro es el cuarto de la serie *From Field to Code*. La serie es el diario de camino de un ingeniero que ha trabajado muchos años en campo y que ahora aprende desde cero la ingeniería geoespacial moderna. En cada libro aprendemos una herramienta y hacemos con ella, enseguida, una parte de un proyecto real.

El proyecto se llama Pajares. Trata del bosque, los temporales y las líneas eléctricas en el norte de España y tiene tres partes: cómo crece el bosque a lo largo de las líneas, qué temporales y cortes de suministro ha habido ya aquí, y dónde es más probable que los árboles caigan sobre los conductores.

La herramienta de este libro es la base de datos: el lenguaje SQL, el servidor PostgreSQL y su extensión PostGIS, que sabe trabajar con puntos, líneas y polígonos. A continuación vemos para qué le sirve al proyecto y por qué no se puede prescindir de ella.

## Un día: 28 de octubre de 2018

A finales de octubre de 2018 cayó en Asturias una nevada temprana de nieve húmeda. Los árboles todavía tenían hoja. La nieve se acumuló en las copas, y los árboles se doblaban, se partían o caían arrancados de raíz. Los árboles caídos cortaron las carreteras y entorpecieron el trabajo de las brigadas que reparaban las líneas [1].

Tenemos los datos del servicio 112 Asturias sobre las llamadas relacionadas con árboles y líneas. En tres días, del 27 al 29 de octubre de 2018, hay registradas 361 llamadas. Solo el 28 de octubre, 259, en 39 municipios de 78. En el municipio de Lena, donde está Puerto de Pajares, ese día hubo 20.

| Qué hay registrado del 27 al 29 de octubre de 2018 | Llamadas |
|---|---|
| Árbol o rama sobre vía o vehículo | 180 |
| Caída de árbol | 107 |
| Falta de suministro eléctrico | 45 |
| Caída de tendido eléctrico o poste | 25 |
| Árbol o rama sobre tendido eléctrico | 4 |

Estos números hay que leerlos con cuidado. Son llamadas, no daños comprobados. Un mismo caso puede aparecer en varias filas. «Falta de suministro eléctrico» son solo los casos en que la gente llamó al 112, no todos los cortes de suministro [2].

## Qué pregunta hace el proyecto

Por Puerto de Pajares, entre Asturias y León, pasa una línea eléctrica de 400 kV. En el tramo con el que trabajamos tiene 33 apoyos y 34 vanos. La línea cruza el puerto: nueve apoyos están en Asturias, en el municipio de Lena; uno, justo en el límite, y los 23 restantes, ya en León. Para la base de datos esto es importante: los datos de las dos regiones vienen de fuentes distintas, y no todo existe para las dos. Las llamadas al 112, por ejemplo, solo las tenemos de Asturias.

La norma española para líneas aéreas, la ITC-LAT 07, exige eliminar los árboles que, al inclinarse o al caer, pueden alcanzar los conductores [3]. Es una cuestión de geometría: la altura del árbol y la distancia al conductor. A lo largo de una línea de montaña hay muchos árboles así, y la norma no dice por cuáles empezar.

Para responder hay que saber muchas cosas a la vez de cada vano: cuánto bosque hay al lado, qué pendiente tiene el terreno, en qué municipio está, si ha habido incendios cerca, cuántas veces se llamó al 112 desde ese municipio en los días de temporal. Ninguna de esas respuestas está en un solo archivo.

## Qué datos necesitamos

| Qué | Formato | Cuánto |
|---|---|---|
| apoyos, vanos, tramos | tres archivos CSV | 33, 34 y 5 filas |
| franja de 100 m a lo largo de la línea | GeoPackage | 2 polígonos |
| municipios de Asturias y León | shapefile | 78 y 211 municipios [6] |
| focos de incendio detectados por satélite, Asturias y León, 2012–2025 | GeoPackage | más de 12 000 puntos: solo en Asturias, 12 585 |
| bosque y usos del suelo a ambos lados del puerto | GeoPackage | lo contaremos en la lección |
| relieve con paso de malla de 2 m | GeoTIFF | raster |
| llamadas al 112 Asturias, 2012–2026 | CSV | 32 847 filas |

Siete conjuntos, cuatro formatos. Además, las capas están en sistemas de coordenadas distintos: unas en grados, otras en metros.

Mientras los datos están en archivos, cada pregunta se resuelve a mano: abrir varias capas, unirlas, guardar el resultado en un archivo nuevo. Al cabo de un mes ya es difícil decir qué archivo es el correcto y cómo se obtuvo el número del informe.

## Qué da una base de datos

**Los datos están en un solo lugar y relacionados.** El vano conoce sus dos apoyos; el apoyo, su municipio. La relación se guarda en la base de datos y no hay que reconstruirla cada vez.

**Los datos se comprueban al escribirlos.** La base de datos no acepta una palabra en la columna de la altura ni un segundo apoyo con la misma etiqueta.

**La pregunta es un texto.** Una consulta en SQL ocupa unas pocas líneas. Se puede guardar junto al resultado, ejecutar dentro de un año con datos nuevos y pasar a un compañero. Él leerá cómo se obtuvo el número y lo obtendrá en su ordenador. Para la ciencia y para la ingeniería esto es lo principal: un resultado que no se puede repetir ni comprobar no cuenta como resultado.

**El espacio pasa a formar parte de la pregunta.** Con PostGIS preguntamos con palabras: qué apoyos están dentro de este municipio, qué hay a menos de 500 metros del vano, cuánto bosque hay en la franja a lo largo del conductor.

Por eso el proyecto no puede prescindir de la base de datos: sus preguntas tocan siempre varios conjuntos a la vez, y las respuestas tienen que poder comprobarse.

## Por qué PostgreSQL y PostGIS

PostgreSQL es un sistema abierto y gratuito. En la encuesta de desarrolladores de Stack Overflow lleva tres años seguidos, de 2023 a 2025, como la base de datos más utilizada [4]. PostGIS le añade la geometría y cientos de funciones espaciales.

Es también la herramienta de trabajo del ingeniero geoespacial. En las ofertas de empleo para especialistas en GIS en España, PostgreSQL y PostGIS se nombran directamente en el texto de la oferta: así ocurre en la Agencia de Medio Ambiente y Agua de Andalucía, en Xcalibur MPH Spain en Madrid y en el proyecto de investigación DIVERSE de la Universitat Pompeu Fabra en Barcelona [5].

El propio proyecto Pajares guarda los datos en archivos abiertos y calcula en DuckDB, una base de datos sin servidor. El lenguaje es el mismo: SQL. Aprendemos con un servidor PostgreSQL porque así se trabaja en las empresas, y al final del libro llevamos las mismas consultas a DuckDB.

## Cómo vamos a aprender

Construimos una sola base de datos, de vacía a terminada, y aprendemos solo lo que hace falta para ello.

1. **Tablas y preguntas.** Apoyos, vanos, tramos. La base de SQL: crear una tabla, cargar datos, seleccionar filas, calcular totales, unir tablas.
2. **El espacio.** Los apoyos se convierten en puntos y los vanos en líneas; a la base de datos llegan los municipios, el relieve y los focos de incendio. La base de PostGIS. Al final, toda la base de datos se monta con un solo comando.
3. **Más a fondo.** Consultas complejas, velocidad, trabajo a lo largo de la línea, el bosque junto al conductor. Aquí montamos una tabla: qué sabemos de cada vano.
4. **El catálogo de llamadas al 112.** Fechas, carga con comprobación, mapa de llamadas.
5. **La base de datos en la empresa.** Permisos, copias, automatización, Python, QGIS, DuckDB y un repaso de preguntas de entrevista de trabajo.

Cada lección desarrolla un tema por completo. Cada comando lo ejecutamos nosotros mismos y mostramos la respuesta real del servidor. Los errores que enseñan algo se quedan en el texto. Trabajamos en Mac; donde Windows y Linux son distintos, se dice en ese mismo punto. Al final de cada lección hay preguntas y ejercicios con respuestas.

De antemano solo hay que saber lo que sabe un ingeniero que ha trabajado con mapas y con QGIS. No hace falta saber de bases de datos ni de programación.

## Fuentes

1. La Voz del Trubia, 29.10.2018, «Somiedo, Teverga y parte de Quirós siguen sin luz por el temporal» — https://lavozdeltrubia.es/2018/10/29/somiedo-teverga-y-parte-de-quiros-siguen-sin-luz-por-el-temporal/
2. Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026. Los números del 27–29.10.2018 se han calculado a partir de esta tabla el 01.12.2026; cómo leer los datos, según el informe de SEPA que los acompaña.
3. Real Decreto 223/2008, ITC-LAT 07, apartado 5.12.1 — https://normatia.com/es/normativa/reglamento-lineas-alta-tension/2025/instruccion-tecnica-complementaria-itc-lat-07-lineas-aereas-con-conductores/
4. Stack Overflow Developer Survey 2025, «Technology» — https://survey.stackoverflow.co/2025/technology/ ; resumen por años: EDB, «PostgreSQL's incredible trip to the top with developers» — https://enterprisedb.com/blog/postgresqls-incredible-trip-top-developers-0 (comprobado el 01.12.2026).
5. Ofertas de empleo: Agencia de Medio Ambiente y Agua de Andalucía, «Técnico Facultativo desarrollador SIG» — https://www.juntadeandalucia.es/organismos/amaya/estructura/transparencia/empleo-publico/ofertas-empleo/detalle/657082.html (comprobado el 01.12.2026); Xcalibur MPH Spain, «Junior GIS Technician», Madrid — https://www.simplyhired.es/job/trDGcJi0RY_53QHdQzSh0KFqade3LUERGn6gcXJnaRszWS4qUbu2_g (comprobado el 03.12.2026); Universitat Pompeu Fabra, proyecto ERC DIVERSE, «Database and GIS Specialist», Barcelona, 01.04.2026 — https://www.upf.edu/web/diverse/news/-/asset_publisher/Ts1ogjdM2g42/content/research-position-open-database-and-gis-specialist/maximized (comprobado el 03.12.2026).
6. INE, «Número de municipios por provincias, comunidades autónomas e islas» — https://ine.es/daco/daco42/codmun/cod_num_muni_provincia_ccaa.htm (comprobado el 03.12.2026).

Datos de los apoyos y los vanos: proyecto Pajares; contienen información de OpenStreetMap, © OpenStreetMap contributors (ODbL 1.0); «PNOA cedido por © Instituto Geográfico Nacional». Focos de incendio: NASA FIRMS: «We acknowledge the use of data and/or imagery from NASA's Fire Information for Resource Management System (FIRMS) (https://earthdata.nasa.gov/firms), part of NASA's Earth Science Data and Information System (ESDIS).» Municipios: «BDLJE CC-BY 4.0 ign.es» (Instituto Geográfico Nacional, Divisiones Administrativas de España). Bosque y usos del suelo: © OpenStreetMap contributors (ODbL 1.0). Relieve: «Obra derivada de MDT02-cob2 2015-2021 CC-BY 4.0 scne.es».
