Instrucción Central: Genera el código completo de una aplicación Flutter para un juego de Memory Match (Memorama) modular, usando Provider para la gestión de estado. El proyecto debe ser completamente funcional, escalable, e implementar los Modos de Juego, Lógica de Turnos, Penalizaciones y el Modo Cartas Trampa descritos a continuación. No incluyas ejemplos de código Dart, código de configuración de pubspec.yaml, ni código de inicialización de la app.

Tema Específico del Juego: El juego de Memorama estará temáticamente centrado en: [INSERTA AQUÍ EL TEMA ESPECÍFICO]. Las imágenes se cargarán como activos locales (assets).

Estructura de Carpetas y Archivos Solicitados (Mantener la Modularidad):

En la raíz de lib/: main.dart

En lib/models/:

card_model.dart

game_mode_model.dart

player_model.dart (Para rastrear datos de 2 jugadores)

En lib/state/:

game_state.dart

theme_state.dart (Para manejar el modo claro/oscuro)

En lib/data/:

data_initializer.dart

trap_data.dart (Para definir el pool total de imágenes de cartas trampa)

En lib/widgets/:

card_widget.dart (Debe incluir la animación de volteo)

timer_widget.dart

turn_indicator_widget.dart

En lib/screens/:

home_screen.dart

settings_screen.dart

mode_selection_screen.dart

game_screen.dart

Requisitos Específicos de la Lógica y Funcionalidad:

Modelo de Datos (card_model.dart): Debe incluir los campos: value, imagePath, isFlipped, isMatched, y un campo booleano isTrap.

Modos de Juego (Modelado en game_mode_model.dart): La lógica de todos los modos debe basarse en la siguiente configuración (seis modos estándar + tres modos trampa):

1 Jugador (Fácil, Normal, Difícil): Con tiempos límite y tamaños de tablero predefinidos.

2 Jugadores (Fácil, Normal, Difícil): Sin límite de tiempo global, pero con 10 segundos límite por turno.

Modo Trampa (Fácil, Normal, Difícil): Utilizan la configuración base de 1 Jugador + la lógica de Cartas Trampa.

Lógica del Juego (game_state.dart):

Tiempo de Preparación Cero: El temporizador de la partida o del turno debe comenzar inmediatamente al cargar game_screen.dart.

Mecánica de Reversión: Tras un fallo, ambas cartas se giran de nuevo.

Penalización de Rebarajado (Shuffle Penalty): El GameState debe rastrear los fallos. Si hay 3 fallos en 15 segundos, se debe llamar a la función de rebarajado parcial. Esta función debe:

Revolver aleatoriamente solo las posiciones de las cartas donde isMatched == false.

No tocar las cartas ya emparejadas.

Ejecutarse con una animación de oscurecimiento/revelación de la pantalla para ocultar el cambio de posición.

Implementación Detallada del Modo Cartas Trampa:

Pool de Trampas: trap_data.dart debe definir un pool de imágenes de Cartas Trampa (mínimo 15 imágenes diferentes).

Rotación de Trampas: Al iniciar un modo trampa, el juego debe seleccionar un subconjunto aleatorio de 6 a 8 imágenes del pool total para actuar como cartas trampa en esa ronda específica, para asegurar la variabilidad.

Generación del Tablero: El GameState debe mezclar los pares de cartas normales más las cartas trampa.

Distracción Visual: Cuando el jugador selecciona la primera carta normal (de Memorama), el GameState debe activar una función que gire brevemente (1 segundo) una Carta Trampa aleatoria (no seleccionada y no emparejada) en el tablero, y luego la oculte de nuevo. Este evento debe ser un trigger visual para la distracción.

Regla de Turno: Seleccionar una Carta Trampa no finaliza el turno ni cuenta como acierto/fallo. El jugador puede seleccionar otra carta inmediatamente.

Tarea para la IA: Genera el contenido de todos los archivos Dart mencionados, asegurando que la lógica de tiempo, turnos, la penalización de rebarajado y el sistema de Cartas Trampa estén completamente funcionales e integrados usando la arquitectura de Provider.