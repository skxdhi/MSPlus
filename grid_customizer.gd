extends CenterContainer

signal update_tiles
signal update_preview

@export var tile: PackedScene
@export var point: PackedScene
var tile_array = []
var edge_array = []
var rows: int
var columns: int
var held_down
var mirror_mode = 0
var mine_mode = false
var mine_value = 1
var mine_quant = 1
var mine_negate = 1
var nines = 0
var tens = 0
var elevens = 0
var png_map
var pixel_color

var tile_on_color = Color(1, 1, 1, 1)
var tile_off_color = Color(240.0 / 255.0, 0, 0, 1)
var edge_off_color = Color(0, 0, 0, 1)
var edge_on_color = Color(0, 1, 0, 1)
var mine_color = Color(240.0 / 255.0, 110.0 / 255.0, 70.0 / 255.0, 1)
var boss_color = Color(170.0 / 255.0, 0, 220.0 / 255.0, 1)

func _ready() -> void :
	pass

func _process(delta: float) -> void :
	pass

func set_mine_value(initial_value) -> void :
	mine_value = initial_value * mine_quant * mine_negate

func build_board():
	$TileGrid.columns = columns
	var t
	var size_c = ((size.x - (columns)) / columns)
	var size_r = ((size.y - (rows)) / rows)

	var tile_length
	if size_c < size_r:
		tile_length = size_c - 1
	else:
		tile_length = size_r - 1
	var final_edges = []

	for i in range(rows):
		var row_array = []
		var edges_1 = []
		var edges_2 = []
		for j in range(columns):
			t = tile.instantiate()
			t.rc = Vector2i(i, j)
			t.switch.connect(_switch_tile)
			t.held_down.connect(_draw_freely)
			t.coordinates.connect(_mirror_tile)
			t.more_or_less.connect(_update_tiles)
			t.hold_edge.connect(_draw_edge_freely)
			t.mirror_edge.connect(_mirror_edge)
			t.switch_edge.connect(_switch_edge)
			$TileGrid.add_child(t)
			t.expand(tile_length)
			row_array.append(t)

			t.get_node("ColorRect/u").rce = Vector3i(i, j, 0)
			t.get_node("ColorRect/u").edge_rc = Vector2i(i * 2, j)
			edges_1.append(t.get_node("ColorRect/u"))
			t.get_node("ColorRect/u").add_to_group("good_edges")
			t.get_node("ColorRect/r").rce = Vector3i(i, j, 1)
			t.get_node("ColorRect/d").rce = Vector3i(i, j, 2)
			t.get_node("ColorRect/l").rce = Vector3i(i, j, 3)
			t.get_node("ColorRect/l").edge_rc = Vector2i((i * 2) + 1, j)
			edges_2.append(t.get_node("ColorRect/l"))
			t.get_node("ColorRect/l").add_to_group("good_edges")
			if (t.rc[1] < columns - 1):
				t.get_node("ColorRect/r").set_visible(false)
			else:
				t.get_node("ColorRect/r").edge_rc = Vector2i((i * 2) + 1, j + 1)
				edges_2.append(t.get_node("ColorRect/r"))
				t.get_node("ColorRect/r").add_to_group("good_edges")

			if (t.rc[0] < rows - 1):
				t.get_node("ColorRect/d").set_visible(false)
			else:
				t.get_node("ColorRect/d").edge_rc = Vector2i((i * 2) + 2, j)
				final_edges.append(t.get_node("ColorRect/d"))
				t.get_node("ColorRect/d").add_to_group("good_edges")











		tile_array.append(row_array)
		edge_array.append(edges_1)
		edge_array.append(edges_2)

	edge_array.append(final_edges)



func _update_tiles(more_or_less) -> void :
	update_tiles.emit(more_or_less)

func get_grid_size() -> Vector2i:
	return Vector2(columns, rows)

func _draw_freely(yes_or_no: bool) -> void :
	get_tree().call_group("custom_tiles", "drawing", yes_or_no)

func _draw_edge_freely(yes_or_no: bool) -> void :
	get_tree().call_group("edge", "drawing", yes_or_no)

