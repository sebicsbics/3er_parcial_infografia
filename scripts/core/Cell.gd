class_name Cell
extends Entity
## Bolita controlable perteneciente a un Agent. Su velocidad depende de la masa
## (más grande = más lento). Además del movimiento hacia el punto objetivo, puede
## llevar un impulso temporal (knockback de división/expulsión) que se amortigua.

var agent: Node = null
## Impulso temporal (px/s) que se suma al movimiento y decae con el tiempo.
var impulse: Vector2 = Vector2.ZERO
## Momento (segundos) a partir del cual esta celda puede fusionarse.
var merge_ready_at: float = 0.0


func setup(owner_agent: Node, start_mass: float, col: Color) -> void:
	agent = owner_agent
	color = col
	mass = start_mass


func _now() -> float:
	return float(Time.get_ticks_msec()) / 1000.0


func is_merge_ready() -> bool:
	return _now() >= merge_ready_at


## Reinicia el cooldown de fusión en función de la masa actual.
func start_merge_cooldown() -> void:
	merge_ready_at = _now() + Balance.merge_cooldown(mass)


func add_impulse(v: Vector2) -> void:
	impulse += v


## Mueve la celda hacia `point` y aplica el impulso temporal. Restringe al mundo.
func move_toward_point(point: Vector2, delta: float) -> void:
	var to_target := point - global_position
	var speed := Balance.mass_to_speed(mass)
	if to_target.length() > 1.0:
		var step := to_target.normalized() * speed * delta
		if step.length() > to_target.length():
			step = to_target
		global_position += step

	# Impulso temporal con amortiguación exponencial.
	global_position += impulse * delta
	impulse = impulse.lerp(Vector2.ZERO, clampf(Balance.IMPULSE_DAMP * delta, 0.0, 1.0))

	global_position = GameManager.clamp_to_world(global_position, radius)
