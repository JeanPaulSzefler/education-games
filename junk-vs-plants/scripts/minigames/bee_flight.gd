extends MiniGame

# Lot pszczolki (dodatek): pszczolka leci sama w prawo. Dotkniecie (albo spacja)
# machniecie skrzydelkami w gore, inaczej opada. Trzeba przelatywac w przerwach
# miedzy galeziami i pajeczynami oraz zbierac nektar. Nektar to +2, kazda
# miniona przeszkoda +1. Z czasem leci szybciej. Uderzenie = koniec gry.
#
# Opcjonalne grafiki (res://assets/sprites/minigames/bee_flight/):
#   bee.png (pszczolka), nectar.png (kropla nektaru), branch.png, web.png

const ART_DIR := "res://assets/sprites/minigames/bee_flight/"
const BEE_X := 300.0
const BEE_SIZE := 64.0
const BEE_R := 20.0
const GROUND_Y := 650.0
const GRAVITY := 1500.0
const FLAP_SPEED := -470.0
const MAX_FALL := 720.0
const START_SPEED := 190.0
const MAX_SPEED := 400.0
const SPEED_PER_SECOND := 4.0
const OBSTACLE_W := 96.0
const SPACING := 430.0
const FIRST_X := 1150.0
const NECTAR_POINTS := 2
const PASS_POINTS := 1

var canvas: Control
var bee: Control
var tap_label: Label
var tex_cache := {}
var bee_y := 360.0
var vel := 0.0
var started := false
var elapsed := 0.0
var score := 0
var obstacles: Array = []
var nectars: Array = []
var scroll := 0.0

func _ready() -> void:
	setup_screen(Color(0.6, 0.84, 0.98))
	canvas = Control.new()
	canvas.size = SCREEN_SIZE
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(canvas)
	move_child(canvas, 1)
	canvas.draw.connect(_draw_world)
	bee = MiniGame.texture_or_null(ART_DIR + "bee.png", Vector2(BEE_SIZE + 8, BEE_SIZE + 8))
	if bee == null:
		bee = UiIcons.bee(BEE_SIZE)
	bee.size = Vector2(BEE_SIZE, BEE_SIZE) if bee.size == Vector2.ZERO else bee.size
	bee.pivot_offset = bee.size / 2.0
	_ignore_mouse(bee)
	add_child(bee)
	tap_label = make_label(Lang.t("bee_flight_tap"), 36, Vector2(0, 130), Vector2(VIEWPORT_WIDTH, 60))
	tap_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(tap_label)
	_spawn_obstacle(FIRST_X)
	_update_info()
	_place_bee()

