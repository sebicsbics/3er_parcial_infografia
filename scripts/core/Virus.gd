class_name Virus
extends Entity
## Pincho repartido por la cancha. Es comestible (divide a quien lo come) y
## alimentable con masa expulsada (al superar un umbral, dispara otro virus).
## Render como estrella de púas. Se registra en GameManager.viruses.

const SPIKES: int = 18
const INNER_RATIO: float = 0.82
const VIRUS_COLOR := Color(0.27, 0.85, 0.38)

var feed_count: int = 0
var last_feed_dir: Vector2 = Vector2.RIGHT


func _ready() -> void:
	super()
	color = VIRUS_COLOR
	mass = Balance.VIRUS_MASS
	GameManager.register_virus(self)


func _exit_tree() -> void:
	GameManager.unregister_virus(self)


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
