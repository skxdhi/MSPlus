extends RigidBody2D

signal ran_out_of_time
signal bounced

var v = Vector2(0.0, 0.0)
var direction = PI / 4
var time = 1.0
var piston_time = 0
var piston_frequency = 0.25
var piston_goal = 0
var beep = false
var go = true
var dial = true
var dial_time = 1.0
var acceleration
var ten_strikes = 0
var bounces = 0


func _ready() -> void :
	if (Main.ten_count > 0 && Main.adventure_mode && !Main.ten):
		v.x += Main.db["nine_time"]
		ten_strikes = Main.db["nine_strikes"]
		for i in range(ten_strikes):
			reduce_time()
			ten_strikes -= 1
	set_linear_velocity(v.rotated(direction))

	acceleration = 10.0


func _process(delta: float) -> void :
	if go:
		piston_time += delta
		if (dial): $Button / MineBody / Dial.rotation += ((delta * 2 * PI) / dial_time)
		if (position.x - $Button.size.x / 2 < 0):
			bounce_pi()
			position.x = $Button.size.x / 2
		if (position.y - $Button.size.y / 2 < 0):
			bounce()
			position.y = $Button.size.y / 2
		if (position.x + $Button.size.x / 2 > 1152):
			bounce_pi()
			position.x = 1152 - $Button.size.x / 2
		if (position.y + $Button.size.y / 2 > 960):
			bounce()
			position.y = 960 - $Button.size.y / 2

	if (piston_time > piston_frequency && piston_goal == 0):
		if (beep): $Beep.play()
		piston_time = 0
		piston_goal = 1
		piston1()
	elif (piston_time > piston_frequency && piston_goal == 1):
		piston_time = 0
		piston_goal = 2
		piston2()
	elif (piston_time > piston_frequency && piston_goal == 2):
		piston_time = 0
		piston_goal = 3
		piston3()
	elif (piston_time > piston_frequency && piston_goal == 3):
		piston_time = 0
		piston_goal = 0
		piston2()

func piston1() -> void :
	$Control1 / Piston1.offset[1] = 16
	$Control2 / Piston2.offset[1] = -16
	$Control3 / Piston3.offset[1] = 16
	$Control4 / Piston4.offset[1] = -16
	$Control5 / Piston5.offset[1] = 16
	$Control6 / Piston6.offset[1] = -16
	$Control7 / Piston7.offset[1] = 16
	$Control8 / Piston8.offset[1] = -16
	$Control9 / Piston9.offset[1] = 16
	$Control10 / Piston10.offset[1] = -16
func piston2() -> void :
	$Control1 / Piston1.offset[1] = 0
	$Control2 / Piston2.offset[1] = 0
	$Control3 / Piston3.offset[1] = 0
	$Control4 / Piston4.offset[1] = 0
	$Control5 / Piston5.offset[1] = 0
	$Control6 / Piston6.offset[1] = 0
	$Control7 / Piston7.offset[1] = 0
	$Control8 / Piston8.offset[1] = 0
	$Control9 / Piston9.offset[1] = 0
	$Control10 / Piston10.offset[1] = 0
func piston3() -> void :
	$Control1 / Piston1.offset[1] = -16
	$Control2 / Piston2.offset[1] = 16
	$Control3 / Piston3.offset[1] = -16
	$Control4 / Piston4.offset[1] = 16
	$Control5 / Piston5.offset[1] = -16
	$Control6 / Piston6.offset[1] = 16
	$Control7 / Piston7.offset[1] = -16
	$Control8 / Piston8.offset[1] = 16
	$Control9 / Piston9.offset[1] = -16
	$Control10 / Piston10.offset[1] = 16

func get_direction() -> float:
	return direction

func _on_button_pressed() -> void :
	$Reset.play()
	v.x += acceleration
	$Button / MineBody / Dial.rotation = 0
	$Button / Light.color = Color(1, 1, 1, 1)
	direction = randf_range(0, 2 * PI)
	set_linear_velocity(v.rotated(direction))
	$Button / MineBody / Number.frame = 10
	piston_frequency = 0.25
	beep = false
	$Timer.stop()
	$Timer.start()


func _on_timer_timeout() -> void :
	pass









func reduce_time() -> void :
	if ( !Main.db["master"]):
		if (Main.db["adventure_shield"] <= 0 || ten_strikes > 0):
			if (Main.db["pursuit"] != 0):
				if ($Timer.wait_time > 0.1): $Timer.wait_time -= 0.1
				if (dial_time > 0.1): dial_time -= 0.1
			else:
				if ($Timer.wait_time > 0.1): $Timer.wait_time -= 0.05
				if (dial_time > 0.1): dial_time -= 0.05
	else:
		$Timer.wait_time = 0.1
		dial_time = 0.1

func reset_pistons() -> void :
	$Button / MineBody.rotation = 0
	$Button / Piston1.position = Vector2(48, 48)
	$Button / Piston2.position = Vector2(48, 48)
	$Button / Piston3.position = Vector2(48, 48)
	$Button / Piston4.position = Vector2(48, 48)
	$Button / Piston5.position = Vector2(48, 48)
	$Button / Piston1.rotation_degrees = 0.0
	$Button / Piston2.rotation_degrees = 36.0
	$Button / Piston3.rotation_degrees = 72.0
	$Button / Piston4.rotation_degrees = 108.0
	$Button / Piston5.rotation_degrees = 144.0

func stop() -> void :
	dial = false
	go = false
	get_node("Timer").stop()
	set_linear_velocity(Vector2(0, 0))
	get_node("Button").set_disabled(true)
	beep = false

func bounce() -> void :

	bounces += 1
	bounced.emit(bounces)
	direction = - direction
	set_linear_velocity(v.rotated(direction))
	v.x += acceleration
	acceleration += 0.01

func bounce_pi() -> void :

	bounces += 1
	bounced.emit(bounces)
	direction = - (PI + direction)
	set_linear_velocity(v.rotated(direction))
	v.x += acceleration
	acceleration += 0.01

func _on_body_shape_entered(_body_rid: RID, body: Node, body_shape_index: int, _local_shape_index: int) -> void :
	if go:


		set_linear_velocity(v.rotated(body.get_direction()))
