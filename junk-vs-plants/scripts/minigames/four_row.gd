extends MiniGame

# Cztery w rzedzie (dodatek): gracz (kwiatki) kontra komputer (smieci) na planszy
# 7x6. Zeton wrzuca sie do kolumny i spada. Cztery w linii wygrywaja. Przed gra
# gracz wybiera poziom komputera 1-3: 1 = losowy, ale blokuje i konczy z 3,
# 2 = minimax glebokosci 2, 3 = minimax glebokosci 4 z heurystyka. Wygrana daje
# wynik rowny poziomowi (progi 1/2/3), remis i przegrana to 0.
#
# Opcjonalne grafiki (jesli sa, zastepuja rysunek z kodu):
#   res://assets/sprites/minigames/four_row/flower.png - zeton gracza
#   res://assets/sprites/minigames/four_row/trash.png  - zeton komputera

const COLS := 7
const ROWS := 6
const CELL := 80
const BOARD_POS := Vector2(360, 130)
const EMPTY := 0
const PLAYER := 1
const CPU := 2
const WIN_SCORE := 100000
const ART_DIR := "res://assets/sprites/minigames/four_row/"
const BOARD_COLOR := Color(0.55, 0.38, 0.2)
const HOLE_COLOR := Color(0.78, 0.9, 0.97)

var board: Array = []   # indeks = rzad * COLS + kolumna, rzad 0 = dol
var tokens := {}        # indeks -> wezel zetonu
var level := 1
var busy := true
var cpu_turn := false
var menu: Control

func _ready() -> void:
	setup_screen(Color(0.62, 0.84, 0.96))
	board.resize(COLS * ROWS)
	board.fill(EMPTY)
	_show_menu()

# --- Menu wyboru poziomu ---

func _show_menu() -> void:
	set_info(Lang.t("four_row_choose"))
	menu = Control.new()
	menu.size = SCREEN_SIZE
	add_child(menu)
	var title := make_label(Lang.t("four_row_choose"), 40, Vector2(0, 150), Vector2(VIEWPORT_WIDTH, 60))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu.add_child(title)
	var colors := [Color(0.3, 0.65, 0.3), Color(0.85, 0.65, 0.2), Color(0.8, 0.35, 0.3)]
	for i in 3:
		var btn := make_button(Lang.t("four_row_lvl%d" % (i + 1)), colors[i], Vector2(400, 250 + i * 110), Vector2(480, 90), 32)
		var lv := i + 1
		btn.pressed.connect(func(): _start_game(lv))
		menu.add_child(btn)

func _start_game(lv: int) -> void:
	level = lv
	menu.queue_free()
	_build_board()
	busy = false
	cpu_turn = false
	_update_turn_info()

func _build_board() -> void:
	var frame := make_box(BOARD_COLOR, BOARD_POS - Vector2(12, 12), Vector2(COLS * CELL + 24, ROWS * CELL + 24), 18)
	add_child(frame)
	for r in ROWS:
		for c in COLS:
			var hole := make_box(HOLE_COLOR, _cell_pos(r, c) + Vector2(6, 6), Vector2(CELL - 12, CELL - 12), (CELL - 12) / 2)
			add_child(hole)

func _cell_pos(r: int, c: int) -> Vector2:
	return BOARD_POS + Vector2(c * CELL, (ROWS - 1 - r) * CELL)

func _update_turn_info() -> void:
	set_info(Lang.f("four_row_level_info", [level]) + "   " + Lang.t("four_row_cpu_turn" if cpu_turn else "four_row_your_turn"))

# --- Zetony ---

