extends MiniGame

# Polacz kwiaty (dodatek, 5 etapow): gra w stylu Flow. Na planszy sa pary kwiatow
# tego samego koloru. Palcem rysuje sie sciezke miedzy parami; sciezki nie moga
# sie krzyzowac (przejechanie po cudzej sciezce ja przecina), a wygrana to
# polaczone wszystkie pary i wypelnione WSZYSTKIE pola. Gwiazdki za czas.
#
# Plansze (PUZZLES) sa zrobione recznie: rozwiazanie zamierzone pokrywa kazde
# pole, wiec kazda jest rozwiazywalna. Litera = koniec sciezki danego koloru
# (dwie litery na kolor), kropka = puste pole. Plansze dla etapu 0..4 maja
# rozmiary 5, 6, 7, 7 i 8. Wybor planszy zalezy od dnia.
#
# Opcjonalne grafiki (jesli sa, zastepuja rysunek z kodu):
#   res://assets/sprites/minigames/connect_flowers/flower_0.png ... flower_8.png
#     - kwiat konca sciezki w kolorze nr 0-8 (czerwony, niebieski, zielony,
#       zolty, pomaranczowy, fioletowy, turkusowy, rozowy, brazowy)

const PUZZLES := [
	[
		["A..AB", ".....", "..BCD", "E....", "E.CD."],
		["A....", "BC.C.", "...D.", "..D..", "B...A"],
		["A....", "B....", "C..B.", "D..EA", "D.C.E"],
	],
	[
		["A.....", "B....A", "C....B", "D.....", "E..FC.", "E.D..F"],
		["A....A", "B..B..", "C..CD.", "E.....", "F..F..", "..E..D"],
		["A....A", "B.C..C", "....DD", ".E....", "...EFF", "...B.."],
	],
	[
		["A....AB", "C......", "DE.....", ".F...C.", "...EG..", "...FG.B", "......D"],
		["A...B..", "C.A.D..", "..E...B", ".......", "....D..", "CFE..G.", "F....G."],
		["A......", "B..A...", "C...D.E", ".......", "..BD...", "FC..F.E", "...G..G"],
	],
	[
		["AA.B...", "...C...", "D.EFF..", "G....C.", ".D.EH..", ".GI.H..", "..I...B"],
		["A...ABB", "C......", "D.....C", "E...DF.", "GE...F.", ".GH..I.", ".....HI"],
		["A...B..", "CA..D.B", "....C..", "E......", "F..E..D", "G...FH.", "G.H...."],
	],
	[
		["A..B...B", "C....D..", ".....A..", ".CE..D..", "F.......", "G...H...", "....I...", ".GFEI..H"],
		["AB......", ".C......", ".DE..C.B", "..F.EF..", "..G.....", ".....GH.", "...DI...", "....AI.H"],
		["A..AB...", "C...CD..", "ED......", "........", "FG..H...", ".......B", "..I...EH", "F.G.I..."],
	],
]
const COLORS := [
	Color(0.9, 0.25, 0.25), Color(0.25, 0.45, 0.9), Color(0.2, 0.7, 0.3),
	Color(0.95, 0.8, 0.15), Color(0.95, 0.55, 0.15), Color(0.65, 0.35, 0.8),
	Color(0.2, 0.75, 0.8), Color(0.95, 0.5, 0.7), Color(0.55, 0.35, 0.2)]
const ART_DIR := "res://assets/sprites/minigames/connect_flowers/"
const BOARD_PX := 560.0
const BOARD_POS := Vector2(360, 120)
const DIRS := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]

static var play_counter := 0

var n := 5
var cell := 100.0
var ends := {}          # kolor -> [Vector2i, Vector2i]
var paths := {}         # kolor -> tablica pol (od jednego konca)
var owner_of: Array = []   # indeks y*n+x -> kolor albo -1
var drag_color := -1
var elapsed := 0.0
var solved := false
var canvas: Control
var art := {}           # kolor -> tekstura (jesli jest grafika)

func _ready() -> void:
	setup_screen(Color(0.75, 0.9, 0.7))
	var st := clampi(stage, 0, PUZZLES.size() - 1)
	var list: Array = PUZZLES[st]
	var day := int(Time.get_unix_time_from_system() / 86400.0)
	var rows: Array = list[(day + play_counter) % list.size()]
	play_counter += 1
	_load_puzzle(rows)
	canvas = Control.new()
	canvas.position = BOARD_POS
	canvas.size = Vector2(BOARD_PX, BOARD_PX)
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.draw.connect(_draw_board)
	add_child(canvas)
	var help := make_label(Lang.t("connect_flowers_help"), 26, Vector2(30, 120), Vector2(310, 300))
	UiIcons.wrap_label(help, Vector2(310, 300))
	add_child(help)
	var reset := make_button(Lang.t("connect_flowers_reset"), Color(0.85, 0.6, 0.2), Vector2(50, 560), Vector2(250, 70), 28)
	reset.pressed.connect(_reset_paths)
	add_child(reset)
	_update_info()

func _load_puzzle(rows: Array) -> void:
	n = rows.size()
	cell = BOARD_PX / n
	for y in n:
		for x in n:
			var ch: String = rows[y][x]
			if ch == ".":
				continue
			var col := ch.unicode_at(0) - 65
			if not ends.has(col):
				ends[col] = []
			ends[col].append(Vector2i(x, y))
	for col in ends:
		paths[col] = []
		var tex := MiniGame.texture_or_null(ART_DIR + "flower_%d.png" % col, Vector2(cell * 0.9, cell * 0.9))
		if tex != null:
			art[col] = tex
	_rebuild_owner()

