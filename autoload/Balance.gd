extends Node
## Constantes de balance del juego (autoload). Sin números mágicos repartidos
## por el código: todo el tuneo de jugabilidad vive aquí.

## --- Mundo ---
const WORLD_SIZE: Vector2 = Vector2(6000, 6000)
const GRID_STEP: float = 100.0                  ## separación de la cuadrícula de fondo

## --- Masa / radio ---
const RADIUS_FACTOR: float = 4.0                ## radius = RADIUS_FACTOR * sqrt(mass)
const START_MASS: float = 10.0                  ## masa inicial de una celda de jugador
const MIN_CELL_MASS: float = 10.0               ## masa mínima de una celda viva

## --- Pellets ---
const PELLET_MASS: float = 1.0
const PELLET_TARGET_COUNT: int = 800
const PELLET_ATTRACT_RANGE: float = 140.0       ## distancia extra (más allá del radio) de atracción
const PELLET_ATTRACT_SPEED: float = 260.0       ## velocidad máxima de atracción del pellet (px/s)

## --- Virus ---
const VIRUS_MASS: float = 100.0
const VIRUS_TARGET_COUNT: int = 20
const VIRUS_FEED_THRESHOLD: int = 7             ## masas para que un virus se divida
const VIRUS_SPLIT_RATIO: float = 0.6            ## reparto asimétrico al comer un virus
const VIRUS_SHOOT_SPEED: float = 700.0          ## velocidad del virus disparado

## --- Comer ---
const EAT_RATIO: float = 1.25                   ## A come a B si A.mass >= B.mass * EAT_RATIO
const EAT_OVERLAP: float = 0.4                  ## el centro de B debe estar dentro de A

## --- Velocidad ---
const MAX_SPEED: float = 600.0                  ## velocidad base (px/s)
const SPEED_EXPONENT: float = -0.44             ## speed = MAX_SPEED * pow(mass, SPEED_EXPONENT)

## --- Expulsar masa ---
const EJECT_MASS: float = 16.0                  ## masa descontada al expulsar
const EJECT_LOSS: float = 0.9                   ## % de masa conservada al expulsar
const EJECT_SPEED: float = 1000.0               ## velocidad inicial de la masa expulsada
const EJECT_FRICTION: float = 4.0               ## decaimiento de velocidad por segundo
const EJECTED_LIFETIME: float = 15.0            ## segundos antes de que la masa expulsada se desvanezca

## --- División / fusión ---
const MERGE_COOLDOWN_BASE: float = 15.0         ## segundos mínimos antes de fusionar
const MERGE_COOLDOWN_PER_MASS: float = 0.02     ## segundos extra por unidad de masa
const MAX_CELLS_PER_AGENT: int = 16
const SPLIT_IMPULSE: float = 400.0              ## impulso de separación al dividir (por virus)
const SPLIT_MIN_MASS: float = 2.0 * START_MASS  ## masa mínima para poder dividirse manualmente
const SPLIT_DASH_IMPULSE: float = 1200.0        ## impulso del dash al dividirse (Espacio)
const CELL_REPULSION: float = 200.0             ## repulsión entre celdas propias no fusionables
const IMPULSE_DAMP: float = 6.0                 ## amortiguación de impulsos de celda (1/s)

## --- Cámara ---
const CAMERA_BASE_ZOOM: float = 1.0
const CAMERA_ZOOM_FACTOR: float = 18.0          ## zoom = clamp(FACTOR / sqrt(radio_total))
const CAMERA_MIN_ZOOM: float = 0.25
const CAMERA_MAX_ZOOM: float = 1.2
const CAMERA_SMOOTH: float = 5.0                ## suavizado de seguimiento/zoom

## --- IA ---
const AI_COUNT: int = 12                        ## cantidad de agentes IA en la arena
const AI_DECISION_INTERVAL: float = 0.25        ## cada cuánto re-decide la IA (s)
const AI_DANGER_RADIUS: float = 600.0           ## distancia de huida al alejarse de una amenaza

## --- UI ---
const LEADERBOARD_REFRESH: float = 0.25         ## cada cuánto refresca el leaderboard (s)


## Radio en función de la masa.
func mass_to_radius(mass: float) -> float:
	return RADIUS_FACTOR * sqrt(mass)


## Velocidad en función de la masa (más grande = más lento).
func mass_to_speed(mass: float) -> float:
	return MAX_SPEED * pow(mass, SPEED_EXPONENT)


## Cooldown de fusión de una celda según su masa.
func merge_cooldown(mass: float) -> float:
	return MERGE_COOLDOWN_BASE + mass * MERGE_COOLDOWN_PER_MASS
