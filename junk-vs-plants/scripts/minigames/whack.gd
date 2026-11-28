extends MiniGame

# Wyskakujace smieci: 9 dziur w grzadce. Stukaj smieci (+1), nie stukaj pszczolek
# i dzdzownic (-2). 60 sekund, tempo rosnie. Wynik: punkty (finish_score).
# Opcjonalne grafiki: res://assets/sprites/minigames/whack/{bed,trash_can,trash_bottle,
# trash_bag,bee,worm}.png

const ART := "res://assets/sprites/minigames/whack/"
const GAME_TIME := 60.0
const POP_SIZE := Vector2(180, 180)
const POP_PIVOT := Vector2(90, 140)
const HOLE_CENTERS := [
	Vector2(410, 215), Vector2(640, 215), Vector2(870, 215),
	Vector2(410, 405), Vector2(640, 405), Vector2(870, 405),
	Vector2(410, 595), Vector2(640, 595), Vector2(870, 595),
]
const BAD_CHANCE := 0.22
const MAX_UP := 3
# Rodzaje: 0-2 smieci, 3 pszczolka, 4 dzdzownica.
const KIND_ART := ["trash_can", "trash_bottle", "trash_bag", "bee", "worm"]
const KIND_FALLBACK := ["res://assets/sprites/enemies/can.png", "res://assets/sprites/enemies/bottle.png", "res://assets/sprites/enemies/sponge.png", "", ""]
const KIND_COLORS := [Color(0.55, 0.62, 0.7), Color(0.35, 0.7, 0.4), Color(0.6, 0.45, 0.7), Color(1.0, 0.85, 0.15), Color(0.95, 0.6, 0.65)]

var time_left := GAME_TIME
var score := 0
var spawn_timer := 0.6
var holes: Array = []   # {"kind", "t", "life", "pop"}
var board: Control
var rng := RandomNumberGenerator.new()
var ended := false

func _ready() -> void:
	rng.randomize()
	setup_screen(Color(0.5, 0.78, 0.4))
	var bed := texture_or_null(ART + "bed.png", Vector2(1000, 640))
	board = Control.new()
	board.size = SCREEN_SIZE
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.draw.connect(_draw_board.bind(bed != null))
	add_child(board)
	if bed != null:
		bed.position = Vector2(140, 80)
		add_child(bed)
	for i in HOLE_CENTERS.size():
		var pop := Control.new()
		pop.size = POP_SIZE
		pop.position = HOLE_CENTERS[i] - POP_PIVOT
		pop.pivot_offset = POP_PIVOT
		pop.visible = false
		pop.mouse_filter = Control.MOUSE_FILTER_STOP
		pop.gui_input.connect(_on_pop_input.bind(i))
		pop.draw.connect(_draw_pop.bind(i))
		add_child(pop)
		holes.append({"kind": -1, "t": 0.0, "life": 1.0, "pop": pop})
	_update_info()

func _draw_board(has_bed: bool) -> void:
	if not has_bed:
		board.draw_rect(Rect2(150, 90, 980, 620), Color(0.45, 0.3, 0.18), true)
		board.draw_rect(Rect2(150, 90, 980, 620), Color(0.3, 0.2, 0.1), false, 8.0)
	for c in HOLE_CENTERS:
		board.draw_circle(c + Vector2(0, 8), 78.0, Color(0.2, 0.12, 0.06))
		board.draw_circle(c, 74.0, Color(0.28, 0.17, 0.09))

func _update_info() -> void:
	set_info(Lang.f("whack_info", [int(ceil(time_left)), score]))

func _process(delta: float) -> void:
	if finished or ended:
		return
	time_left -= delta
	if time_left <= 0.0:
		time_left = 0.0
		_end_game()
		return
	var prog := 1.0 - time_left / GAME_TIME
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_timer = lerpf(0.85, 0.35, prog)
		_try_spawn(prog)
	for h in holes:
		if h["kind"] < 0:
			continue
		h["t"] += delta
		var pop: Control = h["pop"]
		var life: float = h["life"]
		var t: float = h["t"]
		if t >= life:
			_hide_hole(h)
			continue
		# Wysuwanie i chowanie (0.12 s na kazde).
		var k := minf(minf(t / 0.12, (life - t) / 0.12), 1.0)
		pop.scale = Vector2.ONE * maxf(k, 0.05)
	_update_info()

