# Prompt para el Agente — Proyecto Final Infografía: Clon de Agar.io en Godot

Eres un agente de desarrollo. Vas a construir, paso a paso, un videojuego tipo **agar.io** en **Godot 4.x (GDScript)**, versionado con **git**, donde **cada avance es un commit**. Sigue este documento de forma secuencial. No saltes fases. Al terminar cada fase, verifica que el juego corre sin errores antes de hacer commit.

---

## 1. Contexto y objetivo

El proyecto es la evaluación final de la materia **Infografía**. La rúbrica exige:

- Despliegue de **gráficos interactivos**.
- Estructura usando **Programación Orientada a Objetos** (clases, nodos).
- Estado al menos **"jugable"**, mecánica terminada, mínimos bugs/glitches.
- Entrega como **proyecto Godot** en un **repositorio público de GitHub**, importable y ejecutable con una escena principal.
- Se evalúa **arquitectura, modularidad y estilo de código**.

### Mecánicas requeridas (todas obligatorias)

1. Bolitas (pellets) que se generan de forma **aleatoria** en el terreno de juego.
2. La partida es un **Singleton** (autoload).
3. El personaje puede **comer pellets**; mientras más come, **más grande** se vuelve (y más lento).
4. **Tabla de los 10 mejores** (leaderboard) en pantalla, actualizada en vivo.
5. **IA** que busca comida y a otros jugadores **más pequeños**, y **huye** de los más grandes.
6. **Virus** repartidos por la cancha.
7. El jugador puede **expulsar masa** (bolitas comidas) en la dirección del cursor.
8. Si **alimenta a un virus** con masa expulsada, tras superar un **umbral** el virus se **divide/dispara** otro virus.
9. Al **comer un virus**, el cuerpo se **divide en 2 bolitas de diferente tamaño**, y solo tras un **tiempo de espera** pueden **volver a unirse**.

---

## 2. Stack y convenciones

- **Motor:** Godot 4.x (usa la versión estable instalada; documenta cuál en el README).
- **Lenguaje:** GDScript (tipado estático siempre que se pueda: `var x: float`, `func f() -> void`).
- **Estilo:** sigue la guía oficial de estilo de GDScript. Nombres de clases en `PascalCase`, variables/funciones en `snake_case`, constantes en `MAYÚSCULAS`. Usa `class_name` en los scripts que definan tipos reutilizables.
- **Modularidad:** una clase por archivo, escenas reutilizables (`.tscn`) para cada entidad. Nada de lógica de juego dentro de la UI ni viceversa.
- **Señales:** comunica eventos con `signal` en lugar de acoplar nodos directamente (ej. `mass_changed`, `cell_eaten`, `agent_died`).
- **Sin números mágicos:** todas las constantes de balance van en un archivo de configuración (`Balance.gd` autoload o un `Resource`).

---

## 3. Flujo de trabajo con git (REGLA CENTRAL)

- Inicializa el repo en el **primer paso** y haz commits frecuentes: **cada avance descrito como un commit**.
- Usa **Conventional Commits**:
  - `feat:` nueva funcionalidad
  - `fix:` corrección de bug
  - `refactor:` cambio interno sin cambiar comportamiento
  - `docs:` documentación
  - `chore:` configuración/infra
- Cada mensaje de commit describe **qué** cambió y **por qué** (cuerpo opcional con detalles).
- Antes de cada commit: el proyecto debe **abrir y correr** sin errores en consola.
- Mantén un `CHANGELOG.md` o usa el historial de git como bitácora (servirá para el informe final).
- **No** subas binarios pesados ni la carpeta `.godot/`. Usa el `.gitignore` oficial de Godot.

> Cada subsección numerada en la "Hoja de ruta" (§7) corresponde **exactamente a un commit**.

---

## 4. Arquitectura propuesta

### 4.1 Estructura de carpetas

```
res://
├── project.godot
├── .gitignore
├── README.md
├── autoload/
│   ├── GameManager.gd      # Singleton de la partida
│   └── Balance.gd          # Constantes de balance
├── scenes/
│   ├── Main.tscn           # Escena principal (arena + cámara + UI)
│   ├── entities/
│   │   ├── Pellet.tscn
│   │   ├── Virus.tscn
│   │   ├── EjectedMass.tscn
│   │   └── Cell.tscn
│   └── ui/
│       ├── HUD.tscn
│       └── Leaderboard.tscn
├── scripts/
│   ├── core/
│   │   ├── Entity.gd        # Clase base de toda entidad redonda
│   │   ├── Cell.gd          # Bolita controlable (de un Agent)
│   │   ├── Pellet.gd
│   │   ├── Virus.gd
│   │   └── EjectedMass.gd
│   ├── agents/
│   │   ├── Agent.gd         # Base abstracta: dueño de varias Cell
│   │   ├── Player.gd        # Agent controlado por el mouse
│   │   └── AIAgent.gd       # Agent controlado por IA
│   ├── systems/
│   │   ├── Spawner.gd       # Generación aleatoria de pellets/virus
│   │   └── Arena.gd         # Límites del mundo y fondo
│   └── ui/
│       ├── HUD.gd
│       └── Leaderboard.gd
└── assets/                  # sprites, fuentes, sonidos (si los hubiera)
```

