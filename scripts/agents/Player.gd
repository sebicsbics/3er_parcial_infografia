class_name Player
extends Agent
## Agente controlado por el jugador humano. Sus celdas persiguen la posición del
## cursor (en coordenadas de mundo).

func _ready() -> void:
	super()
	GameManager.set_player(self)


func get_target_point() -> Vector2:
	return get_global_mouse_position()


## El jugador no se elimina al morir: se notifica para mostrar game over / respawn.
func _die() -> void:
	died.emit(self)
