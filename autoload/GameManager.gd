extends Node
## Singleton de la partida (autoload). Única fuente de estado global.
##
## Mantiene las listas globales de entidades y agentes, registra/da de baja
## entidades, calcula el ranking (top 10) y controla el estado de partida.
## Las entidades NO se buscan entre sí con get_node mágico: consultan estas listas.

signal leaderboard_changed(entries: Array)
signal game_over(final_score: float)
signal player_respawned()

enum State { PLAYING, GAME_OVER }

## Límites del mundo (tomado de Balance).
var world_size: Vector2 = Vector2(6000, 6000)

var state: State = State.PLAYING


func _ready() -> void:
	world_size = Balance.WORLD_SIZE

## Listas globales de entidades vivas.
var agents: Array = []        ## Array[Agent]
var pellets: Array = []       ## Array[Pellet]
var viruses: Array = []       ## Array[Virus]
var ejected: Array = []       ## Array[EjectedMass]

## Referencia directa al agente humano (puede ser null tras game over).
var player: Node = null

## Score del jugador conservado por el SINGLETON: aunque el nodo Player se
## destruya al morir, este valor persiste, y al reconectarse (respawn) el nuevo
## jugador lo recupera. Demuestra que el estado vive en el autoload, no en el nodo.
var persistent_player_score: float = 0.0

## Nodo contenedor de entidades del mundo (lo fija Main al iniciar).
var entities_root: Node = null


## Agrega una entidad al mundo (contenedor de entidades de la escena principal).
func add_entity(node: Node) -> void:
	if entities_root != null:
		entities_root.add_child(node)


func reset() -> void:
	agents.clear()
	pellets.clear()
	viruses.clear()
	ejected.clear()
	player = null
	persistent_player_score = 0.0
	state = State.PLAYING


## --- Registro / baja de agentes ---

func register_agent(agent: Node) -> void:
	if agent not in agents:
		agents.append(agent)


func unregister_agent(agent: Node) -> void:
	agents.erase(agent)
	if agent == player:
		player = null


func set_player(agent: Node) -> void:
	player = agent
	register_agent(agent)


## --- Registro / baja de entidades ---

func register_pellet(p: Node) -> void:
	pellets.append(p)


func unregister_pellet(p: Node) -> void:
	pellets.erase(p)


func register_virus(v: Node) -> void:
	viruses.append(v)


func unregister_virus(v: Node) -> void:
	viruses.erase(v)


func register_ejected(e: Node) -> void:
	ejected.append(e)


func unregister_ejected(e: Node) -> void:
	ejected.erase(e)


## --- Ranking ---

## Devuelve los agentes ordenados por score descendente (todos).
func get_ranking() -> Array:
	var living := agents.filter(func(a: Node) -> bool: return is_instance_valid(a))
	living.sort_custom(func(a: Node, b: Node) -> bool: return a.get_score() > b.get_score())
	return living


## Top N agentes para el leaderboard.
func get_top(n: int = 10) -> Array:
	var ranking := get_ranking()
	return ranking.slice(0, n)


## --- Estado de partida ---

func trigger_game_over(final_score: float) -> void:
	if state == State.GAME_OVER:
		return
	state = State.GAME_OVER
	game_over.emit(final_score)


## Posición aleatoria válida dentro del mundo.
func random_world_position() -> Vector2:
	return Vector2(
		randf_range(0.0, world_size.x),
		randf_range(0.0, world_size.y)
	)


## Restringe una posición a los límites del mundo, dado un radio.
func clamp_to_world(pos: Vector2, radius: float = 0.0) -> Vector2:
	return Vector2(
		clampf(pos.x, radius, world_size.x - radius),
		clampf(pos.y, radius, world_size.y - radius)
	)
