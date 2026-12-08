# Crazy Orcs

Plataformas 2D de carrera automática para Android: un **Orco** atraviesa **Niveles** agrupados en **Mundos**, saltando **Peligros** hasta cruzar la **Meta**. Este glosario fija el vocabulario del juego, tomado del comportamiento de la versión Kotlin (`kotlin-original/`), que es la referencia de la migración.

## Lenguaje

### Mundos y niveles

**Mundo**:
Conjunto temático de **Niveles** con su propio aspecto y sus propios tipos de **Peligro**. Hay dos: Tierras Tóxicas y Cuevas.
_Evitar_: bioma, escenario (ver Preguntas abiertas), zona

**Nivel**:
Recorrido de longitud fija dentro de un **Mundo**, hecho a mano, que empieza en la salida y termina en la **Meta**. Se identifica por su **Mundo** y su **Número de nivel**.
_Evitar_: fase, pantalla, etapa

**Número de nivel**:
Posición de un **Nivel** dentro de su **Mundo** (1, 2, 3…), que fija el orden de desbloqueo.

**Estado de nivel**:
Situación de un **Nivel** para el jugador: **Bloqueado**, **Disponible** o **Superado**.

**Bloqueado**:
**Nivel** que aún no se puede jugar porque el anterior de su **Mundo** no está **Superado**.

**Disponible**:
**Nivel** desbloqueado que todavía no se ha **Superado**.

**Superado**:
**Nivel** cuya **Meta** se ha cruzado al menos una vez.
_Evitar_: completado, terminado, conquistado

### Orco y avatar

**Orco**:
Personaje que controla el jugador en la **Partida**. Corre solo y solo puede **Saltar**.
_Evitar_: jugador, personaje, héroe

**Modelo**:
Tipo de **Orco** con nombre propio, título, silueta y equipo distintos, una **Piel por defecto**, una pintura de guerra y un color de ojos fijos. Hay cuatro: Grimjaw (Señor de Guerra), Kragor (Corsario Tuerto), Drek'thar (Chamán Salvaje) y Vorgath (Coloso de Hierro).
_Evitar_: clase, skin, personaje

**Piel**:
Color de la piel del **Orco**, elegible de entre seis (Verde Clásico, Marrón Tierra, Cobrizo, Ceniza Oscura, Ácido Tóxico, Carmesí). Cualquier **Piel** vale para cualquier **Modelo**.
_Evitar_: skin, color, aspecto

**Piel por defecto**:
**Piel** que lleva un **Modelo** mientras el jugador no le haya elegido otra.

**Avatar**:
Combinación de un **Modelo** y la **Piel** elegida para él.

**Guerrero activo**:
**Avatar** con el que se juegan las **Partidas**; es el último **Modelo** que eligió el jugador, con su **Piel**.
_Evitar_: avatar seleccionado, personaje actual

### Partida

**Partida**:
Intento de recorrer un **Nivel** con el **Guerrero activo**, desde que se entra en él hasta que se **Supera**, se llega a **Game Over** o se abandona. Empieza con todas las **Vidas**.
_Evitar_: run, sesión, juego

**Carrera automática**:
Avance horizontal constante del **Orco** hacia la **Meta**; el jugador no controla ni la dirección ni la velocidad.
_Evitar_: scroll, desplazamiento manual

**Salto**:
Impulso hacia arriba que el jugador provoca tocando la mitad derecha de la pantalla. Desde el suelo es el salto simple; en el aire, el **Doble salto**.

**Doble salto**:
Segundo **Salto** encadenado en el aire, algo menos potente que el primero. No hay tercero: el contador se repone al tocar suelo.

**Vidas**:
Número de **Muertes** que la **Partida** aguanta antes de **Game Over**. Se empieza con cinco.

**Muerte**:
Momento en que el **Orco** toca un **Peligro**: pierde una **Vida**, sale despedido y, tras una breve animación, el **Nivel** vuelve a empezar desde la salida.
_Evitar_: daño, golpe

**Game Over**:
Fin de la **Partida** por **Muerte** sin **Vidas** restantes.

