extends MiniGame

# Gradzkowe klocki (dodatek): plansza 8x8 i trzy losowe "grzadki" (poliomino).
# Gracz przeciaga je na plansze. Pelny wiersz lub kolumna to zbiory: znikaja
# i daja punkty (kilka linii naraz = bonus za kombo). Gdy zadna z pozostalych
# grzadek nie miesci sie na planszy, gra sie konczy.
# Punkty: +1 za kazde polozone pole, +15 * n * (n + 1) / 2 za n linii naraz
# (1 linia = 15, 2 = 45, 3 = 90, 4 = 150).
#
# Opcjonalne grafiki (res://assets/sprites/minigames/bed_blocks/):
#   board.png (tlo planszy 512x512), block.png (jasny kafelek 64x64, kolorowany kodem)

const ART_DIR := "res://assets/sprites/minigames/bed_blocks/"
const N := 8
const CELL := 64
const BOARD_POS := Vector2(100, 130)
const TRAY_CELL := 32
const DRAG_LIFT := 110.0
const LINE_POINTS := 15
const GRID_LINE_COLOR := Color(1, 1, 1, 0.3)
const NO_FIT_COLOR := Color(0.9, 0.2, 0.2)
const COLORS := [
	Color(0.35, 0.75, 0.3), Color(0.95, 0.55, 0.2), Color(0.9, 0.35, 0.4),
	Color(0.35, 0.6, 0.95), Color(0.75, 0.45, 0.85), Color(0.95, 0.8, 0.2),
]
# Ksztalty bazowe (obracane i odbijane losowo). Powtorzenia = wieksza szansa.
const SHAPES := [
	[Vector2i(0, 0)],
	[Vector2i(0, 0), Vector2i(1, 0)],
	[Vector2i(0, 0), Vector2i(1, 0)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(1, 2)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(1, 1)],
	[Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2)],
	[Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2)],
	[Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(1, 2)],
]

var canvas: Control
var tex_cache := {}
var board: Array = []
var pieces: Array = []
var score := 0
var drag_index := -1
var drag_pos := Vector2.ZERO
var end_timer := -1.0

func _ready() -> void:
	setup_screen(Color(0.72, 0.88, 0.62))
	canvas = Control.new()
	canvas.size = SCREEN_SIZE
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(canvas)
	move_child(canvas, 1)
	canvas.draw.connect(_draw_world)
	board.resize(N * N)
	board.fill(-1)
	_new_pieces()
	_update_info()
	var hint := make_label(Lang.t("bed_blocks_hint"), 26, Vector2(740, 640), Vector2(500, 40))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(hint)

func _tex(file: String) -> Texture2D:
	if not tex_cache.has(file):
		var path := ART_DIR + file
		tex_cache[file] = load(path) if ResourceLoader.exists(path) else null
	return tex_cache[file]

# --- Grzadki ---

func _normalize(cells: Array) -> Array:
	var min_x := 999
	var min_y := 999
	for c in cells:
		min_x = mini(min_x, c.x)
		min_y = mini(min_y, c.y)
	var out: Array = []
	for c in cells:
		out.append(Vector2i(c.x - min_x, c.y - min_y))
	return out

func _random_piece() -> Dictionary:
	var cells: Array = (SHAPES.pick_random() as Array).duplicate()
	for i in range(randi() % 4):
		var rotated: Array = []
		for c in cells:
			rotated.append(Vector2i(-c.y, c.x))
		cells = rotated
	if randf() < 0.5:
		var flipped: Array = []
		for c in cells:
			flipped.append(Vector2i(-c.x, c.y))
		cells = flipped
	cells = _normalize(cells)
	var psize := Vector2i.ZERO
	for c in cells:
		psize = Vector2i(maxi(psize.x, c.x + 1), maxi(psize.y, c.y + 1))
	return {"cells": cells, "color": randi() % COLORS.size(), "placed": false, "size": psize}

func _new_pieces() -> void:
	# Pare prob, zeby przynajmniej jedna grzadka sie miescila (start bez porazki).
	for attempt in range(12):
		pieces.clear()
		for i in range(3):
			pieces.append(_random_piece())
		if _any_fits():
			return

func _slot_rect(i: int) -> Rect2:
	return Rect2(770, 110 + i * 190, 460, 176)

func _can_place(cells: Array, ox: int, oy: int) -> bool:
	for c in cells:
		var x: int = ox + c.x
		var y: int = oy + c.y
		if x < 0 or y < 0 or x >= N or y >= N or board[y * N + x] != -1:
			return false
	return true