func _switch_edge(rce, on) -> void :






	if ( !mine_mode):
		var t_or_f
		var on_or_off
		if on:
			t_or_f = false
			on_or_off = edge_off_color
		else:
			t_or_f = true
			on_or_off = edge_on_color

		if (rce[2] == 0):
			if (rce[0] != 0):
				tile_array[rce[0] - 1][rce[1]].get_node("ColorRect/d").on = t_or_f
				tile_array[rce[0] - 1][rce[1]].get_node("ColorRect/d").color = on_or_off

			tile_array[rce[0]][rce[1]].get_node("ColorRect/u").on = t_or_f
			tile_array[rce[0]][rce[1]].get_node("ColorRect/u").color = on_or_off
		elif (rce[2] == 1):
			if (rce[1] != columns - 1):
				tile_array[rce[0]][rce[1] + 1].get_node("ColorRect/l").on = t_or_f
				tile_array[rce[0]][rce[1] + 1].get_node("ColorRect/l").color = on_or_off

			tile_array[rce[0]][rce[1]].get_node("ColorRect/r").on = t_or_f
			tile_array[rce[0]][rce[1]].get_node("ColorRect/r").color = on_or_off
		elif (rce[2] == 2):
			if (rce[0] != rows - 1):
				tile_array[rce[0] + 1][rce[1]].get_node("ColorRect/u").on = t_or_f
				tile_array[rce[0] + 1][rce[1]].get_node("ColorRect/u").color = on_or_off

			tile_array[rce[0]][rce[1]].get_node("ColorRect/d").on = t_or_f
			tile_array[rce[0]][rce[1]].get_node("ColorRect/d").color = on_or_off
		elif (rce[2] == 3):
			if (rce[1] != 0):
				tile_array[rce[0]][rce[1] - 1].get_node("ColorRect/r").on = t_or_f
				tile_array[rce[0]][rce[1] - 1].get_node("ColorRect/r").color = on_or_off

			tile_array[rce[0]][rce[1]].get_node("ColorRect/l").on = t_or_f
			tile_array[rce[0]][rce[1]].get_node("ColorRect/l").color = on_or_off
		else:
			pass















func set_mirror_mode(mode_code) -> void :



	if mode_code == 0:
		if (mirror_mode == 0):
			mirror_mode = 1
		elif (mirror_mode == 3):
			mirror_mode = 2
		elif (mirror_mode == 2):
			mirror_mode = 3
		else:
			mirror_mode = 0
	if mode_code == 1:
		if (mirror_mode == 0):
			mirror_mode = 2
		elif (mirror_mode == 3):
			mirror_mode = 1
		elif (mirror_mode == 1):
			mirror_mode = 3
		else:
			mirror_mode = 0

	if (mirror_mode != 0): get_tree().call_group("custom_tiles", "set_mirror", true)
	else: get_tree().call_group("custom_tiles", "set_mirror", false)

func _mirror_tile(tile_coords: Vector2i) -> void :
	if ( !mine_mode):
		if (mirror_mode == 1):
			if (tile_coords[0] != ((rows - 1) - tile_coords[0])):
				_switch_tile(Vector2i((rows - 1) - tile_coords[0], tile_coords[1]))

		if (mirror_mode == 2):
			if (tile_coords[1] != (columns - 1) - tile_coords[1]):
				_switch_tile(Vector2i(tile_coords[0], (columns - 1) - tile_coords[1]))

		if (mirror_mode == 3):
			if (tile_coords[0] != ((rows - 1) - tile_coords[0])):
				_switch_tile(Vector2i((rows - 1) - tile_coords[0], tile_coords[1]))

			if (tile_coords[1] != (columns - 1) - tile_coords[1]):
				_switch_tile(Vector2i(tile_coords[0], (columns - 1) - tile_coords[1]))

			if (tile_coords[0] != (rows - 1) - tile_coords[0] && tile_coords[1] != (columns - 1) - tile_coords[1]):
				_switch_tile(Vector2i((rows - 1) - tile_coords[0], (columns - 1) - tile_coords[1]))


func _mirror_edge(edge_coords: Vector2i) -> void :
	var edge_rows = (rows * 2) + 1
	var edge_columns = columns
	if ((edge_coords[0] %2) == 1):
		edge_columns += 1


	if (mirror_mode == 1):
		if (edge_coords[0] != ((edge_rows - 1) - edge_coords[0])):
			_switch_edge(edge_array[(edge_rows - 1) - edge_coords[0]][edge_coords[1]].rce, edge_array[(edge_rows - 1) - edge_coords[0]][edge_coords[1]].on)


	if (mirror_mode == 2):
		if (edge_coords[1] != (edge_columns - 1) - edge_coords[1]):
			_switch_edge(edge_array[edge_coords[0]][(edge_columns - 1) - edge_coords[1]].rce, edge_array[edge_coords[0]][(edge_columns - 1) - edge_coords[1]].on)


	if (mirror_mode == 3):
		if (edge_coords[0] != ((edge_rows - 1) - edge_coords[0])):
			_switch_edge(edge_array[(edge_rows - 1) - edge_coords[0]][edge_coords[1]].rce, edge_array[(edge_rows - 1) - edge_coords[0]][edge_coords[1]].on)

		if (edge_coords[1] != (edge_columns - 1) - edge_coords[1]):
			_switch_edge(edge_array[edge_coords[0]][(edge_columns - 1) - edge_coords[1]].rce, edge_array[edge_coords[0]][(edge_columns - 1) - edge_coords[1]].on)

		if (edge_coords[0] != (edge_rows - 1) - edge_coords[0] && edge_coords[1] != (edge_columns - 1) - edge_coords[1]):
			_switch_edge(edge_array[(edge_rows - 1) - edge_coords[0]][(edge_columns - 1) - edge_coords[1]].rce, edge_array[(edge_rows - 1) - edge_coords[0]][(edge_columns - 1) - edge_coords[1]].on)


