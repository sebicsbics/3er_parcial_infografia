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


## Política de decisión por prioridades: huir > cazar > comer > vagar.
func _decide() -> void:
	var origin := get_centroid()
	var my_mass := largest_cell_mass()

	# 1) Huir de una amenaza cercana (máxima prioridad).
	var threat := _nearest_threat(origin, my_mass)
	if threat != null:
		var away: Vector2 = origin - threat.global_position
		if away.length() < 1.0:
			away = Vector2.RIGHT.rotated(randf() * TAU)
		_target_point = GameManager.clamp_to_world(origin + away.normalized() * Balance.AI_DANGER_RADIUS)
		return

	# 2) Si es grande, esquivar virus cercanos (lo dividirían).
	if my_mass > Balance.VIRUS_MASS:
		var virus := _nearest_virus(origin)
		if virus != null:
			var away: Vector2 = origin - virus.global_position
			if away.length() < 1.0:
				away = Vector2.RIGHT.rotated(randf() * TAU)
			_target_point = GameManager.clamp_to_world(origin + away.normalized() * Balance.AI_DANGER_RADIUS)
			return

	# 3) Cazar una celda enemiga que pueda comer.
	var prey := _nearest_prey(origin, my_mass)
	if prey != null:
		_target_point = prey.global_position
		return

	# 4) Comer el pellet más cercano.
	var food := _nearest_pellet()
	if food != null:
		_target_point = food.global_position
		return

	# 5) Vagar.
	_wander()


## Celda enemiga más cercana que puede comernos, dentro del radio de peligro.
func _nearest_threat(origin: Vector2, my_mass: float) -> Node:
	var best: Node = null
	var best_d := Balance.AI_DANGER_RADIUS * Balance.AI_DANGER_RADIUS
	for other in GameManager.agents:
		if other == self or not is_instance_valid(other):
			continue
		for ocell in other.cells:
			if ocell.mass < my_mass * Balance.EAT_RATIO:
				continue
			var d: float = origin.distance_squared_to(ocell.global_position)
			if d < best_d:
				best_d = d
				best = ocell
	return best


## Celda enemiga más cercana que podemos comer, dentro del radio de visión.
func _nearest_prey(origin: Vector2, my_mass: float) -> Node:
	var best: Node = null
	var best_d := Balance.AI_VISION_RADIUS * Balance.AI_VISION_RADIUS
	for other in GameManager.agents:
		if other == self or not is_instance_valid(other):
			continue
		for ocell in other.cells:
			if my_mass < ocell.mass * Balance.EAT_RATIO:
				continue
			var d: float = origin.distance_squared_to(ocell.global_position)
			if d < best_d:
				best_d = d
				best = ocell
	return best


## Virus más cercano dentro del radio de peligro, o null.
func _nearest_virus(origin: Vector2) -> Node:
	var best: Node = null
	var best_d := Balance.AI_DANGER_RADIUS * Balance.AI_DANGER_RADIUS
	for v in GameManager.viruses:
		if not is_instance_valid(v):
			continue
		var d: float = origin.distance_squared_to(v.global_position)
		if d < best_d:
			best_d = d
			best = v
	return best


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
