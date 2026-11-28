extends Node2D
## "1" assistant for the 11 boss.
##
## Every few seconds it highlights a line through your cursor. WARN_TIME later
## a ball with a 1 on it zips down that line. If the cursor touches the ball
## it emits `hit`, and level.gd turns that into a punishment.

signal hit

const BALL_RADIUS := 30.0
const CURSOR_TOLERANCE := 6.0 # extra forgiveness around the cursor, in pixels
const WARN_TIME := 0.5 # seconds between the highlight and the zip
const ZIP_SPEED := 5000.0 # pixels per second (multiplied by the boss speed)
const FIRST_DELAY := 2.0 # wait before the first attack
const MIN_DELAY := 3.0 # wait between attacks (random in this range)
const MAX_DELAY := 6.0

enum State {IDLE, WARN, ZIP}

var boss
var speed := 1.0
var running := false
var state := State.IDLE
var countdown := 0.0
var warn_elapsed := 0.0
var path_start := Vector2.ZERO
var path_end := Vector2.ZERO
var path_dir := Vector2.RIGHT
var ball_pos := Vector2.ZERO
var already_hit := false


func _ready() -> void:
	z_index = 12


func begin(boss_node, boss_speed: float) -> void:
	boss = boss_node
	speed = boss_speed
	running = true
	state = State.IDLE
	countdown = FIRST_DELAY / speed
	queue_redraw()


func stop() -> void:
	running = false
	state = State.IDLE
	queue_redraw()


func _process(delta: float) -> void:
	if not running:
		return

	match state:
		State.IDLE:
			# don't stack on top of the boss's flag barrage
			if boss != null and is_instance_valid(boss) and boss.barrage_now:
				return
			countdown -= delta
			if countdown <= 0.0:
				_plan_path()

		State.WARN:
			warn_elapsed += delta
			if warn_elapsed >= WARN_TIME:
				state = State.ZIP
				ball_pos = path_start
				already_hit = false
			queue_redraw()

		State.ZIP:
			var prev := ball_pos
			ball_pos = ball_pos.move_toward(path_end, ZIP_SPEED * speed * delta)
			# test the whole segment travelled this frame so a fast ball can't skip the cursor
			if not already_hit:
				var mouse := get_local_mouse_position()
				var closest := Geometry2D.get_closest_point_to_segment(mouse, prev, ball_pos)
				if mouse.distance_to(closest) <= BALL_RADIUS + CURSOR_TOLERANCE:
					already_hit = true
					hit.emit()
			if ball_pos.is_equal_approx(path_end):
				state = State.IDLE
				countdown = randf_range(MIN_DELAY, MAX_DELAY) / speed
			queue_redraw()


func _plan_path() -> void:
	var mouse := get_local_mouse_position()
	path_dir = Vector2.RIGHT.rotated(randf() * TAU)

	# the part of the line that is on screen (works with the zoom/scroll camera)
	var view: Rect2 = (get_canvas_transform().affine_inverse() * get_viewport_rect()).grow(BALL_RADIUS * 2.0)
	var span := _clip_line(mouse, path_dir, view)
	if span.y - span.x < 100.0:
		span = Vector2(-1500.0, 1500.0)

	path_start = mouse + path_dir * span.x
	path_end = mouse + path_dir * span.y
	ball_pos = path_start
	warn_elapsed = 0.0
	state = State.WARN
	queue_redraw()


# Returns Vector2(t_min, t_max): where the line origin + dir * t is inside rect.
func _clip_line(origin: Vector2, dir: Vector2, rect: Rect2) -> Vector2:
	var t_min := -INF
	var t_max := INF
	for axis in 2:
		if absf(dir[axis]) < 0.00001:
			if origin[axis] < rect.position[axis] or origin[axis] > rect.end[axis]:
				return Vector2.ZERO
		else:
			var t1: float = (rect.position[axis] - origin[axis]) / dir[axis]
			var t2: float = (rect.end[axis] - origin[axis]) / dir[axis]
			t_min = maxf(t_min, minf(t1, t2))
			t_max = minf(t_max, maxf(t1, t2))
	return Vector2(t_min, t_max)


func _draw() -> void:
	match state:
		State.WARN:
			var t := clampf(warn_elapsed / WARN_TIME, 0.0, 1.0)
			var pulse := 0.5 + 0.5 * sin(warn_elapsed * 40.0)
			draw_line(path_start, path_end, Color(1.0, 0.85, 0.2, 0.15 + 0.2 * t), BALL_RADIUS * 2.0)
			draw_line(path_start, path_end, Color(1.0, 0.95, 0.5, 0.35 + 0.4 * pulse), 4.0)
			_draw_ball(path_start)
		State.ZIP:
			draw_line(ball_pos - path_dir * 160.0, ball_pos, Color(0.4, 0.6, 1.0, 0.5), BALL_RADIUS * 1.4)
			_draw_ball(ball_pos)


func _draw_ball(p: Vector2) -> void:
	draw_circle(p, BALL_RADIUS, Color(0.15, 0.3, 0.95))
	draw_arc(p, BALL_RADIUS, 0.0, TAU, 32, Color.WHITE, 3.0)
	var font := ThemeDB.fallback_font
	var font_size := 40
	var w := font.get_string_size("1", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var baseline := (font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5
	draw_string(font, p + Vector2(-w * 0.5, baseline), "1", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.WHITE)
