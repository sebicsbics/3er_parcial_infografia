class_name GameCamera
extends Camera2D
## Cámara que sigue al jugador y ajusta el zoom según su tamaño total, para que
## el entorno visible crezca a medida que el jugador se hace grande.
##
## Si todavía no hay jugador (antes del spawn o tras game over), se centra en el
## medio del mundo con zoom base.

func _ready() -> void:
	make_current()
	position = GameManager.world_size * 0.5


func _process(delta: float) -> void:
	var target_pos := GameManager.world_size * 0.5
	var target_zoom := Balance.CAMERA_BASE_ZOOM

	var player: Node = GameManager.player
	if is_instance_valid(player) and player.has_method("get_centroid"):
		target_pos = player.get_centroid()
		var total_radius: float = player.get_total_radius()
		if total_radius > 0.0:
			var z := Balance.CAMERA_ZOOM_FACTOR / sqrt(total_radius)
			target_zoom = clampf(z, Balance.CAMERA_MIN_ZOOM, Balance.CAMERA_MAX_ZOOM)

	var t := clampf(Balance.CAMERA_SMOOTH * delta, 0.0, 1.0)
	position = position.lerp(target_pos, t)
	zoom = zoom.lerp(Vector2(target_zoom, target_zoom), t)
