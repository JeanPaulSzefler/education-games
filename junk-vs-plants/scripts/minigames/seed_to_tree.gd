extends MiniGame

# Od nasionka do drzewa (dodatek): gra w stylu 2048 na planszy 4x4.
# Przesuniecie (palcem albo strzalkami) przesuwa wszystkie kafelki; dwa takie same
# lacza sie w wyzszy etap: nasionko, kielek, sadzonka, kwiat, krzak, drzewo, zlote drzewo.
# Wynik dla nagrod = najwyzszy osiagniety etap (1-7), dodatkowo pokazujemy punkty.
# Opcjonalne grafiki: assets/sprites/minigames/seed_to_tree/stage1.png ... stage7.png

const N := 4
const TILE := 130.0
const GAP := 10.0
const BOARD_ORIGIN := Vector2(420, 118)
const MAX_LEVEL := 7
const SLIDE_TIME := 0.12
const SWIPE_MIN := 50.0
const ART_DIR := "res://assets/sprites/minigames/seed_to_tree/"
const TILE_COLORS := [
	Color(0.88, 0.8, 0.62), Color(0.78, 0.9, 0.6), Color(0.62, 0.87, 0.58), Color(1.0, 0.85, 0.9),
	Color(0.5, 0.8, 0.5), Color(0.4, 0.7, 0.42), Color(1.0, 0.88, 0.35),
]

var grid: Array = []
var nodes := {}
var score := 0
var best := 1
var busy := false
var over := false
var swiping := false
var swipe_start := Vector2.ZERO

func _ready() -> void:
	setup_screen(Color(0.62, 0.82, 0.5))
	var board_size := N * (TILE + GAP) + GAP
	add_child(make_box(Color(0.45, 0.32, 0.2), BOARD_ORIGIN - Vector2(GAP, GAP), Vector2(board_size, board_size), 18))
	for y in range(N):
		var row := []
		for x in range(N):
			row.append(0)
			add_child(make_box(Color(0.6, 0.47, 0.32), _cell_pos(Vector2i(x, y)), Vector2(TILE, TILE), 16))
		grid.append(row)
	_build_legend()
	var hint := make_label(Lang.t("seed_to_tree_hint"), 24, Vector2(1010, 130))
	UiIcons.wrap_label(hint, Vector2(250, 300))
	add_child(hint)
	var s1 := _spawn()
	var s2 := _spawn()
	_sync([s1, s2])
	_update_info()

func _build_legend() -> void:
	add_child(make_label(Lang.t("seed_to_tree_stages"), 26, Vector2(20, 100), Vector2(300, 36)))
	for level in range(1, MAX_LEVEL + 1):
		var y := 140.0 + (level - 1) * 72.0
		var art := _stage_art(level)
		art.scale = Vector2(0.5, 0.5)
		art.position = Vector2(14, y - 4)
		add_child(art)
		add_child(make_label("%d. %s" % [level, Lang.t("seed_to_tree_l%d" % level)], 24, Vector2(90, y + 14), Vector2(310, 36)))

func _cell_pos(cell: Vector2i) -> Vector2:
	return BOARD_ORIGIN + Vector2(cell.x, cell.y) * (TILE + GAP)

func _update_info() -> void:
	set_info(Lang.f("seed_to_tree_info", [score, Lang.t("seed_to_tree_l%d" % best)]))

# --- Kafelki ---

func _stage_art(level: int) -> Control:
	var tex := MiniGame.texture_or_null(ART_DIR + "stage%d.png" % level, Vector2(TILE, TILE))
	if tex != null:
		return tex
	var c := Control.new()
	c.size = Vector2(TILE, TILE)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(_draw_stage.bind(c, level))
	return c

func _make_tile(level: int, cell: Vector2i) -> Control:
	var tile := make_box(TILE_COLORS[level - 1], _cell_pos(cell), Vector2(TILE, TILE), 16)
	tile.pivot_offset = Vector2(TILE, TILE) / 2.0
	tile.add_child(_stage_art(level))
	tile.add_child(make_label(str(level), 26, Vector2(10, 2)))
	return tile

