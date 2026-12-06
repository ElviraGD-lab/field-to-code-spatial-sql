---
title: "Prólogo. Para qué necesita un ingeniero una base de datos"
---

Este libro es el cuarto de la serie *From Field to Code*. La serie nació de una historia sencilla: muchos años de trabajo en campo y, después, la decisión de aprender desde cero la ingeniería geoespacial moderna para hacer cosas útiles para la gente. Cada libro enseña una herramienta, y la aplicamos enseguida a un proyecto real.

El proyecto se llama Pajares. Trata del bosque, los temporales y las líneas eléctricas en el norte de España y se sostiene sobre tres preguntas: cómo crece el bosque a lo largo de las líneas, qué temporales y cortes de suministro ha habido ya aquí y dónde es más probable que los árboles caigan sobre los conductores.

La herramienta de este libro es la base de datos. En la práctica son tres cosas que trabajan juntas. SQL es el lenguaje con el que hacemos preguntas a los datos. PostgreSQL es el servidor que guarda los datos y responde. PostGIS es la extensión que enseña a PostgreSQL a entender puntos, líneas y polígonos. Esta combinación se nombra expresamente en ofertas de empleo para ingenieros geoespaciales; más abajo damos algunos ejemplos. Pero es mejor no empezar por las ofertas, sino por un día.

## 28 de octubre de 2018

A finales de octubre de 2018 cayó en Asturias una nevada temprana de nieve húmeda. Los árboles todavía tenían hoja, y la nieve se acumuló directamente en las copas. Los troncos se doblaban y se partían, los árboles caían arrancados de raíz sobre las carreteras y los conductores, y estorbaban a las brigadas que iban a reparar las líneas [1].

Lo que pasó esos días se ve en los datos del servicio 112 Asturias. Tenemos una tabla con todas las incidencias relacionadas con árboles y líneas eléctricas. En tres días, del 27 al 29 de octubre, hay registradas 361 incidencias. Solo el 28 de octubre, 259, en 39 municipios de 78. En Lena, donde está Puerto de Pajares, 20.

| Qué hay registrado del 27 al 29 de octubre de 2018 | Incidencias |
|---|---|
| Árbol o rama sobre vía o vehículo | 180 |
| Caída de árbol | 107 |
| Falta de suministro eléctrico | 45 |
| Caída de tendido eléctrico o poste | 25 |
| Árbol o rama sobre tendido eléctrico | 4 |

Estos números hay que leerlos con honestidad. Son llamadas al 112, no daños comprobados: un mismo caso puede aparecer en varias filas, y «Falta de suministro eléctrico» son solo quienes llamaron al 112, no todos los cortes de suministro [2].

Ahora imaginemos que la pregunta no es sobre un solo día. La tabla del 112 va de junio de 2012 a noviembre de 2026 y tiene 32 847 filas. ¿Qué días hubo temporal? ¿En qué municipios caen más árboles, y no será porque allí hay más bosque? ¿Cuántas veces ha sufrido la línea del puerto? A simple vista eso no se encuentra en un archivo así, y una tabla dinámica de Excel responderá a la primera pregunta y se romperá en la segunda, donde hace falta un mapa y un segundo conjunto de datos. Ahí es donde hace falta una base de datos.

## La pregunta que da sentido a todo

Por Puerto de Pajares, entre Asturias y León, pasa una línea eléctrica de 400 kV. En nuestro tramo tiene 33 apoyos y 34 vanos. La línea cruza la cordillera: nueve apoyos están en Asturias, en el municipio de Lena; uno, justo en el límite, y los 23 restantes, ya en León.

La norma española para líneas aéreas, la ITC-LAT 07, exige eliminar los árboles que, al inclinarse o al caer, pueden alcanzar los conductores [3]. En el fondo es geometría: la altura del árbol y la distancia al conductor. Pero a lo largo de una línea de montaña hay muchísimos árboles así, y la norma no dice por cuáles empezar.

Para decidir por cuáles, de cada vano hay que saber muchas cosas a la vez: cuánto bosque hay al lado, qué pendiente tiene el terreno, en qué municipio está, si ha habido incendios cerca, cuántas incidencias del 112 hubo allí en los días de temporal. Cada una de esas respuestas está en su propio conjunto de datos, en su propio formato y, a menudo, en su propio sistema de coordenadas. La respuesta a la pregunta del proyecto solo aparece cuando todos los conjuntos están reunidos y se les pueden hacer preguntas.

## Qué cambia una base de datos

Mientras los datos están en archivos, cada pregunta se resuelve a mano: abrir varias capas, unirlas, guardar el resultado en un archivo nuevo. Al cabo de un mes ya nadie sabe qué archivo es el correcto ni de dónde ha salido el número del informe.

Una base de datos funciona de otra manera. Los datos están en un solo lugar y relacionados entre sí: el vano conoce sus dos apoyos; la incidencia, su municipio, y esa relación no hay que reconstruirla cada vez. Los datos se comprueban al escribirlos: la base de datos no acepta una palabra en una columna de números, un 31 de febrero ni una referencia a un municipio que no existe. Una pregunta a la base de datos es un texto de unas pocas líneas en SQL. Se puede guardar junto al resultado, ejecutar dentro de un año con datos nuevos y pasar a un compañero, que obtendrá el mismo número en su ordenador. Para un ingeniero y para un científico esto es lo principal: un resultado que no se puede repetir ni comprobar no cuenta como resultado.

