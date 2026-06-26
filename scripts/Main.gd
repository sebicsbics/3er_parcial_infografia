class_name Main
extends Node2D
## Escena principal: hospeda la arena, las entidades, los agentes, el spawner y la
## cámara. Crea al jugador al iniciar.

@onready var _agents: Node2D = $Agents


func _ready() -> void:
	print("AgarClone — escena principal cargada.")
	_spawn_player()


func _spawn_player() -> void:
	var player := Player.new()
	_agents.add_child(player)
	player.setup("Tú", Color(0.30, 0.70, 1.0))
	player.spawn_cell(GameManager.world_size * 0.5, Balance.START_MASS)
