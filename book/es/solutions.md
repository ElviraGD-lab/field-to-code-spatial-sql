---
title: "Respuestas a los ejercicios"
---

(es-ch01-l01)=
## Lección 1.1. Cómo funciona PostgreSQL

1. **Recordar.** Ordenamos los cinco niveles de mayor a menor: tabla, servidor, fila, base de datos, esquema.

   **Respuesta:** servidor → base de datos → esquema → tabla → fila.

2. **Escribir una consulta.** La tabla `towers` tiene una columna `slope_deg`: la pendiente del terreno bajo el apoyo, en grados. Escribimos en papel una consulta que muestre la etiqueta y la pendiente de los apoyos con más de 20 grados de pendiente. Todavía no tenemos dónde ejecutarla, así que comparamos el texto.

   **Respuesta:** `SELECT label, slope_deg FROM towers WHERE slope_deg > 20;`

3. **Recordar lo anterior.** ¿Por qué no podemos usar sin comprobarlas las detecciones de incendio del archivo FIRMS?

   **Respuesta:** porque una parte de las detecciones son fuentes de calor persistentes, por ejemplo fábricas. Sin comprobarlas, aparecerán en el mapa como incendios.

[Volver a la lección](#es-ch01-l01-lesson)

