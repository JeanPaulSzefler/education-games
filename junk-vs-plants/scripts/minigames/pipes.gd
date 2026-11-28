extends MiniGame

# Przeprowadz wode (dodatek, 5 etapow): dotkniecie obraca rure (prosta, kolanko, T,
# krzyzak). Woda z beczki ma doplynac do WSZYSTKICH roslin. Plansza jest generowana
# jako drzewo polaczen od beczki do roslin (zawsze rozwiazywalne), potem obracana losowo.
# Gwiazdki: obroty <= minimum+3 -> 3, <= 2*minimum -> 2, inaczej 1.
# Opcjonalne grafiki: assets/sprites/minigames/pipes/barrel.png, plant_dry.png, plant_wet.png

const SIZES := [4, 5, 5, 6, 7]
const BITS := [1, 2, 4, 8]  # N E S W
const DIRS := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
const ART_DIR := "res://assets/sprites/minigames/pipes/"
const DRY_COLOR := Color(0.62, 0.62, 0.68)
const WET_COLOR := Color(0.25, 0.6, 1.0)
const KIND_EMPTY := 0
const KIND_PIPE := 1
const KIND_BARREL := 2
const KIND_PLANT := 3

var n := 4
var cell_px := 130.0
var origin := Vector2.ZERO
var masks: Array = []
var solution: Array = []
var kinds: Array = []
var wet: Array = []
var barrel := -1
var cells: Array = []
var taps := 0
var min_taps := 0
var solving := false
var tex_cache := {}

func _ready() -> void:
	stage = clampi(stage, 0, SIZES.size() - 1)
	n = SIZES[stage]
	setup_screen(Color(0.6, 0.8, 0.5))
	cell_px = floorf(minf(130.0, 600.0 / n))
	var board := cell_px * n
	origin = Vector2((1280.0 - board) / 2.0, 90.0 + (620.0 - board) / 2.0)
	add_child(make_box(Color(0.35, 0.25, 0.15), origin - Vector2(8, 8), Vector2(board + 16, board + 16), 14))
	_generate()
	_compute_flow()
	for i in range(n * n):
		var c := Control.new()
		c.position = origin + Vector2(i % n, i / n) * cell_px
		c.size = Vector2(cell_px, cell_px)
		c.pivot_offset = c.size / 2.0
		c.draw.connect(_draw_cell.bind(c, i))
		c.gui_input.connect(_on_cell_input.bind(i))
		add_child(c)
		cells.append(c)
	var hint := make_label(Lang.t("pipes_hint"), 24, Vector2(20, 110))
	UiIcons.wrap_label(hint, Vector2(maxf(origin.x - 40.0, 200.0), 300))
	add_child(hint)
	_update_info()

func _update_info() -> void:
	set_info(Lang.f("pipes_info", [stage + 1, taps]))

# --- Generowanie ---

func _idx(c: Vector2i) -> int:
	return c.y * n + c.x

