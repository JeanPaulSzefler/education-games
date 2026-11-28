extends MiniGame

# Warzywne sudoku (dodatek, 5 etapow): etapy 1-3 to plansza 4x4 (ramki 2x2),
# etapy 4-5 to plansza 6x6 (ramki 2x3). Zamiast cyfr sa warzywa rysowane w kodzie.
# Plansza jest generowana (pelna siatka, potem wycinanie pol z zachowaniem JEDNEGO
# rozwiazania). Bledne wstawienia sa dozwolone, ale powtorzone warzywo swieci na czerwono.
# Gwiazdki za czas (progi w STAR_TIMES: [3 gwiazdki, 2 gwiazdki] w sekundach).
# Opcjonalne grafiki: assets/sprites/minigames/veggie_sudoku/veg0.png ... veg5.png
# (0 marchewka, 1 pomidor, 2 ogorek, 3 baklazan, 4 papryka, 5 dynia)

const ART_DIR := "res://assets/sprites/minigames/veggie_sudoku/"
const SIZES := [4, 4, 4, 6, 6]
const CLUES := [9, 8, 7, 16, 13]
const STAR_TIMES := [[45.0, 90.0], [60.0, 120.0], [75.0, 150.0], [180.0, 330.0], [240.0, 420.0]]
const SEL_COLOR := Color(1.0, 0.85, 0.1)

var n := 4
var box_r := 2
var box_c := 2
var cell_px := 120.0
var origin := Vector2(70, 120)
var solution: Array = []
var values: Array = []
var given: Array = []
var conflicts: Array = []
var veg_kinds: Array = []
var selected := -1
var cells: Array = []
var elapsed := 0.0
var shown_sec := -1
var done := false
var tex_cache := {}

func _ready() -> void:
	stage = clampi(stage, 0, SIZES.size() - 1)
	n = SIZES[stage]
	box_r = 2
	box_c = 2 if n == 4 else 3
	cell_px = 120.0 if n == 4 else 90.0
	setup_screen(Color(0.75, 0.88, 0.55))
	var kinds := [0, 1, 2, 3, 4, 5]
	kinds.shuffle()
	veg_kinds = kinds.slice(0, n)
	_generate()
	_build_board()
	_build_palette()
	var hint := make_label(Lang.t("veggie_sudoku_hint"), 24, Vector2(720, 76))
	UiIcons.wrap_label(hint, Vector2(520, 70))
	add_child(hint)
	_recompute()
	_update_info()

func _update_info() -> void:
	set_info(Lang.f("veggie_sudoku_info", [stage + 1, int(elapsed)]))

func _process(delta: float) -> void:
	if done:
		return
	elapsed += delta
	if int(elapsed) != shown_sec:
		shown_sec = int(elapsed)
		_update_info()

# --- Generator i solver ---

func _can_place(g: Array, pos: int, v: int) -> bool:
	var r := pos / n
	var c := pos % n
	for k in range(n):
		if g[r * n + k] == v or g[k * n + c] == v:
			return false
	var r0 := r / box_r * box_r
	var c0 := c / box_c * box_c
	for dr in range(box_r):
		for dc in range(box_c):
			if g[(r0 + dr) * n + c0 + dc] == v:
				return false
	return true

func _fill(g: Array, pos: int) -> bool:
	if pos == n * n:
		return true
	var order := range(1, n + 1)
	order.shuffle()
	for v in order:
		if _can_place(g, pos, v):
			g[pos] = v
			if _fill(g, pos + 1):
				return true
			g[pos] = 0
	return false

# Liczy rozwiazania (do limitu) - wybiera pole z najmniejsza liczba kandydatow.
func _count(g: Array, limit: int) -> int:
	var best_pos := -1
	var best_cands: Array = []
	var best_n := 99
	for pos in range(n * n):
		if g[pos] != 0:
			continue
		var cands: Array = []
		for v in range(1, n + 1):
			if _can_place(g, pos, v):
				cands.append(v)
		if cands.size() < best_n:
			best_n = cands.size()
			best_pos = pos
			best_cands = cands
			if best_n == 0:
				return 0
	if best_pos == -1:
		return 1
	var total := 0
	for v in best_cands:
		g[best_pos] = v
		total += _count(g, limit - total)
		g[best_pos] = 0
		if total >= limit:
			break
	return total

func _generate() -> void:
	var g: Array = []
	g.resize(n * n)
	g.fill(0)
	_fill(g, 0)
	solution = g.duplicate()
	values = g.duplicate()
	var order := range(n * n)
	order.shuffle()
	var clues := n * n
	for pos in order:
		if clues <= CLUES[stage]:
			break
		var old: int = values[pos]
		values[pos] = 0
		if _count(values, 2) == 1:
			clues -= 1
		else:
			values[pos] = old
	given = []
	for pos in range(n * n):
		given.append(values[pos] != 0)

# --- Plansza ---

