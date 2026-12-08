# Godot 4.7 con GDScript como motor del juego

Crazy Orcs nació como app nativa en Kotlin + Jetpack Compose, con el motor de juego y todo el dibujo hechos a mano (`GameEngine.kt`, `GameRenderer.kt`). Para seguir creciendo (más mundos, niveles, habilidades y arte) sin mantener un motor propio, el juego pasa a **Godot 4.7 estándar con GDScript de tipado estático**, renderizador **Compatibility**, viewport 1280×720 apaisado y exportación Android como **AAB** con `targetSdk` y `compileSdk` **36** (`arm64-v8a`).

## Opciones consideradas

- **Seguir en Kotlin + Compose**: sin editor de niveles, física y dibujo propios que habría que mantener y ampliar a mano.
- **Godot con C#**: descartado; la exportación a Android con C# es menos madura y añade el runtime de .NET al paquete. GDScript basta para un plataformas 2D.
- **Renderizador Forward+ o Mobile**: descartados; Compatibility (OpenGL ES 3) llega a más móviles Android y el juego no necesita sus efectos.

## Consecuencias

- Cambiar de motor después supondría reescribir el juego otra vez: es la decisión más difícil de deshacer del proyecto.
- El nivel de API objetivo lo marca Google Play y cambia cada año: hay que revisar `targetSdk` antes de cada publicación.
