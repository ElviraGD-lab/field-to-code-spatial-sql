---
title: "Cómo trabajar con el libro"
---

**Este libro es el diario de trabajo de un proyecto. Aprendemos PostgreSQL y PostGIS desde cero y los aplicamos enseguida a una tarea real: encontrar los vanos de las líneas de alta tensión que más amenazados están por el bosque y los incendios.**

## Para quién es este libro

Para ingenieros y técnicos que han trabajado en campo y quieren trabajar con datos espaciales como se hace hoy en las empresas. Para topógrafos, forestales, profesionales del sector eléctrico y especialistas en SIG: gente que conoce bien su campo pero nunca ha trabajado con bases de datos.

No hace falta saber nada de antemano. Empezamos por cómo funciona PostgreSQL y cómo instalarlo en nuestro ordenador. Cada comando lo explicamos entero, y cuando vuelve a aparecer, lo explicamos otra vez.

## Qué aprendemos

El libro tiene cuatro partes. Cada parte trabaja con sus propios datos, y los datos nuevos solo aparecen al principio de una parte nueva.

1. **Fundamentos de SQL.** Tablas de apoyos y vanos de las líneas de 400 kV del Puerto de Pajares, el puerto de montaña entre Asturias y León. Instalamos PostgreSQL, creamos la primera base de datos y las primeras tablas, y cargamos los datos. Aprendemos a hacer preguntas: seleccionar filas, contar, agrupar, unir tablas y dividir una pregunta complicada en pasos sencillos. Y vemos por qué una consulta es rápida y otra es lenta.
2. **PostGIS.** A esos mismos apoyos les añadimos geometría y, a su alrededor, el bosque, el relieve, las carreteras, los municipios y los incendios de Asturias. Aprendemos a trabajar con sistemas de coordenadas, distancias, intersecciones y buffers, a cargar capas de otros y a leer las tablas de la base de datos desde Python. Al final de la parte montamos una tabla de riesgo para cada vano.
3. **Catálogo de temporales.** Cómo organizar la base de datos de un proyecto real: cargar los datos con un único proceso que se puede repetir, buscar duplicados, esquemas, permisos de usuario, copia de seguridad y la base de datos en un contenedor Docker.
4. **Las mismas consultas en otras herramientas.** DuckDB, QGIS y Python. Así vemos que el SQL, una vez aprendido, funciona en todas partes.

Después de la primera y la segunda parte nos esperan dos **pruebas** con datos que no conocemos. En ellas resolvemos las tareas por nuestra cuenta, sin pistas, con datos abiertos reales que no han salido en las lecciones.

Lo que no está en el libro: el cálculo de rutas (pgRouting), la topología, la publicación de mapas con GeoServer y los programas comerciales como FME. Eso es el paso siguiente, cuando ya tenemos los fundamentos.

## Con qué herramientas

Solo con las que se usan hoy:

- PostgreSQL: el servidor de base de datos;
- PostGIS: la extensión para geometrías y rásteres;
- psql: el cliente de texto que usamos en el Terminal;
- VS Code: el editor para los archivos de consultas, con el Terminal integrado;
- QGIS: para ver en el mapa las tablas de la base de datos;
- ogr2ogr, de GDAL: para cargar capas ya hechas;
- más adelante, Python, Docker y DuckDB.

Todo el código del libro está comprobado con PostgreSQL 18 y PostGIS 3.6. Todos los programas son gratuitos y funcionan en Mac, Windows y Linux. Los datos son abiertos.

## El proyecto crece con las lecciones

Desde la primera tabla llevamos un script, `build.sh`. Con un solo comando crea la base de datos desde cero, construye las tablas, carga los datos y comprueba el resultado. Cada capítulo le añade su propio paso.

**Por eso, cualquier día tenemos una base de datos que funciona, que podemos volver a montar con un solo comando y enseñar a un compañero.**

## Cómo es cada lección

Cada lección responde a una pregunta de ingeniero e introduce una o dos cosas nuevas. Si hay más, la lección se divide en dos. Todas las lecciones siguen el mismo esquema, así que a las pocas lecciones ya sabemos dónde buscar cada cosa:

1. **Dónde lo dejamos**: lo que ya sabemos hacer y los datos que tenemos.
2. **Qué queremos saber**: la idea principal de la lección, la pregunta del ingeniero, nuestra hipótesis y un plan de dos a cuatro pasos. La hipótesis la anotamos antes de calcular nada.
3. **Datos de partida**: qué tablas y columnas necesita la lección y de dónde salen.
4. **Pasos.** Cada paso va en el mismo orden: qué hacemos → código → qué responde el servidor → explicación del código línea a línea. Los resultados importantes los comprobamos de otra forma.
5. **Qué ha salido**: la respuesta a la pregunta de la lección y la comparación con nuestra hipótesis. Si la hipótesis no se confirma, eso también es un resultado.
6. **Si algo falla**: los errores que nos hemos encontrado nosotros mismos y qué hacer con ellos.
7. **Tus datos**: qué cambiar para hacer lo mismo con nuestros propios datos. **Tu ordenador**: qué se hace de forma distinta en Mac, Windows y Linux.
8. **Código de referencia**: el archivo con todas las consultas de la lección y el comando para ejecutarlo.
9. **Resumen**: los conceptos nuevos, el código nuevo y lo esencial.
10. **Preguntas para un ingeniero**: dos o tres preguntas, con la respuesta justo debajo de cada una.
11. **Ejercicios**: exactamente tres.
12. **La pregunta abierta**: lo que todavía no sabemos responder.
13. **Fuentes**: con la fecha de consulta.

## Cómo hacemos cada lección

- **Una lección cada vez.** Cada lección está pensada para una hora, más o menos. Una lección al día da más que cinco el fin de semana.
- **El código lo tecleamos nosotros.** Se puede copiar, pero el código escrito a mano se recuerda mucho mejor. Ejecutamos cada comando en cuanto llegamos a él y comparamos la respuesta del servidor con la de la lección.
- **Equivocarse es normal.** El servidor casi siempre explica qué no le ha gustado. Leemos el mensaje con calma, miramos la sección «Si algo falla» y volvemos a intentarlo. Cada error de estos enseña más que un comando que sale bien a la primera.
- **No memorizamos nombres.** Lo importante es entender qué hace cada comando. El nombre nos vendrá por sí mismo cuando lo hayamos escrito diez veces.

## Ejercicios

Después de cada lección hay tres ejercicios cortos, siempre en el mismo orden:

1. **Recordar**: lo esencial de esta lección.
2. **Escribir una consulta**: entera, desde cero, con las mismas tablas. La respuesta es el número de filas o el valor que tiene que devolver el servidor, junto con la propia consulta.
3. **Recordar lo anterior**: una pregunta sobre alguna lección anterior. Así no se nos olvida lo aprendido.

Los resolvemos por nuestra cuenta y solo después miramos las soluciones. Están todas juntas en una página aparte.

## Código y datos

El código está en la carpeta `code` del repositorio: un archivo por lección, y cada archivo se puede ejecutar entero. Los datos, con la descripción de su procedencia, están en la carpeta `data`. El texto del libro se distribuye con licencia CC BY 4.0, y el código, con licencia Apache 2.0.

Este es el cuarto libro de la serie From Field to Code. Se puede leer por separado: todo lo necesario para SQL se explica aquí mismo. En este libro, Python solo se usa; se explica desde cero en el primer libro de la serie, *PyQGIS from Scratch*.
