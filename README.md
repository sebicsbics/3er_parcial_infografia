# AgarClone — Clon de agar.io en Godot

Proyecto final de la materia **Infografía**. Videojuego tipo *agar.io* construido con
**Godot 4.3 (GDScript)**, con arquitectura orientada a objetos y un `GameManager`
Singleton como única fuente de estado global.

![Gameplay](docs/captures/gameplay.png)

## Motor

- **Godot 4.3.stable** (renderer GL Compatibility).

## Cómo ejecutar

1. Abrir Godot 4.3.
2. *Import* → seleccionar el archivo `project.godot` de este repositorio.
3. Ejecutar con **F5** (la escena principal es `scenes/Main.tscn`).

## Controles

| Acción | Control |
|--------|---------|
| Mover | Mouse (las celdas persiguen el cursor) |
| Expulsar masa | `W` |
| Dividirse con dash (impulsarse para comer) | `Espacio` |
| Reaparecer (tras morir) | `Espacio` |
| Reiniciar partida | `Esc` |

## Mecánicas implementadas

- **Pellets** generados aleatoriamente que se reponen hasta una cantidad objetivo.
- Comer pellets → **crecer** y volverse **más lento** (`speed = MAX_SPEED · mass^-0.44`).
- **IA** con prioridades: huir de amenazas, esquivar virus (si es grande), cazar a los
  más pequeños, buscar comida o vagar.
- **Virus** repartidos por la cancha (render de púas).
- **Expulsar masa** (`W`) hacia el cursor; cualquiera puede comerla.
- **Alimentar** un virus con masa expulsada lo hace **disparar otro virus** tras un umbral.
- **Comer** un virus divide la celda en **dos bolitas de distinto tamaño** (60/40), que
  solo se **fusionan tras un cooldown**.
- **Leaderboard top-10** en vivo, resaltando al jugador.
- HUD con masa y FPS; pantalla de **game over** con respawn.

## Arquitectura

`GameManager` (autoload) es la **única fuente de estado global**: mantiene las listas de
agentes y entidades, calcula el ranking y controla el estado de la partida. Las entidades
no se buscan entre sí con `get_node`; consultan estas listas. Toda constante de balance
vive en `Balance` (autoload), sin números mágicos en la lógica.

### Jerarquía de clases (POO)

```mermaid
classDiagram
    Area2D <|-- Entity
    Entity <|-- Pellet
    Entity <|-- Virus
    Entity <|-- EjectedMass
    Entity <|-- Cell
    Node2D <|-- Agent
    Agent <|-- Player
    Agent <|-- AIAgent
    Agent o-- Cell : posee

    class Entity {
        +float mass
        +float radius
        +can_eat(other) bool
        +overlaps_center(other) bool
    }
    class Cell {
        +Agent agent
        +Vector2 impulse
        +float merge_ready_at
        +move_toward_point(p, dt)
    }
    class Agent {
        +String agent_name
        +Array~Cell~ cells
        +get_score() float
        +get_target_point() Vector2
    }
    class Player {
        +get_target_point() Vector2  // cursor
    }
    class AIAgent {
        -_decide()  // huir/cazar/comer/vagar
    }
```

### Estructura de carpetas

```
autoload/   GameManager.gd, Balance.gd      (singletons)
scripts/
  core/     Entity, Cell, Pellet, Virus, EjectedMass
  agents/   Agent, Player, AIAgent
  systems/  Arena, Spawner, GameCamera
  ui/       HUD, Leaderboard
scenes/     Main.tscn, entities/*, ui/*
docs/       capturas y material para el informe
```

### Flujo de eventos (señales)

```mermaid
flowchart LR
    Cell -- come --> mass[mass_changed]
    Agent -- sin celdas --> died
    died --> GameManager
    GameManager -- game_over --> HUD
    GameManager -- leaderboard_changed --> Leaderboard
```

## Modelo de balance

Todas las constantes están en `autoload/Balance.gd`. Claves:

- `radius = RADIUS_FACTOR · sqrt(mass)` — el área crece lineal con la masa.
- `speed = MAX_SPEED · pow(mass, SPEED_EXPONENT)` — más grande, más lento.
- A come a B si `A.mass ≥ B.mass · EAT_RATIO` **y** el centro de B está dentro de A.
- `cooldown_fusión = MERGE_COOLDOWN_BASE + mass · MERGE_COOLDOWN_PER_MASS`.

## Bitácora

El historial de git funciona como bitácora: **un commit por avance**, con
[Conventional Commits](https://www.conventionalcommits.org/), organizado en 8 fases
(infraestructura, núcleo/mundo, entidades, jugador, IA, leaderboard, expulsión, virus,
pulido).