func _build_board() -> void:
	var board := cell_px * n
	add_child(make_box(Color(0.3, 0.22, 0.12), origin - Vector2(8, 8), Vector2(board + 16, board + 16), 12))
	for pos in range(n * n):
		var c := Control.new()
		c.position = origin + Vector2(pos % n, pos / n) * cell_px
		c.size = Vector2(cell_px, cell_px)
		c.draw.connect(_draw_cell.bind(c, pos))
		c.gui_input.connect(_on_cell_input.bind(pos))
		add_child(c)
		cells.append(c)
	var lines := Control.new()
	lines.size = Vector2(1280, 720)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.draw.connect(func():
		for i in range(0, n + 1):
			var w := 5.0 if (i % box_r == 0) else 1.5
			lines.draw_line(origin + Vector2(0, i * cell_px), origin + Vector2(board, i * cell_px), Color(0.3, 0.22, 0.12), w)
		for i in range(0, n + 1):
			var w2 := 5.0 if (i % box_c == 0) else 1.5
			lines.draw_line(origin + Vector2(i * cell_px, 0), origin + Vector2(i * cell_px, board), Color(0.3, 0.22, 0.12), w2))
	add_child(lines)

func _draw_cell(c: Control, pos: int) -> void:
	var bg := Color(0.9, 0.84, 0.66) if given[pos] else Color(1.0, 0.98, 0.9)
	if conflicts[pos] and not given[pos]:
		bg = Color(1.0, 0.55, 0.5)
	c.draw_rect(Rect2(Vector2.ZERO, c.size), bg)
	if values[pos] != 0:
		_draw_veggie(c, veg_kinds[values[pos] - 1], c.size / 2.0, cell_px * 0.36)
	if pos == selected:
		c.draw_rect(Rect2(Vector2(3, 3), c.size - Vector2(6, 6)), SEL_COLOR, false, 6.0)

func _on_cell_input(event: InputEvent, pos: int) -> void:
	if done:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_select(pos)

func _select(pos: int) -> void:
	selected = pos
	_redraw()

func _redraw() -> void:
	for c in cells:
		c.queue_redraw()

func _place(v: int) -> void:
	if done or selected < 0 or given[selected]:
		return
	values[selected] = 0 if values[selected] == v else v
	_recompute()
	if _is_solved():
		_win()

func _recompute() -> void:
	conflicts = []
	for pos in range(n * n):
		conflicts.append(false)
	for pos in range(n * n):
		var v: int = values[pos]
		if v == 0:
			continue
		var save := v
		values[pos] = 0
		if not _can_place(values, pos, save):
			conflicts[pos] = true
		values[pos] = save
	_redraw()

func _is_solved() -> bool:
	for pos in range(n * n):
		if values[pos] == 0 or conflicts[pos]:
			return false
	return true

func _win() -> void:
	done = true
	selected = -1
	_redraw()
	var times: Array = STAR_TIMES[stage]
	var stars := 1
	if elapsed <= times[0]:
		stars = 3
	elif elapsed <= times[1]:
		stars = 2
	var text := Lang.f("veggie_sudoku_result", [int(elapsed), stars])
	get_tree().create_timer(0.9).timeout.connect(func(): finish_stars(stars, text))

# --- Paleta warzyw ---

func _build_palette() -> void:
	var cols := 2 if n == 4 else 3
	var btn := 130.0
	var gap := 14.0
	var x0 := 760.0
	var y0 := 170.0
	for v in range(1, n + 1):
		var i := v - 1
		var b := Control.new()
		b.position = Vector2(x0 + (i % cols) * (btn + gap), y0 + (i / cols) * (btn + gap))
		b.size = Vector2(btn, btn)
		b.draw.connect(func():
			b.draw_rect(Rect2(Vector2.ZERO, b.size), Color(1.0, 0.98, 0.9))
			b.draw_rect(Rect2(Vector2.ZERO, b.size), Color(0.3, 0.22, 0.12), false, 4.0)
			_draw_veggie(b, veg_kinds[v - 1], b.size / 2.0, btn * 0.36))
		b.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				_place(v))
		add_child(b)
	var rows_n := ceili(n / float(cols))
	var erase := make_button(Lang.t("veggie_sudoku_erase"), Color(0.75, 0.35, 0.25), Vector2(x0, y0 + rows_n * (btn + gap) + 10), Vector2(cols * (btn + gap) - gap, 70), 28)
	erase.pressed.connect(func():
		if selected >= 0 and not given[selected] and not done:
			values[selected] = 0
			_recompute())
	add_child(erase)

# --- Warzywa rysowane w kodzie ---

