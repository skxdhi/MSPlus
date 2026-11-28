extends Panel

signal anim

var r
var max_size
var max_scale
var style_string
var variant = "1"
var row_col = Vector2i(0, 0)
var every_other


func _ready() -> void :
	max_size = size
	max_scale = $decor.scale

	if ((row_col[0] %2) == (row_col[1] %2)): every_other = "2"
	else: every_other = "1"

	if ( !Main.db["graphics_quality"]):
		$waterlow.set_visible(true)
		$water.set_visible(false)

	$Label.text = var_to_str(row_col[0]) + ", " + var_to_str(row_col[1])


func _process(_delta: float) -> void :
	pass


func play_anim(style) -> void :
	anim.emit(row_col, style)





























func high_to_low(switch) -> void :
	$water.set_visible( !switch)
	$waterlow.set_visible(switch)