### 4.2 Jerarquía de clases (POO)

```
Entity (Area2D)              # masa, radio, color, posición; se dibuja como círculo
 ├── Pellet                  # comida estática pequeña
 ├── Virus                   # pincho; alimentable y comestible
 ├── EjectedMass             # proyectil de masa expulsada
 └── Cell                    # bolita perteneciente a un Agent

Agent (Node2D, abstracto)    # nombre, color, lista de Cells, score = suma de masas
 ├── Player                  # input por mouse (mover, expulsar, dividir)
 └── AIAgent                 # toma decisiones (buscar/huir/cazar)
```

Reglas de diseño:

- `Entity` centraliza **masa ↔ radio**, el dibujado del círculo (`_draw()` o sprite escalado) y la detección de solapamiento (`Area2D`).
- Un `Agent` **posee** una o varias `Cell`. El `score` del agente es la suma de la masa de sus celdas.
- `Player` y `AIAgent` comparten la lógica de movimiento de celdas (en `Agent`) y solo difieren en **cómo deciden la dirección objetivo**.
- `GameManager` (Singleton) conoce a todos los agentes, mantiene listas globales de entidades y produce el ranking para el leaderboard.

### 4.3 GameManager como Singleton

`GameManager` es un **autoload** (Proyecto → Configuración → Autoload). Responsabilidades:

- Referencias globales: `players: Array[Agent]`, `pellets`, `viruses`, límites del mundo.
- Registro/baja de entidades (`register_agent`, `unregister_cell`, etc.).
- Cálculo del **top 10** ordenando agentes por `score`.
- Estado de partida (en curso, game over) y respawn del jugador.
- Es el único "estado global"; las entidades **no** se buscan entre sí con `get_node` mágico, lo consultan vía `GameManager`.

---

## 5. Modelo matemático y de balance

Define todo esto en `Balance.gd`. Valores iniciales sugeridos (ajustables al final):

| Constante | Valor sugerido | Significado |
|-----------|----------------|-------------|
| `WORLD_SIZE` | `Vector2(6000, 6000)` | tamaño de la arena |
| `RADIUS_FACTOR` | `4.0` | radio = `RADIUS_FACTOR * sqrt(mass)` |
| `START_MASS` | `10.0` | masa inicial de una celda de jugador |
| `PELLET_MASS` | `1.0` | masa de cada pellet |
| `PELLET_TARGET_COUNT` | `800` | cantidad de pellets que el spawner mantiene |
| `VIRUS_MASS` | `100.0` | masa de un virus |
| `VIRUS_TARGET_COUNT` | `20` | virus que se mantienen en la cancha |
| `EAT_RATIO` | `1.25` | A come a B si `A.mass >= B.mass * EAT_RATIO` |
| `EAT_OVERLAP` | `0.4` | se come si el centro de B está bien dentro de A |
| `MAX_SPEED` | `600.0` | velocidad base (px/s) |
| `SPEED_EXPONENT` | `-0.44` | velocidad = `MAX_SPEED * pow(mass, SPEED_EXPONENT)` |
| `EJECT_MASS` | `16.0` | masa que se descuenta al expulsar |
| `EJECT_LOSS` | `0.9` | la masa expulsada conserva este % |
| `EJECT_SPEED` | `1000.0` | velocidad inicial de la masa expulsada |
| `VIRUS_FEED_THRESHOLD` | `7` | masas que debe recibir un virus para dividirse |
| `MERGE_COOLDOWN_BASE` | `15.0` | segundos mínimos antes de poder fusionar |
| `MERGE_COOLDOWN_PER_MASS` | `0.02` | segundos extra por unidad de masa |
| `MAX_CELLS_PER_AGENT` | `16` | tope de celdas por agente |

Fórmulas clave:

- **Radio:** `radius = RADIUS_FACTOR * sqrt(mass)` (el área crece lineal con la masa).
- **Velocidad:** `speed = MAX_SPEED * pow(mass, SPEED_EXPONENT)` → más grande, más lento.
- **¿A come a B?:** `A.mass >= B.mass * EAT_RATIO` **y** `distancia(centros) < A.radius - B.radius * EAT_OVERLAP`.
- **Cámara/zoom:** el zoom se interpola según el radio total del jugador para que siempre se vea el entorno.
- **Cooldown de fusión:** `cooldown = MERGE_COOLDOWN_BASE + cell.mass * MERGE_COOLDOWN_PER_MASS`.

