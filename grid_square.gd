extends Button

signal opened
signal flag_toggle
signal face_toggle
signal deac_radar
signal chord
signal outline
signal anim
signal down
signal up
signal toggle
signal flagger
signal tool_wheel

var open_button
var flag_button
var flag_release = false
var b_down = false
var open = false
var flagged = false
var flag_number = 0

var hold_flag = false
var hold_time = 0.5
var held = 0
var after_hold = false

var mine = false
var preset = false
var mistake = false
var nine = false
var value = 0
var mine_type = -99
var mine_value = 0
var operation = 0
var style = 1
var enabled = true
var blink_trigger = true
var outline_frame
var highlight_frame
@export var row_col = Vector2i(0, 0)
var max_size
var max_scale
var processed = false
var chording = true
var chord_flag = false
var nine_perimeter_mine = false
var pressure_mine = false
var doublemine = false
var triplemine = false
var antimine = false
var zero = false
var every_other = "1"

@export var outline_array = [0, 0, 0, 0]


func _ready() -> void :
	max_size = size
	max_scale = $Icon.scale
	chording = Main.db["chording"]

	if (Main.db["play_style"] == 0):
		open_button = "open"
		flag_button = "flag"
	else:
		open_button = "flag"
		flag_button = "open"

	if (Main.db["hold_to_flag"] == true):
		hold_flag = true
	hold_time = Main.db["hold_time"]

	flag_release = !Main.db["flag_click"]
	if ((row_col[0] %2) == (row_col[1] %2)): every_other = "2"
	else: every_other = "1"

	if ( !Main.db["graphics_quality"]):
		$Background1Low.set_visible(true)
		$Background1.set_visible(false)
		$Background2Low.set_visible(true)
		$Background2.set_visible(false)

	$Label.text = var_to_str(row_col[0]) + ", " + var_to_str(row_col[1])





func _process(_delta: float) -> void :
	if ( !open && hold_flag && b_down && enabled && operation != 2):
		held += _delta
		if held >= hold_time:
			held = 0
			b_down = false
			operation = 1
			button_pressed = !button_pressed
			_on_button_up()
			if (Main.db["mouse_drag"]): flag()
			after_hold = true

	if (enabled && b_down && operation != 2):
		if (Input.is_action_just_released(open_button) == true || Input.is_action_just_released(flag_button)):
			_on_toggled(true)
			_on_button_up()


func play_anim(chosen_style) -> void :
	style = chosen_style
	anim.emit(row_col, style, every_other)

func set_outline(frame) -> void :
	outline.emit(row_col, frame, style)



func _on_button_down() -> void :
	if ( !Main.db["tool_wheel"]):
		down.emit(row_col)
	else:
		tool_wheel.emit(row_col)





























func _on_button_up() -> void :
	if ( !Main.db["tool_wheel"]):
		up.emit(row_col)










func _on_toggled(_toggled_on: bool) -> void :
	if ( !Main.db["tool_wheel"]):
		toggle.emit(row_col, operation)































func flag() -> void :
	if ( !Main.db["tool_wheel"]):
		flagger.emit(row_col, flag_number)








































func pre_flag() -> void :
	flagged = true
	$Flag.visible = true
	flag_toggle.emit(flagged)

























































func reset_style_tile() -> void :
	if (Main.db["graphics_quality"]): $Background1.visible = true
	else: $Background1Low.visible = true
func reset_face_tile() -> void :
	$Flag.visible = false
func reset_music_tile() -> void :
	if (Main.db["graphics_quality"]): $Background1.visible = true
	else: $Background1Low.visible = true
func deactivate() -> void :
	enabled = false
	operation = -1
	$Icon.visible = false


func activate_radar(op) -> void :
	operation = op


























func blink() -> void :
	while (blink_trigger):
		$Background1.modulate = Color(100, 100, 100, 1)
		$Background1Low.modulate = Color(100, 100, 100, 1)
		await get_tree().create_timer(0.25).timeout
		$Background1.modulate = Color(1, 1, 1, 1)
		$Background1Low.modulate = Color(1, 1, 1, 1)
		await get_tree().create_timer(0.25).timeout

func blink2() -> void :
	while (blink_trigger):
		$Background1.visible = false
		$Background1Low.visible = false
		await get_tree().create_timer(0.25).timeout
		$Background1.visible = true
		$Background1Low.visible = true
		await get_tree().create_timer(0.25).timeout

func set_opened() -> void :
	if (Main.db["graphics_quality"]): $Background1.visible = !open
	else: $Background1Low.visible = !open

func set_flagged() -> void :
	$Flag.visible = flagged

func set_victory_flag() -> void :
	var frame = $Flag.get_frame()
	var prog = $Flag.get_frame_progress()
	$Flag.play("flag_gold")
	$Flag.set_frame_and_progress(frame, prog)

func icon_only() -> void :
	$Background1.visible = false
	$Background1Low.visible = false
	$Background2.visible = false
	$Background2Low.visible = false
	$Flag.visible = false
	$outline.visible = false
	$Icon.play("0")
	set_default_cursor_shape(0)

func get_frame_progress() -> float:
	return $Background1.get_frame_progress()

func set_frame_progress(fp) -> void :
	$Background1.set_frame_progress(fp)






















func high_to_low(switch) -> void :
	if ( !open):
		$Background1.set_visible( !switch)
		$Background1Low.set_visible(switch)
	$Background2.set_visible( !switch)
	$Background2Low.set_visible(switch)















func _on_mouse_entered() -> void :
	if (Main.db["mouse_drag"]):
		if ( !disabled && !b_down):
			if ((Input.is_action_pressed(flag_button) && !Main.db["flag_click"]) || 
			Input.is_action_pressed(open_button) && ( !Input.is_action_pressed(flag_button))):

				set_pressed_no_signal(true)
				button_down.emit()

func _on_mouse_exited() -> void :
	if (Main.db["mouse_drag"]):
		if ( !disabled && b_down):
			b_down = false
			held = 0
			set_pressed_no_signal(false)
			_on_button_up()
