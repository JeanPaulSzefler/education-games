extends MiniGame

# Rosnace pnacze: waz na siatce. Kieruj palcem (przesuniecie w 4 kierunkach) albo
# strzalkami, zbieraj krople wody (+1 dlugosci), nie wpadaj na kamienie ani na siebie.
# Wynik: dlugosc pnacza (finish_score). Opcjonalne grafiki w
# res://assets/sprites/minigames/vine_snake/: grass, stone, drop, vine_head, vine_body (.png)

const ART := "res://assets/sprites/minigames/vine_snake/"
const COLS := 26
const ROWS := 13
const CELL := 48.0
const ORIGIN := Vector2(16, 84)
const START_LEN := 3
const STONES := 7
const SWIPE_MIN := 28.0
const START_STEP := 0.30
const MIN_STEP := 0.12

var snake: Array = []        # Vector2i, glowa = [0]
var dir := Vector2i(1, 0)
var dir_queue: Array = []
var stones: Array = []
var drop := Vector2i(-1, -1)
var step_time := START_STEP
var step_acc := 0.0
var started := false
var dead := false
var rng := RandomNumberGenerator.new()
var board: Control
var hint: Label
var swipe_from := Vector2.ZERO
var swiping := false
var tex_stone: Texture2D
var tex_drop: Texture2D
var tex_head: Texture2D
var tex_body: Texture2D
var tex_grass: Texture2D

func _ready() -> void:
	rng.randomize()
	setup_screen(Color(0.35, 0.6, 0.3))
	tex_stone = _load_tex("stone")
	tex_drop = _load_tex("drop")
	tex_head = _load_tex("vine_head")
	tex_body = _load_tex("vine_body")
	tex_grass = _load_tex("grass")
	board = Control.new()
	board.size = SCREEN_SIZE
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.draw.connect(_draw_board)
	add_child(board)
	hint = make_label(Lang.t("vine_snake_hint"), 40, Vector2(0, 330), Vector2(VIEWPORT_WIDTH, 60))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", Color.WHITE)
	hint.add_theme_color_override("font_outline_color", Color(0.1, 0.25, 0.1))
	hint.add_theme_constant_override("outline_size", 10)
	add_child(hint)
	var mid := Vector2i(COLS / 2, ROWS / 2)
	for i in START_LEN:
		snake.append(mid - Vector2i(i, 0))
	for i in STONES:
		var c := _random_free_cell()
		# Kamienie nie na torze startowym weza (srodkowy wiersz po prawej stronie glowy).
		while c.y == mid.y and c.x >= mid.x - 4 and c.x <= mid.x + 8:
			c = _random_free_cell()
		stones.append(c)
	drop = _random_free_cell()
	_update_info()

func _load_tex(art_name: String) -> Texture2D:
	var path := ART + art_name + ".png"
	if ResourceLoader.exists(path):
		return load(path)
	return null

func _random_free_cell() -> Vector2i:
	for attempt in 500:
		var c := Vector2i(rng.randi() % COLS, rng.randi() % ROWS)
		if not snake.has(c) and not stones.has(c) and c != drop:
			return c
	return Vector2i(0, 0)

func _update_info() -> void:
	set_info(Lang.f("vine_snake_info", [snake.size()]))

# --- Sterowanie ---

func _input(event: InputEvent) -> void:
	if finished or dead:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_UP: _turn(Vector2i(0, -1))
			KEY_DOWN: _turn(Vector2i(0, 1))
			KEY_LEFT: _turn(Vector2i(-1, 0))
			KEY_RIGHT: _turn(Vector2i(1, 0))
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		swiping = event.pressed
		swipe_from = event.position
	elif event is InputEventMouseMotion and swiping:
		var d: Vector2 = event.position - swipe_from
		if d.length() >= SWIPE_MIN:
			if absf(d.x) > absf(d.y):
				_turn(Vector2i(1 if d.x > 0 else -1, 0))
			else:
				_turn(Vector2i(0, 1 if d.y > 0 else -1))
			swipe_from = event.position

func _turn(d: Vector2i) -> void:
	var last: Vector2i = dir if dir_queue.is_empty() else dir_queue[-1]
	if d == last or d == -last:
		# Pierwszy ruch w kierunku "do tylu" na starcie tez ma dzialac jako start.
		if not started and d != -last:
			started = true
			hint.visible = false
		return
	if dir_queue.size() < 2:
		dir_queue.append(d)
	if not started:
		started = true
		hint.visible = false