func _ignore_mouse(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_ignore_mouse(child)

func _tex(file: String) -> Texture2D:
	if not tex_cache.has(file):
		var path := ART_DIR + file
		tex_cache[file] = load(path) if ResourceLoader.exists(path) else null
	return tex_cache[file]

func _input(event: InputEvent) -> void:
	if (event is InputEventMouseButton or event is InputEventMouseMotion) and not is_game_pointer(event):
		return
	if finished:
		return
	var flap := false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		flap = true
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		flap = true
	if flap:
		if not started:
			started = true
			tap_label.visible = false
		vel = FLAP_SPEED

func _spawn_obstacle(x: float) -> void:
	var prev_gap := 360.0
	if not obstacles.is_empty():
		prev_gap = obstacles[obstacles.size() - 1]["gap_y"]
	# Wspolne zmiany wysokosci przerwy sa ograniczone, zeby zawsze dalo sie przelecie.
	var max_delta := 150.0 + minf(elapsed * 4.0, 90.0)
	var gap_y := clampf(prev_gap + randf_range(-max_delta, max_delta), 220.0, 480.0)
	var gap := maxf(210.0, 290.0 - elapsed * 1.5)
	obstacles.append({"x": x, "gap_y": gap_y, "gap": gap, "kind": randi() % 2, "passed": false})
	if obstacles.size() > 1 and randf() < 0.8:
		var prev_x: float = obstacles[obstacles.size() - 2]["x"]
		nectars.append({"x": (prev_x + x) / 2.0, "y": (prev_gap + gap_y) / 2.0})

func _process(delta: float) -> void:
	if finished:
		return
	if not started:
		bee_y = 360.0 + sin(Time.get_ticks_msec() / 250.0) * 12.0
		_place_bee()
		canvas.queue_redraw()
		return
	elapsed += delta
	var speed := minf(START_SPEED + elapsed * SPEED_PER_SECOND, MAX_SPEED)
	vel = minf(vel + GRAVITY * delta, MAX_FALL)
	bee_y += vel * delta
	var move := speed * delta
	scroll += move
	for o in obstacles:
		o["x"] = float(o["x"]) - move
	for n in nectars:
		n["x"] = float(n["x"]) - move
	# Nowe przeszkody z prawej, stare znikaja z lewej.
	var last_x: float = obstacles[obstacles.size() - 1]["x"]
	if last_x < VIEWPORT_WIDTH + 100.0 - SPACING + 100.0:
		_spawn_obstacle(last_x + SPACING)
	while not obstacles.is_empty() and float(obstacles[0]["x"]) < -OBSTACLE_W - 20.0:
		obstacles.pop_front()
	while not nectars.is_empty() and float(nectars[0]["x"]) < -40.0:
		nectars.pop_front()
	_check_collisions()
	_place_bee()
	canvas.queue_redraw()

func _check_collisions() -> void:
	if bee_y - BEE_R < 0.0 or bee_y + BEE_R > GROUND_Y:
		_game_over()
		return
	var center := Vector2(BEE_X, bee_y)
	for o in obstacles:
		var x: float = o["x"]
		var gy: float = o["gap_y"]
		var half: float = float(o["gap"]) / 2.0
		if _circle_hits_rect(center, BEE_R - 3.0, Rect2(x, 0.0, OBSTACLE_W, gy - half)) \
				or _circle_hits_rect(center, BEE_R - 3.0, Rect2(x, gy + half, OBSTACLE_W, GROUND_Y - gy - half)):
			_game_over()
			return
		if not o["passed"] and x + OBSTACLE_W < BEE_X - BEE_R:
			o["passed"] = true
			score += PASS_POINTS
			_update_info()
	for n in nectars.duplicate():
		if center.distance_to(Vector2(n["x"], n["y"])) < BEE_R + 20.0:
			nectars.erase(n)
			score += NECTAR_POINTS
			_update_info()

func _circle_hits_rect(c: Vector2, r: float, rect: Rect2) -> bool:
	var nearest := Vector2(clampf(c.x, rect.position.x, rect.end.x), clampf(c.y, rect.position.y, rect.end.y))
	return c.distance_to(nearest) < r

func _place_bee() -> void:
	bee.position = Vector2(BEE_X, bee_y) - bee.size / 2.0
	bee.rotation = clampf(vel / 1200.0, -0.45, 0.6)

func _update_info() -> void:
	set_info(Lang.f("bee_flight_info", [score]))

func _game_over() -> void:
	if finished:
		return
	finish_score(score, Lang.f("bee_flight_result", [score]))

# --- Rysowanie ---

func _draw_world() -> void:
	# Chmurki w tle (wolno sie przesuwaja).
	for i in range(4):
		var cx := fposmod(200.0 + i * 360.0 - scroll * 0.25, 1500.0) - 110.0
		canvas.draw_circle(Vector2(cx, 120 + (i % 2) * 70), 38, Color(1, 1, 1, 0.75))
		canvas.draw_circle(Vector2(cx + 40, 130 + (i % 2) * 70), 30, Color(1, 1, 1, 0.75))
		canvas.draw_circle(Vector2(cx - 40, 132 + (i % 2) * 70), 28, Color(1, 1, 1, 0.75))
	# Ziemia.
	canvas.draw_rect(Rect2(0, GROUND_Y, VIEWPORT_WIDTH, VIEWPORT_HEIGHT - GROUND_Y), Color(0.3, 0.62, 0.25))
	canvas.draw_rect(Rect2(0, GROUND_Y, VIEWPORT_WIDTH, 10), Color(0.22, 0.5, 0.18))
	for o in obstacles:
		_draw_obstacle(o)
	var nectar_tex := _tex("nectar.png")
	for n in nectars:
		var p := Vector2(n["x"], n["y"])
		if nectar_tex != null:
			canvas.draw_texture_rect(nectar_tex, Rect2(p - Vector2(22, 22), Vector2(44, 44)), false)
		else:
			canvas.draw_circle(p, 24, Color(1, 0.85, 0.3, 0.35))
			canvas.draw_circle(p, 15, Color(1, 0.72, 0.1))
			canvas.draw_circle(p + Vector2(-4, -5), 5, Color(1, 0.95, 0.7))

func _draw_obstacle(o: Dictionary) -> void:
	var x: float = o["x"]
	var gy: float = o["gap_y"]
	var half: float = float(o["gap"]) / 2.0
	var top_rect := Rect2(x, 0.0, OBSTACLE_W, gy - half)
	var bottom_rect := Rect2(x, gy + half, OBSTACLE_W, GROUND_Y - gy - half)
	if int(o["kind"]) == 0:
		_draw_branch(top_rect, false)
		_draw_branch(bottom_rect, true)
	else:
		_draw_web(top_rect, false)
		_draw_web(bottom_rect, true)

func _draw_branch(rect: Rect2, from_bottom: bool) -> void:
	var tex := _tex("branch.png")
	if tex != null:
		canvas.draw_texture_rect(tex, rect, false)
		return
	var trunk := Rect2(rect.position + Vector2(20, 0), Vector2(rect.size.x - 40, rect.size.y))
	canvas.draw_rect(trunk, Color(0.45, 0.3, 0.16))
	canvas.draw_rect(Rect2(trunk.position.x + 10, trunk.position.y, 8, trunk.size.y), Color(0.55, 0.38, 0.2))
	var tip_y := rect.position.y if from_bottom else rect.end.y
	var dir := 1.0 if from_bottom else -1.0
	canvas.draw_circle(Vector2(rect.position.x + rect.size.x / 2.0, tip_y + dir * 6.0), 34, Color(0.25, 0.6, 0.2))
	canvas.draw_circle(Vector2(rect.position.x + 22, tip_y + dir * 22.0), 24, Color(0.32, 0.7, 0.25))
	canvas.draw_circle(Vector2(rect.end.x - 22, tip_y + dir * 22.0), 24, Color(0.32, 0.7, 0.25))

func _draw_web(rect: Rect2, from_bottom: bool) -> void:
	var tex := _tex("web.png")
	if tex != null:
		canvas.draw_texture_rect(tex, rect, false)
		return
	canvas.draw_rect(rect, Color(1, 1, 1, 0.28))
	var line_col := Color(1, 1, 1, 0.95)
	var cx := rect.position.x + rect.size.x / 2.0
	canvas.draw_line(Vector2(cx, rect.position.y), Vector2(cx, rect.end.y), line_col, 3.0)
	var step := 36.0
	var y := rect.position.y
	while y < rect.end.y:
		canvas.draw_line(Vector2(rect.position.x, y), Vector2(rect.end.x, y + step * 0.5), line_col, 2.0)
		canvas.draw_line(Vector2(rect.end.x, y), Vector2(rect.position.x, y + step * 0.5), line_col, 2.0)
		y += step
	canvas.draw_rect(rect, Color(1, 1, 1, 0.9), false, 3.0)
	# Pajak na koncu nitki.
	var tip_y := rect.position.y if from_bottom else rect.end.y
	var dir := 1.0 if from_bottom else -1.0
	var spider := Vector2(cx, tip_y + dir * 16.0)
	canvas.draw_circle(spider, 14, Color(0.18, 0.12, 0.2))
	canvas.draw_circle(spider + Vector2(-5, -3), 3, Color(1, 1, 1))
	canvas.draw_circle(spider + Vector2(5, -3), 3, Color(1, 1, 1))
