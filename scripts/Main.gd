class_name Main
extends Node2D
## Escena principal: hospeda la arena, las entidades, los agentes, el spawner y la
## cámara. Crea al jugador al iniciar.

@onready var _agents: Node2D = $Agents


const AI_NAMES: Array[String] = [
	"Nova", "Zeta", "Orbe", "Pulpo", "Comet", "Vortex", "Bólido", "Quark",
	"Pixel", "Glob", "Titán", "Eco", "Nimbo", "Drako", "Lumen", "Cosmo",
]


func _ready() -> void:
	print("AgarClone — escena principal cargada.")
	GameManager.reset()
	GameManager.entities_root = $Entities
	_spawn_player()
	_spawn_ai_agents()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE:
				get_tree().reload_current_scene()
			KEY_SPACE:
				if GameManager.state == GameManager.State.GAME_OVER:
					_respawn_player()


func _spawn_player() -> void:
	var player := Player.new()
	_agents.add_child(player)
	player.setup("Tú", Color(0.30, 0.70, 1.0))
	player.spawn_cell(GameManager.world_size * 0.5, Balance.START_MASS)
	player.died.connect(_on_player_died)


## El jugador murió: registra el game over (su masa final ya es 0; se usa la última conocida).
func _on_player_died(agent: Agent) -> void:
	GameManager.trigger_game_over(agent.get_score())
	if is_instance_valid(agent):
		agent.queue_free()
	GameManager.player = null


func _respawn_player() -> void:
	GameManager.state = GameManager.State.PLAYING
	_spawn_player()
	GameManager.player_respawned.emit()


func _spawn_ai_agents() -> void:
	for i in Balance.AI_COUNT:
		_spawn_one_ai(i)


func _spawn_one_ai(index: int) -> void:
	var ai := AIAgent.new()
	_agents.add_child(ai)
	var ai_name: String = AI_NAMES[index % AI_NAMES.size()]
	ai.setup(ai_name, Color.from_hsv(randf(), 0.6, 0.95))
	ai.spawn_cell(GameManager.random_world_position(), Balance.START_MASS)
	ai.died.connect(_on_ai_died)


## Repone un agente IA tras su muerte para mantener la población de la arena.
func _on_ai_died(_agent: Agent) -> void:
	_spawn_one_ai.call_deferred(randi())
