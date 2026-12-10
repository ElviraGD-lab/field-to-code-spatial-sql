---
title: "Prólogo. Para qué necesitamos una base de datos"
---

## Nieve sobre árboles con hoja

A finales de octubre de 2018 nevó con fuerza en Asturias. Todavía era otoño, los árboles tenían hoja, y la nieve húmeda se acumuló directamente en las copas. Con su peso, los árboles se partían y caían a cientos: sobre las carreteras, sobre los coches, sobre los cables. Un bombero contaba a los periodistas que nunca habían visto algo así: la nieve partía y doblaba los árboles como si no pesaran nada. Somiedo, Teverga y parte de Quirós llevaban dos días sin luz, y los árboles caídos no dejaban llegar a las brigadas de reparación hasta las líneas [1].

Todo eso quedó en los datos. Tenemos una tabla del servicio 112 Asturias: todas las llamadas relacionadas con árboles y líneas eléctricas, día a día, de junio de 2012 a noviembre de 2026 [2]. En un solo día, el 28 de octubre de 2018, hay registradas 259 incidencias en 39 municipios de 78. En Lena, donde está Puerto de Pajares, 20.

Y lo interesante es esto: no fue el día más duro. En la tabla hay un día con todavía más incidencias: el 3 de noviembre de 2019, con 423. ¿Cómo lo sabemos? No a simple vista. La tabla tiene 32 847 filas, y leerlas todas, sumarlas por días y encontrar el más duro es imposible. Le hicimos la pregunta a una base de datos, y respondió en un segundo.

Para eso es este libro. Aprenderemos a hacer nosotros mismos preguntas así a los datos.

## Nuestro proyecto

No aprendemos con ejemplos de manual, sino con un proyecto real. Se llama Pajares y trata del bosque, los temporales y las líneas eléctricas en el norte de España.

Por Puerto de Pajares, entre Asturias y León, pasa una línea eléctrica de 400 kV. En nuestro tramo tiene 33 apoyos y 34 vanos. Cuando en un temporal un árbol cae sobre el conductor, los pueblos se quedan sin luz, y a veces también sin carretera. Por eso, de cada vano queremos saber muchas cosas a la vez: cuánto bosque hay al lado, qué pendiente tiene el terreno, si ha habido incendios cerca, cuántas llamadas al 112 hubo en esa zona en los días de temporal.

Cada una de esas respuestas está en su propio archivo: la tabla de llamadas, el mapa del bosque, los puntos de incendio, el relieve. Mientras son archivos separados, hay que juntarlos a mano, y al cabo de un mes ya nadie sabe qué archivo es el correcto. Cuando todo está en una sola base de datos, simplemente preguntamos, y la base de datos responde.

## Qué es una base de datos y por qué PostgreSQL

Una base de datos es un programa que guarda los datos, vigila que no entren errores en ellos y responde a las preguntas. Las preguntas se le hacen en un lenguaje especial, SQL.

Nosotros usamos PostgreSQL. Es una base de datos abierta y gratuita, una de las más utilizadas del mundo [3]. Tiene un complemento, PostGIS, que le enseña a entender puntos, líneas y polígonos. Así podemos preguntar también por el lugar: en qué municipio está un foco de incendio, qué hay a menos de 500 metros de un vano, cuánto bosque hay a lo largo del conductor. PostgreSQL y PostGIS aparecen nombrados tal cual en ofertas de empleo para ingenieros geoespaciales en España [4].

## Cómo vamos a aprender

Empezamos desde cero. De antemano solo hay que saber lo que sabe cualquier ingeniero que haya trabajado con mapas. No hace falta saber de bases de datos ni de programación.

«Nosotros» somos todos los que estudiamos este libro juntos: ingenieros que quieren aprender a trabajar con datos como se trabaja en las empresas.

Primero aprendemos el lenguaje SQL con la tabla de llamadas al 112. Después, con PostGIS, añadimos el mapa: municipios, bosque, incendios, carreteras, relieve. Después construimos la base de datos de nuestra línea de Puerto de Pajares. Y al final nos preparamos para el trabajo en una empresa y para la entrevista de trabajo.

Cada lección es una idea. Primero entendemos para qué sirve, después la hacemos con nuestras manos y miramos qué ha salido. Todos los programas son gratuitos y funcionan en Mac, Windows y Linux.

## Fuentes

1. La Voz del Trubia, 29.10.2018, «Somiedo, Teverga y parte de Quirós siguen sin luz por el temporal» — https://lavozdeltrubia.es/2018/10/29/somiedo-teverga-y-parte-de-quiros-siguen-sin-luz-por-el-temporal/ (comprobado el 10.12.2026).
2. Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026. Los números se han calculado con esta tabla el 10.12.2026. Son llamadas al 112, no daños comprobados: un mismo caso puede aparecer en varias filas.
3. Stack Overflow Developer Survey 2025, «Technology» — https://survey.stackoverflow.co/2025/technology/ ; resumen por años: EDB, «PostgreSQL's incredible trip to the top with developers» — https://enterprisedb.com/blog/postgresqls-incredible-trip-top-developers-0 (comprobado el 01.12.2026).
4. Ofertas de empleo: Agencia de Medio Ambiente y Agua de Andalucía, «Técnico Facultativo desarrollador SIG» — https://www.juntadeandalucia.es/organismos/amaya/estructura/transparencia/empleo-publico/ofertas-empleo/detalle/657082.html (comprobado el 01.12.2026); Xcalibur MPH Spain, «Junior GIS Technician», Madrid — https://www.simplyhired.es/job/trDGcJi0RY_53QHdQzSh0KFqade3LUERGn6gcXJnaRszWS4qUbu2_g (comprobado el 03.12.2026); Universitat Pompeu Fabra, proyecto ERC DIVERSE, «Database and GIS Specialist», Barcelona — https://www.upf.edu/web/diverse/news/-/asset_publisher/Ts1ogjdM2g42/content/research-position-open-database-and-gis-specialist/maximized (comprobado el 03.12.2026).

Datos de la línea: proyecto Pajares; contienen información de OpenStreetMap, © OpenStreetMap contributors (ODbL 1.0); «PNOA cedido por © Instituto Geográfico Nacional».