func _reset_paths() -> void:
	if solved or finished:
		return
	for col in paths:
		paths[col] = []
	drag_color = -1
	_rebuild_owner()
	canvas.queue_redraw()

func _process(delta: float) -> void:
	if solved or finished:
		return
	elapsed += delta
	_update_info()

func _update_info() -> void:
	var filled := 0
	for v in owner_of:
		if v >= 0:
			filled += 1
	set_info(Lang.f("connect_flowers_info", [int(elapsed), filled, n * n]))

# --- Stan planszy ---

func _idx(p: Vector2i) -> int:
	return p.y * n + p.x

func _rebuild_owner() -> void:
	owner_of.resize(n * n)
	owner_of.fill(-1)
	for col in paths:
		for p in paths[col]:
			owner_of[_idx(p)] = col
	_update_info()

func _end_color(p: Vector2i) -> int:
	for col in ends:
		if ends[col].has(p):
			return col
	return -1

func _is_complete(col: int) -> bool:
	var path: Array = paths[col]
	return path.size() > 1 and path[-1] != path[0] and _end_color(path[-1]) == col

func _cell_at(pos: Vector2) -> Vector2i:
	var local := pos - BOARD_POS
	if local.x < 0 or local.y < 0 or local.x >= BOARD_PX or local.y >= BOARD_PX:
		return Vector2i(-1, -1)
	return Vector2i(int(local.x / cell), int(local.y / cell))

# --- Rysowanie palcem ---

func _input(event: InputEvent) -> void:
	if finished or solved:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_begin(_cell_at(event.position))
		else:
			drag_color = -1
	elif event is InputEventMouseMotion and drag_color >= 0:
		_drag_to(_cell_at(event.position))

func _begin(p: Vector2i) -> void:
	if p.x < 0:
		return
	var col := _end_color(p)
	if col >= 0:
		paths[col] = [p]
		drag_color = col
	else:
		var o: int = owner_of[_idx(p)]
		if o < 0:
			return
		var path: Array = paths[o]
		paths[o] = path.slice(0, path.find(p) + 1)
		drag_color = o
	_changed()

func _drag_to(target: Vector2i) -> void:
	if target.x < 0 or drag_color < 0:
		return
	for i in 16:
		if drag_color < 0:
			return
		var head: Vector2i = paths[drag_color][-1]
		if head == target:
			return
		var d := target - head
		var step := Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))
		var next := head + step
		_extend(next)
		if paths[drag_color].is_empty() or paths[drag_color][-1] != next:
			return
	_changed()

func _extend(p: Vector2i) -> void:
	var col := drag_color
	var path: Array = paths[col]
	if path.size() >= 2 and p == path[-2]:
		path.pop_back()
	elif path.has(p):
		paths[col] = path.slice(0, path.find(p) + 1)
	else:
		var e := _end_color(p)
		if (e >= 0 and e != col) or _is_complete(col):
			return
		var o: int = owner_of[_idx(p)]
		if o >= 0 and o != col:
			var other: Array = paths[o]
			paths[o] = other.slice(0, other.find(p))
		path.append(p)
	_rebuild_owner()
	_changed()

func _changed() -> void:
	_rebuild_owner()
	canvas.queue_redraw()
	if solved:
		return
	for col in ends:
		if not _is_complete(col):
			return
	for v in owner_of:
		if v < 0:
			return
	solved = true
	drag_color = -1
	get_tree().create_timer(0.8).timeout.connect(_win)

func _win() -> void:
	var t3 := n * n * 2.5
	var t2 := n * n * 5.0
	var stars := 3 if elapsed <= t3 else (2 if elapsed <= t2 else 1)
	finish_stars(stars, Lang.f("connect_flowers_win", [int(elapsed), stars]))

# --- Wyglad ---

func _center(p: Vector2i) -> Vector2:
	return (Vector2(p) + Vector2(0.5, 0.5)) * cell

func _draw_board() -> void:
	canvas.draw_rect(Rect2(Vector2.ZERO, Vector2(BOARD_PX, BOARD_PX)), Color(0.35, 0.28, 0.2))
	for y in n:
		for x in n:
			canvas.draw_rect(Rect2(Vector2(x, y) * cell + Vector2(2, 2), Vector2(cell - 4, cell - 4)), Color(0.96, 0.93, 0.82))
	var w := cell * 0.36
	for col in paths:
		var path: Array = paths[col]
		var color: Color = COLORS[col]
		for i in path.size():
			var c := _center(path[i])
			canvas.draw_circle(c, w / 2.0, color)
			if i > 0:
				canvas.draw_line(_center(path[i - 1]), c, color, w)
	for col in ends:
		for p in ends[col]:
			var c := _center(p)
			if art.has(col):
				var tex: Texture2D = art[col].texture
				var s := cell * 0.9
				canvas.draw_texture_rect(tex, Rect2(c - Vector2(s, s) / 2.0, Vector2(s, s)), false)
				continue
			var color: Color = COLORS[col]
			canvas.draw_circle(c, cell * 0.4, color.darkened(0.25))
			for k in 6:
				canvas.draw_circle(c + Vector2.from_angle(k * TAU / 6.0) * cell * 0.22, cell * 0.16, color)
			canvas.draw_circle(c, cell * 0.14, Color(1, 0.95, 0.6))
	if drag_color >= 0 and not paths[drag_color].is_empty():
		canvas.draw_circle(_center(paths[drag_color][-1]), cell * 0.2, Color(1, 1, 1, 0.5))