func reset_tiles() -> void :
	var t
	nines = 0
	tens = 0
	elevens = 0

	for i in tile_array.size():
		for j in tile_array[i].size():
			t = tile_array[i][j]
			if ( !mine_mode):
				t.on = true
				if (t.mine == 0):
					t.get_node("ColorRect").color = tile_on_color
			else:
				if (t.mine != 0):
					t.mine = 0
					t.nine_mine = false
					t.get_node("Icon").play("0")
					t.get_node("ColorRect").color = tile_on_color


func reset_edges() -> void :
	var t

	for i in tile_array.size():
		for j in tile_array[i].size():
			t = tile_array[i][j]
			t.get_node("ColorRect/u").on = false
			t.get_node("ColorRect/u").color = edge_off_color
			t.get_node("ColorRect/r").on = false
			t.get_node("ColorRect/r").color = edge_off_color
			t.get_node("ColorRect/d").on = false
			t.get_node("ColorRect/d").color = edge_off_color
			t.get_node("ColorRect/l").on = false
			t.get_node("ColorRect/l").color = edge_off_color


func hide_tiles(true_or_false) -> void :
	get_tree().call_group("custom_tiles", "turn_off", true_or_false)

func hide_edges(true_or_false) -> void :
	get_tree().call_group("good_edges", "turn_off", true_or_false)

func reverse_tiles() -> void :
	for i in tile_array.size():
		for j in tile_array[i].size():
			_switch_tile(Vector2i(i, j))


func reverse_edges() -> void :
	for i in tile_array.size():
		for j in tile_array[i].size():
			if (tile_array[i][j].get_node("ColorRect/u").is_in_group("good_edges")):
				_switch_edge(Vector3i(i, j, 0), tile_array[i][j].get_node("ColorRect/u").on)
			if (tile_array[i][j].get_node("ColorRect/r").is_in_group("good_edges")):
				_switch_edge(Vector3i(i, j, 1), tile_array[i][j].get_node("ColorRect/r").on)
			if (tile_array[i][j].get_node("ColorRect/d").is_in_group("good_edges")):
				_switch_edge(Vector3i(i, j, 2), tile_array[i][j].get_node("ColorRect/d").on)
			if (tile_array[i][j].get_node("ColorRect/l").is_in_group("good_edges")):
				_switch_edge(Vector3i(i, j, 3), tile_array[i][j].get_node("ColorRect/l").on)
	get_tree().call_group("edge", "switch")

func reset_board(length, width) -> void :
	get_tree().call_group("custom_tiles", "queue_free")
	columns = length
	rows = width
	tile_array.clear()
	edge_array.clear()
	build_board()
	nines = 0
	tens = 0
	elevens = 0

func get_edge_values(row, col) -> Array:
	var zero = tile_array[row][col].get_node("ColorRect/u").on
	var one = tile_array[row][col].get_node("ColorRect/r").on
	var two = tile_array[row][col].get_node("ColorRect/d").on
	var three = tile_array[row][col].get_node("ColorRect/l").on

	return [zero, one, two, three]

func import_edge_switch(row, col, new_edge_array) -> void :
	if (new_edge_array[0] == true):
		tile_array[row][col].get_node("ColorRect/u").on = true
		tile_array[row][col].get_node("ColorRect/u").color = edge_on_color
	if (new_edge_array[1] == true):
		tile_array[row][col].get_node("ColorRect/r").on = true
		tile_array[row][col].get_node("ColorRect/r").color = edge_on_color
	if (new_edge_array[2] == true):
		tile_array[row][col].get_node("ColorRect/d").on = true
		tile_array[row][col].get_node("ColorRect/d").color = edge_on_color
	if (new_edge_array[3] == true):
		tile_array[row][col].get_node("ColorRect/l").on = true
		tile_array[row][col].get_node("ColorRect/l").color = edge_on_color

