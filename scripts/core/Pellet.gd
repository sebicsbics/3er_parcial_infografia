class_name Pellet
extends Entity
## Comida estática pequeña. Se registra en GameManager al entrar al árbol y se
## da de baja al salir, para que el spawner pueda reponer la cantidad objetivo.

func _ready() -> void:
	super()
	color = Color.from_hsv(randf(), 0.7, 1.0)
	outline_width = 0.0
	mass = Balance.PELLET_MASS
	GameManager.register_pellet(self)


func _exit_tree() -> void:
	GameManager.unregister_pellet(self)