func _try_spawn(prog: float) -> void:
	var free: Array = []
	var up := 0
	for i in holes.size():
		if holes[i]["kind"] < 0:
			free.append(i)
		else:
			up += 1
	if free.is_empty() or up >= MAX_UP:
		return
	var idx: int = free[rng.randi() % free.size()]
	var kind := rng.randi() % 3
	if rng.randf() < BAD_CHANCE:
		kind = 3 + rng.randi() % 2
	var h: Dictionary = holes[idx]
	h["kind"] = kind
	h["t"] = 0.0
	h["life"] = lerpf(1.5, 0.75, prog)
	var pop: Control = h["pop"]
	for child in pop.get_children():
		pop.remove_child(child)
		child.free()
	var art := texture_or_null(ART + KIND_ART[kind] + ".png", Vector2(150, 150))
	if art == null and KIND_FALLBACK[kind] != "":
		art = texture_or_null(KIND_FALLBACK[kind], Vector2(150, 150))
	if art != null:
		art.position = Vector2(15, 15)
		pop.add_child(art)
	pop.scale = Vector2.ONE * 0.05
	pop.visible = true
	pop.queue_redraw()

func _hide_hole(h: Dictionary) -> void:
	h["kind"] = -1
	var pop: Control = h["pop"]
	pop.visible = false

func _on_pop_input(event: InputEvent, idx: int) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if finished or ended:
		return
	var h: Dictionary = holes[idx]
	var kind: int = h["kind"]
	if kind < 0:
		return
	var pos: Vector2 = HOLE_CENTERS[idx] + Vector2(0, -90)
	if kind < 3:
		score += 1
		_float_text("+1", pos, Color(0.1, 0.55, 0.1))
	else:
		score = maxi(score - 2, 0)
		_float_text("-2", pos, Color(0.8, 0.1, 0.1))
	_hide_hole(h)
	_update_info()

func _float_text(text: String, pos: Vector2, color: Color) -> void:
	var l := make_label(text, 48, pos - Vector2(40, 0), Vector2(80, 60))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", color)
	add_child(l)
	var tw := create_tween()
	tw.tween_property(l, "position:y", pos.y - 70, 0.6)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.6)
	tw.tween_callback(l.queue_free)

func _end_game() -> void:
	ended = true
	for h in holes:
		_hide_hole(h)
	finish_score(score, Lang.f("whack_result", [score]))

# Rysowanie stworka w kontrolce wyskakujacej (gdy brak grafiki).
func _draw_pop(idx: int) -> void:
	var h: Dictionary = holes[idx]
	var kind: int = h["kind"]
	var pop: Control = h["pop"]
	if kind < 0 or pop.get_child_count() > 0:
		return
	var c := Vector2(90, 90)
	var col: Color = KIND_COLORS[kind]
	if kind == 4:
		for j in 5:
			pop.draw_circle(Vector2(40 + j * 25, 125 - sin(j * 1.2) * 18), 22.0, col.darkened(0.08 * j))
		c = Vector2(135, 95)
		pop.draw_circle(c, 26.0, col.lightened(0.1))
	elif kind == 3:
		pop.draw_circle(c + Vector2(-34, -44), 24.0, Color(0.8, 0.92, 1.0, 0.85))
		pop.draw_circle(c + Vector2(34, -44), 24.0, Color(0.8, 0.92, 1.0, 0.85))
		pop.draw_circle(c, 52.0, col)
		pop.draw_rect(Rect2(c.x - 40, c.y - 22, 80, 14), Color(0.15, 0.1, 0.05), true)
		pop.draw_rect(Rect2(c.x - 40, c.y + 12, 80, 14), Color(0.15, 0.1, 0.05), true)
	else:
		if kind == 0:
			pop.draw_rect(Rect2(c.x - 34, c.y - 66, 68, 20), col.darkened(0.25), true)
		elif kind == 1:
			pop.draw_rect(Rect2(c.x - 14, c.y - 78, 28, 34), col.darkened(0.25), true)
		else:
			pop.draw_circle(c + Vector2(-30, -50), 18.0, col.darkened(0.2))
			pop.draw_circle(c + Vector2(30, -50), 18.0, col.darkened(0.2))
		pop.draw_circle(c, 56.0, col)
	# Oczy i usta.
	var happy := kind >= 3
	var eye_y := c.y - 8.0
	pop.draw_circle(Vector2(c.x - 18, eye_y), 13.0, Color.WHITE)
	pop.draw_circle(Vector2(c.x + 18, eye_y), 13.0, Color.WHITE)
	pop.draw_circle(Vector2(c.x - 16, eye_y + 2), 6.0, Color.BLACK)
	pop.draw_circle(Vector2(c.x + 20, eye_y + 2), 6.0, Color.BLACK)
	if happy:
		pop.draw_arc(Vector2(c.x, c.y + 8), 18.0, 0.3, PI - 0.3, 12, Color.BLACK, 4.0)
	else:
		pop.draw_line(Vector2(c.x - 32, eye_y - 18), Vector2(c.x - 8, eye_y - 10), Color.BLACK, 5.0)
		pop.draw_line(Vector2(c.x + 32, eye_y - 18), Vector2(c.x + 8, eye_y - 10), Color.BLACK, 5.0)
		pop.draw_arc(Vector2(c.x, c.y + 34), 16.0, PI + 0.4, TAU - 0.4, 12, Color.BLACK, 4.0)