func import_mine(row, col, mine_value):
	if (mine_value == 0):
		return
	elif (mine_value < 9):
		tile_array[row][col].mine = mine_value
		if ( !tile_array[row][col].nine_mine): tile_array[row][col].get_node("ColorRect").color = mine_color
		tile_array[row][col].get_node("Icon").play("mine" + var_to_str(mine_value))
	else:
		tile_array[row][col].mine = mine_value
		tile_array[row][col].get_node("ColorRect").color = boss_color
		tile_array[row][col].get_node("Icon").play(var_to_str(mine_value))
		if (mine_value == 9):
			for i in range(row - 1, row + 2):
				for j in range(col - 1, col + 2):
					if ( !(i == row && j == col)):
						tile_array[i][j].nine_mine = true
						tile_array[i][j].get_node("ColorRect").color = boss_color
			nines += 1
		elif (mine_value == 10):
			tens += 1
		elif (mine_value == 11):
			elevens += 1


func _switch_tile(rc) -> void :
	var t = tile_array[rc[0]][rc[1]]

	if ( !mine_mode):
		if (t.mine == 0):
			if (t.on):
				t.on = false
				_update_tiles(-1)
				t.get_node("ColorRect").color = tile_off_color
			else:
				t.on = true
				_update_tiles(1)
				t.get_node("ColorRect").color = tile_on_color

	else:
		if (t.on):
			if (mine_value != 0):
				if (mine_value < 9 && !t.nine_mine):
					t.get_node("ColorRect").color = mine_color
					t.get_node("Icon").play("mine" + var_to_str(mine_value))
					t.mine = mine_value
				else:
					if (mine_value == 9 && nines < 9):
						var skip = false
						if (rc[0] > 0 && rc[1] > 0 && rc[0] < rows - 1 && rc[1] < columns - 1):
							for i in range(rc[0] - 1, rc[0] + 2):
								for j in range(rc[1] - 1, rc[1] + 2):
									if ( !tile_array[i][j].on || tile_array[i][j].mine != 0):
										skip = true
										break;
							if ( !skip):
								for i in range(rc[0] - 1, rc[0] + 2):
									for j in range(rc[1] - 1, rc[1] + 2):
										if (i == rc[0] && j == rc[1]):
											t.get_node("ColorRect").color = boss_color
											t.get_node("Icon").play(var_to_str(mine_value))
											t.mine = mine_value
											nines += 1
										else:
											tile_array[i][j].get_node("ColorRect").color = boss_color
											tile_array[i][j].get_node("Icon").play("mine" + var_to_str(1))
											tile_array[i][j].mine = 1
											tile_array[i][j].nine_mine = true
					elif (mine_value == 10 && tens < 10):
						t.get_node("ColorRect").color = boss_color
						t.get_node("Icon").play(var_to_str(mine_value))
						t.mine = mine_value
						tens += 1
					elif (mine_value == 11 && elevens < 11):
						t.get_node("ColorRect").color = boss_color
						t.get_node("Icon").play(var_to_str(mine_value))
						t.mine = mine_value
						elevens += 1
			else:
				if (t.mine >= 9):
					t.get_node("ColorRect").color = tile_on_color
					t.get_node("Icon").play("0")
					if (t.mine == 9):
						for i in range(rc[0] - 1, rc[0] + 2):
							for j in range(rc[1] - 1, rc[1] + 2):
								if ( !(i == rc[0] && j == rc[1])):
									tile_array[i][j].get_node("ColorRect").color = mine_color
									tile_array[i][j].nine_mine = false
						nines -= 1
					if (t.mine == 10):
						tens -= 1
					if (t.mine == 11):
						elevens -= 1
					t.mine = 0
				elif ( !t.nine_mine):
					t.get_node("ColorRect").color = tile_on_color
					t.get_node("Icon").play("0")
					t.mine = 0


func pixel_update(pixel) -> void :
	png_map = Image.load_from_file("user://temp_img.png")
	pixel_color = Color(Main.get_red(pixel.mine), Main.get_green(get_edge_array(pixel)), Main.get_blue(pixel.on), 1)
	png_map.set_pixel(pixel.rc[0], pixel.rc[1], pixel_color)
	png_map.save_png("user://temp_img.png")
	update_preview.emit()

func get_edge_array(pixel) -> Array:
	return [pixel.get_node("ColorRect/u").on, 
	pixel.get_node("ColorRect/r").on, 
	pixel.get_node("ColorRect/d").on, 
	pixel.get_node("ColorRect/l").on, ]