---

## 6. Detalle de las mecánicas especiales

### 6.1 Movimiento

Cada `Cell` se mueve hacia un **punto objetivo** (en `Player` = posición global del mouse; en `AIAgent` = decisión de IA). La dirección es `(target - cell.position).normalized()` y se avanza a `speed`. Si el agente tiene varias celdas, todas apuntan al mismo objetivo pero se aplica una **leve repulsión** entre celdas del mismo agente que aún no pueden fusionarse, para que no se solapen totalmente.

### 6.2 Comer pellets y otras celdas

En el `area_entered`/chequeo por frame de cada celda: si toca un pellet → suma `PELLET_MASS`, elimina el pellet (el spawner repondrá). Si toca una celda enemiga y cumple la regla de comer → absorbe su masa y la elimina.

### 6.3 Expulsar masa (tecla W)

Al presionar **W**, por cada celda con masa suficiente (> `EJECT_MASS + START_MASS`): descuenta `EJECT_MASS`, instancia un `EjectedMass` con `EJECT_MASS * EJECT_LOSS`, posicionado en el borde de la celda en dirección al cursor, con velocidad `EJECT_SPEED` que decae por fricción. La masa expulsada puede ser comida por cualquiera (incluido el propio jugador) y puede **alimentar virus**.

### 6.4 Virus: alimentar y dividir

Cada `Virus` lleva un contador `feed_count`. Cuando una `EjectedMass` impacta un virus:

- Incrementa `feed_count` y suma la masa (visualmente puede crecer un poco).
- Si `feed_count >= VIRUS_FEED_THRESHOLD`: el virus **dispara un nuevo virus** en la dirección del último alimento (o se divide en dos), reinicia su masa a `VIRUS_MASS` y `feed_count = 0`. Registra el nuevo virus en `GameManager`.

### 6.5 Comer un virus: división en 2 (requisito específico)

Cuando una celda con `mass > VIRUS_MASS` se come un virus:

- La celda **se divide en 2 bolitas de diferente tamaño** (no iguales). Reparte la masa de forma asimétrica, p.ej. **60% / 40%** (define `VIRUS_SPLIT_RATIO = 0.6`).
- Las dos celdas resultantes salen separadas con un pequeño impulso opuesto.
- Cada celda nueva queda con un **temporizador de fusión** (`merge_ready_at = now + cooldown`). No pueden volver a unirse hasta que ambas estén listas.
- Respeta `MAX_CELLS_PER_AGENT`.

### 6.6 Fusión (recombinación)

Dos celdas del mismo agente se **fusionan** en una sola (sumando masas) cuando: ambas superaron su `merge_ready_at` **y** se solapan lo suficiente. Tras fusionar, la celda resultante recalcula radio y velocidad.

### 6.7 IA (AIAgent)

Cada cierto intervalo (no cada frame, para rendimiento), el `AIAgent` decide su objetivo con una **máquina de estados simple** o un sistema de prioridades:

1. **Huir:** si hay una celda enemiga cercana con `mass >= self.mass * EAT_RATIO` dentro de un radio de peligro → fija el objetivo en dirección **opuesta** a esa amenaza (máxima prioridad).
2. **Cazar:** si hay una celda enemiga cercana que **puede comer** (`self.mass >= enemy.mass * EAT_RATIO`) → objetivo = esa celda.
3. **Comer:** si no hay amenazas ni presas, busca el **pellet más cercano** (o cluster de pellets) y va hacia él.
4. **Vagar:** si no encuentra nada, elige un punto aleatorio dentro de la arena.

La IA debe **evitar virus** si su masa es mayor que `VIRUS_MASS` (los virus la dividirían). Usa las listas de `GameManager` y filtra por distancia para no recorrer todo cada frame (opcional: una grilla espacial simple).

### 6.8 Leaderboard (top 10)

Un nodo de UI (`Leaderboard`) pide a `GameManager` los agentes ordenados por `score` descendente y muestra los **10 primeros** con nombre y puntaje. Se actualiza en intervalos cortos (p.ej. cada 0.25 s), no cada frame. Resalta al jugador humano.

---

## 7. Hoja de ruta por commits

> Cada punto = **un commit**. Verifica que corre antes de commitear.

### Fase 0 — Infraestructura
1. `chore: init godot project + git` — crea el proyecto Godot vacío, `git init`, `.gitignore` oficial de Godot, `README.md` con descripción, motor/versión y cómo ejecutar.
2. `chore: project structure` — crea las carpetas de §4.1 y escenas vacías placeholder.

