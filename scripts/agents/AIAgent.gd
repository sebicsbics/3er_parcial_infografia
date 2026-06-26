class_name AIAgent
extends Agent
## Agente controlado por IA. Decide su punto objetivo en intervalos (no cada
## frame, por rendimiento). En esta etapa solo deambula; en commits posteriores
## se añaden buscar comida, cazar y huir.

var _target_point: Vector2 = Vector2.ZERO
var _decide_accum: float = 0.0


func _ready() -> void:
	super()
	_target_point = GameManager.world_size * 0.5


func get_target_point() -> Vector2:
	return _target_point


func _physics_process(delta: float) -> void:
	_decide_accum += delta
	if _decide_accum >= Balance.AI_DECISION_INTERVAL:
		_decide_accum = 0.0
		_decide()
	super._physics_process(delta)


## Política de decisión. Se irá enriqueciendo con prioridades (huir/cazar/comer).
func _decide() -> void:
	var food := _nearest_pellet()
	if food != null:
		_target_point = food.global_position
	else:
		_wander()


## Pellet más cercano dentro del radio de visión, o null.
func _nearest_pellet() -> Node:
	var origin := get_centroid()
	var best: Node = null
	var best_d := Balance.AI_VISION_RADIUS * Balance.AI_VISION_RADIUS
	for p in GameManager.pellets:
		if not is_instance_valid(p):
			continue
		var d: float = origin.distance_squared_to(p.global_position)
		if d < best_d:
			best_d = d
			best = p
	return best


## Elige un punto aleatorio nuevo cuando llega cerca del actual.
func _wander() -> void:
	if get_centroid().distance_to(_target_point) < 150.0:
		_target_point = GameManager.random_world_position()