static func _ellipse(center: Vector2, rx: float, ry: float, rot: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(14):
		var a := TAU * i / 14.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	return pts

func _draw_stage(c: Control, level: int) -> void:
	var m := c.size / 2.0 + Vector2(0, 6)
	var leaf := Color(0.25, 0.65, 0.25)
	var stem := Color(0.2, 0.5, 0.2)
	match level:
		1:
			c.draw_colored_polygon(_ellipse(m + Vector2(0, 14), 17, 24, 0.5), Color(0.45, 0.3, 0.15))
			c.draw_colored_polygon(_ellipse(m + Vector2(-4, 8), 5, 9, 0.5), Color(0.7, 0.55, 0.35))
		2:
			c.draw_line(m + Vector2(0, 36), m + Vector2(0, -2), stem, 6)
			c.draw_colored_polygon(_ellipse(m + Vector2(-15, -6), 16, 8, -0.5), leaf)
			c.draw_colored_polygon(_ellipse(m + Vector2(15, -10), 16, 8, 0.5), leaf)
		3:
			c.draw_line(m + Vector2(0, 40), m + Vector2(0, -26), stem, 7)
			c.draw_colored_polygon(_ellipse(m + Vector2(-16, 12), 17, 8, -0.5), leaf)
			c.draw_colored_polygon(_ellipse(m + Vector2(16, 4), 17, 8, 0.5), leaf)
			c.draw_colored_polygon(_ellipse(m + Vector2(-14, -12), 15, 7, -0.5), leaf)
			c.draw_colored_polygon(_ellipse(m + Vector2(14, -20), 15, 7, 0.5), leaf)
		4:
			c.draw_line(m + Vector2(0, 42), m + Vector2(0, -4), stem, 7)
			c.draw_colored_polygon(_ellipse(m + Vector2(-16, 24), 15, 7, -0.5), leaf)
			for i in range(6):
				c.draw_circle(m + Vector2(0, -16) + Vector2.from_angle(TAU * i / 6.0) * 17, 13, Color(1.0, 0.45, 0.7))
			c.draw_circle(m + Vector2(0, -16), 11, Color(1.0, 0.85, 0.2))
		5:
			c.draw_circle(m + Vector2(-26, 18), 24, Color(0.2, 0.55, 0.22))
			c.draw_circle(m + Vector2(26, 18), 24, Color(0.2, 0.55, 0.22))
			c.draw_circle(m + Vector2(0, 8), 30, Color(0.25, 0.62, 0.25))
			c.draw_circle(m + Vector2(-8, -14), 22, Color(0.3, 0.68, 0.3))
			c.draw_circle(m + Vector2(14, -10), 20, Color(0.3, 0.68, 0.3))
			for p in [Vector2(-20, 6), Vector2(10, 14), Vector2(0, -10), Vector2(24, 2)]:
				c.draw_circle(m + p, 5, Color(0.9, 0.2, 0.25))
		6, 7:
			var gold := level == 7
			var trunk := Color(0.6, 0.45, 0.2) if gold else Color(0.45, 0.3, 0.15)
			c.draw_colored_polygon(PackedVector2Array([m + Vector2(-9, 46), m + Vector2(9, 46), m + Vector2(6, 0), m + Vector2(-6, 0)]), trunk)
			var dark := Color(0.95, 0.7, 0.1) if gold else Color(0.15, 0.5, 0.2)
			var light := Color(1.0, 0.88, 0.3) if gold else Color(0.25, 0.65, 0.28)
			c.draw_circle(m + Vector2(-26, -4), 24, dark)
			c.draw_circle(m + Vector2(26, -4), 24, dark)
			c.draw_circle(m + Vector2(0, -22), 32, light)
			c.draw_circle(m + Vector2(0, 0), 26, light)
			if gold:
				for p in [Vector2(-30, -34), Vector2(34, -26), Vector2(0, -52)]:
					c.draw_line(m + p - Vector2(7, 0), m + p + Vector2(7, 0), Color(1, 1, 1), 3)
					c.draw_line(m + p - Vector2(0, 7), m + p + Vector2(0, 7), Color(1, 1, 1), 3)

# Przebudowuje kafelki wedlug siatki; komorki z listy pop_cells "wyskakuja".
func _sync(pop_cells: Array) -> void:
	for node in nodes.values():
		node.queue_free()
	nodes.clear()
	for y in range(N):
		for x in range(N):
			var level: int = grid[y][x]
			if level == 0:
				continue
			var cell := Vector2i(x, y)
			var tile := _make_tile(level, cell)
			add_child(tile)
			nodes[cell] = tile
			if pop_cells.has(cell):
				tile.scale = Vector2(0.4, 0.4)
				var tw := create_tween()
				tw.tween_property(tile, "scale", Vector2(1.12, 1.12), 0.09)
				tw.tween_property(tile, "scale", Vector2.ONE, 0.07)

func _spawn() -> Vector2i:
	var empty: Array[Vector2i] = []
	for y in range(N):
		for x in range(N):
			if grid[y][x] == 0:
				empty.append(Vector2i(x, y))
	if empty.is_empty():
		return Vector2i(-1, -1)
	var cell: Vector2i = empty[randi() % empty.size()]
	grid[cell.y][cell.x] = 2 if randf() < 0.12 else 1
	return cell

# --- Ruch ---

func _line_cell(dir: Vector2i, line: int, k: int) -> Vector2i:
	if dir.x != 0:
		return Vector2i(N - 1 - k if dir.x > 0 else k, line)
	return Vector2i(line, N - 1 - k if dir.y > 0 else k)

func _move(dir: Vector2i) -> void:
	if busy or over:
		return
	var new_grid: Array = []
	for y in range(N):
		new_grid.append([0, 0, 0, 0])
	var moves: Array = []
	var merged: Array = []
	var gained := 0
	var changed := false
	for line in range(N):
		var t := 0
		var merged_flags := [false, false, false, false]
		for k in range(N):
			var from := _line_cell(dir, line, k)
			var v: int = grid[from.y][from.x]
			if v == 0:
				continue
			var to: Vector2i
			if t > 0:
				var prev := _line_cell(dir, line, t - 1)
				if new_grid[prev.y][prev.x] == v and not merged_flags[t - 1]:
					new_grid[prev.y][prev.x] = v + 1
					merged_flags[t - 1] = true
					merged.append(prev)
					gained += 1 << (v + 1)
					moves.append([from, prev])
					changed = true
					continue
			to = _line_cell(dir, line, t)
			new_grid[to.y][to.x] = v
			moves.append([from, to])
			if to != from:
				changed = true
			t += 1
	if not changed:
		return
	busy = true
	var tw := create_tween().set_parallel(true)
	for m in moves:
		var node: Control = nodes.get(m[0])
		if node != null:
			tw.tween_property(node, "position", _cell_pos(m[1]), SLIDE_TIME)
	tw.finished.connect(_after_slide.bind(new_grid, merged, gained))

func _after_slide(new_grid: Array, merged: Array, gained: int) -> void:
	grid = new_grid
	score += gained
	for y in range(N):
		for x in range(N):
			best = maxi(best, grid[y][x])
	var spawned := _spawn()
	var pops := merged.duplicate()
	pops.append(spawned)
	_sync(pops)
	_update_info()
	busy = false
	if best >= MAX_LEVEL:
		_end(Lang.f("seed_to_tree_win", [score]))
	elif not _can_move():
		_end(Lang.f("seed_to_tree_result", [Lang.t("seed_to_tree_l%d" % best), score]))

func _can_move() -> bool:
	for y in range(N):
		for x in range(N):
			var v: int = grid[y][x]
			if v == 0:
				return true
			if x + 1 < N and grid[y][x + 1] == v:
				return true
			if y + 1 < N and grid[y + 1][x] == v:
				return true
	return false

func _end(text: String) -> void:
	over = true
	get_tree().create_timer(0.8).timeout.connect(func(): finish_score(best, text))

# --- Sterowanie ---

func _input(event: InputEvent) -> void:
	if (event is InputEventMouseButton or event is InputEventMouseMotion) and not is_game_pointer(event):
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_LEFT, KEY_A:
				_move(Vector2i(-1, 0))
			KEY_RIGHT, KEY_D:
				_move(Vector2i(1, 0))
			KEY_UP, KEY_W:
				_move(Vector2i(0, -1))
			KEY_DOWN, KEY_S:
				_move(Vector2i(0, 1))
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		swiping = event.pressed
		swipe_start = event.position
	elif event is InputEventMouseMotion and swiping:
		var d: Vector2 = event.position - swipe_start
		if d.length() >= SWIPE_MIN:
			swiping = false
			if absf(d.x) > absf(d.y):
				_move(Vector2i(1 if d.x > 0 else -1, 0))
			else:
				_move(Vector2i(0, 1 if d.y > 0 else -1))