func _make_token(who: int) -> Control:
	var tsize := Vector2(CELL - 12, CELL - 12)
	var art := MiniGame.texture_or_null(ART_DIR + ("flower.png" if who == PLAYER else "trash.png"), tsize)
	if art != null:
		return art
	var root := Control.new()
	root.size = tsize
	root.pivot_offset = tsize / 2.0
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if who == PLAYER:
		# kwiatek: rozowe platki i zolty srodek
		var petals := make_box(Color(0.95, 0.4, 0.65), Vector2.ZERO, tsize, int(tsize.x / 2))
		root.add_child(petals)
		root.add_child(make_box(Color(1.0, 0.65, 0.8), Vector2(8, 8), tsize - Vector2(16, 16), int(tsize.x / 2)))
		root.add_child(make_box(Color(1.0, 0.85, 0.2), Vector2(22, 22), tsize - Vector2(44, 44), int(tsize.x / 2)))
	else:
		# smiec: szara puszka z ciemnym srodkiem
		root.add_child(make_box(Color(0.45, 0.45, 0.5), Vector2.ZERO, tsize, int(tsize.x / 2)))
		root.add_child(make_box(Color(0.62, 0.62, 0.66), Vector2(8, 8), tsize - Vector2(16, 16), int(tsize.x / 2)))
		root.add_child(make_box(Color(0.3, 0.3, 0.34), Vector2(20, 30), Vector2(tsize.x - 40, 8), 3))
		root.add_child(make_box(Color(0.3, 0.3, 0.34), Vector2(20, 44), Vector2(tsize.x - 40, 8), 3))
	return root

# --- Plansza (logika) ---

func _drop_row(b: Array, c: int) -> int:
	for r in ROWS:
		if b[r * COLS + c] == EMPTY:
			return r
	return -1

func _valid_cols(b: Array) -> Array:
	var cols := []
	for c in [3, 2, 4, 1, 5, 0, 6]:
		if b[(ROWS - 1) * COLS + c] == EMPTY:
			cols.append(c)
	return cols

# Pola linii co najmniej 4 zetonow przechodzacej przez (r, c) albo pusta tablica.
func _line_cells(b: Array, r: int, c: int, who: int) -> Array:
	for d in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, -1)]:
		var cells := [r * COLS + c]
		for sg in [1, -1]:
			var rr: int = r + d.x * sg
			var cc: int = c + d.y * sg
			while rr >= 0 and rr < ROWS and cc >= 0 and cc < COLS and b[rr * COLS + cc] == who:
				cells.append(rr * COLS + cc)
				rr += d.x * sg
				cc += d.y * sg
		if cells.size() >= 4:
			return cells
	return []

func _wins_at(b: Array, r: int, c: int, who: int) -> bool:
	return not _line_cells(b, r, c, who).is_empty()

# Czy zeton gracza `who` wrzucony do kolumny c wygra od razu.
func _wins_if(b: Array, c: int, who: int) -> bool:
	var r := _drop_row(b, c)
	if r < 0:
		return false
	b[r * COLS + c] = who
	var won := _wins_at(b, r, c, who)
	b[r * COLS + c] = EMPTY
	return won

# --- Ruch gracza ---

func _input(event: InputEvent) -> void:
	if finished or busy or cpu_turn:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var local: Vector2 = event.position - BOARD_POS
		if local.x >= 0 and local.x < COLS * CELL and local.y >= -80 and local.y < ROWS * CELL + 40:
			_player_move(int(local.x / CELL))
	elif event is InputEventKey and event.pressed and not event.echo:
		var c: int = event.keycode - KEY_1
		if c >= 0 and c < COLS:
			_player_move(c)

func _player_move(c: int) -> void:
	if menu != null and is_instance_valid(menu) and not menu.is_queued_for_deletion():
		return
	if _drop_row(board, c) < 0:
		return
	_place(c, PLAYER)

func _place(c: int, who: int) -> void:
	var r := _drop_row(board, c)
	board[r * COLS + c] = who
	busy = true
	var token := _make_token(who)
	var target := _cell_pos(r, c) + Vector2(6, 6)
	token.position = Vector2(target.x, BOARD_POS.y - CELL)
	add_child(token)
	tokens[r * COLS + c] = token
	var fall := (ROWS - r) * 0.05 + 0.15
	var tw := create_tween()
	tw.tween_property(token, "position:y", target.y, fall).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func(): _after_move(r, c, who))

