class_name Entity
extends Area2D
## Clase base de toda entidad redonda del juego (pellet, virus, masa expulsada,
## celda). Centraliza la relación masa↔radio, el dibujado del círculo y una forma
## de colisión circular. La detección de "comer" se resuelve por distancia usando
## las listas de GameManager (ver Cell), no por señales de Area2D.

var mass: float = 1.0: set = set_mass
var radius: float = 0.0
var color: Color = Color.WHITE
var outline_color: Color = Color(0, 0, 0, 0.35)
var outline_width: float = 2.0

var _shape: CircleShape2D


func _ready() -> void:
	# Forma de colisión creada por código para que todas las subclases la hereden
	# sin duplicarla en cada escena.
	if _shape == null:
		_shape = CircleShape2D.new()
		var cs := CollisionShape2D.new()
		cs.shape = _shape
		add_child(cs)
	_update_geometry()


func set_mass(value: float) -> void:
	mass = maxf(value, 0.0)
	_update_geometry()
	queue_redraw()


func _update_geometry() -> void:
	radius = Balance.mass_to_radius(mass)
	if _shape != null:
		_shape.radius = radius


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, color)
	if outline_width > 0.0:
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, outline_color, outline_width, true)


## ¿Esta entidad puede comerse a `other`? (regla de masa de Balance).
func can_eat(other: Entity) -> bool:
	return mass >= other.mass * Balance.EAT_RATIO


## ¿El centro de `other` está suficientemente dentro de esta entidad?
func overlaps_center(other: Entity) -> bool:
	var d := global_position.distance_to(other.global_position)
	return d < radius - other.radius * Balance.EAT_OVERLAP


## Conveniencia: regla completa de comer (masa + solapamiento).
func eats(other: Entity) -> bool:
	return can_eat(other) and overlaps_center(other)
