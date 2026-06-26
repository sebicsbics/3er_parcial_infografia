class_name Player
extends Agent
## Agente controlado por el jugador humano. Sus celdas persiguen la posición del
## cursor (en coordenadas de mundo).

func _ready() -> void:
	super()
	GameManager.set_player(self)


const EJECTED_SCENE := preload("res://scenes/entities/EjectedMass.tscn")


func get_target_point() -> Vector2:
	return get_global_mouse_position()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_W:
				_eject_mass()
			KEY_SPACE:
				split_toward(get_global_mouse_position())


## Expulsa una bolita de masa desde cada celda con masa suficiente, hacia el cursor.
func _eject_mass() -> void:
	var aim := get_global_mouse_position()
	for cell in cells:
		if cell.mass < Balance.EJECT_MASS + Balance.START_MASS:
			continue
		var dir: Vector2 = (aim - cell.global_position).normalized()
		if dir == Vector2.ZERO:
			dir = Vector2.RIGHT
		cell.mass -= Balance.EJECT_MASS
		var blob: EjectedMass = EJECTED_SCENE.instantiate()
		GameManager.add_entity(blob)
		blob.global_position = cell.global_position + dir * (cell.radius + 4.0)
		blob.launch(dir, color)


## El jugador no se elimina al morir: se notifica para mostrar game over / respawn.
func _die() -> void:
	died.emit(self)