func _inside(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < n and c.y < n

func _rot(mask: int, times := 1) -> int:
	for i in range(times):
		mask = ((mask << 1) & 15) | (mask >> 3)
	return mask

func _free_neighbors(c: Vector2i, used: Dictionary) -> Array:
	var out := []
	for d in range(4):
		var nb: Vector2i = c + DIRS[d]
		if _inside(nb) and not used.has(nb):
			out.append(d)
	return out

func _connect_cells(a: Vector2i, dir: int) -> void:
	var b: Vector2i = a + DIRS[dir]
	solution[_idx(a)] |= BITS[dir]
	solution[_idx(b)] |= BITS[(dir + 2) % 4]

func _generate() -> void:
	var total := n * n
	solution = []
	kinds = []
	for i in range(total):
		solution.append(0)
		kinds.append(KIND_EMPTY)
	var root := Vector2i(randi() % n, randi() % n)
	barrel = _idx(root)
	var used := {root: true}
	var order: Array = [root]
	var first := _free_neighbors(root, used)
	var d0: int = first[randi() % first.size()]
	_connect_cells(root, d0)
	var last: Vector2i = root + DIRS[d0]
	used[last] = true
	order.append(last)
	var target := int(total * (0.5 + 0.04 * stage))
	var guard := 0
	while order.size() < target and guard < 800:
		guard += 1
		var from: Vector2i = last
		if randf() > 0.7:
			from = order[randi_range(1, order.size() - 1)]
		var opts := _free_neighbors(from, used)
		if opts.is_empty():
			last = order[randi_range(1, order.size() - 1)]
			continue
		var d: int = opts[randi() % opts.size()]
		_connect_cells(from, d)
		last = from + DIRS[d]
		used[last] = true
		order.append(last)
	for i in range(total):
		var m: int = solution[i]
		if m == 0:
			kinds[i] = KIND_EMPTY
		elif i == barrel:
			kinds[i] = KIND_BARREL
		elif m == 1 or m == 2 or m == 4 or m == 8:
			kinds[i] = KIND_PLANT
		else:
			kinds[i] = KIND_PIPE
	masks = solution.duplicate()
	for attempt in range(30):
		for i in range(total):
			if kinds[i] == KIND_PIPE or kinds[i] == KIND_PLANT:
				masks[i] = _rot(solution[i], randi() % 4)
		_compute_flow()
		if not _all_wet():
			break
	min_taps = 0
	for i in range(total):
		if kinds[i] == KIND_PIPE or kinds[i] == KIND_PLANT:
			for k in range(4):
				if _rot(masks[i], k) == solution[i]:
					min_taps += k
					break

# --- Woda ---

func _compute_flow() -> void:
	wet = []
	for i in range(n * n):
		wet.append(false)
	wet[barrel] = true
	var stack := [barrel]
	while not stack.is_empty():
		var cur: int = stack.pop_back()
		var pos := Vector2i(cur % n, cur / n)
		for d in range(4):
			if masks[cur] & BITS[d] == 0:
				continue
			var nb: Vector2i = pos + DIRS[d]
			if not _inside(nb):
				continue
			var ni := _idx(nb)
			if masks[ni] & BITS[(d + 2) % 4] != 0 and not wet[ni]:
				wet[ni] = true
				stack.append(ni)

func _all_wet() -> bool:
	for i in range(n * n):
		if kinds[i] == KIND_PLANT and not wet[i]:
			return false
	return true

# --- Dotyk ---

func _on_cell_input(event: InputEvent, i: int) -> void:
	if solving or finished:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if kinds[i] != KIND_PIPE and kinds[i] != KIND_PLANT:
			return
		masks[i] = _rot(masks[i])
		taps += 1
		_compute_flow()
		for c in cells:
			c.queue_redraw()
		var tw := create_tween()
		tw.tween_property(cells[i], "scale", Vector2(0.88, 0.88), 0.05)
		tw.tween_property(cells[i], "scale", Vector2.ONE, 0.08)
		_update_info()
		if _all_wet():
			_win()

func _win() -> void:
	solving = true
	var stars := 1
	if taps <= min_taps + 3:
		stars = 3
	elif taps <= min_taps * 2:
		stars = 2
	get_tree().create_timer(1.0).timeout.connect(func():
		finish_stars(stars, Lang.f("pipes_result", [taps, min_taps, stars])))

# --- Rysowanie ---

func _draw_cell(c: Control, i: int) -> void:
	var s := cell_px
	var mid := c.size / 2.0
	c.draw_rect(Rect2(Vector2(2, 2), c.size - Vector2(4, 4)), Color(0.58, 0.42, 0.26))
	var kind: int = kinds[i]
	if kind == KIND_EMPTY:
		c.draw_circle(mid + Vector2(s * 0.15, s * 0.1), s * 0.06, Color(0.5, 0.36, 0.22))
		c.draw_circle(mid - Vector2(s * 0.2, s * 0.15), s * 0.045, Color(0.5, 0.36, 0.22))
		return
	var col: Color = WET_COLOR if wet[i] else DRY_COLOR
	var w := s * 0.26
	for pass_index in range(2):
		var width := w + 8.0 if pass_index == 0 else w
		var color := Color(0.2, 0.2, 0.25) if pass_index == 0 else col
		for d in range(4):
			if masks[i] & BITS[d] != 0:
				c.draw_line(mid, mid + Vector2(DIRS[d]) * (s / 2.0 - 2.0), color, width)
		c.draw_circle(mid, width / 2.0, color)
	if kind == KIND_BARREL:
		_draw_barrel(c, mid, s)
	elif kind == KIND_PLANT:
		_draw_plant(c, mid, s, wet[i])

# Opcjonalna grafika z pliku (null, gdy jej nie ma).
func _tex(file: String) -> Texture2D:
	if not tex_cache.has(file):
		var path := ART_DIR + file
		tex_cache[file] = load(path) if ResourceLoader.exists(path) else null
	return tex_cache[file]

func _draw_barrel(c: Control, mid: Vector2, s: float) -> void:
	var art := _tex("barrel.png")
	if art != null:
		c.draw_texture_rect(art, Rect2(Vector2.ZERO, c.size), false)
		return
	var half := s * 0.25
	c.draw_circle(mid, half * 1.35, Color(0.6, 0.4, 0.2))
	c.draw_circle(mid, half * 1.0, Color(0.3, 0.65, 1.0))
	c.draw_arc(mid, half * 1.35, 0, TAU, 20, Color(0.35, 0.22, 0.1), 4)

func _draw_plant(c: Control, mid: Vector2, s: float, is_wet: bool) -> void:
	var art := _tex("plant_wet.png" if is_wet else "plant_dry.png")
	if art != null:
		c.draw_texture_rect(art, Rect2(Vector2.ZERO, c.size), false)
		return
	var r := s * 0.2
	if is_wet:
		for k in range(6):
			c.draw_circle(mid + Vector2.from_angle(TAU * k / 6.0) * r * 0.8, r * 0.55, Color(1.0, 0.45, 0.7))
		c.draw_circle(mid, r * 0.5, Color(1.0, 0.85, 0.2))
	else:
		c.draw_circle(mid, r * 1.0, Color(0.55, 0.5, 0.3))
		c.draw_circle(mid + Vector2(r * 0.2, -r * 0.2), r * 0.55, Color(0.45, 0.42, 0.25))