### Fase 1 — Núcleo y mundo
3. `feat: GameManager singleton` — autoload con listas globales, registro de entidades y estado de partida.
4. `feat: Balance config` — `Balance.gd` con todas las constantes de §5.
5. `feat: arena and grid background` — `Arena.gd`, límites del mundo, fondo con cuadrícula para dar sensación de escala.
6. `feat: follow camera with zoom` — `Camera2D` que sigue al jugador y ajusta zoom según su tamaño.

### Fase 2 — Entidades base y comida
7. `feat: Entity base class` — `Entity.gd` (masa↔radio, dibujado de círculo, `Area2D`).
8. `feat: Pellet entity` — `Pellet` que extiende `Entity`; render como punto de color.
9. `feat: random pellet spawner` — `Spawner.gd` que mantiene `PELLET_TARGET_COUNT` pellets en posiciones aleatorias dentro de la arena.

### Fase 3 — Jugador
10. `feat: Cell class with mass-based render` — `Cell.gd` con radio y velocidad dependientes de la masa.
11. `feat: Agent base + Player movement` — `Agent.gd` + `Player.gd`; la celda persigue el cursor.
12. `feat: eating pellets and growth` — colisión celda-pellet, crecimiento, recalcular velocidad/radio, actualizar cámara.

### Fase 4 — IA
13. `feat: AIAgent wandering` — agentes IA que aparecen y vagan por la arena.
14. `feat: AI seeks food` — la IA busca el pellet más cercano.
15. `feat: AI hunt and flee` — la IA caza celdas más pequeñas y huye de las más grandes (prioridades de §6.7).

### Fase 5 — Leaderboard
16. `feat: top 10 leaderboard UI` — `Leaderboard` que muestra los 10 mejores por `score`, resaltando al jugador.

### Fase 6 — Expulsar masa
17. `feat: eject mass (W)` — `EjectedMass` + lógica de expulsión hacia el cursor; cualquiera puede comerla.

### Fase 7 — Virus
18. `feat: Virus entity and spawn` — `Virus` que extiende `Entity`, con render de pinchos; spawner mantiene `VIRUS_TARGET_COUNT`.
19. `feat: eating virus splits cell in two` — al comer un virus, la celda se divide en **2 bolitas de distinto tamaño** con impulso de separación.
20. `feat: merge cooldown and recombination` — temporizador de fusión; las celdas se reúnen solo cuando ambas están listas y se solapan.
21. `feat: feeding virus splits virus` — alimentar el virus con masa expulsada; al pasar `VIRUS_FEED_THRESHOLD`, el virus dispara/divide otro virus.

### Fase 8 — Pulido y entrega
22. `feat: HUD (score, fps, controls)` — HUD con puntaje del jugador, FPS y controles; pantalla de game over + respawn.
23. `fix: balancing and glitches` — ajuste de constantes, repulsión entre celdas propias, límites del mundo, bordes.
24. `docs: README, screenshots and diagrams` — documenta arquitectura, controles, capturas y un diagrama de clases para el informe.

---

## 8. Controles (documéntalos en el HUD y el README)

- **Mouse:** mover (las celdas persiguen el cursor).
- **W:** expulsar masa.
- **(Opcional) Espacio:** dividir manualmente una celda (no requerido por la consigna; impleméntalo solo si sobra tiempo).
- **Esc:** pausa / reinicio.

---

## 9. Criterios de aceptación (revisar antes de entregar)

- [ ] La partida es un **Singleton** (`GameManager` autoload) y es la única fuente de estado global.
- [ ] Los pellets se generan **aleatoriamente** y se reponen.
- [ ] El jugador **come** pellets, **crece** y se vuelve **más lento**.
- [ ] Hay **IA** que busca comida, **caza** a los más pequeños y **huye** de los más grandes.
- [ ] Hay **virus** repartidos por la cancha.
- [ ] El jugador puede **expulsar masa** hacia el cursor.
- [ ] **Alimentar** un virus lo hace **dividirse** tras el umbral.
- [ ] **Comer** un virus divide al jugador en **2 bolitas de distinto tamaño**, que solo se **fusionan tras el cooldown**.
- [ ] Hay un **leaderboard top 10** actualizado en vivo.
- [ ] **POO clara**: jerarquía `Entity`/`Cell`/`Agent`, una clase por archivo, sin números mágicos.
- [ ] El repo es **público**, importa y corre con una **escena principal**, sin errores en consola.
- [ ] El historial de git refleja **un commit por avance** con mensajes descriptivos.

---

## 10. Instrucción final para el agente

Trabaja **fase por fase, commit por commit**, en orden. Después de implementar cada punto: ejecuta el juego, confirma que no hay errores, y haz el commit con el mensaje indicado. Mantén el código modular y tipado. Si un requisito de balance produce un juego injugable, ajusta las constantes en `Balance.gd` (commit `fix:`) en lugar de tocar la lógica. No avances a la siguiente fase hasta que la actual funcione.
