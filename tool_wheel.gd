extends GridContainer

signal reveal
signal quantize
signal negate
signal flag

var row_col = Vector2i(-1, -1)
var tool_flag = 1
var tool_negate = 1

func _ready() -> void :
	pass
func _process(_delta: float) -> void :
	pass


func _on_reveal_button_pressed() -> void :
	reveal.emit(row_col)


func _on_quantify_button_pressed() -> void :
	quantize.emit(row_col)


func _on_negate_button_pressed() -> void :
	negate.emit(row_col)


func _on_flag_button_pressed() -> void :
	flag.emit(row_col)

func shrink(x) -> void :
	set_scale(Vector2(x * scale.x, x * scale.y))
