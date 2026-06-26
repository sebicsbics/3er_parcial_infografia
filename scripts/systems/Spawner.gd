class_name Spawner
extends Node
## Mantiene la cantidad objetivo de pellets en la arena, en posiciones aleatorias.
## Repone gradualmente (unos pocos por frame) para evitar tirones. Los pellets se
## agregan al nodo contenedor (el padre del spawner).

const PELLET_SCENE := preload("res://scenes/entities/Pellet.tscn")

## Máximo de pellets a instanciar por frame mientras se rellena hasta el objetivo.
const SPAWN_PER_FRAME: int = 25

@onready var _container: Node = get_parent()


func _process(_delta: float) -> void:
	var missing := Balance.PELLET_TARGET_COUNT - GameManager.pellets.size()
	if missing <= 0:
		return
	var to_spawn := mini(missing, SPAWN_PER_FRAME)
	for i in to_spawn:
		_spawn_pellet()


func _spawn_pellet() -> void:
	var pellet := PELLET_SCENE.instantiate()
	pellet.position = GameManager.random_world_position()
	_container.add_child(pellet)
