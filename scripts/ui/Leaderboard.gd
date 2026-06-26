class_name Leaderboard
extends PanelContainer
## Tabla de los 10 mejores agentes por score. Pide el ranking a GameManager y se
## refresca en intervalos cortos (no cada frame). Resalta al jugador humano.

const ROWS: int = 10
const PLAYER_COLOR := Color(1.0, 0.85, 0.30)
const NORMAL_COLOR := Color(0.90, 0.92, 0.95)

@onready var _rows_box: VBoxContainer = $Margin/VBox/Rows

var _row_labels: Array[Label] = []
var _accum: float = 0.0


func _ready() -> void:
	for i in ROWS:
		var label := Label.new()
		label.add_theme_font_size_override("font_size", 16)
		_rows_box.add_child(label)
		_row_labels.append(label)
	_refresh()


func _process(delta: float) -> void:
	_accum += delta
	if _accum >= Balance.LEADERBOARD_REFRESH:
		_accum = 0.0
		_refresh()


func _refresh() -> void:
	var top := GameManager.get_top(ROWS)
	for i in ROWS:
		var label := _row_labels[i]
		if i < top.size():
			var agent: Node = top[i]
			label.text = "%d. %s — %d" % [i + 1, agent.agent_name, int(agent.get_score())]
			var is_player: bool = agent == GameManager.player
			label.add_theme_color_override("font_color", PLAYER_COLOR if is_player else NORMAL_COLOR)
			label.visible = true
		else:
			label.visible = false
