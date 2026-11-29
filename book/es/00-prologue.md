---
title: "Prólogo. Una pregunta y muchos archivos"
---

**Para decidir qué vanos de la línea revisamos primero, necesitamos datos de una decena de archivos distintos. Una base de datos los reúne en un solo sitio y guarda cada una de nuestras preguntas como un texto que se puede comprobar y repetir.**

## Octubre de 2018 en las montañas de Asturias

En los últimos días de octubre de 2018, el invierno llegó pronto a las montañas de Asturias, una región del norte de España. Una nevada fuerte cayó sobre árboles que todavía tenían las hojas. Con el peso, cayeron cientos de árboles. Cortaron las carreteras y no dejaban pasar ni a las brigadas de reparación ni a las quitanieves [1].

Al tercer día, el 30 de octubre, el 112 todavía contaba 4679 personas sin electricidad. Entre ellas había 679 clientes de Viesgo, 384 de ellos en Pajares [2].

El Puerto de Pajares es un puerto de montaña entre Asturias y León. Por él pasan una carretera, el ferrocarril y líneas de alta tensión.

**En la montaña, una avería en la línea y la carretera cortada para llegar hasta ella suelen coincidir en el mismo día.**

## La pregunta del ingeniero

Por el Puerto de Pajares pasa un corredor de líneas de 400 kV. En nuestro proyecto son cinco tramos de línea: 33 apoyos y 34 vanos, unos 9,5 km en total. Un vano son los conductores que van entre dos apoyos contiguos.

Antes del invierno no hay gente ni tiempo para todo. El ingeniero responsable de las líneas tiene que decidir qué vanos se revisan primero.

La norma de líneas aéreas, la ITC-LAT 07, en su apartado 5.12.1, exige talar los árboles que al caer puedan alcanzar los conductores [3]. Es decir, la norma plantea una pregunta de **distancia**: lo cerca que está el árbol del conductor y la altura que tiene.

Pero la distancia sola no basta. Para cada vano también necesitamos saber:

- qué bosque hay a lo largo del vano y qué altura tiene;
- qué pendiente tiene el terreno que hay debajo;
- si ese bosque ha ardido en los últimos años: los árboles quemados están más débiles y pueden caer sobre la línea [4];
- si hay cerca una carretera por la que la brigada pueda llegar al apoyo;
- en qué municipio está el vano.

**O sea, la respuesta a una sola pregunta sale de cinco conjuntos de datos distintos.**

## Dónde están las respuestas

Todos estos datos existen, y todos son abiertos. Pero cada conjunto vive en su propio archivo, con su propio formato y, a menudo, en su propio sistema de coordenadas:

- los apoyos y los vanos, en tablas CSV y en archivos GeoPackage;
- los usos del suelo y el bosque, en una capa aparte;
- el relieve, en un ráster de 2 metros de resolución;
- los municipios y las carreteras, de OpenStreetMap;
- las detecciones de incendio por satélite, del archivo de NASA FIRMS [5].

Mientras hay dos archivos, podemos abrirlos en QGIS y mirarlos. Cuando hay diez, empiezan los problemas:

1. **Lo repetimos todo a mano.** Cada vez abrimos los archivos de nuevo y repetimos los mismos pasos.
2. **Datos nuevos, vuelta a empezar.** Llega una toma de datos nueva y hay que repetir todo el cálculo.
3. **Las copias dejan de coincidir.** Un compañero trabaja con su propia copia del archivo, y nos salen números distintos.
4. **Comprobar es difícil.** Los pasos no están escritos en ningún sitio, y el resultado de otra persona hay que reconstruirlo de memoria.

**El problema no son los datos en sí, sino que están dispersos y que lo que hacemos con ellos no queda escrito en ningún sitio.**

## Los datos también engañan

Hay un segundo problema: los propios datos hay que comprobarlos. El archivo FIRMS guarda los puntos en los que el satélite ha detectado mucho calor. Pero el calor no siempre es un incendio. Cada detección del archivo tiene un tipo, y uno de los tipos es una fuente de calor terrestre persistente, por ejemplo una fábrica [5]. Si no quitamos esas detecciones, en el mapa de incendios aparecerán fábricas.

**Así que, antes de responder a la pregunta, hay que comprobar los datos. Y hacerlo de forma que la comprobación se pueda repetir.**

## Qué nos da una base de datos

Una base de datos resuelve los dos problemas a la vez:

- **Todos los datos en un solo sitio.** Apoyos, bosque, relieve, carreteras e incendios están juntos, en el mismo sistema de coordenadas, y todos los ven: psql, QGIS, Python y el compañero.
- **El servidor mantiene el orden.** No nos deja escribir texto en la columna de la altura ni perder la relación entre un vano y sus apoyos.
- **La pregunta queda escrita.** Una consulta SQL es, en sí misma, la descripción de lo que hemos hecho. Podemos releerla, pasársela a un compañero y volver a ejecutarla con datos nuevos.
- **La geometría, dentro del SQL.** Con la extensión PostGIS, la pregunta «qué árboles están más cerca del conductor que su propia altura» se convierte en una sola consulta.

## Nuestra pregunta

**¿Qué vanos de las líneas del Puerto de Pajares están más amenazados por el bosque y los incendios, y cómo nos ayuda una base de datos a encontrarlos y a comprobarlo?**

## Preguntas para un ingeniero

1. *¿Qué pregunta plantea la norma ITC-LAT 07 y por qué es una pregunta de distancia?*

   :::{dropdown} Respuesta

   Si un árbol, al caer, puede alcanzar el conductor. Para responder hay que saber a qué distancia del conductor está el árbol y qué altura tiene.

   :::

2. *¿Por qué diez archivos son incómodos, aunque cada uno sea bueno?*

   :::{dropdown} Respuesta

   Porque cada vez hay que abrirlo todo y repetirlo a mano, las copias de los compañeros dejan de coincidir y es difícil comprobar un resultado, ya que los pasos no están escritos en ningún sitio.

   :::

3. *¿Qué pasa si usamos todas las detecciones de FIRMS sin comprobarlas?*

   :::{dropdown} Respuesta

   Las fuentes de calor persistentes, como las fábricas, aparecerán en el mapa como incendios.

   :::

## Fuentes

1. La Voz del Trubia, 29.10.2018, «Somiedo, Teverga y parte de Quirós siguen sin luz por el temporal». https://lavozdeltrubia.es/2018/10/29/somiedo-teverga-y-parte-de-quiros-siguen-sin-luz-por-el-temporal/ (consultado el 29/11/2026)
2. OKDiario, 30.10.2018. https://okdiario.com/espana/temporal-deja-sin-luz-tres-dias-mas-4-500-personas-asturias-3291859 (consultado el 29/11/2026)
3. ITC-LAT 07 (RD 223/2008), apartado 5.12.1. https://normatia.com/es/normativa/reglamento-lineas-alta-tension/2025/instruccion-tecnica-complementaria-itc-lat-07-lineas-aereas-con-conductores/ (consultado el 29/11/2026)
4. BPA (Bonneville Power Administration), Wildfires & Public Safety. https://www.bpa.gov/learn-and-participate/community-education/wildfires-and-public-safety (consultado el 29/11/2026)
5. NASA FIRMS, archivo VIIRS S-NPP 375 m; campo TYPE: 2 — fuente de calor terrestre persistente. https://firms.modaps.eosdis.nasa.gov/download/ (consultado el 29/11/2026)
