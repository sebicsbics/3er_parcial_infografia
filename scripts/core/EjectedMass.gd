class_name EjectedMass
extends Entity
## Proyectil de masa expulsada por un agente. Viaja en una dirección con velocidad
## inicial que decae por fricción. Puede ser comida por cualquier celda y puede
## alimentar virus (ver Virus). Se registra en GameManager.ejected.

var velocity: Vector2 = Vector2.ZERO
var _age: float = 0.0


func _ready() -> void:
	super()
	outline_width = 1.0
	mass = Balance.EJECT_MASS * Balance.EJECT_LOSS
	GameManager.register_ejected(self)


func _exit_tree() -> void:
	GameManager.unregister_ejected(self)


## Lanza la masa en una dirección con el color del emisor.
func launch(dir: Vector2, emitter_color: Color) -> void:
	color = emitter_color
	velocity = dir.normalized() * Balance.EJECT_SPEED


func _physics_process(delta: float) -> void:
	global_position += velocity * delta
	velocity = velocity.lerp(Vector2.ZERO, clampf(Balance.EJECT_FRICTION * delta, 0.0, 1.0))
	global_position = GameManager.clamp_to_world(global_position, radius)

	# Se desvanece tras un tiempo para no saturar la arena.
	_age += delta
	if _age >= Balance.EJECTED_LIFETIME:
		GameManager.unregister_ejected(self)
		queue_free()
