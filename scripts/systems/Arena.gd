class_name Arena
extends Node2D
## Dibuja el mundo: fondo, cuadrícula de referencia (sensación de escala) y borde.
## Los límites lógicos viven en GameManager.world_size (poblado desde Balance).

const BG_COLOR := Color(0.07, 0.08, 0.10)
const GRID_COLOR := Color(0.15, 0.17, 0.20)
const BORDER_COLOR := Color(0.85, 0.30, 0.30)


func _ready() -> void:
	# Dibujarse por debajo de todas las entidades.
	z_index = -100


func _draw() -> void:
	var size := GameManager.world_size
	var step := Balance.GRID_STEP

	# Fondo.
	draw_rect(Rect2(Vector2.ZERO, size), BG_COLOR, true)

	# Líneas verticales (antialiased y algo más anchas para no titilar al mover/zoom).
	var x := 0.0
	while x <= size.x:
		draw_line(Vector2(x, 0), Vector2(x, size.y), GRID_COLOR, 2.0, true)
		x += step

	# Líneas horizontales.
	var y := 0.0
	while y <= size.y:
		draw_line(Vector2(0, y), Vector2(size.x, y), GRID_COLOR, 2.0, true)
		y += step

	# Borde del mundo.
	draw_rect(Rect2(Vector2.ZERO, size), BORDER_COLOR, false, 6.0)