**Meta**:
Línea al final del **Nivel**; cruzarla detiene al **Orco** y deja el **Nivel** **Superado**.
_Evitar_: final, bandera, línea de llegada

**Avance**:
Porcentaje del **Nivel** recorrido en la **Partida** actual, que el marcador muestra como "% META".
_Evitar_: progreso (reservado para el del jugador)

**Fase de partida**:
Momento en que se encuentra la **Partida**: **Preparado** (quieto hasta pulsar Start), en juego, **Pausa de tutorial**, muriendo, **Game Over** o **Nivel superado**.

### Terreno y peligros

**Terreno**:
Perfil del suelo del **Nivel**, formado por **Tramos** uno detrás de otro.

**Tramo**:
Trozo del **Terreno** que es plano o una **Cuesta**.

**Cuesta**:
**Tramo** inclinado; el **Orco** la sube o la baja sin saltar.
_Evitar_: rampa, pendiente

**Escalón**:
Subida vertical brusca entre dos **Tramos**; es un **Peligro**: chocar contra su pared mata, hay que saltarlo.
_Evitar_: muro, pared

**Caída**:
Bajada vertical brusca entre dos **Tramos**; no es un **Peligro**, el **Orco** simplemente cae al **Tramo** inferior.

**Peligro**:
Cualquier cosa del **Nivel** que causa una **Muerte** al tocarla: **Obstáculo**, **Foso**, **Techo** o pared de **Escalón**.
_Evitar_: trampa, enemigo

**Obstáculo**:
**Peligro** sólido apoyado en el suelo que hay que saltar. Según el **Mundo** es tronco cortado o piedra musgosa (Tierras Tóxicas), o roca de cueva o estalagmita (Cuevas).
_Evitar_: bloque, roca (a secas)

**Obstáculo gigante**:
**Obstáculo** más alto de lo que alcanza un **Salto** simple, que obliga al **Doble salto**.
_Evitar_: coloso, muro

**Foso**:
Hueco en el **Terreno** con pinchos en el fondo; caer dentro es una **Muerte**. Es **corto** si basta un **Salto** simple y **largo** si hace falta el **Doble salto**.
_Evitar_: pozo, agujero, pit

**Techo**:
Zona de un **Nivel** de Cuevas con estalactitas colgando; tocar sus puntas es una **Muerte**, así que limita la altura del **Salto**.
_Evitar_: bóveda, estalactitas (a secas)

### Tutorial

**Tutorial**:
Serie de **Avisos de tutorial** que enseñan las mecánicas. Solo existe en el **Nivel** 1 de Tierras Tóxicas.

**Aviso de tutorial**:
Mensaje con título que aparece al pasar el **Orco** por un punto fijo del **Nivel**, poco antes del **Peligro** que explica.
_Evitar_: popup, ayuda, disparador

**Pausa de tutorial**:
**Fase de partida** en la que todo se detiene mientras se lee un **Aviso de tutorial**, hasta que el jugador toca la pantalla.

### Progreso

**Progreso**:
Lo que el jugador conserva entre **Partidas**: el **Guerrero activo**, la **Piel** elegida para cada **Modelo** y el **Nivel** más alto **Superado** en cada **Mundo**.
_Evitar_: avance (reservado para la **Partida**), guardado, partida guardada

**Preselección**:
**Nivel** que el selector de niveles de un **Mundo** marca al abrirse.

**Habilidad extra**:
Capacidad adicional que cada **Mundo** dará al **Orco**, además del **Salto**. Aún no existe ni está diseñada.

## Reglas

