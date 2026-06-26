# AgarClone — Clon de agar.io en Godot

Proyecto final de la materia **Infografía**. Videojuego tipo *agar.io* construido con
**Godot 4.3 (GDScript)**, con arquitectura orientada a objetos y un `GameManager` Singleton
como única fuente de estado global.

## Motor

- **Godot 4.3.stable** (GL Compatibility renderer).

## Cómo ejecutar

1. Abrir Godot 4.3.
2. *Import* → seleccionar el archivo `project.godot` de este repositorio.
3. Ejecutar la escena principal con **F5** (`scenes/Main.tscn`).

## Controles

| Acción | Control |
|--------|---------|
| Mover | Mouse (las celdas persiguen el cursor) |
| Expulsar masa | `W` |
| Pausa / reinicio | `Esc` |

## Mecánicas

- Pellets generados aleatoriamente que se reponen.
- Comer pellets → crecer y volverse más lento.
- IA que busca comida, caza a los más pequeños y huye de los más grandes.
- Virus repartidos por la cancha.
- Expulsar masa hacia el cursor; alimentar virus lo divide.
- Comer un virus divide la celda en dos (con cooldown de fusión).
- Leaderboard top-10 en vivo.

## Arquitectura

```
Entity (Area2D)  →  Pellet · Virus · EjectedMass · Cell
Agent (Node2D)   →  Player · AIAgent
GameManager (autoload / Singleton)  ·  Balance (constantes de balance)
```

## Estado del desarrollo

En construcción por fases (ver historial de git, un commit por avance).