# --- Ruch ---

func _process(delta: float) -> void:
	if finished or dead or not started:
		return
	step_acc += delta
	while step_acc >= step_time and not dead:
		step_acc -= step_time
		_step()

func _step() -> void:
	if not dir_queue.is_empty():
		dir = dir_queue.pop_front()
	var head: Vector2i = snake[0] + dir
	var will_eat := head == drop
	# Ogon sie przesunie, wiec pole ostatniego segmentu jest wolne (chyba ze rosnie).
	var body: Array = snake if will_eat else snake.slice(0, snake.size() - 1)
	if head.x < 0 or head.y < 0 or head.x >= COLS or head.y >= ROWS or stones.has(head) or body.has(head):
		_die()
		return
	snake.push_front(head)
	if will_eat:
		drop = _random_free_cell()
		step_time = maxf(MIN_STEP, step_time - 0.008)
		_update_info()
	else:
		snake.pop_back()
	board.queue_redraw()

func _die() -> void:
	dead = true
	board.queue_redraw()
	await get_tree().create_timer(0.7).timeout
	if not is_inside_tree():
		return
	finish_score(snake.size(), Lang.f("vine_snake_result", [snake.size()]))

# --- Rysowanie ---

func _cell_rect(c: Vector2i) -> Rect2:
	return Rect2(ORIGIN + Vector2(c.x, c.y) * CELL, Vector2(CELL, CELL))

func _draw_board() -> void:
	for y in ROWS:
		for x in COLS:
			var r := _cell_rect(Vector2i(x, y))
			if tex_grass != null:
				board.draw_texture_rect(tex_grass, r, false)
			else:
				var col := Color(0.55, 0.8, 0.4) if (x + y) % 2 == 0 else Color(0.5, 0.75, 0.36)
				board.draw_rect(r, col, true)
	board.draw_rect(Rect2(ORIGIN, Vector2(COLS, ROWS) * CELL), Color(0.2, 0.35, 0.15), false, 4.0)
	for s in stones:
		var r := _cell_rect(s)
		if tex_stone != null:
			board.draw_texture_rect(tex_stone, r, false)
		else:
			board.draw_circle(r.get_center() + Vector2(0, 3), CELL * 0.42, Color(0.35, 0.35, 0.38))
			board.draw_circle(r.get_center(), CELL * 0.42, Color(0.6, 0.6, 0.64))
			board.draw_circle(r.get_center() + Vector2(-8, -8), CELL * 0.14, Color(0.78, 0.78, 0.82))
	if drop.x >= 0:
		var r := _cell_rect(drop)
		if tex_drop != null:
			board.draw_texture_rect(tex_drop, r, false)
		else:
			var c := r.get_center() + Vector2(0, 6)
			board.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -24), c + Vector2(-13, -4), c + Vector2(13, -4)]), Color(0.2, 0.6, 0.95))
			board.draw_circle(c, 14.0, Color(0.2, 0.6, 0.95))
			board.draw_circle(c + Vector2(-5, -3), 4.0, Color(0.85, 0.95, 1.0))
	for i in range(snake.size() - 1, -1, -1):
		var r := _cell_rect(snake[i])
		var center := r.get_center()
		if i == 0:
			if tex_head != null:
				board.draw_texture_rect(tex_head, r, false)
			else:
				board.draw_circle(center, CELL * 0.5, Color(0.1, 0.5, 0.15) if not dead else Color(0.6, 0.3, 0.2))
				var side := Vector2(dir.y, dir.x).abs()
				var fwd := Vector2(dir)
				for sgn in [-1.0, 1.0]:
					var e: Vector2 = center + fwd * 8.0 + side * 11.0 * sgn
					board.draw_circle(e, 7.0, Color.WHITE)
					board.draw_circle(e + fwd * 2.0, 3.5, Color.BLACK)
		else:
			if tex_body != null:
				board.draw_texture_rect(tex_body, r, false)
			else:
				var shade := Color(0.2, 0.65, 0.25) if i % 2 == 0 else Color(0.28, 0.72, 0.3)
				board.draw_circle(center, CELL * 0.44, shade)
				if i % 3 == 0:
					board.draw_circle(center + Vector2(6, -6), 6.0, Color(0.55, 0.9, 0.4))