1. El **Orco** avanza siempre a la misma velocidad; el jugador solo decide cuándo **Saltar**.
2. Solo hay **Salto** y **Doble salto**; tocar suelo repone ambos.
3. Tocar cualquier **Peligro** es una **Muerte**. Las **Cuestas** y **Caídas** nunca matan; la pared de un **Escalón**, sí.
4. Tras una **Muerte** con **Vidas** restantes, el **Nivel** se reinicia desde la salida conservando las **Vidas** que queden. Sin **Vidas**, **Game Over** y vuelta al menú principal.
5. Cada **Partida** empieza con cinco **Vidas**; "Reintentar" tras **Superar** un **Nivel** también las repone.
6. Cruzar la **Meta** detiene al **Orco**, marca el **Nivel** como **Superado** y ofrece: siguiente **Nivel** (si lo hay en el mismo **Mundo**), reintentar o volver a los niveles.
7. Los **Niveles** se desbloquean en orden dentro de cada **Mundo**: el **Nivel** n está **Disponible** cuando el n−1 está **Superado**. El **Nivel** 1 de cada **Mundo** está siempre **Disponible**; los **Mundos** no se bloquean entre sí.
8. **Superar** un **Nivel** ya **Superado** o anterior no cambia el **Progreso**.
9. La **Preselección** es el **Nivel** más alto **Superado** del **Mundo**, o el 1 si no hay ninguno.
10. Cada **Modelo** recuerda su propia **Piel**; cambiar de **Modelo** no cambia la **Piel** de los demás. Elegir una **Piel** convierte además ese **Modelo** en **Guerrero activo**.
11. Cada **Aviso de tutorial** salta una sola vez por intento: tras una **Muerte**, el **Nivel** reinicia y los **Avisos** vuelven a aparecer.
12. Los **Techos** solo existen en Cuevas; los **Obstáculos** de cada **Mundo** son los suyos y no se mezclan.
13. La pantalla va siempre en horizontal.

## Contenido actual

| Mundo | Nivel | Nombre | Qué introduce |
| --- | --- | --- | --- |
| Tierras Tóxicas | 1 | Tutorial | **Obstáculo**, **Foso** corto, **Doble salto** y **Escalón**, con **Avisos de tutorial** |
| Tierras Tóxicas | 2 | Estándar | Troncos, piedras y **Fosos** cortos y largos |
| Tierras Tóxicas | 3 | Extremo | Trampas encadenadas, **Cuestas** y poco espacio entre **Peligros** |
| Tierras Tóxicas | 4 | Colosos | **Obstáculos gigantes** |
| Cuevas | 1 | Galerías | **Techos**, estalactitas y estalagmitas |
| Cuevas | 2 | Abismo | **Techos** bajos |
| Cuevas | 3 | Sima Profunda | **Terreno** multinivel con **Caídas** bajo **Techo** |

## Preguntas abiertas

1. **¿Mundo o escenario?** El juego Kotlin dice "Mundo" en pantalla (y "bioma" en el código); `CLAUDE.md`, el `README` y la carpeta `scenarios/` dicen "escenario", y la regla de la **Habilidad extra** va "por escenario". He elegido **Mundo**. ¿Lo confirmas y se renombra lo demás, o prefieres **Escenario**?
2. **El Avance nunca llega al 100 %.** Se calcula sobre la longitud total del **Nivel**, pero la **Meta** está antes del final (en el **Nivel** 1 de Tierras Tóxicas, en 6.400 de 6.800), así que el marcador se queda en torno al 93 %. ¿Fallo a corregir o comportamiento a conservar?
3. **Preselección.** Marca el **Nivel** más alto **Superado**, no el siguiente **Disponible**: con el 2 superado, preselecciona el 2 y no el 3. ¿Es lo que quieres?
4. **Game Over** no muestra pantalla propia: vuelve directamente al menú principal. ¿Se conserva o se añade una pantalla de **Game Over**?
5. **Avisos de tutorial tras morir.** Al reiniciar el **Nivel** tras una **Muerte** vuelven a salir todos los **Avisos**. ¿Intencionado?
6. **Botón "Menú" durante la Partida.** Sale al menú principal sin confirmación y se pierde la **Partida**. ¿Se conserva?
7. **Mitad izquierda de la pantalla.** Hoy no hace nada. ¿Se reserva para la **Habilidad extra**?
8. **Elegir Piel cambia el Guerrero activo** (regla 10). ¿Intencionado, o elegir una **Piel** de otro **Modelo** no debería cambiar el **Guerrero activo**?
9. **Enemigos.** El código Kotlin tiene un hueco preparado para enemigos móviles que no usa ningún **Nivel**. No está en este glosario; ¿se descarta o es un plan futuro?