Y con PostGIS el espacio pasa a formar parte de la pregunta. Preguntamos directamente: en qué municipio está cada foco de incendio, qué hay a menos de 500 metros del vano, cuánto bosque hay en la franja a lo largo del conductor. El proyecto no puede prescindir de esto: todas sus preguntas tocan varios conjuntos a la vez, y las respuestas tienen que poder comprobarse.

## Por qué PostgreSQL y PostGIS

PostgreSQL es un sistema abierto y gratuito. En la encuesta de desarrolladores de Stack Overflow lleva tres años seguidos, de 2023 a 2025, como la base de datos más utilizada [4]. PostGIS le añade la geometría y cientos de funciones espaciales.

Y es una herramienta de trabajo del ingeniero geoespacial, no un juguete para aprender. En ofertas de empleo en España, PostgreSQL y PostGIS se nombran tal cual: en la Agencia de Medio Ambiente y Agua de Andalucía, en Xcalibur MPH Spain en Madrid y en el proyecto de investigación DIVERSE de la Universitat Pompeu Fabra en Barcelona [5].

## Qué aprenderemos y cómo

Al final del libro hacemos solos, sin ayuda, lo que hace en una empresa un ingeniero geoespacial que trabaja con bases de datos. Instalamos PostgreSQL con PostGIS. Traemos a la base de datos CSV, shapefile, GeoPackage y raster. Organizamos las tablas para que la propia base de datos no deje pasar errores y vigile ella sola las relaciones. Hacemos preguntas a los datos en SQL, desde una selección sencilla hasta informes complejos, y preguntas espaciales en PostGIS. Comprobamos que podemos fiarnos de la respuesta, lo hacemos todo rápido y de forma repetible, y entregamos el resultado a QGIS, a un archivo, a Python y a los compañeros. Es una base sólida: todo lo que va más allá se aprende rápido, con la documentación, en el trabajo y cuando haga falta.

Avanzamos en cuatro pasos, y después de cada uno tenemos una base de datos que funciona y que se ve en el mapa. Primero, el lenguaje SQL con el archivo real del 112: cargamos, convertimos el texto en tablas bien hechas, preguntamos, contamos, relacionamos. Después, PostGIS: municipios, mapa forestal, focos de incendio detectados por satélite, carreteras, líneas, relieve, y al final toda la base de datos de Asturias se monta con un solo comando. Después, la base de datos del propio proyecto Pajares: la línea de 400 kV del puerto y todo lo que sabemos de cada uno de sus vanos. Y por último, aquello sin lo que no hay trabajo en una empresa: permisos, copias de seguridad, Python, contenedores y preguntas de entrevista de trabajo.

Trabajamos como se trabaja en una empresa: las consultas las escribimos en DBeaver, las capas las miramos en QGIS y los archivos los traemos a la base de datos con el programa `ogr2ogr`. Todos los programas son gratuitos y existen para Mac, Windows y Linux.

Cada lección es un tema visto entero. Primero miramos la tarea desde arriba y entendemos para qué sirve. Después avanzamos por partes: entendemos cómo funciona, lo hacemos con nuestras manos, miramos el resultado y acordamos qué se deduce de ello. Al final reunimos lo que hemos aprendido, y después vienen preguntas y ejercicios con respuestas.

De antemano solo hay que saber lo que sabe cualquier ingeniero que haya trabajado con mapas y con QGIS. No hace falta saber de bases de datos ni de programación.

## Fuentes

1. La Voz del Trubia, 29.10.2018, «Somiedo, Teverga y parte de Quirós siguen sin luz por el temporal» — https://lavozdeltrubia.es/2018/10/29/somiedo-teverga-y-parte-de-quiros-siguen-sin-luz-por-el-temporal/
2. Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026. Los números del 27–29.10.2018 se han calculado a partir de esta tabla (comprobado el 06.12.2026); cómo leer los datos, según el informe de SEPA que los acompaña.
3. Real Decreto 223/2008, ITC-LAT 07, apartado 5.12.1 — https://normatia.com/es/normativa/reglamento-lineas-alta-tension/2025/instruccion-tecnica-complementaria-itc-lat-07-lineas-aereas-con-conductores/
4. Stack Overflow Developer Survey 2025, «Technology» — https://survey.stackoverflow.co/2025/technology/ ; resumen por años: EDB, «PostgreSQL's incredible trip to the top with developers» — https://enterprisedb.com/blog/postgresqls-incredible-trip-top-developers-0 (comprobado el 01.12.2026).
5. Ofertas de empleo: Agencia de Medio Ambiente y Agua de Andalucía, «Técnico Facultativo desarrollador SIG» — https://www.juntadeandalucia.es/organismos/amaya/estructura/transparencia/empleo-publico/ofertas-empleo/detalle/657082.html (comprobado el 01.12.2026); Xcalibur MPH Spain, «Junior GIS Technician», Madrid — https://www.simplyhired.es/job/trDGcJi0RY_53QHdQzSh0KFqade3LUERGn6gcXJnaRszWS4qUbu2_g (comprobado el 03.12.2026); Universitat Pompeu Fabra, proyecto ERC DIVERSE, «Database and GIS Specialist», Barcelona, 01.04.2026 — https://www.upf.edu/web/diverse/news/-/asset_publisher/Ts1ogjdM2g42/content/research-position-open-database-and-gis-specialist/maximized (comprobado el 03.12.2026).

Datos del 112: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» Datos de los apoyos y los vanos: proyecto Pajares; contienen información de OpenStreetMap, © OpenStreetMap contributors (ODbL 1.0); «PNOA cedido por © Instituto Geográfico Nacional».
