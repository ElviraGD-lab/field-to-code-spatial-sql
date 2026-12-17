---
title: "Prólogo. Para qué necesitamos una base de datos"
---

## Nieve sobre árboles con hoja

A finales de octubre de 2018 nevó con fuerza en Asturias. Todavía era otoño, los árboles tenían hoja, y la nieve se acumuló directamente en las copas. Con su peso cayeron cientos de árboles. Un bombero contaba que en sus años de servicio nunca había visto algo así: la nieve doblaba, rompía y arrancaba los árboles como si nada. Somiedo y Teverga seguían sin luz por segundo día, y parte de Quirós también; los árboles caídos ponían difícil el paso a las brigadas que reparaban las líneas y a las quitanieves [1].

Todo eso quedó en los datos. Tenemos una tabla del servicio 112 Asturias: todas las llamadas relacionadas con árboles y líneas eléctricas, día a día, de junio de 2012 a noviembre de 2026 [2]. En un solo día, el 28 de octubre de 2018, hay registradas 259 incidencias en 39 municipios de 78. En Lena, donde está el puerto de Pajares, 20.

Y lo interesante es esto: no fue el día más duro. En la tabla hay un día con todavía más incidencias: el 3 de noviembre de 2019, con 423. ¿Cómo lo sabemos? No a simple vista. La tabla tiene 32 847 filas, y leerlas todas, sumarlas por días y encontrar el más duro es imposible. Le hicimos la pregunta a una base de datos, y respondió en un segundo.

Para eso es este libro. Aprenderemos a hacer nosotros mismos preguntas así a los datos.

## Nuestro proyecto

No aprendemos con ejemplos de manual, sino con un proyecto real. Se llama Pajares y trata del bosque, los temporales y las líneas eléctricas en el norte de España.

Por Puerto de Pajares, entre Asturias y León, pasa una línea eléctrica de 400 kV. En nuestro tramo tiene 33 apoyos y 34 vanos. En temporales así los pueblos se quedan sin luz, y los árboles caídos cortan carreteras y dificultan llegar a las líneas [1]. Por eso, de cada vano queremos saber muchas cosas a la vez: cuánto bosque hay al lado, qué pendiente tiene el terreno, si ha habido incendios cerca, cuántas llamadas al 112 hubo en esa zona en los días de temporal.

Cada una de esas respuestas está en su propio archivo: la tabla de llamadas, el mapa del bosque, los puntos de incendio, el relieve. Mientras son archivos separados, hay que juntarlos a mano, y al cabo de un mes ya nadie sabe qué archivo es el correcto. Cuando todo está en una sola base de datos, simplemente preguntamos, y la base de datos responde.

## Qué es una base de datos y por qué PostgreSQL

Una base de datos es un programa que guarda los datos, vigila que no entren errores en ellos y responde a las preguntas. Las preguntas se le hacen en un lenguaje especial, SQL.

Nosotros usamos PostgreSQL. Es una base de datos abierta y gratuita, una de las más utilizadas del mundo [3]. Tiene un complemento, PostGIS, que le enseña a entender puntos, líneas y polígonos. Así podemos preguntar también por el lugar: en qué municipio está un foco de incendio, qué hay a menos de 500 metros de un vano, cuánto bosque hay a lo largo del conductor. PostgreSQL y PostGIS aparecen nombrados tal cual en ofertas de empleo para ingenieros geoespaciales en España [4].

## Cómo vamos a aprender

Empezamos desde cero. De antemano solo hay que saber lo que sabe cualquier ingeniero que haya trabajado con mapas. No hace falta saber de bases de datos ni de programación.

«Nosotros» somos todos los que estudiamos este libro juntos: ingenieros que quieren aprender a trabajar con datos como se trabaja en las empresas.

Primero aprendemos el lenguaje SQL con la tabla de llamadas al 112. Después, con PostGIS, añadimos el mapa: municipios, bosque, incendios, carreteras, relieve. Después construimos la base de datos de nuestra línea del puerto de Pajares. Y al final nos preparamos para el trabajo en una empresa y para la entrevista de trabajo.

Cada lección es una idea. Primero entendemos para qué sirve, después la hacemos con nuestras manos y miramos qué ha salido. Todos los programas son gratuitos y funcionan en Mac, Windows y Linux.

## Fuentes

1. La Voz del Trubia, 29.10.2018, «Somiedo, Teverga y parte de Quirós siguen sin luz por la nieve» — https://lavozdeltrubia.es/2018/10/29/somiedo-teverga-y-parte-de-quiros-siguen-sin-luz-por-el-temporal/ (comprobado el 14.12.2026).
2. Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026. Los números se han calculado con esta tabla el 10.12.2026. Son llamadas al 112, no daños comprobados: un mismo caso puede aparecer en varias filas.
3. Stack Overflow Developer Survey 2025, «Technology» — https://survey.stackoverflow.co/2025/technology/ ; resumen por años: EDB, «PostgreSQL's incredible trip to the top with developers» — https://enterprisedb.com/blog/postgresqls-incredible-trip-top-developers-0 (comprobado el 01.12.2026).
4. Ofertas de empleo para ingenieros geoespaciales en España, en agencias públicas, empresas privadas y universidades, consultadas el 01–03.12.2026. No damos enlaces: las ofertas de empleo se retiran pronto.

Datos de la línea: proyecto Pajares; contienen información de OpenStreetMap, © OpenStreetMap contributors (ODbL 1.0); «Obra derivada de LiDAR-PNOA-cob3 2022-2025 CC-BY 4.0 scne.es».
