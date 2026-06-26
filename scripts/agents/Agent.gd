class_name Agent
extends Node2D
## Base abstracta de un participante de la partida. Posee una o varias Cell; su
## score es la suma de la masa de sus celdas. Player y AIAgent comparten aquí la
## lógica de movimiento y solo difieren en cómo eligen el punto objetivo
## (get_target_point). El nodo Agent permanece en el origen: las celdas viven en
## coordenadas de mundo como hijas suyas.

signal died(agent: Agent)

const CELL_SCENE := preload("res://scenes/entities/Cell.tscn")

var agent_name: String = "Agent"
var color: Color = Color.WHITE
var cells: Array = []   ## Array[Cell]
## Última masa conocida mientras estaba vivo (al morir, get_score() ya da 0).
var last_known_score: float = 0.0


func _ready() -> void:
	GameManager.register_agent(self)


func _exit_tree() -> void:
	GameManager.unregister_agent(self)


func setup(new_name: String, new_color: Color) -> void:
	agent_name = new_name
	color = new_color


## Punto al que apuntan las celdas. Las subclases lo sobreescriben.
func get_target_point() -> Vector2:
	return get_centroid()


func _process(delta: float) -> void:
	if cells.is_empty():
		return
	var target := get_target_point()
	for cell in cells:
		cell.move_toward_point(target, delta)
	_apply_self_repulsion(delta)
	_handle_eating(delta)
	_handle_merge()
	last_known_score = get_score()


## Fusiona dos celdas propias cuando ambas superaron su cooldown y se solapan lo
## suficiente. La celda mayor sobrevive y absorbe a la menor (una fusión/frame).
func _handle_merge() -> void:
	var n := cells.size()
	if n < 2:
		return
	for i in n:
		for j in range(i + 1, n):
			var a: Cell = cells[i]
			var b: Cell = cells[j]
			if not (a.is_merge_ready() and b.is_merge_ready()):
				continue
			var dist := a.global_position.distance_to(b.global_position)
			if dist < maxf(a.radius, b.radius):
				var survivor := a if a.mass >= b.mass else b
				var absorbed := b if survivor == a else a
				survivor.mass += absorbed.mass
				remove_cell(absorbed)
				return


## Cada celda absorbe los pellets, masa expulsada, celdas enemigas y virus que
## alcanza. Se itera sobre una copia porque comer un virus puede crear celdas.
func _handle_eating(delta: float) -> void:
	for cell in cells.duplicate():
		if not is_instance_valid(cell):
			continue
		_cell_eat_pellets(cell, delta)
		_cell_eat_ejected(cell)
		_cell_eat_enemies(cell)
		_cell_eat_viruses(cell)


## Si una celda lo bastante grande solapa un virus, lo consume y se divide en dos.
func _cell_eat_viruses(cell: Cell) -> void:
	for virus in GameManager.viruses.duplicate():
		if not is_instance_valid(virus):
			continue
		if cell.mass <= Balance.VIRUS_MASS:
			continue
		if cell.global_position.distance_squared_to(virus.global_position) > cell.radius * cell.radius:
			continue
		if cell.overlaps_center(virus):
			_consume_virus(cell, virus)
			return


## Consume el virus y divide la celda en dos bolitas de distinto tamaño (60/40),
## con impulso de separación y cooldown de fusión. Respeta MAX_CELLS_PER_AGENT.
func _consume_virus(cell: Cell, virus: Node) -> void:
	var total: float = cell.mass + virus.mass
	GameManager.unregister_virus(virus)
	virus.queue_free()

	if cells.size() >= Balance.MAX_CELLS_PER_AGENT:
		cell.mass = total
		return

	var big := total * Balance.VIRUS_SPLIT_RATIO
	var small := total * (1.0 - Balance.VIRUS_SPLIT_RATIO)
	var dir := Vector2.RIGHT.rotated(randf() * TAU)

	cell.mass = big
	var new_cell := spawn_cell(cell.global_position + dir * cell.radius, small)
	cell.add_impulse(-dir * Balance.SPLIT_IMPULSE)
	new_cell.add_impulse(dir * Balance.SPLIT_IMPULSE)
	cell.start_merge_cooldown()
	new_cell.start_merge_cooldown()


## La celda absorbe masa expulsada que solapa (de cualquier agente, incluido el propio).
func _cell_eat_ejected(cell: Cell) -> void:
	var eaten: Array = []
	for blob in GameManager.ejected:
		if not is_instance_valid(blob):
			continue
		if cell.global_position.distance_squared_to(blob.global_position) > cell.radius * cell.radius:
			continue
		if cell.overlaps_center(blob):
			eaten.append(blob)
	for blob in eaten:
		cell.mass += blob.mass
		GameManager.unregister_ejected(blob)
		blob.queue_free()