static func _ellipse(center: Vector2, rx: float, ry: float, rot := 0.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(18):
		var a := TAU * i / 18.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	return pts

func _tex(kind: int) -> Texture2D:
	if not tex_cache.has(kind):
		var path := ART_DIR + "veg%d.png" % kind
		tex_cache[kind] = load(path) if ResourceLoader.exists(path) else null
	return tex_cache[kind]

func _draw_veggie(c: Control, kind: int, m: Vector2, r: float) -> void:
	var art := _tex(kind)
	if art != null:
		c.draw_texture_rect(art, Rect2(m - Vector2(r, r) * 1.1, Vector2(r, r) * 2.2), false)
		return
	var green := Color(0.2, 0.6, 0.2)
	match kind:
		0:  # marchewka
			c.draw_colored_polygon(PackedVector2Array([m + Vector2(-r * 0.5, -r * 0.6), m + Vector2(r * 0.5, -r * 0.6), m + Vector2(0, r * 1.1)]), Color(0.95, 0.5, 0.1))
			c.draw_circle(m + Vector2(0, -r * 0.6), r * 0.5, Color(0.95, 0.5, 0.1))
			for dx in [-0.35, 0.0, 0.35]:
				c.draw_colored_polygon(_ellipse(m + Vector2(dx * r, -r * 1.05), r * 0.14, r * 0.4, dx), green)
		1:  # pomidor
			c.draw_circle(m + Vector2(0, r * 0.1), r * 0.9, Color(0.9, 0.15, 0.1))
			c.draw_circle(m + Vector2(-r * 0.3, -r * 0.2), r * 0.18, Color(1, 0.6, 0.55))
			for k in range(5):
				c.draw_colored_polygon(_ellipse(m + Vector2(0, -r * 0.75) + Vector2.from_angle(TAU * k / 5.0 - PI / 2.0) * r * 0.3, r * 0.3, r * 0.1, TAU * k / 5.0 - PI / 2.0), green)
		2:  # ogorek
			c.draw_colored_polygon(_ellipse(m, r * 1.1, r * 0.42, -0.6), Color(0.15, 0.5, 0.18))
			c.draw_colored_polygon(_ellipse(m, r * 0.85, r * 0.22, -0.6), Color(0.35, 0.72, 0.3))
			c.draw_circle(m + Vector2(-r * 0.5, r * 0.4) + Vector2(r * 0.1, -r * 0.05), r * 0.07, Color(0.1, 0.35, 0.1))
		3:  # baklazan
			c.draw_circle(m + Vector2(0, r * 0.3), r * 0.62, Color(0.4, 0.15, 0.5))
			c.draw_colored_polygon(_ellipse(m + Vector2(0, -r * 0.3), r * 0.38, r * 0.5), Color(0.4, 0.15, 0.5))
			c.draw_circle(m + Vector2(-r * 0.25, r * 0.25), r * 0.14, Color(0.7, 0.5, 0.8))
			c.draw_colored_polygon(_ellipse(m + Vector2(0, -r * 0.82), r * 0.4, r * 0.16), green)
		4:  # papryka
			c.draw_colored_polygon(_ellipse(m + Vector2(-r * 0.3, r * 0.1), r * 0.5, r * 0.8), Color(1.0, 0.8, 0.1))
			c.draw_colored_polygon(_ellipse(m + Vector2(r * 0.3, r * 0.1), r * 0.5, r * 0.8), Color(1.0, 0.8, 0.1))
			c.draw_colored_polygon(_ellipse(m + Vector2(0, r * 0.2), r * 0.45, r * 0.8), Color(1.0, 0.88, 0.3))
			c.draw_line(m + Vector2(0, -r * 0.6), m + Vector2(r * 0.15, -r * 1.05), green, r * 0.2)
		_:  # dynia
			c.draw_colored_polygon(_ellipse(m + Vector2(0, r * 0.1), r * 1.0, r * 0.75), Color(0.95, 0.5, 0.1))
			c.draw_colored_polygon(_ellipse(m + Vector2(-r * 0.4, r * 0.1), r * 0.4, r * 0.75), Color(0.98, 0.58, 0.15))
			c.draw_colored_polygon(_ellipse(m + Vector2(r * 0.4, r * 0.1), r * 0.4, r * 0.75), Color(0.98, 0.58, 0.15))
			c.draw_colored_polygon(_ellipse(m + Vector2(0, r * 0.1), r * 0.3, r * 0.8), Color(0.88, 0.42, 0.08))
			c.draw_line(m + Vector2(0, -r * 0.6), m + Vector2(r * 0.1, -r * 1.0), Color(0.3, 0.5, 0.15), r * 0.22)

# --- Klawiatura ---

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode >= KEY_1 and event.keycode <= KEY_6 and event.keycode - KEY_0 <= n:
		_place(event.keycode - KEY_0)
	elif event.keycode == KEY_BACKSPACE or event.keycode == KEY_DELETE:
		if selected >= 0 and not given[selected] and not done:
			values[selected] = 0
			_recompute()
	elif selected >= 0:
		var r := selected / n
		var c := selected % n
		match event.keycode:
			KEY_LEFT: c = maxi(c - 1, 0)
			KEY_RIGHT: c = mini(c + 1, n - 1)
			KEY_UP: r = maxi(r - 1, 0)
			KEY_DOWN: r = mini(r + 1, n - 1)
		_select(r * n + c)