func _after_move(r: int, c: int, who: int) -> void:
	var line := _line_cells(board, r, c, who)
	if not line.is_empty():
		_highlight(line)
		get_tree().create_timer(1.3).timeout.connect(func(): _end_game(who))
		return
	if _valid_cols(board).is_empty():
		get_tree().create_timer(0.8).timeout.connect(func(): _end_game(EMPTY))
		return
	if who == PLAYER:
		cpu_turn = true
		busy = false
		_update_turn_info()
		get_tree().create_timer(0.7).timeout.connect(_cpu_move)
	else:
		cpu_turn = false
		busy = false
		_update_turn_info()

func _highlight(cells: Array) -> void:
	for idx in cells:
		var node: Control = tokens.get(idx)
		if node == null:
			continue
		node.pivot_offset = node.size / 2.0
		var tw := node.create_tween().set_loops(4)
		tw.tween_property(node, "scale", Vector2(1.25, 1.25), 0.15)
		tw.tween_property(node, "scale", Vector2(1.0, 1.0), 0.15)

func _end_game(winner: int) -> void:
	if winner == PLAYER:
		finish_score(level, Lang.f("four_row_win", [level]))
	elif winner == CPU:
		finish_score(0, Lang.t("four_row_lose"))
	else:
		finish_score(0, Lang.t("four_row_draw"))

# --- Komputer ---

func _cpu_move() -> void:
	if finished:
		return
	var c := _cpu_choose()
	if c >= 0:
		_place(c, CPU)

func _cpu_choose() -> int:
	var valid := _valid_cols(board)
	if valid.is_empty():
		return -1
	var work := board.duplicate()
	if level == 1:
		for c in valid:
			if _wins_if(work, c, CPU):
				return c
		for c in valid:
			if _wins_if(work, c, PLAYER):
				return c
		return valid.pick_random()
	var depth := 2 if level == 2 else 4
	var best_score := -10000000
	var best_cols := []
	for c in valid:
		var r := _drop_row(work, c)
		work[r * COLS + c] = CPU
		var v: int
		if _wins_at(work, r, c, CPU):
			v = WIN_SCORE + depth
		else:
			v = _minimax(work, depth - 1, -10000000, 10000000, false)
		work[r * COLS + c] = EMPTY
		if v > best_score:
			best_score = v
			best_cols = [c]
		elif v == best_score:
			best_cols.append(c)
	return best_cols.pick_random()

func _minimax(b: Array, depth: int, alpha: int, beta: int, cpu_to_move: bool) -> int:
	var valid := _valid_cols(b)
	if valid.is_empty():
		return 0
	if depth == 0:
		return _heuristic(b)
	var who := CPU if cpu_to_move else PLAYER
	var best := -10000000 if cpu_to_move else 10000000
	for c in valid:
		var r := _drop_row(b, c)
		b[r * COLS + c] = who
		var v: int
		if _wins_at(b, r, c, who):
			v = (WIN_SCORE + depth) if cpu_to_move else -(WIN_SCORE + depth)
		else:
			v = _minimax(b, depth - 1, alpha, beta, not cpu_to_move)
		b[r * COLS + c] = EMPTY
		if cpu_to_move:
			best = maxi(best, v)
			alpha = maxi(alpha, best)
		else:
			best = mini(best, v)
			beta = mini(beta, best)
		if alpha >= beta:
			break
	return best

# Ocena planszy dla komputera: srodkowa kolumna plus okna po 4 pola.
# Poziom 2 patrzy tylko na srodek, poziom 3 na wszystkie okna.
func _heuristic(b: Array) -> int:
	var s := 0
	for r in ROWS:
		var mid: int = b[r * COLS + 3]
		if mid == CPU:
			s += 3
		elif mid == PLAYER:
			s -= 3
	if level == 2:
		return s
	for d in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, -1)]:
		for r in ROWS:
			for c in COLS:
				var er: int = r + d.x * 3
				var ec: int = c + d.y * 3
				if er < 0 or er >= ROWS or ec < 0 or ec >= COLS:
					continue
				var mine := 0
				var theirs := 0
				for k in 4:
					var v: int = b[(r + d.x * k) * COLS + (c + d.y * k)]
					if v == CPU:
						mine += 1
					elif v == PLAYER:
						theirs += 1
				if theirs == 0:
					s += [0, 1, 4, 12, 0][mine]
				elif mine == 0:
					s -= [0, 1, 5, 14, 0][theirs]
	return s