func _piece_fits_anywhere(piece: Dictionary) -> bool:
	for oy in range(N):
		for ox in range(N):
			if _can_place(piece["cells"], ox, oy):
				return true
	return false

func _any_fits() -> bool:
	for piece in pieces:
		if not piece["placed"] and _piece_fits_anywhere(piece):
			return true
	return false

# --- Wejscie ---

func _input(event: InputEvent) -> void:
	if finished or end_timer >= 0.0:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			for i in range(pieces.size()):
				# Grzadki, ktora nigdzie sie nie zmiesci (czerwona), nie da sie podniesc.
				if not pieces[i]["placed"] and _slot_rect(i).has_point(event.position) and _piece_fits_anywhere(pieces[i]):
					drag_index = i
					drag_pos = event.position
					break
		elif drag_index >= 0:
			drag_pos = event.position
			_drop()
		canvas.queue_redraw()
	elif event is InputEventMouseMotion and drag_index >= 0:
		drag_pos = event.position
		canvas.queue_redraw()

func _drag_top_left() -> Vector2:
	var psize: Vector2i = pieces[drag_index]["size"]
	return drag_pos - Vector2(psize.x, psize.y) * CELL / 2.0 + Vector2(0, -DRAG_LIFT)

func _drag_cell() -> Vector2i:
	var rel := (_drag_top_left() - BOARD_POS) / CELL
	return Vector2i(roundi(rel.x), roundi(rel.y))

func _drop() -> void:
	var piece: Dictionary = pieces[drag_index]
	var cell := _drag_cell()
	drag_index = -1
	if not _can_place(piece["cells"], cell.x, cell.y):
		return
	for c in piece["cells"]:
		board[(cell.y + c.y) * N + cell.x + c.x] = piece["color"]
	piece["placed"] = true
	score += (piece["cells"] as Array).size()
	_clear_lines()
	var all_placed := true
	for p in pieces:
		if not p["placed"]:
			all_placed = false
	if all_placed:
		_new_pieces()
	_update_info()
	if not _any_fits():
		end_timer = 1.2

# Wiersze i kolumny, ktore bylyby pelne po polozeniu grzadki w (ox, oy) - podglad zbioru,
# zanim gracz pusci palec (notatki 2026-12-20).
func _lines_if_placed(cells: Array, ox: int, oy: int) -> Dictionary:
	var filled := {}
	for c in cells:
		filled[(oy + c.y) * N + ox + c.x] = true
	var rows: Array = []
	var cols: Array = []
	for i in range(N):
		var row_full := true
		var col_full := true
		for j in range(N):
			if board[i * N + j] == -1 and not filled.has(i * N + j):
				row_full = false
			if board[j * N + i] == -1 and not filled.has(j * N + i):
				col_full = false
		if row_full:
			rows.append(i)
		if col_full:
			cols.append(i)
	return {"rows": rows, "cols": cols}

func _clear_lines() -> void:
	var rows: Array = []
	var cols: Array = []
	for i in range(N):
		var row_full := true
		var col_full := true
		for j in range(N):
			if board[i * N + j] == -1:
				row_full = false
			if board[j * N + i] == -1:
				col_full = false
		if row_full:
			rows.append(i)
		if col_full:
			cols.append(i)
	var n := rows.size() + cols.size()
	if n == 0:
		return
	for r in rows:
		for j in range(N):
			board[r * N + j] = -1
	for c in cols:
		for j in range(N):
			board[j * N + c] = -1
	var bonus := LINE_POINTS * n * (n + 1) / 2
	score += bonus
	_popup(Lang.f("bed_blocks_harvest", [n, bonus]) if n > 1 else "+%d" % bonus)

func _popup(text: String) -> void:
	var label := make_label(text, 40, Vector2(BOARD_POS.x, 300), Vector2(N * CELL, 60))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", Color(0.75, 0.2, 0.1))
	add_child(label)
	var tw := label.create_tween()
	tw.tween_property(label, "position:y", 220.0, 0.9)
	tw.parallel().tween_property(label, "modulate:a", 0.0, 0.9)
	tw.tween_callback(label.queue_free)

func _update_info() -> void:
	set_info(Lang.f("bed_blocks_info", [score]))

func _process(delta: float) -> void:
	if end_timer >= 0.0 and not finished:
		end_timer -= delta
		if end_timer < 0.0:
			finish_score(score, Lang.f("bed_blocks_result", [score]))
	if canvas != null:
		canvas.queue_redraw()

# --- Rysowanie ---

