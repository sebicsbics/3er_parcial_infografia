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


func _process(delta: float) -> void:
	_decide_accum += delta
	if _decide_accum >= Balance.AI_DECISION_INTERVAL:
		_decide_accum = 0.0
		_decide()
	super._process(delta)


## Política de decisión por prioridades: huir > esquivar virus > cazar > comer >
## vagar. La IA solo percibe lo que entra en "su pantalla" (un rectángulo del
## tamaño de la ventana centrado en ella): no es omnisciente.
func _decide() -> void:
	var origin := get_centroid()
	var my_mass := largest_cell_mass()
	var half := _screen_half()

	# 1) Huir de una amenaza visible (máxima prioridad).
	var threat := _nearest_threat(origin, my_mass, half)
	if threat != null:
		_target_point = _flee_from(origin, threat.global_position)
		return

	# 2) Si es grande, esquivar virus visibles (lo dividirían).
	if my_mass > Balance.VIRUS_MASS:
		var virus := _nearest_virus(origin, half)
		if virus != null:
			_target_point = _flee_from(origin, virus.global_position)
			return

	# 3) Cazar una celda enemiga visible que pueda comer.
	var prey := _nearest_prey(origin, my_mass, half)
	if prey != null:
		_target_point = prey.global_position
		return

	# 4) Comer el pellet visible más cercano.
	var food := _nearest_pellet(origin, half)
	if food != null:
		_target_point = food.global_position
		return

	# 5) Vagar.
	_wander()


## Mitad del tamaño de la pantalla (en unidades de mundo): extensión de la percepción.
func _screen_half() -> Vector2:
	return get_viewport().get_visible_rect().size * 0.5


## ¿`pos` cae dentro de la "pantalla" de la IA (rectángulo centrado en `origin`)?
func _sees(origin: Vector2, pos: Vector2, half: Vector2) -> bool:
	var d := (pos - origin).abs()
	return d.x <= half.x and d.y <= half.y


## Punto destino para alejarse de `danger`.
func _flee_from(origin: Vector2, danger: Vector2) -> Vector2:
	var away: Vector2 = origin - danger
	if away.length() < 1.0:
		away = Vector2.RIGHT.rotated(randf() * TAU)
	return GameManager.clamp_to_world(origin + away.normalized() * Balance.AI_DANGER_RADIUS)


## Celda enemiga visible más cercana que puede comernos.
func _nearest_threat(origin: Vector2, my_mass: float, half: Vector2) -> Node:
	var best: Node = null
	var best_d := INF
	for other in GameManager.agents:
		if other == self or not is_instance_valid(other):
			continue
		for ocell in other.cells:
			if ocell.mass < my_mass * Balance.EAT_RATIO:
				continue
			if not _sees(origin, ocell.global_position, half):
				continue
			var d: float = origin.distance_squared_to(ocell.global_position)
			if d < best_d:
				best_d = d
				best = ocell
	return best


## Celda enemiga visible más cercana que podemos comer.
func _nearest_prey(origin: Vector2, my_mass: float, half: Vector2) -> Node:
	var best: Node = null
	var best_d := INF
	for other in GameManager.agents:
		if other == self or not is_instance_valid(other):
			continue
		for ocell in other.cells:
			if my_mass < ocell.mass * Balance.EAT_RATIO:
				continue
			if not _sees(origin, ocell.global_position, half):
				continue
			var d: float = origin.distance_squared_to(ocell.global_position)
			if d < best_d:
				best_d = d
				best = ocell
	return best


## Virus visible más cercano, o null.
func _nearest_virus(origin: Vector2, half: Vector2) -> Node:
	var best: Node = null
	var best_d := INF
	for v in GameManager.viruses:
		if not is_instance_valid(v):
			continue
		if not _sees(origin, v.global_position, half):
			continue
		var d: float = origin.distance_squared_to(v.global_position)
		if d < best_d:
			best_d = d
			best = v
	return best


## Pellet visible más cercano, o null.
func _nearest_pellet(origin: Vector2, half: Vector2) -> Node:
	var best: Node = null
	var best_d := INF
	for p in GameManager.pellets:
		if not is_instance_valid(p):
			continue
		if not _sees(origin, p.global_position, half):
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
