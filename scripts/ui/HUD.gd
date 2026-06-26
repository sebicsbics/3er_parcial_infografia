class_name HUD
extends Control
## Muestra el puntaje del jugador, los FPS y los controles. Gestiona la pantalla
## de game over (visible al morir, oculta al reaparecer).

@onready var _fps_label: Label = $FPSLabel
@onready var _score_label: Label = $ScoreLabel
@onready var _gameover: Control = $GameOver
@onready var _final_label: Label = $GameOver/Panel/VBox/FinalScore

var _last_score: float = 0.0


func _ready() -> void:
	_gameover.visible = false
	GameManager.game_over.connect(_on_game_over)
	GameManager.player_respawned.connect(_on_respawned)


func _process(_delta: float) -> void:
	_fps_label.text = "FPS: %d" % Engine.get_frames_per_second()
	var p: Node = GameManager.player
	if is_instance_valid(p) and not p.cells.is_empty():
		_last_score = p.get_score()
		_score_label.text = "Masa: %d" % int(_last_score)
	else:
		_score_label.text = "Masa: —"


func _on_game_over(final_score: float) -> void:
	# Si el score informado es 0 (las celdas ya se eliminaron), usa el último vivo.
	var shown := final_score if final_score > 0.0 else _last_score
	_final_label.text = "Masa final: %d" % int(shown)
	_gameover.visible = true


func _on_respawned() -> void:
	_gameover.visible = false