## La celda se come las celdas de otros agentes que cumplen la regla de comer.
func _cell_eat_enemies(cell: Cell) -> void:
	for other in GameManager.agents:
		if other == self or not is_instance_valid(other):
			continue
		for ocell in other.cells.duplicate():
			if not is_instance_valid(ocell):
				continue
			if cell.global_position.distance_squared_to(ocell.global_position) > cell.radius * cell.radius:
				continue
			if cell.eats(ocell):
				cell.mass += ocell.mass
				other.remove_cell(ocell)


func _cell_eat_pellets(cell: Cell, delta: float) -> void:
	# Los pellets son atraídos (gravedad) cuando entran en el rango; cuanto más
	# cerca, más fuerte. Dentro del radio de la celda, se comen.
	var attract_range := cell.radius + Balance.PELLET_ATTRACT_RANGE
	var attract_range_sq := attract_range * attract_range
	var eaten: Array = []
	for pellet in GameManager.pellets:
		if not is_instance_valid(pellet):
			continue
		var dist_sq: float = cell.global_position.distance_squared_to(pellet.global_position)
		if dist_sq > attract_range_sq:
			continue
		if cell.eats(pellet):
			eaten.append(pellet)
			continue
		# Atracción proporcional a la cercanía.
		var dist := sqrt(dist_sq)
		var pull := 1.0 - dist / attract_range
		var dir: Vector2 = (cell.global_position - pellet.global_position) / maxf(dist, 0.001)
		pellet.global_position += dir * Balance.PELLET_ATTRACT_SPEED * pull * delta
	for pellet in eaten:
		cell.mass += pellet.mass
		GameManager.unregister_pellet(pellet)
		pellet.queue_free()


## Empuja entre sí las celdas propias que aún no pueden fusionarse, para que no se
## solapen por completo.
func _apply_self_repulsion(delta: float) -> void:
	var n := cells.size()
	if n < 2:
		return
	for i in n:
		for j in range(i + 1, n):
			var a: Cell = cells[i]
			var b: Cell = cells[j]
			if a.is_merge_ready() and b.is_merge_ready():
				continue
			var diff := a.global_position - b.global_position
			var dist := diff.length()
			var min_dist := a.radius + b.radius
			if dist < min_dist and dist > 0.01:
				var push := diff.normalized() * Balance.CELL_REPULSION * delta
				a.global_position += push
				b.global_position -= push


## --- Métricas para UI y cámara ---

func get_score() -> float:
	var total := 0.0
	for cell in cells:
		total += cell.mass
	return total


func get_centroid() -> Vector2:
	if cells.is_empty():
		return GameManager.world_size * 0.5
	var sum := Vector2.ZERO
	for cell in cells:
		sum += cell.global_position
	return sum / float(cells.size())


## Radio equivalente de todas las celdas combinadas (para el zoom de cámara).
func get_total_radius() -> float:
	var area := 0.0
	for cell in cells:
		area += cell.radius * cell.radius
	return sqrt(area)


## --- Gestión de celdas ---

func spawn_cell(global_pos: Vector2, m: float) -> Cell:
	var cell: Cell = CELL_SCENE.instantiate()
	add_child(cell)
	cell.setup(self, m, color)
	cell.global_position = GameManager.clamp_to_world(global_pos, cell.radius)
	cells.append(cell)
	return cell


## Divide cada celda con masa suficiente en dos mitades iguales, lanzando la
## nueva hacia `point` con un fuerte impulso (dash) para impulsarse y comer.
## Ambas mitades quedan con cooldown de fusión. Respeta MAX_CELLS_PER_AGENT.
func split_toward(point: Vector2) -> void:
	for cell in cells.duplicate():
		if cells.size() >= Balance.MAX_CELLS_PER_AGENT:
			break
		if cell.mass < Balance.SPLIT_MIN_MASS:
			continue
		var dir: Vector2 = (point - cell.global_position).normalized()
		if dir == Vector2.ZERO:
			dir = Vector2.RIGHT
		var half: float = cell.mass * 0.5
		cell.mass = half
		var new_cell := spawn_cell(cell.global_position + dir * cell.radius, half)
		new_cell.add_impulse(dir * Balance.SPLIT_DASH_IMPULSE)
		cell.start_merge_cooldown()
		new_cell.start_merge_cooldown()


func remove_cell(cell: Cell) -> void:
	cells.erase(cell)
	if is_instance_valid(cell):
		cell.queue_free()
	if cells.is_empty():
		_die()


## Se invoca cuando el agente se queda sin celdas. Por defecto se elimina del
## árbol. Player lo sobreescribe para gestionar game over / respawn.
func _die() -> void:
	died.emit(self)
	queue_free()


## Masa de la celda más grande del agente (referencia para comparar amenazas).
func largest_cell_mass() -> float:
	var m := 0.0
	for cell in cells:
		m = maxf(m, cell.mass)
	return m
