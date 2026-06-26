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
	_wander()


## Elige un punto aleatorio nuevo cuando llega cerca del actual.
func _wander() -> void:
	if get_centroid().distance_to(_target_point) < 150.0:
		_target_point = GameManager.random_world_position()
