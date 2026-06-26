class_name Virus
extends Entity
## Pincho repartido por la cancha. Es comestible (divide a quien lo come) y
## alimentable con masa expulsada (al superar un umbral, dispara otro virus).
## Render como estrella de púas. Se registra en GameManager.viruses.

const SPIKES: int = 18
const INNER_RATIO: float = 0.82
const VIRUS_COLOR := Color(0.27, 0.85, 0.38)

## Ruta del propio escenario: se carga de forma perezosa para evitar un ciclo de
## preload (Virus.gd preload de Virus.tscn que a su vez referencia Virus.gd).
const VIRUS_SCENE_PATH := "res://scenes/entities/Virus.tscn"

var feed_count: int = 0
var last_feed_dir: Vector2 = Vector2.RIGHT
## Velocidad para los virus recién disparados (decae por fricción).
var velocity: Vector2 = Vector2.ZERO


func _ready() -> void:
	super()
	color = VIRUS_COLOR
	mass = Balance.VIRUS_MASS
	GameManager.register_virus(self)


func _exit_tree() -> void:
	GameManager.unregister_virus(self)


func _physics_process(delta: float) -> void:
	if velocity.length_squared() > 1.0:
		global_position += velocity * delta
		velocity = velocity.lerp(Vector2.ZERO, clampf(Balance.EJECT_FRICTION * delta, 0.0, 1.0))
		global_position = GameManager.clamp_to_world(global_position, radius)
	_check_feeding()


## Detecta masa expulsada que impacta el virus y lo alimenta.
func _check_feeding() -> void:
	for blob in GameManager.ejected.duplicate():
		if not is_instance_valid(blob):
			continue
		if global_position.distance_squared_to(blob.global_position) > radius * radius:
			continue
		_feed(blob)
		return


## Suma una masa al virus; al superar el umbral, dispara un nuevo virus.
func _feed(blob: Node) -> void:
	var dir: Vector2 = blob.velocity
	if dir.length() < 1.0:
		dir = global_position - blob.global_position
	last_feed_dir = dir.normalized()
	if last_feed_dir == Vector2.ZERO:
		last_feed_dir = Vector2.RIGHT
	feed_count += 1
	mass += blob.mass
	GameManager.unregister_ejected(blob)
	blob.queue_free()
	if feed_count >= Balance.VIRUS_FEED_THRESHOLD:
		_shoot_new_virus()


## Reinicia el virus y dispara otro en la dirección del último alimento.
func _shoot_new_virus() -> void:
	feed_count = 0
	mass = Balance.VIRUS_MASS
	var nv: Virus = (load(VIRUS_SCENE_PATH) as PackedScene).instantiate()
	GameManager.add_entity(nv)
	nv.global_position = global_position + last_feed_dir * (radius * 2.0)
	nv.velocity = last_feed_dir * Balance.VIRUS_SHOOT_SPEED


func _draw() -> void:
	var points := PackedVector2Array()
	var count := SPIKES * 2
	for i in count:
		var ang := TAU * float(i) / float(count)
		var r: float = radius if i % 2 == 0 else radius * INNER_RATIO
		points.append(Vector2(cos(ang), sin(ang)) * r)
	draw_colored_polygon(points, color)
	# Núcleo interior más oscuro para dar profundidad.
	draw_circle(Vector2.ZERO, radius * 0.55, color.darkened(0.25))
