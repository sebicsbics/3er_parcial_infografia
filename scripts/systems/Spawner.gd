class_name Spawner
extends Node
## Mantiene la cantidad objetivo de pellets en la arena, en posiciones aleatorias.
## Repone gradualmente (unos pocos por frame) para evitar tirones. Los pellets se
## agregan al nodo contenedor (el padre del spawner).

const PELLET_SCENE := preload("res://scenes/entities/Pellet.tscn")
const VIRUS_SCENE := preload("res://scenes/entities/Virus.tscn")

## Máximo de pellets a instanciar por frame mientras se rellena hasta el objetivo.
const SPAWN_PER_FRAME: int = 25

@onready var _container: Node = get_parent()


func _process(_delta: float) -> void:
	_maintain_pellets()
	_maintain_viruses()


func _maintain_pellets() -> void:
	var missing := Balance.PELLET_TARGET_COUNT - GameManager.pellets.size()
	if missing <= 0:
		return
	var to_spawn := mini(missing, SPAWN_PER_FRAME)
	for i in to_spawn:
		_spawn_at(PELLET_SCENE)


func _maintain_viruses() -> void:
	if GameManager.viruses.size() >= Balance.VIRUS_TARGET_COUNT:
		return
	_spawn_at(VIRUS_SCENE)


func _spawn_at(scene: PackedScene) -> void:
	var entity := scene.instantiate()
	entity.position = GameManager.random_world_position()
	_container.add_child(entity)
