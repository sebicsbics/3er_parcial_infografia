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
				_restart_player()
			KEY_SPACE:
				if GameManager.state == GameManager.State.GAME_OVER:
					_respawn_player()


func _spawn_player() -> void:
	var player := Player.new()
	_agents.add_child(player)
	player.setup("Tú", Color(0.30, 0.70, 1.0))
	# El score se recupera del SINGLETON: si ya había uno guardado (tras morir),
	# el nuevo nodo reaparece con esa misma masa, demostrando que el estado vive
	# en GameManager y no en el Player destruido.
	var start_mass: float = maxf(Balance.START_MASS, GameManager.persistent_player_score)
	player.spawn_cell(GameManager.world_size * 0.5, start_mass)
	player.died.connect(_on_player_died)


## El jugador murió: guarda su última masa en el SINGLETON antes de destruir el nodo.
func _on_player_died(agent: Agent) -> void:
	GameManager.persistent_player_score = agent.last_known_score
	GameManager.trigger_game_over(agent.last_known_score)
	if is_instance_valid(agent):
		agent.queue_free()
	GameManager.player = null


func _respawn_player() -> void:
	GameManager.state = GameManager.State.PLAYING
	_spawn_player()
	GameManager.player_respawned.emit()


## Reinicia SOLO al jugador a su masa inicial, sin tocar la sala: la misma
## instancia de GameManager y los demás agentes (con su masa) siguen vivos.
## Demuestra que el mundo es estado del singleton, independiente de tu jugador.
func _restart_player() -> void:
	GameManager.persistent_player_score = 0.0
	var old: Node = GameManager.player
	GameManager.player = null
	if is_instance_valid(old):
		# Sacarlo de la lista y vaciar sus celdas para que, antes de liberarse,
		# no interactúe (ni se coma al jugador nuevo que aparece en el centro).
		GameManager.unregister_agent(old)
		old.cells.clear()
		old.queue_free()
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
