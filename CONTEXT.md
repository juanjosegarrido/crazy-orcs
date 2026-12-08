# Crazy Orcs

Plataformas 2D de carrera automática para Android: un **Orco** atraviesa **Niveles** agrupados en **Mundos**, saltando **Peligros** hasta cruzar la **Meta**. Este glosario fija el vocabulario del juego, tomado del comportamiento de la versión Kotlin (`kotlin-original/`, archivada en la etiqueta de git `kotlin-final`), que es la referencia de la migración.

## Lenguaje

### Mundos y niveles

**Mundo**:
Conjunto temático de **Niveles** con su propio aspecto y sus propios tipos de **Peligro**. Hay dos: Tierras Tóxicas y Cuevas.
_Evitar_: escenario, bioma, zona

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
Segundo **Salto** encadenado en el aire tras un **Salto** desde el suelo, algo menos potente que el primero. No hay tercero: el contador se repone al tocar suelo. Sin un **Salto** inicial no hay **Doble salto**: si el **Orco** cae por un borde sin haber saltado, no puede saltar hasta tocar suelo.

**Vidas**:
Número de **Muertes** que la **Partida** aguanta antes de **Game Over**. Se empieza con cinco.

**Muerte**:
Momento en que el **Orco** toca un **Peligro**: pierde una **Vida**, sale despedido y, tras una breve animación, el **Nivel** vuelve a empezar desde la salida con una **Cuenta atrás**.
_Evitar_: daño, golpe

**Game Over**:
Fin de la **Partida** por **Muerte** sin **Vidas** restantes. Muestra un panel con "Reintentar" y "Niveles".

**Cuenta atrás**:
3-2-1 breve con el **Orco** quieto en la salida tras una **Muerte**; al acabar, la **Carrera automática** arranca sola, sin pulsar Start.

**Pausa**:
**Fase de partida** que abre el jugador (botón de pausa o Atrás de Android) y que congela el juego con un panel: "Continuar", "Reintentar", "Niveles" y "Menú".
_Evitar_: menú (a secas)

**Meta**:
Línea al final del **Nivel**; cruzarla detiene al **Orco** y deja el **Nivel** **Superado**.
_Evitar_: final, bandera, línea de llegada

**Avance**:
Porcentaje del camino entre la salida y la **Meta** recorrido en la **Partida** actual, que el marcador muestra como "% META"; vale 100 % al cruzar la **Meta**.
_Evitar_: progreso (reservado para el del jugador)

**Fase de partida**:
Momento en que se encuentra la **Partida**: **Preparado** (quieto hasta pulsar Start; solo al entrar en el **Nivel** y con "Reintentar"), **Cuenta atrás**, en juego, **Pausa**, **Pausa de tutorial**, muriendo, **Game Over** o **Nivel superado**.

### Terreno y peligros

**Terreno**:
Perfil del suelo del **Nivel**, formado por **Tramos** uno detrás de otro.

**Tramo**:
Trozo del **Terreno** que es plano o una **Cuesta**.

**Cuesta**:
**Tramo** inclinado; el **Orco** la sube o la baja sin saltar.
_Evitar_: rampa, pendiente

**Escalón**:
Subida vertical brusca de más de 10 u entre dos **Tramos**; es un **Peligro**: chocar contra su pared mata, hay que saltarlo. Un desnivel de 10 u o menos se sube andando.
_Evitar_: muro, pared

**Caída**:
Bajada vertical brusca entre dos **Tramos**; no es un **Peligro**, el **Orco** simplemente cae al **Tramo** inferior.

**Peligro**:
Cualquier cosa del **Nivel** que causa una **Muerte** al tocarla: **Obstáculo**, **Foso**, **Techo** o pared de **Escalón**.
_Evitar_: trampa, enemigo

**Obstáculo**:
**Peligro** sólido apoyado en el suelo que hay que saltar; no se puede pisar: tocarlo por cualquier lado, también por arriba, es una **Muerte**. Según el **Mundo** es tronco cortado o piedra musgosa (Tierras Tóxicas), o roca de cueva o estalagmita (Cuevas).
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
2. Solo hay **Salto** y **Doble salto**; tocar suelo repone ambos. El **Doble salto** solo existe tras un **Salto** desde el suelo: caer por un borde o entrar en un **Foso** sin haber saltado deja al **Orco** sin ningún salto hasta tocar suelo.
3. Tocar cualquier **Peligro** es una **Muerte**. Las **Cuestas** y **Caídas** nunca matan; la pared de un **Escalón**, sí. Si en el mismo instante el **Orco** toca un **Peligro** y cruza la **Meta**, gana la **Muerte**.
4. Tras una **Muerte** con **Vidas** restantes, el **Nivel** se reinicia desde la salida conservando las **Vidas** que queden y arranca solo tras la **Cuenta atrás**. Sin **Vidas**, **Game Over**.
5. Cada **Partida** empieza con cinco **Vidas** en **Preparado**; "Reintentar" (tras **Superar** un **Nivel**, en **Game Over** o en la **Pausa**) empieza una **Partida** nueva.
6. Cruzar la **Meta** detiene al **Orco**, marca el **Nivel** como **Superado** y ofrece: siguiente **Nivel** (si lo hay en el mismo **Mundo**), reintentar o volver a los niveles.
7. Los **Niveles** se desbloquean en orden dentro de cada **Mundo**: el **Nivel** n está **Disponible** cuando el n−1 está **Superado**. El **Nivel** 1 de cada **Mundo** está siempre **Disponible**; los **Mundos** no se bloquean entre sí.
8. **Superar** un **Nivel** ya **Superado** o anterior no cambia el **Progreso**.
9. La **Preselección** es el siguiente **Nivel** **Disponible** del **Mundo** (el 1 si no hay ninguno **Superado**; el último si están todos **Superados**).
10. El **Guerrero activo** es el último **Modelo** elegido; la **Piel** se elige para el **Guerrero activo**. Cada **Modelo** recuerda su propia **Piel**: cambiar de **Modelo** no cambia la **Piel** de los demás.
11. Cada **Aviso de tutorial** sale una sola vez por **Partida**, aunque el **Orco** muera y el **Nivel** se reinicie. En una **Partida** nueva vuelven a salir.
12. Los **Techos** solo existen en Cuevas; los **Obstáculos** de cada **Mundo** son los suyos y no se mezclan.
13. La pantalla va siempre en horizontal. La mitad derecha **Salta**; la mitad izquierda queda reservada para la **Habilidad extra**.
14. Botón Atrás de Android: en juego o en **Pausa de tutorial** abre la **Pausa**; en la **Pausa** la cierra; en **Preparado**, **Game Over** o **Nivel superado** vuelve al selector de niveles. Fuera de la **Partida**: en el selector y en la selección de **Avatar** vuelve al menú principal; en el menú principal sale del juego.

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

Ninguna. Las decisiones tomadas frente al comportamiento de Kotlin (qué se conserva, qué se mejora y qué se descarta) están en `docs/paridad.md`.