func _draw_cell(pos: Vector2, cs: float, color: Color) -> void:
	var tex := _tex("block.png")
	if tex != null:
		canvas.draw_texture_rect(tex, Rect2(pos, Vector2(cs, cs)), false, color)
		return
	canvas.draw_rect(Rect2(pos + Vector2(2, 2), Vector2(cs - 4, cs - 4)), color.darkened(0.25))
	canvas.draw_rect(Rect2(pos + Vector2(3, 3), Vector2(cs - 6, cs - 9)), color)
	canvas.draw_rect(Rect2(pos + Vector2(6, 6), Vector2(cs - 12, cs * 0.18)), color.lightened(0.35))

func _draw_world() -> void:
	var board_tex := _tex("board.png")
	var board_rect := Rect2(BOARD_POS, Vector2(N * CELL, N * CELL))
	canvas.draw_rect(board_rect.grow(10), Color(0.35, 0.22, 0.12))
	if board_tex != null:
		canvas.draw_texture_rect(board_tex, board_rect, false)
	else:
		canvas.draw_rect(board_rect, Color(0.55, 0.38, 0.22))
		for y in range(N):
			for x in range(N):
				var shade := Color(0.5, 0.34, 0.2) if (x + y) % 2 == 0 else Color(0.58, 0.41, 0.25)
				canvas.draw_rect(Rect2(BOARD_POS + Vector2(x, y) * CELL + Vector2(2, 2), Vector2(CELL - 4, CELL - 4)), shade)
	# Linie pol (jak w grach z klockami): widac, ile miejsca zostalo na grzadce.
	for k in range(1, N):
		var off := float(k * CELL)
		canvas.draw_line(BOARD_POS + Vector2(off, 0), BOARD_POS + Vector2(off, N * CELL), GRID_LINE_COLOR, 2.0)
		canvas.draw_line(BOARD_POS + Vector2(0, off), BOARD_POS + Vector2(N * CELL, off), GRID_LINE_COLOR, 2.0)
	for y in range(N):
		for x in range(N):
			var v: int = board[y * N + x]
			if v >= 0:
				_draw_cell(BOARD_POS + Vector2(x, y) * CELL, CELL, COLORS[v])
	# Podstawki na grzadki.
	for i in range(pieces.size()):
		var slot := _slot_rect(i)
		canvas.draw_rect(slot, Color(1, 1, 1, 0.35))
		canvas.draw_rect(slot, Color(0.3, 0.45, 0.25), false, 3.0)
		var piece: Dictionary = pieces[i]
		if piece["placed"] or i == drag_index:
			continue
		var psize: Vector2i = piece["size"]
		var origin := slot.position + (slot.size - Vector2(psize.x, psize.y) * TRAY_CELL) / 2.0
		# Grzadka bez szans na miejsce na planszy - na czerwono, z czerwona ramka.
		var fits := _piece_fits_anywhere(piece)
		if not fits:
			canvas.draw_rect(slot, Color(0.9, 0.15, 0.15, 0.25))
			canvas.draw_rect(slot, NO_FIT_COLOR, false, 4.0)
		for c in piece["cells"]:
			_draw_cell(origin + Vector2(c.x, c.y) * TRAY_CELL, TRAY_CELL, COLORS[piece["color"]] if fits else NO_FIT_COLOR)
	if drag_index >= 0:
		var piece: Dictionary = pieces[drag_index]
		var cell := _drag_cell()
		if _can_place(piece["cells"], cell.x, cell.y):
			var ghost: Color = COLORS[piece["color"]]
			ghost.a = 0.5
			for c in piece["cells"]:
				_draw_cell(BOARD_POS + Vector2(cell.x + c.x, cell.y + c.y) * CELL, CELL, ghost)
			# Podglad zbioru: rzedy i kolumny, ktore znikna po puszczeniu, pulsuja.
			var lines := _lines_if_placed(piece["cells"], cell.x, cell.y)
			var glow: Color = COLORS[piece["color"]].lightened(0.55)
			glow.a = 0.45 + 0.25 * sin(Time.get_ticks_msec() / 120.0)
			for r in lines["rows"]:
				canvas.draw_rect(Rect2(BOARD_POS + Vector2(0, r * CELL), Vector2(N * CELL, CELL)), glow)
			for c in lines["cols"]:
				canvas.draw_rect(Rect2(BOARD_POS + Vector2(c * CELL, 0), Vector2(CELL, N * CELL)), glow)
		var tl := _drag_top_left()
		for c in piece["cells"]:
			_draw_cell(tl + Vector2(c.x, c.y) * CELL, CELL, COLORS[piece["color"]])
